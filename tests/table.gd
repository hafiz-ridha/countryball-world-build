extends Node
## Food and drinks on a table, back in the hand, into the bin and onto the
## ground, where they are gone by themselves; and all of it in the save.
##   ... res://tests/table.tscn -- ID    ("pictures" in a window)

var world
var checks = 0
var failures = 0
var id = TestCountry.id()


func check(fine, words):
	checks += 1
	failures += int(not fine)
	if not fine:
		print("FAIL  %s" % words)


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")
	yield(get_tree(), "idle_frame")


func _press(seconds = 0.05):
	var e = InputEventAction.new()
	e.action = "interact"
	e.pressed = true
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	yield(_wait(int(seconds * 60.0) + 1), "completed")
	e = InputEventAction.new()
	e.action = "interact"
	e.pressed = false
	Input.parse_input_event(e)
	Input.flush_buffered_events()
	yield(_wait(2), "completed")


func _shot(name: String):
	yield(get_tree(), "idle_frame")
	if "pictures" in OS.get_cmdline_args():
		yield(_wait(40), "completed")
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/table_%s_%s.png" % [id, name])


## Everybody else far away, so that nobody asks for the food.
func _alone():
	for brain in world.npcs.brains:
		brain.start("test", [{"act": "", "seconds": 900.0}])
		brain.character.teleport(Vector3(rand_range(-50, 50), 0.2, 74))


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestTable%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	yield(_wait(20), "completed")
	_alone()
	check(world.objects.kinds_of("food_table").size() == 1, "a new town has a table for food")
	var land = Vector3(-182, 0, -8)
	var made = []
	for one in [["food_table", land], ["round_table", land + Vector3(8, 0, 0)], ["trash_bins", land + Vector3(0, 0, 9)]]:
		made.append(world.objects.edit(0, WorldObjects.make_state(one[0], one[1], 0.0, 0)))
	yield(_wait(5), "completed")
	var drink = ""
	var meal = ""
	for dish in world.foods.ids():
		if Foods.is_drink(dish) and drink == "":
			drink = dish
		elif not Foods.is_drink(dish) and meal == "":
			meal = dish
	var tables = world.tables
	world.player.teleport(land + Vector3(0, 0.1, 1.6))
	world.camera_rig.yaw = 0.0
	yield(_wait(20), "completed")
	check(world.controller.target() != "place", "an empty hand and an empty table have nothing to do (%s)" % world.controller.target())
	for dish in [meal, drink]:
		world.hands.take(dish)
		yield(_wait(3), "completed")
		check(world.controller.target() == "place", "%s can be put down (%s)" % [dish, world.controller.target()])
		check(world.hands.place_words() != "" and world.hud._words_for(world.controller, world.player) == world.hands.place_words(), "and the screen says so: %s" % world.hands.place_words())
		yield(_press(), "completed")
		check(tables.on_table(made[0]) == dish and world.hands.dish == "", "%s stands on the table, the hand is empty" % dish)
	yield(_wait(30), "completed")
	check(tables._shown.has(made[0]) and tables._shown[made[0]].get_child_count() == 2, "and there to see")
	var all = world.foods.ids()
	for i in 6:
		world.hands.take(all[(i * 3 + 1) % all.size()])
		yield(_press(), "completed")
	check(not ("" in tables.tables[made[0]]) and tables.tables[made[0]].size() == 8, "eight places")
	yield(_shot("full"), "completed")
	world.hands.take(meal)
	yield(_wait(3), "completed")
	check(world.controller.target() == "hand", "a full table takes no more (%s)" % world.controller.target())
	world.hands.empty()
	yield(_wait(3), "completed")
	check(world.controller.target() == "place", "an empty hand can take something")
	var last = tables.on_table(made[0])
	yield(_press(), "completed")
	check(world.hands.dish == last and tables.tables[made[0]][7] == "", "%s is back in the hand" % last)
	# Saving, moving, undoing.
	var kept = tables.tables[made[0]].duplicate()
	check(world.save(true), "saves")
	var data = SaveManager.load_world(world.config["id"], world.slot)
	check(data["tables"].size() == 1, "the save knows the table")
	world.open_slot(world.slot)
	yield(_wait(20), "completed")
	_alone()
	made = [world.objects.kinds_of("food_table"), world.objects.kinds_of("round_table"), world.objects.kinds_of("trash_bins")]
	var big = 0
	for uid in made[0]:
		if world.objects.objects[uid].translation.distance_to(land) < 1.0:
			big = uid
	check(tables.tables.get(big, []) == kept, "and everything stands there again %s" % [tables.tables])
	world.objects.edit(big, WorldObjects.make_state("food_table", land + Vector3(0, 0, -6), 90.0, 1))
	yield(_wait(30), "completed")
	check(tables.tables.get(big, []) == kept and tables._shown[big].translation.distance_to(land + Vector3(0, 0, -6)) < 0.2, "a table that is moved takes it along")
	world.objects.edit(big, {})
	yield(_wait(30), "completed")
	check(not tables.tables.has(big) and not tables._shown.has(big), "a table that is taken away leaves nothing in the air")
	# The bin.
	world.player.teleport(land + Vector3(0, 0.1, 10.2))
	yield(_wait(15), "completed")
	for dish in [meal, drink]:
		world.hands.take(dish)
		yield(_wait(3), "completed")
		check(world.controller.target() == "place" and "sampah" in world.hands.place_words(), "the bin is offered (%s)" % world.hands.place_words())
		yield(_press(), "completed")
		check(tables.litter_count() == 1 and world.hands.dish == "", "it flies")
		yield(_wait(70), "completed")
		check(tables.litter_count() == 0, "and is gone at once")
	# Anywhere else: a short press eats, a long one throws away.
	world.player.teleport(land + Vector3(-10, 0.1, 12))
	yield(_wait(15), "completed")
	world.hands.take(meal)
	yield(_wait(3), "completed")
	yield(_press(), "completed")
	check(world.hands._eating and world.hands.dish == meal and tables.litter_count() == 0, "a short press still eats")
	yield(_press(), "completed")
	check(not world.hands._eating, "and stops")
	for dish in [meal, drink]:
		world.hands.take(dish)
		yield(_wait(3), "completed")
		yield(_press(0.9), "completed")
		check(world.hands.dish == "" and tables.litter_count() == 1, "a long press throws %s away" % dish)
		yield(_wait(50), "completed")
		if dish == meal:
			yield(_shot("ground"), "completed")
			var lies = tables._litter[0][0].global_translation
			check(lies.y < 0.4 and lies.distance_to(world.player.global_translation) < 4.0, "it lies on the ground %s" % lies)
		yield(_wait(60 * 9), "completed")
		check(tables.litter_count() == 0 and tables.get_child_count() == tables._shown.size(), "and is gone by itself")
	for i in 20:
		world.hands.take(meal)
		world.hands.throw_away()
		yield(_wait(4), "completed")
	yield(_wait(90), "completed")
	check(tables.litter_count() <= FoodTables.MOST, "never more than a few (%d)" % tables.litter_count())
	tables.hear("x")
	tables.hear([1, 2])
	tables.hear([99999, ["food:x"]])
	tables.hear_litter([1, 2, 3, 4])
	tables.hear_litter(["food:nothing", Vector3.ZERO, Vector3.ZERO, true])
	tables.load_from({"a": 3, "0 0": ["x", 5]})
	tables.load_from([])
	print("%s table: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))
