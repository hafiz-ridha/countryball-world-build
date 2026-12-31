class_name ScenicRoutes
extends Spatial
## Boats on fixed water routes and aircraft passing overhead.

const BOAT_ACCELERATION = 0.8
const PLANE_SCALE = 0.62
const RUNWAY_PIECE = 16.0
## Metres from the pier at which a boat that is waited for appears.
const CALLED_FROM = 45.0
## A trip with a player aboard goes faster.
const TRIP_SPEED = 5.0
const FIRST_LANDING = 25.0
const LANDING_EVERY = 45.0
## Where it appears and disappears, measured along the runway.
const AWAY = 230.0

var boats: Array = []
var planes: Array = []

## The plane that uses the runway of the player, when there is one.
var visitor = {}

var _player
var _objects
var _water_level: float = 0.0
var _time: float = 0.0


func setup(config: Dictionary, player, objects = null):
	_player = player
	_objects = objects
	_water_level = config["water_level"]
	var data = JsonData.load_dict(config["transportation"])
	var flag = load(config["flag"])
	for type in data["water"]:
		var curve = Curve3D.new()
		curve.bake_interval = 0.5
		var points: Array = type["points"]
		for i in points.size() + 1:
			var at = _flat(points[i % points.size()])
			var bend = (_flat(points[(i + 1) % points.size()]) - _flat(points[posmod(i - 1, points.size())])) * 0.17
			curve.add_point(at, -bend, bend)
		var body = KinematicBody.new()
		body.collision_layer = 16
		body.collision_mask = 0
		VehicleLibrary.dress(body, type, flag)
		var box = BoxShape.new()
		box.extents = (JsonData.to_vec3(type["size"])) * 0.5
		var shape = CollisionShape.new()
		shape.shape = box
		shape.translation.y = box.extents.y - 0.3
		body.add_child(shape)
		add_child(body)
		var stops: Array = []
		for index in type["stops"]:
			index = int(index)
			stops.append(curve.get_closest_offset(_flat(points[index])))
		boats.append({"type": type, "body": body, "curve": curve, "along": stops[0] + 0.5, "speed": 0.0,
				"wait": 6.0, "stops": stops, "calls": 0})
	if not data["air"].empty():
		var guest = Spatial.new()
		VehicleLibrary.dress(guest, data["air"][0], flag)
		guest.scale = Vector3.ONE * PLANE_SCALE
		guest.visible = false
		add_child(guest)
		visitor = {"node": guest, "phase": "away", "left": FIRST_LANDING, "landings": 0, "at": 0.0, "speed": 0.0}
	for type in data["air"]:
		var plane = Spatial.new()
		VehicleLibrary.dress(plane, type, flag)
		plane.visible = false
		add_child(plane)
		planes.append({"type": type, "node": plane, "along": -float(type["first"]) * float(type["speed"]), "flights": 0})


func _physics_process(delta: float):
	_time += delta
	for boat in boats:
		_sail(boat, delta)
	for plane in planes:
		_fly(plane, delta)
	if not visitor.empty() and _objects != null:
		_visit(delta)


## Four or more pieces of runway in a line: {"middle", "along", "half"}, or {}.
func runway():
	var pieces = []
	for object in _objects.objects.values():
		if _objects.catalog.items[object.state["item"]].get("runway", false):
			pieces.append(object)
	for object in pieces:
		var along = object.transform.basis.z.round()
		var line = [object.translation]
		var going = true
		while going:
			going = false
			for other in pieces:
				if abs(other.transform.basis.z.round().dot(along)) > 0.9 and other.translation.distance_to(line[-1] + along * RUNWAY_PIECE) < 0.6:
					line.append(other.translation)
					going = line.size() < 12
					break
		if line.size() >= 4:
			return {"middle": (line[0] + line[-1]) * 0.5, "along": along, "half": line.size() * RUNWAY_PIECE * 0.5}
	return {}


## Comes in, lands, waits for its passengers, turns and leaves the way it came.
func _visit(delta: float):
	var v = visitor
	v["left"] -= delta
	match v["phase"]:
		"away":
			if v["left"] > 0.0:
				return
			v["left"] = 6.0
			v["runway"] = runway()
			if v["runway"].empty() or _is_on_runway(v["runway"]):
				return
			v["phase"] = "landing"
			v["at"] = -AWAY
			v["speed"] = 24.0
			v["node"].visible = true
		"landing":
			var stop: float = v["runway"]["half"] - 9.0
			var room = stop - float(v["at"])
			# It brakes on the ground, and in the air it only slows a little.
			v["speed"] = max(min(24.0 if v["at"] < -v["runway"]["half"] else 13.0, sqrt(2.0 * 2.6 * max(room, 0.0))), 0.4)
			v["at"] = min(float(v["at"]) + float(v["speed"]) * delta, stop)
			if stop - v["at"] < 0.05:
				v["phase"] = "waiting"
				v["left"] = 14.0
				v["landings"] += 1
				v["turn"] = 0.0
		"waiting":
			if v["left"] <= 0.0 and v["turn"] < PI:
				v["turn"] = min(float(v["turn"]) + delta * 0.6, PI)
			elif v["left"] <= 0.0 and not _is_on_runway(v["runway"]):
				v["phase"] = "leaving"
				v["speed"] = 0.0
		"leaving":
			v["speed"] = min(float(v["speed"]) + 5.0 * delta, 26.0)
			v["at"] -= float(v["speed"]) * delta
			if v["at"] < -AWAY:
				v["phase"] = "away"
				v["left"] = LANDING_EVERY
				v["node"].visible = false
				return
	var r: Dictionary = v["runway"]
	var touch: float = -r["half"] + 8.0 if v["phase"] == "landing" else r["half"] - 9.0 - 46.0
	var above = max(touch - float(v["at"]), 0.0)
	var height = above * 0.2 * smoothstep(0.0, 30.0, above)
	var yaw = atan2(-r["along"].x, -r["along"].z)
	var pitch = 0.0
	if v["phase"] == "landing":
		pitch = 0.05 * smoothstep(0.0, 14.0, above)
	elif v["phase"] == "leaving":
		yaw += PI
		pitch = 0.2 * smoothstep(0.0, 20.0, above)
	else:
		yaw += v["turn"]
	var turned = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch)
	v["node"].transform = Transform(turned.scaled(Vector3.ONE * PLANE_SCALE), r["middle"] + r["along"] * float(v["at"]) + Vector3.UP * (height + 1.0))


