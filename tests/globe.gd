extends Node
## Run: godot --headless --fixed-fps 60 --path . res://tests/globe.tscn
## The globe: choosing, clicking, slots, backups and the way into a world and
## back. With "-- shots" and a window it takes pictures instead.

var failures: int = 0


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "GlobeSaves" + ("C" if GameInput.is_console() else "")
	St.platform_files_folder = "user://" + SaveManager.root + "/exports"
	for country in Countries.all():
		for n in range(1, 4):
			for suffix in ["", ".bak"]:
				U.remove("user://" + SaveManager.root + "/%s/slot_%d.json%s" % [country["id"], n, suffix])
		U.remove("user://" + SaveManager.root + "/%s/last_slot" % country["id"])
	U.remove("user://" + SaveManager.root + "/settings.json")
	U.remove("user://" + SaveManager.root + "/settings.json.bak")
	SaveManager._settings_of = ""
	get_parent().call_deferred("remove_child", self)
	get_tree().root.call_deferred("add_child", self)
	call_deferred("_run", get_tree())


func _run(tree):
	tree.current_scene = null
	Countries.go_to_globe(tree)
	var co7 = _globe(tree)
	if co7 is GDScriptFunctionState:
		co7 = yield(co7, "completed")
	var globe = co7
	_check(globe._cover != null and globe._is_busy(), "the cover picture comes first")
	if "shots" in OS.get_cmdline_args():
		for _i in 30:
			yield(tree, "idle_frame")
		yield(VisualServer, "frame_post_draw")
		U.snap(globe.get_viewport()).save_png("res://tests/output/start.png")
	var cover = globe._cover
	cover._age = 1.0
	var press = InputEventJoypadButton.new()
	press.button_index = JOY_XBOX_B
	press.pressed = true
	cover._input(press)
	_check(cover.leaving and globe._cover == null, "any button leaves it")
	for _i in 60:
		yield(tree, "idle_frame")
	var opened = globe._title.visible and not globe._root.visible
	_check(opened and globe._title._start.has_focus(), "the main menu opens the game")
	var frame = globe.get_viewport().get_visible_rect()
	_check(U.all(globe._title._pages, Cb.new(self, "_fn_globe0", [globe])), "its pages have a size")
	var co8 = _frames(tree, 3)
	if co8 is GDScriptFunctionState:
		co8 = yield(co8, "completed")
	for page in globe._title._pages:
		globe._title._show(page)
		var co9 = _frames(tree, 3)
		if co9 is GDScriptFunctionState:
			co9 = yield(co9, "completed")
		var box = page.get_parent().get_global_rect()
		box.size *= globe._title._side.rect_scale
		_check(frame.encloses(box), "page fits the screen: %s" % box)
	globe._title._show(globe._title._buttons)
	if "shots" in OS.get_cmdline_args():
		var co10 = _shots(tree, globe)
		if co10 is GDScriptFunctionState:
			co10 = yield(co10, "completed")
		tree.quit()
		return
	_check(globe._title._start.text == "Mulai", "a new player starts, not continues")
	globe._title._show(globe._title._help)
	_check(globe._title._help.visible and not globe._title._buttons.visible, "it explains the controls")
	globe._title._show(globe._title._buttons)
	globe._title._globe.emit_signal("pressed")
	_check(globe._root.visible and not globe._title.visible, "and leads to the globe")

	# Controllers.
	_check(GameInput.is_nintendo("Nintendo Switch Pro Controller") and GameInput.is_nintendo("x", "030000007e0500000920000000000000")
			and GameInput.is_nintendo("Pro Controller (STANDARD GAMEPAD Vendor: 057e Product: 2009)") and not GameInput.is_nintendo("Xbox Wireless Controller", "030000005e040000e002000000000000"), "Switch controllers are recognised")
	for turn in [[GameInput.Layout.XBOX, JOY_XBOX_A, JOY_XBOX_X, "LT"], [GameInput.Layout.SWITCH, JOY_XBOX_B, JOY_XBOX_Y, "ZL"], [GameInput.Layout.XBOX, JOY_XBOX_A, JOY_XBOX_X, "LT"]]:
		if GameInput.is_console() and turn[0] != GameInput.Layout.SWITCH:
			continue  # a console always shows its own buttons
		GameInput.set_layout(turn[0])
		var fits: bool = GameInput.label("LT") == turn[3]
		for pair in [["ui_accept", turn[1]], ["jump", turn[1]], ["build_confirm", turn[1]], ["roll", turn[2]]]:
			var events = U.filter(InputMap.get_action_list(pair[0]), Cb.new(self, "_fn_globe1", []))
			fits = fits and events.size() == 1 and events[0].button_index == pair[1]
		_check(fits, "A confirms where it is printed: layout %d" % turn[0])
	_check(U.any(InputMap.get_action_list("ui_accept"), Cb.new(self, "_fn_globe2", [])), "and Enter still works")
	GameInput.set_layout(GameInput.Layout.AUTO)

	_check(ProjectSettings.get_setting("application/run/main_scene") == Countries.GLOBE, "the game starts with the globe")
	_check(globe._chips.size() == 25 and globe.chosen["id"] == "ID", "twenty-five countries, Indonesia first for a new player")
	var co40 = _steering(tree, globe)
	if co40 is GDScriptFunctionState:
		co40 = yield(co40, "completed")
	for country in Countries.all():
		globe.choose(country)
		var co11 = _frames(tree, 150)
		if co11 is GDScriptFunctionState:
			co11 = yield(co11, "completed")
		_check(globe._name.text == country["name"] and globe._flag.texture != null and globe._world_picture.texture != null
				and globe._landmark_picture.texture != null and globe._landmark.text.length() > 20, "%s shows flag, name and previews" % country["name"])
		var at = globe._earth.transform.basis.xform(Globe.on_sphere(country["longitude"], country["latitude"]))
		_check(at.z > 0.999, "the Earth turns towards it")
		for other in Countries.all():
			var there = globe._earth.transform.basis.xform(Globe.on_sphere(other["longitude"], other["latitude"]))
			if there.z > 0.4:
				var found = globe.country_at(globe._camera.unproject_position(there * Globe.RADIUS))
				_check(found.get("id") == other["id"], "a click on %s finds it (%s, %s, %.2f)" % [other["name"], found.get("id"), globe._camera.unproject_position(there * Globe.RADIUS), there.z])
	_check(globe.country_at(Vector2(5, 700)).empty(), "a click beside the Earth finds nothing")
	globe.choose(Countries.all()[2])
	var co12 = _frames(tree, 150)
	if co12 is GDScriptFunctionState:
		co12 = yield(co12, "completed")
	var sea = globe._earth.transform.basis.xform(Globe.on_sphere(62, 15))
	_check(globe.country_at(globe._camera.unproject_position(sea * Globe.RADIUS)).empty(), "nor does one on the sea")
	globe._zoom(0.01)
	_check(globe.zoom == Globe.NEAR, "zoom stops close by")
	globe._zoom(100.0)
	_check(globe.zoom == Globe.FAR, "and far away")

	# Into a world, change something, and back.
	globe.choose(Countries.all()[1])
	globe._use_slot(2)
	globe.enter()
	var co13 = _world(tree)
	if co13 is GDScriptFunctionState:
		co13 = yield(co13, "completed")
	var world = co13
	_check(world.config["id"] == "MY" and world.slot == 2, "the button enters the chosen country and slot")
	_check(tree.root.get_node_or_null("Globe") == null, "the globe is gone meanwhile")
	var state = WorldObjects.make_state(world.landmarks.id(), Vector3(-20, 0, -18), 0, 0)
	_check(world.objects.problem_with(state) == "", "there is room for the landmark behind the kampung houses")
	world.objects.edit(0, state)
	world.wear(AvatarLibrary.sanitize({"accessories": [{"type": "peci", "color": "#1d1d22"}, {"type": "cape", "color": "#8c2f3d"}]}))
	world.hud.open_menu()
	world.leave_to_globe()
	var co14 = _globe(tree)
	if co14 is GDScriptFunctionState:
		co14 = yield(co14, "completed")
	globe = co14
	_check(globe._root.visible and not globe._title.visible, "leaving a world shows the globe, not the main menu")
	_check(globe.chosen["id"] == "MY" and globe.slot == 2 and not tree.paused, "the globe remembers country and slot")
	_check(SaveManager.summary("MY", 2).get("landmark") == true and SaveManager.summary("MY", 1)["state"] == "empty", "and tells what the slot holds")

	# Backup.
	var text = SaveManager.export_backup()
	globe._export()
	var files = U.files_at(St.platform_files_folder)
	_check(files.size() > 0 and U.read(St.platform_files_folder.plus_file(files[-1])).length() > 1000, "a backup is written to a file")
	for file in files:
		U.remove(St.platform_files_folder.plus_file(file))
	U.remove("user://" + SaveManager.root + "/MY/slot_2.json")
	U.remove("user://" + SaveManager.root + "/MY/slot_2.json.bak")
	_check(SaveManager.summary("MY", 2)["state"] == "empty", "a lost world")
	globe.offer_backup(text)
	_check(globe._confirm.visible and SaveManager.summary("MY", 2)["state"] == "empty", "the backup asks first")
	globe._close_confirm()
	_check(SaveManager.summary("MY", 2)["state"] == "empty", "and does nothing when refused")
	globe.offer_backup(text)
	globe._restore()
	_check(SaveManager.summary("MY", 2).get("landmark") == true, "it comes back from the backup")
	for bad in ["", "{", "[]", "{\"format\": 5}", "{\"format\": \"countryball-world-backup\"}", "{\"format\": \"countryball-world-backup\", \"worlds\": {\"MY\": {\"1\": {\"country_id\": \"ID\", \"objects\": []}, \"2\": 7}, \"ID\": []}}"]:
		globe.offer_backup(bad)
		_check(not globe._confirm.visible, "a wrong file is refused: " + globe._note.text)
	globe.enter()
	var co15 = _world(tree)
	if co15 is GDScriptFunctionState:
		co15 = yield(co15, "completed")
	world = co15
	_check(world.landmarks.is_placed() and world.landmarks.uid != 0, "the restored world has its landmark")
	_check(world.outfit["accessories"].size() == 2 and world.player.visual._accessories.size() == 2, "and the player wears the same things")
	world.travel("SA")
	var co16 = _world(tree)
	if co16 is GDScriptFunctionState:
		co16 = yield(co16, "completed")
	world = co16
	world.wear(AvatarLibrary.sanitize({"accessories": [{"type": "cape", "color": "#8c2f3d"}, {"type": "taqiyah", "color": "#f4f1ea"}]}))
	_check(world.outfit["accessories"].size() == 1, "nothing may cover the inscription of the Saudi flag")
	_check(AccessoryLibrary.sanitize([5, {}, {"type": "nope", "color": "#ffffff"}, {"type": "peci", "color": "zzz"}, {"type": "peci", "color": "#ffffff"}, {"type": "peci", "color": "#000000"}]).size() == 1, "malformed accessories are dropped")

	# Photo mode and wardrobe.
	world.hud.open_overlay(PhotoMode.new(world))
	_check(world.camera_rig.photo_mode and not world.controller.enabled and not world.hud._root.visible, "photo mode takes over the camera")
	Input.action_press("move_forward")
	var co17 = _frames(tree, 300)
	if co17 is GDScriptFunctionState:
		co17 = yield(co17, "completed")
	Input.action_release("move_forward")
	_check(world.camera_rig.global_translation.distance_to(world.player.global_translation) < CameraRig.PHOTO_REACH + 2.0
			and world.camera_rig.global_translation.distance_to(world.player.global_translation) > 10.0, "its camera flies, but not away")
	(world.hud.overlay).set_filter(3)
	(world.hud.overlay).close()
	_check(world.controller.enabled and world.hud._root.visible and not world.camera_rig.photo_mode, "and gives it back")
	world.hud.open_overlay(Wardrobe.new(world))
	var wardrobe = world.hud.overlay
	for tab in wardrobe._tabs:
		wardrobe._show_tab(tab[0])
		_check(tab[0] != "back", "the wardrobe does not offer a cape here (%s)" % tab[0])
	wardrobe.close()
	print("globe: %d failed" % failures)
	tree.quit(failures)


