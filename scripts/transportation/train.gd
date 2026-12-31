class_name Train
extends Spatial
## Shuttles along one straight run of track. It begins and ends at a station;
## with a single one it goes to the far end of the track and comes back.

const ACCELERATION = 1.8
const BRAKING = 3.0
const CAR_LENGTH = 5.4
const DWELL_SECONDS = 5.0
## Half the distance between the wheels of one car, for bends.
const WHEELS = 1.8

var line = {}
var length: float = 0.0
var along: float = 0.0
var speed: float = 0.0
var heading: int = 1
var calls: Array = []
var visited = {}
var characters: Array = []
## Vehicles, which may still be on a level crossing.
var vehicles: Array = []
## The residents, who are asked to leave the track.
var npcs
## Who stands in the way, and for how long the train has waited for them.
var _blocker
var _waited: float = 0.0
## How often they were asked already.
var _asked_to_leave: int = 0
## The call where it stands, or -1 on the way.
var here: int = -1

## A player drives it: from the cabin, with these two, 0 to 1 each.
var driver = false
var gas: float = 0.0
var brake: float = 0.0
## Counts the times it turned round at the end of the track under a driver.
var turns: int = 0

var _type = {}
var _cars: Array = []
var _target: int = 0
var _dwell: float = 1.0
var _roof: float = 2.6


## `line` is {"origin", "axis", "length", "calls"} from RailNetwork.
func setup(new_line: Dictionary, type: Dictionary, flag):
	line = new_line
	_type = type
	var count = U.clampi(int(line["length"] / 14.0), 1, 3)
	length = count * CAR_LENGTH
	for i in count:
		var car = KinematicBody.new()
		car.collision_layer = 16
		car.collision_mask = 0
		var part = type.duplicate()
		part["model"] = type["model"] if i == 0 or (type["both_ends"] and i == count - 1) else type["car_model"]
		VehicleLibrary.dress(car, part, flag)
		var box = BoxShape.new()
		box.extents = (Vector3(1.7, 2.6, CAR_LENGTH - 0.15)) * 0.5
		var shape = CollisionShape.new()
		shape.shape = box
		shape.translation.y = 1.4
		car.add_child(shape)
		add_child(car)
		_cars.append(car)
	var low = length * 0.5 + 0.2
	var high: float = line["length"] - low
	calls = []
	for call in line["calls"]:
		call = float(call) if is_ring() else clamp(float(call), low, high)
		if calls.empty() or U.all(calls, Cb.new(self, "_is_apart", [call])):
			calls.append(call)
	if calls.size() < 2 and not is_ring():
		calls.append(low if calls.empty() or calls[0] - low > high - calls[0] else high)
	calls.sort()
	along = calls[0]
	_roof = _cars[0].get_child(0).mesh.get_aabb().end.y
	_update_cars()


## The track comes back to its beginning: the train goes round and round.
func is_ring():
	return line.get("closed", false)


## A place on the track, and the direction in which it runs there.
func at(point: float):
	if not line.has("curve"):
		return line["origin"] + line["axis"] * point
	return line["curve"].interpolate_baked(fposmod(point, line["length"]) if is_ring() else clamp(point, 0.0, line["length"]))


func axis_at(point: float):
	if not line.has("curve"):
		return line["axis"]
	var a = at(point - 0.5)
	var b = at(point + 0.5)
	return (b - a).normalized() if a.distance_to(b) > 0.01 else line["axis"]


## How far along the track this place is, or -1000 when it is not on it.
func offset_of(place: Vector3):
	if not line.has("curve"):
		var from = place - line["origin"]
		return from.dot(line["axis"]) if abs(from.dot(line["axis"].cross(Vector3.UP))) < 0.6 and abs(from.y) < 1.0 else -1000.0
	var point = line["curve"].get_closest_offset(place)
	var away = at(point) - place
	return point if Vector2(away.x, away.z).length() < 0.6 and abs(away.y) < 1.0 else -1000.0


## Metres from the middle of the train to a point, in the direction it goes.
func _way_to(point: float):
	if not is_ring():
		return (point - along) * heading
	var way = fposmod((point - along) * heading, line["length"])
	# What has just gone by lies behind, not a round ahead.
	return way if way < line["length"] - length * 0.5 - 2.0 else way - line["length"]


func _is_apart(other, call):
	return abs(other - call) > 2.0


## The platform where it stands: its number, 99 for an end without a station,
## or -1 on the way.
func platform_here():
	if here < 0:
		return -1
	for i in line["platforms"].size():
		if abs(line["platforms"][i]["along"] - calls[here]) < length:
			return i
	return 99


