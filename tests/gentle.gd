extends Node
## Saving little by little: the file is the same as when it is saved at once,
## and nothing is lost when something comes in between.
##   ... res://tests/gentle.tscn -- ID

var world
var checks = 0
var failures = 0


func check(fine, words):
	checks += 1
	failures += int(not fine)
	if not fine:
		print("FAIL  %s" % words)


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "idle_frame")


func _kept(slot: int):
	return SaveManager.load_world(world.config["id"], slot)


func _tree(at: Vector3):
	return world.objects.edit(0, WorldObjects.make_state("rock", at, 0.0, 0))


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestGentle%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	yield(_wait(30), "completed")
	var land = Vector3(-182, 0, -8)
	check(world.save(true), "saves at once")
	var slot = world.slot
	var count = _kept(slot)["objects"].size()
	_tree(land)
	check(world._dirty, "an edit has to be saved")
	world._autosave_left = 0.0
	yield(_wait(3), "completed")
	check(world._gentle > 0, "it begins by itself")
	check(_kept(slot)["objects"].size() == count, "the old file still stands")
	var frames = 0
	while (world._gentle >= 0 or SaveManager.storage.is_busy()) and frames < 400:
		frames += 1
		yield(get_tree(), "idle_frame")
	var now = _kept(slot)
	check(frames > 5 and frames < 60 and now["objects"].size() == count + 1 and not world._dirty, "done after %d frames (%d objects)" % [frames, now["objects"].size()])
	check(JSON.print(now["objects"]) == JSON.print(JSON.parse(world.objects.to_text()).result), "with all the objects")
	var keys = now.keys()
	world.save(true)
	check(str(_kept(slot).keys()) == str(keys), "and the same parts")
	# An edit while the text is put together, and one while the file is written.
	_tree(land + Vector3(4, 0, 0))
	world._gentle = 0
	yield(_wait(4), "completed")
	_tree(land + Vector3(8, 0, 0))
	while world._gentle >= 0:
		yield(get_tree(), "idle_frame")
	check(SaveManager.storage.is_busy(), "the file is on its way")
	_tree(land + Vector3(12, 0, 0))
	while SaveManager.storage.is_busy():
		yield(get_tree(), "idle_frame")
	check(_kept(slot)["objects"].size() == count + 3 and world._dirty, "what came later is saved the next time (%d)" % (_kept(slot)["objects"].size() - count))
	# Leaving, another slot and the HOME button in the middle of it.
	world._gentle = 0
	yield(_wait(3), "completed")
	check(world.save(true) and world._gentle < 0 and _kept(slot)["objects"].size() == count + 4, "saving by hand wins")
	_tree(land + Vector3(16, 0, 0))
	world._gentle = 0
	while world._gentle >= 0:
		yield(get_tree(), "idle_frame")
	SaveManager.notification(NOTIFICATION_WM_FOCUS_OUT)
	check(not SaveManager.storage.is_busy() and _kept(slot)["objects"].size() == count + 5, "leaving the game finishes the file")
	_tree(land + Vector3(20, 0, 0))
	world._gentle = 0
	while world._gentle >= 0:
		yield(get_tree(), "idle_frame")
	world.open_slot(2)
	check(_kept(slot)["objects"].size() == count + 6, "another slot: the first is complete")
	yield(_wait(20), "completed")
	check(world.save(true) and _kept(2)["objects"].size() != count + 6, "and the second is its own")
	# Somebody who edits in every frame.
	world._gentle = 0
	for i in 320:
		world.player.teleport(Vector3(0, 0.2, 9))
		world.objects.edit(world.objects.objects.keys()[3], world.objects.objects.values()[3].state.duplicate())
		yield(get_tree(), "idle_frame")
	check(world._gentle < 0, "who never stops is saved all the same")
	# A card that is full.
	world._dirty = false
	SaveManager.storage.begin("no/../\u0001:/x", "x", Cb.new(world, "_on_saved", [world.slot]))
	SaveManager.storage.finish()
	check(world._dirty, "a failure is tried again")
	print("%s gentle: %d checks, %d failed" % [world.config["id"], checks, failures])
	get_tree().quit(int(failures > 0))
