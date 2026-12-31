class_name Ride
extends KinematicBody
## A vehicle that a player drives. It takes the place of a placed vehicle, which
## is put down again where the ride ends. No fuel, no damage, no way to get lost.

const ACCELERATION = 6.0
const BRAKING = 14.0
const BACKWARDS = 4.0
const SCALE = 0.62

var world
var driver
var passenger
var uid = 0
var info = {}
var speed: float = 0.0
## 0..1 each and -1..1, set by Pastimes.
var gas: float = 0.0
var brake: float = 0.0
var steer: float = 0.0
## The lamps on the roof of a rescue vehicle, and how long they still blink.
var _flasher
var _flashes: float = 0.0
## What traffic and residents give way to: nose, middle and tail.
var marks = []
var _yaw: float = 0.0
var _height: float = 0.0
var _bumped: float = 0.0
## Seconds on the pedal without getting anywhere, and where that began.
var _wedged: float = 0.0
var _wedged_at = Vector3.ZERO


func setup(new_world, object, item: Dictionary, who):
	world = new_world
	driver = who
	uid = object.uid
	info = item["drive"]
	_yaw = object.rotation.y
	collision_layer = 0
	collision_mask = 2 | 16
	var model = MeshInstance.new()
	model.mesh = object.model.mesh
	add_child(model)
	add_child(NightLights.headlights(info["length"]))
	if info.has("flash"):
		_flasher = Flasher.new().setup(info["flash"], info["flash_colors"])
		add_child(_flasher)
		_flasher.shine(false)
	var box = BoxShape.new()
	box.extents = Vector3(float(info["width"]) * 0.5, 0.4, float(info["length"]) * 0.5)
	var shape = CollisionShape.new()
	shape.shape = box
	shape.translation.y = 0.85
	add_child(shape)
	for i in 3:
		var mark = Position3D.new()
		mark.translation.z = (i - 1) * float(info["length"]) * 0.42
		add_child(mark)
		marks.append(mark)
	translation = object.translation
	_height = _ground(translation)
	rotation.y = _yaw


## The horn of this vehicle; a rescue vehicle also blinks for a while.
func horn():
	if _flasher != null:
		_flashes = 6.0
		_flasher.shine(true)
		return "siren"
	return "bell" if info.get("bell", false) else "horn"


## Where the ball of a player sits.
func seat(second = false):
	var at = JsonData.to_vec3(info["seat"])
	if second:
		at += JsonData.to_vec3(info["second"])
	return global_transform.xform(at)


func yaw():
	return _yaw


func _physics_process(delta: float):
	_bumped -= delta
	if _flashes > 0.0:
		_flashes -= delta
		if _flashes <= 0.0:
			_flasher.shine(false)
	_look_for_wedge(delta)
	var top: float = info["speed"]
	var wish = gas - brake
	if wish > 0.05:
		speed = move_toward(speed, top * wish, (BRAKING if speed < 0.0 else ACCELERATION) * delta)
	elif wish < -0.05:
		speed = move_toward(speed, BACKWARDS * wish, (BRAKING if speed > 0.0 else ACCELERATION) * delta)
	else:
		speed = move_toward(speed, 0.0, 4.5 * delta)
	# It turns with the road speed, and more gently when fast.
	var grip = clamp(abs(speed) / 3.0, 0.0, 1.0) * (1.0 - 0.45 * clamp(abs(speed) / top, 0.0, 1.0))
	_yaw = wrapf(_yaw - steer * grip * 2.3 * delta * (1.0 if speed >= 0.0 else -1.0), -PI, PI)
	var ahead = Vector3(-sin(_yaw), 0.0, -cos(_yaw))
	if abs(speed) > 0.05:
		_make_way(ahead)
		var before = translation
		var reach = ahead * float(info["length"]) * 0.5 * (1.0 if speed > 0.0 else -1.0)
		var next = translation + ahead * speed * delta
		if _may_stand(next + reach) or not _may_stand(translation + reach):
			var moved = move_and_slide(ahead * speed, Vector3.UP)
			if get_slide_count() > 0 and moved.length() < abs(speed) * 0.55:
				_bump()
				speed *= 0.4
		else:
			# The shore and the end of the land: stop, never fall.
			speed = 0.0
		if not _may_stand(translation) and _may_stand(before):
			translation = before
	var nose = _ground(translation + ahead * 1.0)
	var tail = _ground(translation - ahead * 1.0)
	_height = lerp(_height, (nose + tail) * 0.5, 1.0 - exp(-14.0 * delta))
	translation.y = _height + 0.05
	rotation = Vector3(atan2(nose - tail, 2.0), _yaw, 0.0)


## Three seconds of pushing against walls: back onto the road.
func _look_for_wedge(delta: float):
	if gas < 0.05 and brake < 0.05 or translation.distance_squared_to(_wedged_at) > 1.5:
		_wedged = 0.0
		_wedged_at = translation
		return
	_wedged += delta
	if _wedged > 3.0:
		_wedged = 0.0
		rescue()


## The nearest place on a road, for whoever is wedged in somewhere.
func rescue():
	var best = null
	for tile in world.traffic.roads.tiles:
		var at = RoadNetwork.center(tile)
		if best == null or at.distance_squared_to(translation) < best.distance_squared_to(translation):
			best = at
	if best == null:
		best = world.player.respawn_point
	speed = 0.0
	translation = Vector3(best.x, translation.y, best.z)
	_height = _ground(translation)


func _bump():
	if _bumped <= 0.0 and abs(speed) > 1.5:
		world.life.sounds.play_at("bump", global_translation, 0.6)
	_bumped = 0.5


## Countryballs in front hop aside.
func _make_way(ahead: Vector3):
	var front = translation + ahead * (float(info["length"]) * 0.5 + 0.7) * sign(speed)
	for brain in world.npcs.brains:
		var body = brain.character
		var away = body.global_translation - front
		if abs(away.y) < 2.0 and Vector2(away.x, away.z).length() < 1.5:
			var side = ahead.cross(Vector3.UP)
			body._nudge = side * (6.0 if away.dot(side) >= 0.0 else -6.0)
			speed = clamp(speed, -1.5, 2.5)


func _ground(at: Vector3):
	return max(world.terrain.height_at(at.x, at.z), 0.0) if abs(world.terrain.height_at(at.x, at.z)) < 0.12 else world.terrain.height_at(at.x, at.z)


func _may_stand(at: Vector3):
	var edge = world.terrain.half_size
	return abs(at.x) < edge.x - 4.0 and abs(at.z - world.terrain.MIDDLE) < edge.y - 4.0 and world.terrain.height_at(at.x, at.z) > world.config["water_level"] + 0.25 \
			and abs(world.terrain.height_at(at.x, at.z) - translation.y) < 2.2
