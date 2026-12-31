extends Node
## Run in a window: godot --path . res://tests/scenes.tscn -- ID
## Pictures of the new screens and activities, as the console shows them.

var world
var id = TestCountry.id()


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "SceneSaves" + id
	SaveManager.set_setting("language", OS.get_environment("SPEAK") if OS.has_environment("SPEAK") else "id")
	Lang.use()
	world = TestCountry.create()
	world.pause_mode = PAUSE_MODE_STOP
	add_child(world)
	while not world._built or get_tree().paused:
		yield(get_tree(), "idle_frame")
	world.life.clock.set_time(1, 9.5)
	world.life.clock.running = false
	world.life.weather.automatic = false
	world.life.weather.set_kind("sunny", true)
	GameInput.set_layout(GameInput.Layout.SWITCH)
	GameInput.using_gamepad = true
	U.make_dir("res://tests/output")
	yield(_shot("play", 150), "completed")
	# Drive.
	for uid in world.objects.objects:
		var object = world.objects.objects[uid]
		if world.objects_catalog().items[object.state["item"]].has("drive"):
			world.pastimes.start(object)
			break
	Input.action_press("zoom_in")
	yield(_shot("drive", 40), "completed")
	Input.action_release("zoom_in")
	world.pastimes.stop()
	for kind in ["swing", "football_pitch", "see_saw", "fishing_pond"]:
		var spot = WorldObjects.make_state(kind, Vector3(4, 0, 24), 0, 0)
		if world.objects_catalog().items.has(kind) and kind != "football_pitch":
			world.objects.edit(0, spot)
		for uid in world.objects.objects:
			var object = world.objects.objects[uid]
			if object.state["item"] == kind:
				world.player.teleport(object.translation + Vector3(0, 0.1, 2))
				world.camera_rig.yaw = 0.6
				world.pastimes.start(object)
				yield(_shot(kind, 70), "completed")
				world.pastimes.stop()
				break
	GameInput.set_second(1)
	GameInput.emit_signal("second_joined")
	yield(_shot("two", 60), "completed")
	GameInput.set_second(-1)
	GameInput.emit_signal("second_left")
	world.hud.open_overlay(Wardrobe.new(world))
	yield(_shot("wardrobe", 40), "completed")
	world.hud.overlay._show_tab("head")
	yield(_shot("hats", 20), "completed")
	world.hud.overlay.close()
	world.hud.open_menu()
	yield(_shot("menu", 6), "completed")
	for kind in ["worlds", "guide", "settings", "album"]:
		world.hud._open_screen(kind)
		yield(_shot(kind, 8), "completed")
		world.hud.close_overlay()
	world.set_building(true)
	yield(_shot("build", 60), "completed")
	world.hud._show_category("shops")
	world.hud._cycle_item(1)
	yield(_shot("place", 20), "completed")
	world.builder.cancel()
	world.builder.toggle_area()
	world.builder.district.press(Vector3(-70, 0, -31))
	world.builder.district.press(Vector3(-51, 0, -1))
	world.camera_rig.global_translation = Vector3(-60, 0, -14)
	yield(_shot("area", 40), "completed")
	get_tree().quit()


func _shot(name_now: String, frames: int):
	for i in frames:
		yield(get_tree(), "idle_frame")
	yield(VisualServer, "frame_post_draw")
	U.snap(get_viewport()).save_png("res://tests/output/%s_s_%s.png" % [id, name_now])
