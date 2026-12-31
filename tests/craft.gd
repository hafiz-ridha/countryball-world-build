extends Node
## Building with a free hand: track laid, bent, erased and taken up as a whole,
## a train that goes round, and the panel that folds and gives to the quick slots.
##   godot --no-window --fixed-fps 60 --path . res://tests/craft.tscn -- JP [shots]

var failures = 0
var checks = 0
var world
var shots = false


func check(ok, what: String):
	checks += 1
	failures += int(not ok)
	if not ok or shots:
		print("%s  %s" % ["ok  " if ok else "FAIL", what])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")
	yield(get_tree(), "idle_frame")


func _shot(what: String):
	yield(_wait(6), "completed")
	if shots:
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/craft_%s_%s.png" % [world.config["id"], what])


func _mouse(at: Vector2, pressed = null, button = BUTTON_LEFT):
	var event
	if pressed == null:
		event = InputEventMouseMotion.new()
		event.relative = Vector2(4, 0)
		event.button_mask = BUTTON_MASK_LEFT if Input.is_mouse_button_pressed(BUTTON_LEFT) else 0
	else:
		event = InputEventMouseButton.new()
		event.button_index = button
		event.pressed = pressed
	event.position = at
	event.global_position = at
	Input.parse_input_event(event)
	Input.flush_buffered_events()


func _on_screen(at: Vector3):
	return world.camera_rig.camera.unproject_position(at)


func _tap(action: String, frames = 2):
	for on in [true, false]:
		var event = InputEventAction.new()
		event.action = action
		event.pressed = on
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		yield(_wait(frames if on else 2), "completed")


func _sweep(from: Vector2, to: Vector2, frames = 12):
	_mouse(from)
	yield(_wait(2), "completed")
	_mouse(from, true)
	yield(_wait(2), "completed")
	for i in range(1, frames + 1):
		_mouse(from.linear_interpolate(to, float(i) / frames))
		yield(_wait(1), "completed")
	yield(_wait(2), "completed")
	_mouse(to, false)
	yield(_wait(2), "completed")


func _rails():
	var result = []
	for uid in world.objects.objects:
		if world.objects.catalog.items[world.objects.objects[uid].state["item"]].get("rail", false):
			result.append(uid)
	return result


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestCraft%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	SaveManager.set_setting("panel_folded", false)
	shots = "shots" in OS.get_cmdline_args()
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	yield(_wait(20), "completed")
	yield(_town_track(), "completed")
	world.objects.load_from([])
	yield(_wait(5), "completed")
	yield(_ring(), "completed")
	yield(_hand(), "completed")
	yield(_panel(), "completed")
	print("%s craft: %d checks, %d failed" % [world.config["id"], checks, failures])
	SaveManager.root = "Saves"
	get_tree().quit(failures)


## The track that a country starts with can be taken away piece by piece.
func _town_track():
	var b = world.builder
	world.set_building(true)
	var all = _rails()
	check(all.size() > 10, "the country starts with track (%d)" % all.size())
	var before = all.size()
	for uid in all.duplicate():
		b.cancel()
		b._select(uid)
		b.delete_selected()
		if world.objects.objects.has(uid):
			check(false, "a piece at %s stays" % world.objects.objects[uid].translation)
	check(_rails().empty(), "every piece of it can be deleted")
	for _i in before:
		b.undo()
	check(_rails().size() == before, "and comes back by undoing")
	yield(_wait(10), "completed")
	check(not world.traffic.trains.empty(), "then the train runs again")
	b._select(_rails()[int(before / 2)])
	check(b.on_track(), "a piece of track can be taken as a line")
	b.next_color()
	check(b.tool_now == BuildController.Tool.AREA and b.district.step == District.Step.CHOSEN and b.district.uids.size() > 8, "the whole line is marked (%d of %d)" % [b.district.uids.size(), before])
	b.delete_selected()
	yield(_wait(10), "completed")
	check(_rails().size() < before - 8, "and deleted at once")
	b.undo()
	check(_rails().size() == before, "one step brings all of it back")
	b.cancel()


func _put(item: String, x: float, z: float, turn = 0.0):
	var at = world.objects.snap(item, Vector3(x, 0, z), turn, true)
	var state = WorldObjects.make_state(item, at, turn, 0)
	var why = world.objects.problem_with(state)
	check(why == "" and abs(at.x - x) < 0.1 and abs(at.z - z) < 0.1, "%s fits at %s %s (%s)" % [item, x, z, why])
	return world.objects.edit(0, state)


