extends Node
## Blocks, quick slots, the bag, cooking, eating and sharing.
##   godot --path . res://tests/inventory.tscn -- ID [shots]

var failures = 0
var checks = 0
var world
var shots = false


func check(ok, what: String):
	checks += 1
	failures += int(not ok)
	print("%s  %s" % ["ok  " if ok else "FAIL", what])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")
	yield(get_tree(), "idle_frame")


func _shot(what: String):
	yield(_wait(8), "completed")
	if shots:
		yield(VisualServer, "frame_post_draw")
		var picture = get_viewport().get_texture().get_data()
		picture.flip_y()
		picture.save_png("res://tests/output/inv_%s_%s.png" % [world.config["id"], what])


func _press(action: String):
	for on in [true, false]:
		var event = InputEventAction.new()
		event.action = action
		event.pressed = on
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		yield(get_tree(), "physics_frame")
		yield(get_tree(), "physics_frame")


func _button(root, text: String):
	for button in U.buttons(root):
		if button.text == text and button.is_visible_in_tree():
			return button
	return null


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestInventory%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	# Windows hands out the same number again.
	SaveManager.set_setting("favourites_" + TestCountry.id(), [])
	shots = "shots" in OS.get_cmdline_args()
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	yield(_wait(20), "completed")
	yield(_blocks(), "completed")
	yield(_slots(), "completed")
	yield(_bag(), "completed")
	yield(_venue(), "completed")
	yield(_together(), "completed")
	yield(_all_food(), "completed")
	yield(_own_buttons(), "completed")
	yield(_touching(), "completed")
	yield(_lesson(), "completed")
	print("%d checks, %d failed" % [checks, failures])
	get_tree().quit(failures)


func _blocks():
	var o = world.objects
	o.load_from([])
	var at = Vector3(4.5, 0, 4.5)
	var state = WorldObjects.make_state("block_brick", o.snap("block_brick", at, 0.0, true), 0.0, 0)
	check(o.problem_with(state, 0) == "", "a block fits on the ground")
	_place(state)
	check(o.problem_with(state, 0) != "", "not two in one place")
	var ground = float(state["position"][1])
	for level in range(1, 4):
		var up = WorldObjects.make_state("block_brick", o.snap("block_brick", Vector3(at.x, ground + level, at.z), 0.0, true), 0.0, 1)
		check(o.problem_with(up, 0) == "" and abs(up["position"][1] - ground - level) < 0.01, "level %d stands on it" % level)
		_place(up)
	check(o.objects.size() == 4 and o._blocks == 4, "four blocks, counted apart")
	var tree = WorldObjects.make_state("bench", o.snap("bench", at, 0.0, true), 0.0, 0)
	check(o.problem_with(tree, 0) != "", "nothing else goes into them")
	var text = o.to_text()
	o.load_from(JSON.parse(text).result if typeof(text) == TYPE_STRING else text)
	var highest = 0.0
	for object in o.objects.values():
		highest = max(highest, object.translation.y)
	check(o.objects.size() == 4 and abs(highest - ground - 3.0) < 0.01, "a tower survives saving")
	o.undo()
	# By hand: aim at the tower from above and beside.
	world.set_building(true)
	world.builder.choose_item("block_wood")
	yield(_wait(4), "completed")
	var hit = get_viewport().world.direct_space_state.intersect_ray(Vector3(at.x, 20, at.z), Vector3(at.x, -5, at.z), [], PlacedObject.PICK_LAYER, false, true)
	check(not hit.empty() and abs(hit["position"].y - ground - 4.0) < 0.1, "the ray finds the top of the tower")
	world.camera_rig.global_translation = at
	world.camera_rig._apply(1.0)
	yield(_wait(6), "completed")
	GameInput.using_gamepad = true
	GameInput.pointing = false
	yield(_wait(6), "completed")
	var spot = world.builder._block_point()
	check(spot != null and spot.y > ground - 0.1, "aiming gives a place (%s)" % [spot])
	var house = []
	for x in 5:
		for z in 4:
			for y in 3:
				if (x in [0, 4] or z in [0, 3]) and not (x == 2 and z == 3 and y < 2):
					house.append(["block_glass" if y == 1 and x in [1, 3] else "block_brick", x, y, z, 0])
			house.append(["block_roof", x, 3, z, 180 if z < 2 else 0] if z in [0, 3] else ["block_wood", x, 3, z, 0])
	for part in house:
		_place(WorldObjects.make_state(part[0], o.snap(part[0], Vector3(10.5 + part[1], ground + part[2], 8.5 + part[3]), part[4], true), part[4], 0))
	world.set_building(false)
	world.npcs.refresh_nav_if_needed()
	check(o.objects.size() == 4 + house.size(), "a small house of blocks (%d)" % house.size())
	world.player.teleport(Vector3(13, 0.2, 16.5), 0.0)
	yield(_shot("blocks"), "completed")


