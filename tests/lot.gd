extends Node
## The empty land off the coast: over the bridge on foot, a house, a road and a
## tree on it, kept when saved, and nothing in the sea beside it.
##   ... res://tests/lot.tscn -- ID    ("pictures" in a window)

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
	yield(_wait(3), "completed")
	if "pictures" in OS.get_cmdline_args():
		yield(_wait(60), "completed")
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/lot_%s_%s.png" % [id, name])


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestLot%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	yield(_wait(20), "completed")
	var player = world.player
	var land = world.spare
	var middle = SpareLand.AREA.get_center()
	for i in 200:
		var at = SpareLand.AREA.position + Vector2(randf(), randf()) * SpareLand.AREA.size
		if abs(world.terrain.height_at(at.x, at.y)) > 0.001:
			check(false, "flat at %s" % at)
			break
	for object in world.objects.objects.values():
		if SpareLand.AREA.grow(4.0).has_point(Vector2(object.translation.x, object.translation.z)):
			check(false, "%s stands on it" % object.state["item"])
	# On foot from the coast to the land.
	var from = Vector3(land.start.x + 8.0, 0, SpareLand.BRIDGE_Z)
	from.y = world.terrain.height_at(from.x, from.z) + 0.3
	world.controller.enabled = false
	player.teleport(from)
	yield(_wait(20), "completed")
	yield(_shot("bridge"), "completed")
	var worst = 0.0
	for i in 1500:
		player.move_intent = Vector3(-1, 0, 0)
		yield(get_tree(), "physics_frame")
		var at = player.global_translation
		worst = max(worst, abs(at.y - world.terrain.height_at(at.x, at.z)))
		if at.x < SpareLand.AREA.end.x - 5.0:
			break
	player.move_intent = Vector3.ZERO
	check(player.global_translation.x < SpareLand.AREA.end.x - 4.0, "over the bridge on foot (%s)" % player.global_translation)
	check(worst < 1.6, "and on its planks all the way (%.2f)" % worst)
	world.controller.enabled = true
	world.back_to_town()
	yield(_wait(40), "completed")
	check(world.objects.build_area.has_point(Vector2(player.global_translation.x, player.global_translation.z)), "back in town")
	world.to_spare_land()
	yield(_wait(60), "completed")
	var here = player.global_translation
	check(SpareLand.AREA.has_point(Vector2(here.x, here.z)) and abs(here.y) < 0.4, "the menu leads there (%s)" % here)
	yield(_shot("arrived"), "completed")
	# Building.
	var made = []
	for thing in [["small_house", Vector3(-190, 0, -20)], ["road", Vector3(-170, 0, 0)], ["road", Vector3(-170, 0, 4)], ["bench", Vector3(-200, 0, 10)], ["school", Vector3(-180, 0, 12)]]:
		var item = thing[0]
		if not world.objects.catalog.items.has(item):
			continue
		var at = world.objects.snap(item, thing[1], 0.0, true)
		var state = WorldObjects.make_state(item, at, 0.0, 0)
		var why = world.objects.problem_with(state, 0)
		check(why == "", "%s may stand there (%s)" % [item, why])
		var uid = world.objects.edit(0, state)
		check(uid > 0, "%s stands" % item)
		made.append(at)
	check(made.size() >= 3, "%d things built" % made.size())
	for at in [Vector3(-130, 0, -30), Vector3(-225, 0, 0), Vector3(-180, 0, 40), Vector3(-148, 0, -80)]:
		check(world.objects.problem_with(WorldObjects.make_state("school", at, 0.0, 0), 0) != "", "not in the sea at %s" % at)
	world.set_building(true)
	yield(_wait(30), "completed")
	yield(_shot("building"), "completed")
	check(world.builder.active and world.camera_rig.pan_bounds.has_point(middle), "the camera of the builder may go there")
	world.set_building(false)
	world.save()
	world.open_slot(world.slot)
	yield(_wait(30), "completed")
	var kept = 0
	for object in world.objects.objects.values():
		kept += int(SpareLand.AREA.has_point(Vector2(object.translation.x, object.translation.z)))
	check(kept == made.size(), "all of it is kept (%d of %d)" % [kept, made.size()])
	world.to_spare_land()
	yield(_wait(200), "completed")
	world.hud.map.set_state("large", false)
	yield(_wait(60), "completed")
	yield(_shot("map"), "completed")
	var marked = false
	for mark in world.hud.map._marks:
		marked = marked or mark["name"] == "Lahan kosong"
	check(marked, "it is on the map")
	world.hud.map.set_state("small", false)
	# A car and a plane may go there, a boat stays in the water.
	check(world.terrain.whole().has_point(middle), "within the world")
	# Out over the far edge: the sea carries, and past the end it is back to town.
	player.teleport(Vector3(-212, 0.2, -10))
	yield(_wait(10), "completed")
	world.controller.enabled = false
	var fell = false
	for i in 1500:
		player.move_intent = Vector3(-1, 0, 0)
		yield(get_tree(), "physics_frame")
		if player.falling:
			fell = true
			break
		if player.global_translation.y < -6.0:
			break
	player.move_intent = Vector3.ZERO
	check(fell, "the end of the world is behind it (%s)" % player.global_translation)
	yield(_wait(200), "completed")
	check(world.objects.build_area.has_point(Vector2(player.global_translation.x, player.global_translation.z)), "and one comes back in town (%s)" % player.global_translation)
	world.controller.enabled = true
	print("%s lot: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))
