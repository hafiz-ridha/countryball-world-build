extends Node
## Things of road works stand on the road, and traffic goes round by another way.
##   godot --no-window --fixed-fps 60 --path . res://tests/roadwork.tscn -- JP [shots]

const ITEMS = ["traffic_cone", "barrier", "bollards", "signpost", "roadwork_barrier", "roadwork_sign", "roadwork_arrow", "roadwork_hole", "zebra_lights"]
var failures = 0
var checks = 0
var world


func check(ok, what: String):
	checks += 1
	failures += int(not ok)
	if not ok:
		print("FAIL  ", what)


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestRoadwork%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	seed(5)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	yield(_wait(20), "completed")
	var objects = world.objects
	var roads = world.traffic.roads
	# Straight stretches well inside the town, where cars really come by.
	var straight = []
	for tile in roads.tiles:
		var links = roads.links_of(tile)
		if roads.tiles[tile]["kind"] == "avenue" and not roads.tiles[tile].has("open") and links.size() == 2 and RoadNetwork.opposite(links[0]) == links[1] and not roads.is_exclusive(tile):
			straight.append(tile)
	check(straight.size() > 4, "there are straight roads (%d)" % straight.size())
	var rail = objects.kinds_of("rail_crossing")
	for item in ITEMS:
		var fits = 0
		for tile in straight:
			var at = objects.snap(item, RoadNetwork.center(tile) + Vector3(1, 0, 0), 0, false)
			fits += int(objects.problem_with(WorldObjects.make_state(item, at, 0, 0)) == "")
		check(fits > straight.size() / 2, "%s may stand on the road (%d of %d)" % [item, fits, straight.size()])
		if not rail.empty():
			var state = WorldObjects.make_state(item, objects.objects[rail[0]].translation, 0, 0)
			check(objects.problem_with(state) != "", "%s not on the rails" % item)
	check(objects.problem_with(WorldObjects.make_state("bench", RoadNetwork.center(straight[0]), 0, 0)) != "", "a bench still not")
	# On the middle line and at the kerb nobody minds.
	var cars = world.traffic.vehicles.size()
	var count = roads.tiles.size()
	var tile = straight[straight.size() / 2]
	var across = Vector3(1, 0, 0) if 0 in roads.links_of(tile) else Vector3(0, 0, 1)
	var turn = 0 if across.x > 0.5 else 90
	objects.edit(0, WorldObjects.make_state("traffic_cone", RoadNetwork.center(tile), 0, 0))
	yield(_wait(5), "completed")
	check(roads.closed.empty() and roads.links_of(tile).size() == 2, "a cone on the line in the middle leaves both lanes open")
	objects.edit(objects.last_uid(), {})
	var picture = world.traffic._layout
	objects.edit(0, WorldObjects.make_state("roadwork_barrier", RoadNetwork.center(tile), turn, 0))
	var fence = objects.last_uid()
	yield(_wait(5), "completed")
	check(roads.closed.has(tile) and roads.closed.size() == 1 and roads.tiles.size() == count, "a fence closes just this tile %s" % [roads.closed.keys()])
	if "shots" in OS.get_cmdline_args():
		for i in ITEMS.size():
			var other = straight[(straight.size() / 2 + 1 + i / 3) % straight.size()]
			var at = RoadNetwork.center(other) + across * (-1.3 + (i % 3) * 1.3)
			objects.edit(0, WorldObjects.make_state(ITEMS[i], at, turn, 0))
		var camera = Camera.new()
		add_child(camera)
		camera.look_at_from_position(RoadNetwork.center(tile) + Vector3(7, 7, 9), RoadNetwork.center(tile) + Vector3(0, 0, 0), Vector3.UP)
		camera.current = true
		yield(_wait(30), "completed")
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/roadwork_%s.png" % world.config["id"])
	var inside = 0
	var moved = 0.0
	var stuck = 0.0
	var turned = 0
	for i in 60 * 80:
		yield(get_tree(), "physics_frame")
		for car in world.traffic.vehicles:
			var off = car.global_translation - RoadNetwork.center(tile)
			if roads.closed.has(tile) and i > 5 and abs(off.x) < 1.6 and abs(off.z) < 1.6:
				inside += 1
			moved += car.speed / 60.0
			stuck = max(stuck, car.blocked_time)
			turned += int(car.route[0]["to"] == RoadNetwork.opposite(car.route[0]["from"]) and not roads.is_parking(car.route[0]["tile"]))
	check(inside == 0, "no car drives through the fence (%d)" % inside)
	check(world.traffic.vehicles.size() >= max(cars - 2, 1) and moved > 100.0, "traffic goes on (%d of %d cars, %.0f m, longest wait %.0f s, %d frames turning)" % [world.traffic.vehicles.size(), cars, moved, stuck, turned])
	check(stuck < 45.0, "nobody waits for ever (%.0f s)" % stuck)
	objects.edit(fence, {})
	yield(_wait(5), "completed")
	check("shots" in OS.get_cmdline_args() or roads.closed.empty() and roads.links_of(tile).size() == 2, "taken away, the road is open again")
	print("%s roadwork: %d checks, %d failed, %d cars, longest wait %.0f s, %d frames turning" % [world.config["id"], checks, failures, cars, stuck, turned])
	SaveManager.root = "Saves"
	get_tree().quit(failures)
