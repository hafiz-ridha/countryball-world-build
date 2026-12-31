extends Node
## Run: godot --headless --fixed-fps 60 --path . res://tests/test_runner.tscn
## Add "-- core" or "-- living" to run one half, and "MY" or "SA" for another country, so all can run side by side
## (give each its own user data folder).
## Exit code is the number of failed checks. Uses its own save folder.

## What differs between the countries. "big" and "house" are two buildings, the
## house 10 by 8 metres; "wall" is a route that a starter building blocks.
var _vehicles_before: int = 0
var failures: int = 0
var checks: int = 0
var world
var starter_count: int = 0
var id = TestCountry.id()
var expected: Dictionary = Expect.of(id)
var house: String = expected["house"]


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestSaves%s" % str(TestCountry.args())
	_wipe()
	var co7 = _open_world()
	if co7 is GDScriptFunctionState:
		co7 = yield(co7, "completed")
	world = co7
	_hold(11.0, "sunny")
	var part = "" if TestCountry.args().empty() else TestCountry.args()[0]
	if part != "living":
		var co8 = _core()
		if co8 is GDScriptFunctionState:
			co8 = yield(co8, "completed")
	if part != "core":
		var co9 = _living()
		if co9 is GDScriptFunctionState:
			co9 = yield(co9, "completed")
	_wipe()
	print("%d checks, %d failed" % [checks, failures])
	get_tree().quit(failures)


func _core():
	_test_content()
	_test_starter_is_valid()
	_test_placement_rules()
	_test_history()
	var co10 = _test_build_controller()
	if co10 is GDScriptFunctionState:
		co10 = yield(co10, "completed")
	var co11 = _test_landmark()
	if co11 is GDScriptFunctionState:
		co11 = yield(co11, "completed")
	var co12 = _test_player()
	if co12 is GDScriptFunctionState:
		co12 = yield(co12, "completed")
	var co13 = _test_residents()
	if co13 is GDScriptFunctionState:
		co13 = yield(co13, "completed")
	var co14 = _test_traffic()
	if co14 is GDScriptFunctionState:
		co14 = yield(co14, "completed")
	if world.objects.catalog.items.has("guideway"):
		var co15 = _test_guideways()
		if co15 is GDScriptFunctionState:
			co15 = yield(co15, "completed")
	var co16 = _test_save_round_trip()
	if co16 is GDScriptFunctionState:
		co16 = yield(co16, "completed")
	_test_bad_saves()


func _living():
	var co17 = _test_time_and_weather()
	if co17 is GDScriptFunctionState:
		co17 = yield(co17, "completed")
	var co18 = _test_animals()
	if co18 is GDScriptFunctionState:
		co18 = yield(co18, "completed")
	var co19 = _test_public_life()
	if co19 is GDScriptFunctionState:
		co19 = yield(co19, "completed")
	var co20 = _test_scenery()
	if co20 is GDScriptFunctionState:
		co20 = yield(co20, "completed")


func check(condition: bool, label: String):
	checks += 1
	if not condition:
		failures += 1
	print(("ok    " if condition else "FAIL  ") + label)


func _open_world():
	var node = TestCountry.create()
	add_child(node)
	# A console opens a country in steps.
	while not node._built or get_tree().paused:
		yield(get_tree(), "idle_frame")
	var co21 = _frames(6)
	if co21 is GDScriptFunctionState:
		co21 = yield(co21, "completed")
	return node


func _frames(count: int):
	for i in count:
		yield(get_tree(), "physics_frame")


## Stops time and weather, so a test sees the same world every run.
func _hold(hour: float, weather: String, day: int = 1):
	world.life.clock.running = false
	world.life.clock.set_time(day, hour)
	world.life.weather.automatic = false
	world.life.weather.set_kind(weather, true)
	world.life.refresh()


func _wipe():
	U.remove("user://" + SaveManager.root + "/settings.json")
	for i in 4:
		for suffix in ["", ".bak", ".tmp"]:
			U.remove("user://" + SaveManager.root + "/%s/slot_%d.json%s" % [id, i, suffix])
	U.remove("user://" + SaveManager.root + "/%s/last_slot" % id)


func _state(item: String, x: float, z: float, turn: float = 0.0):
	return WorldObjects.make_state(item, world.objects.snap(item, Vector3(x, 0, z), turn, false), turn, 0)


func _test_content():
	var catalog = world.objects.catalog
	var fits = true
	for id in catalog.items:
		var model = catalog.model(id, 0)
		if model.mesh.get_surface_count() != 1:
			fits = false
		# A fixed landmark is never placed, so its court may be larger.
		for solid in ([] if id == world.landmarks.id() and world.landmarks.is_fixed() else model.solids):
			var size = catalog.footprint(id)
			if solid.size.x > size.x + 0.01 or solid.size.z > size.y + 0.01:
				print("      solid larger than footprint: ", id)
				fits = false
	check(fits, "every catalog model builds and its solids fit its footprint")
	var flat = true
	var x: float = -40.0
	while x <= 40.0:
		for z in range(-28, 29, 2):
			if abs(world.terrain.height_at(x, z)) > 0.001:
				flat = false
		x += 2.0
	check(flat, "build area is flat")


func _test_starter_is_valid():
	var o = world.objects
	starter_count = (JsonData.load_dict(world.config["starter"])["objects"]).size()
	check(o.objects.size() == starter_count, "starter village loads every object")
	o.characters = []
	var bad: int = 0
	for uid in o.objects:
		uid = int(uid)
		var state: Dictionary = (o.objects[uid]).state
		var why = o.problem_with(state, uid)
		var snapped_at = o.snap(state["item"], JsonData.to_vec3(state["position"]), state["rotation"], false)
		if why != "" or not snapped_at.is_equal_approx(JsonData.to_vec3(state["position"])):
			bad += 1
			print("      ", state, " ", why, " ", snapped_at)
	o.characters = [world.player]
	check(bad == 0, "starter village obeys the placement rules")


