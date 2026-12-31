extends Node
## Into every building one can enter: walk to all six things with the stick,
## look at each, put the card away, go out again; the desk opens the Academy.
## "a", "b" and "c" are parts.
##   ... res://tests/rooms.tscn -- ID    ("pictures" in a window)

var world
var checks = 0
var failures = 0
var id = TestCountry.id()
var pictures = "pictures" in OS.get_cmdline_args()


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
	yield(_wait(2), "completed")
	if pictures:
		yield(_wait(50), "completed")
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/room_%s_%s.png" % [id, name])


func _push(way: Vector3):
	for pair in [["move_right", way.x], ["move_left", -way.x], ["move_back", way.z], ["move_forward", -way.z]]:
		if pair[1] > 0.05:
			Input.action_press(pair[0], pair[1])
		else:
			Input.action_release(pair[0])


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestRooms%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	yield(_wait(20), "completed")
	var p = world.pastimes
	SaveManager.set_setting("academy_art", "02468ab1".repeat(48))
	var wanted = RoomVisit.rooms().keys()
	if "a" in OS.get_cmdline_args():
		wanted = wanted.slice(0, 3)
	elif "b" in OS.get_cmdline_args():
		wanted = wanted.slice(4, 6)
	elif "c" in OS.get_cmdline_args():
		wanted = wanted.slice(7, 9)
	if not pictures:
		Engine.time_scale = 3.0  # the same steps, only sooner
	var door = Vector3.ZERO
	for room_id in wanted:
		check(world.objects.catalog.items.has(room_id), "%s can be built here" % room_id)
		world.objects.load_from([])
		var uid = world.objects.edit(0, WorldObjects.make_state(room_id, Vector3(-20, 0, 6), 0.0, 0))
		var deep = world.objects.catalog.footprint(room_id).y
		world.player.teleport(Vector3(-20, 0.1, 6 + deep * 0.5 + 0.95))
		yield(_wait(24), "completed")
		if p.prompt() == "":
			# Somebody stood right there and both slid aside; step back.
			world.player.teleport(Vector3(-20, 0.1, 6 + deep * 0.5 + 0.95))
			yield(_wait(24), "completed")
		var before = world.player.global_translation
		check(p.prompt() == U.t("Lihat ke dalam"), "%s: the way in is offered (%s)" % [room_id, p.prompt()])
		p.interact()
		yield(_wait(50), "completed")
		var room = p.outings.room
		if room == null:
			check(false, "%s: inside" % room_id)
			continue
		check(world.camera_rig.cab != null and world.hud._help.visible, "%s: seen from the door, with help" % room_id)
		if room_id == "school":
			var hung = 0
			for node in room.hall.get_children():
				hung += int(node is Sprite3D)
			check(hung == 1, "the last drawing hangs in the school")
		check(p.outside().distance_to(before) < 0.5, "a save keeps the place in the land")
		yield(_shot(room_id), "completed")
		var tipped = 0.0
		# The desk of the Academy first, then the six things.
		var order = [6] + range(6)
		check(room._shows.size() == 7 and room._shows[6]["learn"], "%s: six things and a desk" % room_id)
		for number in order:
			var goal = room._shows[number]["node"].translation
			var turns = 0
			while room.people[0]["near"] != number and turns < 420:
				var at = room.people[0]["at"]
				var way = goal - at
				# Along the open middle first, as one would.
				if abs(way.x) > 1.2 and at.z < 1.2:
					way = Vector3(way.x, 0, 3.0)
				elif abs(way.x) > 1.2:
					way.z = 0.0
				if at.distance_to(room._host_at) < 1.25:
					way = Vector3(way.x, 0, 4.0 if at.z >= room._host_at.z else -4.0)
				if turns > 180:
					# Round whatever stands there.
					way = Vector3(goal.x - at.x, 0, goal.z - at.z).rotated(Vector3.UP, 0.9 * sin(turns * 0.05))
				_push(way.normalized())
				yield(get_tree(), "physics_frame")
				turns += 1
				var lean = world.player.visual._spin.rotation
				tipped = max(tipped, abs(lean.x) + abs(lean.z))
			_push(Vector3.ZERO)
			check(room.people[0]["near"] == number, "%s: one can walk to %s" % [room_id, room._shows[number]["name"]])
			if room.people.empty() or room.people[0]["near"] != number:
				break
			p.press()
			yield(_wait(3), "completed")
			if number == 6:
				var screen = world.hud.overlay
				check(screen is AcademyScreen and screen.only == Academy.book()["places"][room_id], "%s: the desk opens the Academy" % room_id)
				yield(_shot(room_id + "_desk"), "completed")
				if screen != null:
					for i in 2:
						if world.hud.overlay != null:
							screen.close()
				yield(_wait(3), "completed")
				check(world.hud.overlay == null and p.kind == "inside", "%s: and back in the room" % room_id)
				continue
			var card = room._cards[0][0]
			check(card.visible and room._cards[0][2].text.length() > 12, "%s: and hears about %s" % [room_id, room._shows[number]["name"]])
			var fits = Rect2(Vector2.ZERO, world.hud.get_viewport().get_visible_rect().size).encloses(card.get_global_rect())
			check(fits, "%s: the card fits the screen %s" % [room_id, card.get_global_rect()])
			if number == 2:
				yield(_shot(room_id + "_card"), "completed")
			if room._shows[number]["food"]:
				p.press()
				yield(_wait(3), "completed")
				check(world.hud.overlay is BagScreen, "the food stall sells food")
				world.hud.close_overlay()
				yield(_wait(3), "completed")
				check(p.kind == "inside" and world.hud.overlay == null, "and one is still in the market")
				p.press()
				yield(_wait(3), "completed")
			if number < 5:
				p.interact()
				yield(_wait(2), "completed")
				check(p.kind == "inside" and not card.visible, "%s: the card goes away first" % room_id)
		check(room_id in RoomVisit.known(), "%s: is known now" % room_id)
		check(world.player.can_roll or tipped < 0.001, "the ball that may not tip stands upright (%.3f)" % tipped)
		p.interact()
		p.interact()
		yield(_wait(30), "completed")
		check(p.kind == "" and p.outings.room == null and world.camera_rig.cab == null and not world.player.simplified, "%s: out again" % room_id)
		check(world.player.global_translation.distance_to(before) < 3.0, "%s: where one came from" % room_id)
		door = before
	# Nothing breaks when the building goes while somebody is inside.
	if p.prompt() == "":
		world.player.teleport(door)
		yield(_wait(24), "completed")
	p.interact()
	yield(_wait(10), "completed")
	if p.kind == "inside":
		world.objects.load_from([])
		yield(_wait(20), "completed")
		check(p.kind == "" and world.camera_rig.cab == null and world.player.global_translation.y > -3.0, "the building vanishes")
	else:
		check(false, "one can go in twice")
	print("%s rooms: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))
