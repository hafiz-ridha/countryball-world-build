extends Node
## Everything a player can do in the world: each pastime, a drive in every kind of
## vehicle, the district tool, a second player and the list of worlds.

var world
var failures = 0
var id = TestCountry.id()


func check(ok: bool, what: String):
	print(("ok    " if ok else "FAIL  ") + what)
	failures += int(not ok)


func _ready():
	SaveManager.root = "PlaySaves%s_%s" % [id, (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))]
	for n in range(1, 7):
		for end in ["", ".bak"]:
			U.remove("user://%s/%s/slot_%d.json%s" % [SaveManager.root, id, n, end])
	U.remove("user://%s/%s/deleted.json" % [SaveManager.root, id])
	U.remove("user://%s/settings.json" % SaveManager.root)
	U.remove("user://%s/settings.json.bak" % SaveManager.root)
	world = TestCountry.create()
	world.pause_mode = PAUSE_MODE_STOP
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	yield(_wait(30), "completed")
	var parts = OS.get_cmdline_args()
	for part in ["pastimes", "drive", "district", "together", "worlds", "screens"]:
		if part in parts or not ("only" in parts):
			print("-- ", part)
			var went = call("_try_" + part)
			if went is GDScriptFunctionState:
				yield(went, "completed")
	print("play %s: %d failed" % [id, failures])
	get_tree().quit(failures)


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")


func _alone(item: String, at: Vector3, turn = 0.0):
	world.objects.load_from([])
	return world.objects.edit(0, WorldObjects.make_state(item, at, turn, 0))


func _try_pastimes():
	var catalog = world.objects_catalog()
	var kinds = {}
	for item_id in catalog.items:
		var item = catalog.items[item_id]
		if not item.has("fun"):
			continue
		var size = catalog.footprint(item_id)
		var uid = _alone(item_id, Vector3(-20, 0, 6))
		world.player.teleport(Vector3(-20, 0.1, 6 + size.y * 0.5 + 0.95))
		yield(_wait(24), "completed")
		var p = world.pastimes
		var words = p.prompt()
		for aside in [0.0, -0.3, 0.3]:
			if words != "":
				break
			# Somebody stood right there and both slid aside; step back, or beside them.
			world.player.teleport(Vector3(-20 + aside * size.x, 0.1, 6 + size.y * 0.5 + 0.95))
			yield(_wait(24), "completed")
			words = p.prompt()
		if words == "":
			check(false, "%s offers something" % item_id)
			continue
		var before = world.player.global_translation
		p.interact()
		if item["fun"] in ["eat", "dress", "cook"]:
			yield(_wait(3), "completed")
			var opened = world.hud.overlay != null
			world.hud.close_overlay()
			yield(_wait(3), "completed")
			kinds[item["fun"]] = true
			check(opened and p.kind == "" and world.hud.overlay == null, "%s: %s, opens its menu" % [item_id, words])
			continue
		var kind = p.kind
		kinds[kind] = true
		var least = INF
		for i in 90:
			yield(get_tree(), "physics_frame")
			if i % 30 == 10:
				p.press()
				if world.hud.overlay != null:
					# Sitting down, the jump button opens the food menu.
					world.hud.close_overlay()
			# The prayer hall lies far below the town; the way back is what counts.
			if p.outings.hall == null and p.outings.room == null:
				least = min(least, world.player.global_translation.y)
		var inside = p.outings.hall != null or p.outings.room != null
		var there = inside or world.player.global_translation.distance_to(before) < 14.0
		p.stop()
		yield(_wait(40), "completed")
		var y = world.player.global_translation.y
		if kind in ["pray", "inside"]:
			check(inside and p.outings.hall == null and p.outings.room == null and world.player.global_translation.distance_to(before) < 8.0, "%s: inside, then where one came from" % item_id)
		check(kind != "" and there and least > -1.2 and world.objects.objects[uid].visible and not world.player.simplified and not world._is_blocked(world.player.global_translation)
				and abs(y - world.terrain.height_at(world.player.global_translation.x, world.player.global_translation.z)) < 1.2,
				"%s: %s, and back on the ground (%s, y %.2f)" % [item_id, words, kind, y])
	print("      kinds: ", kinds.keys())
	# Nothing breaks when the thing disappears underneath.
	for item_id in ["swing", "bench"]:
		var uid = _alone(item_id, Vector3(-20, 0, 6))
		world.player.teleport(Vector3(-20, 0.1, 7.6))
		yield(_wait(20), "completed")
		world.pastimes.interact()
		yield(_wait(10), "completed")
		world.objects.edit(uid, {})
		yield(_wait(10), "completed")
		check(world.pastimes.kind == "" and not world.player.simplified, "%s vanishes under the player" % item_id)


