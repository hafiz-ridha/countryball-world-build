extends Node
## Run windowed: godot --path . res://tests/screenshots.tscn [-- MY | SA]
## Writes PNGs to tests/output/<country> for a visual check.

var world
var _counter: int = 0
var _part: int = -1


func _ready():
	for argument in OS.get_cmdline_args():
		if argument.begins_with("only="):
			_part = int(argument.trim_prefix("only=")) % 3
	SaveManager.root = "ShotSaves"
	U.make_dir("res://tests/output/" + TestCountry.id())
	world = TestCountry.create()
	add_child(world)
	world.life.clock.running = false
	world.life.weather.automatic = false
	world.life.clock.set_time(1, 11.0)
	var co1 = _wait(1.0)
	if co1 is GDScriptFunctionState:
		co1 = yield(co1, "completed")
	if "preview" in OS.get_cmdline_args():
		var co2 = _previews()
		if co2 is GDScriptFunctionState:
			co2 = yield(co2, "completed")
		get_tree().quit()
		return
	if "landmark" in OS.get_cmdline_args():
		var co3 = _landmark()
		if co3 is GDScriptFunctionState:
			co3 = yield(co3, "completed")
		get_tree().quit()
		return
	if TestCountry.id() == "SA":
		var co4 = _saudi()
		if co4 is GDScriptFunctionState:
			co4 = yield(co4, "completed")
		get_tree().quit()
		return
	if TestCountry.id() == "MY":
		var co5 = _malaysia()
		if co5 is GDScriptFunctionState:
			co5 = yield(co5, "completed")
		get_tree().quit()
		return
	var co6 = _view("1_start", Vector3(0, 0.1, 9), 0.0, -14.0, 11.0)
	if co6 is GDScriptFunctionState:
		co6 = yield(co6, "completed")
	world.player.visual.rotation.y = PI
	world.player.visual.play_emote("happy")
	var co7 = _view("2_face", Vector3(0, 0.1, 9), 25.0, -10.0, 4.0)
	if co7 is GDScriptFunctionState:
		co7 = yield(co7, "completed")
	world.player.visual.rotation.y = 0.0
	var co8 = _view("3_joglo", Vector3(4, 0.1, -3), 30.0, -12.0, 13.0)
	if co8 is GDScriptFunctionState:
		co8 = yield(co8, "completed")
	var co9 = _line_up()
	if co9 is GDScriptFunctionState:
		co9 = yield(co9, "completed")
	var co10 = _view("10_street", Vector3(-3, 0.1, 9), -35.0, -16.0, 12.0)
	if co10 is GDScriptFunctionState:
		co10 = yield(co10, "completed")
	var co11 = _view("11_junction", Vector3(16, 0.1, 8), -40.0, -26.0, 14.0)
	if co11 is GDScriptFunctionState:
		co11 = yield(co11, "completed")
	var co12 = _view("12_station", Vector3(-3, 0.1, -20.5), 40.0, -16.0, 11.0)
	if co12 is GDScriptFunctionState:
		co12 = yield(co12, "completed")
	var co13 = _line_up_vehicles()
	if co13 is GDScriptFunctionState:
		co13 = yield(co13, "completed")
	var co14 = _view("4_sawah", Vector3(-36, 0.1, 6), 75.0, -20.0, 16.0)
	if co14 is GDScriptFunctionState:
		co14 = yield(co14, "completed")
	var co15 = _view("5_beach", Vector3(-10, 0.1, 44), 160.0, -16.0, 14.0)
	if co15 is GDScriptFunctionState:
		co15 = yield(co15, "completed")
	var co16 = _living()
	if co16 is GDScriptFunctionState:
		co16 = yield(co16, "completed")
	world.player.teleport(Vector3(0, 0.1, 9))
	world.set_building(true)
	world.camera_rig.global_translation = Vector3(6, 0, 0)
	world.camera_rig.yaw = 0.4
	world.camera_rig.distance = 34.0
	get_viewport().warp_mouse(Vector2(760, 330))
	var co17 = _wait(0.6)
	if co17 is GDScriptFunctionState:
		co17 = yield(co17, "completed")
	world.builder.choose_item("limasan")
	var co18 = _wait(0.6)
	if co18 is GDScriptFunctionState:
		co18 = yield(co18, "completed")
	_shot("6_build")
	world.set_building(false)
	world.hud.open_menu()
	var co19 = _wait(0.4)
	if co19 is GDScriptFunctionState:
		co19 = yield(co19, "completed")
	_shot("7_menu")
	world.hud.close_menu()
	print("fps ", Engine.get_frames_per_second(), " draw calls ",
			Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME), " primitives ",
			Performance.get_monitor(Performance.RENDER_VERTICES_IN_FRAME))
	get_tree().quit()


