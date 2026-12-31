extends Node
## The second player as a builder, quarters, kept worlds, the album, the
## passport, the settings and the wardrobe of the main menu.
##   godot --path . res://tests/extras.tscn -- MY

var failures = 0
var checks = 0
var world


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestExtras" + TestCountry.id()
	St.platform_files_folder = "user://TestExtras" + TestCountry.id() + "/photos"
	_wipe("user://TestExtras" + TestCountry.id())
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	yield(_wait(20), "completed")
	yield(_together(), "completed")
	yield(_zones(), "completed")
	yield(_horn_and_photo(), "completed")
	_kept_worlds()
	yield(_screens(), "completed")
	remove_child(world)
	world.queue_free()
	yield(_menu(), "completed")
	print("%d checks, %d failed" % [checks, failures])
	_wipe("user://TestExtras" + TestCountry.id())
	get_tree().quit(failures)


func check(ok, what: String):
	checks += 1
	failures += int(not ok)
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")


func _press(action: String):
	for on in [true, false]:
		var event = InputEventAction.new()
		event.action = action
		event.pressed = on
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		yield(get_tree(), "physics_frame")
		yield(get_tree(), "physics_frame")


func _together():
	GameInput.set_second(7)
	GameInput.emit_signal("second_joined")
	yield(_wait(5), "completed")
	check(world.player2 != null, "a second player joins")
	var first = GameInput._device
	yield(_press("build_toggle_2"), "completed")
	check(world.building and world.second_builds, "the second player opens the building tools")
	check(GameInput._device == 7 and GameInput.second == first, "the controllers have changed places")
	check(world.controller2.character == world.player and world.controller2.enabled and not world.controller.enabled, "the first player can walk on")
	var before = world.player.global_translation
	Input.action_press("move_left_2")
	yield(_wait(30), "completed")
	Input.action_release("move_left_2")
	check(before.distance_to(world.player.global_translation) > 0.6, "and does")
	world.set_building(false)
	yield(_wait(3), "completed")
	check(not world.second_builds and GameInput.second == 7 and world.controller.character == world.player and world.controller2.character == world.player2, "afterwards all is as before")
	world.build_second()
	GameInput.set_second(-1)
	world._on_second_left()
	yield(_wait(3), "completed")
	check(world.player2 == null and not world.building and world.controller.character == world.player and world.controller.enabled, "leaving while building is safe")


func _zones():
	world.set_building(true)
	var b = world.builder
	b.toggle_area()
	b.district.press(Vector3(-20, 0, -10))
	b.district.press(Vector3(-4, 0, 6))
	b.next_color()
	check(world.zones.list.size() == 1 and world.zones.at(Vector3(-10, 0, 0))["kind"] == "homes", "a marked area gets a name")
	b.next_color()
	check(world.zones.at(Vector3(-10, 0, 0))["kind"] == "market" and world.zones.list.size() == 1, "and another one")
	for i in Zones.KINDS.size() - 1:
		b.next_color()
	check(world.zones.list.empty(), "after the last name it has none")
	b.next_color()
	b.cancel()
	world.set_building(false)
	world.zones.load_from([{"kind": "x", "area": [0, 0, 1, 1]}, {"area": 3}, 5, {"kind": "park", "area": [0, 0, 8, 8]}])
	check(world.zones.list.size() == 1, "strange quarters of a save are left out")
	yield(_wait(3), "completed")


func _horn_and_photo():
	var brain = world.npcs.brains[0]
	brain.interrupt()
	world.npcs.hear_horn(brain.character.global_translation + Vector3(2, 0, 0))
	check(brain.activity == "look", "a resident looks up at a horn")
	if not world.landmarks.is_fixed():
		var id = world.landmarks.id()
		var done = false
		for x in range(-60, 61, 2):
			for z in range(-50, 24, 2):
				if not done:
					var state = WorldObjects.make_state(id, world.objects.snap(id, Vector3(x, 0, z), 0.0, true), 0.0, 0)
					if world.objects.problem_with(state) == "":
						world.objects.edit(0, state)
						done = true
		yield(_wait(3), "completed")
		var plan = world.npcs._plan("photo", brain)
		check(done and plan.has("steps"), "residents take pictures at the landmark (stands %s, at %s)" % [done, world.objects.objects[world.landmarks.uid].translation if done else null])
	world.npcs.flash(brain.character)
	yield(_wait(20), "completed")
	check(not world.npcs._flash.visible, "the flash goes out")


