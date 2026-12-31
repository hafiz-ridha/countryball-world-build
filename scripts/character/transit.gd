class_name Transit
extends Reference
## Being a passenger: trains from station to station, small boats along the
## beach, and the plane and the cruise ship to other countries. Nobody pays,
## nobody can miss anything, and one can always get off.

const RIDES = ["train", "boat"]
const KINDS = ["wait_train", "train", "wait_boat", "boat", "plane", "ship"]
const WORDS = {"train": "Naik kereta", "boat": "Naik perahu", "plane": "Naik pesawat ke negara lain", "ship": "Naik kapal pesiar ke negara lain"}
## Seconds of taking off or sailing out before the other country opens.
const LEAVE_SECONDS = 7.0
const REACH = 4.5
const BOAT_SPEED = 6.5
## Where a passenger sits, by model of boat.
const DECK = {"ferry": [0, 2.35, 0.4], "steamer": [0, 2.1, 0.4], "canoe": [0, 0.5, 0], "rowboat": [0, 0.5, -0.6], "sampan": [0, 0.5, -0.5], "jukung": [0, 0.45, -0.5],
		"longtail": [0, 0.5, -0.5], "gondola": [0, 0.55, -0.9], "motorboat": [0, 0.9, -0.5], "trajinera": [0, 0.75, -1.4]}

var world
var pastimes
var actor
## Whoever came along, or null.
var partner
## What could be boarded here: {"kind", "vehicle", "call"} or {}.
var offer = {}
var kind = ""

var _vehicle
var _call = 0
var _wants_off = false
var _time: float = 0.0
var _to = ""
var _off = Vector3.ZERO
var _view = []
## The player drives the train or steers the boat.
var driving = false
var inside = false
var _cab
var _lamps
var _speed: float = 0.0
var _yaw: float = 0.0
var _turns: int = 0
var _bumped: float = 0.0
var _wedged: float = 0.0
var _wedged_at = Vector3.ZERO


func setup(new_pastimes):
	pastimes = new_pastimes
	world = pastimes.world
	actor = pastimes.actor


## Looks for a way to travel from this place.
func look(at: Vector3):
	offer = {}
	for train in world.traffic.trains:
		var line: Dictionary = train.line
		for i in line["platforms"].size():
			var from: Vector3 = at - line["platforms"][i]["track"]
			var axis = line["platforms"][i].get("axis", line["axis"])
			if abs(from.dot(axis)) < 6.0 and abs(from.dot(axis.cross(Vector3.UP))) < 7.6:
				offer = {"kind": "train", "vehicle": train, "call": i}
				return
	for boat in world.life.scenery.boats:
		if boat["type"].has("board") and _flat(at, JsonData.to_vec3(boat["type"]["board"])) < REACH:
			offer = {"kind": "boat", "vehicle": boat}
			return
	if world.harbour != null and min(_flat(at, world.harbour.gangway()), _flat(at, world.harbour.door())) < REACH:
		offer = {"kind": "ship"}
		return
	for uid in world.objects.near(at, 4.0):
		var object = world.objects.objects[uid]
		if world.objects.catalog.items[object.state["item"]].get("airport", false):
			offer = {"kind": "plane"}
			return


func at_door(at: Vector3):
	return offer.get("kind", "") == "train" and _flat(at, offer["vehicle"].line["platforms"][offer["call"]]["at"]) < 2.6


static func _flat(a: Vector3, b: Vector3):
	return Vector2(a.x - b.x, a.z - b.z).length()


func prompt():
	return WORDS[offer["kind"]] if not offer.empty() else ""


## True when something began that keeps the player busy.
func start():
	var what: String = offer["kind"]
	if what in ["plane", "ship"]:
		world.hud.choose_country(what)
		return
	_vehicle = offer["vehicle"]
	_call = offer.get("call", 0)
	_wants_off = false
	_time = 0.0
	_off = actor.global_translation
	kind = "wait_" + what
	pastimes.kind = kind
	_take_along()
	if _is_here():
		_board()
	else:
		if what == "boat":
			world.life.scenery.call_boat(_vehicle)
		pastimes._say("Keretanya segera datang. Tunggu di sini, ya!" if what == "train" else "Perahunya segera kembali. Tunggu di sini, ya!")


