extends Node
## Every shelf of the build panel and every group of the bag, with every
## filter: nothing looks empty and nothing of the catalogue is missing.
##   godot --no-window --path . res://tests/shelves.tscn -- ID

var failures = 0
var checks = 0
var world


func check(fine, words):
	checks += 1
	failures += int(not fine)
	if not fine or "shows" in OS.get_cmdline_args():
		print("%s  %s" % ["ok  " if fine else "FAIL", words])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")
	yield(get_tree(), "idle_frame")


func _press(action: String):
	for on in [true, false]:
		var event = InputEventAction.new()
		event.action = action
		event.pressed = on
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		yield(_wait(2), "completed")


## The things on the shelf that is open, over all its pages, with their looks.
func _seen():
	var hud = world.hud
	var ids = []
	var pages = U.maxi(U.ceili(hud._list(hud._category).size() / float(hud.PER_PAGE)), 1)
	for _i in pages:
		for tile in hud._items.get_children():
			if tile.has_meta("id"):
				ids.append(tile.get_meta("id"))
				if tile.get_node("Picture").texture == null or tile.get_node("Picture").texture.atlas == null:
					check(false, "%s has a picture" % tile.get_meta("id"))
		hud._turn_page(1)
	return ids


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestShelves%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	for key in ["favourites_", "recent_items_", "hotbar_"]:
		SaveManager.set_setting(key + TestCountry.id(), null)
	SaveManager.set_setting("panel_folded", false)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	yield(_wait(20), "completed")
	if world.hud.overlay != null:
		world.hud.close_overlay()
	world.hud.lesson.stop()
	world.set_building(true)
	yield(_wait(4), "completed")
	var hud = world.hud
	var catalog = world.objects_catalog()
	check(hud._tabs.get_child_count() == catalog.categories.size() + hud.OWN.size(), "a tab for every shelf")
	check(catalog.items.size() >= 200, "the catalogue is full (%d)" % catalog.items.size())

	var found = {}
	for f in Inventory.FILTERS.size():
		hud._use_filter(f)
		for tab in hud._tabs.get_children():
			tab.emit_signal("pressed")
			var id = tab.get_meta("id")
			if id in ["hotbar", "favourite", "recent"]:
				check(hud._items.get_child_count() > 0, "%s says something" % id)
				continue
			var ids = _seen()
			check(not ids.empty(), "%s with %s is not empty" % [id, Inventory.FILTERS[f][0]])
			if f == 0:
				check(ids.size() == catalog.in_category(id).size(), "%s is whole" % id)
				for one in ids:
					found[one] = true
	for id in catalog.items:
		check(found.has(id), "%s stands on a shelf" % id)
		var model = catalog.model(id, 0) if not world.landmarks.is_landmark(id) else true
		check(model != null and (typeof(model) == TYPE_BOOL or model.mesh != null and model.mesh.get_surface_count() > 0), "%s has a shape" % id)

	# With the buttons, as a child does: a long wild ride over the panel.
	hud._use_filter(0)
	seed(5)
	for i in 160:
		yield(_press(["build_next_category", "build_prev_category", "build_next_item", "build_prev_item", "build_rotate", "build_cancel", "build_confirm", "build_fold"][randi() % 8]), "completed")
		if not world.building:
			world.set_building(true)
		var tiles = 0
		for tile in hud._items.get_children():
			tiles += int(tile.has_meta("id"))
		check(tiles > 0 and hud._panel.visible, "after %d presses the shelf %s (%s) shows something" % [i, hud._category, Inventory.FILTERS[hud._filter][0]])
	if hud.folded:
		hud.fold(false)
	check(hud._items.is_visible_in_tree(), "the shelf is there after unfolding")
	hud._use_filter(4)
	world.set_building(false)
	yield(_wait(3), "completed")
	world.set_building(true)
	yield(_wait(3), "completed")
	check(hud._filter == 0 and hud._list(hud._category).size() == catalog.in_category(hud._category).size() or hud._category in ["hotbar", "recent", "favourite"], "building starts with whole shelves")
	world.set_building(false)

	# The bag.
	yield(_wait(3), "completed")
	hud.open_bag(world.builder_hands())
	yield(_wait(3), "completed")
	var bag = hud.overlay
	var all = {}
	for f in Inventory.FILTERS.size():
		for tab in bag._tabs.get_children():
			bag._show_group(tab.get_meta("group"))
			var some = 0
			for tile in bag._grid.get_children():
				if tile.has_meta("id"):
					some += 1
					if f == 0:
						all[tile.get_meta("id")] = true
			check(some > 0 or tab.get_meta("group") == "favourite", "bag: %s with %s is not empty" % [tab.get_meta("group"), Inventory.FILTERS[f][0]])
		bag._next_filter()
	for id in catalog.items:
		check(all.has(id), "bag: %s is there" % id)
	print("%s shelves: %d things, %d checks, %d failed" % [TestCountry.id(), catalog.items.size(), checks, failures])
	get_tree().quit(failures)