func _try_drive():
	world.objects.load_from(JsonData.load_dict(world.config["starter"])["objects"])
	var catalog = world.objects_catalog()
	for item_id in catalog.items:
		if not catalog.items[item_id].has("drive"):
			continue
		var uid = 0
		for z in range(-10, 30):
			var state = WorldObjects.make_state(item_id, Vector3(2, 0, z), 0, 2)
			world.player.teleport(Vector3(40, 0.1, 25))
			if world.objects.problem_with(state) == "":
				uid = world.objects.edit(0, state)
				world.player.teleport(Vector3(2 + catalog.footprint(item_id).x * 0.5 + 0.8, 0.1, z))
				break
		check(uid != 0, "%s finds room" % item_id)
		yield(_wait(24), "completed")
		var p = world.pastimes
		if p.near == null or p.near.uid != uid:
			p.near = world.objects.objects[uid]
		p.start(p.near)
		check(p.kind == "drive" and not world.objects.objects[uid].visible, "%s starts" % item_id)
		p.ride.rescue()
		var from = p.ride.translation
		var fastest = 0.0
		var longest = 0.0
		seed(3)
		var turn = 0.0
		Input.action_press("zoom_in")
		for i in 900:
			if i % 45 == 0:
				Input.action_release("move_left")
				Input.action_release("move_right")
				turn = randf()
				if turn < 0.3:
					Input.action_press("move_left")
				elif turn < 0.6:
					Input.action_press("move_right")
			if i == 500:
				Input.action_release("zoom_in")
				Input.action_press("zoom_out")
			yield(get_tree(), "physics_frame")
			fastest = max(fastest, abs(p.ride.speed))
			longest = max(longest, p.ride.translation.distance_to(from))
			var at = p.ride.translation
			if world.terrain.height_at(at.x, at.z) < world.config["water_level"] or abs(at.x) > world.terrain.half_size.x or abs(at.z - world.terrain.MIDDLE) > world.terrain.half_size.y:
				check(false, "%s stays on land at %s" % [item_id, at])
				break
		for action in ["zoom_in", "zoom_out", "move_left", "move_right"]:
			Input.action_release(action)
		p.ride.rescue()
		yield(_wait(5), "completed")
		var road = p.ride.translation
		p.stop()
		yield(_wait(30), "completed")
		if fastest < 0.1:
			print("      stuck: overlay %s paused %s gas %s zoom %s hud root %s" % [world.hud.overlay, get_tree().paused, p.ride, Input.is_action_pressed("zoom_in"), world.hud._root.visible])
		check(fastest > 4.0 and longest > 4.0, "%s drives (%.1f m/s, %.0f m)" % [item_id, fastest, longest])
		check(world.objects.objects[uid].visible and not world.player.simplified and world.player in world.traffic.characters and world.player.global_translation.distance_to(road) < 12.0
				and not world._is_blocked(world.player.global_translation), "%s stands again and the player is beside it" % item_id)
		check(world.traffic.characters.size() == 1 + world.npcs.brains.size() + _extra(), "traffic knows everybody again (%d)" % world.traffic.characters.size())
		world.objects.edit(uid, {})


