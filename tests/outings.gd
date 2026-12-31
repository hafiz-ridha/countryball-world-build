extends Node
## The longer things to do and the flying, each played through on open ground.
##   godot --no-window --fixed-fps 60 --path . res://tests/outings.tscn -- JP [a|b] [shots]

var failures = 0
var checks = 0
var world
var shots = false
var p


func check(ok, what: String):
	checks += 1
	failures += int(not ok)
	if not ok or shots:
		print("%s  %s" % ["ok  " if ok else "FAIL", what])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")


func _shot(what: String):
	yield(_wait(2), "completed")
	if shots:
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/out_%s_%s.png" % [world.config["id"], what])


func _hold(action: String, on: bool, power = 1.0):
	if on:
		Input.action_press(action, power)
	else:
		Input.action_release(action)


func _press(times = 1, gap = 4):
	for i in times:
		p.press()
		yield(_wait(gap), "completed")


func _place(item: String, x: float, z: float):
	var state = WorldObjects.make_state(item, world.objects.snap(item, Vector3(x, 0, z), 0, false), 0, 0)
	var why = world.objects.problem_with(state)
	if why == "Ada Countryball di sini":
		# Whoever stands there steps aside, as in the game.
		for one in world.objects.characters + [world.player]:
			if Vector2(one.global_translation.x - x, one.global_translation.z - z).length() < 9.0:
				print("      in the way: ", one.name, " ", one.global_translation)
				one.teleport(Vector3(x + 1.0, 0.2, z + 14.0))
		why = world.objects.problem_with(state)
	check(why == "", "%s fits (%s)" % [item, why])
	world.objects.edit(0, state)
	return world.objects.objects[world.objects.last_uid()]


## Walks up to it and uses it with the button.
func _use(object, words: String):
	p.stop()
	var size = world.objects.catalog.footprint(object.state["item"])
	# A resident who happens to stand on that spot would push the player off it.
	for brain in world.npcs.brains:
		if brain.character.global_translation.distance_to(object.global_translation) < size.y * 0.5 + 4.0:
			brain.interrupt()
			brain.character.teleport(world.player.respawn_point + Vector3(-1 - brain.character.get_index() * 0.01, 0.3, 14))
	world.player.teleport(object.global_transform.xform(Vector3(0, 0.1, size.y * 0.5 + 0.9)))
	yield(_wait(14), "completed")
	if p.prompt() != U.t(words):
		# An animal can stand there just as well; step back once.
		for animal in world.life.animals.get_children():
			if animal is Spatial and animal.global_translation.distance_to(world.player.global_translation) < 3.0:
				print("   beside ", animal.name, " at ", animal.global_translation)
		world.player.teleport(object.global_transform.xform(Vector3(0, 0.1, size.y * 0.5 + 0.9)))
		yield(_wait(14), "completed")
	if p.prompt() != U.t(words):
		print("   no prompt: kind '", p.kind, "' near ", p.near, " player ", world.player.global_translation, " object ", object.global_translation, " simplified ", world.player.simplified, " enabled ", world.controller.enabled, " overlay ", world.hud.overlay)
	check(p.prompt() == U.t(words), "it says %s (%s)" % [words, p.prompt()])
	p.interact()
	yield(_wait(3), "completed")


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestOutings%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	shots = "shots" in OS.get_cmdline_args()
	seed(3)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	p = world.pastimes
	world.life.weather.automatic = false
	world.life.weather.set_kind("sunny", true)
	yield(_wait(10), "completed")
	var town = world.objects.kinds_of("helipad")
	check(town.size() >= 2, "a helicopter stands near the middle of the town")
	if not "b" in OS.get_cmdline_args() and not "c" in OS.get_cmdline_args():
		yield(_fly_from(world.objects.objects[town[-1]]), "completed")
		var planes = world.objects.kinds_of("parked_plane")
		check(not planes.empty(), "and a plane at the airport")
		if not planes.empty():
			yield(_pilot(world.objects.objects[planes[0]]), "completed")
	if not "a" in OS.get_cmdline_args():
		world.objects.load_from([])
		yield(_wait(5), "completed")
		# "c" is only the prayer, which takes its time; "b" leaves it out.
		if not "c" in OS.get_cmdline_args():
			yield(_play(), "completed")
			yield(_festival(), "completed")
			yield(_race(), "completed")
		if not "b" in OS.get_cmdline_args():
			yield(_pray(), "completed")
	print("%s outings: %d checks, %d failed" % [world.config["id"], checks, failures])
	SaveManager.root = "Saves"
	get_tree().quit(failures)


