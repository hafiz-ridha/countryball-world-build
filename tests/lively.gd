extends Node
## Goes from country to country, as a player does, and looks whether the town
## lives as soon as it opens: residents about, walking and busy, animals and
## traffic on the move.
##   AS_CONSOLE=1 godot --no-window --fixed-fps 60 --path . res://tests/lively.tscn -- JP PS ID

const SECONDS = 24

var failures = 0
var tree


func check(fine, what):
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", what])


func _ready():
	OS.vsync_enabled = false
	tree = get_tree()
	SaveManager.root = "TestLively%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	seed(OS.get_process_id())
	if "stopped" in OS.get_cmdline_args():
		_stop_before()
	get_parent().call_deferred("remove_child", self)
	tree.root.call_deferred("add_child", self)
	call_deferred("_run")


## As if the game was closed twice while a country opened.
func _stop_before():
	for time in 2:
		Guard._lines = ["masuk JP, versi %s" % Guard.version(), "- layar muat", "- waktu jalan"]
		var file = File.new()
		file.open(Guard.DIARY, File.WRITE)
		file.store_string(PoolStringArray(Guard._lines).join("\n") + "\n")
		file.close()
		Guard.read_diary()
	check(Guard.allows("gerak warga") and Guard.allows("gerak hewan") and Guard.allows("gerak kendaraan"), "after two stops residents still move")
	check(not Guard.off.empty(), "but the picture is plainer")


func _run():
	tree.current_scene = null
	var ids = []
	for argument in OS.get_cmdline_args():
		for country in Countries.all():
			if country["id"] == argument:
				ids.append(argument)
	for id in ids + [ids[0]]:
		Countries.travel(id, tree)
		yield(_look(id), "completed")
	check(Guard.off.empty(), "nothing stays switched off")
	print("%s lively: %d failed" % [PoolStringArray(ids).join(" "), failures])
	tree.quit(failures)


func _look(id):
	yield(tree, "idle_frame")
	var waited = 0
	while not (tree.current_scene is CountryWorld and tree.current_scene._built and not tree.paused and tree.current_scene.config["id"] == id) and waited < 60 * 60:
		waited += 1
		yield(tree, "idle_frame")
	var world = tree.current_scene
	if OS.has_environment("HOUR"):
		world.life.clock.set_time(1, float(OS.get_environment("HOUR")))
	if OS.has_environment("SKY"):
		world.life.weather.automatic = false
		world.life.weather.set_kind(OS.get_environment("SKY"), true)
	var people = world.npcs.brains
	var from = []
	var moved = []
	var busy = {}
	var kinds = {}
	var first = []
	for brain in people:
		from.append(brain.character.global_translation)
		moved.append(0.0)
		first.append(-1.0)
	var beasts = []
	var cars = []
	for animal in world.life.animals.animals:
		beasts.append(animal.global_translation)
	for car in world.traffic.vehicles:
		cars.append(car.global_translation)
	var near = 0
	var still = 0
	for frame in 60 * SECONDS:
		yield(tree, "physics_frame")
		if frame % 20 != 0:
			continue
		for i in people.size():
			var brain = people[i]
			moved[i] = max(moved[i], brain.character.global_translation.distance_to(from[i]))
			if first[i] < 0.0 and (brain.activity != "" or moved[i] > 0.5):
				first[i] = frame / 60.0
			if brain.activity != "":
				busy[i] = true
				kinds[brain.activity] = true
	var hidden = 0
	for i in people.size():
		var body = people[i].character
		hidden += int(not body.is_visible_in_tree() or not body.visual.visible or body.global_translation.y < -2.0)
		still += int(moved[i] < 0.5 and not busy.has(i))
		near += int(body.global_translation.distance_to(world.player.global_translation) < 32.0)
	var walked = 0
	for way in moved:
		walked += int(way > 1.0)
	var slowest = 0.0
	for time in first:
		slowest = max(slowest, time if time >= 0.0 else 99.0)
	var animals = 0
	for i in beasts.size():
		animals += int(world.life.animals.animals[i].global_translation.distance_to(beasts[i]) > 0.3 or world.life.animals.animals[i].state != "idle")
	var driving = 0
	for i in cars.size():
		if i < world.traffic.vehicles.size() and is_instance_valid(world.traffic.vehicles[i]):
			driving += int(world.traffic.vehicles[i].global_translation.distance_to(cars[i]) > 1.0)
	print("      %s: %d residents, %d walked, %d near, %d idle, all busy after %.1f s, %s; animals %d of %d; cars %d of %d; %s %s" % [id, people.size(), walked, near, still, slowest, PoolStringArray(kinds.keys()).join(","), animals, beasts.size(), driving, cars.size(), world.life.clock.text(), world.life.weather.kind])
	check(hidden == 0, "%s: everybody is there (%d missing)" % [id, hidden])
	check(still == 0 and slowest < 4.0, "%s: everybody has something to do" % id)
	check(walked * 2 >= people.size(), "%s: at least half of them went somewhere (%d of %d)" % [id, walked, people.size()])
	check(near >= 3, "%s: there is company near the player (%d)" % [id, near])
	check(kinds.size() >= (2 if OS.has_environment("HOUR") else 3), "%s: they do different things (%d)" % [id, kinds.size()])
	check(animals * 2 >= beasts.size(), "%s: the animals live" % id)
	check(cars.empty() or driving * 3 >= cars.size(), "%s: there is traffic (%d of %d)" % [id, driving, cars.size()])
