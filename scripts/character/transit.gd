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
			if abs(from.dot(line["axis"])) < 6.0 and abs(from.dot(line["axis"].cross(Vector3.UP))) < 7.6:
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
			if _stop_here() >= 0 and _stop_here() < 90:
				return U.t("%s turun di sini") % b
			if _wants_off:
				return U.t("Turun di perhentian berikutnya.   %s turun sekarang") % b
			return U.t("%s bunyikan peluit   %s turun di perhentian berikutnya") % [a, b]
	return ""


## The button to get off. False while the ride goes on to the next stop.
func let_off():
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
