extends SceneTree
func _initialize():
	for f in OS.get_cmdline_args():
		if f.begins_with("res://scripts") or f.begins_with("res://tests"):
			var s = load(f)
			if s == null or not s.can_instance():
				print("BAD ", f)
	quit()
