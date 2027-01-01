extends Node
## Emotes, company, a match against residents, storm with puddles, group photo.
##   godot --no-window --fixed-fps 60 --path . res://tests/friends.tscn -- JP [shots]

var failures = 0
var checks = 0
var world
var shots = false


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
		U.snap(get_viewport()).save_png("res://tests/output/friends_%s_%s.png" % [world.config["id"], what])


func _press(action: String):
	var event = InputEventAction.new()
	event.action = action
	event.pressed = true
	world.controller._unhandled_input(event)


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestFriends%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	shots = "shots" in OS.get_cmdline_args()
	seed(5)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	world.life.weather.automatic = false
	world.life.weather.set_kind("sunny", true)
	yield(_wait(10), "completed")
	yield(_emotes(), "completed")
	yield(_company(), "completed")
	yield(_photo(), "completed")
	yield(_match(), "completed")
	yield(_storm(), "completed")
	print("%s friends: %d checks, %d failed" % [world.config["id"], checks, failures])
	get_tree().quit(failures)


func _emotes():
	var visual = world.player.visual
	for pair in [["happy", "laugh"], ["sad", "surprised"]]:
		_press("emote_" + pair[0])
		yield(_wait(8), "completed")
		check(visual.emote == pair[0], "%s once" % pair[0])
		_press("emote_" + pair[0])
		yield(_wait(14), "completed")
		check(visual.emote == pair[1] and visual._face_now in ["laugh", "wow"], "twice is %s (%s)" % [pair[1], visual._face_now])
		check(world.player.can_roll or abs(visual._spin.rotation.x) < 0.02, "upright where that matters")
		world.camera_rig.yaw = visual.rotation.y + PI
		world.camera_rig.distance = 5.0
		yield(_wait(20), "completed")
		yield(_shot(pair[1]), "completed")
	yield(_wait(200), "completed")
	check(visual.emote == "", "and it passes")


func _company():
	var brain = world.npcs.brains[0]
	brain.start("rest", [{"act": "", "seconds": 60.0}])
	for other in world.npcs.brains:
		if other != brain:
			other.start("rest", [{"act": "", "seconds": 60.0}])
			other.character.teleport(Vector3(-60 + world.npcs.brains.find(other) * 3, 0.2, -40))
	world.player.teleport(world.player.respawn_point)
	brain.character.teleport(world.player.respawn_point + Vector3(1.3, 0.1, 0))
	yield(_wait(20), "completed")
	check(world.controller.target() == "resident" and U.t(brain.profile["name"]) in world.npcs.words_for(world.player), "someone to greet: %s" % world.npcs.words_for(world.player))
	_press("interact")
	yield(_wait(10), "completed")
	check(brain.activity == "talk" and world.npcs.words_for(world.player) == U.t("Ajak %s ikut") % U.t(brain.profile["name"]), "after that they can come along")
	_press("interact")
	yield(_wait(5), "completed")
	check(world.npcs.companions.has(brain), "they come along")
	yield(_wait(120), "completed")
	# A walk of a good distance, and the friend stays close.
	var goal = world.npcs.nav.nearest_free(world.player.global_translation + Vector3(-26, 0, -14), 12)
	world.player.teleport(goal + Vector3.UP * 0.2)
	var frames = 0
	while brain.character.global_translation.distance_to(world.player.global_translation) > 6.0 and frames < 1500:
		frames += 1
		yield(get_tree(), "physics_frame")
	check(frames < 1500, "and walk after the player (%.1f s)" % (frames / 60.0))
	yield(_wait(30), "completed")
	yield(_shot("company"), "completed")
	world.player.visual.play_emote("dance")
	yield(_wait(20), "completed")
	check(brain.activity == "copy" or brain.character.global_translation.distance_to(world.player.global_translation) > 8.0, "dances along (%s)" % brain.activity)
	yield(_wait(330), "completed")
	check(world.npcs.companions.has(brain) and brain.activity in ["follow", ""], "and comes along again (%s)" % brain.activity)
	check(world.npcs.resident_near(world.player) != brain, "a friend does not stand in the way of other things")
	world.npcs.companions[brain]["left"] = 0.0
	yield(_wait(150), "completed")
	check(world.npcs.companions.empty() and brain.activity != "follow", "says goodbye in the end (%s)" % brain.activity)


