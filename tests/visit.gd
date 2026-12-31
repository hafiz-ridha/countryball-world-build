extends Node
## Run: godot --no-window --fixed-fps 60 --path . res://tests/visit.tscn -- JP PS
## Opens each country from the globe the way a player does: press its button, then
## the accept button. The loading picture must come, and then a world to walk in.

var failures: int = 0
var _said = ""


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "VisitSaves" + str((str(OS.get_process_id()) + "_" + str(OS.get_unix_time())))
	U.remove("user://%s/settings.json" % SaveManager.root)
	get_parent().call_deferred("remove_child", self)
	get_tree().root.call_deferred("add_child", self)
	call_deferred("_run", get_tree())


func _run(tree):
	St.globe__title_seen = true
	tree.current_scene = null
	var wanted = []
	for country in Countries.all():
		if country["id"] in OS.get_cmdline_args():
			wanted.append(country)
	if wanted.empty():
		wanted = Countries.all()
	for country in wanted:
		for suffix in ["", ".bak"]:
			U.remove("user://%s/%s/slot_1.json%s" % [SaveManager.root, country["id"], suffix])
		if "hop" in OS.get_cmdline_args() and tree.current_scene is CountryWorld:
			# From one country straight to the next, by the list in the menu.
			tree.current_scene.hud.open_menu()
			tree.current_scene.hud._open_screen("countries")
			yield(tree, "idle_frame")
			tree.current_scene.hud.overlay._pick(country["id"])
			var co = _arrive(tree, country, false)
			if co is GDScriptFunctionState:
				co = yield(co, "completed")
			if not co:
				break
			continue
		Countries.go_to_globe(tree)
		for _i in 200:
			yield(tree, "idle_frame")
			if tree.current_scene is Globe:
				break
		for _i in 5:
			yield(tree, "idle_frame")
		var globe = tree.current_scene
		if not globe is Globe:
			_check(false, "%s: the globe opens" % country["id"])
			break
		globe._chips[country["id"]].emit_signal("pressed")
		yield(tree, "idle_frame")
		_check(globe.chosen["id"] == country["id"], "%s: its button chooses it" % country["id"])
		var press = InputEventAction.new()
		press.action = "ui_accept"
		press.pressed = true
		Input.parse_input_event(press)
		var there = _arrive(tree, country, true)
		if there is GDScriptFunctionState:
			there = yield(there, "completed")
		if not there:
			break
	U.remove("user://%s/settings.json" % SaveManager.root)
	print("visit: %d failed" % failures)
	tree.quit(failures)


func _arrive(tree, country, pressed: bool):
	if true:
		var loading = false
		var world = null
		for _i in 2400:
			yield(tree, "idle_frame")
			var now = tree.current_scene
			if now != null and now.get_script() != null and now.get_script().resource_path.ends_with("loading.gd"):
				loading = loading or now._picture != null and now._picture.words != ""
			if now is CountryWorld and now._built and not tree.paused:
				world = now
				break
		if pressed:
			var press = InputEventAction.new()
			press.action = "ui_accept"
			press.pressed = false
			Input.parse_input_event(press)
		_check(tree.root.get_node_or_null("TravelCover") == null, "%s: the cover is gone" % country["id"])
		_check(loading, "%s: the loading picture shows" % country["id"])
		_check(world != null and world.config["id"] == country["id"], "%s: the world opens" % country["id"])
		if world == null:
			return false
		for _i in 90:
			yield(tree, "physics_frame")
		var at = world.player.global_translation
		_check(at.y > -2.0 and at.y < 30.0 and world.objects.objects.size() > 100 and world.npcs.brains.size() > 3, "%s: with ground, a town and residents" % country["id"])
	return true


func _check(condition: bool, label: String):
	failures += int(not condition)
	print(("ok    " if condition else "FAIL  ") + label)