func _test_placement_rules():
	var o = world.objects
	o.load_from([])
	o.edit(0, _state(expected["big"], -1, -13))
	check(o.problem_with(_state(house, 5, -13)) != "", "overlapping building is rejected")
	check(o.problem_with(_state(house, 11, -12)) == "", "adjacent building is accepted")
	check(o.problem_with(_state(expected["big"], 79, 0)) != "", "outside the build area is rejected")
	o.edit(0, _state("sidewalk", 21, 9))
	check(o.problem_with(_state("bench", 21, 9)) == "", "furniture may stand on pavement")
	o.edit(0, _state("road", 25, 9))
	check(o.problem_with(_state("bench", 25, 9)) != "", "furniture may not stand on a road")
	check(o.problem_with(_state("bench", world.player.translation.x, world.player.translation.z)) != "",
			"cannot build on top of the player")
	check(o.snap(house, Vector3(0.3, 0, 0.2), 0, false) == Vector3(1, 0, 0), "grid snap, odd x even")
	check(o.snap(house, Vector3(0.3, 0, 0.2), 90, false) == Vector3(0, 0, 1), "grid snap follows rotation")


func _test_history():
	var o = world.objects
	o.load_from([])
	var uid = o.edit(0, _state("rock", 10, 10))
	var moved = _state("rock", 12, 10)
	o.edit(uid, moved)
	o.edit(uid, {})
	check(o.objects.empty(), "delete removes the object")
	o.undo()
	check(U.same(o.objects[uid].state, moved), "undo restores a deleted object")
	o.undo()
	check((o.objects[uid]).translation.x == 10.0, "undo restores the position")
	o.undo()
	check(o.objects.empty() and not o.can_undo(), "undo removes a placed object")
	o.redo()
	o.redo()
	check(U.same(o.objects[uid].state, moved), "redo reapplies edits")
	o.edit(0, _state("rock", 20, 10))
	check(not o.can_redo(), "a new edit clears redo")


func _test_build_controller():
	var b = world.builder
	world.objects.load_from([])
	world.set_building(true)
	GameInput.using_gamepad = true  # aim at the screen centre
	world.camera_rig.global_translation = Vector3(20, 0, 10)
	var co22 = _frames(40)
	if co22 is GDScriptFunctionState:
		co22 = yield(co22, "completed")
	b.choose_item(house)
	b.rotate_step()
	b.confirm()
	check(world.objects.objects.size() == 1, "confirm places the previewed item")
	b.confirm()
	check(world.objects.objects.size() == 1, "confirm refuses an occupied spot")
	b.cancel()
	var co23 = _frames(3)
	if co23 is GDScriptFunctionState:
		co23 = yield(co23, "completed")
	b.confirm()
	check(b.selected_uid != 0, "clicking an object selects it")
	check(b.selected_state().get("rotation") == 90.0, "placed with the chosen rotation")
	b.next_color()
	check(b.selected_state().get("color") == 1, "colour changes on the selection")
	var uid = b.selected_uid
	b.start_move()
	world.camera_rig.global_translation = Vector3(-20, 0, 10)
	var co24 = _frames(3)
	if co24 is GDScriptFunctionState:
		co24 = yield(co24, "completed")
	b.confirm()
	check(world.objects.objects.size() == 1 and (world.objects.objects[uid]).translation.x < -10.0,
			"move keeps the same object")
	b.duplicate_selected()
	world.camera_rig.global_translation = Vector3(20, 0, 10)
	var co25 = _frames(3)
	if co25 is GDScriptFunctionState:
		co25 = yield(co25, "completed")
	b.confirm()
	check(world.objects.objects.size() == 2, "duplicate places a copy")
	b.cancel()
	b._select(uid)
	b.start_move()
	b.undo()
	check(b.tool_now == BuildController.Tool.SELECT, "undo during a move leaves the move cleanly")
	b._select(uid)
	b.delete_selected()
	check(not world.objects.objects.has(uid) and b.selected_uid == 0, "delete clears the selection")
	world.set_building(false)
	GameInput.using_gamepad = false