func _ring():
	_put("rail_curve", -17, -9, 0)
	_put("rail_curve", 17, -9, 270)
	_put("rail_curve", 17, 11, 180)
	_put("rail_curve", -17, 11, 90)
	for i in 14:
		_put("rail", -13 + i * 2, -11, 90)
		_put("rail", -13 + i * 2, 13, 90)
	for i in 7:
		_put("rail", -19, -5 + i * 2)
		_put("rail", 19, -5 + i * 2)
	var one = _put("station", 0, -14)
	var two = _put("station", 0, 16, 180)
	yield(_wait(20), "completed")
	var lines = RailNetwork.find_lines(world.objects)
	check(lines.size() == 1 and lines[0].get("closed", false) and abs(lines[0]["length"] - (28 * 2 + 14 * 2 + TAU * 5.0)) < 0.6, "four bends and straight track make one round line")
	if lines.empty():
		return
	check(lines[0]["platforms"].size() == 2, "with both stations (%d)" % lines[0]["platforms"].size())
	check(world.traffic.trains.size() == 1, "a train runs on it")
	if world.traffic.trains.empty():
		return
	var train = world.traffic.trains[0]
	world.camera_rig.global_translation = Vector3(0, 3, 0)
	var stops = {}
	var travelled = 0.0
	var worst = 0.0
	var off = 0.0
	var last = train._cars[0].global_translation
	for i in 60 * 70:
		yield(get_tree(), "physics_frame")
		var now = train._cars[0].global_translation
		worst = max(worst, now.distance_to(last))
		travelled += now.distance_to(last)
		last = now
		var on = lines[0]["curve"].get_closest_point(now)
		off = max(off, Vector2(on.x - now.x, on.z - now.z).length())
		if train.here >= 0:
			stops[train.here] = true
		if i == 1500:
			yield(_shot("ring"), "completed")
			last = train._cars[0].global_translation
	if travelled < 130.0:
		print("   waits for ", train._blocker, " player ", world.player, " vehicles ", world.traffic.vehicles, " waited ", train._waited)
		for brain in world.npcs.brains:
			if brain.character == train._blocker:
				print("   ", brain.profile["id"], " ", brain.activity, " at ", brain.character.global_translation, " walking ", brain.is_walking(), " steps ", brain._steps, " train ", train.position_now())
	check(travelled > 130.0, "it goes all the way round (%.0f m)" % travelled)
	check(worst < 0.5, "without a jump (%.2f m)" % worst)
	check(off < 0.6, "and stays on the track (%.2f m)" % off)
	check(stops.size() == 2, "and stops at both stations %s" % [stops])
	var gate = train.offset_of(Vector3(13, 0, 13))
	check(gate > 0.0 and train.offset_of(Vector3(0, 0, 0)) < -999.0, "places on the track are found")
	# Riding along round the bends.
	var p = world.pastimes
	world.set_building(false)
	world.player.teleport(lines[0]["platforms"][0]["at"] + Vector3.UP * 0.1)
	yield(_wait(20), "completed")
	var waited = 0
	while (train.here >= 0 or train.speed < 5.0 or train.position_now().distance_to(world.player.global_translation) < 15.0) and waited < 60 * 60:
		waited += 1
		yield(get_tree(), "physics_frame")
	p.interact()
	waited = 0
	# Somebody strolls along the rails before the train, and has to make way.
	var cleared = -1
	var stroller = world.npcs.brains[0].character
	var ahead = train.at(train.along + (train.length * 0.5 + 5.0) * train.heading)
	stroller.global_translation = Vector3(ahead.x, 0.05, ahead.z)
	# And four more stand behind each other on the rails.
	for i in range(1, 5):
		var spot = train.at(train.along + (train.length * 0.5 + 5.0 + i * 5.0) * train.heading)
		world.npcs.brains[i].interrupt()
		world.npcs.brains[i].character.global_translation = Vector3(spot.x, 0.05, spot.z)
	while p.kind != "train" and waited < 60 * 60:
		waited += 1
		var place = train.offset_of(stroller.global_translation)
		if place > -999.0 and cleared < 0:
			var on = train.at(place)
			stroller.global_translation += (train.at(place + 0.02 * train.heading) - on) * Vector3(1, 0, 1)
		elif cleared < 0:
			cleared = waited
		yield(get_tree(), "physics_frame")
	if p.kind != "train":
		print("   waits for ", train._blocker, " at ", train._blocker.global_translation if train._blocker != null else null, " train ", train.position_now(), " here ", train.here, " dwell ", train._dwell, " asked ", train._asked_to_leave, " kind '", p.kind, "' near ", p.near, " player at ", world.player.global_translation, " platform ", lines[0]["platforms"][0]["at"])
	check(cleared > 0 and cleared < 60 * 8, "who strolls along the rails makes way (%.1f s)" % (cleared / 60.0))
	check(p.kind == "train", "one can get in, whoever strolls along the rails (%d s)" % (waited / 60))
	yield(_wait(600), "completed")
	yield(_shot("ride"), "completed")
	p.interact()
	waited = 0
	var held = []
	while p.kind == "train" and waited < 60 * 60:
		waited += 1
		yield(get_tree(), "physics_frame")
		if waited % 120 == 0:
			held.append([waited / 60, stepify(train.along, 0.1), train.here, stepify(train._dwell, 0.1), train._asked_to_leave, train._blocker.name if train._blocker != null else ""])
	if p.kind != "":
		print("   second, along, at stop, dwell, asked, held by: ", held)
		print("   waits for ", train._blocker, " at ", train._blocker.global_translation if train._blocker != null else null, " train ", train.position_now(), " player ", world.player, " asked ", train._asked_to_leave)
	check(p.kind == "", "and out at the next stop (%s, waited %d, asked %s, at stop %s)" % [p.kind, waited, p.transit.get("_asked"), train.here])
	# Without one piece it is no ring any more.
	world.objects.edit(_uid_at(Vector3(-1, 0, 13)), {})
	yield(_wait(10), "completed")
	lines = RailNetwork.find_lines(world.objects)
	check(lines.size() == 1 and not lines[0]["closed"], "a gap opens the ring")
	yield(_wait(120), "completed")


