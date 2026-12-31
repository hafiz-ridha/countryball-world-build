extends Node
## Public transport of one country: trains between stations, gates, boats at
## the beach, the plane at the airport and the cruise ship in the harbour.
##   godot --no-window --fixed-fps 60 --path . res://tests/transport.tscn -- JP
## With -- JP shots (and a window) it also takes pictures.

var failures = 0
var checks = 0
var world
var shots = false


func _ready():
	OS.vsync_enabled = false
	shots = "shots" in TestCountry.args()
	SaveManager.root = "TestTransport_%s" % str(TestCountry.args())
	seed(4)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	yield(_wait(20), "completed")
	yield(_trains(), "completed")
	yield(_boats(), "completed")
	yield(_abroad("plane"), "completed")
	yield(_abroad("ship"), "completed")
	check(world.harbour == null or world.harbour.is_visible_in_tree(), "the harbour and the cruise ship can be seen")
	_drives()
	print("%s transport: %d checks, %d failed" % [world.config["id"], checks, failures])
	SaveManager.root = "Saves"
	get_tree().quit(failures)


func check(ok, what: String):
	checks += 1
	failures += int(not ok)
	if not ok or shots:
		print("%s  %s" % ["ok  " if ok else "FAIL", what])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")


func _shot(name: String):
	if shots:
		yield(_wait(3), "completed")
		yield(VisualServer, "frame_post_draw")
		var picture = get_viewport().get_texture().get_data()
		picture.flip_y()
		picture.save_png("res://tests/output/tr_%s_%s.png" % [world.config["id"], name])
	else:
		yield(get_tree(), "physics_frame")


func _go(at: Vector3):
	world.player.teleport(at + Vector3.UP * 0.1)
	yield(_wait(14), "completed")


func _trains():
	var trains = world.traffic.trains
	check(trains.size() >= 1, "a train runs")
	for train in trains:
		check(train.line["platforms"].size() >= 2 and train.calls.size() == train.line["platforms"].size(), "it begins and ends at a station %s" % [train.calls])
	var train = trains[0]
	var from = train.line["platforms"][0]
	yield(_go(from["at"]), "completed")
	var p = world.pastimes
	check(p.prompt() == Transit.WORDS["train"], "the station offers the train (%s) at %s" % [p.prompt(), world.player.global_translation])
	var gates = world.traffic.crossings.values()
	check(gates.size() >= 4 or train.line["origin"].y > 1.0, "gates stand where the track crosses a road (%d)" % gates.size())
	p.interact()
	check(p.kind in ["wait_train", "train"], "the ball waits for the train or gets in")
	var waited = 0
	while p.kind == "wait_train" and waited < 60 * 120:
		waited += 1
		yield(get_tree(), "physics_frame")
	check(p.kind == "train", "it arrives after %d s" % (waited / 60))
	yield(_wait(430), "completed")
	yield(_shot("train"), "completed")
	p.interact()
	check(p.kind == "train", "the train goes on to the next stop")
	var closed = 0
	var open = 0
	waited = 0
	while p.kind == "train" and waited < 60 * 90:
		waited += 1
		for gate in gates:
			var gap = train.seconds_to(gate.global_transform.xform(Vector3(0, 0, 1)).dot(train.line["axis"]) - train.line["origin"].dot(train.line["axis"]))
			if gap <= 0.0:
				closed += int(gate.down > 0.95)
				open += int(gate.down <= 0.95)
				if closed == 1 and shots:
					yield(_shot("gate"), "completed")
		yield(get_tree(), "physics_frame")
	check(p.kind == "" and not world.player.simplified, "one gets off at the next station, after %d s" % (waited / 60))
	check(world.player.global_translation.distance_to(from["at"]) > 25.0, "in another part of town, %s" % world.player.global_translation)
	check(open == 0 and (closed > 0 or gates.empty()), "the gates are down whenever the train is on the road (%d, %d)" % [closed, open])
	yield(_wait(30), "completed")
	check(world.player.global_translation.y < 1.2, "and stands on the ground")


