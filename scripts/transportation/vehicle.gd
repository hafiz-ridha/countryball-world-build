class_name Vehicle
extends KinematicBody
## One road vehicle. It follows lanes, keeps its distance, obeys lights and
## always gives way to Countryballs.

const ACCELERATION = 3.0
const BRAKING = 6.0
const LOOK_AHEAD = 16.0
const GIVE_UP_SECONDS = 40.0
## It looks around ten times a second; the wheels turn every frame.
const LOOK_EVERY = 6

var type = {}
var traffic
var length: float = 3.0
var width: float = 1.4
var speed: float = 0.0
## Segments {"tile", "from", "to"} with optional "stop_at" / "stop_seconds".
var route: Array = []
## Distance along route[0].
var along: float = 0.0
## Exclusive tiles this vehicle holds -> metres driven since leaving it (-1: not left).
var held = {}
var travelled: float = 0.0
var blocked_time: float = 0.0
var last_stop = ""

var _previous = {}
var _blocker
var _honk
var _look_in: int = 0
## Room ahead at the last look, less what was driven since.
var _gap: float = 0.0


func setup(new_type: Dictionary, manager, flag):
	type = new_type
	traffic = manager
	length = type["length"]
	width = type["width"]
	collision_layer = 16
	collision_mask = 0
	VehicleLibrary.dress(self, type, flag)
	add_child(NightLights.headlights(length))
	if type.has("flash"):
		add_child(Flasher.new().setup(type["flash"], type["flash_colors"]))
	var box = BoxShape.new()
	box.extents = (Vector3(width, type["height"], length)) * 0.5
	var shape = CollisionShape.new()
	shape.shape = box
	shape.translation.y = float(type["height"]) * 0.5
	add_child(shape)
	_honk = Label3D.new()
	_honk.text = type["horn"]
	_honk.font = U.font(34, 5)
	_honk.modulate = UiTheme.INK
	_honk.outline_modulate = UiTheme.CREAM
	_honk.pixel_size = 0.0075
	_honk.billboard = SpatialMaterial.BILLBOARD_ENABLED
	_honk.translation.y = float(type["height"]) + 0.6
	_honk.visible = false
	add_child(_honk)


func place(tile: Vector2, from: int, to: int):
	traffic.release_all(self)
	route = U.copy([{"tile": tile, "from": from, "to": to}])
	_previous = {}
	along = traffic.roads.curve(from, to).get_baked_length() * 0.5
	speed = 0.0
	blocked_time = 0.0
	_look_in = randi() % LOOK_EVERY
	_gap = 0.0
	_extend()
	_update_transform()


func drive(delta: float):
	_look_in -= 1
	if _look_in <= 0:
		_look_in = LOOK_EVERY
		_extend()
		_blocker = null
		_gap = _gap_to_traffic()
		_gap = min(_gap, _gap_to_junction(_gap))
		_gap = min(_gap, _gap_to_characters())
	var gap = _gap

	var segment = route[0]
	if segment.has("stop_at"):
		var left: float = segment["stop_at"] - along
		gap = min(gap, left + 0.1)
		if left < 0.3 and speed < 0.3:
			last_stop = traffic.roads.tiles[segment["tile"]]["kind"]
			segment["stop_seconds"] -= delta
			blocked_time = 0.0
			if segment["stop_seconds"] <= 0.0:
				segment.erase("stop_at")

	var top: float = type["speed"]
	if segment["from"] != segment["to"]:
		top = min(top, 2.6)
	var safe = sqrt(2.0 * BRAKING * max(gap - 0.1, 0.0))
	speed = min(min(speed + ACCELERATION * delta, top), safe)

	blocked_time = blocked_time + delta if speed < 0.05 else 0.0
	_honk.visible = _blocker != null and blocked_time > 2.0 and fmod(blocked_time, 4.0) < 1.2 + 0.8
	if _blocker != null and blocked_time > 3.0:
		traffic.ask_to_move(_blocker, self)

	if speed > 0.0:
		_gap -= speed * delta
		_advance(speed * delta)
		_update_transform()