## Pictures for the globe: the country and its landmark, without the interface.
func _previews():
	var VIEWS = {
		"ID": [[Vector3(-17, 7.5, 25), Vector3(6, 2.5, -8)], [Vector3(17, 5.5, 20), Vector3(32, 11.8, -12)]],
		"MY": [[Vector3(-17, 9, 26), Vector3(4, 3.5, -8)], [Vector3(-37, 9.0, 24), Vector3(-19, 17.0, -18)]],
		"SA": [[Vector3(-13, 8, 25), Vector3(6, 3, -8)], [Vector3(10.5, 9.5, 46), Vector3(-0.5, 3.2, 59)]],
	}
	U.make_dir("res://assets/previews")
	world.hud.visible = false
	world.life.clock.set_time(1, 9.5)
	if TestCountry.id() == "SA":
		world.life.clock.set_time(1, 15.5)
	var views: Array = VIEWS[TestCountry.id()]
	if not world.landmarks.is_fixed():
		var at = Vector3(32, 0, -12) if TestCountry.id() == "ID" else Vector3(-20, 0, -18)
		world.objects.edit(0, WorldObjects.make_state(world.landmarks.id(), at, 0, 0))
	var eye = Camera.new()
	eye.fov = 52.0
	eye.far = 600.0
	add_child(eye)
	eye.make_current()
	for i in 2:
		eye.look_at_from_position(views[i][0], views[i][1])
		world.player.teleport(Vector3(0, 0.1, 9))
		world.life.weather.set_kind("sunny", true)
		var co20 = _wait(1.5)
		if co20 is GDScriptFunctionState:
			co20 = yield(co20, "completed")
		yield(VisualServer, "frame_post_draw")
		var picture = U.snap(get_viewport())
		picture.resize(576, 324, Image.INTERPOLATE_LANCZOS)
		picture.save_webp("res://assets/previews/%s_%s.webp" % [TestCountry.id().to_lower(), ["world", "landmark"][i]], true, 0.86)