func _fly_from(pad):
	yield(_use(pad, "Naik helikopter"), "completed")
	check(p.kind == "fly" and not pad.visible, "the helicopter is ours")
	var from = p.flight.node.global_translation
	yield(_wait(260), "completed")
	check(p.flight.phase == "fly" and p.flight.node.global_translation.y > from.y + 5.0, "it rises (%.1f)" % p.flight.node.global_translation.y)
	yield(_shot("heli"), "completed")
	check(p.toggle_inside() and world.camera_rig.cab != null and not world.player.visual.visible, "one can look out of the cockpit")
	yield(_wait(40), "completed")
	yield(_shot("heli_inside"), "completed")
	check(world.camera_rig.camera.global_translation.distance_to(p.flight.node.global_translation) < 3.0, "the camera sits inside")
	_hold("move_forward", true)
	yield(_wait(150), "completed")
	yield(_shot("heli_forward"), "completed")
	var far = Vector2(p.flight.node.global_translation.x - from.x, p.flight.node.global_translation.z - from.z).length()
	check(far > 18.0, "it flies forwards (%.0f m)" % far)
	_hold("move_left", true)
	var turn = p.flight.yaw
	yield(_wait(60), "completed")
	check(abs(wrapf(p.flight.yaw - turn, -PI, PI)) > 0.8, "and turns")
	_hold("move_left", false)
	p.toggle_inside()
	check(world.camera_rig.cab == null and world.player.visual.visible, "and look from behind again")
	# Along the whole country and never through anything.
	var lowest = 99.0
	for i in 1200:
		yield(get_tree(), "physics_frame")
		if i == 120:
			yield(_shot("heli_behind"), "completed")
		if i % 6 == 0:
			var at = p.flight.node.global_translation
			lowest = min(lowest, at.y - p.flight._top_at(at))
		if i % 300 == 299:
			_hold("move_right", true)
			yield(_wait(50), "completed")
			_hold("move_right", false)
	_hold("move_forward", false)
	check(lowest > 0.0, "it never goes into a roof or a hill (%.1f)" % lowest)
	var edge = world.terrain.half_size
	check(abs(p.flight.node.global_translation.x) <= edge.x + 0.1, "it stays over the country")
	_hold("zoom_in", true)
	yield(_wait(500), "completed")
	_hold("zoom_in", false)
	check(p.flight.node.global_translation.y <= Flight.CEILING + 0.1 and p.flight.node.global_translation.y > 25.0, "it climbs high, but not for ever (%.0f)" % p.flight.node.global_translation.y)
	# Down on the green in the middle.
	var spot = Vector3(world.config["spawn"][0], 30, world.config["spawn"][2])
	for ring in 40:
		var a = ring * 0.9
		var try_at = spot + Vector3(cos(a), 0, sin(a)) * ring * 0.6
		if p.flight._can_land(try_at):
			spot = try_at
			break
	p.flight.node.global_translation = spot
	p.flight.speed = 0.0
	yield(_wait(6), "completed")
	p.interact()
	check(p.flight.phase == "down", "over open ground it lands")
	var waited = 0
	while p.kind == "fly" and waited < 1800:
		waited += 1
		yield(get_tree(), "physics_frame")
	check(p.kind == "" and pad.visible and world.player.visual.visible, "the player steps out and the helicopter is home (%d s)" % (waited / 60))
	yield(_wait(30), "completed")
	check(world.player.global_translation.y < 6.0 and Vector2(world.player.global_translation.x - spot.x, world.player.global_translation.z - spot.z).length() < 9.0 and not world.player.simplified, "right where it landed")


