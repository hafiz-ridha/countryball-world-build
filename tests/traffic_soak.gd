extends Node
## Run: godot --headless --fixed-fps 60 --path . res://tests/traffic_soak.tscn -- <layout> <seed> [MY]
## Layouts: starter, plaza, stub, ladder. Five simulated minutes; checks that
## traffic keeps moving, stays on the road and never drives through anything.

var world
func _ready():
	OS.vsync_enabled = false
	var args = TestCountry.args()
	var layout = args[0] if args.size() > 0 else "starter"
	var run = args[1].to_int() if args.size() > 1 else 1
	SaveManager.root = "TrafficSoak_%s_%d" % [layout, run]
	world = TestCountry.create()
	add_child(world)
	seed(run)
	world.player.teleport(Vector3(30, 0.1, 15))
	if layout != "starter":
		world.objects.load_from(_layout(layout))
	yield(get_tree(), "physics_frame")
	yield(get_tree(), "physics_frame")

	var traffic = world.traffic
	var driving = OS.has_environment("DRIVE")
	if driving:
		for uid in world.objects.objects:
			if world.objects.catalog.items[world.objects.objects[uid].state["item"]].has("drive"):
				world.pastimes.start(world.objects.objects[uid])
				print("ride ", world.pastimes.kind, " building ", world.building, " ", world.objects.objects[uid].state)
				world.pastimes.ride.rescue()
				break
		print("driving: ", world.pastimes.kind)
		Input.action_press("zoom_in")
	var overlaps: int = 0
	var off_road: int = 0
	var hits: int = 0
	var ran_red: int = 0
	var halts: int = 0
	var parked: int = 0
	var longest_wait: float = 0.0
	var last_tile = {}
	var struck: int = 0
	var shut: int = 0
	for i in int(OS.get_environment("FRAMES") if OS.has_environment("FRAMES") else 18000):
		yield(get_tree(), "physics_frame")
		if driving and i % 40 == 0:
			Input.action_release("move_left")
			Input.action_release("move_right")
			var turn = randf()
			if turn < 0.35:
				Input.action_press("move_left" if turn < 0.17 else "move_right")
		if i % 6 == 0:
			for gate in traffic.crossings.values():
				shut += int(gate.closed)
			for train in traffic.trains:
				for car in train._cars:
					for vehicle in traffic.vehicles:
						if abs(car.global_translation.y - vehicle.global_translation.y) < 1.5 and world.objects._overlap(_car_box(car), _box(vehicle)):
							struck += 1
							if struck < 4:
								print("  struck t=%d %s %s" % [i / 60, vehicle.type["id"], vehicle.global_translation])
		for vehicle in traffic.vehicles:
			var segment = vehicle.route[0]
			var tile: Vector2 = segment["tile"]
			if last_tile.get(vehicle) != tile:
				last_tile[vehicle] = tile
				if traffic.roads.is_exclusive(tile) and not vehicle.held.has(tile):
					ran_red += 1
			if vehicle._blocker == null:
				longest_wait = max(longest_wait, vehicle.blocked_time)
			if i % 6 != 0:
				continue
			if segment.has("stop_at") and vehicle.speed < 0.05 and segment["stop_at"] - vehicle.along < 0.3:
				if traffic.roads.is_parking(tile): parked += 1
				else: halts += 1
			if not traffic.roads.tiles.has(RoadNetwork.to_tile(vehicle.global_translation)):
				off_road += 1
			for other in traffic.vehicles:
				if other.get_instance_id() > vehicle.get_instance_id() and _overlap(vehicle, other):
					overlaps += 1
					if overlaps <= 4:
						print("  overlap t=%d %s %s / %s %s" % [i / 60, vehicle.type["id"], vehicle.route[0], other.type["id"], other.route[0]])
			for character in traffic.characters:
				if not (character is CountryballCharacter) or character.simplified:
					continue
				var local = vehicle.global_transform.affine_inverse() * character.global_translation
				if abs(local.x) < vehicle.width * 0.5 and abs(local.z) < vehicle.length * 0.5 and local.y < 0.5:
					hits += 1
	print("train through vehicles %d, gates closed %d samples" % [struck, shut])
	var least = INF
	for vehicle in traffic.vehicles:
		least = min(least, vehicle.travelled)
	var calls = []
	for train in traffic.trains:
		calls.append(train.visited)
	print("%s/%d: %d vehicles, least %.0f m, longest wait %.0f s, overlaps %d, off road %d, inside a character %d, unreserved junctions %d, halt samples %d, parked samples %d, rescues %d, trains %s" % [
			layout, run, traffic.vehicles.size(), least, longest_wait, overlaps, off_road, hits, ran_red, halts, parked, traffic.rescues, calls])
	get_tree().quit()


func _overlap(a, b):
	return world.objects._overlap(_box(a), _box(b))


func _box(v):
	var result: Array = []
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p = v.global_transform * Vector3(corner.x * v.width * 0.45, 0, corner.y * v.length * 0.45)
		result.append(Vector2(p.x, p.z))
	return result


func _layout(layout: String):
	var cells: Array = []
	match layout:
		"plaza":
			for x in range(-4, 5):
				for y in range(-3, 3):
					cells.append(Vector2(x, y))
		"stub":
			for x in range(-3, 4):
				cells.append(Vector2(x, 0))
		"ladder":
			for x in range(-8, 9):
				cells.append(Vector2(x, 0))
				cells.append(Vector2(x, 2))
				if x % 2 == 0:
					cells.append(Vector2(x, 1))
	var result = []
	for cell in cells:
		result.append(WorldObjects.make_state("avenue", RoadNetwork.center(cell), 0, 0))
	return result


func _car_box(car):
	var result: Array = []
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var p = car.global_transform * Vector3(corner.x * 0.8, 0, corner.y * 2.6)
		result.append(Vector2(p.x, p.z))
	return result