func _landmark():
	var o = world.objects
	var marks = world.landmarks
	var middle = Vector3(32, 0, -12) if TestCountry.id() == "ID" else Vector3(-20, 0, -18)
	if marks.is_fixed():
		middle = JsonData.to_vec3(marks.record["position"])
		var co21 = _view("L1_from_town", Vector3(0, 0.1, 27), 180.0, -8.0, 14.0)
		if co21 is GDScriptFunctionState:
			co21 = yield(co21, "completed")
		var co22 = _view("L2_gate", Vector3(0, 0.1, 38), 180.0, -4.0, 12.0)
		if co22 is GDScriptFunctionState:
			co22 = yield(co22, "completed")
		var co23 = _view("L3_court", Vector3(3, 0.1, 51), 205.0, -8.0, 7.0)
		if co23 is GDScriptFunctionState:
			co23 = yield(co23, "completed")
		var co24 = _view("L4_door", Vector3(8.5, 0.1, 50.5), 45.0, -4.0, 6.0)
		if co24 is GDScriptFunctionState:
			co24 = yield(co24, "completed")
		var co25 = _view("L5_hijr", Vector3(-9, 0.1, 50.5), -45.0, -16.0, 7.0)
		if co25 is GDScriptFunctionState:
			co25 = yield(co25, "completed")
		var co26 = _view("L6_above", middle + Vector3(0, 0.1, -9), 180.0, -50.0, 40.0)
		if co26 is GDScriptFunctionState:
			co26 = yield(co26, "completed")
		world.life.clock.set_time(2, 20.0)
		var co27 = _view("L7_night", Vector3(3, 0.1, 51), 205.0, -8.0, 7.0)
		if co27 is GDScriptFunctionState:
			co27 = yield(co27, "completed")
	else:
		var state = WorldObjects.make_state(marks.id(), middle, 0, 0)
		print("placing: ", o.problem_with(state), " ", o.edit(0, state))
		var co28 = _view("L1_front", middle + Vector3(3, 0.1, 4.5), 10.0, 6.0, 9.0)
		if co28 is GDScriptFunctionState:
			co28 = yield(co28, "completed")
		var co29 = _view("L2_far", Vector3(0, 0.1, 9), -40.0 if middle.x > 0 else 40.0, -4.0, 20.0)
		if co29 is GDScriptFunctionState:
			co29 = yield(co29, "completed")
		var co30 = _view("L3_above", middle + Vector3(0, 0.1, 8), 25.0, -30.0, 22.0)
		if co30 is GDScriptFunctionState:
			co30 = yield(co30, "completed")
		var co31 = _view("L4_near", middle + Vector3(-3, 0.1, 7), -20.0, 20.0, 5.0)
		if co31 is GDScriptFunctionState:
			co31 = yield(co31, "completed")
		world.set_building(true)
		world.camera_rig.global_translation = middle
		world.camera_rig.yaw = 0.4
		world.camera_rig.distance = 44.0
		world.hud._show_category("landmark")
		world.builder._select(marks.uid)
		world.builder.emit_signal("changed")
		var co32 = _wait(1.0)
		if co32 is GDScriptFunctionState:
			co32 = yield(co32, "completed")
		_shot("L5_menu")
		world.set_building(false)
		world.life.clock.set_time(2, 20.0)
		var co33 = _view("L6_night", middle + Vector3(3, 0.1, 12), 8.0, 2.0, 14.0)
		if co33 is GDScriptFunctionState:
			co33 = yield(co33, "completed")
		var co34 = _view("L7_night_far", Vector3(0, 0.1, 14), -42.0 if middle.x > 0 else 42.0, 0.0, 20.0)
		if co34 is GDScriptFunctionState:
			co34 = yield(co34, "completed")


