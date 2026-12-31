extends Node
## Run: godot --headless --fixed-fps 60 --path . res://tests/resident_soak.tscn -- <seed> [MY]
## Five simulated minutes of residents; reports anyone overlapping a building.


func _ready():
	OS.vsync_enabled = false
	var run = TestCountry.args()[0].to_int() if not TestCountry.args().empty() else 1
	seed(run)
	SaveManager.root = "SoakSaves%d" % run
	var world = TestCountry.create()
	add_child(world)
	world.player.teleport(Vector3(30, 0.1, 20))
	# Each seed starts at another hour; the odd ones begin with rain.
	world.life.clock.set_time(1, fmod(5.0 + run * 4.0, 24.0))
	world.life.weather.set_kind("rain" if run % 2 else "sunny", true)
	var seen = {}
	var stray: int = 0
	var bad: int = 0
	for i in int(OS.get_environment("FRAMES") if OS.has_environment("FRAMES") else 18000):
		yield(get_tree(), "physics_frame")
		if i % 15 != 0:
			continue
		for animal in world.life.animals.animals:
			stray += int(not world.npcs.nav.is_free(animal.global_translation) or world.npcs.nav.is_road(animal.global_translation))
		for brain in world.npcs.brains:
			seen[brain.activity] = int(seen.get(brain.activity, 0)) + 1
			var at = brain.character.global_translation
			if world._is_blocked(at):
				bad += 1
				if bad <= 6:
					var near = ""
					for object in world.objects.objects.values():
						if object.translation.distance_to(at) < 7.0 and world.objects.catalog.items[object.state["item"]]["layer"] != "road":
							near += "%s@%s " % [object.state["item"], object.translation]
					print("seed %d t=%d %s %s at %s simplified=%s step=%s path=%s near: %s" % [run, i / 60, brain.profile["name"],
							brain.activity, at, brain.character.simplified, brain._step, U.slice(brain._path, 0, 2), near])
	print("seed %d: %d overlaps, %d stray animals, now %s day %d, %s" % [run, bad, stray, world.life.clock.text(), world.life.clock.day, seen])
	get_tree().quit(U.mini(bad, 1))
