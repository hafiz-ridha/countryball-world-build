extends Node
## Two games on one computer that play in one world. Run both at once:
##   godot --no-window --path . res://tests/together.tscn -- ID host
##   godot --no-window --path . res://tests/together.tscn -- ID guest
## Files in user://TogetherTest say how far each of them is.

var BOARD = "user://TogetherTest"
const SPOT = Vector3(-9, 0, 12.5)

var failures = 0
var checks = 0
var me = "host"
var world
var tree


func _ready():
	me = "guest" if "guest" in TestCountry.args() else "host"
	call_deferred("_name_me")
	# Several pairs can run at once: each has its own ports and files.
	var pair = OS.get_environment("PAIR")
	if OS.has_environment("WAY"):
		for way in Link.ways:
			Link.ways[way] = way == OS.get_environment("WAY")
	Link.port += int(pair) * 10
	Link.seek_port += int(pair) * 10
	BOARD += pair
	SaveManager.root = "TogetherSaves%s_%s" % [pair, me]
	var dir = Directory.new()
	dir.make_dir_recursive(BOARD)
	var id = TestCountry.id()
	for suffix in ["", ".bak"]:
		U.remove("user://%s/%s/slot_1.json%s" % [SaveManager.root, id, suffix])
	if me == "host":
		dir.open(BOARD)
		dir.list_dir_begin(true)
		var file = dir.get_next()
		while file != "":
			U.remove(BOARD + "/" + file)
			file = dir.get_next()
	get_parent().call_deferred("remove_child", self)
	get_tree().root.call_deferred("add_child", self)
	tree = get_tree()
	call_deferred("_run", id)


func _run(id):
	tree.current_scene = null
	yield(_host(id) if me == "host" else _guest(id), "completed")
	print("%s %s together: %d checks, %d failed" % [id, me, checks, failures])
	tree.quit(failures)


func _name_me():
	SaveManager.set_setting("profile_name", "Budi" if me == "host" else "Siti")


func check(fine, words):
	checks += 1
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", words])


func say(word, more = ""):
	var file = File.new()
	file.open(BOARD + "/" + me + "_" + word, File.WRITE)
	file.store_string(more)
	file.close()


## Waits until the other game has written this; returns what it wrote.
func heard(word, seconds = 25.0):
	var path = BOARD + "/" + ("guest" if me == "host" else "host") + "_" + word
	var until = OS.get_ticks_msec() + seconds * 1000
	var file = File.new()
	yield(tree, "idle_frame")
	while not file.file_exists(path) and OS.get_ticks_msec() < until:
		yield(tree, "idle_frame")
	yield(tree.create_timer(0.1), "timeout")
	if file.open(path, File.READ) != OK:
		check(false, "the other says " + word)
		return ""
	return file.get_as_text()


## Waits until this method of the test says yes.
func until(method, seconds = 20.0):
	var end = OS.get_ticks_msec() + seconds * 1000
	yield(tree, "idle_frame")
	while not call(method) and OS.get_ticks_msec() < end:
		yield(tree, "idle_frame")
	return call(method)


func pause(seconds):
	yield(tree.create_timer(seconds), "timeout")


func in_world():
	world = tree.current_scene
	return world is CountryWorld and world._built and not tree.paused


func knocked(): return world.shared.knocking
func somebody(): return world.shared.friend != null
func alone(): return world.shared.friend == null
func on_globe(): return tree.current_scene != null and not tree.current_scene is CountryWorld and tree.current_scene.has_method("enter")
func hosts(): return not Link.hosts.empty()
func rainy(): return world.life.weather.kind == "rain"
func riding(): return world.shared._things.size() > 0
func walking(): return world.shared._things.empty()


func all_objects():
	var names = []
	for uid in world.objects.objects:
		names.append("%s %s" % [uid, JSON.print(world.objects.objects[uid].state, "", true)])
	names.sort()
	return str(names.size()) + " " + str(names).md5_text()


func at(spot, item = "bench"):
	for uid in world.objects.near(spot, 0.6):
		var state = world.objects.objects[uid].state
		if state["item"] == item and JsonData.to_vec3(state["position"]).distance_to(spot) < 0.3:
			return uid
	return 0


func free_spot(item, from):
	for ring in 30:
		for i in 16:
			var place = world.objects.snap(item, from + Vector3(ring, 0, 0).rotated(Vector3.UP, TAU * i / 16.0), 0.0, false)
			if world.objects.problem_with(WorldObjects.make_state(item, place, 0, 0)) == "":
				return place
	return from


