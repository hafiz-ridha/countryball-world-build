extends Node
## Stroking, feeding and riding the animals.
##   godot --no-window --fixed-fps 60 --path . res://tests/riding.tscn -- JP [shots]

var failures = 0
var checks = 0
var world
var shots = false
var p


func check(ok, what: String):
	checks += 1
	failures += int(not ok)
	if not ok or shots:
		print("%s  %s" % ["ok  " if ok else "FAIL", what])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")


func _shot(what: String):
	yield(_wait(2), "completed")
	if shots:
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/riding_%s_%s.png" % [world.config["id"], what])


func _hold(action: String, on: bool, power = 1.0):
	if on:
		Input.action_press(action, power)
	else:
		Input.action_release(action)


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestRiding%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	shots = "shots" in OS.get_cmdline_args()
	seed(3)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	p = world.pastimes
	world.life.weather.automatic = false
	world.life.weather.set_kind("sunny", true)
	yield(_wait(10), "completed")
	yield(_animals(), "completed")
	print("%s riding: %d checks, %d failed" % [world.config["id"], checks, failures])
	get_tree().quit(failures)


func _button():
	var event = InputEventAction.new()
	event.action = "interact"
	event.pressed = true
	world.controller._unhandled_input(event)
	yield(_wait(3), "completed")


func _animals():
	var rode = 0
	var fed = 0
	for animal in world.life.animals.animals:
		if Saddle.carries(animal):
			rode += 1
			yield(_ride(animal), "completed")
		elif fed == 0:
			fed += 1
			animal._begin("idle", 9.0)
			animal._path.clear()
			world.player.teleport(animal.global_translation + Vector3(animal.radius() + 0.9, 0.2, 0))
			yield(_wait(5), "completed")
			if world.controller.target() == "animal" and world.controller.beast == animal:
				yield(_button(), "completed")
				check(animal.state == "petted", "it is stroked first")
				yield(_button(), "completed")
				check(animal.state == "eat" and animal._label.text == "<3", "and then it gets something to eat")
	check(rode > 0, "there is an animal to ride")


func _ride(animal):
	var name_now = animal.type["id"]
	animal._begin("idle", 9.0)
	animal._path.clear()
	world.player.teleport(animal.global_translation + Vector3(animal.radius() + 0.9, 0.2, 0))
	yield(_wait(4), "completed")
	check(world.controller.target() == "animal", "%s: it can be met (%s)" % [name_now, world.controller.target()])
	world.controller.beast = animal
	world.controller._meet(animal)
	check(world.controller.animal_words() == U.t("Naik %s") % U.t(animal.type["name"]), "%s: after stroking it offers its back" % name_now)
	world.controller._meet(animal)
	check(p.kind == "saddle" and animal.rider == world.player, "%s: the ball climbs up" % name_now)
	yield(_wait(20), "completed")
	yield(_shot(name_now + "_up"), "completed")
	yield(_wait(70), "completed")
	check(p.saddle.phase == "ride" and world.player.global_translation.y > 1.0, "%s: it sits on top (%.1f m)" % [name_now, world.player.global_translation.y])
	var walk = 0.0
	var run = 0.0
	var way = 0.0
	var wrong = 0
	var apart = 0.0
	var stuck = 0
	var turned = 0
	var last = animal.global_translation
	for frame in 1500:
		# Like a child: straight on, and another way when that leads nowhere.
		var heading = (frame / 260 + turned) % 4
		_hold("move_up", heading in [0, 1])
		_hold("move_right", heading in [1, 2])
		_hold("move_down", heading in [2, 3])
		_hold("move_left", heading in [3, 0])
		_hold("roll", frame > 500)
		if frame == 650:
			yield(_shot(name_now), "completed")
		yield(get_tree(), "physics_frame")
		var at = animal.global_translation
		way += at.distance_to(last)
		stuck = stuck + 1 if p.saddle.speed < 0.6 else 0
		if stuck > 45:
			stuck = 0
			turned += 1
		last = at
		if frame < 480:
			walk = max(walk, p.saddle.speed)
		else:
			run = max(run, p.saddle.speed)
		wrong += int(not world.npcs.nav.is_free(at))
		apart = max(apart, Vector2(world.player.global_translation.x - at.x, world.player.global_translation.z - at.z).length())
	for action in ["move_left", "move_down", "move_up", "move_right", "roll"]:
		_hold(action, false)
	if run < 3.0:
		print("at ", animal.global_translation, " free ", world.npcs.nav.is_free(animal.global_translation), " someone ", world.life.animals.is_someone_at(animal.global_translation, animal, world.player), " area ", world.objects.build_area, " speed ", p.saddle.speed, " phase ", p.saddle.phase)
	check(walk > 1.5 and run > walk + 1.5, "%s: it walks (%.1f) and runs (%.1f)" % [name_now, walk, run])
	check(way > 40.0, "%s: over %.0f m" % [name_now, way])
	check(wrong < 3, "%s: never into a house (%d)" % [name_now, wrong])
	check(apart < 0.6, "%s: and the rider stays on (%.2f)" % [name_now, apart])
	check(world.player.can_roll or abs(world.player.visual._spin.rotation.x) < 0.02, "%s: upright where that matters" % name_now)
	yield(_wait(60), "completed")
	p.press()
	yield(_wait(30), "completed")
	check(animal.state == "eat", "%s: it eats out of the hand" % name_now)
	yield(_shot(name_now + "_eats"), "completed")
	yield(_wait(200), "completed")
	p.interact()
	yield(_wait(90), "completed")
	check(p.kind == "" and not world.player.simplified and animal.rider == null and world.player.global_translation.y < 1.6, "%s: and back on the ground" % name_now)
	yield(_wait(400), "completed")
	check(animal.state in ["idle", "walk", "eat", "sleep", "follow", "flee"], "%s: it lives on by itself (%s)" % [name_now, animal.state])