func _test_landmark():
	var o = world.objects
	var marks = world.landmarks
	var name: String = expected["landmark"]
	var others: int = 0
	for country in Countries.all():
		var mark = JsonData.load_dict(country["config"])["landmark_id"]
		others += int(mark != name and o.catalog.items.has(mark))
	check(o.catalog.items.has(name) and others == 0 and o.catalog.in_category("landmark").size() == 1,
			"the menu offers the landmark of this country and no other")
	if marks.is_fixed():
		var co26 = _test_fixed_landmark()
		if co26 is GDScriptFunctionState:
			co26 = yield(co26, "completed")
		return
	o.load_from(JsonData.load_dict(world.config["starter"])["objects"])
	marks.restore(null)
	var room: int = 0
	for x in range(-78, 79, 2):
		for z in range(-82, 29, 2):
			room += int(o.problem_with(_state(name, x, z)) == "")
	check(room > 0, "the first town leaves room for the landmark (%d spots)" % room)
	o.load_from([])
	check(not marks.is_placed() and marks.can_place(), "it starts out as not placed")
	var home = o.snap(name, Vector3(28, 0, -14), 0.0, false)
	var away = o.snap(name, Vector3(-20, 0, 14), 0.0, false)
	var at = _state(name, home.x, home.z)
	var uid = o.edit(0, at)
	check(uid != 0 and marks.is_placed() and marks.uid == uid, "it can be placed once")
	var second = _state(name, away.x, away.z)
	check(o.problem_with(second) != "" and o.edit(0, second) == 0, "a second one is refused")
	var b = world.builder
	b.set_active(true)
	b.choose_item(name)
	check(b.tool_now == BuildController.Tool.SELECT, "the menu cannot start another")
	b._select(uid)
	b.duplicate_selected()
	b.delete_selected()
	b.next_color()
	check(b.tool_now == BuildController.Tool.SELECT and o.objects.size() == 1 and marks.is_placed(), "no copying, no deleting")
	b.set_active(false)
	check(o.problem_with(second, uid) == "" and o.edit(uid, second) == uid, "it may be moved")
	check(JsonData.to_vec3(marks.record["position"]) == away, "the record follows the move")
	o.undo()
	o.undo()
	check(not marks.is_placed() and o.problem_with(at) == "", "undoing the placement frees the record")
	o.redo()
	check(marks.is_placed() and o.edit(0, second) == 0, "redo brings it back, still unique")
	check(o.to_save().empty(), "it is saved in its own record only")
	var saved = marks.to_save()
	o.load_from([at, second, _state("rock", 10, 10)])
	check(o.objects.size() == 1 and not marks.is_placed(), "copies written into a save file are ignored")
	for bad in [5, {}, {"id": "eiffel", "placed": true, "position": [0, 0, 0]}, {"id": name, "placed": true, "position": ["a"]},
			{"id": name, "placed": true, "position": [500, 0, 0], "rotation": 0}, {"id": name, "placed": "ya"}]:
		marks.restore(bad)
	check(not marks.is_placed(), "an invalid record does not bring it back")
	check(marks.restore(saved) == "" and U.same(marks.record, saved), "a valid record does")
	var co27 = _frames(3)
	if co27 is GDScriptFunctionState:
		co27 = yield(co27, "completed")
	o.load_from([])


func _test_fixed_landmark():
	var o = world.objects
	var marks = world.landmarks
	var name = marks.id()
	check(marks.is_placed() and not marks.can_place(), "it stands on its own ground from the start")
	var before = marks.to_save()
	check(o.problem_with(_state(name, 0, 14)) != "" and o.edit(0, _state(name, 0, 14)) == 0, "it cannot be placed like a building")
	world.builder.set_active(true)
	world.builder.choose_item(name)
	check(world.builder.tool_now == BuildController.Tool.SELECT, "the menu does not offer to")
	world.builder.set_active(false)
	marks.restore({"id": name, "placed": false, "position": [0, 0, 0]})
	check(U.same(marks.to_save(), before), "no save can move or remove it")
	var middle = JsonData.to_vec3(marks.record["position"])
	check(not o.build_area.has_point(Vector2(middle.x, middle.z)), "it is outside the building area")
	# From the edge of the town straight towards it.
	var west = middle.x < o.build_area.position.x
	var p = world.player
	p.teleport(Vector3(-77, 0.3, middle.z) if west else Vector3(0, 0.3, 30))
	var way = "move_left" if west else "move_back"
	Input.action_press(way)
	var nearest = INF
	var highest: float = 0.0
	for i in 900:
		yield(get_tree(), "physics_frame")
		if i % 40 == 0:
			p.jump()
		nearest = min(nearest, Vector2(p.translation.x - middle.x, p.translation.z - middle.z).length())
		highest = max(highest, p.translation.y)
	Input.action_release(way)
	print("      came to ", p.translation, ", nearest ", nearest)
	check(nearest < 30.0, "a visitor can walk from the town to it")
	# The Great Wall has stairs and is there to be walked on.
	check(name == "great_wall" or nearest > 4.0 and highest < middle.y + 5.0, "nobody touches or climbs it (%.1f m, up to %.1f m)" % [nearest, highest])
	if marks.definition.has("quiet_zone"):
		if not marks.is_quiet_at(p.translation):
			var zone = marks.definition["quiet_zone"]
			p.teleport(Vector3(zone[0] + zone[2] - 1.5, middle.y + 4.0, middle.z))
			yield(get_tree().create_timer(1.0), "timeout")
		check(marks.is_quiet_at(p.translation), "the court is reached")
		check(world.life.quiet and world.controller.quiet and world.life.events.quiet, "music, emotes and fireworks rest there")
	p.teleport(Vector3(0, 0.3, 9))
	var co28 = _frames(5)
	if co28 is GDScriptFunctionState:
		co28 = yield(co28, "completed")
	check(not world.life.quiet, "and return in the town")


func _test_player():
	var p = world.player
	world.objects.load_from([])
	p.teleport(Vector3(0, 0.3, 9))
	var co29 = _frames(40)
	if co29 is GDScriptFunctionState:
		co29 = yield(co29, "completed")
	check(p.is_on_floor() and abs(p.translation.y) < 0.1, "player rests on the ground")
	Input.action_press("move_right")
	var co30 = _frames(60)
	if co30 is GDScriptFunctionState:
		co30 = yield(co30, "completed")
	Input.action_release("move_right")
	if p.translation.x <= 3.0:
		for brain in world.npcs.brains:
			print("      player %s, %s at %s" % [p.translation, brain.profile["name"], brain.character.translation])
	check(p.translation.x > 3.0, "player walks")
	var wayan = world.npcs.brains[4]
	p.teleport(Vector3(0, 0.1, 9))
	wayan.character.teleport(Vector3(1.5, 0.1, 9))
	wayan.start("pose", [{"act": "", "seconds": 9.0}])
	Input.action_press("move_right")
	var co31 = _frames(90)
	if co31 is GDScriptFunctionState:
		co31 = yield(co31, "completed")
	Input.action_release("move_right")
	check(p.translation.x > 4.0, "a standing resident makes way for the player (x=%.1f)" % p.translation.x)
	p.jump()
	var co32 = _frames(12)
	if co32 is GDScriptFunctionState:
		co32 = yield(co32, "completed")
	check(p.translation.y > 0.8, "player jumps")
	var co33 = _frames(60)
	if co33 is GDScriptFunctionState:
		co33 = yield(co33, "completed")
	p.teleport(Vector3(0, 1, 75) if world.config.get("sea", true) else Vector3(-64, 1, 6))
	var co34 = _frames(150)
	if co34 is GDScriptFunctionState:
		co34 = yield(co34, "completed")
	check(p.translation.y > -2.5 and p.translation.y < 0.5, "player floats in the water (y=%.2f)" % p.translation.y)
	var co35b = _test_browsing()
	if co35b is GDScriptFunctionState:
		co35b = yield(co35b, "completed")
	var co35 = _test_flag_stays_upright()
	if co35 is GDScriptFunctionState:
		co35 = yield(co35, "completed")
	p.teleport(Vector3(0, 0.3, 9))
	var co36 = _frames(20)
	if co36 is GDScriptFunctionState:
		co36 = yield(co36, "completed")
	world.objects.edit(0, _state(house, 0, 9))
	var co37 = world._free_player()
	if co37 is GDScriptFunctionState:
		co37 = yield(co37, "completed")
	var co38 = _frames(3)
	if co38 is GDScriptFunctionState:
		co38 = yield(co38, "completed")
	check(not world._is_blocked(p.translation), "player is freed from inside a building")


