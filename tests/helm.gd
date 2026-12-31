extends Node
## Driving the train from its cabin and steering the boats.
##   godot --no-window --fixed-fps 60 --path . res://tests/helm.tscn -- JP [shots]

var failures = 0
var checks = 0
var world
var shots = false
var p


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
		U.snap(get_viewport()).save_png("res://tests/output/helm_%s_%s.png" % [world.config["id"], what])


func _hold(action: String, on: bool, power = 1.0):
	if on:
		Input.action_press(action, power)
	else:
		Input.action_release(action)


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestHelm%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	shots = "shots" in OS.get_cmdline_args()
	seed(3)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	p = world.pastimes
	world.life.weather.automatic = false
	world.life.weather.set_kind("sunny", true)
	yield(_wait(10), "completed")
	yield(_train(), "completed")
	yield(_boat(), "completed")
	print("%s helm: %d checks, %d failed" % [world.config["id"], checks, failures])
	get_tree().quit(failures)


func _train():
	var train = world.traffic.trains[0]
	world.player.teleport(train.line["platforms"][0]["at"] + Vector3.UP * 0.1)
	yield(_wait(14), "completed")
	p.interact()
	var waited = 0
	while p.kind != "train" and waited < 60 * 120:
		waited += 1
		yield(get_tree(), "physics_frame")
	check(p.kind == "train", "the ball is on the train")
	check(p.toggle_inside() and train.driver and world.camera_rig.cab != null, "and takes the driver's seat")
	yield(_wait(60), "completed")
	check(train.speed < 0.05, "it stands until there is gas")
	var gates = world.traffic.crossings.values()
	var from = train.position_now()
	var fastest = 0.0
	var stops = {}
	var hit = 0
	var open = 0
	var behind = 0
	_hold("zoom_in", true)
	waited = 0
	while train.turns < 2 and waited < 60 * 100:
		waited += 1
		fastest = max(fastest, train.speed)
		if waited == 300:
			yield(_shot("train_cab"), "completed")
		var look = -world.camera_rig.camera.global_transform.basis.z
		if train.speed > 1.0 and look.dot(train.axis_at(train.along) * train.heading) < 0.8:
			behind += 1
		for gate in gates:
			var place = gate.global_transform.xform(Vector3(0, 0, 1))
			var gap = train.seconds_to(train.offset_of(place) if train.line.has("curve") else (place - train.line["origin"]).dot(train.line["axis"]))
			if gap <= 0.0 and train.speed > 0.5:
				open += int(gate.down <= 0.95)
		yield(get_tree(), "physics_frame")
		if train.is_ring() and waited > 60 * 60:
			break
	_hold("zoom_in", false)
	check(fastest > train.top_speed() * 0.8, "it runs up to %.1f m/s of %.1f" % [fastest, train.top_speed()])
	check(train.turns >= 2 or train.is_ring(), "it turns round at both ends (%d) in %d s" % [train.turns, waited / 60])
	check(behind < 90, "the driver looks ahead (%d)" % behind)
	check(open == 0, "the gates are down when it crosses a road (%d)" % open)
	yield(_wait(30), "completed")
	_hold("zoom_in", true)
	yield(_wait(200), "completed")
	_hold("zoom_in", false)
	_hold("zoom_out", true)
	var quick = train.speed
	yield(_wait(200), "completed")
	check(quick > 1.0 and train.speed < 0.05, "the brake works (%.1f, %.1f)" % [quick, train.speed])
	_hold("zoom_out", false)
	var lit = p.transit._lamps.visible
	Input.action_press("emote_greet")
	yield(_wait(1), "completed")
	Input.action_release("emote_greet")
	yield(_wait(2), "completed")
	check(p.transit._lamps.visible != lit, "the lamps can be switched")
	p.press()
	check(p.toggle_inside() and not train.driver and world.camera_rig.cab == null and world.player.visual.visible, "one can sit down as a passenger again")
	p.toggle_inside()
	p.interact()
	check(not train.driver, "getting off hands the train back")
	waited = 0
	while p.kind == "train" and waited < 60 * 90:
		waited += 1
		yield(get_tree(), "physics_frame")
	check(p.kind == "" and world.player.visual.visible and not world.player.simplified, "and one gets off at a station after %d s" % (waited / 60))
	check(world.camera_rig.cab == null, "with the own eyes")


func _boat():
	var i = 0
	for boat in world.life.scenery.boats:
		i += 1
		if i > 2:
			break
		var name_now = boat["type"]["id"]
		var pier = JsonData.to_vec3(boat["type"]["board"])
		world.player.teleport(pier + Vector3.UP * 0.1)
		yield(_wait(14), "completed")
		p.interact()
		var waited = 0
		while p.kind != "boat" and waited < 60 * 60:
			waited += 1
			yield(get_tree(), "physics_frame")
		check(p.kind == "boat", "%s: on board" % name_now)
		p.toggle_inside()
		check(boat["manual"], "%s: at the wheel" % name_now)
		var body = boat["body"]
		var way = 0.0
		var last = body.global_translation
		var from = last
		var far = 0.0
		var lowest = INF
		_hold("zoom_in", true)
		for frame in 60 * 40:
			# Along the shore, away from the land whenever it stands still.
			var stuck = abs(p.transit._speed) < 0.4 and frame > 60
			_hold("move_right", stuck or frame % 500 > 430)
			_hold("zoom_out", stuck and frame % 240 < 80)
			_hold("zoom_in", not (stuck and frame % 240 < 80))
			yield(get_tree(), "physics_frame")
			var at = body.global_translation
			way += at.distance_to(last)
			far = max(far, at.distance_to(from))
			last = at
			if frame % 10 == 0:
				lowest = min(lowest, world.config["water_level"] - world.terrain.height_at(at.x, at.z))
			if frame == 400:
				yield(_shot("boat%d" % i), "completed")
				p.toggle_inside()
				check(world.camera_rig.cab != null, "%s: it has a cabin" % name_now)
				yield(_shot("boat%d_cab" % i), "completed")
				p.toggle_inside()
				check(world.camera_rig.cab == null and world.player.visual.visible, "%s: and a deck" % name_now)
		for action in ["move_right", "zoom_in", "zoom_out"]:
			_hold(action, false)
		check(way > 40.0 and far > 8.0, "%s: it sails where it is steered (%.0f m, %.0f m away)" % [name_now, way, far])
		check(lowest > 0.3, "%s: never on land (%.1f)" % [name_now, lowest])
		p.interact()
		if p.kind == "boat":
			p.interact()
		yield(_wait(20), "completed")
		check(p.kind == "" and not boat["manual"] and world.player.global_translation.distance_to(pier) < 4.0, "%s: back at the pier" % name_now)
		yield(_wait(int(boat["type"]["dwell"] * 60.0) + 200), "completed")
		check(boat["along"] != float(boat["stops"][0]), "%s: the boat sails its round again" % name_now)