## The country is chosen: the plane takes off, or the ship sails out.
func leave(by: String, id: String):
	pastimes.stop()
	kind = by
	pastimes.kind = by
	_to = id
	_time = 0.0
	_off = actor.global_translation
	_take_along()
	var sounds = world.life.sounds
	if by == "ship":
		sounds.play_at("ship", actor.global_translation, 1.0)
	elif not world.life.scenery.take_off():
		_time = LEAVE_SECONDS - 1.5
	for one in _all():
		one.visual.visible = by == "ship"
	if not pastimes.second:
		_view = [world.camera_rig.distance, world.camera_rig.pitch]
		world.camera_rig.distance = 21.0
		world.camera_rig.pitch = deg2rad(-22.0)
	pastimes._say("Selamat jalan! Sampai jumpa lagi!")


func step(delta: float):
	_time += delta
	match kind:
		"wait_train", "wait_boat":
			if not _is_there():
				pastimes.stop()
			elif _is_here():
				_board()
			else:
				for one in _all():
					one.visual.animate(max(delta, 0.0001), 0.0, false, true)
		"train", "boat":
			if not _is_there():
				pastimes.stop()
				return
			if driving and kind == "boat":
				_steer(delta)
				_sit(delta)
				return
			if driving:
				_drive(delta)
			_sit(delta)
			var here = _stop_here()
			if here != _call:
				_call = here
				if here >= 0:
					if kind == "train":
						pastimes._say(U.t("Tiba di %s") % U.t(_vehicle.line["platforms"][here]["name"]) if here < 90 else U.t("Ujung rel. Kereta berbalik arah."))
						world.life.sounds.play_at("ding", actor.global_translation, 0.5)
					if _wants_off and here < 90:
						pastimes.stop()
		"plane", "ship":
			_travel(delta)


func help():
	var b = GameInput.hint("{Use}") if GameInput.using_gamepad else GameInput.key_of("interact")
	var a = GameInput.hint("{Jump}") if GameInput.using_gamepad else "Spasi"
	match kind:
		"wait_train", "wait_boat":
			return U.t("Menunggu...   %s batal") % b
		"train", "boat":
			if driving:
				var pad = GameInput.using_gamepad
				if kind == "train":
					var off = _stop_here() >= 0 and _stop_here() < 90
					return GameInput.hint("{RT} gas   {LT} rem   {Jump} klakson   {Up} lampu   {Roll} jadi penumpang   ") + "%s %s" % [b, U.t("turun" if off else "turun di perhentian berikutnya")] if pad \
							else U.t("W: gas   S: rem   Spasi: klakson   H: lampu   Shift: jadi penumpang   ") + "%s: %s" % [b, U.t("turun" if off else "turun di perhentian berikutnya")]
				return GameInput.hint("{RT} maju   {LT} mundur   {LS} belok   {Jump} klakson   {Roll} kabin   {Use} pulang") if pad \
						else "W/S: maju, mundur   A/D: belok   Spasi: klakson   Shift: kabin   F: pulang"
			if _stop_here() >= 0 and _stop_here() < 90:
				return U.t("%s turun di sini") % b
			if _wants_off:
				return U.t("Turun di perhentian berikutnya.   %s turun sekarang") % b
			return U.t("%s peluit   %s kemudikan   %s turun di perhentian berikutnya") % [a, GameInput.hint("{Roll}") if GameInput.using_gamepad else "Shift", b]
	return ""


## The button to get off. False while the ride goes on to the next stop.
func let_off():
	if driving and kind == "boat":
		if _wants_off or _flat(_vehicle["body"].global_translation, JsonData.to_vec3(_vehicle["type"]["board"])) < 9.0:
			return true
		_wants_off = true
		pastimes._say("Dermaganya masih jauh. Tekan sekali lagi untuk langsung pulang.")
		return false
	if driving and not (_stop_here() >= 0 and _stop_here() < 90):
		take_wheel(false)
	if not kind in RIDES or _stop_here() >= 0 and _stop_here() < 90 or _wants_off:
		return true
	_wants_off = true
	pastimes._say("Baik, turun di perhentian berikutnya.")
	return false