## The buttons that leaf through the building panel.
func _test_browsing():
	var h = world.hud
	world.set_building(true)
	yield(get_tree(), "idle_frame")
	var ids = []
	for category in world.objects_catalog().categories:
		ids.append(category["id"])
	h._show_category(ids[0])
	var seen = []
	for action in ["build_next_category", "build_next_category", "build_prev_category", "build_next_item", "build_next_category"]:
		Input.action_press(action)
		for i in 3:
			yield(get_tree(), "idle_frame")
		Input.action_release(action)
		for i in 2:
			yield(get_tree(), "idle_frame")
		seen.append(h._category)
	var item = world.builder.item_id
	check(seen == [ids[1], ids[2], ids[1], ids[1], ids[2]], "buttons leaf through the categories %s" % str(seen))
	check(item != "" and world.objects_catalog().items[item]["category"] == ids[2], "and the thing in hand changes with them (%s)" % item)
	h._show_category(ids[0])
	world.set_building(false)


## Where a country does not roll, no movement or emote may tilt the flag.
func _test_flag_stays_upright():
	var p = world.player
	p.teleport(Vector3(0, 0.3, 9))
	Input.action_press("move_right")
	Input.action_press("roll")
	var tilt: float = 0.0
	var from = p.translation.x
	for i in 60:
		yield(get_tree(), "physics_frame")
		tilt = max(tilt, p.visual._spin.global_transform.basis.y.angle_to(Vector3.UP))
	Input.action_release("roll")
	Input.action_release("move_right")
	var gone = p.translation.x - from
	# The button alone rolls while held; a tap keeps rolling on until the next tap.
	var kept = []
	for hold in [40, 6, 6]:
		p.teleport(Vector3(0, 0.3, 9))
		var at = p.translation
		Input.action_press("roll")
		for i in hold:
			yield(get_tree(), "physics_frame")
		kept.append(Vector2(p.translation.x - at.x, p.translation.z - at.z).length())
		Input.action_release("roll")
		for i in 3:
			yield(get_tree(), "physics_frame")
		kept.append(world.controller.rolling)
	if world.config.get("rolls", true):
		check(kept[0] > 2.0 and not kept[1] and kept[3] and not kept[5], "the roll button works alone, held or tapped %s" % str(kept))
	else:
		check(kept[0] < 0.2 and not kept[3], "the roll button leaves this one upright")
	if world.config.get("rolls", true):
		check(tilt > 1.0 and gone > 6.0, "the player rolls")
		return
	for emote in PlayerController.EMOTES:
		p.visual.play_emote(emote)
		for i in 50:
			yield(get_tree(), "physics_frame")
			tilt = max(tilt, p.visual._spin.global_transform.basis.y.angle_to(Vector3.UP))
	check(tilt < 0.001 and gone < 6.0, "the flag stays upright: no rolling, no tilting (%.3f)" % tilt)
	for i in 120:
		yield(get_tree(), "physics_frame")
		for brain in world.npcs.brains:
			tilt = max(tilt, brain.character.visual._spin.global_transform.basis.y.angle_to(Vector3.UP))
	check(tilt < 0.001, "the same goes for residents")