func _uid_at(at: Vector3):
	for uid in world.objects.objects:
		if world.objects.objects[uid].translation.distance_to(at) < 0.3:
			return uid
	return 0


## With the mouse: lay a row, rub part of it out again.
func _hand():
	world.objects.load_from([])
	world.set_building(true)
	var b = world.builder
	world.camera_rig.global_translation = Vector3(0, 0, 4)
	world.camera_rig.yaw = 0.0
	world.camera_rig.pitch = deg2rad(-60)
	world.camera_rig.distance = 30.0
	yield(_wait(40), "completed")
	b.choose_item("rail")
	yield(_sweep(_on_screen(Vector3(-9, 0, -3)), _on_screen(Vector3(9, 0, -3))), "completed")
	var laid = _rails()
	check(laid.size() == 10, "drawing lays a row of track (%d)" % laid.size())
	var straight = 0
	for uid in laid:
		straight += int(is_equal_approx(fposmod(world.objects.objects[uid].state["rotation"], 180.0), 90.0))
	check(straight == laid.size(), "that runs the way it was drawn (%d)" % straight)
	b.undo()
	check(_rails().empty(), "and is one step to undo (%d left)" % _rails().size())
	b.redo()
	check(_rails().size() == laid.size(), "or to do again")
	_put("street_lamp", 1, -1)
	yield(_shot("drawn"), "completed")
	yield(_tap("build_erase"), "completed")
	check(b.eraser, "the eraser is in hand")
	yield(_sweep(_on_screen(Vector3(-9, 0, -3)), _on_screen(Vector3(-1, 0, -3))), "completed")
	check(_rails().size() == 5, "it rubs out what it is drawn over (%d left)" % _rails().size())
	yield(_sweep(_on_screen(Vector3(1, 0, -3)), _on_screen(Vector3(1, 0, -1))), "completed")
	var lamps = 0
	for object in world.objects.objects.values():
		lamps += int(object.state["item"] == "street_lamp")
	check(lamps == 1, "but only things of one kind")
	b.toggle_eraser()
	check(not b.eraser, "and is put away")
	# A tree beside the track does not get in the way of choosing it.
	var before = _rails().size()
	b._select(0)
	_mouse(_on_screen(Vector3(5, 0.1, -3)))
	yield(_wait(3), "completed")
	_mouse(_on_screen(Vector3(5, 0.1, -3)), true)
	_mouse(_on_screen(Vector3(5, 0.1, -3)), false)
	yield(_wait(2), "completed")
	check(b.on_track(), "a click selects track")
	yield(_tap("build_delete"), "completed")
	check(_rails().size() == before - 1, "and the key deletes it")


func _panel():
	var hud = world.hud
	var b = world.builder
	hud.fold(false)
	b.choose_item("bench")
	hud._show_category("nature")
	yield(_wait(5), "completed")
	var tall = hud._panel.rect_size
	yield(_shot("panel_open"), "completed")
	# Dragging a picture to the third slot.
	var tile = hud._items.get_child(2)
	var id = tile.get_meta("id")
	var slot = hud._bar._tiles[2]
	yield(_sweep(tile.get_global_rect().get_center(), slot.get_global_rect().get_center(), 14), "completed")
	var held = world.hands.inventory.slots[2]
	check(held != null and held["id"] == id, "a thing dragged from the panel lands in the slot (%s, %s)" % [id, held])
	b.cancel()
	yield(_tap("build_fold"), "completed")
	yield(_wait(4), "completed")
	check(hud.folded and hud._panel.rect_size.y < tall.y * 0.45, "the panel folds (%s to %s)" % [tall, hud._panel.rect_size])
	check(get_viewport().get_visible_rect().encloses(hud._panel.get_global_rect()) and get_viewport().get_visible_rect().encloses(hud._bar.get_global_rect()), "panel and quick slots stay on the screen")
	check(not hud._panel.get_global_rect().intersects(hud._bar.get_global_rect()), "without covering each other")
	yield(_shot("panel_folded"), "completed")
	world.hands.inventory.choose(2)
	yield(_wait(2), "completed")
	check(b.item_id == id, "a slot still gives its thing (%s)" % b.item_id)
	b.choose_item("fountain")
	yield(_tap("build_fold", 45), "completed")
	var there = false
	for entry in world.hands.inventory.slots:
		there = there or entry != null and entry["id"] == "fountain"
	check(there and hud.folded, "holding the button keeps what is in hand")
	yield(_tap("build_fold"), "completed")
	yield(_wait(4), "completed")
	check(not hud.folded and abs(hud._panel.rect_size.y - tall.y) < 4.0, "and it opens again")
	check(SaveManager.load_settings().get("panel_folded") == false, "it is remembered")