func _tap(tree, action: String):
	Input.action_press(action)
	var event = InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	for i in 3:
		yield(tree, "idle_frame")
	Input.action_release(action)
	event = InputEventAction.new()
	event.action = action
	Input.parse_input_event(event)
	for i in 3:
		yield(tree, "idle_frame")


## Everything of the globe with the D-pad and the buttons alone.
func _steering(tree, globe):
	var co = _tap(tree, "ui_right")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	var second = globe.chosen["id"]
	_check(second != "ID", "right turns to the next country: " + second)
	co = _tap(tree, "ui_left")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	_check(globe.chosen["id"] == "ID", "left turns back")
	co = _tap(tree, "menu_next")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	_check(globe.chosen["region"] == "Afrika" and globe._region == "Afrika", "R goes to the next continent")
	var seen = {}
	for i in 25:
		globe.step(1)
		seen[globe.chosen["id"]] = true
	_check(seen.size() == 25, "going right reaches every country")
	globe.choose(Countries.all()[0])
	co = _tap(tree, "ui_down")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	_check(globe.slot == 2, "down goes to the next world")
	SaveManager.storage.write(SaveManager._path("ID", 2), JSON.print({"version": SaveManager.VERSION, "country_id": "ID", "objects": [], "saved_at": "2026-12-30 20:00:00"}))
	_check(SaveManager.summary("ID", 2)["state"] == "ok", "there is a world to delete")
	co = _tap(tree, "menu_delete")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	_check(globe._confirm.visible and globe._confirm_no.has_focus() and SaveManager.summary("ID", 2)["state"] == "ok", "X asks first, with no in hand")
	co = _tap(tree, "ui_accept")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	_check(not globe._confirm.visible and SaveManager.summary("ID", 2)["state"] == "ok" and globe.get_tree().current_scene == globe, "no keeps it")
	co = _tap(tree, "menu_delete")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	co = _tap(tree, "ui_right")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	co = _tap(tree, "ui_accept")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	_check(SaveManager.summary("ID", 2)["state"] == "empty" and globe.chosen["id"] == "ID", "yes deletes it, and the globe stays where it is")
	co = _tap(tree, "menu_more")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	_check(globe._worlds != null and globe._worlds._slot == 2 or globe._worlds != null and globe._worlds._slot == 1, "Y manages the worlds")
	co = _tap(tree, "menu_next")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	_check(globe.chosen["id"] == "MY" and globe._worlds._country["id"] == "MY", "with the next country one button away")
	co = _tap(tree, "ui_cancel")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	if globe._worlds != null:
		globe._worlds.close()
	globe._use_slot(1)
	globe.choose(Countries.all()[0])
	globe.show_title(true)
	co = _tap(tree, "ui_right")
	if co is GDScriptFunctionState:
		yield(co, "completed")
	_check(globe.chosen["id"] == second and globe._title._country.text == globe.chosen["name"], "the main menu turns the Earth as well")
	globe.show_title(false)
	globe.choose(Countries.all()[0])