func nearest_platform():
	var best = line["platforms"][0]
	for platform in line["platforms"]:
		if abs(platform["along"] - along) < abs(best["along"] - along):
			best = platform
	return best


## Stays at least this long for those who get on.
func hold(seconds: float):
	_dwell = max(_dwell, seconds)


## Passengers look out over the roof of the first car.
func seat(number: int):
	return _cars[0].global_transform * Transform(Basis.IDENTITY, Vector3(0, _roof - 0.35, 0.3 + number * 1.1))


## Seconds until it reaches this point of the track, INF when it goes away.
func seconds_to(point: float):
	var gap = _way_to(point) - length * 0.5
	if gap < -length - 1.4:
		return INF
	if gap < 1.4:
		return 0.0
	if here >= 0 and _dwell > 1.5:
		return INF
	if driver:
		# Nobody knows where it will stop: the gates close for whoever comes.
		return INF if speed < 0.1 and gas <= 0.0 and gap > 4.0 else gap / _type["speed"]
	var stop = _to_stop()
	return INF if stop < gap - 0.5 and here < 0 else gap / _type["speed"]


func position_now():
	return at(along)


## Metres to the next stop.
func _to_stop():
	if not is_ring():
		return (calls[_target] - along) * heading
	var way = fposmod((calls[_target] - along) * heading, line["length"])
	return 0.0 if way > line["length"] - 0.04 else way


func take_over():
	driver = true
	gas = 0.0
	brake = 0.0
	_dwell = 0.0


## The timetable goes on from here, with the next stop ahead.
func hand_back():
	driver = false
	var best = -1
	var nearest = INF
	for lap in 2:
		for i in calls.size():
			var way = (calls[i] - along) * heading
			if is_ring():
				way = fposmod(way, line["length"])
			if way > 1.0 and way < nearest:
				nearest = way
				best = i
		if best >= 0:
			break
		heading = -heading
	_target = U.maxi(best, 0)
	_dwell = 2.0


func top_speed():
	return float(_type["speed"])


## Where the driver looks out: the nose, in the direction it goes.
func nose():
	var point = along + (length * 0.5 + 0.05) * heading
	var facing = axis_at(point) * heading
	return Transform(Basis(Vector3.UP, atan2(-facing.x, -facing.z)), at(along) + facing * (length * 0.5 + 0.05) if not line.has("curve") else at(point)).translated(Vector3.UP * 0.22)


func _by_hand(delta: float):
	var gap = _gap_to_characters()
	var low = length * 0.5 + 0.2
	var left = INF
	if not is_ring():
		left = max(line["length"] - low - along if heading > 0 else along - low, 0.0)
		gap = min(gap, left)
	if brake > 0.05:
		speed = max(speed - BRAKING * brake * delta, 0.0)
	elif gas > 0.05:
		speed = min(speed + ACCELERATION * gas * delta, top_speed())
	else:
		speed = max(speed - 0.22 * delta, 0.0)
	speed = min(speed, sqrt(2.0 * BRAKING * max(gap, 0.0)))
	along += min(speed * delta, left) * heading
	if is_ring():
		along = fposmod(along, line["length"])
	here = -1
	if left < 0.05:
		speed = 0.0
		heading = -heading
		turns += 1
	if speed < 0.05:
		for i in calls.size():
			if abs(calls[i] - along) < 4.0:
				here = i
				visited[i] = int(visited.get(i, 0)) + 1
	_update_cars()


func drive(delta: float):
	if driver:
		_by_hand(delta)
		return
	if _dwell > 0.0:
		_dwell -= delta
		return
	if here >= 0 and is_ring():
		# Away from the sign, which may be the next stop again a round later.
		along = fposmod(along + 0.1 * heading, line["length"])
	here = -1
	if calls.empty():
		return
	var left = _to_stop()
	if left < 0.05:
		here = _target
		visited[_target] = int(visited.get(_target, 0)) + 1
		speed = 0.0
		_dwell = DWELL_SECONDS
		if is_ring():
			_target = posmod(_target + heading, calls.size())
			return
		if _target + heading < 0 or _target + heading >= calls.size():
			heading = -heading
		_target += heading
		return
	_blocker = null
	var gap = min(left, _gap_to_characters())
	# Creeping behind somebody who strolls along the rails counts as well.
	_waited = _waited + delta if _blocker != null and speed < 2.5 else 0.0
	if speed > 0.5 and _blocker == null:
		_asked_to_leave = 0
	if _waited > 1.8 and npcs != null:
		_waited = 0.4
		_asked_to_leave += 1
		npcs.leave_the_track(_blocker, axis_at(offset_near(_blocker.global_translation)).cross(Vector3.UP), _asked_to_leave > 2)
	speed = min(min(speed + ACCELERATION * delta, _type["speed"]), sqrt(2.0 * BRAKING * max(gap, 0.0)))
	along += min(speed * delta, left) * heading
	if is_ring():
		along = fposmod(along, line["length"])
	_update_cars()