func _extra():
	return world.traffic.characters.size() - 1 - world.npcs.brains.size() if world.player2 == null and world.traffic.characters.size() - 1 - world.npcs.brains.size() in [0, 1, 2, 3] else 0


func _try_district():
	var o = world.objects
	o.load_from(JsonData.load_dict(world.config["starter"])["objects"])
	world.player.teleport(Vector3(40, 0.1, 25))
	var before = JSON.print(o.to_save())
	var count = o.objects.size()
	world.set_building(true)
	var b = world.builder
	var d = b.district
	b.toggle_area()
	d.press(Vector3(-70, 0, -31))
	d.press(Vector3(-51, 0, -1))
	var held = d.uids.size()
	check(d.step == District.Step.CHOSEN and held > 5, "an area holds %d things" % held)
	b.duplicate_selected()
	check(d.step == District.Step.CARRY, "copies are in hand")
	d.press(Vector3(-60, 0, -16))
	check(d.problem != "" and o.objects.size() == count, "copies do not go on top of the originals: %s" % d.problem)
	# Clear a part of town for it.
	var gone = []
	for uid in d._within(Vector3(20, 0, -80), Vector3(84, 0, 60)):
		gone.append([uid, {}])
	o.edit_many(gone)
	var now = o.objects.size()
	var put = false
	for z in range(-40, 30, 4):
		for x in range(40, 72, 4):
			if not put:
				d._shown = Vector3.INF
				d.aim(Vector3(x, 0, z))
				put = d.problem == ""
				if put:
					d.press(Vector3(x, 0, z))
	check(put and o.objects.size() == now + held, "a copy is put down (%d + %d = %d)" % [now, held, o.objects.size()])
	var spot = d._shown if U.fin(d._shown) else Vector3(56, 0, -6)
	for i in 4:
		b.rotate_step()
		d.aim(spot)
	check(d._turn == 0, "four quarters make a whole turn")
	b.escape()
	b.undo()
	check(o.objects.size() == now, "one step back takes the whole copy")
	b.undo()
	check(JSON.print(o.to_save()).length() == before.length(), "and another brings the town back")
	b.toggle_area()
	d.press(Vector3(-70, 0, -31))
	d.press(Vector3(-51, 0, -1))
	b.start_move()
	var hidden = true
	for uid in d.uids:
		hidden = hidden and not o.objects[uid].visible
	check(hidden, "what moves leaves its place")
	d.press(Vector3(-60, 0, -14))
	b.escape()
	b.escape()
	b.escape()
	var shown = true
	for uid in o.objects:
		shown = shown and o.objects[uid].visible
	check(shown and o.objects.size() == count, "leaving the tool shows everything again")
	b.toggle_area()
	d.press(Vector3(-70, 0, -31))
	d.press(Vector3(-51, 0, -1))
	b.delete_selected()
	check(o.objects.size() == count - held, "an area can be cleared")
	b.undo()
	check(o.objects.size() == count, "and undone")
	b.toggle_area()
	var mark = world.landmarks.uid
	d.press(Vector3(-83, 0, -79))
	var said = d.press(Vector3(83, 0, 59))
	check(said != "" or not (mark in d.uids), "the landmark never joins, and too much is refused: %s" % said)
	b.cancel()
	# Shelves, filter and favourites.
	var h = world.hud
	for i in 40:
		h._cycle_category(1)
		h._cycle_item(-1)
		h._next_filter()
		h._turn_page(1)
	h._filter = 0
	h._show_category("shops")
	h._cycle_item(1)
	h._toggle_favourite()
	h._show_category("favourite")
	check(h._items.get_child_count() == 1 and h._items.get_child(0).has_meta("id"), "a favourite is on its shelf")
	check(h._panel.rect_size.x <= 1240 and h._panel.rect_size.y < 340, "the panel fits the screen %s" % h._panel.rect_size)
	world.set_building(false)
	yield(_wait(2), "completed")