func _pilot(plane):
	yield(_use(plane, "Terbangkan pesawat"), "completed")
	check(p.kind == "pilot", "the plane is ours")
	yield(_shot("plane"), "completed")
	var waited = 0
	while p.flight.phase == "roll" and waited < 900:
		waited += 1
		yield(get_tree(), "physics_frame")
	check(p.flight.phase == "fly", "it takes off after %d s" % (waited / 60))
	p.toggle_inside()
	yield(_wait(90), "completed")
	yield(_shot("plane_inside"), "completed")
	p.toggle_inside()
	_hold("move_forward", true)
	yield(_wait(120), "completed")
	_hold("move_forward", false)
	check(p.flight.node.global_translation.y > 14.0, "and climbs (%.0f)" % p.flight.node.global_translation.y)
	_hold("move_left", true)
	yield(_wait(200), "completed")
	yield(_shot("plane_turn"), "completed")
	_hold("move_left", false)
	yield(_wait(700), "completed")
	var at = p.flight.node.global_translation
	var edge = world.terrain.half_size
	check(abs(at.x) <= edge.x + 0.1 and abs(at.z - world.terrain.MIDDLE) <= edge.y + 0.1, "it stays over the country")
	p.interact()
	waited = 0
	while p.kind == "pilot" and waited < 60 * 45:
		waited += 1
		yield(get_tree(), "physics_frame")
	check(p.kind == "" and plane.visible, "it finds home and lands (%d s)" % (waited / 60))
	yield(_wait(30), "completed")
	check(world.player.global_translation.y < 6.0 and world.player.visual.visible, "with the pilot on the ground")