func _saudi():
	var co35 = _view("1_start", Vector3(0, 0.1, 9), 0.0, -14.0, 11.0)
	if co35 is GDScriptFunctionState:
		co35 = yield(co35, "completed")
	var co36 = _view("2_overview", Vector3(0, 0.1, 8), 0.0, -38.0, 45.0)
	if co36 is GDScriptFunctionState:
		co36 = yield(co36, "completed")
	var co37 = _view("3_overview_back", Vector3(0, 0.1, 0), 200.0, -30.0, 40.0)
	if co37 is GDScriptFunctionState:
		co37 = yield(co37, "completed")
	var co38 = _view("4_najdi", Vector3(29, 0.1, -2.5), 20.0, -10.0, 11.0)
	if co38 is GDScriptFunctionState:
		co38 = yield(co38, "completed")
	var co39 = _view("5_masjid", Vector3(17, 0.1, -1.5), -20.0, -8.0, 12.0)
	if co39 is GDScriptFunctionState:
		co39 = yield(co39, "completed")
	var co40 = _view("6_qasr", Vector3(1, 0.1, 0), 15.0, -6.0, 14.0)
	if co40 is GDScriptFunctionState:
		co40 = yield(co40, "completed")
	var co41 = _view("7_dukkan", Vector3(-16, 0.1, 1), -25.0, -10.0, 11.0)
	if co41 is GDScriptFunctionState:
		co41 = yield(co41, "completed")
	var co42 = _view("8_towers", Vector3(-29, 0.1, 1), 15.0, 6.0, 14.0)
	if co42 is GDScriptFunctionState:
		co42 = yield(co42, "completed")
	var co43 = _view("9_hijazi", Vector3(-19, 0.1, 19.5), 15.0, 0.0, 9.0)
	if co43 is GDScriptFunctionState:
		co43 = yield(co43, "completed")
	var co44 = _view("10_villa", Vector3(-28, 0.1, 19.5), -15.0, -10.0, 9.0)
	if co44 is GDScriptFunctionState:
		co44 = yield(co44, "completed")
	var co45 = _view("11_arena", Vector3(7, 0.1, 13), -90.0, -8.0, 8.0)
	if co45 is GDScriptFunctionState:
		co45 = yield(co45, "completed")
	var co46 = _view("12_market", Vector3(26, 0.1, 12), -65.0, -16.0, 10.0)
	if co46 is GDScriptFunctionState:
		co46 = yield(co46, "completed")
	var co47 = _view("13_majlis", Vector3(-1.5, 0.1, 18), 90.0, -18.0, 6.0)
	if co47 is GDScriptFunctionState:
		co47 = yield(co47, "completed")
	var co48 = _view("14_dallah", Vector3(6.5, 0.1, -2.5), 10.0, -8.0, 5.0)
	if co48 is GDScriptFunctionState:
		co48 = yield(co48, "completed")
	var co49 = _view("15_tent", Vector3(25, 0.1, -20.6), 190.0, -10.0, 9.0)
	if co49 is GDScriptFunctionState:
		co49 = yield(co49, "completed")
	var co50 = _view("16_skyline", Vector3(30, 0.1, -27), -20.0, 2.0, 10.0)
	if co50 is GDScriptFunctionState:
		co50 = yield(co50, "completed")
	var co51 = _view("17_oasis", Vector3(-55, 0.5, 6), 80.0, -30.0, 15.0)
	if co51 is GDScriptFunctionState:
		co51 = yield(co51, "completed")
	var co52 = _view("18_valley", Vector3(0, 0.5, 30), 180.0, -14.0, 14.0)
	if co52 is GDScriptFunctionState:
		co52 = yield(co52, "completed")
	var co53 = _view("19_dunes", Vector3(44, 0.5, 24), 220.0, -10.0, 12.0)
	if co53 is GDScriptFunctionState:
		co53 = yield(co53, "completed")
	var co54 = _view("20_scarp", Vector3(44, 0.5, -6), -90.0, -4.0, 12.0)
	if co54 is GDScriptFunctionState:
		co54 = yield(co54, "completed")
	world.life.set_process(false)
	world.npcs.set_physics_process(false)
	for i in world.npcs.brains.size():
		var body = world.npcs.brains[i].character
		body.set_physics_process(false)
		body.global_translation = Vector3(-3.0 + i * 1.5, 0.05, 50)
		body.visual.rotation.y = PI if i != 1 else 0.0
	var co55 = _view("21_residents", Vector3(0, 0.1, 53), 0.0, -12.0, 5.0)
	if co55 is GDScriptFunctionState:
		co55 = yield(co55, "completed")
	for i in world.life.animals.animals.size():
		var animal = world.life.animals.animals[i]
		animal.set_physics_process(false)
		animal.global_transform = Transform(Basis(Vector3.UP, 2.2).scaled(animal.global_transform.basis.get_scale()), Vector3(-3.0 + i * 3.0, 0, 56))
	var co56 = _view("22_animals", Vector3(1, 0.1, 61), 0.0, -12.0, 5.0)
	if co56 is GDScriptFunctionState:
		co56 = yield(co56, "completed")
	_line_up_vehicles_only(62.0)
	var co57 = _view("23_vehicles", Vector3(0, 0.1, 68), 0.0, -18.0, 11.0)
	if co57 is GDScriptFunctionState:
		co57 = yield(co57, "completed")
	world.traffic.set_physics_process(true)
	world.life.set_process(true)
	var co58 = _view("24_metro", Vector3(14, 0.1, -20), 60.0, -6.0, 12.0)
	if co58 is GDScriptFunctionState:
		co58 = yield(co58, "completed")
	for shot in [["30_dawn", 6.0, "sunny"], ["31_dust", 12.0, "dust"], ["32_rain", 12.0, "rain"], ["33_sunset", 17.8, "sunny"], ["34_night", 21.0, "sunny"]]:
		world.life.clock.set_time(2, shot[1])
		world.life.weather.set_kind(shot[2], true)
		var co59 = _view(shot[0], Vector3(3, 0.1, 10), 12.0, -13.0, 14.0)
		if co59 is GDScriptFunctionState:
			co59 = yield(co59, "completed")