func _boats():
	var boats = world.life.scenery.boats
	check(boats.size() >= 1, "boats sail along the beach")
	var i = 0
	for boat in boats:
		i += 1
		var at = JsonData.to_vec3(boat["type"]["board"])
		yield(_go(at), "completed")
		var p = world.pastimes
		check(world.player.global_translation.distance_to(at) < 1.5, "%s: the pier carries the player" % boat["type"]["id"])
		check(p.prompt() == Transit.WORDS["boat"], "%s: it can be boarded (%s)" % [boat["type"]["id"], p.prompt()])
		p.interact()
		var waited = 0
		while p.kind == "wait_boat" and waited < 60 * 45:
			waited += 1
			yield(get_tree(), "physics_frame")
		check(p.kind == "boat", "it comes after %d s" % (waited / 60))
		yield(_wait(360), "completed")
		yield(_shot("boat%d" % i), "completed")
		p.interact()
		if i == 1 and boats.size() > 1:
			p.interact()
		waited = 0
		var lowest = INF
		while p.kind == "boat" and waited < 60 * 240:
			waited += 1
			if waited % 20 == 0:
				var here = boat["body"].global_translation
				lowest = min(lowest, world.config["water_level"] - world.terrain.height_at(here.x, here.z))
			yield(get_tree(), "physics_frame")
		check(p.kind == "" and world.player.global_translation.distance_to(at) < 4.0, "back at the pier after %d s" % (waited / 60))
		check(lowest > 0.5, "always with water under the keel (%.1f)" % lowest)
	yield(get_tree(), "physics_frame")


func _abroad(by: String):
	var at = null
	if by == "ship":
		check(world.harbour != null, "there is a harbour")
		at = world.harbour.gangway()
		yield(_go(world.harbour.door()), "completed")
		check(world.pastimes.prompt() == Transit.WORDS["ship"], "the terminal offers the cruise ship (%s) %s" % [world.pastimes.prompt(), world.player.global_translation])
	else:
		for object in world.objects.objects.values():
			if object.state["item"] == "airport_terminal":
				at = object.global_transform.xform(Vector3(0, 0, 7.4))
	yield(_go(at), "completed")
	yield(_shot(by), "completed")
	var p = world.pastimes
	check(p.prompt() == Transit.WORDS[by], "%s: offered (%s) at %s" % [by, p.prompt(), world.player.global_translation])
	p.interact()
	yield(_wait(4), "completed")
	check(world.hud.overlay is CountryPicker, "%s: the countries are shown" % by)
	yield(_shot(by + "_pick"), "completed")
	if not world.hud.overlay is CountryPicker:
		return
	var open = 0
	for button in U.buttons(world.hud.overlay.column):
		open += int(not button.disabled)
	check(open >= 24, "%s: all other countries can be reached (%d)" % [by, open])
	# The last step would leave this scene, so the test stops just before it.
	world.hud._on_ticket("XX", by)
	check(p.kind == by, "%s: it leaves" % by)
	var before = world.player.global_translation
	yield(_wait(300), "completed")
	yield(_shot(by + "_leaves"), "completed")
	check(before.distance_to(world.player.global_translation) > 8.0, "%s: the player travels with it (%.0f m)" % [by, before.distance_to(world.player.global_translation)])
	p.stop()
	world.harbour.ship.transform = world.harbour.berth(world.config["water_level"])
	St.arrive_by = by
	world._arrive()
	yield(_wait(20), "completed")
	check(world.player.global_translation.distance_to(at) < 32.0 and St.arrive_by == "", "%s: whoever arrives stands there too" % by)
	yield(_shot(by + "_arrive"), "completed")


func _drives():
	var items = world.objects.catalog.items
	for id in ["drive_bicycle", "drive_bus"]:
		check(items.has(id), "%s can be placed and driven" % id)