func whistle():
	if kind in RIDES:
		world.life.sounds.play_at("horn" if kind == "train" else "ship" if _vehicle["type"]["model"] in ["ferry", "steamer"] else "bell", actor.global_translation, 0.6)


func stop():
	var out = _off
	if driving:
		take_wheel(false)
	if kind == "train" and _is_there():
		out = _vehicle.nearest_platform()["at"]
	elif kind == "boat":
		out = JsonData.to_vec3(_vehicle["type"]["board"])
	if kind == "boat":
		_vehicle["aboard"] = false
	if not _view.empty():
		world.camera_rig.distance = _view[0]
		world.camera_rig.pitch = _view[1]
		_view = []
	kind = ""
	var riders = _all()
	for i in riders.size():
		var one = riders[i]
		one.visual.visible = true
		pastimes._hold_one(one, false)
		var at = out + Vector3(i * 1.3, 0, 0)
		at.y = max(max(world.terrain.height_at(at.x, at.z), out.y), 0.0) + 0.1
		one.teleport(at, one.visual.rotation.y)
		world.free_from_walls(one)
	partner = null
	_vehicle = null


## The roll button: into the cabin of the train and back to the seats; behind
## the wheel of the boat, and then between the deck and the cabin.
func toggle_inside():
	if not kind in RIDES or not _is_there():
		return false
	if kind == "train":
		take_wheel(not driving)
	elif not driving:
		take_wheel(true)
	else:
		_look_inside(not inside)
	return true


func take_wheel(on: bool):
	if on == driving:
		return
	driving = on
	_wants_off = false
	var rig = world.camera_rig
	if kind == "train":
		if on:
			_vehicle.take_over()
			_turns = _vehicle.turns
			pastimes._say("Kamu masinisnya! Pelan-pelan saja.")
		elif is_instance_valid(_vehicle):
			_vehicle.hand_back()
		_look_inside(on)
		return
	var body = _vehicle["body"]
	_vehicle["manual"] = on
	if on:
		_speed = 0.0
		_yaw = body.global_transform.basis.get_euler().y
		pastimes._say("Kamu kaptennya! Ke mana kita berlayar?")
		if not pastimes.second:
			_view = [rig.distance, rig.pitch]
			rig.driving = true
			rig.distance = 12.0
			rig.pitch = deg2rad(-20.0)
	else:
		_look_inside(false)
		if not pastimes.second:
			rig.driving = false
		# Moored again, as if it had just come in.
		_vehicle["along"] = float(_vehicle["stops"][0])
		_vehicle["speed"] = 0.0
		_vehicle["wait"] = float(_vehicle["type"]["dwell"])


func _look_inside(on: bool):
	if on == inside or pastimes.second:
		return
	inside = on
	if on:
		_cab = world.camera_rig.make_cab("cabin_train" if kind == "train" else "cabin_boat")
		world.add_child(_cab)
		if kind == "train":
			_lamps = NightLights.headlights(0.0)
			_lamps.translation = Vector3(0, -1.95, -3.0)
			_lamps.scale *= 1.6
			_lamps.visible = world.daylight.night > 0.3
			_cab.add_child(_lamps)
		_place_cab()
	elif _cab != null:
		_cab.queue_free()
		_cab = null
		_lamps = null
	world.camera_rig.look_out_of(_cab)
	for one in _all():
		one.visual.visible = not on


func _place_cab():
	if _cab == null:
		return
	if kind == "train":
		_cab.global_transform = _vehicle.nose().translated(Vector3(0, 1.95, 0))
		world.camera_rig.show_speed(_vehicle.speed / _vehicle.top_speed(), _vehicle.gas)
	else:
		var size = JsonData.to_vec3(_vehicle["type"]["size"])
		_cab.global_transform = _vehicle["body"].global_transform * Transform(Basis.IDENTITY, Vector3(0, min(size.y, 3.0) * 0.5 + 0.9, -size.z * 0.5 - 0.1))
		world.camera_rig.show_speed(abs(_speed) / BOAT_SPEED, 0.5 + 0.4 * sin(_time * 0.9))