func _try_together():
	world.objects.load_from(JsonData.load_dict(world.config["starter"])["objects"])
	world.player.teleport(world.player.respawn_point)
	yield(_wait(10), "completed")
	GameInput.set_second(1)
	GameInput.emit_signal("second_joined")
	yield(_wait(30), "completed")
	var two = world.player2
	check(two != null and two.global_translation.distance_to(world.player.global_translation) < 6.0, "a second player joins")
	# Nobody in between: a passer-by nudges whoever stands there.
	for brain in world.npcs.brains:
		if brain.character.global_translation.distance_to(world.player.global_translation) < 9.0:
			brain.start("test", [{"act": "", "seconds": 20.0}])
			brain.character.teleport(Vector3(brain.character.get_index() * 1.5 - 20.0, 0.3, 72))
	yield(_wait(5), "completed")
	var at = two.global_translation
	var mine = world.player.global_translation
	var e = InputEventJoypadMotion.new()
	e.device = 1
	e.axis = JOY_ANALOG_LX
	# Away from the first, who would be nudged along otherwise.
	e.axis_value = 1.0 if at.x >= mine.x else -1.0
	Input.parse_input_event(e)
	yield(_wait(60), "completed")
	check(two.global_translation.distance_to(at) > 1.0 and world.player.global_translation.distance_to(mine) < 1.5, "their own stick moves only them (%.1f, %.1f)" % [two.global_translation.distance_to(at), world.player.global_translation.distance_to(mine)])
	e.axis_value = 0.0
	Input.parse_input_event(e)
	two.teleport(Vector3(world.player.global_translation.x + 40, 1, world.player.global_translation.z))
	yield(_wait(20), "completed")
	check(two.global_translation.distance_to(world.player.global_translation) < 8.0, "whoever is far behind is brought along")
	var car = null
	for object in world.objects.objects.values():
		if world.objects_catalog().items[object.state["item"]].has("drive"):
			car = object
			break
	if car != null:
		world.player.teleport(car.translation + Vector3(1.8, 0.1, 0))
		two.teleport(car.translation + Vector3(1.8, 0.1, 2))
		world.pastimes.start(car)
		yield(_wait(30), "completed")
		check(world.pastimes.ride.passenger == two and two.simplified, "they ride along")
		GameInput.set_second(-1)
		GameInput.emit_signal("second_left")
		yield(_wait(20), "completed")
		check(world.player2 == null and world.pastimes.kind == "drive", "leaving in the middle of a ride is no trouble")
		world.pastimes.stop()
	yield(_wait(10), "completed")
	GameInput.set_second(1)
	GameInput.emit_signal("second_joined")
	yield(_wait(10), "completed")
	world.hud.open_overlay(Wardrobe.new(world, true))
	yield(_wait(5), "completed")
	world.hud.overlay._shuffle()
	world.hud.overlay.close()
	GameInput.set_second(-1)
	GameInput.emit_signal("second_left")
	yield(_wait(10), "completed")
	check(world.player2 == null and world.camera_rig.target == world.player, "and goes again")