func _line_up_vehicles_only(z: float = 12.0):
	world.traffic.set_physics_process(false)
	for i in world.traffic.vehicles.size():
		world.traffic.vehicles[i].global_transform = Transform(Basis(Vector3.UP, 2.5), Vector3(-9 + i * 3.0, 0, z))


func _malaysia():
	var co60 = _view("1_start", Vector3(0, 0.1, 9), 0.0, -14.0, 11.0)
	if co60 is GDScriptFunctionState:
		co60 = yield(co60, "completed")
	var co61 = _view("2_overview", Vector3(0, 0.1, 8), 0.0, -38.0, 45.0)
	if co61 is GDScriptFunctionState:
		co61 = yield(co61, "completed")
	var co62 = _view("3_overview_back", Vector3(0, 0.1, 0), 200.0, -30.0, 40.0)
	if co62 is GDScriptFunctionState:
		co62 = yield(co62, "completed")
	var co63 = _view("4_kampung", Vector3(-29, 0.1, -2.5), 20.0, -10.0, 11.0)
	if co63 is GDScriptFunctionState:
		co63 = yield(co63, "completed")
	var co64 = _view("5_negeri", Vector3(-17, 0.1, -2.5), -20.0, -8.0, 11.0)
	if co64 is GDScriptFunctionState:
		co64 = yield(co64, "completed")
	var co65 = _view("6_colonial", Vector3(-1, 0.1, 1), 15.0, -4.0, 14.0)
	if co65 is GDScriptFunctionState:
		co65 = yield(co65, "completed")
	var co66 = _view("7_shophouses", Vector3(15, 0.1, 1), -25.0, -8.0, 11.0)
	if co66 is GDScriptFunctionState:
		co66 = yield(co66, "completed")
	var co67 = _view("8_towers", Vector3(29, 0.1, 1), -15.0, 6.0, 14.0)
	if co67 is GDScriptFunctionState:
		co67 = yield(co67, "completed")
	var co68 = _view("9_mamak", Vector3(17, 0.1, 4.5), 200.0, -12.0, 8.0)
	if co68 is GDScriptFunctionState:
		co68 = yield(co68, "completed")
	var co69 = _view("10_mrt", Vector3(9, 0.1, 2), 60.0, -8.0, 15.0)
	if co69 is GDScriptFunctionState:
		co69 = yield(co69, "completed")
	var co70 = _view("11_stage", Vector3(-7, 0.1, 13), 90.0, -8.0, 9.0)
	if co70 is GDScriptFunctionState:
		co70 = yield(co70, "completed")
	var co71 = _view("12_market", Vector3(-26, 0.1, 12), 65.0, -16.0, 10.0)
	if co71 is GDScriptFunctionState:
		co71 = yield(co71, "completed")
	var co72 = _view("13_wakaf", Vector3(1, 0.1, 18), -90.0, -10.0, 7.0)
	if co72 is GDScriptFunctionState:
		co72 = yield(co72, "completed")
	var co73 = _view("14_wau_flag", Vector3(-6, 0.1, -3.5), -10.0, -6.0, 4.5)
	if co73 is GDScriptFunctionState:
		co73 = yield(co73, "completed")
	var co74 = _view("14b_flag", Vector3(3, 0.1, -1.5), -15.0, 10.0, 5.0)
	if co74 is GDScriptFunctionState:
		co74 = yield(co74, "completed")
	var co75 = _view("15_hills", Vector3(-38, 0.1, -20), 45.0, -6.0, 14.0)
	if co75 is GDScriptFunctionState:
		co75 = yield(co75, "completed")
	var co76 = _view("16_skyline", Vector3(30, 0.1, -27), -20.0, 2.0, 10.0)
	if co76 is GDScriptFunctionState:
		co76 = yield(co76, "completed")
	var co77 = _view("17_beach", Vector3(10, 0.1, 42), 160.0, -16.0, 14.0)
	if co77 is GDScriptFunctionState:
		co77 = yield(co77, "completed")
	var co78 = _view("18_river", Vector3(-43, 0.5, 4), 80.0, -20.0, 14.0)
	if co78 is GDScriptFunctionState:
		co78 = yield(co78, "completed")
	var co79 = _line_up()
	if co79 is GDScriptFunctionState:
		co79 = yield(co79, "completed")
	var co80 = _line_up_vehicles()
	if co80 is GDScriptFunctionState:
		co80 = yield(co80, "completed")
	for i in 3:
		var animal = world.life.animals.animals[i]
		animal.set_physics_process(false)
		animal.global_translation = Vector3(-3.0 + i * 2.2, 0, 9)
		animal.rotation.y = 2.2
	world.life.animals.set_physics_process(false)
	var co81 = _view("21_animals", Vector3(-0.8, 0.1, 9.6), 0.0, -18.0, 5.0)
	if co81 is GDScriptFunctionState:
		co81 = yield(co81, "completed")
	world.life.animals.set_physics_process(true)
	var sampan = world.life.scenery.boats[1]["body"]
	var co82 = _view("24_sampan", sampan.global_translation + Vector3(2, 0.5, -6), 200.0, -12.0, 9.0)
	if co82 is GDScriptFunctionState:
		co82 = yield(co82, "completed")
	var lrt = world.traffic.trains[0]
	lrt.along = lrt.calls[1]
	var co83 = _view("25_lrt", Vector3(-14, 0.1, -20), -60.0, -6.0, 12.0)
	if co83 is GDScriptFunctionState:
		co83 = yield(co83, "completed")
	world.life.clock.set_time(2, 20.0)
	var co84 = _wait(9.0)
	if co84 is GDScriptFunctionState:
		co84 = yield(co84, "completed")
	var co85 = _view("36_night_market", Vector3(-24, 0.1, 12), 70.0, -14.0, 12.0)
	if co85 is GDScriptFunctionState:
		co85 = yield(co85, "completed")
	var co86 = _view("37_night_city", Vector3(18, 0.1, 2), -25.0, -4.0, 16.0)
	if co86 is GDScriptFunctionState:
		co86 = yield(co86, "completed")
	world.life.clock.set_time(1, 20.0)
	var co87 = _wait(9.0)
	if co87 is GDScriptFunctionState:
		co87 = yield(co87, "completed")
	var co88 = _view("38_festival", Vector3(-8, 0.1, 13), 75.0, -12.0, 9.0)
	if co88 is GDScriptFunctionState:
		co88 = yield(co88, "completed")
	world.hud.open_menu()
	var co89 = _wait(0.4)
	if co89 is GDScriptFunctionState:
		co89 = yield(co89, "completed")
	_shot("40_menu")
	world.hud.close_menu()
	world.life.clock.set_time(1, 11.0)
	world.set_building(true)
	var co90 = _wait(0.6)
	if co90 is GDScriptFunctionState:
		co90 = yield(co90, "completed")
	_shot("41_build")


