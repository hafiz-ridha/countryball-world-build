extends Node
## Run: godot --no-window --path . res://tests/harbour_size.tscn -- JP
## Vertices of the harbour with its ship.


func _ready():
	SaveManager.root = "ShownSaves"
	var world = TestCountry.create()
	add_child(world)
	while not world._built or get_tree().paused:
		yield(get_tree(), "idle_frame")
	print("harbour ", _count(world.harbour) if world.harbour != null else 0)
	get_tree().quit()


func _count(node):
	var total = 0
	if node is MeshInstance and node.mesh != null and node.is_visible_in_tree():
		for i in node.mesh.get_surface_count():
			total += node.mesh.surface_get_array_len(i)
	for child in node.get_children():
		total += _count(child)
	return total
