extends Node
## Run: godot --headless --fixed-fps 60 --path . res://tests/travel.tscn
## Goes from country to country through the real menu action and checks that
## each world is kept and only one is loaded. Exit code: failed checks.

var failures: int = 0


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TravelSaves"
	for country in Countries.all():
		for suffix in ["", ".bak"]:
			U.remove("user://TravelSaves/%s/slot_1.json%s" % [country["id"], suffix])
	U.remove("user://TravelSaves/settings.json")
	# Step out of the running scene, which is about to change.
	get_parent().call_deferred("remove_child", self)
	get_tree().root.call_deferred("add_child", self)
	call_deferred("_run", get_tree())


func _run(tree):
	tree.current_scene = null
	tree.change_scene(Countries.LOADER)
	var co1 = _arrive(tree)
	if co1 is GDScriptFunctionState:
		co1 = yield(co1, "completed")
	var world = co1
	_check(world.config["id"] == "ID", "a new player starts in Indonesia")
	world.set_volume(0.35)
	var bench = WorldObjects.make_state("bench", Vector3(-9, 0, 12.5), 0, 0)
	world.objects.edit(0, bench)
	var kept = JSON.print(world.objects.to_save())
	var nodes = {}
	for lap in 3:
		for id in ["MY", "SA", "ID"]:
			world.hud.open_menu()
			world.hud._choose("country", id)
			var co2 = _arrive(tree)
			if co2 is GDScriptFunctionState:
				co2 = yield(co2, "completed")
			world = co2
			_check(world.config["id"] == id and not tree.paused, "travel to %s" % world.config["name"])
			_check(_worlds(tree.root) == 1, "only one world is loaded")
			_check(is_equal_approx(world.volume(), 0.35), "settings are kept")
			if id == "ID":
				_check(JSON.print(world.objects.to_save()) == kept, "Indonesia is as it was left")
			for i in 30:
				yield(tree, "physics_frame")
			var count = Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
			nodes[id] = nodes.get(id, []) + [int(count)]
	print("      nodes per visit: ", nodes, ", orphans ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	_check(U.absi(nodes["MY"][2] - nodes["MY"][1]) < 60 and U.absi(nodes["SA"][2] - nodes["SA"][1]) < 60 and U.absi(nodes["ID"][2] - nodes["ID"][1]) < 60, "worlds do not pile up in memory")
	_check(Countries.current()["id"] == "ID", "the last country is remembered")
	SaveManager.set_setting("country", "??")
	_check(Countries.current()["id"] == "ID", "an unknown country falls back to the first")
	Countries.travel("ID", tree)
	var co3 = _arrive(tree)
	if co3 is GDScriptFunctionState:
		co3 = yield(co3, "completed")
	world = co3
	var whole = SaveManager.storage
	SaveManager.storage = Full.new()
	world.travel("JP")
	for i in 20:
		yield(tree, "idle_frame")
	_check(is_instance_valid(world) and tree.current_scene == world, "a world that cannot be saved is not lost at once")
	world.travel("JP")
	co3 = _arrive(tree)
	if co3 is GDScriptFunctionState:
		co3 = yield(co3, "completed")
	_check(co3 != null and co3.config["id"] == "JP", "but asking again leads on")
	SaveManager.storage = whole
	print("travel: %d failed" % failures)
	tree.quit(failures)


func _arrive(tree):
	for i in 900:
		yield(tree, "physics_frame")
		if tree.current_scene is CountryWorld and i > 5 and tree.current_scene._built and not tree.paused:
			yield(tree, "physics_frame")
			return tree.current_scene
	_check(false, "arrived within fifteen seconds")
	return null


func _check(condition: bool, label: String):
	failures += int(not condition)
	print(("ok    " if condition else "FAIL  ") + label)


func _worlds(node):
	var found = int(node is CountryWorld)
	for child in node.get_children():
		found += _worlds(child)
	return found


## Storage that takes nothing, like a full memory card.
class Full extends SaveStorage:
	func write(_path: String, _text: String):
		return false