## Gas, brake and wheel: [forward, back, sideways].
func _hands():
	if pastimes.world.get_tree().paused or world.hud.overlay != null:
		return [0.0, 0.0, 0.0]
	var suffix = "_2" if pastimes.second else ""
	var stick = GameInput.move_vector(suffix)
	return [max(Input.get_action_strength("zoom_in" + suffix), max(-stick.y, 0.0) if abs(stick.y) > 0.35 else 0.0),
			max(Input.get_action_strength("zoom_out" + suffix), max(stick.y, 0.0) if abs(stick.y) > 0.5 else 0.0), stick.x]


func _drive(_delta: float):
	var hands = _hands()
	_vehicle.gas = hands[0]
	_vehicle.brake = hands[1]
	if _vehicle.turns != _turns:
		_turns = _vehicle.turns
		pastimes._say("Ujung rel. Kereta berbalik arah.")
	if _lamps != null and Input.is_action_just_pressed("emote_greet"):
		_lamps.visible = not _lamps.visible
		pastimes._say("Lampu menyala." if _lamps.visible else "Lampu mati.")
	_place_cab()


func _is_water(at: Vector3):
	var edge = world.terrain.half_size
	return abs(at.x) < edge.x + 30.0 and abs(at.z - world.terrain.MIDDLE) < edge.y + 30.0 and world.terrain.height_at(at.x, at.z) < float(world.config["water_level"]) - 0.4


func _steer(delta: float):
	var hands = _hands()
	var body = _vehicle["body"]
	var size = JsonData.to_vec3(_vehicle["type"]["size"])
	var wish = hands[0] * BOAT_SPEED - hands[1] * BOAT_SPEED * 0.4
	_speed = move_toward(_speed, wish, (2.4 if abs(wish) > abs(_speed) else 1.6) * delta)
	var turn = _yaw - hands[2] * delta * 0.9 * clamp(abs(_speed) / 2.0, 0.25, 1.0) * (-1.0 if _speed < -0.1 else 1.0)
	var at = body.global_translation
	at.y = float(world.config["water_level"])
	var goal = at + Vector3(0, 0, -1).rotated(Vector3.UP, turn) * _speed * delta
	_bumped -= delta
	if _is_free(goal, turn, size, body):
		at = goal
		_yaw = turn
	elif _is_free(goal, _yaw, size, body):
		at = goal
	elif _is_free(at, turn, size, body):
		_yaw = turn
		_bump()
	else:
		_bump()
	# Nobody stays wedged between a rock and the shore.
	if abs(wish) < 0.3 or at.distance_to(_wedged_at) > 1.2:
		_wedged = 0.0
		_wedged_at = at
	_wedged += delta
	if _wedged > 4.0:
		_wedged = 0.0
		var curve = _vehicle["curve"]
		var along = curve.get_closest_offset(at)
		at = curve.interpolate_baked(along, true)
		var on = curve.interpolate_baked(fposmod(along + 1.0, curve.get_baked_length()), true) - at
		at.y = float(world.config["water_level"])
		_yaw = atan2(-on.x, -on.z)
		_wedged_at = at
		pastimes._say("Ombak mendorong perahumu ke tengah. Ayo lanjut!")
	at.y += sin(_time * 1.1) * 0.07
	body.global_transform = Transform(Basis(Vector3.UP, _yaw) * Basis(Vector3.BACK, sin(_time * 0.9) * 0.025 - hands[2] * 0.05 * clamp(_speed / BOAT_SPEED, 0.0, 1.0)), at)
	if not pastimes.second and not inside:
		var rig = world.camera_rig
		if GameInput.look_vector() == Vector2.ZERO and abs(_speed) > 0.6:
			rig.yaw = lerp_angle(rig.yaw, _yaw, 1.0 - exp(-1.8 * delta))
	_place_cab()