func _photo():
	world.hud.open_overlay(PhotoMode.new(world), true)
	yield(_wait(10), "completed")
	for i in 4:
		world.npcs.brains[i].start("rest", [{"act": "", "seconds": 60.0}])
		var near = world.npcs.nav.nearest_free(world.player.global_translation + Vector3(4 - i * 2, 0, 5), 8)
		world.npcs.brains[i].character.teleport(near + Vector3.UP * 0.1)
	yield(_wait(10), "completed")
	world.hud.overlay.gather()
	var posing = 0
	for brain in world.npcs.brains:
		posing += int(brain.activity == "pose")
	if posing < 2:
		for brain in world.npcs.brains:
			print("  ", brain.activity, " ", brain.character.global_translation, " player ", world.player.global_translation)
	check(posing >= 2, "%d residents come for the picture" % posing)
	yield(_wait(300), "completed")
	var close = 0
	for brain in world.npcs.brains:
		close += int(brain.activity == "pose" and brain.character.global_translation.distance_to(world.player.global_translation) < 5.0)
	check(close >= 2, "%d stand beside the player" % close)
	yield(_wait(120), "completed")
	# Everybody arrived and looks at the camera; nobody hides the player.
	var eye = world.camera_rig.camera.global_translation
	var hidden = 0
	for brain in world.npcs.brains:
		if brain.activity == "pose":
			var at = brain.character.global_translation
			var ahead = world.player.global_translation.direction_to(Vector3(eye.x, world.player.global_translation.y, eye.z))
			var off = at - world.player.global_translation
			var before = off.dot(ahead)
			hidden += int(before > 0.6 and (off - ahead * before).length() < 0.9)
			if brain.is_walking() or before > 0.6:
				print("      %s walking %s, %.1f before, %.1f aside" % [brain.profile["name"], brain.is_walking(), before, (off - ahead * before).length()])
	check(hidden == 0, "nobody stands before the player (%d)" % hidden)
	yield(_shot("photo"), "completed")
	if world.hud.overlay._landmark() != null:
		world.hud.overlay.show_landmark()
		yield(_wait(20), "completed")
		var rig = world.camera_rig
		var ahead = Vector3(-sin(rig.yaw), 0, -cos(rig.yaw))
		var there = world.hud.overlay._landmark().global_translation - world.player.global_translation
		there.y = 0.0
		check(ahead.dot(there.normalized()) > 0.95, "the landmark is behind the player")
		yield(_shot("landmark"), "completed")
	world.hud.overlay.close()
	yield(_wait(5), "completed")


func _match():
	var pitch = null
	for object in world.objects.objects.values():
		if object.state["item"] == "football_pitch":
			pitch = object
	if pitch == null:
		pitch = world.objects.objects.values()[0]
		for uid in world.objects.objects.keys():
			if world.objects.objects[uid].state["item"] in ["basket_court", "badminton_court"]:
				pitch = world.objects.objects[uid]
		if not pitch.state["item"] in ["basket_court", "badminton_court"]:
			print("      %s has no court" % world.config["id"])
			yield(_wait(1), "completed")
			return
	var p = world.pastimes
	world.player.teleport(pitch.global_translation + Vector3(0, 0.3, 0))
	yield(_wait(5), "completed")
	p.start(pitch)
	check(p.kind == "ball" and p._game != null and p._game.team.size() >= (1 if p._game.way == "net" else 2), "residents join the game (%d)" % (p._game.team.size() if p._game != null else 0))
	if p._game == null:
		return
	var game = p._game
	var total = 0
	var last = [0, 0]
	var touched = 0
	var way = 0.0
	var was = p._ball.global_translation
	var wins = 0
	world.player.teleport(pitch.global_transform.xform(Vector3(-4.0, 0.3, 3.0)))
	for frame in 60 * 90:
		yield(get_tree(), "physics_frame")
		way += p._ball.global_translation.distance_to(was) if p._ball.global_translation.distance_to(was) < 1.0 else 0.0
		was = p._ball.global_translation
		if game.score != last:
			if game.score == [0, 0]:
				wins += 1
			total += 1
			last = game.score.duplicate()
		if frame == 900:
			yield(_shot("match"), "completed")
		if total >= 4 and frame > 1200:
			break
	check(way > (3.0 if game.way == "net" else 15.0), "%s: the ball is played (%.0f m)" % [pitch.state["item"], way])
	if game.is_match and game.way != "net":
		check(total >= 1, "goals are made (%d changes, %s)" % [total, str(game.score)])
	var brains = []
	for one in game.team:
		brains.append(one["brain"])
	p.interact()
	yield(_wait(5), "completed")
	check(p.kind == "" and p._game == null, "one press ends it")
	var free = 0
	for brain in brains:
		free += int(brain.activity != "match")
	check(free == brains.size(), "and everybody goes their way")


func _storm():
	var life = world.life
	life.weather.set_kind("storm", true)
	check(life.weather.is_raining(), "a storm is rain too")
	var most = 0.0
	var steps = 0.0
	var was = 0.0
	life.weather._strike = 1.0
	for frame in 400:
		yield(get_tree(), "idle_frame")
		most = max(most, life.weather.flash)
		steps = max(steps, was - life.weather.flash)
		was = life.weather.flash
	check(most > 0.9 and steps < 0.1, "one soft light, no flicker")
	life.puddles.wet = 0.9
	yield(_wait(120), "completed")
	check(life.puddles.visible and life.puddles.mesh != null, "puddles lie about")
	world.player.teleport(world.player.respawn_point)
	world.camera_rig.distance = 14.0
	world.camera_rig.pitch = deg2rad(-30)
	yield(_wait(40), "completed")
	yield(_shot("storm"), "completed")
	life.weather.set_kind("sunny", true)
	yield(_wait(60), "completed")
	check(life.puddles.visible, "they stay after the rain")
	yield(_shot("puddles"), "completed")
	life.puddles.wet = 0.01
	yield(_wait(120), "completed")
	check(not life.puddles.visible, "and dry up")