func _line_up():
	world.player.teleport(Vector3(0, 0.1, 12))
	for i in world.npcs.brains.size():
		var brain = world.npcs.brains[i]
		brain.character.teleport(Vector3(-4 + i * 2, 0.1, 9), PI)
		brain.start("pose", [{"act": "", "seconds": 5.0, "face": Vector3(-4 + i * 2, 0, 30)}])
	world.npcs.brains[1].say("Hai, aku Siti!", 6.0)
	var co91 = _view("8_residents", Vector3(0, 0.1, 12), 0.0, -12.0, 6.0)
	if co91 is GDScriptFunctionState:
		co91 = yield(co91, "completed")
	for brain in world.npcs.brains:
		brain.interrupt()
	var co92 = _view("9_warung", Vector3(9, 0.1, 5), 195.0, -14.0, 9.0)
	if co92 is GDScriptFunctionState:
		co92 = yield(co92, "completed")


func _living():
	var co93 = _view("20_square", Vector3(0, 0.1, 11.5), 0.0, -22.0, 15.0)
	if co93 is GDScriptFunctionState:
		co93 = yield(co93, "completed")
	world.life.animals.set_physics_process(false)
	for i in 3:
		var animal = world.life.animals.animals[i]
		animal.global_translation = Vector3(-3.0 + i * 2.2, 0, 9)
		animal.rotation.y = 2.2
	var co94 = _view("21_animals", Vector3(4.5, 0.1, 10.5), 10.0, -14.0, 6.0)
	if co94 is GDScriptFunctionState:
		co94 = yield(co94, "completed")
	world.life.animals.set_physics_process(true)
	var co95 = _view("22_river", Vector3(44, 0.5, -10), -20.0, -22.0, 16.0)
	if co95 is GDScriptFunctionState:
		co95 = yield(co95, "completed")
	var ferry: Dictionary = world.life.scenery.boats[0]
	ferry["along"] = ferry["stops"][0]
	ferry["wait"] = 60.0
	var co96 = _view("23_pier", Vector3(-16, 0.2, 48), 200.0, -16.0, 14.0)
	if co96 is GDScriptFunctionState:
		co96 = yield(co96, "completed")
	var jukung = world.life.scenery.boats[1]["body"]
	var co97 = _view("24_jukung", jukung.global_translation + Vector3(2, 0.5, -6), 200.0, -12.0, 9.0)
	if co97 is GDScriptFunctionState:
		co97 = yield(co97, "completed")
	world.life.scenery.planes[0]["along"] = 235.0
	var co98 = _view("25_plane", Vector3(4, 0.1, 6), 0.0, -6.0, 8.0)
	if co98 is GDScriptFunctionState:
		co98 = yield(co98, "completed")
	for shot in [["30_dawn", 6.0, "sunny"], ["31_rain", 12.0, "rain"], ["32_fog", 9.0, "fog"], ["33_cloudy", 13.0, "cloudy"], ["34_sunset", 17.9, "sunny"], ["35_night", 23.0, "sunny"]]:
		world.life.clock.set_time(2, shot[1])
		world.life.weather.set_kind(shot[2], true)
		var co99 = _view(shot[0], Vector3(-3, 0.1, 10), -12.0, -13.0, 14.0)
		if co99 is GDScriptFunctionState:
			co99 = yield(co99, "completed")
	world.life.clock.set_time(1, 20.0)
	var co100 = _wait(9.0)
	if co100 is GDScriptFunctionState:
		co100 = yield(co100, "completed")
	for i in 6:
		world.life.events._launch()
	var co101 = _view("36_festival", Vector3(-2.5, 0.1, 12), 65.0, -6.0, 13.0)
	if co101 is GDScriptFunctionState:
		co101 = yield(co101, "completed")
	world.life.clock.set_time(1, 16.0)
	var co102 = _wait(14.0)
	if co102 is GDScriptFunctionState:
		co102 = yield(co102, "completed")
	var co103 = _view("37_parade", Vector3(0, 0.1, 20), 0.0, -24.0, 13.0)
	if co103 is GDScriptFunctionState:
		co103 = yield(co103, "completed")
	world.life.clock.set_time(2, 11.0)


