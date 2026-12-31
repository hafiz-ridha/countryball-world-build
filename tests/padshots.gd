extends Node
## Pictures of the bag and the kitchen as someone with a pad sees them.
func _ready():
	SaveManager.root = "TestPad%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	GameInput.set_layout(GameInput.Layout.SWITCH)
	GameInput.using_gamepad = true
	var world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	for step in ["home", "buildings", "book", "larder", "wow", "hold"]:
		GameInput.using_gamepad = true
		if step in ["home", "buildings"]:
			world.hud.open_bag(world.hands)
			world.hud.overlay._show_group(step)
			world.hud.overlay._grid.get_child(9).grab_focus()
		elif step == "book":
			world.hud.open_cooking(world.hands, "pan")
			world.hud.overlay._open_book()
			world.hud.overlay._kitchen._grid.get_child(0).grab_focus()
		elif step == "larder":
			world.hud.overlay._from_book("pot", [])
			for need in ["chicken", "carrot", "potato", "corn", "broccoli"]:
				world.hud.overlay._kitchen.toggle(need)
			world.hud.overlay._kitchen.show_shelf("greens")
		elif step == "wow":
			var bag = world.hud.overlay
			bag._kitchen._on_go()
			for i in 3:
				bag._kitchen._on_stir()
			while not bag._kitchen._take.visible:
				yield(get_tree(), "idle_frame")
		else:
			world.player.teleport(world.player.respawn_point + Vector3(0, 0, 6))
			world.hud.overlay._kitchen._on_take()
		for i in 40:
			yield(get_tree(), "idle_frame")
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/pad_%s.png" % step)
		if step in ["home", "buildings"]:
			world.hud.close_overlay()
			yield(get_tree(), "idle_frame")
	world.player.teleport(world.player.respawn_point + Vector3(6, 0, 14))
	world.set_building(true)
	yield(get_tree().create_timer(0.6), "timeout")
	yield(_snap("b_select"), "completed")
	world.hud._cycle_category(1)
	world.hud._cycle_item(1)
	yield(get_tree().create_timer(0.6), "timeout")
	yield(_snap("b_place"), "completed")
	world.builder.cancel()
	var object = world.objects.objects[world.objects.kinds_of("cook_grill")[0]]
	world.builder._select(object.uid)
	yield(get_tree().create_timer(0.3), "timeout")
	yield(_snap("b_chosen"), "completed")
	world.set_building(false)
	world.hud.open_menu()
	yield(get_tree().create_timer(0.3), "timeout")
	yield(_snap("menu"), "completed")
	get_tree().quit()


func _snap(name_now: String):
	yield(get_tree(), "idle_frame")
	yield(VisualServer, "frame_post_draw")
	U.snap(get_viewport()).save_png("res://tests/output/pad_%s.png" % name_now)