## Someone waits at the pier: a boat that is far out comes in soon.
func call_boat(boat: Dictionary):
	boat["called"] = true


## Once out of sight it takes the short way to the last stretch.
func _hurry(boat: Dictionary, length: float):
	var left = fposmod(float(boat["stops"][0]) - float(boat["along"]), length)
	if left > CALLED_FROM and boat["body"].global_translation.distance_to(_player.global_translation) > CALLED_FROM:
		boat["along"] = fposmod(float(boat["stops"][0]) - CALLED_FROM, length)


## The plane leaves with the player, from the airport. False without a runway.
func take_off():
	if visitor.empty():
		return false
	var line = runway()
	if line.empty():
		return false
	visitor["runway"] = line
	visitor["phase"] = "leaving"
	visitor["at"] = line["half"] - 9.0
	visitor["speed"] = 6.0
	visitor["turn"] = PI
	visitor["node"].visible = true
	return true


func _is_on_runway(r: Dictionary):
	var side = Vector3(r["along"].z, 0, -r["along"].x)
	for who in _objects.characters:
		var from = who.global_translation - r["middle"]
		if abs(from.dot(side)) < 6.0 and abs(from.dot(r["along"])) < r["half"] + 4.0 and from.y < 6.0:
			return true
	return false


func _sail(boat: Dictionary, delta: float):
	if boat.get("manual", false):
		return  # a player holds the wheel
	var curve = boat["curve"]
	var length = curve.get_baked_length()
	var type: Dictionary = boat["type"]
	if boat.get("called", false):
		_hurry(boat, length)
	if boat["wait"] > 0.0:
		boat["wait"] -= delta
	else:
		var left = INF
		for stop in boat["stops"]:
			stop = float(stop)
			var distance = fposmod(stop - float(boat["along"]), length)
			if distance > 0.02:
				left = min(left, distance)
		var gap = left
		if not boat.get("aboard", false) and _is_swimmer_ahead(boat):
			gap = 0.0
		boat["speed"] = min(min(boat["speed"] + BOAT_ACCELERATION * delta, TRIP_SPEED if boat.get("aboard", false) or boat.get("called", false) else type["speed"]), sqrt(2.0 * BOAT_ACCELERATION * gap) + (0.05 if gap > 0.0 else 0.0))
		var step = float(boat["speed"]) * delta
		if step >= left - 0.03:
			boat["along"] = fposmod(float(boat["along"]) + left, length)
			boat["speed"] = 0.0
			boat["wait"] = type["dwell"]
			boat["calls"] += 1
			boat["called"] = false
		else:
			boat["along"] = fposmod(float(boat["along"]) + step, length)
	var at = curve.interpolate_baked(boat["along"], true)
	var ahead = curve.interpolate_baked(fposmod(float(boat["along"]) + 1.0, length), true) - at
	var body = boat["body"]
	at.y = _water_level + sin(_time * 1.1 + float(boat["along"]) * 0.05) * 0.07
	body.global_transform = Transform(Basis(Vector3.UP, atan2(-ahead.x, -ahead.z)) \
			* Basis(Vector3.BACK, sin(_time * 0.9) * 0.025), at)


func _is_swimmer_ahead(boat: Dictionary):
	var body = boat["body"]
	var size = JsonData.to_vec3(boat["type"]["size"])
	var local = body.global_transform.affine_inverse().xform(_player.global_translation)
	return abs(local.x) < size.x * 0.5 + 1.0 and local.z < 0.0 and local.z > -size.z * 0.5 - 4.0 and local.y < 0.6


func _fly(plane: Dictionary, delta: float):
	var type: Dictionary = plane["type"]
	var from = JsonData.to_vec3(type["from"])
	var to = JsonData.to_vec3(type["to"])
	var node = plane["node"]
	plane["along"] += float(type["speed"]) * delta
	var length = from.distance_to(to)
	node.visible = plane["along"] >= 0.0
	if plane["along"] > length:
		plane["along"] = -float(type["every"]) * float(type["speed"])
		plane["flights"] += 1
		node.visible = false
	if node.visible:
		node.global_transform = Transform(U.look_basis(to - from), from.linear_interpolate(to, plane["along"] / length))


static func _flat(point: Array):
	return Vector3(point[0], 0, point[1])
