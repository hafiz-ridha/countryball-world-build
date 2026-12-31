extends Node
## Walks out of the world on every side: the ball drops off and comes back in
## town, wherever it left. SHOTS=1 takes pictures.
##   godot --no-window --fixed-fps 60 --path . res://tests/edge.tscn -- JP

var failures = 0


func check(fine, what):
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", what])


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestEdge%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	var world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	var player = world.player
	world.controller.enabled = false
	world.controller.set_physics_process(false)
	var edge = world.terrain.half_size
	var town = player.respawn_point
	var falls = 0
	var middle = Vector3(0, 0, world.terrain.MIDDLE)
	for i in 16:
		var way = Vector3(0, 0, -1).rotated(Vector3.UP, TAU * i / 16.0)
		# Close to the edge, on the water or on the land.
		var reach = min(edge.x / max(abs(way.x), 0.01), edge.y / max(abs(way.z), 0.01))
		var from = middle + way * (reach - 6.0)
		from.y = max(world.terrain.height_at(from.x, from.z), world.config["water_level"]) + 1.0
		player.teleport(from)
		var fell = -1
		var back = -1
		var lowest = 100.0
		var far = 0.0
		for frame in 60 * 16:
			player.move_intent = way if back < 0 else Vector3.ZERO
			player.wants_roll = true
			if frame % 50 == 0 and fell < 0:
				player.jump()
			yield(get_tree(), "physics_frame")
			var at = player.global_translation
			lowest = min(lowest, at.y)
			far = max(far, (at - middle).dot(way) - reach)
			if player.falling and fell < 0:
				fell = frame
				falls += 1
			if OS.has_environment("SHOTS") and fell >= 0 and frame == fell + 25 and i in [0, 4]:
				yield(VisualServer, "frame_post_draw")
				U.snap(get_viewport()).save_png("res://tests/output/edge_%s_%d.png" % [world.config["id"], i])
			if fell >= 0 and back < 0 and not player.falling:
				back = frame
			if back >= 0 and frame > back + 110:
				break
		var at = player.global_translation
		if fell < 0:
			# Hills or a wall may close a side; then it must still stand on them.
			check(world.terrain.height_at(at.x, at.z) - 1.0 < at.y, "%s %d deg: held back by the land at %s" % [world.config["id"], i * 22, at.round()])
			continue
		check(back > fell and back - fell < 150 and lowest < -8.0, "%s %d deg: drops %.0f m past the edge, back after %.1f s" % [world.config["id"], i * 22, far, (back - fell) / 60.0])
		check(at.distance_to(town) < 12.0 and at.y > -0.5 and not world._is_blocked(at) and player.is_on_floor(), "  and stands in town at %s" % at.round())
	check(falls >= 8, "%d of 16 sides are open" % falls)
	print("%s edge: %d failed" % [world.config["id"], failures])
	get_tree().quit(failures)