func _test_residents():
	world.objects.load_from(JsonData.load_dict(world.config["starter"])["objects"])
	var npcs = world.npcs
	npcs.load_from(null)
	world.player.teleport(Vector3(30, 0.1, 20))
	check(npcs.brains.size() >= 2 and npcs.brains.size() <= 11, "eight residents and three helpers at most")

	# Two and a half simulated minutes of village life.
	seed(7)
	var seen = {}
	var inside: int = 0
	var outside: int = 0
	var travelled = {}
	var last = {}
	var idle: int = 0
	var wanted = ["wander", "rest", "chat", "shop", "visit", "nap", "play", "admire", "wait", "feed", "sport"]
	var frames: int = 0
	# What residents choose is left to chance, so a rare choice gets more time.
	while frames < 9000 or (frames < 22000 and not seen.has_all(wanted)):
		var i = frames
		frames += 1
		yield(get_tree(), "physics_frame")
		for brain in npcs.brains:
			var at = brain.character.global_translation
			seen[brain.activity] = int(seen.get(brain.activity, 0)) + 1
			travelled[brain] = float(travelled.get(brain, 0.0)) + at.distance_to(last.get(brain, at))
			last[brain] = at
			if i % 30 == 0:
				inside += int(world._is_blocked(at))
				outside += int(not world.objects.build_area.grow(1.0).has_point(Vector2(at.x, at.z)))
	idle = seen.get("", 0)
	print("      activity frames: ", seen)
	check(seen.has_all(wanted), "every activity happens")
	check(idle < frames * npcs.brains.size() * 0.2, "residents are rarely without something to do")
	check(inside == 0, "residents never end up inside buildings (%d)" % inside)
	check(outside == 0, "residents stay in the village")
	check(travelled.values().min() > 20.0, "every resident moves around (least %.0f m)" % travelled.values().min())

	var budi = npcs.brains[0]
	# From the front of a starter building to its back.
	var wall = []
	for object in world.objects.objects.values():
		var item = world.objects.catalog.items[object.state["item"]]
		if not wall.empty() or item.get("layer") != "structure" or not (item["category"] in ["homes", "shops"]):
			continue
		var out = object.global_transform.basis.z * (item["footprint"][1] * 0.5 + 1.5)
		if npcs.nav.is_free(object.global_translation + out) and npcs.nav.is_free(object.global_translation - out):
			wall = npcs.nav.path(object.global_translation + out, object.global_translation - out)
	var clear = not wall.empty()
	for point in wall:
		clear = clear and npcs.nav.is_free(point)
	check(clear, "a route leads around a building")

	world.player.teleport(budi.character.global_translation + Vector3(1.5, 0.1, 0))
	check(npcs.greet_nearby() and npcs.nearby.activity == "talk", "the player can greet a resident")
	var co39 = _frames(3)
	if co39 is GDScriptFunctionState:
		co39 = yield(co39, "completed")
	world.player.visual.play_emote("dance")
	check(budi.activity == "copy" and budi.character.visual.emote == "dance", "residents join a dance")
	world.player.visual.play_emote("sad")
	check(budi.activity == "comfort", "residents comfort a sad player")
	world.player.teleport(Vector3(30, 0.1, 20))
	check(not npcs.greet_nearby(), "nobody to greet when alone")

	budi.character.teleport(Vector3(20, 0.1, 20))
	world.objects.edit(0, _state(house, 20, 20))
	var co40 = _frames(5)
	if co40 is GDScriptFunctionState:
		co40 = yield(co40, "completed")
	check(not world._is_blocked(budi.character.global_translation), "a resident steps out of a new building")

	var host = npcs.brains[1]
	budi.start("chat", [{"act": "", "seconds": 9.0}])
	npcs._pair(budi, host)
	host.start("talk", [{"act": "", "seconds": 1.0}])
	check(budi.partner == null and budi.activity == "", "interrupting a chat releases both sides")

	world.objects.load_from([])
	var co41 = _frames(600)
	if co41 is GDScriptFunctionState:
		co41 = yield(co41, "completed")
	check(true, "residents cope with an empty world")

	var started = Time.get_ticks_usec()
	world.objects.load_from(JsonData.load_dict(world.config["starter"])["objects"])
	started = Time.get_ticks_usec()
	npcs._refresh_nav()
	print("      nav rebuild: %.2f ms" % ((Time.get_ticks_usec() - started) / 1000.0))


func npcs_and_animals():
	return U.map(world.npcs.brains, Cb.new(self, "_fn_test_runner0", [])) + world.life.animals.animals


func _test_traffic():
	var o = world.objects
	var traffic = world.traffic
	o.load_from(JsonData.load_dict(world.config["starter"])["objects"])
	world.player.teleport(Vector3(30, 0.1, 15))
	var co42 = _frames(5)
	if co42 is GDScriptFunctionState:
		co42 = yield(co42, "completed")
	check(traffic.vehicles.size() + traffic.trains.size() <= 8 and traffic.vehicles.size() >= 3,
			"active vehicles are within the PRD target (%d + %d)" % [traffic.vehicles.size(), traffic.trains.size()])
	var kinds = {}
	for vehicle in traffic.vehicles:
		kinds[vehicle.type["id"]] = true
	var known = true
	for kind in kinds:
		known = known and kind in expected["vehicles"]
	check(kinds.size() >= 3 and known, "local vehicles are on the road %s" % [kinds.keys()])
	_vehicles_before = traffic.vehicles.size()
	var served = U.map(traffic.trains, Cb.new(self, "_fn_test_runner1", []))
	check(not served.empty() and U.all(traffic.trains, Cb.new(self, "_fn_test_runner2", [])),
			"trains serve the stations %s" % [served])
	check(traffic.roads.signals.size() >= 8, "junctions get traffic lights (%d)" % traffic.roads.signals.size())
	check(traffic.roads.stops.size() >= 2, "bus stops are linked to a lane (%d)" % traffic.roads.stops.size())

	# Vehicles wait for the player for as long as needed.
	var vehicle = traffic.vehicles[0]
	var ahead = vehicle.point_ahead(vehicle.length * 0.5 + 4.0)
	world.player.teleport(ahead)
	var drift = {}
	for i in 600:
		yield(get_tree(), "physics_frame")
		for body in npcs_and_animals():
			if body.global_translation.distance_to(world.player.global_translation) < 2.0:
				drift[body.name] = world.player.global_translation.distance_to(ahead)
	if world.player.global_translation.distance_to(ahead) >= 0.6:
		print("      beside the player: ", drift)
	check(vehicle.speed < 0.05 or vehicle.global_translation.distance_to(world.player.global_translation) > vehicle.length * 0.5 + 0.4,
			"vehicles stop for the player")
	check(world.player.global_translation.distance_to(ahead) < 0.6, "and do not push them away (%.2f m)" % world.player.global_translation.distance_to(ahead))
	if world.player.global_translation.distance_to(ahead) >= 0.6:
		for v in traffic.vehicles:
			print("      %s at %s, player %s, was %s" % [v.type["id"], v.global_translation, world.player.global_translation, ahead])
		for brain in world.npcs.brains:
			print("      %s %s at %s" % [brain.profile["name"], brain.activity, brain.character.global_translation])
	world.player.teleport(Vector3(30, 0.1, 15))

	# Every tile disappears under moving traffic, one by one, and comes back.
	var road_uids = []
	for uid in o.objects:
		uid = int(uid)
		if o.catalog.items[(o.objects[uid]).state["item"]].has("tile"):
			road_uids.append(uid)
	for uid in road_uids:
		uid = int(uid)
		o.edit(uid, {})
		var co43 = _frames(4)
		if co43 is GDScriptFunctionState:
			co43 = yield(co43, "completed")
	check(traffic.vehicles.empty(), "no road, no vehicles")
	for uid in road_uids:
		uid = int(uid)
		o.undo()
		var co44 = _frames(2)
		if co44 is GDScriptFunctionState:
			co44 = yield(co44, "completed")
	check(traffic.vehicles.size() >= 3, "traffic returns with the road (%d, was %d)" % [traffic.vehicles.size(), _vehicles_before])
	check(o.snap("avenue", Vector3(1.4, 0, 3.7), 0, false) == Vector3(0, 0, 2), "avenue tiles use their own grid")