func _shots(tree, globe):
	U.make_dir("res://tests/output/GLOBE")
	yield(tree.create_timer(1.5), "timeout")
	var co18 = _shot(tree, "title")
	if co18 is GDScriptFunctionState:
		co18 = yield(co18, "completed")
	globe.choose(Countries.all()[4])
	yield(tree.create_timer(1.5), "timeout")
	var co41 = _shot(tree, "title_jp")
	if co41 is GDScriptFunctionState:
		co41 = yield(co41, "completed")
	globe._title._show(globe._title._settings)
	var co19 = _shot(tree, "settings")
	if co19 is GDScriptFunctionState:
		co19 = yield(co19, "completed")
	GameInput.using_gamepad = true
	GameInput.set_layout(GameInput.Layout.SWITCH)
	globe._title._show(globe._title._help)
	var co20 = _shot(tree, "help")
	if co20 is GDScriptFunctionState:
		co20 = yield(co20, "completed")
	globe.show_title(false)
	for country in [Countries.all()[0], Countries.all()[4], Countries.all()[17]]:
		globe.choose(country)
		yield(tree.create_timer(2.0), "timeout")
		var co21 = _shot(tree, "globe_" + country["id"])
		if co21 is GDScriptFunctionState:
			co21 = yield(co21, "completed")
	globe._zoom(0.6)
	globe.choose(Countries.all()[1])
	yield(tree.create_timer(2.0), "timeout")
	var co22 = _shot(tree, "globe_near")
	if co22 is GDScriptFunctionState:
		co22 = yield(co22, "completed")
	globe._manage()
	yield(tree.create_timer(0.5), "timeout")
	var co42 = _shot(tree, "worlds")
	if co42 is GDScriptFunctionState:
		co42 = yield(co42, "completed")
	globe._worlds.close()
	globe._title._open("passport")
	var co43 = _shot(tree, "passport")
	if co43 is GDScriptFunctionState:
		co43 = yield(co43, "completed")
	globe._title._close_screen()
	globe.show_title(false)
	globe.offer_backup(JSON.print({"format": SaveManager.BACKUP_FORMAT, "worlds": {"ID": {"1": {"version": 1, "country_id": "ID", "objects": [], "saved_at": "2026-12-30 20:00:00"}}}}))
	var co23 = _shot(tree, "confirm")
	if co23 is GDScriptFunctionState:
		co23 = yield(co23, "completed")
	globe._close_confirm()
	globe.choose(Countries.all()[1])
	globe.enter()
	var co24 = _world(tree)
	if co24 is GDScriptFunctionState:
		co24 = yield(co24, "completed")
	var world = co24
	yield(tree.create_timer(2.5), "timeout")
	world.hud._open_screen("countries")
	var co44 = _shot(tree, "countries")
	if co44 is GDScriptFunctionState:
		co44 = yield(co44, "completed")
	world.hud.close_overlay()
	world.hud.open_menu()
	var co25 = _shot(tree, "menu")
	if co25 is GDScriptFunctionState:
		co25 = yield(co25, "completed")
	GameInput.set_layout(GameInput.Layout.AUTO)
	GameInput.using_gamepad = false
	world.hud.close_menu()
	world.player.visual.rotation.y = 0.4
	world.hud.open_overlay(Wardrobe.new(world))
	yield(tree.create_timer(1.5), "timeout")
	var co26 = _shot(tree, "wardrobe")
	if co26 is GDScriptFunctionState:
		co26 = yield(co26, "completed")
	(world.hud.overlay).close()
	world.wear(AvatarLibrary.sanitize({"accessories": [{"type": "cape", "color": "#8c2f3d"}, {"type": "cap", "color": "#2f6fae"}]}))
	yield(tree.create_timer(1.5), "timeout")
	var co27 = _shot(tree, "cape")
	if co27 is GDScriptFunctionState:
		co27 = yield(co27, "completed")
	world.wear(AvatarLibrary.sanitize({"accessories": [{"type": "backpack", "color": "#3f7f6b"}, {"type": "caping", "color": "#d9b86a"}]}))
	world.hud.open_overlay(PhotoMode.new(world))
	(world.hud.overlay).set_filter(1)
	world.camera_rig.distance = 5.0
	yield(tree.create_timer(1.0), "timeout")
	var co28 = _shot(tree, "photo")
	if co28 is GDScriptFunctionState:
		co28 = yield(co28, "completed")
	for i in [2, 3, 4]:
		(world.hud.overlay).set_filter(i)
		var co29 = _shot(tree, "filter_%d" % i)
		if co29 is GDScriptFunctionState:
			co29 = yield(co29, "completed")
	var co30 = (world.hud.overlay).take()
	if co30 is GDScriptFunctionState:
		co30 = yield(co30, "completed")
	print("photo: ", (world.hud.overlay)._note.text)


