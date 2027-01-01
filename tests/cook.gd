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
	SaveManager.root = "TestCook%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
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
	yield(_free("blender", ["avocado", "milk", "chocolate"], "food:jus_alpukat"), "completed")
	yield(_free("oven", ["flour", "cheese", "tomato", "mushroom", "pepper"], "food:pizza_sayur"), "completed")
	yield(_free("bowl", ["durian", "cheese"], "food:salad_buah"), "completed")
	yield(_again(), "completed")
	yield(_recipes(), "completed")
	yield(_fresh(), "completed")
	print("%s cook: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))


func _book():
	var data = Foods.book()["cook"]
	for dish in world.foods.ids() + Foods.home_ids():
		var needs = world.foods.of(dish)["needs"]
		var made = Foods.cook(Foods.tool_of(dish), needs, world.foods.country)
		# Tea from hot water is the tea of the country, where it has its own.
		check(made == dish or not dish in world.foods.ids() and made in world.foods.ids() and world.foods.of(made)["needs"] == needs, "%s comes out of its own things (%s)" % [dish, made])
		check(needs.size() <= Larder.MOST, "%s fits in" % dish)
		for need in needs:
			check(need in data["goes_in"][Foods.tool_of(dish)], "%s: %s is on the shelf of %s" % [dish, need, Foods.tool_of(dish)])
	# A whole recipe becomes its dish in every tool, and from the book always.
	for dish in world.foods.ids() + Foods.home_ids():
		var needs = world.foods.of(dish)["needs"]
		for tool_id in Kitchen.TOOLS:
			check(Foods.cook(tool_id, needs, world.foods.country, dish) == dish, "%s in %s, as the book says" % [dish, tool_id])
			var made = Foods.cook(tool_id, needs, world.foods.country)
			var same = world.foods.of(made)["needs"].duplicate()
			var wanted = needs.duplicate()
			same.sort()
			wanted.sort()
			if needs.size() > 1:
				check(same == wanted, "%s in %s: %s becomes %s" % [dish, tool_id, needs, made])
	for need in data["needs"] if data.has("needs") else Foods.book()["needs"]:
		var found = false
		for shelf in data["shelves"]:
			found = found or need in data["shelves"][shelf]
		check(found, "%s can be picked" % need)
		for tool_id in Kitchen.TOOLS:
			check(world.foods.has(Foods.cook(tool_id, [need], world.foods.country)), "something comes of %s in %s" % [need, tool_id])
	for entry in [["pan", "noodle oil", "mie_goreng"], ["pan", "noodle", "mie_goreng"], ["pan", "noodle egg oil garlic", "mie_goreng"], ["pan", "noodle chicken oil", "mie_goreng"], ["pan", "noodle cabbage carrot oil", "chow_mein"],
			["pan", "rice egg", "nasi_goreng"], ["pan", "rice oil", "nasi_goreng"], ["pan", "rice chicken chili", "nasi_goreng"], ["pan", "chicken oil", "ayam_goreng"], ["pan", "fish oil", "ikan_goreng"], ["pan", "egg", "telur_mata_sapi"],
			["pan", "potato oil", "kentang_goreng"], ["pan", "fish potato", "fish_and_chips"], ["pan", "bread cheese", "croque_monsieur"], ["pan", "bread beef cheese", "hamburger"], ["pan", "flour egg milk", "pancakes"], ["pan", "beef onion soy", "bulgogi"],
			["pan", "carrot cabbage oil", "tumis_sayur"], ["pan", "cabbage", "tumis_sayur"], ["pan", "carrot broccoli garlic oil", "tumis_sayur"], ["pan", "banana oil", "pisang_goreng"], ["pan", "flour chocolate cheese", "martabak"],
			["pot", "noodle water", "mi_kuah"], ["pot", "noodle chicken water", "mie_ayam"], ["pot", "noodle beef water", "bakso"], ["pot", "chicken water", "sup_ayam"], ["pot", "chicken carrot water", "sup_ayam"], ["pot", "rice water", "ketupat"],
			["pot", "rice chicken water", "bubur_ayam"], ["pot", "beef coconut chili", "rendang"], ["pot", "carrot cabbage water", "sup_sayur"], ["pot", "egg water", "telur_rebus"], ["pot", "chocolate milk", "hot_chocolate"], ["pot", "fish water", "sup_ikan"],
			["grill", "chicken", "ayam_bakar"], ["grill", "chicken peanut", "satay"], ["grill", "corn", "jagung_bakar"], ["grill", "noodle oil", "mie_goreng"], ["grill", "bread sausage", "sosis_bakar"], ["grill", "beef", "daging_bakar"], ["grill", "apple mango", "sate_buah"],
			["oven", "flour chocolate egg", "kue_cokelat"], ["oven", "flour tomato cheese", "pizza"], ["oven", "chicken potato", "ayam_panggang"], ["oven", "fish lemon", "ikan_panggang"], ["oven", "flour milk butter sugar", "roti_manis"], ["oven", "carrot pumpkin", "sayur_panggang"], ["oven", "pasta cheese", "makaroni_panggang"], ["oven", "flour egg cream strawberry", "kue_ulang_tahun"], ["bowl", "lettuce tomato", "salad_sayur"], ["bowl", "apple grape", "salad_buah"], ["bowl", "cabbage peanut", "gado_gado"], ["blender", "milk chocolate ice", "milo_dino"], ["blender", "strawberry", "jus_stroberi"], ["blender", "carrot", "jus_wortel"], ["pot", "tea water", "teh_hangat"], ["pot", "tea", "teh_hangat"], ["pot", "tea sugar water", "teh_manis"],
			["pot", "tea sugar ice", "es_teh"], ["blender", "tea sugar ice", "es_teh"], ["pot", "tea ice water", "es_teh"], ["blender", "tea water", "teh_hangat"], ["pot", "tea milk", "teh_tarik"], ["pot", "coffee sugar", "kopi"], ["pot", "coffee water", "kopi"],
			["blender", "orange sugar ice", "es_jeruk"], ["pot", "pasta tomato", "spaghetti"]]:
		var made = Foods.cook(entry[0], Array(entry[1].split(" ")), "indonesia")
		check(made == "food:" + entry[2], "%s: %s becomes %s (%s)" % [entry[0], entry[1], entry[2], made])
	for dish in Foods.home_ids() + Foods.fresh_ids():
		var size = Foods.mesh(dish).get_aabb().size
		check(size.x < 1.1 and size.y < 0.66 and size.z < 0.9 and ItemIcons.of("food", dish.substr(5)) != null, "%s fits in the hand %s" % [dish, size])
		check(world.foods.has(dish) and world.foods.of(dish)["about"] != "", "%s is told about" % dish)
	for tool_id in Kitchen.TOOLS:
		for need in data["goes_in"][tool_id]:
			check(ItemIcons.of("food", "need_" + need) != null, "a picture of %s" % need)
			check(world.foods.has(Foods.cook(tool_id, [need])), "something comes of %s in %s" % [need, tool_id])


func _places():
	for item in ["cook_grill", "cook_oven", "cook_stove", "produce_stall"]:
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
			check(screen._kitchen is Larder and screen._kitchen.tool_now == {"cook_grill": "grill", "cook_oven": "oven"}.get(item, "pot"), "%s with its own tool" % item)
			yield(_tap("menu_next"), "completed")
			check(screen._kitchen.shelf == "greens" and screen._grid.get_child_count() > 0, "another shelf")
			screen._kitchen.use("blender")
			check(screen._kitchen.tool_now == "blender" and screen._kitchen._stage._glass.visible, "another tool")
			yield(_tap("menu_more"), "completed")
			check(screen._kitchen.inside.size() > 1, "a surprise fills it")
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
	check(larder.inside.size() == inside.size(), "%s: %s" % [tool_id, larder.inside])
	check(larder._stage._things.size() == inside.size() and larder._slots.get_child(inside.size() - 1).get_node("Picture").texture == ItemIcons.of("food", "need_" + inside[-1]), "%s: and there to see" % tool_id)
	yield(_wait(40), "completed")
	yield(_shot("choose_" + tool_id), "completed")
	yield(_tap("menu_delete"), "completed")
	var kitchen = screen._kitchen
	check(kitchen is Kitchen and kitchen.free and kitchen._stir.visible, "%s: all in" % tool_id)
	if not kitchen is Kitchen:
		return
	yield(_shot("stir_" + tool_id), "completed")
	for i in 3:
		yield(_tap("ui_accept"), "completed")
	check(screen._kitchen == kitchen and not kitchen._take.visible, "the lid is on")
	yield(_wait(50), "completed")
	yield(_shot("lid_" + tool_id), "completed")
	# Still pressing away, as children do: the dish has to stay.
	for i in 30:
		if kitchen._shown_for < 0.0 or kitchen._shown_for < Kitchen.HOLD_SECONDS - 0.2:
			yield(_tap("ui_accept"), "completed")
	check(is_instance_valid(kitchen) and kitchen._name.visible, "%s: it is there, and stays" % tool_id)
	yield(_shot("wow_" + tool_id), "completed")
	while not kitchen._take.visible:
		yield(get_tree(), "physics_frame")
	yield(_wait(200), "completed")
	check(screen._kitchen == kitchen, "nobody takes it away")
	check(kitchen._done and kitchen._dish == dish, "%s makes %s (%s)" % [inside, dish, kitchen._dish])
	yield(_shot("done_" + tool_id), "completed")
	yield(_tap("ui_accept"), "completed")
	yield(_wait(5), "completed")
	check(world.hands._marvel > 0.0 and world.player.visual.emote == "surprised", "held up high, with wide eyes")
	yield(_wait(20), "completed")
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


## A recipe with its own tiles, back with everything in, and once more.
func _again():
	world.hud.open_cooking(world.hands, "pot")
	yield(_wait(4), "completed")
	var screen = world.hud.overlay
	for need in ["egg", "corn", "rice", "salt", "apple", "milk", "bean"]:
		if need in Foods.book()["cook"]["goes_in"]["pot"]:
			screen._kitchen.toggle(need)
	check(screen._kitchen.inside.size() == Larder.MOST, "no more than five")
	screen._kitchen._on_slot(0)
	check(screen._kitchen.inside.size() == Larder.MOST - 1 and screen._kitchen._stage._things.size() == Larder.MOST - 1, "a slot takes it out")
	var had = screen._kitchen.inside.duplicate()
	yield(_tap("menu_delete"), "completed")
	yield(_tap("build_cancel"), "completed")
	check(screen._kitchen is Larder and screen._kitchen.inside == had, "back, and everything is still in")
	yield(_tap("menu_delete"), "completed")
	for i in 3:
		yield(_tap("ui_accept"), "completed")
	while not screen._kitchen._take.visible:
		yield(get_tree(), "physics_frame")
	screen._kitchen._on_again()
	yield(_wait(3), "completed")
	check(screen._kitchen is Larder and screen._kitchen.inside.empty(), "once more, with an empty pot")
	yield(_tap("build_cancel"), "completed")
	yield(_wait(3), "completed")
	world.hud.open_bag(world.hands)
	yield(_wait(4), "completed")
	screen = world.hud.overlay
	screen._show_group("home")
	screen._pick("food:ayam_goreng")
	yield(_wait(5), "completed")
	check("Wajan" in screen._side.get_child(3).get_child(0).get_node("Words").text or Lang.now() != "id", "the card tells the tool")
	yield(_shot("card"), "completed")
	screen._start_cooking()
	yield(_wait(3), "completed")
	check(screen._kitchen is Kitchen and not screen._kitchen.free, "with a recipe")
	yield(_tap("ui_accept"), "completed")
	yield(_wait(30), "completed")
	yield(_shot("recipe"), "completed")
	for i in 3:
		yield(_tap("ui_accept"), "completed")
	check(screen._kitchen._stir.visible, "all in, one press each")
	yield(_tap("build_cancel"), "completed")
	yield(_wait(2), "completed")
	check(screen._kitchen == null and screen._tabs.visible, "and back on the shelf")
	screen.close()
	yield(_wait(3), "completed")


## The recipe book: every dish of this country and of home cooking stands in it,
## with what goes in, and one press puts that into the pot.
func _recipes():
	var told = {}
	world.hud.open_cooking(world.hands, "pot")
	yield(_wait(4), "completed")
	var screen = world.hud.overlay
	screen._kitchen.toggle("egg")
	screen._kitchen._open_book()
	yield(_wait(3), "completed")
	check(screen._kitchen is RecipeBook, "the recipe book opens")
	yield(_shot("recipes"), "completed")
	yield(_tap("build_cancel"), "completed")
	check(screen._kitchen is Larder and screen._kitchen.inside == ["egg"], "back from the book, the egg is still in")
	for tool_id in Kitchen.TOOLS:
		for dish in world.foods.recipes(tool_id):
			told[dish] = true
		screen._kitchen._open_book()
		screen._kitchen.use(tool_id)
		var dish = screen._kitchen.dish
		var needs = world.foods.of(dish)["needs"]
		check(screen._kitchen._page.get_child(2).get_child_count() == needs.size() + 1, "%s: the tool and all that goes in" % dish)
		yield(_shot("recipes_" + tool_id), "completed")
		yield(_wait(2), "completed")
		screen._kitchen._on_take()
		yield(_wait(2), "completed")
		check(screen._kitchen is Larder and screen._kitchen.tool_now == tool_id and screen._kitchen.inside == needs, "%s goes in at once (%s)" % [dish, screen._kitchen.inside])
		check(screen._kitchen._go.has_focus(), "and may be cooked")
	for dish in world.foods.ids() + Foods.home_ids():
		check(told.has(dish), "%s stands in the book" % dish)
	yield(_tap("build_cancel"), "completed")
	yield(_wait(3), "completed")
