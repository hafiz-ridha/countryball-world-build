extends Node
## The history of the landmark: prompt, pages, the question, and the way back.
##   ... res://tests/story.tscn -- ID   ("pictures" in a window)

var world
var checks = 0
var failures = 0
var id = TestCountry.id()


func check(fine, words):
	checks += 1
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", words])


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")
	yield(get_tree(), "idle_frame")


func _tap(action: String):
	for on in [true, false]:
		var event = InputEventAction.new()
		event.action = action
		event.pressed = on
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		yield(_wait(3), "completed")


func _shot(name: String):
	if "pictures" in OS.get_cmdline_args():
		yield(_wait(150), "completed")
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/story_%s_%s.png" % [id, name])
	else:
		yield(_wait(20), "completed")


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestStory%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	yield(_wait(30), "completed")
	if not world.landmarks.is_placed():
		check(not LandmarkStory.can_tell(world), "no story before the landmark stands")
		world.hud.tell_story()
		check(world.hud.overlay == null, "only a hint")
		# Clear the middle and put it there.
		for uid in world.objects.objects.keys():
			if world.objects.objects[uid].translation.length() < 32.0:
				world.objects.edit(uid, {})
		var key = world.landmarks.id()
		world.objects.edit(0, WorldObjects.make_state(key, world.objects.snap(key, Vector3(0, 0, -8), 0.0, true), 0.0, 0))
	check(world.landmarks.is_placed(), "%s stands" % world.landmarks.definition["name"])
	yield(_wait(5), "completed")
	var middle = JsonData.to_vec3(world.landmarks.record["position"])
	check(world.near_landmark(middle), "one can be near it")
	var kept = [world.camera_rig.yaw, world.camera_rig.distance]
	world.hud.tell_story()
	yield(_wait(3), "completed")
	var story = world.hud.overlay
	check(story is LandmarkStory, "the story opens")
	if not story is LandmarkStory:
		get_tree().quit(1)
		return
	var texts = {}
	for i in 4:
		texts[story._text.text] = true
		yield(_shot(str(i)), "completed")
		var eye = world.camera_rig.camera.global_translation
		check(U.fin(eye) and eye.y > world.terrain.height_at(eye.x, eye.z) + 1.0 and eye.distance_to(story._middle) < 110.0, "page %d is seen from %s" % [i + 1, eye])
		check(story.get_child(1).get_global_rect().end.y <= 720.5 and story.get_child(1).get_global_rect().position.y > 380.0, "the card leaves room for the picture")
		yield(_tap("ui_accept"), "completed")
	check(texts.size() == 4 and story.page == 4, "four different pages, then the question")
	yield(_shot("4"), "completed")
	check(story.buttons.size() == 4, "three answers and a way out")
	story._answer(2)
	check(not story._done, "a wrong answer only asks again")
	story._answer(0)
	check(story._done and id in LandmarkStory.read_so_far(), "the right one is remembered")
	yield(_tap("ui_accept"), "completed")
	yield(_wait(5), "completed")
	check(world.hud.overlay == null and world.camera_rig.cab == null and world.controller.enabled, "and one can walk on")
	check(abs(world.camera_rig.distance - kept[1]) < 0.01, "with the camera as it was")
	world.hud.tell_story()
	yield(_wait(3), "completed")
	yield(_tap("build_cancel"), "completed")
	check(world.hud.overlay == null, "B leaves it at once")
	print("%s story: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))