func _shot(tree, label: String):
	yield(tree, "idle_frame")
	yield(VisualServer, "frame_post_draw")
	U.snap(tree.root).save_png("res://tests/output/GLOBE/%s.png" % label)


func _frames(tree, count: int):
	for i in count:
		yield(tree, "physics_frame")


func _globe(tree):
	return _arrive(tree, Cb.new(self, "_fn_globe4", []))


func _world(tree):
	return _arrive(tree, Cb.new(self, "_fn_globe5", []))


func _arrive(tree, fits):
	for i in 900:
		yield(tree, "physics_frame")
		if i > 5 and tree.current_scene != null and fits.run([tree.current_scene]):
			yield(tree, "physics_frame")
			return tree.current_scene
	_check(false, "arrived within five seconds")
	tree.quit(99)
	return null


func _check(condition: bool, label: String):
	failures += int(not condition)
	print(("ok    " if condition else "FAIL  ") + label)


func _fn_globe0(page, globe):
	globe._title._show(page)
	return page.rect_size.x > 200.0 and page.rect_size.y > 100.0


func _fn_globe1(e):
	return e is InputEventJoypadButton


func _fn_globe2(e):
	return e is InputEventKey


func _fn_globe3(c, type):
	return c[0] == type


func _fn_globe4(scene):
	return scene is Globe


func _fn_globe5(scene):
	return scene is CountryWorld and scene._built and not scene.get_tree().paused