func _test_guideways():
	var o = world.objects
	var characters = o.characters
	o.characters = []
	o.load_from([])
	o.edit(0, _state("avenue", 0, 2))
	check(o.problem_with(_state("guideway", 1, 2)) != "", "a pillar may not stand on a road")
	check(o.problem_with(_state("guideway_span", 1, 2)) == "", "a span may cross a road")
	o.load_from([])
	for z in range(-10, 14, 4):
		o.edit(0, _state("guideway_span" if z == 2 else "guideway", 1, z))
	o.edit(0, _state("raised_station", 4, 0, 270))
	check(RailNetwork.find_lines(o).size() == 1 and RailNetwork.find_lines(o)[0]["calls"].size() == 1, "a span joins the track on both sides")
	var co45 = _frames(5)
	if co45 is GDScriptFunctionState:
		co45 = yield(co45, "completed")
	check(world.traffic.trains.size() == 1 and abs(world.traffic.trains[0].position_now().y - 3.5) < 0.5, "the train runs on the raised deck")
	check(world.npcs.nav.is_free(Vector3(0.5, 0, 2.5)) and not world.npcs.nav.is_free(Vector3(1.5, 0, 6.5)), "residents pass under the deck but not through pillars")
	world.player.teleport(Vector3(1, 0.1, 2))
	var co46 = _frames(400)
	if co46 is GDScriptFunctionState:
		co46 = yield(co46, "completed")
	check(world.player.translation.y < 0.2 and world.traffic.trains[0].visited.size() > 0, "a train passes over the player")
	o.characters = characters


func _starter():
	world.objects.load_from(JsonData.load_dict(world.config["starter"])["objects"])
	world.npcs.load_from(null)
	world.life.load_from({})
	world.player.teleport(Vector3(30, 0.1, 15))


func _count(activity: String):
	return U.filter(world.npcs.brains, Cb.new(self, "_fn_test_runner3", [activity])).size()


func _test_time_and_weather():
	_starter()
	var clock = world.life.clock
	clock.set_time(1, 23.9)
	clock.running = true
	var co47 = _frames(240)
	if co47 is GDScriptFunctionState:
		co47 = yield(co47, "completed")
	check(clock.day == 2 and clock.hour < 1.0, "midnight starts the next day")
	clock.running = false
	var held = clock.hour
	var co48 = _frames(60)
	if co48 is GDScriptFunctionState:
		co48 = yield(co48, "completed")
	check(clock.hour == held, "time can be paused")
	clock.set_time(3, 20.0)
	clock.skip_to("morning")
	check(clock.day == 4 and clock.period() == "morning", "skipping to a past period moves to tomorrow")
	_hold(12.0, "sunny")
	check(world.daylight.night == 0.0 and world.daylight._sun.light_energy > 0.5, "noon is bright and lamps are off")
	_hold(22.0, "sunny")
	check(world.daylight.night == 1.0 and world.daylight._sun.light_energy < 0.5, "night is dark and lamps are on")
	var steady = true
	for i in 240:
		world.daylight.apply(i * 0.1, null)
		steady = steady and world.daylight._sun.rotation_degrees.x < -10.0 and U.finite(world.daylight._sun.light_energy)
	check(steady, "light always comes from above")
	check(world.life._lights.mesh.surface_get_array_len(0) >= 40, "lamps and houses light the ground")

	_hold(12.0, "sunny")
	var co49 = _frames(400)
	if co49 is GDScriptFunctionState:
		co49 = yield(co49, "completed")
	seed(2)
	_hold(12.0, "rain")
	var co50 = _frames(30)
	if co50 is GDScriptFunctionState:
		co50 = yield(co50, "completed")
	check(_count("shelter") >= 3, "residents look for shelter when it rains (%d)" % _count("shelter"))
	check(world.npcs.brains[0]._outfit.find("payung") >= 0, "and open an umbrella")
	_hold(12.0, "sunny")
	var co51 = _frames(5)
	if co51 is GDScriptFunctionState:
		co51 = yield(co51, "completed")
	check(_count("shelter") == 0 and not world.npcs.brains[0]._outfit.find("payung") >= 0, "and carry on when it stops")
	seed(5)
	world.life.weather.automatic = true
	var kinds = {}
	for i in 60:
		world.life.weather._left = 0.0
		world.life.weather._process(0.1)
		kinds[world.life.weather.kind] = true
	check(kinds.size() == world.life.weather.kinds().size(), "every kind of weather comes up")
	_hold(12.0, "sunny")