## A player on the rails does not leave when asked; the others need not wait then.
func _held_by_player():
	return _asked_to_leave > 3 and _blocker != null and npcs != null and not npcs.is_resident(_blocker)


## Someone beside the track who is about to step onto it while this train comes:
## better to let it pass. Not when it is held up anyway, by a player perhaps.
func is_coming_at(from: Vector3, to: Vector3):
	var place = position_now()
	if _dwell > 1.0 or driver or _held_by_player() or Vector2(place.x - from.x, place.z - from.z).length() > 14.0 or _beside(from) < 1.9:
		return false
	for i in 5:
		if _beside(from.move_toward(to, 0.5 + i * 0.5)) < 1.9:
			return true
	return false


func _beside(place: Vector3):
	var near = at(offset_near(place))
	return Vector2(near.x - place.x, near.z - place.z).length()


func offset_near(place: Vector3):
	return line["curve"].get_closest_offset(place) if line.has("curve") else clamp((place - line["origin"]).dot(line["axis"]), 0.0, line["length"])


func _gap_to_characters():
	if line.has("curve"):
		return _gap_on_bends()
	var axis: Vector3 = line["axis"]
	var gap = INF
	for character in characters:
		var offset: Vector3 = character.global_translation - line["origin"]
		var ahead = (offset.dot(axis) - along) * heading - length * 0.5
		if ahead > -0.5 and abs(offset.dot(axis.cross(Vector3.UP))) < 1.7 and abs(offset.y) < 2.0:
			if ahead - 1.2 < gap:
				_blocker = character
			gap = min(gap, ahead - 1.2)
	for vehicle in vehicles:
		var offset: Vector3 = vehicle.global_translation - line["origin"]
		var ahead = (offset.dot(axis) - along) * heading - length * 0.5
		if ahead > -0.5 and ahead < 30.0 and abs(offset.dot(axis.cross(Vector3.UP))) < 1.1 + vehicle.length * 0.5 and abs(offset.y) < 2.0:
			gap = min(gap, ahead - 1.6)
	return gap


## Looks along the track before the nose, metre by metre.
func _gap_on_bends():
	var things = []
	var nose = at(along)
	for group in [[characters, 1.7], [vehicles, 2.4]]:
		for one in group[0]:
			var place = one.global_translation
			if abs(place.x - nose.x) < 26.0 and abs(place.z - nose.z) < 26.0 and abs(place.y - nose.y) < 2.0:
				things.append([place, group[1], one if group[0] == characters else null])
	if things.empty():
		return INF
	for i in 16:
		var gap = float(i) - 0.5
		var point = at(along + (length * 0.5 + gap) * heading)
		for thing in things:
			if Vector2(thing[0].x - point.x, thing[0].z - point.z).length() < thing[1]:
				_blocker = thing[2]
				return max(gap - 1.4, 0.0)
	return INF


func _place_on_bends():
	for i in _cars.size():
		var offset = along + (float(_cars.size() - 1) * 0.5 - i) * CAR_LENGTH
		var front = at(offset + WHEELS)
		var rear = at(offset - WHEELS)
		var facing = (front - rear).normalized() if front.distance_to(rear) > 0.1 else axis_at(offset)
		if i > 0 and i == _cars.size() - 1 and _type["both_ends"]:
			facing = -facing
		_cars[i].global_transform = Transform(Basis(Vector3.UP, atan2(-facing.x, -facing.z)), (front + rear) * 0.5 + Vector3.UP * 0.22)


func _update_cars():
	if line.has("curve"):
		_place_on_bends()
		return
	var axis: Vector3 = line["axis"]
	for i in _cars.size():
		var offset = (float(_cars.size() - 1) * 0.5 - i) * CAR_LENGTH
		# The rear cab of a multiple unit faces backwards.
		var facing = -axis if i > 0 and i == _cars.size() - 1 and _type["both_ends"] else axis
		_cars[i].global_transform = Transform(Basis(Vector3.UP, atan2(-facing.x, -facing.z)),
				line["origin"] + axis * (along + offset) + Vector3.UP * 0.22)
