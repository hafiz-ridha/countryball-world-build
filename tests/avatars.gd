extends Node
## Every ready look of a country on the player: on foot, in a vehicle, on an
## animal, during an activity, in the wardrobe, and after saving and loading.
##   godot --no-window --fixed-fps 60 --path . res://tests/avatars.tscn -- JP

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


## Everything of the look is there, with a shape, near the ball, and visible.
func _whole(visual, look: Dictionary, when: String):
	var expected = AccessoryLibrary.shown(look["accessories"]).size()
	var fine = visual._accessories.size() == expected and visual.is_visible_in_tree()
	for node in visual._accessories:
		if not is_instance_valid(node) or not node.is_visible_in_tree() or node.mesh == null or node.mesh.get_surface_count() == 0 or node.get_aabb().size.length() < 0.05:
			fine = false
		elif node.global_transform.origin.distance_to(visual.global_transform.origin) > 2.5:
			fine = false
	check(fine, "%s: %d of %d parts" % [when, visual._accessories.size(), expected])
	check(visual._eyes == look["eyes"] and visual._brows == look["brows"] and visual._cheeks == look["cheeks"], "%s: the face" % when)


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestAvatars%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	seed(3)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	world.life.weather.automatic = false
	var id = world.config["id"]
	var visual = world.player.visual
	var looks = AvatarLibrary.presets(id)
	check(looks.size() >= 3, "ready looks (%d)" % looks.size())
	var car
	for object in world.objects.objects.values():
		if world.objects_catalog().items[object.state["item"]].has("drive"):
			car = object
	var steed
	for animal in world.life.animals.animals:
		if Saddle.carries(animal):
			steed = animal
	for i in looks.size():
		var look = looks[i]
		var name = "%s %s" % [id, look["id"]]
		check(AvatarLibrary.picture(id, look["id"]) != null, "%s has a picture" % name)
		world.wear(look)
		var fits = AvatarLibrary.fitting(look, world.player.can_roll)
		_whole(visual, fits, name + " standing")
		world.player.move_intent = Vector3(1, 0, 0)
		yield(_wait(3), "completed")
		_whole(visual, fits, name + " walking")
		check(JSON.print(world.outfit) == JSON.print(AvatarLibrary.sanitize(JSON.parse(JSON.print(world.outfit)).result)), name + " survives writing and reading")
		if i % 6 == 0 and car != null:
			world.pastimes.start(car)
			yield(_wait(20), "completed")
			check(world.pastimes.kind == "drive", name + " drives")
			_whole(visual, fits, name + " driving")
			world.pastimes.stop()
			yield(_wait(4), "completed")
			_whole(visual, fits, name + " after driving")
		if i % 6 == 1 and steed != null:
			world.pastimes.mount(steed)
			yield(_wait(70), "completed")
			_whole(visual, fits, name + " riding")
			world.pastimes.stop()
			yield(_wait(10), "completed")
	# A second world opened from the save wears the same.
	var last = looks[looks.size() - 1]
	world.wear(last)
	var worn = JSON.print(world.outfit)
	check(world.save(true), "the world is saved")
	var saved = SaveManager.load_world(id, world.slot)
	check(JSON.print(AvatarLibrary.sanitize(saved["player"])) == worn, "the look is in the save")
	world.hud.open_overlay(Wardrobe.new(world))
	yield(_wait(4), "completed")
	check(world.hud.overlay is Wardrobe, "the wardrobe opens")
	world.hud.overlay.close()
	yield(_wait(3), "completed")
	_whole(visual, AvatarLibrary.fitting(last, world.player.can_roll), "after the wardrobe")
	# Residents are dressed too.
	var bare = 0
	for brain in world.npcs.brains:
		for node in brain.character.visual._accessories:
			bare += int(node.mesh == null)
	check(bare == 0, "residents wear real things")
	print("%s avatars: %d looks, %d checks, %d failed" % [id, looks.size(), checks, failures])
	get_tree().quit(failures)
