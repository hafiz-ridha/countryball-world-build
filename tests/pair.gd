extends Node
## The second player at everything there is to do, while the first one looks on
## and then does the same beside them.
##   godot --no-window --fixed-fps 60 --path . res://tests/pair.tscn -- JP

var failures = 0
var checks = 0
var world


func check(ok, what: String):
	checks += 1
	failures += int(not ok)
	if not ok:
		print("FAIL  %s" % what)


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestPair%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	seed(3)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	world.life.weather.automatic = false
	GameInput.set_second(1)
	GameInput.emit_signal("second_joined")
	yield(_wait(20), "completed")
	var two = world.player2
	var done = {}
	for object in world.objects.objects.values():
		if not is_instance_valid(object):
			continue
		var item = world.objects_catalog().items[object.state["item"]]
		var kind = "drive" if item.has("drive") else item.get("fun", "")
		if kind in ["", "eat", "dress", "cook"] or done.has(kind):
			continue
		done[kind] = true
		var size = world.objects.catalog.footprint(object.state["item"])
		var front = object.global_transform.xform(Vector3(0, 0.2, size.y * 0.5 + 0.9))
		world.player.teleport(front + Vector3(1.4, 0, 0))
		two.teleport(front)
		yield(_wait(6), "completed")
		var seen = two.global_translation
		world.pastimes2.start(object)
		check(world.pastimes2.kind == kind, "%s: the second player starts (%s)" % [kind, world.pastimes2.kind])
		for i in 5:
			world.pastimes2.press()
			if world.hud.overlay != null:
				world.hud.close_overlay()
			yield(_wait(16), "completed")
		check(world.pastimes2.kind in [kind, ""], "%s: goes on" % kind)
		if kind == "pray":
			# They share the picture, so both go into the mosque.
			var side = world.player.global_translation - two.global_translation
			check(world.pastimes.kind == "pray" and world.pastimes.outings.hall == world.pastimes2.outings.hall and world.pastimes.outings.hall != null, "pray: both are inside")
			check(abs(side.length() - Congregation.SPACE) < 0.01 and abs(side.z) < 0.01, "pray: side by side in one row %s" % side)
			world.pastimes2.stop()
			yield(_wait(30), "completed")
			check(world.pastimes.kind == "" and world.pastimes2.kind == "" and not two.simplified and not world.player.simplified, "pray: both are outside again")
			check(two.global_translation.distance_to(seen) < 6.0 and world.player.global_translation.distance_to(seen) < 8.0 and world.camera_rig.cab == null, "pray: where they came from")
			continue
		if kind == "inside":
			check(world.pastimes.kind == "inside" and world.pastimes.outings.room == world.pastimes2.outings.room and world.pastimes.outings.room != null, "inside: both look round")
			check(world.player.global_translation.distance_to(two.global_translation) > 0.8, "inside: next to each other")
			for i in 2:
				if world.pastimes2.kind != "":
					world.pastimes2.interact()
			yield(_wait(30), "completed")
			check(world.pastimes.kind == "" and world.pastimes2.kind == "" and not two.simplified and not world.player.simplified and world.camera_rig.cab == null, "inside: both are outside again")
			check(two.global_translation.distance_to(seen) < 6.0 and world.player.global_translation.distance_to(seen) < 8.0, "inside: where they came from")
			continue
		check(world.pastimes.kind == "" and (not world.player.simplified or kind in ["fly", "pilot"]), "%s: the first one stays free" % kind)
		if kind in ["sit", "picnic", "swim", "camp", "festival", "bounce", "ball", "pray", "clean", "kite"]:
			world.pastimes.start(object)
			yield(_wait(30), "completed")
			var gap = world.player.global_translation.distance_to(two.global_translation)
			check(world.pastimes.kind == kind and gap > 0.5, "%s: both at once, side by side (%.2f)" % [kind, gap])
			world.pastimes.stop()
		world.pastimes2.stop()
		yield(_wait(30), "completed")
		check(world.pastimes2.kind == "" and not two.simplified and two.visible and two.visual.visible, "%s: and is free again" % kind)
		check(two.global_translation.y > -3.0 and two.global_translation.distance_to(seen) < 40.0, "%s: on the ground nearby %s from %s, one %s" % [kind, two.global_translation, seen, world.player.global_translation])
	for animal in world.life.animals.animals:
		if Saddle.carries(animal):
			world.pastimes2.mount(animal)
			yield(_wait(80), "completed")
			check(world.pastimes2.kind == "saddle" and animal.rider == two, "saddle: the second player rides")
			world.pastimes2.stop()
			yield(_wait(20), "completed")
			check(animal.rider == null and not two.simplified, "saddle: and gets off")
			done["saddle"] = true
			break
	world.controller2._unhandled_input(_event("emote_happy_2"))
	yield(_wait(5), "completed")
	world.controller2._unhandled_input(_event("emote_happy_2"))
	check(two.visual.emote == "laugh", "the second player laughs too (%s) %s %s %s" % [two.visual.emote, world.controller2.enabled, world.controller2.quiet, world.pastimes2.kind])
	world.hud.open_overlay(PhotoMode.new(world), true)
	yield(_wait(5), "completed")
	world.hud.overlay.gather()
	yield(_wait(20), "completed")
	check(two.global_translation.distance_to(world.player.global_translation) < 3.0, "both in one picture")
	world.hud.overlay.close()
	two.teleport(world.player.global_translation + Vector3(500, 0, 0))
	yield(_wait(200), "completed")
	check(two.global_translation.distance_to(world.player.global_translation) < 14.0, "off the edge of the world and back (%.0f m)" % two.global_translation.distance_to(world.player.global_translation))
	print("%s pair: %d checks, %d failed; %s" % [world.config["id"], checks, failures, PoolStringArray(done.keys()).join(" ")])
	get_tree().quit(failures)


func _event(action):
	var event = InputEventAction.new()
	event.action = action
	event.pressed = true
	return event
