extends Node
## Run in a window: godot --path . res://tests/menus.tscn -- MY
## Pictures of the menus to tests/output/menu_<name>.png.

var globe


func _ready():
	SaveManager.root = "MenuSaves"
	GameInput.set_layout(GameInput.Layout.SWITCH)
	GameInput.using_gamepad = true
	U.make_dir("res://tests/output")
	SaveManager.set_setting("country", TestCountry.id())
	SaveManager.set_setting("guide_ID", {"facts": [1, 2, 3], "done": ["visited", "swing", "landmark"]})
	for step in [["", {}], ["_en", {"language": "en"}], ["_big", {"text_size": 1.25, "contrast": true}]]:
		SaveManager.set_setting("language", "id")
		for key in step[1]:
			SaveManager.set_setting(key, step[1][key])
		Lang.use()
		UiTheme.use_settings()
		St.globe__title_seen = true
		globe = load("res://scenes/globe/globe.tscn").instance()
		add_child(globe)
		var title = globe._title
		globe.show_title(true)
		yield(_shot("title" + step[0]), "completed")
		title._show(title._settings)
		for page in 4:
			title._sheet._open(page)
			if step[0] == "" or page == 3 or page == 1:
				yield(_shot("set%d%s" % [page, step[0]]), "completed")
		title._show(title._help)
		yield(_shot("help" + step[0]), "completed")
		title._show(title._buttons)
		for kind in ["avatar", "passport", "worlds"]:
			title._open(kind)
			if kind == "avatar":
				var wardrobe = title._screen.get_child(title._screen.get_child_count() - 1)
				wardrobe._show_tab("outfit")
			yield(_shot(kind + step[0]), "completed")
			title._screen.emit_signal("closed")
		globe.show_title(false)
		yield(_shot("globe" + step[0], 90), "completed")
		globe.queue_free()
		yield(get_tree(), "idle_frame")
	get_tree().quit()


func _shot(name_now: String, frames = 24):
	for i in frames:
		yield(get_tree(), "idle_frame")
	yield(VisualServer, "frame_post_draw")
	U.snap(get_viewport()).save_png("res://tests/output/menu_%s.png" % name_now)