func _test_animals():
	_starter()
	_hold(11.0, "sunny")
	var herd = world.life.animals
	check(herd.animals.size() >= 1 and herd.animals.size() <= 6, "animal count is within the budget (%d)" % herd.animals.size())
	var seen = {}
	var travelled = {}
	var last = {}
	var bad: int = 0
	seed(3)
	for i in 6000:
		yield(get_tree(), "physics_frame")
		for animal in herd.animals:
			var at = animal.global_translation
			seen[animal.state] = true
			travelled[animal] = float(travelled.get(animal, 0.0)) + at.distance_to(last.get(animal, at))
			last[animal] = at
			if i % 20 == 0 and (not world.npcs.nav.is_free(at) or world.npcs.nav.is_road(at)):
				bad += 1
	print("      animal states: ", seen.keys())
	# Naps by day are left to chance; sleep is checked at night, below.
	check(seen.has_all(["walk", "eat", "idle"]), "animals walk, eat and pause")
	check(travelled.values().min() > 3.0, "every animal moves around (least %.0f m)" % travelled.values().min())
	check(bad == 0, "animals stay on open ground, off the roads (%d)" % bad)
	var cat = herd.animals[1]
	for brain in world.npcs.brains:
		brain.interrupt()
		brain.character.teleport(Vector3(-30 + world.npcs.brains.find(brain) * 2, 0.1, 10))
	world.player.teleport(cat.global_translation + Vector3(1.2, 0.1, 0))
	world.controller._unhandled_input(_press("interact"))
	check(cat.state == "petted", "the player can stroke an animal")
	world.player.teleport(Vector3(30, 0.1, 15))
	var cow = herd.animals[0]
	world.objects.edit(0, _state("rock", cow.global_translation.x, cow.global_translation.z))
	var co52 = _frames(4)
	if co52 is GDScriptFunctionState:
		co52 = yield(co52, "completed")
	check(herd.is_open(cow.global_translation, cow.type), "an animal steps aside for a new object")
	_hold(23.0, "sunny")
	var co53 = _frames(1500)
	if co53 is GDScriptFunctionState:
		co53 = yield(co53, "completed")
	check(U.all(herd.animals, Cb.new(self, "_fn_test_runner4", [])), "animals sleep at night")
	check(_count("sleep") >= 3, "so do most residents (%d)" % _count("sleep"))
	world.objects.load_from([])
	var co54 = _frames(300)
	if co54 is GDScriptFunctionState:
		co54 = yield(co54, "completed")
	check(true, "animals cope with an empty world")


func _press(action: String):
	var event = InputEventAction.new()
	event.action = action
	event.pressed = true
	return event


## How many residents take part near the venue within half a minute.
func _visitors(activity: String, reach: float):
	var came = {}
	# Some live far from the square, so stragglers get twice the usual time.
	for i in 4800:
		if i > 2400 and came.size() >= 4:
			break
		yield(get_tree(), "physics_frame")
		for brain in world.npcs.brains:
			if brain.activity == activity and brain.character.global_translation.distance_to(world.life.events.venue.global_translation) < reach:
				came[brain] = true
	if came.size() < 4:
		for brain in world.npcs.brains:
			print("      %s %s at %s" % [brain.profile["name"], brain.activity, brain.character.global_translation])
	return came.size()


func _test_public_life():
	_starter()
	var events = world.life.events
	events.today = [5, 20]
	_hold(7.0, "sunny")
	var co55 = _visitors("market", 9.0)
	if co55 is GDScriptFunctionState:
		co55 = yield(co55, "completed")
	var came = co55
	check(events.current.get("id") == "market" and came >= 3, "residents visit the morning market (%d)" % came)
	_hold(16.0, "sunny")
	var co56 = _visitors("parade", 6.5)
	if co56 is GDScriptFunctionState:
		co56 = yield(co56, "completed")
	came = co56
	check(came >= 4, "residents parade around the square (%d)" % came)
	_hold(20.0, "sunny")
	var bangs = []
	events.connect("sound", self, "_fn_test_runner5", [bangs])
	var co57 = _visitors("festival", 9.0)
	if co57 is GDScriptFunctionState:
		co57 = yield(co57, "completed")
	came = co57
	events.disconnect("sound", self, "_fn_test_runner5")
	check(events.current.get("id") == "festival" and came >= 4, "the evening festival draws a crowd (%d)" % came)
	check(events.has_fireworks() and bangs.count("firework") >= 3, "with fireworks (%d)" % bangs.size())
	check(events._bunting.mesh != null, "and pennants between the lamps")
	_hold(20.0, "rain")
	var co58 = _frames(5)
	if co58 is GDScriptFunctionState:
		co58 = yield(co58, "completed")
	check(events.current.empty(), "rain ends an outdoor event")
	_hold(20.0, "sunny", 2)
	var co59 = _frames(5)
	if co59 is GDScriptFunctionState:
		co59 = yield(co59, "completed")
	check(events.current.get("id") != "festival", "there is no festival every single day")
	events.today = expected["season"][0]
	var co60 = _frames(5)
	if co60 is GDScriptFunctionState:
		co60 = yield(co60, "completed")
	check(events.current.get("id") == "festival" and events.season().get("name") == expected["season"][1], "except during a season")
	if Expect.new_year(id):
		events.today = [1, 1]
		check(events.season().get("name") == "Tahun Baru", "a season may span the new year")
	events.today = [5, 20]
	_hold(20.0, "sunny")
	var co61 = _frames(5)
	if co61 is GDScriptFunctionState:
		co61 = yield(co61, "completed")
	for uid in world.objects.objects.keys():
		uid = int(uid)
		if (world.objects.objects[uid]).state["item"] == expected["stage"]:
			world.objects.edit(uid, {})
	var co62 = _frames(5)
	if co62 is GDScriptFunctionState:
		co62 = yield(co62, "completed")
	check(events.current.empty() and events.venue == null, "removing the stage ends the festival")