func _slots():
	var bag = world.hands.inventory
	bag.index = -1
	bag.put(0, "block_brick")
	bag.put(1, world.foods.ids()[0])
	bag.put(2, null)
	yield(_press("slot_1"), "completed")
	check(bag.index == 0 and world.hands.prompt() != "", "a key takes slot 1: %s" % world.hands.prompt())
	yield(_press("hotbar_next"), "completed")
	check(bag.index == 1 and world.hands.dish != "", "next one: %s" % world.hands.prompt())
	yield(_shot("carry"), "completed")
	yield(_press("hotbar_next"), "completed")
	check(bag.index == 3, "empty slots are skipped")
	bag.choose(1)
	yield(_press("interact"), "completed")
	yield(_wait(30), "completed")
	check(world.hands._eating, "eating")
	yield(_shot("eating"), "completed")
	yield(_wait(200), "completed")
	check(not world.hands._eating and world.hands.dish != "", "and done")
	bag.choose(0)
	_alone()
	yield(_press("interact"), "completed")
	check(world.building and world.builder.item_id == "block_brick", "using a block starts building")
	yield(_shot("build"), "completed")
	bag.put(3, "block_stone")
	bag.choose(3)
	check(world.builder.item_id == "block_stone", "a slot changes the block in hand")
	world.set_building(false)
	bag.index = -1
	bag.emit_signal("changed")
	var again = Inventory.new(world.config["id"], world.objects_catalog(), world.foods)
	check(again.slots[3] != null and again.slots[3]["id"] == "block_stone", "the slots are kept")


func _bag():
	yield(_press("bag"), "completed")
	var bag = world.hud.overlay
	check(bag is BagScreen, "the bag opens")
	if bag == null:
		return
	for group in Inventory.GROUPS:
		bag._show_group(group[0])
		yield(_wait(1), "completed")
		var none = 0
		for tile in bag._grid.get_children():
			if tile.has_meta("id") and tile.get_node("Picture").texture == null:
				none += 1
		check(bag._entries().size() > 0, "%s: %d things, %d without a picture" % [group[0], bag._entries().size(), none])
	bag._show_group("buildings")
	yield(_shot("bag"), "completed")
	bag._on_search("rum")
	check(bag._entries().size() < world.objects_catalog().items.size(), "searching: %d" % bag._entries().size())
	bag._on_search("")
	bag._show_group("food")
	yield(_shot("bag_food"), "completed")
	bag._next_slot = 4
	bag._put_next()
	check(world.hands.inventory.slots[4] != null, "into slot 5")
	bag._toggle_favourite()
	check(world.hud.favourites().size() > 0, "marked with a heart")
	bag._start_cooking()
	yield(_wait(5), "completed")
	yield(_shot("cook"), "completed")
	var kitchen = bag._kitchen
	for need in kitchen._needs:
		kitchen._put(need)
		yield(_wait(3), "completed")
	for i in 3:
		kitchen._on_stir()
		yield(_wait(3), "completed")
	check(kitchen._done, "cooked")
	yield(_wait(50), "completed")
	yield(_shot("cooked"), "completed")
	kitchen.emit_signal("ready_to_eat")
	yield(_wait(5), "completed")
	check(world.hud.overlay == null and world.hands.dish != "", "and in hand: %s" % world.hands.dish)
	world.hands.empty()


## Whoever walks by gets the button first, which is right but not what is tried.
func _alone():
	for brain in world.npcs.brains:
		if brain.character.global_translation.distance_to(world.player.global_translation) < 9.0:
			brain.interrupt()
			brain.character.teleport(Vector3(-60, 0.3, 14), 0.0)
	world.life.animals.set_physics_process(false)
	for animal in world.life.animals.animals:
		if animal.global_translation.distance_to(world.player.global_translation) < 9.0:
			animal.global_translation = Vector3(-64, animal.global_translation.y, 14)


