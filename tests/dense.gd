extends Node
## Building as close together as the rules allow, round the player, the
## residents, the cars and the train, with undo, redo and rubbing out.
##   AS_CONSOLE=1 godot --no-window --path . res://tests/dense.tscn -- ID buildings|roads|rails|mixed|squeeze|blocks|buttons

const WIDEST = 65000

var world
var checks = 0
var failures = 0
var id = TestCountry.id()
var most = 0
var slowest = 0


func check(fine, words):
	checks += 1
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", words])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")
	yield(get_tree(), "idle_frame")


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestDense%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	seed(7)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	yield(_wait(20), "completed")
	var mode = "mixed"
	for word in ["buildings", "roads", "rails", "squeeze", "blocks", "buttons"]:
		if word in OS.get_cmdline_args():
			mode = word
	var before = OS.get_static_memory_usage()
	if mode == "blocks":
		yield(_blocks(), "completed")
	elif mode == "squeeze":
		yield(_squeeze(), "completed")
	elif mode == "buttons":
		yield(_buttons(), "completed")
	else:
		yield(_fill(mode), "completed")
	print("memory %d -> %d MB, %d objects, widest mesh %d corners, slowest edit %d ms" % [before / 1048576, OS.get_static_memory_usage() / 1048576, world.objects.objects.size(), most, slowest])
	check(slowest < 700, "no frame or edit takes long (%d ms)" % slowest)
	check(most < WIDEST, "no joined mesh is wider than 16 bit can count (%d)" % most)
	check(world.player.global_translation.length() < 200.0, "the player is still here")
	print("%s dense %s: %d checks, %d failed" % [id, mode, checks, failures])
	get_tree().quit(int(failures > 0))


func _items(mode: String):
	var result = []
	var items = world.objects_catalog().items
	for key in items:
		var item = items[key]
		if item["category"] == "landmark" or world.objects.is_landmark(key):
			continue
		var rail = item.get("rail", false)
		if mode == "mixed" or mode == "rails" and rail or mode == "roads" and item["layer"] == "road" and not rail or mode == "buildings" and item["layer"] == "structure" and not rail:
			result.append(key)
	return result


func _fill(mode: String):
	var objects = world.objects
	var items = _items(mode)
	check(items.size() > 0, "%d kinds" % items.size())
	var area = objects.build_area
	# Room first, so that the limit does not stop the crowding.
	for uid in objects.objects.keys():
		if objects.objects[uid].translation.length() < 34.0 and not objects.is_landmark(objects.objects[uid].state["item"]):
			objects.edit(uid, {})
	yield(_wait(10), "completed")
	var placed = 0
	var people = [world.player]
	for brain in world.npcs.brains:
		people.append(brain.character)
	world.set_building(true)
	for turn in 1300:
		var item = items[randi() % items.size()]
		var middle = Vector3.ZERO
		if turn % 3 == 0:
			middle = people[randi() % people.size()].global_translation
		var at = middle + Vector3(rand_range(-15, 15), 0, rand_range(-15, 15))
		var angle = 90.0 * (randi() % 4)
		at = objects.snap(item, at, angle, true)
		var state = WorldObjects.make_state(item, at, angle, 0)
		if objects.problem_with(state) == "":
			var start = OS.get_ticks_msec()
			objects.edit(0, state)
			slowest = max(slowest, OS.get_ticks_msec() - start)
			placed += 1
			world.camera_rig.global_translation = at
		if turn % 9 == 0:
			yield(get_tree(), "physics_frame")
		if turn % 70 == 69:
			objects.undo()
			objects.undo()
			objects.redo()
			world.set_building(turn % 140 == 69)
			yield(_wait(100), "completed")
			_measure()
	check(placed > 20, "%d placed close together" % placed)
	world.set_building(false)
	yield(_wait(600), "completed")
	_measure()
	for _i in 60:
		objects.undo()
	yield(_wait(120), "completed")
	for _i in 60:
		objects.redo()
	yield(_wait(120), "completed")
	_measure()


