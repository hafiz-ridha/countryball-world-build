extends Node
## Rolling into others: they hop off, nobody walks through anybody, and all
## goes on afterwards.   ... res://tests/push.tscn -- ID   ("pictures" in a window)

var world
var checks = 0
var failures = 0
var id = TestCountry.id()
var heard = 0


func check(fine, words):
	checks += 1
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", words])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")
	yield(get_tree(), "idle_frame")


func _heard(_by):
	heard += 1


var touched = {}


## Runs at the resident from five metres away; returns how far it was sent.
func _run_at(brain, roll: bool):
	var body = brain.character
	var spot = world.player.respawn_point
	brain.start("test", [{"act": "", "seconds": 30.0}])
	body.teleport(spot + Vector3(0, 0.1, 0))
	world.player.teleport(spot + Vector3(0, 0.1, 5))
	world.camera_rig.yaw = 0.0
	yield(_wait(20), "completed")
	touched = {}
	var from = body.global_translation
	var high = 0.0
	var tipped = 0.0
	if roll:
		Input.action_press("roll")
	world.controller.enabled = false
	for _i in 75:
		world.player.move_intent = Vector3(0, 0, -1) if body.global_translation.distance_to(from) < 0.6 else Vector3.ZERO
		world.player.wants_roll = roll
		yield(get_tree(), "physics_frame")
		for n in world.player.get_slide_count():
			touched[str(world.player.get_slide_collision(n).collider)] = true
		high = max(high, body.global_translation.y - from.y)
		tipped = max(tipped, 1.0 - body.visual.get_child(0).global_transform.basis.orthonormalized().y.dot(Vector3.UP))
	Input.action_release("roll")
	world.controller.enabled = true
	yield(_wait(60), "completed")
	return [body.global_translation.distance_to(from), high, body.is_on_floor(), body.global_translation]


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestPush%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	yield(_wait(30), "completed")
	var brain = world.npcs.brains[0]
	brain.character.connect("bumped", self, "_heard")
	var walked = yield(_run_at(brain, false), "completed")
	check(heard == 0, "walking only nudges (%.1f m)" % walked[0])
	var rolled = yield(_run_at(brain, true), "completed")
	check(heard >= 1, "rolling bumps")
	if heard == 0:
		print("   player at ", world.player.global_translation, " simplified ", world.player.simplified, brain.character.simplified, " resident ", rolled[3], " touched ", touched)
	check(rolled[0] > 1.5 and rolled[0] < 14.0, "it is sent off %.1f m" % rolled[0])
	check(rolled[1] > 0.15, "with a hop of %.2f m" % rolled[1])
	check(rolled[2] and U.fin(rolled[3]), "and stands on the ground again")
	check(brain.character.can_roll == world.player.can_roll and brain.character.visual.upright != world.player.can_roll, "who only hops stays upright")
	brain.interrupt()
	brain.character.be_bumped(Vector3.RIGHT, 1.0, world.player)
	yield(_wait(2), "completed")
	check(brain.activity == "look", "it laughs about it")
	yield(_wait(400), "completed")
	check(brain.activity != "look", "and goes on with its day")
	# Over the edge of the world and back.
	brain.character.simplified = false
	brain.character.teleport(Vector3(world.player.bounds.end.x + 3.0, 2.0, 0))
	yield(_wait(5), "completed")
	print("%s push: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))
