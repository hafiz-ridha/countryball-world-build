extends Node
## Is there room for the landmark in the town as it stands at the start?
##   godot --no-window --path . res://tests/room.tscn -- ZA


func _ready():
	SaveManager.root = "TestRoom%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	var world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	var spots = []
	if not world.landmarks.is_fixed():
		var id = world.landmarks.id()
		for x in range(-64, 65, 2):
			for z in range(-64, 33, 2):
				var state = WorldObjects.make_state(id, world.objects.snap(id, Vector3(x, 0, z), 0.0, true), 0.0, 0)
				if world.objects.problem_with(state) == "":
					spots.append(Vector2(x, z))
		print("%s  %s has %d places for %s %s" % ["ok  " if spots.size() > 0 else "FAIL", world.config["id"], spots.size(), id, spots.slice(0, 3)])
	get_tree().quit(int(spots.empty() and not world.landmarks.is_fixed()))
