extends Node
## Run: godot --no-window --path . res://tests/shown.tscn -- JP
## Lists the big parts of a country that stay hidden after it opened. A console
## opens a country in steps, so run it with and without STAGED=1 and compare.


func _ready():
	SaveManager.root = "ShownSaves%s%s" % [TestCountry.id(), Guard.staged]
	seed(3)
	var world = TestCountry.create()
	add_child(world)
	while not world._built or get_tree().paused:
		yield(get_tree(), "idle_frame")
	world.life.clock.set_time(1, 9.5)
	world.life.clock.running = false
	world.life.weather.automatic = false
	world.life.weather.set_kind("sunny", true)
	for i in 150:
		yield(get_tree(), "idle_frame")
	for part in [world] + world.get_children():
		_list(part, world, 0)
	get_tree().quit()


func _list(node, world, depth):
	if node is Spatial and not node.visible:
		print("hidden ", str(world.get_path_to(node)).replace("@", ""))
		return
	if depth < 2:
		for child in node.get_children():
			_list(child, world, depth + 1)
