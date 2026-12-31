extends Node
## Run: godot --no-window --path . res://tests/pasture.tscn -- ID
## How much of its roaming ground every animal can reach.


func _ready():
	SaveManager.root = "PastureSaves"
	var world = TestCountry.create()
	add_child(world)
	while not world._built or get_tree().paused:
		yield(get_tree(), "idle_frame")
	world.life.clock.set_time(1, 11.0)
	for i in 10:
		yield(get_tree(), "physics_frame")
	seed(1)
	var bad = 0
	for animal in world.life.animals.animals:
		var went = 0
		for i in 60:
			var angle = randf() * TAU
			went += int(animal._go("walk", animal.home + Vector3(cos(angle), 0, sin(angle)) * rand_range(1.0, animal.type["roam"]), "idle"))
			animal._path.clear()
		var far = animal.global_translation.distance_to(animal.home)
		bad += int(went < 12)
		print("%s %s: %d of 60 walks, %.1f m from home%s" % [TestCountry.id(), animal.type["id"], went, far, "  FAIL" if went < 12 else ""])
		if went < 25:
			var best = _room(world, animal, animal.home)
			var place = animal.home
			for x in range(-60, 61, 4):
				for z in range(-40, 25, 4):
					var at = Vector3(x + 0.5, 0, z + 0.5)
					if at.distance_to(animal.home) < 45.0 and at.distance_to(Vector3(0, 0, 9)) > 7.0:
						var room = _room(world, animal, at) - at.distance_to(animal.home) * 0.004
						if room > best + 0.05:
							best = room
							place = at
			if place != animal.home:
				print("MOVE %s %s %.1f %.1f (%.2f)" % [TestCountry.id(), animal.type["id"], place.x, place.z, best])
	# Boats keep to water that is deep enough.
	for boat in world.life.scenery.boats:
		var highest = -INF
		var where = Vector3.ZERO
		for at in boat["curve"].get_baked_points():
			if world.terrain.height_at(at.x, at.z) > highest:
				highest = world.terrain.height_at(at.x, at.z)
				where = at
		bad += int(highest > -1.2)
		print("%s %s: shallowest %.2f at %s%s" % [TestCountry.id(), boat["type"]["id"], highest, where, "  FAIL" if highest > -1.2 else ""])
	get_tree().quit(bad)


## The share of the ground around that is open to it.
func _room(world, animal, at: Vector3):
	var herd = world.life.animals
	if not herd.is_open(at, animal.type):
		return 0.0
	var open = 0
	for i in 24:
		var goal = at + Vector3.FORWARD.rotated(Vector3.UP, i * TAU / 12) * animal.type["roam"] * (0.5 if i < 12 else 0.9)
		var way = herd.route(at, goal, animal.type)
		open += int(not way.empty())
	return open / 24.0