## Water under bow, stern and both sides, and nothing solid in between.
func _is_free(at: Vector3, turn: float, size: Vector3, body):
	var ahead = Vector3(0, 0, -1).rotated(Vector3.UP, turn)
	var side = ahead.cross(Vector3.UP) * size.x * 0.5
	for point in [ahead * size.z * 0.5, -ahead * size.z * 0.5, side, -side]:
		if not _is_water(at + point):
			return false
	var space = world.get_world().direct_space_state
	var way = ahead * (size.z * 0.5 + 0.4)
	for shift in [Vector3.ZERO, side * 0.8, -side * 0.8]:
		if not space.intersect_ray(at + shift + Vector3.UP * 0.6 - way, at + shift + Vector3.UP * 0.6 + way, [body], 2 | 16).empty():
			return false
	return true


func _bump():
	if _bumped < 0.0 and abs(_speed) > 0.5:
		_bumped = 1.5
		world.life.sounds.play_at("bump", _vehicle["body"].global_translation, 0.3)
		pastimes._say("Di depan ada daratan. Putar kemudinya, ya.")
	_speed = move_toward(_speed, 0.0, 0.3)


func _all():
	return [actor, partner] if partner != null and is_instance_valid(partner) else [actor]


func _take_along():
	partner = null
	var other = world.player if pastimes.second else world.player2
	var theirs = world.pastimes if pastimes.second else world.pastimes2
	if other != null and theirs.kind == "" and not other.simplified and other.global_translation.distance_to(actor.global_translation) < 9.0:
		partner = other
	for one in _all():
		one.visual.stop_emote()
		pastimes._hold_one(one, true)


func _is_there():
	return typeof(_vehicle) == TYPE_DICTIONARY or is_instance_valid(_vehicle) and _vehicle in world.traffic.trains


## The number of the stop where the ride stands, 99 for the bare end of a
## track, or -1 on the way.
func _stop_here():
	if kind.ends_with("train"):
		return _vehicle.platform_here()
	return 0 if _vehicle["wait"] > 0.0 else -1


func _is_here():
	return _stop_here() == _call


func _board():
	kind = kind.substr(5)
	pastimes.kind = kind
	if kind == "train":
		_vehicle.hold(2.5)
	else:
		_vehicle["wait"] = 2.0
		_vehicle["aboard"] = true
	_call = _stop_here()
	world.life.sounds.play_at("ding", actor.global_translation, 0.5)
	pastimes._say("Selamat jalan!")
	world.note_activity(kind)
	_sit(0.0)


func _sit(delta: float):
	var riders = _all()
	for i in riders.size():
		var place: Transform
		if kind == "train":
			place = _vehicle.seat(i)
		else:
			var type: Dictionary = _vehicle["type"]
			var at = Vector3(0, 0.7, -0.9)
			if DECK.has(type["model"]):
				at = JsonData.to_vec3(DECK[type["model"]])
			elif not type["riders"].empty():
				at = Vector3(type["riders"][0][0] * 0.5, type["riders"][0][1] - 0.25, type["riders"][0][2] - 1.3)
			place = _vehicle["body"].global_transform * Transform(Basis.IDENTITY, at + Vector3(0, 0, i * -0.9))
		_put(riders[i], place, delta)


func _put(one, place: Transform, delta: float):
	one.global_translation = place.origin
	one.visual.rotation.y = place.basis.get_euler().y
	one.visual.animate(max(delta, 0.0001), 0.0, false, true)
	one.visual.scale *= Ride.SCALE


func _travel(delta: float):
	if kind == "ship":
		var harbour = world.harbour
		var out = min(_time, LEAVE_SECONDS + 2.0)
		harbour.ship.translation.z = harbour.berth(world.config["water_level"]).origin.z + out * out * 0.45
		var riders = _all()
		for i in riders.size():
			_put(riders[i], harbour.ship.global_transform * Transform(Basis.IDENTITY, Vector3(1.9 - i * 3.8, 8.36, 6.4)), delta)
	else:
		var plane = world.life.scenery.visitor
		if not plane.empty() and plane["phase"] == "leaving":
			for one in _all():
				one.global_translation = plane["node"].global_translation
	if _time > LEAVE_SECONDS:
		var by = kind
		pastimes.stop()
		if world.harbour != null:
			world.harbour.ship.transform = world.harbour.berth(world.config["water_level"])
		St.arrive_by = by
		world.travel(_to)