func _line_up_vehicles():
	world.traffic.set_physics_process(false)
	for i in world.traffic.vehicles.size():
		world.traffic.vehicles[i].global_transform = Transform(Basis(Vector3.UP, 2.5), Vector3(-9 + i * 3.0, 0, 12))
	var co104 = _view("13_vehicles", Vector3(0, 0.1, 17), 0.0, -18.0, 11.0)
	if co104 is GDScriptFunctionState:
		co104 = yield(co104, "completed")
	world.traffic.set_physics_process(true)


func _view(shot: String, at: Vector3, yaw: float, pitch: float, distance: float):
	# "only=3" as last argument takes just every third picture, from the third on.
	_counter += 1
	if _part >= 0 and _counter % 3 != _part:
		return
	world.player.global_translation = at
	world.camera_rig.yaw = deg2rad(yaw)
	world.camera_rig.pitch = deg2rad(pitch)
	world.camera_rig.distance = distance
	var co105 = _wait(1.3)
	if co105 is GDScriptFunctionState:
		co105 = yield(co105, "completed")
	_shot(shot)


func _wait(seconds: float):
	yield(get_tree().create_timer(seconds), "timeout")


func _shot(shot: String):
	U.snap(get_viewport()).save_png("res://tests/output/%s/%s.png" % [TestCountry.id(), shot])
