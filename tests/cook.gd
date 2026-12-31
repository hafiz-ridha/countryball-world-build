extends Node
## Fruit, vegetables and free cooking: every dish can be made, every tool
## works, and the stove, barbecue and stall in town open the right thing.
##   ... res://tests/cook.tscn -- ID    ("pictures" in a window)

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


func _tap(action: String):
	for on in [true, false]:
		var event = InputEventAction.new()
		event.action = action
		event.pressed = on
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		yield(_wait(3), "completed")


func _shot(name: String):
	yield(_wait(3), "completed")
	if "pictures" in OS.get_cmdline_args():
		yield(_wait(20), "completed")
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/cook_%s_%s.png" % [id, name])


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestCook%s" % OS.get_process_id()
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	yield(_wait(20), "completed")
	_book()
	yield(_shot("town"), "completed")
	yield(_places(), "completed")
	yield(_free("grill", ["fish", "chili", "lemon"], "food:ikan_bakar"), "completed")
	yield(_free("pan", ["chicken", "flour"], "food:ayam_goreng"), "completed")
	yield(_free("pot", ["chicken", "carrot", "potato"], "food:sup_ayam"), "completed")
	yield(_free("blender", ["avocado"], "food:jus_alpukat"), "completed")
	yield(_free("bowl", ["durian", "cheese"], "food:salad_campur"), "completed")
	yield(_fresh(), "completed")
	print("%s cook: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))


func _book():
	var data = Foods.book()["cook"]
	for dish in Foods.home_ids():
		var needs = world.foods.of(dish)["needs"]
		check(Foods.cook(Foods.tool_of(dish), needs) == dish, "%s comes out of its own things (%s)" % [dish, Foods.cook(Foods.tool_of(dish), needs)])
		check(needs.size() <= Larder.MOST, "%s fits in" % dish)
		for need in needs:
			check(need in data["goes_in"][Foods.tool_of(dish)], "%s: %s is on the shelf of %s" % [dish, need, Foods.tool_of(dish)])
	for dish in Foods.home_ids() + Foods.fresh_ids():
		var size = Foods.mesh(dish).get_aabb().size
		check(size.x < 1.1 and size.y < 0.66 and size.z < 0.9 and ItemIcons.of("food", dish.substr(5)) != null, "%s fits in the hand %s" % [dish, size])
		check(world.foods.has(dish) and world.foods.of(dish)["about"] != "", "%s is told about" % dish)
	for tool_id in Kitchen.TOOLS:
		for need in data["goes_in"][tool_id]:
			check(ItemIcons.of("food", "need_" + need) != null, "a picture of %s" % need)
			check(world.foods.has(Foods.cook(tool_id, [need])), "something comes of %s in %s" % [need, tool_id])


func _places():
	for item in ["cook_grill", "cook_stove", "produce_stall"]:
		var all = world.objects.kinds_of(item)
		check(all.size() == 1, "%s stands in town" % item)
		if all.empty():
			continue
		var object = world.objects.objects[all[0]]
		for brain in world.npcs.brains:
			if brain.character.global_translation.distance_to(object.global_translation) < 9.0:
				brain.interrupt()
				brain.character.teleport(world.player.respawn_point + Vector3(-1 - brain.character.get_index() * 0.01, 0.3, 30))
		world.player.teleport(object.global_transform.xform(Vector3(0, 0.2, world.objects.catalog.footprint(item).y * 0.5 + 0.9)))
		yield(_wait(25), "completed")
		check(world.pastimes.prompt() != "", "%s: %s" % [item, world.pastimes.prompt()])
		yield(_shot(item), "completed")
		world.pastimes.interact()
		yield(_wait(4), "completed")
		var screen = world.hud.overlay
		check(screen is BagScreen, "%s opens" % item)
		if not screen is BagScreen:
			continue
		if item == "produce_stall":
			check(screen._group == "fresh" and screen._entries().size() == Foods.fresh_ids().size(), "with fruit and vegetables")
			yield(_shot("fresh"), "completed")
		else:
			check(screen._kitchen is Larder and screen._kitchen.tool_now == ("grill" if item == "cook_grill" else "pot"), "%s with its own tool" % item)
			yield(_tap("menu_next"), "completed")
			check(screen._kitchen is Larder and screen._kitchen.tool_now != ("grill" if item == "cook_grill" else "pot"), "another tool")
		yield(_tap("build_cancel"), "completed")
		yield(_wait(3), "completed")
		check(world.hud.overlay == null and world.controller.enabled, "%s: and closed" % item)


func _free(tool_id: String, inside: Array, dish: String):
	world.hud.open_cooking(world.hands, tool_id)
	yield(_wait(4), "completed")
	var screen = world.hud.overlay
	var larder = screen._kitchen
	check(larder is Larder and larder._go.disabled, "nothing in yet")
	for need in inside:
		larder.toggle(need)
	for need in ["ice", "milk", "honey", "sugar", "water", "egg"]:
		if larder.inside.size() < Larder.MOST and tool_id == "none":
			larder.toggle(need)
	check(larder.inside.size() == inside.size(), "%s: %s" % [tool_id, larder.inside])
	yield(_shot("choose_" + tool_id), "completed")
	yield(_tap("menu_delete"), "completed")
	var kitchen = screen._kitchen
	check(kitchen is Kitchen and kitchen.free and kitchen._stir.visible, "%s: all in" % tool_id)
	if not kitchen is Kitchen:
		return
	yield(_shot("stir_" + tool_id), "completed")
	for i in 3:
		yield(_tap("ui_accept"), "completed")
	check(kitchen._done and kitchen._dish == dish, "%s makes %s (%s)" % [inside, dish, kitchen._dish])
	yield(_shot("done_" + tool_id), "completed")
	yield(_tap("ui_accept"), "completed")
	yield(_wait(5), "completed")
	check(world.hud.overlay == null and world.hands.dish == dish, "%s in hand: %s" % [dish, world.hands.dish])
	yield(_shot("hold_" + tool_id), "completed")
	world.hands.empty()


func _fresh():
	world.hud.open_bag(world.hands)
	yield(_wait(4), "completed")
	var bag = world.hud.overlay
	bag._show_group("home")
	yield(_shot("home"), "completed")
	check(bag._entries()[0] == "tool:cook" and bag._entries().size() > 40, "the kitchen shelf (%d)" % bag._entries().size())
	bag._pick("tool:cook")
	bag._take()
	yield(_wait(5), "completed")
	check(world.hud.overlay is BagScreen and world.hud.overlay._kitchen is Larder, "free cooking from the bag")
	yield(_tap("build_cancel"), "completed")
	yield(_wait(3), "completed")
	world.hud.open_bag(world.hands)
	yield(_wait(4), "completed")
	bag = world.hud.overlay
	bag._show_group("fresh")
	bag._pick("food:need_apple")
	yield(_shot("bag_fresh"), "completed")
	bag._choose_freely()
	yield(_wait(3), "completed")
	check(bag._kitchen is Larder and bag._kitchen.inside == ["apple"], "an apple goes straight in")
	yield(_tap("build_cancel"), "completed")
	yield(_wait(3), "completed")
	if world.hud.overlay == null:
		world.hud.open_bag(world.hands)
		yield(_wait(4), "completed")
	bag = world.hud.overlay
	check(bag._kitchen == null, "back on the shelf")
	bag._pick("food:need_apple")
	bag._take()
	yield(_wait(3), "completed")
	check(world.hands.dish == "food:need_apple", "an apple in hand")
	world.player.teleport(world.player.respawn_point)
	world.hands.use()
	yield(_wait(200), "completed")
	check(not world.hands._eating and world.hands._bites == 0 or world.hands._again_in > 0.0, "and eaten")
	world.hands.empty()