func _kept_worlds():
	var id = world.config["id"]
	check(world.save(), "the world is saved")
	check(typeof(SaveManager.load_world(id, world.slot).get("zones")) == TYPE_ARRAY, "with its quarters")
	SaveManager.keep_backup(id, world.slot)
	SaveManager.keep_backup(id, world.slot)
	check(SaveManager.backups(id, world.slot).size() == 1, "the same world is kept once")
	for i in 4:
		world._played += 100.0
		world.save()
		SaveManager.keep_backup(id, world.slot)
	check(SaveManager.backups(id, world.slot).size() == 3, "three visits are kept")
	check(SaveManager.use_backup(id, world.slot, 3) and SaveManager.backups(id, world.slot).size() == 3, "an older one comes back")


func _screens():
	var photo = PhotoMode.new(world)
	world.hud.open_overlay(photo)
	yield(_wait(4), "completed")
	yield(_press("build_grid"), "completed")
	check(world.camera_rig.tilt == 5.0, "the camera leans")
	photo.take()
	yield(_wait(8), "completed")
	photo.close()
	yield(_wait(4), "completed")
	check(world.camera_rig.tilt == 0.0, "and stands straight again")
	world.hud._open_screen("album")
	yield(_wait(4), "completed")
	var album = world.hud.overlay
	check(album._all.size() == 1 and album._filters.size() == 3, "the album knows the country of the photo")
	album._open(album._files[0])
	album._rename()
	album._mark()
	check(AlbumScreen.about(album._shown).get("best") == true and AlbumScreen.about(album._shown)["title"] != "", "a photo gets a title and a mark")
	album.close()
	album._next_filter()
	check(album._files.size() == 1, "marked photos are found")
	album.close()
	yield(_wait(4), "completed")
	world.hud._open_screen("settings")
	yield(_wait(4), "completed")
	var page = null
	for child in world.hud.overlay.column.get_children():
		if child is SettingsPage:
			page = child
	for button in page._choices:
		var choice = page._choices[button]
		page._choose(choice[0], choice[1])
		if not page._is_chosen(choice[0], choice[1]):
			check(false, "setting %s %s holds" % choice)
	check(true, "%d settings can be chosen" % page._choices.size())
	for size in [page.rect_size, world.hud.overlay.column.get_parent().rect_size]:
		check(size.x < 1240 and size.y < 700, "the settings fit the screen %s" % size)
	for entry in [["language", "id"], ["text_size", 1.0], ["contrast", false], ["buttons", 0], ["density", "normal"], ["volume", 0.0]]:
		page._choose(entry[0], entry[1])
	world.hud.overlay.close()
	yield(_wait(4), "completed")


func _menu():
	SaveManager.set_setting("country", TestCountry.id())
	St.globe__title_seen = true
	var globe = load("res://scenes/globe/globe.tscn").instance()
	add_child(globe)
	yield(_wait(4), "completed")
	var title = globe._title
	for kind in ["passport", "avatar", "worlds", "album"]:
		title._open(kind)
		yield(_wait(4), "completed")
		if kind == "avatar":
			var room = title._screen
			var wardrobe = room.get_child(room.get_child_count() - 1)
			wardrobe._use(AvatarLibrary.presets(TestCountry.id())[1])
			wardrobe._like()
			check(wardrobe._liked().size() == 1, "a look becomes a favourite")
			wardrobe._show_tab("liked")
			check(wardrobe._grid.get_child_count() == 1, "and stands on its own page")
			wardrobe.close()
			yield(_wait(2), "completed")
			check(SaveManager.load_settings()["next_looks"].has(TestCountry.id()), "the look waits for the world")
		elif kind == "worlds":
			var manager = title._screen
			check(manager._actions.get_child_count() >= 8, "kept worlds are offered")
			manager.close()
		else:
			title._screen.close()
		yield(_wait(2), "completed")
		check(title._screen == null and title.visible and globe.visible, "back from %s" % kind)
	globe.queue_free()
	yield(_wait(2), "completed")


func _wipe(path: String):
	for file in U.files_at(path):
		U.remove(path.plus_file(file))
	for folder in [TestCountry.id(), "photos"]:
		if path == "user://TestExtras" + TestCountry.id():
			_wipe(path.plus_file(folder))