## The parking lot at the end of a reservation is taken: drive on instead.
func skip_parking(index: int):
	last_stop = "parking"
	route.resize(index)


## Turns round on the tile it is on.
func turn_back():
	var here = route[0]
	var done = along / _length_of(here)
	route = [{"tile": here["tile"], "from": here["from"], "to": RoadNetwork.opposite(here["from"])}]
	along = min(along, done * _length_of(route[0]) + 0.6)
	look_now()


## The roads changed: forget what was seen and plan again.
func look_now():
	_look_in = 0
	_gap = 0.0


func waits_for_character():
	return _blocker != null


func is_stuck():
	return blocked_time > GIVE_UP_SECONDS


func direction():
	return -global_transform.basis.z


func point_ahead(distance: float):
	var at = along + distance
	if at < 0.0 and not _previous.empty():
		_length_of(_previous)
		var behind = _previous["middle"] + _previous["lane"].interpolate_baked(max(_previous["length"] + at, 0.0))
		if _previous["raised"]:
			behind.y += traffic.roads.lift(_previous["tile"], behind.x, behind.z)
		return behind
	for segment in route:
		var lane_length = segment["length"] if segment.has("length") else _length_of(segment)
		if at <= lane_length:
			var point = segment["middle"] + segment["lane"].interpolate_baked(max(at, 0.0))
			if segment["raised"]:
				point.y += traffic.roads.lift(segment["tile"], point.x, point.z)
			return point
		at -= lane_length
	var last = route[-1]
	return RoadNetwork.center(last["tile"]) + RoadNetwork.dir3(last["to"]) * (2.0 + at) + RoadNetwork.kerb_side(last["to"])


func _advance(distance: float):
	travelled += distance
	along += distance
	for tile in held.keys():
		if held[tile] >= 0.0:
			held[tile] += distance
			if held[tile] > length * 0.5 + 0.2:
				traffic.release(tile, self)
	var lane_length = _length_of(route[0])
	if along >= lane_length:
		along -= lane_length
		if route.size() < 2:
			_extend()
		_previous = route.pop_front()
		var left: Vector2 = _previous["tile"]
		if held.has(left) and not _comes_back_to(left):
			held[left] = along
		_extend()


## Plans far enough ahead to brake for whatever comes.
func _extend():
	var total = -along
	for segment in route:
		total += _length_of(segment)
	# Never planned to end on a roundabout, or it would wait there.
	while total < LOOK_AHEAD or (route.size() < 16 and _is_ring(route[-1])):
		var last = route[-1]
		var tile: Vector2 = last["tile"] + RoadNetwork.DIRS[last["to"]]
		var next = traffic.next_segment(self, tile, last["to"])
		route.append(next)
		total += _length_of(next)


func _is_ring(segment: Dictionary):
	var tile = traffic.roads.tiles.get(segment["tile"])
	return tile != null and tile["kind"] == "ring"


## Tiles of a roundabout at the end of the route so far.
func rounds():
	var count = 0
	while count < route.size() and _is_ring(route[-1 - count]):
		count += 1
	return count


func _comes_back_to(tile: Vector2):
	for segment in route:
		if segment["tile"] == tile:
			return true
	return false


func _length_of(segment: Dictionary):
	if not segment.has("length"):
		segment["lane"] = traffic.roads.curve(segment["from"], segment["to"])
		segment["middle"] = RoadNetwork.center(segment["tile"])
		var tile = traffic.roads.tiles.get(segment["tile"])
		segment["raised"] = tile != null and tile.has("rise")
		segment["length"] = segment["lane"].get_baked_length()
	return segment["length"]