func _host(id):
	Countries.travel(id, tree)
	check(yield(until("in_world", 90.0), "completed"), "the host opens its world")
	world.hud.open_menu()
	world.hud._open_screen("together")
	world.hud.overlay._open_door()
	check(world.shared != null and Link.role == "host", "the door is open")
	yield(shot("door"), "completed")
	world.hud.overlay.close()
	say("open")
	check(yield(until("knocked", 90.0), "completed"), "somebody knocks")
	check(world.shared.friend_name == "Siti" and "Siti" in world.hud.overlay._words.text, "and says who it is (%s)" % world.hud.overlay._words.text)
	check(world.hud.overlay is TogetherScreen, "the question is on the screen")
	yield(shot("knock"), "completed")
	world.hud.overlay._answer(true)
	# Built while the guest is still loading.
	var early = free_spot("bench", SPOT)
	world.objects.edit(0, WorldObjects.make_state("bench", early, 0, 0))
	check(yield(until("somebody", 90.0), "completed"), "the guest is here")
	check(not tree.paused, "the world goes on")
	say("early", var2str(early))
	var a = str2var(yield(heard("built"), "completed"))
	yield(pause(0.6), "completed")
	check(at(a) > SharedWorld.GUEST_UIDS, "what the guest built stands here")
	check(world._dirty, "and will be saved here")
	# The host moves the bench of the guest.
	var uid = at(a)
	var b = free_spot("bench", a + Vector3(3, 0, 0))
	world.objects.edit(uid, WorldObjects.make_state("bench", b, 90, 0))
	say("moved", var2str(b))
	yield(heard("clash"), "completed")
	yield(pause(0.6), "completed")
	say("state", all_objects())
	yield(heard("deleted"), "completed")
	yield(pause(0.6), "completed")
	check(at(early) == 0, "the guest can take away what the host built")
	say("gone")
	yield(heard("undone"), "completed")
	yield(pause(0.6), "completed")
	check(at(early) != 0, "and undo it")
	world.life.weather.set_kind("rain", true)
	world.life.clock.set_time(3, 20.0)
	say("rain")
	var place = str2var(yield(heard("stood"), "completed"))
	yield(pause(1.0), "completed")
	var friend = world.shared.friend
	check(friend.global_translation.distance_to(place) < 0.6, "the guest is seen where it is (%.2f m off)" % friend.global_translation.distance_to(place))
	check(friend.visual.emote == "dance", "and dances (%s)" % friend.visual.emote)
	world.player.teleport(place + Vector3(1.2, 0.1, 0))
	yield(pause(0.5), "completed")
	check(world.controller.target() == "friend", "the friend can be greeted")
	yield(shot("friend"), "completed")
	world.shared.wave()
	say("waved")
	yield(heard("driving"), "completed")
	check(yield(until("riding", 10.0), "completed"), "the car of the guest is seen")
	var car = world.shared._busy
	check(car != 0 and not world.objects.objects[car].visible and world.pastime_uses(car), "and is not parked or free meanwhile")
	say("car")
	yield(heard("parked"), "completed")
	yield(pause(0.8), "completed")
	check(walking() and world.shared._busy == 0 and world.objects.objects[car].visible, "it is parked again")
	say("state2", all_objects())
	if yield(heard("flying"), "completed") != "no":
		check(yield(until("riding", 10.0), "completed") and world.shared._things.size() == 3, "the helicopter of the guest is seen")
		yield(pause(1.0), "completed")
		var gap = world.shared._things[0].global_translation.distance_to(friend.global_translation)
		check(friend.global_translation.y > 4.0 and gap < 4.0, "with the guest in it, in the air (%.1f, %.1f)" % [friend.global_translation.y, gap])
	say("flown")
	yield(heard("checked", 60.0), "completed")
	# A wrong message changes nothing and stops nothing.
	var before = all_objects()
	say("ready")
	yield(heard("nonsense"), "completed")
	yield(pause(0.6), "completed")
	check(all_objects() == before and world.shared.friend != null, "nonsense does no harm")
	say("bye1")
	check(yield(until("alone", 20.0), "completed"), "the guest went home")
	check(world.npcs.visitors.empty() and world.traffic.characters.size() >= 1, "and is no longer counted")
	check(world.shared != null and Link.role == "host", "the door stays open")
	check(yield(until("knocked", 90.0), "completed"), "the guest knocks again")
	world.shared.let_in(true)
	check(yield(until("somebody", 90.0), "completed"), "and comes in again")
	yield(pause(1.0), "completed")
	world.shut_door()
	check(world.shared == null and Link.role == "", "the door is closed")
	check(world.save(true), "the world of the host is saved")
	var kept = SaveManager.load_world(world.config["id"], world.slot)
	check(kept["objects"].size() >= world.objects.objects.size() - 1, "with everything in it")


## A picture, when asked for with "shots" and a window is there.
func shot(name_now):
	yield(tree, "idle_frame")
	if not "shots" in TestCountry.args():
		return
	yield(tree, "idle_frame")
	var image = tree.root.get_texture().get_data()
	image.flip_y()
	image.save_png("user://shots/together_%s_%s.png" % [me, name_now])


func _visit():
	var globe = tree.current_scene
	globe._title._open("visit")
	check(yield(until("hosts", 90.0), "completed"), "the open door is found")
	var screen = globe._title._screen
	yield(pause(0.3), "completed")
	yield(shot("found"), "completed")
	var address = Link.hosts.keys()[0]
	check(Link.hosts[address]["host"] == "Budi", "with the name of the host")
	screen._visit(address, Link.hosts[address]["version"])
	check(yield(until("in_world", 120.0), "completed"), "the world of the friend opens")


