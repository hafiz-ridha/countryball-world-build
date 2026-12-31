extends Node
## How far every animal of a country walks in a hundred seconds by day.
##   godot --no-window --fixed-fps 60 --path . res://tests/herd.tscn -- SA


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestHerd%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	var world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	world.life.weather.automatic = false
	var failures = 0
	var way = {}
	var last = {}
	var states = {}
	for i in 6000:
		yield(get_tree(), "physics_frame")
		for animal in world.life.animals.animals:
			var at = animal.global_translation
			way[animal] = way.get(animal, 0.0) + at.distance_to(last.get(animal, at))
			last[animal] = at
			if not states.has(animal):
				states[animal] = {}
			states[animal][animal.state] = states[animal].get(animal.state, 0) + 1
	for animal in way:
		var fine = way[animal] > 3.0
		failures += int(not fine)
		print("%s  %s walks %.0f m at %s, free %s, %s" % ["ok  " if fine else "FAIL", animal.name, way[animal], animal.global_translation, world.npcs.nav.is_free(animal.global_translation), states[animal]])
	print("%s herd: %d failed" % [world.config["id"], failures])
	get_tree().quit(failures)