## Room before the first tile ahead that may not be entered yet.
func _gap_to_junction(traffic_gap: float):
	var distance = _length_of(route[0]) - along - length * 0.5 - 0.5
	for i in range(1, route.size()):
		if distance > 8.0:
			break
		var tile: Vector2 = route[i]["tile"]
		if distance > -0.5:
			if traffic.roads.is_exclusive(tile) and not held.has(tile):
				# Only the first in line may reserve, or the queue waits for itself.
				var first_in_line = traffic_gap > distance - 0.2
				if distance > 4.0 or not first_in_line or not traffic.request(self, i):
					return distance
			elif _bend_is_taken(route[i]):
				return distance
			elif traffic.roads.tiles[tile]["kind"] == "crossing" and traffic.walker_on(tile) != null:
				if distance < 1.0:
					_blocker = traffic.walker_on(tile)
				return distance
			elif traffic.roads.tiles[tile]["kind"] == "railway" and distance > 0.4 and traffic.rail_is_shut(self, i):
				return distance - 1.2
		distance += _length_of(route[i])
	return INF


## A long vehicle swings wide in a bend, so nothing may come the other way.
func _bend_is_taken(segment: Dictionary):
	if segment["from"] == segment["to"]:
		return false
	var middle = RoadNetwork.center(segment["tile"])
	var into = RoadNetwork.dir3(segment["from"])
	var out = RoadNetwork.dir3(segment["to"])
	for other in traffic.vehicles:
		if other == self or max(length, other.length) <= RoadNetwork.SIZE:
			continue
		var heading = other.direction()
		var inside = false
		for part in [-0.5, 0.0, 0.5]:
			var offset = other.global_translation + heading * other.length * part - middle
			inside = inside or max(abs(offset.x), abs(offset.z)) < RoadNetwork.SIZE * 0.5
		# Round the bend our own lane turns from "into" to "out".
		if inside and heading.dot(into + out) < 0.0:
			return true
	return false


func _gap_to_traffic():
	var near = []
	for other in traffic.vehicles:
		if other != self and other.translation.distance_squared_to(translation) < pow(6.5 + (length + other.length) * 0.5, 2):
			near.append([other, other.direction(), other.transform.affine_inverse()])
	if near.empty():
		return INF
	var previous = point_ahead(length * 0.5)
	for step in 9:
		var distance = 0.3 + step * 0.6
		var point = point_ahead(length * 0.5 + distance)
		# Compare with the lane there, not with our own heading: round a bend a
		# queue stands sideways to us while oncoming traffic does not matter.
		var ahead = previous.direction_to(point)
		previous = point
		for entry in near:
			if entry[1].dot(ahead) < 0.1:
				continue
			var other = entry[0]
			var local = entry[2].xform(point)
			if abs(local.x) < other.width * 0.5 + 0.25 and abs(local.z) < other.length * 0.5 + 0.2:
				return distance - 0.7
	return INF


func _gap_to_characters():
	var near = []
	for character in traffic.characters:
		var at = character.global_translation
		if abs(at.y - translation.y) < 2.5 and at.distance_squared_to(translation) < pow(length * 0.5 + 6.0, 2):
			# Someone waiting at the kerb is not in the way.
			near.append([character, at, width * 0.5 + (0.65 if traffic.npcs.nav.is_road(at) else 0.3)])
	if near.empty():
		return INF
	for step in 7:
		var distance = 0.1 + step * 0.6
		var point = point_ahead(length * 0.5 + distance)
		for entry in near:
			var offset = entry[1] - point
			var reach = entry[2]
			if abs(offset.y) < 1.5 and offset.x * offset.x + offset.z * offset.z < reach * reach:
				_blocker = entry[0]
				return distance - 0.6
	return INF


## Both axles stay on the lane, which keeps long vehicles tidy in bends.
func _update_transform():
	var front = point_ahead(length * 0.32)
	var rear = point_ahead(-length * 0.32)
	var ahead = front - rear
	var turned = Basis(Vector3.UP, atan2(-ahead.x, -ahead.z))
	if abs(ahead.y) > 0.01:
		turned = turned * Basis(Vector3.RIGHT, atan2(ahead.y, Vector2(ahead.x, ahead.z).length()))
	global_transform = Transform(turned,
			(front + rear) * 0.5 + Vector3.UP * 0.05)