func _test_scenery():
	_starter()
	_hold(12.0, "sunny")
	var sea = true
	var least = {}
	for i in 9000:
		yield(get_tree(), "physics_frame")
		if i % 30 == 0:
			for boat in world.life.scenery.boats:
				var at: Vector3 = (boat["body"]).global_translation
				sea = sea and world.terrain.height_at(at.x, at.z) < -1.2
				least[boat["type"]["id"]] = boat["calls"]
	check(sea, "boats stay on deep water")
	check(least.empty() or least.values().min() >= 1, "boats sail and call at their stops %s" % least)
	check(world.life.scenery.planes[0]["flights"] >= 1, "a plane passes over")
	var falls = true
	var river = world.terrain.water_points()
	for i in range(1, river.size()):
		falls = falls and river[i].y <= river[i - 1].y and world.terrain.height_at(river[i].x, river[i].z) < river[i].y
	# Not every country has a river or an oasis.
	if river.size() > 0:
		check(falls and river[-1].y < -0.6, "the river runs downhill" if river.size() > 1 else "the oasis holds water")
		var middle = river[river.size() / 2]
		world.player.teleport(Vector3(middle.x, middle.y + 1.5, middle.z))
		var co63 = _frames(60)
		if co63 is GDScriptFunctionState:
			co63 = yield(co63, "completed")
		print("      ear %s, player %s, levels %s" % [world.camera_rig.global_translation, world.player.global_translation, world.life.sounds.levels])
		check(world.life.sounds.levels["river"] > 0.2, "water can be heard up close")
	world.set_volume(0.35)
	check(is_equal_approx(world.volume(), 0.35), "the volume setting is kept")
	world.set_volume(0.7)


func _test_save_round_trip():
	world.objects.load_from([])
	world.objects.edit(0, _state(expected["big"], -1, -13))
	world.objects.edit(0, _state("bench", 10, 10, 45))
	if not world.landmarks.is_fixed():
		world.objects.edit(0, _state(expected["landmark"], 28, -14, 90.0))
	var landmark = JSON.print(world.landmarks.to_save())
	world.player.teleport(Vector3(-6, 0.1, 14))
	var before = JSON.print(world.objects.to_save())
	world.npcs.brains[0].character.teleport(Vector3(-20, 0.1, 20))
	_hold(21.5, "fog", 6)
	world.life.animals.animals[0].global_translation = Vector3(12, 0, 20)
	check(world.save(), "save succeeds")
	world.queue_free()
	var co64 = _frames(3)
	if co64 is GDScriptFunctionState:
		co64 = yield(co64, "completed")
	var co65 = _open_world()
	if co65 is GDScriptFunctionState:
		co65 = yield(co65, "completed")
	world = co65
	check(JSON.print(world.objects.to_save()) == before, "objects survive a reload")
	check(world.landmarks.is_placed() and JSON.print(world.landmarks.to_save()) == landmark, "the landmark survives a reload")
	check(world.objects.is_landmark(expected["landmark"]) and world.objects.problem_with(_state(expected["landmark"], -20, 14)) != "", "and stays unique after it")
	check(world.player.translation.distance_to(Vector3(-6, 0, 14)) < 0.5, "player position survives a reload")
	check(world.npcs.brains[0].character.translation.distance_to(Vector3(-20, 0, 20)) < 1.5, "resident position survives a reload")
	var clock = world.life.clock
	check(clock.day == 6 and abs(clock.hour - 21.5) < 0.2, "day and time survive a reload (%d, %.2f)" % [clock.day, clock.hour])
	check(world.life.weather.kind == "fog" and not world.life.weather.automatic, "weather survives a reload")
	check(world.life.animals.animals[0].global_translation.distance_to(Vector3(12, 0, 20)) < 1.5, "animals survive a reload")
	var old = SaveManager.load_world(id, 1)
	for key in ["time", "weather", "animals"]:
		check(old.has(key), "the save has %s" % key)
		old.erase(key)
	world.life.load_from(old)
	check(clock.day == 1 and world.life.weather.automatic, "a save from before 0.5 still loads")
	for odd in [5, "x", [], {"hour": "a", "kind": 3, "cow": 7}]:
		world.life.load_from({"time": odd, "weather": odd, "animals": odd})
	check(U.finite(clock.hour), "malformed time, weather and animals are ignored")
	check(SaveManager.load_world(id, 1).get("landmark", {}).get("id") == expected["landmark"], "save carries the landmark record")
	world.open_slot(2)
	check(world.objects.objects.size() == starter_count, "an empty slot starts a new village")
	world.open_slot(1)
	check(JSON.print(world.objects.to_save()) == before, "slots are independent")


func _test_bad_saves():
	var storage = SaveManager.storage
	var path = SaveManager.root + "/%s/slot_1.json" % id
	world.save()
	storage.write(path, "{ broken")
	check(not SaveManager.load_world(id, 1).empty(), "a corrupt save falls back to its backup")
	var newer = JSON.print({"version": 99, "country_id": id, "objects": []})
	storage.write(SaveManager.root + "/%s/slot_3.json" % id, newer)
	world.open_slot(3)
	check(not world.save(), "a save from a newer version is not overwritten")
	check(U.same(storage.read(SaveManager.root + "/%s/slot_3.json" % id), newer), "the newer file is untouched")
	check(world.objects.load_from([{"item": "nope"}, 5, {"item": "rock", "position": ["a", 1, 2]}]) == 3,
			"malformed entries are skipped")


func _fn_test_runner0(brain):
	return brain.character


func _fn_test_runner1(train):
	return train._type["id"]


func _fn_test_runner2(train):
	return train.calls.size() >= 2


func _fn_test_runner3(brain, activity):
	return brain.activity == activity


func _fn_test_runner4(a):
	return a.state == "sleep"


func _fn_test_runner5(sound, _at, bangs):
	bangs.append(sound)
