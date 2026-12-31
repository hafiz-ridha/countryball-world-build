extends Node
## The picture while travelling: it moves, never leaps back, and goes away.
##   godot --path . res://tests/journey.tscn -- JP PS [shots]

var failures = 0
var tree


func check(fine, what):
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", what])


func _ready():
	tree = get_tree()
	SaveManager.root = "TestJourney%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	get_parent().call_deferred("remove_child", self)
	tree.root.call_deferred("add_child", self)
	call_deferred("_run")


func _run():
	tree.current_scene = null
	for argument in OS.get_cmdline_args():
		if argument.length() == 2 and Countries.find(argument)["id"] == argument:
			Countries.travel(argument, tree)
			yield(_watch(argument), "completed")
	print("journey: %d failed" % failures)
	tree.quit(failures)


func _watch(id):
	var frames = 0
	var last = 0.0
	var back = 0
	var stand = 0.0
	var longest = 0.0
	var began = OS.get_ticks_msec()
	var before = began
	var shot = 0
	while frames < 6000:
		yield(tree, "idle_frame")
		frames += 1
		var now = OS.get_ticks_msec()
		longest = max(longest, now - before)
		before = now
		back += int(St.travel_shown < last - 0.001)
		last = St.travel_shown
		if "shots" in OS.get_cmdline_args() and St.travel_shown > [0.02, 0.3, 0.6, 0.93, 2.0][shot]:
			yield(VisualServer, "frame_post_draw")
			U.snap(tree.root).save_png("res://tests/output/journey_%s_%d.png" % [id, shot])
			shot += 1
		if tree.current_scene is CountryWorld and tree.current_scene._built and tree.current_scene.config["id"] == id and not tree.paused and _pictures(tree.root) == 0:
			break
	print("      %s: %d frames, %.1f s, longest stop %.0f ms" % [id, frames, (OS.get_ticks_msec() - began) / 1000.0, longest])
	check(frames > 40, "%s: the picture moves on the way" % id)
	check(back == 0, "%s: never backwards (%d)" % [id, back])
	check(last > 0.6, "%s: the plane gets there (%.2f)" % [id, last])
	check(_pictures(tree.root) == 0, "%s: and the picture is gone" % id)
	for i in 30:
		yield(tree, "idle_frame")
	check(tree.current_scene.player.is_physics_processing() and not tree.paused, "%s: play can begin" % id)


func _pictures(node):
	var count = int(node is TravelPicture and not node.is_queued_for_deletion() and not node.get_parent().is_queued_for_deletion())
	for child in node.get_children():
		count += _pictures(child)
	return count
