extends Node
## Asking friends to eat along, at every kind of table, in town and on the
## empty land; and what becomes of them afterwards.
##   ... res://tests/company.tscn -- ID    ("pictures" in a window)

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
		var e = InputEventAction.new()
		e.action = action
		e.pressed = on
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		yield(_wait(3), "completed")


func _shot(name: String):
	yield(get_tree(), "idle_frame")
	if "pictures" in OS.get_cmdline_args():
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/company_%s_%s.png" % [id, name])


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestCompany%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	seed(4)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	world.life.weather.automatic = false
	world.life.clock.running = false
	yield(_wait(30), "completed")
	GameInput.set_layout(GameInput.Layout.SWITCH)
	GameInput.using_gamepad = true
	var land = Vector3(-182, 0, -8)
	var when = 0
	for kind in ["dining_set", "picnic_table", "parasol_table", "picnic_garden", "food_table", "round_table"]:
		if not world.objects_catalog().items.has(kind):
			continue
		world.life.clock.set_time(1, [11.0, 21.0][when % 2])
		when += 1
		var uid = world.objects.edit(0, WorldObjects.make_state(kind, world.objects.snap(kind, land, 0.0, false), 0.0, 0))
		yield(_wait(10), "completed")
		yield(_meal(kind, uid), "completed")
		world.objects.edit(uid, {})
		yield(_wait(10), "completed")
	# The one that stands in town.
	world.life.clock.set_time(1, 10.0)
	yield(_meal("food_table in town", world.objects.kinds_of("food_table")[0]), "completed")
	print("%s company: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))


func _meal(kind: String, uid: int):
	var object = world.objects.objects[uid]
	var player = world.player
	var p = world.pastimes
	var company = world.company
	var stands = not TableCompany.SEATS.has(object.state["item"])
	player.teleport(object.transform.xform(Vector3(0, 0.2, world.objects.catalog.footprint(object.state["item"]).y * 0.5 + 0.6)))
	world.camera_rig.yaw = object.rotation.y
	world.camera_rig.snap_to_target()
	yield(_wait(20), "completed")
	check(not company.can_invite(player), kind + ": not before one eats")
	var dish = world.foods.ids()[2]
	if stands:
		world.tables.put(uid, world.foods.ids()[4])
		world.hands.take(dish)
		world.hands.use()
	else:
		p.start(object)
		check(p.kind == "picnic", kind + ": seated")
		world.hands.take(dish)
	yield(_wait(5), "completed")
	check(company.can_invite(player), kind + ": now a friend can be asked")
	var said = world.hands.prompt() if stands else p.help()
	check("ajak teman" in said, "%s: and it is written there: %s" % [kind, said])
	var asked = 0
	for i in 5:
		if stands and not world.hands._eating:
			world.hands._again_in = 0.0
			world.hands.use()
		yield(_tap("roll"), "completed")
		if company.guests.size() > asked:
			asked = company.guests.size()
	check(asked >= 2, "%s: %d were asked" % [kind, asked])
	check(not world.controller.rolling, kind + ": nobody rolls off")
	var waited = 0
	var all = false
	while waited < 60 * 16 and not all:
		yield(_wait(10), "completed")
		waited += 10
		if stands and not world.hands._eating:
			world.hands._again_in = 0.0
			world.hands.use()
		all = true
		for guest in company.guests:
			all = all and guest["sits"]
	check(all and company.guests.size() == asked, "%s: all %d sit after %.1f s" % [kind, company.guests.size(), waited / 60.0])
	yield(_wait(150), "completed")
	yield(_shot(kind.replace(" ", "_")), "completed")
	var brains = []
	var eats = 0
	for guest in company.guests:
		brains.append(guest["brain"])
		var at = object.transform.xform(guest["seat"])
		check(guest["brain"].character.global_translation.distance_to(at) < 0.1, kind + ": in the seat")
		check(guest["plate"] != null and guest["plate"].mesh != null, kind + ": with a dish")
		eats += int(guest["brain"].character.visual.emote in ["eat", "happy"])
		for other in company.guests:
			check(other == guest or other["brain"].character.global_translation.distance_to(at) > 0.9, kind + ": each in an own seat")
		check(player.global_translation.distance_to(at) > 0.8, kind + ": and not in that of the player")
	check(eats == asked, "%s: %d eat" % [kind, eats])
	if stands:
		check(world.tables.on_table(uid) == "", kind + ": they ate what stood there")
		world.hands.empty()
		player.teleport(object.transform.xform(Vector3(0, 0.2, 6.0)))
	else:
		p.interact()
	yield(_wait(20), "completed")
	check(company.guests.empty() and company.get_child_count() == 0, kind + ": afterwards they get up")
	yield(_wait(300), "completed")
	for brain in brains:
		check(not brain.seated and brain.activity != "table", "%s: %s is free again" % [kind, brain.profile["name"]])
		check(world.npcs.nav.covers(brain.character.global_translation) and brain.character.global_translation.y > -0.5, "%s: %s is in town %s" % [kind, brain.profile["name"], brain.character.global_translation])
	world.hands.empty()
