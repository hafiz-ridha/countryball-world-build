extends Node
## Police, ambulance and fire brigade; oil palms; the way back to town; and the
## worlds of a country: filling, deleting and replacing them with a controller.
##   godot --no-window --path . res://tests/rescue.tscn -- ID   (add "pictures" in a window)

const CARS = ["police_car", "ambulance", "fire_truck"]

var world
var checks = 0
var failures = 0
var id = TestCountry.id()


func check(fine, words):
	checks += 1
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", words])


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


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestRescue%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	yield(_wait(30), "completed")
	if "pictures" in OS.get_cmdline_args():
		yield(_pictures(), "completed")
		get_tree().quit()
		return
	_town()
	yield(_traffic(), "completed")
	yield(_drive(), "completed")
	yield(_stuck(), "completed")
	world.queue_free()
	yield(_wait(4), "completed")
	yield(_worlds(), "completed")
	print("%s rescue: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))


func _town():
	var items = world.objects_catalog().items
	for kind in ["hospital", "police_station", "police_post", "fire_station", "drive_police_car", "drive_ambulance", "drive_fire_truck"]:
		check(items.has(kind) and not world.objects_catalog().model(kind, 0).mesh.get_faces().empty(), "%s can be built" % kind)
	for kind in ["hospital", "police_station", "fire_station", "drive_police_car", "drive_ambulance", "drive_fire_truck"]:
		check(world.objects.kinds_of(kind).size() > 0, "%s stands in the town" % kind)
	check(items.has("oil_palm") == (id in ["ID", "MY", "SG", "TH", "BR", "MX"]), "oil palms belong to the tropics")
	if items.has("oil_palm"):
		check(world.objects.kinds_of("oil_palm").size() >= 4, "and grow at the edge of town")
	var there = {}
	for brain in world.npcs.brains:
		there[brain.profile["id"]] = brain
	for job in ["polisi", "medis", "damkar"]:
		check(there.has(job), "%s lives here" % job)
		if there.has(job):
			var home = JsonData.to_vec3(there[job].profile["spawn"])
			check(not world._is_blocked(home + Vector3.UP * 0.1), "%s has room to stand" % job)
			var free = world.npcs.nav.nearest_free(home, 3)
			check(U.fin(free), "%s can walk from there" % job)


func _traffic():
	var traffic = world.traffic
	for i in 200:
		if traffic._rescue_vehicle() != null:
			break
		yield(_wait(3), "completed")
	var seen = {}
	for turn in 9:
		var vehicle = traffic._rescue_vehicle()
		check(vehicle != null, "a rescue vehicle is about")
		if vehicle == null:
			break
		seen[vehicle.type["id"]] = true
		var count = 0
		for other in traffic.vehicles:
			count += int(other.type.has("flash"))
		check(count == 1, "and only one")
		world.player.teleport(vehicle.global_translation + Vector3(5, 0.5, 0))
		traffic._change_rescue(1000.0)
		check(traffic._rescue_vehicle() == vehicle, "it does not vanish before the player's eyes")
		world.player.teleport(Vector3(vehicle.global_translation.x + (60 if vehicle.global_translation.x < 0 else -60), 0.5, vehicle.global_translation.z))
		traffic._change_rescue(1000.0)
		yield(_wait(4), "completed")
	check(seen.size() == 3, "all three take their turn: %s" % [seen.keys()])


func _drive():
	for car in CARS:
		var uid = world.objects.kinds_of("drive_" + car)[0]
		var p = world.pastimes
		p.near = world.objects.objects[uid]
		p.start(p.near)
		check(p.kind == "drive", "%s can be driven" % car)
		if p.kind != "drive":
			continue
		p.press()
		check(p.ride.horn() == "siren" and p.ride._flasher.on, "%s has a siren and blinks" % car)
		yield(_wait(40), "completed")
		p.ride.rescue()
		var from = p.ride.translation
		Input.action_press("zoom_in")
		yield(_wait(110), "completed")
		Input.action_release("zoom_in")
		check(p.ride.translation.distance_to(from) > 1.5 or p.ride._wedged > 0.0 or abs(p.ride.speed) > 0.5, "%s drives off" % car)
		p.ride._flashes = 0.01
		yield(_wait(4), "completed")
		check(not p.ride._flasher.on, "%s stops blinking" % car)
		p.stop()
		yield(_wait(6), "completed")
	var file = ResourceLoader.exists("res://assets/audio/siren.wav")
	check(file, "the siren is a sound")


func _stuck():
	var square = JsonData.to_vec3(world.config["spawn"])
	var tall = world.objects.kinds_of("hospital")[0]
	var inside = world.objects.objects[tall].translation
	for where in [inside + Vector3.UP * 0.6, Vector3(0, 0.5, -200), inside + Vector3.UP * 30.0]:
		world.player.teleport(where)
		yield(_wait(3), "completed")
		world.hud.open_menu()
		yield(get_tree(), "idle_frame")
		check(get_tree().paused, "the menu is open")
		var button = null
		for other in U.buttons(world.hud._menu):
			if other.text == "Kembali ke kota":
				button = other
		check(button != null and button.is_visible_in_tree() and button.icon != null, "with the way back to town")
		button.emit_signal("pressed")
		yield(_wait(90), "completed")
		var at = world.player.global_translation
		check(not get_tree().paused and Vector2(at.x - square.x, at.z - square.z).length() < 14.0 and not world._is_blocked(at + Vector3.UP * 0.1), "back on the square at %s" % at)
	world.set_building(true)
	yield(_wait(4), "completed")
	world.back_to_town()
	yield(_wait(20), "completed")
	check(not world.building and world.controller.enabled, "also out of building")
	# With a vehicle in hand.
	var p = world.pastimes
	p.near = world.objects.objects[world.objects.kinds_of("drive_fire_truck")[0]]
	p.start(p.near)
	yield(_wait(10), "completed")
	world.back_to_town()
	yield(_wait(60), "completed")
	var here = world.player.global_translation
	check(p.kind == "" and not world.player.simplified and Vector2(here.x - square.x, here.z - square.z).length() < 14.0, "also out of a vehicle")


func _fill(slot: int, words: String):
	SaveManager.storage.write(SaveManager._path(id, slot), JSON.print({"version": SaveManager.VERSION, "country_id": id, "name": words, "objects": [], "saved_at": "2026-12-30 20:00:00"}))


func _state(slot: int):
	return SaveManager.summary(id, slot)["state"]


## Everything with the buttons of a controller, as on the console.
func _worlds():
	GameInput.using_gamepad = true
	for n in range(1, SaveManager.SLOT_COUNT + 1):
		SaveManager.delete_world(id, n)
	_fill(1, "Satu")
	_fill(2, "Dua")
	var country = null
	for other in Countries.all():
		if other["id"] == id:
			country = other
	var manager = WorldManager.new(country, 2)
	var chosen = []
	manager.connect("chosen", self, "_on_chosen", [chosen])
	add_child(manager)
	yield(_wait(3), "completed")
	check(manager._slot == 2 and manager._rows[1].has_focus(), "the list opens at the slot of the globe")
	yield(_tap("ui_accept"), "completed")
	check(manager._actions.get_child(0).has_focus() and manager._actions.get_child(0).text == "Buka" and manager._actions.get_child(1).text == "Hapus", "A shows what can be done")
	yield(_tap("build_cancel"), "completed")
	check(is_instance_valid(manager) and manager._rows[1].has_focus(), "B goes back to the list")
	yield(_tap("menu_delete"), "completed")
	check(manager._box != null and manager._box.buttons[0].has_focus() and _state(2) == "ok", "X asks, with no in hand")
	yield(_tap("ui_accept"), "completed")
	check(manager._box == null and _state(2) == "ok", "no keeps the world")
	yield(_tap("menu_delete"), "completed")
	yield(_tap("menu_next"), "completed")
	check(manager._box != null and manager._country["id"] == id, "nothing behind the question moves")
	yield(_tap("ui_down"), "completed")
	yield(_tap("ui_accept"), "completed")
	check(manager._box == null and _state(2) == "empty" and _state(1) == "ok", "yes deletes that world only")
	check(manager._rows[1].has_focus(), "and its slot is in hand")
	yield(_tap("ui_accept"), "completed")
	check(manager._box != null and manager._box.buttons.size() == 4, "A on the empty slot offers a new world")
	yield(_tap("build_cancel"), "completed")
	check(manager._box == null and chosen.empty(), "B leaves it empty")
	yield(_tap("ui_accept"), "completed")
	yield(_tap("ui_down"), "completed")
	yield(_tap("ui_accept"), "completed")
	check(chosen == [2] and St.new_world_layout == "village", "the second answer begins a village in slot 2")
	manager._new.grab_focus()
	yield(_tap("ui_accept"), "completed")
	check(manager._box != null and manager._slot == 2, "New world finds the first empty slot")
	yield(_tap("build_cancel"), "completed")
	manager._select(1)
	manager._again()
	yield(_wait(2), "completed")
	check(manager._box != null and _state(1) == "ok", "replacing asks as well")
	manager._box._pick("empty")
	yield(_wait(2), "completed")
	check(chosen == [2, 1] and St.new_world_layout == "empty" and _state(1) == "empty" and SaveManager.can_bring_back(id), "and keeps the old one to bring back")
	for n in range(1, SaveManager.SLOT_COUNT + 1):
		_fill(n, "W%d" % n)
	manager._refresh()
	manager._new_world()
	yield(_wait(2), "completed")
	check(manager._box == null and manager._note.text != "", "when all are full it says so")
	manager.queue_free()
	yield(_wait(2), "completed")
	St.new_world_layout = "town"
	# The same from the globe itself.
	SaveManager.delete_world(id, 3)
	SaveManager.set_setting("country", id)
	St.globe__title_seen = true
	var globe = load("res://scenes/globe/globe.tscn").instance()
	add_child(globe)
	yield(_wait(20), "completed")
	globe.show_title(false)
	yield(_wait(4), "completed")
	globe.choose(country)
	globe._use_slot(1)
	globe.new_world()
	yield(_wait(2), "completed")
	check(globe._box != null and globe.slot == 3, "the globe finds the empty slot too")
	yield(_tap("ui_right"), "completed")
	check(globe.chosen["id"] == id, "and stays where it is meanwhile")
	yield(_tap("build_cancel"), "completed")
	check(globe._box == null and not globe._title.visible, "B closes only the question")
	yield(_tap("ui_accept"), "completed")
	check(globe._box != null, "A on an empty slot asks how to begin")
	globe._box._pick("")
	yield(_wait(3), "completed")
	globe.queue_free()
	yield(_wait(3), "completed")


func _on_chosen(slot: int, list: Array):
	list.append(slot)


func _shot(name_now: String):
	for i in 6:
		yield(get_tree(), "idle_frame")
	yield(VisualServer, "frame_post_draw")
	U.snap(get_viewport()).save_png("res://tests/output/rescue_%s_%s.png" % [id, name_now])


## The three houses with their cars and helpers, seen from the street.
func _pictures():
	yield(get_tree().create_timer(7.0), "timeout")
	world.hud.lesson.stop()
	world.hud._root.visible = false
	var camera = Camera.new()
	add_child(camera)
	camera.current = true
	camera.fov = 50.0
	world.set_process(false)
	for pair in [["police_station", "polisi", "drive_police_car"], ["hospital", "medis", "drive_ambulance"], ["fire_station", "damkar", "drive_fire_truck"]]:
		var house = world.objects.objects[world.objects.kinds_of(pair[0])[0]]
		var front = house.transform.basis.z.normalized()
		var side = house.transform.basis.x.normalized()
		world.player.teleport(house.translation + front * 22.0 + Vector3.UP * 0.3)
		for brain in world.npcs.brains:
			if brain.profile["id"] == pair[1]:
				brain.interrupt()
				brain.set_process(false)
				brain.set_physics_process(false)
				brain.character.teleport(house.translation + front * 9.6 + side * 1.0 + Vector3.UP * 0.2, atan2(-front.x, -front.z))
		camera.look_at_from_position(house.translation + front * 19.0 + side * 6.0 + Vector3.UP * 7.0, house.translation + front * 3.0 + Vector3.UP * 2.4, Vector3.UP)
		camera.current = true
		yield(_wait(20), "completed")
		yield(_shot(pair[0]), "completed")
		var car = world.objects.objects[world.objects.kinds_of(pair[2])[0]]
		camera.look_at_from_position(car.translation + (front * 4.4 + side * 2.6) + Vector3.UP * 2.5, car.translation + Vector3.UP * 0.8, Vector3.UP)
		yield(_shot(pair[2]), "completed")
		for brain in world.npcs.brains:
			if brain.profile["id"] == pair[1]:
				var at = brain.character.global_translation
				brain.character.visual.rotation.y = atan2(-front.x, -front.z)
				camera.look_at_from_position(at + front * 2.7 + side * 0.9 + Vector3.UP * 1.1, at + Vector3.UP * 0.65, Vector3.UP)
				yield(_shot(pair[1]), "completed")
	if world.objects_catalog().items.has("oil_palm"):
		var palm = world.objects.objects[world.objects.kinds_of("oil_palm")[1]].translation
		world.player.teleport(palm + Vector3(0, 0.3, 14))
		yield(_wait(20), "completed")
		camera.look_at_from_position(palm + Vector3(3, 4.0, 13), palm + Vector3(0, 2.0, 2), Vector3.UP)
		yield(_shot("palm"), "completed")
	world.hud._root.visible = true
	world.hud.open_menu()
	yield(_shot("menu"), "completed")