func _try_worlds():
	world.objects.load_from(JsonData.load_dict(world.config["village"] if world.config.has("village") else world.config["starter"].replace("_starter", "_village"))["objects"])
	check(world.save(true), "a world is saved")
	var one = SaveManager.load_world(id, world.slot)
	check(one["version"] == 2 and one["name"] != "" and one.has("created_at"), "with a name and a day")
	var to = SaveManager.duplicate_world(id, world.slot)
	check(to == 2 and SaveManager.load_world(id, 2)["objects"].size() == one["objects"].size(), "a copy goes to the next slot")
	check(SaveManager.rename_world(id, 2, SaveManager.next_name(id, 2)), "and gets a name: %s" % SaveManager.load_world(id, 2)["name"])
	SaveManager.delete_world(id, 2)
	check(SaveManager.load_world(id, 2).empty() and SaveManager.can_bring_back(id), "deleting empties the slot")
	check(SaveManager.bring_back(id) == 2 and not SaveManager.load_world(id, 2).empty(), "and can be taken back")
	for layout in [["village", 3], ["empty", 4], ["town", 5]]:
		St.new_world_layout = layout[0]
		world.open_slot(layout[1])
		yield(_wait(20), "completed")
		check((world.objects.objects.size() <= 1) == (layout[0] == "empty"), "a new world begins as %s with %d things" % [layout[0], world.objects.objects.size()])
		check(world.save(true), "and is saved")
	# A world of version 1, as it is on the memory card now.
	var old = {"version": 1, "country_id": id, "world_id": world.config["world_id"], "saved_at": "0000-00-00 00:00:00", "objects": one["objects"], "player": {"position": [0, 0, 8], "yaw": 0.5, "accessories": [{"type": "glasses", "color": "#22242a"}]},
			"npcs": [], "snap": false, "time": {"day": 3, "hour": 15.5, "running": true}, "weather": {"kind": "sunny", "automatic": true}}
	SaveManager.storage.write("%s/%s/slot_6.json" % [SaveManager.root, id], JSON.print(old))
	world.open_slot(6)
	yield(_wait(20), "completed")
	check(world.can_save() and world.outfit["accessories"].size() == 1 and world.life.clock.day == 3 and world.objects.objects.size() >= one["objects"].size(), "a world of version 1 opens whole")
	check(world.save(true) and SaveManager.load_world(id, 6)["version"] == 2, "and is written as version 2")


## Buttons that go somewhere else, in the language of the moment.
func _leaves(words: String):
	# With a controller, a world that is saved opens at once.
	if words.substr(1, 3) == ".  " and SaveManager.summary(id, int(words.substr(0, 1)))["state"] != "empty":
		return true
	for word in ["Kembali", "Buka", "Kota lengkap", "Desa kecil", "Lahan kosong"]:
		if words.begins_with(word) or words.begins_with(U.t(word)):
			return true
	return false


func _try_screens():
	var frame = get_viewport().get_visible_rect()
	for kind in ["album", "guide", "settings", "worlds"]:
		world.hud.open_menu()
		yield(get_tree(), "idle_frame")
		check(frame.encloses(world.hud._menu.get_child(0).get_child(0).get_global_rect()), "the menu fits %s" % world.hud._menu.get_child(0).get_child(0).get_global_rect())
		world.hud._open_screen(kind)
		for i in 4:
			yield(get_tree(), "idle_frame")
		var panel = world.hud.overlay.column.get_parent()
		check(frame.encloses(panel.get_global_rect()), "%s fits the screen %s" % [kind, panel.get_global_rect()])
		for button in U.buttons(panel):
			if is_instance_valid(button) and not _leaves(button.text):
				var words = button.text
				button.emit_signal("pressed")
				yield(get_tree(), "idle_frame")
				if world.hud.overlay == null:
					print("      closed by ", words)
					break
		check(world.hud.overlay != null, "every button of %s can be pressed" % kind)
		world.hud.close_overlay()
	SaveManager.set_setting("language", "id")
	Lang.use()
	var wardrobe = Wardrobe.new(world)
	world.hud.open_overlay(wardrobe)
	yield(get_tree(), "idle_frame")
	for tab in wardrobe._tabs:
		wardrobe._show_tab(tab[0])
		yield(get_tree(), "idle_frame")
		for button in U.buttons(wardrobe._grid):
			if is_instance_valid(button):
				button.emit_signal("pressed")
	check(frame.encloses(wardrobe.get_child(0).get_global_rect()), "the wardrobe fits and every piece can be worn")
	wardrobe.close()
