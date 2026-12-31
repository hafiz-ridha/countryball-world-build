class_name Train
extends Spatial
## Shuttles along one straight run of track. It begins and ends at a station;
## with a single one it goes to the far end of the track and comes back.

const ACCELERATION = 1.8
const BRAKING = 3.0
const CAR_LENGTH = 5.4
const DWELL_SECONDS = 5.0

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
## The call where it stands, or -1 on the way.
var here: int = -1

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
		call = clamp(float(call), low, high)
		if calls.empty() or U.all(calls, Cb.new(self, "_is_apart", [call])):
			calls.append(call)
	if calls.size() < 2:
		calls.append(low if calls.empty() or calls[0] - low > high - calls[0] else high)
	calls.sort()
	along = calls[0]
	_roof = _cars[0].get_child(0).mesh.get_aabb().end.y
	_update_cars()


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
	var gap = (point - along) * heading - length * 0.5
	if gap < -length - 1.4:
		return INF
	if gap < 1.4:
		return 0.0
	if here >= 0 and _dwell > 1.5:
		return INF
	var stop = (calls[_target] - along) * heading
	return INF if stop < gap - 0.5 and here < 0 else gap / _type["speed"]


func position_now():
	return line["origin"] + (line["axis"]) * along


func drive(delta: float):
	if _dwell > 0.0:
		_dwell -= delta
		return
	here = -1
	var left = (calls[_target] - along) * heading
	if left < 0.05:
		here = _target
		visited[_target] = int(visited.get(_target, 0)) + 1
		speed = 0.0
		_dwell = DWELL_SECONDS
		if _target + heading < 0 or _target + heading >= calls.size():
			heading = -heading
		_target += heading
		return
	var gap = min(left, _gap_to_characters())
	speed = min(min(speed + ACCELERATION * delta, _type["speed"]), sqrt(2.0 * BRAKING * max(gap, 0.0)))
	along += min(speed * delta, left) * heading
	_update_cars()


func _gap_to_characters():
	var axis: Vector3 = line["axis"]
	var gap = INF
	for character in characters:
		var offset: Vector3 = character.global_translation - line["origin"]
		var ahead = (offset.dot(axis) - along) * heading - length * 0.5
		if ahead > -0.5 and abs(offset.dot(axis.cross(Vector3.UP))) < 1.7 and abs(offset.y) < 2.0:
			gap = min(gap, ahead - 1.2)
	for vehicle in vehicles:
		var offset: Vector3 = vehicle.global_translation - line["origin"]
		var ahead = (offset.dot(axis) - along) * heading - length * 0.5
		if ahead > -0.5 and ahead < 30.0 and abs(offset.dot(axis.cross(Vector3.UP))) < 1.1 + vehicle.length * 0.5 and abs(offset.y) < 2.0:
			gap = min(gap, ahead - 1.6)
	return gap


func _update_cars():
	var axis: Vector3 = line["axis"]
	for i in _cars.size():
		var offset = (float(_cars.size() - 1) * 0.5 - i) * CAR_LENGTH
		# The rear cab of a multiple unit faces backwards.
		var facing = -axis if i > 0 and i == _cars.size() - 1 and _type["both_ends"] else axis
		_cars[i].global_transform = Transform(Basis(Vector3.UP, atan2(-facing.x, -facing.z)),
				line["origin"] + axis * (along + offset) + Vector3.UP * 0.22)