func _venue():
	world.objects.load_from([])
	var uid = _place(WorldObjects.make_state("cafe", world.objects.snap("cafe", Vector3(-20, 0, 0), 0.0, true), 0.0, 0))
	yield(_wait(5), "completed")
	var size = world.objects_catalog().footprint("cafe")
	world.player.teleport(Vector3(-20, 0.2, size.y * 0.5 + 0.9))
	yield(_wait(30), "completed")
	check(world.pastimes.prompt() != "", "the cafe offers: %s" % world.pastimes.prompt())
	_alone()
	yield(_press("interact"), "completed")
	check(world.hud.overlay is BagScreen and world.hud.overlay._only_food, "its menu opens")
	yield(_shot("venue"), "completed")
	if world.hud.overlay != null:
		world.hud.overlay._show_group("drink")
		world.hud.overlay._take()
	yield(_wait(5), "completed")
	check(Foods.is_drink(world.hands.dish), "a drink in hand: %s" % world.hands.dish)
	# Give it to a resident.
	var guest = world.npcs.brains[0]
	guest.interrupt()
	world.player.teleport(Vector3(-40, 0.2, 14))
	guest.character.teleport(Vector3(-41.2, 0.2, 13), 0.0)
	yield(_wait(12), "completed")
	check(world.hands.guest() == guest or world.hands.guest() != null, "someone to share with: %s" % world.hands.share_words())
	check(world.controller.target() == "share", "the button would give it (%s)" % world.controller.target())
	yield(_press("interact"), "completed")
	yield(_wait(20), "completed")
	if world.npcs.resident_near(world.player) != null:
		guest = world.npcs.resident_near(world.player)
	check(guest._dish != null and guest._dish.visible, "the resident holds it")
	yield(_shot("share"), "completed")
	var seat = _place(WorldObjects.make_state("picnic_table", world.objects.snap("picnic_table", Vector3(-30, 0, 0), 0.0, true), 0.0, 0))
	yield(_wait(5), "completed")
	world.player.teleport(Vector3(-30, 0.2, 2.2))
	yield(_wait(20), "completed")
	world.pastimes.interact()
	yield(_wait(10), "completed")
	check(world.pastimes.kind == "picnic", "seated: %s" % world.pastimes.help())
	yield(_wait(110), "completed")
	world.pastimes.press()
	yield(_wait(20), "completed")
	yield(_shot("table"), "completed")
	check(world.hands._eating, "eating at the table")
	world.pastimes.stop()
	world.hands.empty()


func _together():
	GameInput.set_second(7)
	GameInput.emit_signal("second_joined")
	yield(_wait(20), "completed")
	check(world.hands2 != null and world.hands2.inventory != world.hands.inventory, "the second player has slots of their own")
	world.hands2.inventory.choose(0)
	check(world.hands.inventory.index == -1, "choosing does not touch those of the first")
	world.hands.take(world.foods.ids()[1])
	world.hands2.empty()
	world.player2.teleport(world.player.global_translation + Vector3(1.5, 0.1, 0))
	yield(_wait(15), "completed")
	world.hands.share()
	check(world.hands2.dish == world.foods.ids()[1], "they are given a dish")
	yield(_shot("together"), "completed")
	world.hud.open_bag(world.hands2)
	yield(_wait(5), "completed")
	check(world.hud.overlay._inventory == world.hands2.inventory and world.hud._bag_swapped, "their own bag, with their own controller")
	world.hud.overlay.close()
	yield(_wait(5), "completed")
	check(not world.hud._bag_swapped and GameInput.second == 7, "and everyone has their controller back")
	GameInput.set_second(-1)
	GameInput.emit_signal("second_left")
	yield(_wait(20), "completed")
	check(world.hands2 == null, "gone again")


func _all_food():
	var ids = world.foods.ids()
	var seen = {}
	for id in ids:
		var mesh = Foods.mesh(id)
		var size = mesh.get_aabb().size
		seen[mesh] = true
		if size.x > 1.1 or size.y > 0.66 or size.z > 0.9 or ItemIcons.of("food", id.substr(5)) == null:
			check(false, "%s fits in the hand (%s)" % [id, size])
	check(ids.size() >= 10 and seen.size() == ids.size(), "%d dishes and drinks, each with a model of its own" % ids.size())
	yield(_wait(1), "completed")


func _place(state: Dictionary):
	return world.objects.edit(0, state)