func _guest(id):
	yield(heard("open", 120.0), "completed")
	tree.change_scene(Countries.GLOBE)
	check(yield(until("on_globe", 30.0), "completed"), "the guest is at the globe")
	SaveManager.set_setting("country", "MY")
	yield(_visit(), "completed")
	check(world.shared._tag.text == "Budi", "the host wears a name")
	check(world.config["id"] == id and world.visiting, "it is the country of the host")
	check(SaveManager.load_settings().get("country") == "MY", "the own country is not forgotten")
	var early = str2var(yield(heard("early"), "completed"))
	yield(pause(0.6), "completed")
	check(at(early) != 0, "what was built during loading is there")
	var a = free_spot("bench", early + Vector3(4, 0, 0))
	world.objects.edit(0, WorldObjects.make_state("bench", a, 0, 0))
	say("built", var2str(a))
	var b = str2var(yield(heard("moved"), "completed"))
	yield(pause(0.6), "completed")
	check(at(b) != 0 and at(a) == 0, "the friend moved my bench")
	# Building into something: the host says no and it goes away again.
	var count = world.objects.objects.size()
	world.objects.edit(0, WorldObjects.make_state("bench", early, 0, 0))
	check(world.objects.objects.size() == count + 1, "at first it stands there")
	yield(pause(0.8), "completed")
	check(world.objects.objects.size() == count, "two things never stand in one place")
	say("clash")
	var theirs = yield(heard("state"), "completed")
	check(theirs == all_objects(), "both worlds are the same: %s" % theirs)
	world.objects.edit(at(early), {})
	say("deleted")
	yield(heard("gone"), "completed")
	world.objects.undo()
	say("undone")
	yield(heard("rain"), "completed")
	check(yield(until("rainy", 8.0), "completed"), "the weather is that of the host")
	check(world.life.clock.day == 3 and abs(world.life.clock.hour - 20.0) < 0.5, "and so is the time")
	var stand = free_spot("bench", early + Vector3(0, 0, 5))
	stand.y = world.terrain.height_at(stand.x, stand.z)
	world.player.teleport(stand + Vector3.UP * 0.1)
	yield(pause(1.0), "completed")
	world.player.visual.play_emote("dance")
	say("stood", var2str(world.player.global_translation))
	yield(heard("waved"), "completed")
	yield(pause(0.4), "completed")
	check(world.shared.friend.visual.emote == "greet", "the friend waves (%s)" % world.shared.friend.visual.emote)
	var place = free_spot("drive_car", early + Vector3(0, 0, 8))
	var uid = world.objects.edit(0, WorldObjects.make_state("drive_car", place, 0, 0))
	yield(pause(0.8), "completed")
	world.pastimes.start(world.objects.objects[uid])
	check(world.pastimes.kind == "drive", "the guest drives")
	say("driving")
	yield(heard("car"), "completed")
	world.pastimes.stop()
	yield(pause(0.8), "completed")
	say("parked")
	theirs = yield(heard("state2"), "completed")
	check(theirs == all_objects(), "both worlds are still the same: %s" % theirs)
	check(not world.save() and not File.new().file_exists("user://%s/%s/slot_1.json" % [SaveManager.root, id]), "nothing is written over here")
	var pads = world.objects.kinds_of("helipad")
	if pads.empty():
		say("flying", "no")
	else:
		world.pastimes.start(world.objects.objects[pads[0]])
		yield(pause(6.0), "completed")
		say("flying", str(world.pastimes.kind))
		yield(heard("flown"), "completed")
		world.pastimes.stop()
	world.hud.open_menu()
	check(not tree.paused and world.hud._own_only[0].disabled, "the menu does not stop the friend")
	world.hud.close_menu()
	check(world.controller.enabled, "and gives the ball back")
	say("checked")
	yield(heard("ready"), "completed")
	for junk in [["edit", 5], ["edit", [[1, 2, 3]]], ["edit", [["a", {}]]], ["edit", [[3, {"item": "nothing"}]]], ["me", "x"], ["me", [Vector3.ZERO]], ["look", 7], ["garden", [1]], ["zones", 9], ["here", 1], ["odd", null]]:
		Link.tell(junk[0], junk[1])
	Link._out.append_array(PoolByteArray([3, 0, 0, 0, 255, 255, 255]))
	yield(pause(0.3), "completed")
	say("nonsense")
	yield(heard("bye1"), "completed")
	world.hud._fn_hud6()
	check(yield(until("on_globe", 30.0), "completed"), "back at the globe")
	yield(pause(1.0), "completed")
	yield(_visit(), "completed")
	check(yield(until("on_globe", 40.0), "completed"), "the host closed the door: back at the globe")
	check(Link.role == "" and St.visiting.empty(), "nothing is left open")