func _play():
	var mat = _place("trampoline", 0, 0)
	yield(_use(mat, "Main trampolin"), "completed")
	var high = 0.0
	for i in 360:
		if i % 30 == 0:
			p.press()
		yield(get_tree(), "physics_frame")
		high = max(high, world.player.global_translation.y)
	yield(_shot("trampoline"), "completed")
	check(p.kind == "bounce" and high > 3.0, "it bounces high (%.1f)" % high)
	var kites = _place("kite_stand", 8, 0)
	yield(_use(kites, "Main layang-layang"), "completed")
	check(p.kind == "kite" and not p.holds(), "one can run with the kite")
	_hold("move_back", true)
	yield(_wait(200), "completed")
	yield(_shot("kite"), "completed")
	_hold("move_back", false)
	check(p.outings._things[0].global_translation.y > 3.0, "and it rises (%.1f)" % p.outings._things[0].global_translation.y)
	yield(_press(), "completed")
	var bed = _place("garden_plot", -8, 0)
	yield(_use(bed, "Berkebun"), "completed")
	for i in 3:
		yield(_press(), "completed")
		if i == 1:
			yield(_shot("garden"), "completed")
		yield(_wait(int(Outings.GROW_SECONDS * 60) + 70 if i > 0 else 70), "completed")
	check(world.garden_at(bed)[0] == 3 and world._plants.size() == 1, "what was sown is ripe")
	yield(_shot("garden_ripe"), "completed")
	var kept = JSON.parse(JSON.print({"g": world.gardens})).result
	world._load_gardens(kept["g"])
	check(world.garden_at(bed)[0] == 3, "also after saving")
	yield(_press(), "completed")
	check(world.garden_at(bed)[0] == 0 and world.hands.dish != "", "the harvest is something to eat (%s)" % world.hands.dish)
	world.hands.empty()
	var kit = _place("clean_kit", 0, 8)
	yield(_use(kit, "Bersih-bersih bersama"), "completed")
	check(p.kind == "clean" and p.outings._things.size() >= 5, "there is litter to pick up (%d)" % p.outings._things.size())
	yield(_shot("clean"), "completed")
	var turns = 0
	while p.kind == "clean" and turns < 40:
		turns += 1
		if not p.outings._things.empty():
			world.player.teleport(p.outings._things[0].global_translation + Vector3.UP * 0.1)
		yield(_wait(8), "completed")
	check(p.kind == "" and world.guide.has_done("clean_done"), "and then the place is clean")
	var camp = _place("camping", 15, -12)
	yield(_use(camp, "Berkemah"), "completed")
	yield(_press(), "completed")
	yield(_wait(300), "completed")
	yield(_shot("camp"), "completed")
	check(p.kind == "camp", "one sits by the fire")
	var box = _place("firework_box", -14, 8)
	yield(_use(box, "Nyalakan kembang api"), "completed")
	var seen = {}
	var rockets = 0
	for i in 400:
		if i >= 230 and i % 50 == 0:
			p.press()
		yield(get_tree(), "physics_frame")
		if i == 95:
			yield(_shot("fireworks_rocket"), "completed")
		if i == 160:
			yield(_shot("fireworks"), "completed")
		rockets = max(rockets, world.life.events._rockets.size())
		var eye = world.camera_rig.camera
		for burst in world.life.events._bursts:
			if burst.emitting and not eye.is_position_behind(burst.global_translation):
				var on_screen = eye.unproject_position(burst.global_translation) / eye.get_viewport().get_visible_rect().size
				if Rect2(0.04, 0.02, 0.92, 0.7).has_point(on_screen):
					seen[burst.global_translation] = i
	check(p.kind == "fireworks" and rockets > 0, "rockets climb from the box")
	var first = 999
	for at in seen:
		first = min(first, seen[at])
	check(seen.size() >= 5, "bursts in the picture, some by themselves and one for each press (%d)" % seen.size())
	yield(_shot("fireworks_more"), "completed")
	p.interact()
	yield(_wait(5), "completed")
	check(p.kind == "" and not world.player.simplified, "and one press ends it")
	var shop = _place("clothing_shop", -14, -4)
	yield(_use(shop, "Pilih pakaian"), "completed")
	check(world.hud.overlay is Wardrobe, "the clothes shop opens the wardrobe")
	world.hud.close_overlay()
	yield(_wait(5), "completed")


func _festival():
	var ground = _place("festival_ground", -18, -20)
	yield(_use(ground, "Ikut festival"), "completed")
	check(p.kind == "festival" and p.outings._programs.size() == 3, "the ground has three programmes")
	var seen = []
	for i in 3:
		var how = p.outings._how()
		seen.append(how)
		yield(_wait(100), "completed")
		check(world.life.events.current.get("name", "") == p.outings._programs[p.outings._program]["name"], "the residents hear of it: %s" % how)
		yield(_shot("festival_" + how), "completed")
		var now = p.outings._program
		var turns = 0
		while p.outings._program == now and turns < 900:
			turns += 1
			if how == "beat":
				# Right on the beat.
				var wait = fposmod(0.9 - fmod(p.outings._time, 0.9), 0.9)
				yield(_wait(max(int(wait * 60), 1)), "completed")
			p.press()
			yield(_wait(25 if how != "serve" else 60), "completed")
		check(p.outings._program != now, "%s can be played to the end (%d presses)" % [how, turns])
	p.interact()
	yield(_wait(5), "completed")
	check(world.life.events._held.empty() and p.kind == "", "then the ground is quiet again %s" % [seen])