func _measure():
	for chunk in world.objects.chunks._chunks.values():
		for node in [chunk.big, chunk.small, chunk.flat]:
			if node.mesh != null:
				for i in node.mesh.get_surface_count():
					most = max(most, node.mesh.surface_get_array_len(i))


## The most blocks that a world may hold, all on one square of land.
func _blocks():
	var objects = world.objects
	var catalog = world.objects_catalog()
	objects.load_from([])
	var widest = ""
	var corners = 0
	for key in catalog.items:
		if catalog.is_stack(key):
			var n = catalog.model(key, 0).mesh.surface_get_array_len(0)
			if n > corners:
				corners = n
				widest = key
	print("widest block %s with %d corners" % [widest, corners])
	var states = []
	for y in 4:
		for x in 19:
			for z in 19:
				states.append([0, WorldObjects.make_state(widest, Vector3(20.5 + x, y, 20.5 + z), 0.0, 0)])
	while states.size() > WorldObjects.MAX_BLOCKS:
		states.pop_back()
	var start = OS.get_ticks_msec()
	objects.edit_many(states)
	print("%d blocks in %d ms" % [states.size(), OS.get_ticks_msec() - start])
	for _i in 200:
		start = OS.get_ticks_msec()
		yield(get_tree(), "idle_frame")
		slowest = max(slowest, OS.get_ticks_msec() - start)
	_measure()
	print("longest frame %d ms" % slowest)
	yield(_wait(200), "completed")
	var waiting = 0
	var drawn = 0
	for chunk in objects.chunks._chunks.values():
		waiting += int(not chunk.joined)
		if chunk.big.mesh != null:
			drawn += chunk.big.mesh.get_surface_count()
	check(waiting == 0, "every square is joined in the end, %d surfaces" % drawn)


## The ball is pushed about in gaps that hardly fit it.
func _squeeze():
	var objects = world.objects
	var items = _items("buildings") + _items("mixed")
	var bad = 0
	for round_now in 12:
		var here = Vector3(rand_range(-12, 12), 0, rand_range(-12, 12))
		world.player.teleport(here + Vector3.UP * 0.2)
		yield(_wait(4), "completed")
		for _i in 220:
			var item = items[randi() % items.size()]
			var angle = 15.0 * (randi() % 24)
			var at = objects.snap(item, here + Vector3(rand_range(-7, 7), 0, rand_range(-7, 7)), angle, true)
			var state = WorldObjects.make_state(item, at, angle, 0)
			if objects.problem_with(state) == "":
				objects.edit(0, state)
		for _i in 14:
			var way = ["move_left", "move_right", "move_forward", "move_back"][randi() % 4]
			Input.action_press(way)
			if randi() % 2 == 0:
				Input.action_press("jump")
			yield(_wait(16), "completed")
			Input.action_release(way)
			Input.action_release("jump")
			var at = world.player.global_translation
			if not U.fin(at) or not U.fin(world.camera_rig.camera.global_translation) or abs(at.y) > 60.0:
				bad += 1
	check(bad == 0, "the ball stays somewhere real (%d)" % bad)


## As the hand does it: aim, press, move on a little, press again.
func _buttons():
	var b = world.builder
	GameInput.using_gamepad = true
	world.set_building(true)
	var items = _items("mixed")
	for turn in 160:
		b.choose_item(items[randi() % items.size()])
		for _i in 3:
			var way = ["move_left", "move_right", "move_forward", "move_back"][randi() % 4]
			Input.action_press(way)
			yield(_wait(3), "completed")
			Input.action_release(way)
			for on in [true, false]:
				var event = InputEventAction.new()
				event.action = "build_confirm"
				event.pressed = on
				Input.parse_input_event(event)
				Input.flush_buffered_events()
				yield(_wait(1), "completed")
		if turn % 20 == 19:
			world.save_now() if world.has_method("save_now") else null
			b.undo()
	world.set_building(false)
	yield(_wait(120), "completed")
	_measure()
