extends Node
## Every ball game has somebody to play against, by day, by night and in the
## rain; both sides can score, and everybody is free again afterwards.
##   ... res://tests/games.tscn -- ID [only <item>]    ("pictures" in a window)

const COURTS = ["football_pitch", "basket_court", "tennis_court", "badminton_court", "rink_hoki", "petanque", "ring_basket"]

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


func _shot(name: String):
	yield(get_tree(), "idle_frame")
	if "pictures" in OS.get_cmdline_args():
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/game_%s_%s.png" % [id, name])


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestGames%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	seed(int(OS.get_environment("SEED")) if OS.has_environment("SEED") else 5)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	world.life.weather.automatic = false
	world.life.clock.running = false
	yield(_wait(30), "completed")
	var items = world.objects_catalog().items
	var when = id.hash() % 3
	var args = OS.get_cmdline_args()
	for court in COURTS:
		if items.has(court) and (not "only" in args or court in args):
			yield(_play(court, ["day", "night", "rain"][when % 3]), "completed")
			when += 1
	if items.has("race_gate"):
		var gate = null
		for object in world.objects.objects.values():
			if object.state["item"] == "race_gate":
				gate = object
		if gate != null:
			world.life.clock.set_time(1, 10.0)
			world.life.weather.set_kind("sunny", true)
			world.player.teleport(gate.global_transform.xform(Vector3(0, 0.2, 1.6)))
			yield(_wait(5), "completed")
			world.pastimes.start(gate)
			yield(_wait(30), "completed")
			check(world.pastimes.kind == "race" and world.pastimes.outings._friends.size() == 3, "three others ride along in the race")
			world.pastimes.stop()
			yield(_wait(10), "completed")
	print("%s games: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))


func _play(kind: String, when: String):
	world.life.clock.set_time(1, 22.0 if when == "night" else 10.0)
	world.life.weather.set_kind("rain" if when == "rain" else "sunny", true)
	yield(_wait(240), "completed")
	var at = Vector3(-182, 0, -6)
	var uid = 0
	for object in world.objects.objects.values():
		if object.state["item"] == kind:
			uid = object.uid
	if uid == 0:
		uid = world.objects.edit(0, WorldObjects.make_state(kind, at, 0.0, 0))
		yield(_wait(10), "completed")
	var court = world.objects.objects.get(uid)
	check(court != null, kind + " stands")
	if court == null:
		return
	at = court.global_translation
	var player = world.player
	player.teleport(court.global_transform.xform(Vector3(-2.0, 0.3, 1.2)))
	world.camera_rig.snap_to_target()
	yield(_wait(20), "completed")
	var p = world.pastimes
	p.start(court)
	check(p.kind == "ball", "%s begins" % kind)
	if p.kind != "ball":
		return
	var game = p._game
	var foes = 0
	for one in game.team:
		foes += int(one["side"] == -1)
	check(game.is_match and foes >= 1 and game.rivals() != "", "%s by %s: %d to play against (%s)" % [kind, when, foes, game.rivals()])
	var came = -1
	var ours = 0
	var theirs = 0
	var last = [0, 0]
	var touched = false
	var wins = 0
	world.controller.enabled = false
	# Somebody who plays fairly well for a while and then only watches.
	for frame in 60 * (130 if game.way == "goal" else 75):
		yield(get_tree(), "physics_frame")
		if came < 0:
			for one in game.team:
				if one["side"] == -1 and one["brain"].character.global_translation.distance_to(at) < 11.0:
					came = frame
		if p._ball.last in p._ball.foes:
			touched = true
		if str(game.score) != str(last):
			ours += int(game.score[0] > last[0])
			theirs += int(game.score[1] > last[1])
			if game.score == [0, 0]:
				wins += 1
				ours += int(last[0] == 2)
				theirs += int(last[1] == 2)
			last = game.score.duplicate()
		player.move_intent = _wish(game, court, player) if (frame < 60 * 35 or ours == 0) and ours < 2 else Vector3.ZERO
		if frame == 900:
			yield(_shot(kind), "completed")
		if ours > 0 and theirs > 0 and frame > 1500:
			break
	player.move_intent = Vector3.ZERO
	world.controller.enabled = true
	print("      %s by %s: after %.1f s, ours %d, theirs %d" % [kind, when, came / 60.0, ours, theirs])
	check(came >= 0 and came < 60 * 12, "%s: they come soon (%.1f s)" % [kind, came / 60.0])
	check(touched, "%s: they touch the ball" % kind)
	if not touched:
		for one in game.team:
			print("      %s %s %s walks %s waits %s step %s" % [one["brain"].profile["name"], one["brain"].activity, one["brain"].character.global_translation - at, one["brain"].is_walking(), one["brain"]._waits, one["brain"]._step])
	check(ours > 0, "%s: the player can score" % kind)
	check(theirs > 0, "%s: the others can score" % kind)
	var brains = []
	for one in game.team:
		brains.append(one["brain"])
	p.interact()
	yield(_wait(10), "completed")
	check(p.kind == "", "%s: one press ends it" % kind)
	for brain in brains:
		check(brain.activity != "match", "%s: %s is free again" % [kind, brain.profile["name"]])
	yield(_wait(240), "completed")
	for brain in brains:
		check(world.npcs.nav.covers(brain.character.global_translation), "%s: %s is back in town %s" % [kind, brain.profile["name"], brain.character.global_translation])
	if court.global_translation.distance_to(Vector3(-182, 0, -6)) < 1.0:
		world.objects.edit(uid, {})
	yield(_wait(20), "completed")


func _wish(game, court, player):
	var ball = game.ball
	var at = ball.global_translation
	var inside = court.global_transform.affine_inverse()
	var spot = inside.xform(at)
	var goal = Vector3(ball.rules.get("x", 7.5), 0, 0)
	match game.way:
		"net":
			if sign(spot.x) != game.mine:
				spot = Vector3(game.mine * game._half.x * 0.5, 0, 0)
			var way = court.global_transform.xform(Vector3(spot.x, 0, spot.z)) - player.global_translation
			way.y = 0.0
			return way.normalized() if way.length() > 0.4 else Vector3.ZERO
		"hoop":
			goal = Vector3(4.5, 0, 0)
		"ring", "spot":
			goal = ball.rules["at"]
			goal.y = 0.0
	var aim = court.global_transform.xform(goal) - at
	aim.y = 0.0
	aim = aim.normalized()
	var go = at - aim * 1.1 - player.global_translation
	go.y = 0.0
	var line = at - player.global_translation
	line.y = 0.0
	if line.normalized().dot(aim) > 0.8 and line.length() < 2.2:
		return aim * 0.9
	if line.dot(aim) < 0.0:
		go += aim.cross(Vector3.UP) * 1.2
	return go.normalized() * 0.9