func _race():
	world.objects.load_from([])
	yield(_wait(5), "completed")
	var gate = _place("race_gate", 0, -24)
	yield(_use(gate, "Balap sepeda"), "completed")
	check(p.kind == "race" and p.ride != null and p.outings._far.size() >= 3, "the race begins with %d flags" % p.outings._far.size())
	if p.kind != "race":
		return
	yield(_wait(60), "completed")
	yield(_shot("race"), "completed")
	var turns = 0
	_hold("zoom_in", true)
	while p.kind == "race" and turns < 60 * 90:
		turns += 1
		# Steers like someone who follows the flags.
		if p.outings._next < p.outings._far.size():
			var goal = p.outings._route[p.outings._far[p.outings._next]]
			var way = goal - p.ride.translation
			var turn = wrapf(atan2(-way.x, -way.z) - p.ride.yaw(), -PI, PI)
			_hold("move_left", turn > 0.1, clamp(turn, 0.0, 1.0))
			_hold("move_right", turn < -0.1, clamp(-turn, 0.0, 1.0))
		yield(get_tree(), "physics_frame")
	for action in ["zoom_in", "move_left", "move_right"]:
		_hold(action, false)
	check(p.kind == "" and world.guide.has_done("race_done"), "and is finished after %d s" % (turns / 60))
	yield(_wait(20), "completed")
	check(not world.player.simplified and p.ride == null and world.player in world.traffic.characters, "the bicycle is gone and the player walks")


func _pray():
	var mosque = "mosque" if world.objects.catalog.items.has("mosque") else ""
	for id in ["masjid_tumpang", "masjid_kubah", "masjid_najdi"]:
		if world.objects.catalog.items.has(id):
			mosque = id
	yield(_use(_place(mosque, 0, 0), "Sholat berjamaah"), "completed")
	check(p.kind == "pray" and p.outings.hall != null, "the mosque is open for prayer")
	var out = p._started_at
	var hall = p.outings.hall
	check(world.player.global_translation.y < -150.0 and world.camera_rig.cab != null, "inside, seen from the back of the hall")
	check(hall._balls.size() == 10, "an imam and nine others (%d)" % hall._balls.size())
	var straight = true
	for ball in hall._balls:
		straight = straight and (abs(ball.translation.z + 5.4) < 0.01 or abs(ball.translation.z + 3.2) < 0.01 or abs(ball.translation.z + 1.2) < 0.01)
	check(straight and abs(world.player.global_translation.z - hall.hall.global_translation.z - Congregation.ROWS[1]) < 0.01, "in straight rows")
	check(p.outside() == out, "a save keeps the place in the land")
	yield(_wait(280), "completed")
	yield(_shot("pray"), "completed")
	check(world.life.quiet, "it is quiet around")
	var seen = {}
	var tipped = 0.0
	var turns = 0
	for i in 60 * 80:
		if p.kind != "pray" or p.outings.hall == null:
			break
		seen[p.outings.hall.words()] = true
		var lean = world.player.visual._spin.rotation
		tipped = max(tipped, abs(lean.x) + abs(lean.z))
		if i == 60 * 12:
			yield(_shot("pray_sujud"), "completed")
		turns = i
		yield(get_tree(), "physics_frame")
	check(seen.size() == 8, "all movements %s" % [seen.keys()])
	check(world.player.can_roll and tipped > 1.0 or not world.player.can_roll and tipped < 0.001, "the ball that may not tip stands upright (%.2f)" % tipped)
	check(p.kind == "" and turns > 60 * 40, "it ends by itself after %d s" % (turns / 60))
	yield(_wait(20), "completed")
	check(world.player.global_translation.distance_to(out) < 6.0 and world.camera_rig.cab == null and not world.player.simplified, "and one stands outside again")
	yield(_use(world.objects.objects[world.last_uid()] if world.has_method("last_uid") else world.objects.objects[world.objects.last_uid()], "Sholat berjamaah"), "completed")
	p.interact()
	yield(_wait(20), "completed")
	check(p.kind == "" and not world.life.quiet, "and then the world has its sounds back")