func _own_buttons():
	GameInput.using_gamepad = true
	check(GameInput.pad_of("interact") == "B" and GameInput.hint("{Use}") == GameInput.sign_of("B"), "the usual buttons")
	var event = InputEventJoypadButton.new()
	event.button_index = GameInput._placed(JOY_L)
	check(GameInput.remap("interact", event) == "" and GameInput.pad_of("interact") == "LB" and GameInput.pad_of("hotbar_prev") == "B", "two buttons change places")
	check(GameInput.hint("{Use}") == GameInput.sign_of("LB"), "and the hints say so")
	event.button_index = JOY_START
	check(GameInput.remap("jump", event) != "", "Start stays the menu")
	var key = InputEventKey.new()
	key.physical_scancode = KEY_P
	check(GameInput.remap("jump", key) == "" and GameInput.key_of("jump") == "P", "a key of one's own")
	GameInput.use_settings()
	check(GameInput.key_of("jump") == "P" and GameInput.pad_of("interact") == "LB", "kept in the settings")
	world.hud._open_screen("settings")
	yield(_wait(5), "completed")
	var page = null
	for child in world.hud.overlay.column.get_children():
		if child is SettingsPage:
			page = child
	page._open(page._pages.size() - 1)
	yield(_shot("buttons"), "completed")
	for button in page._own:
		if button.get_meta("action") == "jump" and button.get_meta("kind") == "pad":
			page._listen(button)
	var press = InputEventJoypadButton.new()
	press.button_index = JOY_R3
	press.pressed = true
	Input.parse_input_event(press)
	yield(_wait(4), "completed")
	check(GameInput.pad_of("jump") == "R3", "set on the screen: %s" % GameInput.pad_of("jump"))
	page._forget()
	check(GameInput.pad_of("jump") == "A" and GameInput.key_of("jump") == "Spasi" and GameInput.own_keys.empty(), "and all put back")
	world.hud.overlay.close()
	yield(_wait(4), "completed")


func _finger(index: int, at: Vector2, on: bool):
	var event = InputEventScreenTouch.new()
	event.index = index
	event.position = at
	event.pressed = on
	Input.parse_input_event(event)


func _touching():
	yield(_wait(1), "completed")
	if GameInput.is_console():
		return
	world.player.teleport(Vector3(-40, 0.2, 14))
	_finger(0, Vector2(640, 300), true)
	yield(_wait(4), "completed")
	_finger(0, Vector2(640, 300), false)
	yield(_wait(4), "completed")
	check(GameInput.touching and world.hud._touch.visible, "touching brings the round stick")
	var from = world.player.global_translation
	var yaw = world.camera_rig.yaw
	_finger(0, Vector2(118, 540), true)
	_finger(1, Vector2(800, 300), true)
	yield(_wait(20), "completed")
	var drag = InputEventScreenDrag.new()
	drag.index = 1
	drag.position = Vector2(700, 300)
	drag.relative = Vector2(-100, 0)
	Input.parse_input_event(drag)
	yield(_wait(10), "completed")
	yield(_shot("touch"), "completed")
	check(world.player.global_translation.distance_to(from) > 0.8, "it walks (%.1f)" % world.player.global_translation.distance_to(from))
	check(abs(world.camera_rig.yaw - yaw) > 0.3, "a second finger looks around")
	_finger(0, Vector2(118, 540), false)
	_finger(1, Vector2(700, 300), false)
	yield(_wait(30), "completed")
	check(GameInput.move_vector() == Vector2.ZERO, "and it stops")
	_finger(0, Vector2(1190, 600), true)
	yield(_wait(5), "completed")
	check(world.player.velocity.y > 1.0 or world.player.translation.y > 0.3, "the big button jumps")
	_finger(0, Vector2(1190, 600), false)
	yield(_wait(10), "completed")
	var key = InputEventKey.new()
	key.scancode = KEY_CONTROL
	key.pressed = true
	Input.parse_input_event(key)
	yield(_wait(4), "completed")
	check(not GameInput.touching, "a key puts it away")


func _lesson():
	world.hands.empty()
	world.objects.load_from([])
	world.player.teleport(Vector3(-20, 0.2, 20), 0.0)
	yield(_wait(10), "completed")
	world.hud.lesson.start()
	var lesson = world.hud.lesson
	yield(_wait(3), "completed")
	yield(_shot("lesson"), "completed")
	Input.action_press("move_forward")
	yield(_wait(90), "completed")
	Input.action_release("move_forward")
	check(lesson.step == 1, "walked")
	world.camera_rig.yaw += 0.4
	yield(_wait(3), "completed")
	world.camera_rig.yaw += 0.5
	yield(_wait(3), "completed")
	check(lesson.step == 2, "looked")
	yield(_press("jump"), "completed")
	yield(_wait(20), "completed")
	check(lesson.step == 3, "jumped")
	world.hands.inventory.choose(1)
	yield(_wait(3), "completed")
	world.hud.open_bag(world.hands)
	yield(_wait(3), "completed")
	world.hud.overlay._show_group("food")
	world.hud.overlay._take()
	yield(_wait(3), "completed")
	check(lesson.step == 5, "slot and bag")
	world.hands.use()
	yield(_wait(5), "completed")
	world.set_building(true)
	yield(_wait(5), "completed")
	check(lesson.step == 7, "ate and builds")
	world.objects.edit(0, WorldObjects.make_state("bench", Vector3(20, 0, 10), 0.0, 0))
	yield(_wait(5), "completed")
	world.set_building(false)
	yield(_wait(5), "completed")
	check(not lesson.running() and SaveManager.load_settings().get("lesson_done", false) == true, "the lesson is done")
