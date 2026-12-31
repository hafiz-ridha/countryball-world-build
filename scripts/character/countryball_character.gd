class_name CountryballCharacter
extends KinematicBody
## Reusable Countryball body. A controller (player now, NPC AI later) sets
## `move_intent` / `wants_roll` and calls `jump()`.

signal fell
signal came_back
## Bumped by someone who rolls: who did it.
signal bumped(by)
## Rolled into someone.
signal bumps(other, way)

const FALL_END = -16.0
const WALK_SPEED = 5.0
const ROLL_SPEED = 10.0
const JUMP_SPEED = 8.0
const GRAVITY = 21.0
## How a rolling Countryball sends another on its way.
const PUSH_SPEED = 9.0
const PUSH_HOP = 4.2
const PUSH_REST = 0.45
const COYOTE_SECONDS = 0.12
## No yaw to turn to. Never write NAN in this project: the engine of the console
## does not recognise it, and a script that holds it gets NAN in place of its
## first constant. That was the crash of versions 1.0 and 1.0.1.
const NO_TURN = 1000.0

## World-space horizontal direction, length 0..1.
var move_intent = Vector3.ZERO
var wants_roll = false
## Some flags must never touch the ground: those Countryballs only hop.
var can_roll = true setget _set_can_roll
var velocity = Vector3.ZERO
var water_level = -INF
var respawn_point = Vector3.ZERO
## The ground (x and z) that carries. Whoever goes past it drops off the world
## and comes back in town. Without a size there is no end.
var bounds = Rect2()
var falling = false
var speed_scale: float = 1.0
## Yaw to turn to while standing still; NO_TURN keeps the current one.
var facing = NO_TURN
## Cheap mode for characters far from the camera: no physics or animation here.
## The controller moves the body itself, along a route it knows is clear.
var simplified = false

## Whether walking into another Countryball nudges it out of the way.
var pushes_others = false

var _nudge = Vector3.ZERO
## Seconds until it can be bumped again, and while it tumbles along.
var _bumped: float = 0.0
var _air_time: float = 0.0

onready var visual = $Visual


func _set_can_roll(value):
	can_roll = value
	$Visual.upright = not value


func jump():
	if _air_time <= COYOTE_SECONDS:
		velocity.y = JUMP_SPEED
		_air_time = INF


func face_towards(point: Vector3):
	facing = atan2(global_translation.x - point.x, global_translation.z - point.z)


func teleport(to: Vector3, yaw: float = 0.0):
	global_translation = to
	velocity = Vector3.ZERO
	falling = false
	visual.rotation.y = yaw


## Rolling into someone sends them off with a little hop. Nobody is hurt.
func _bump(other, how: Vector3):
	if other._bumped > 0.0:
		return true
	if how.length() < WALK_SPEED * 0.6:
		how = move_intent * WALK_SPEED  # against them already: a softer push
	var away = other.global_translation - global_translation
	away.y = 0.0
	if away.length() < 0.01:
		away = how
	if away.normalized().dot(how.normalized()) < 0.2:
		return false  # only brushed past
	other.be_bumped((how.normalized() * 1.2 + away.normalized()).normalized(), clamp(how.length() / ROLL_SPEED, 0.6, 1.2), self)
	emit_signal("bumps", other, how.normalized())
	return true


func be_bumped(way: Vector3, strength: float, by = null):
	if simplified or falling or _bumped > 0.0:
		return
	_bumped = PUSH_REST
	_nudge = way * PUSH_SPEED * strength
	velocity.x = _nudge.x
	velocity.z = _nudge.z
	velocity.y = max(velocity.y, PUSH_HOP * max(strength, 0.85))
	_air_time = INF
	emit_signal("bumped", by)


func _physics_process(delta: float):
	if simplified:
		velocity = Vector3.ZERO
		return

	# Countryballs float, so the sea is a place to play and never a hazard.
	var depth = water_level - (global_translation.y + CountryballVisual.RADIUS * 0.6)
	if not falling and bounds.size.x > 0.0 and not bounds.has_point(Vector2(global_translation.x, global_translation.z)):
		falling = true
		emit_signal("fell")
	var floating = depth > 0.0 and not falling
	if floating:
		velocity.y = lerp(velocity.y, clamp(depth * 6.0, 0.0, 3.0), 1.0 - exp(-8.0 * delta))
	else:
		velocity.y -= GRAVITY * delta

	_bumped = max(_bumped - delta, 0.0)
	var rolling = (wants_roll or _bumped > 0.0) and can_roll
	var top_speed = (ROLL_SPEED if rolling else WALK_SPEED) * speed_scale
	if floating:
		top_speed *= 0.5
	# A console build closes the game when a number is asked for a method of a
	# vector, so what came in is checked and kept in a variable of its own.
	var wish = Vector3.ZERO
	if typeof(move_intent) == TYPE_VECTOR3:
		wish = move_intent
	else:
		Guard.trace(U.t("arah gerak %s") % name, move_intent)
		move_intent = Vector3.ZERO
	if falling:
		# Straight down, never back in under the ground.
		wish = Vector3.ZERO
	if wish.length_squared() > 1.0:
		wish = wish.normalized()
	if typeof(_nudge) != TYPE_VECTOR3:
		Guard.trace(U.t("dorongan %s") % name, _nudge)
		_nudge = Vector3.ZERO
	var target = wish * top_speed + _nudge
	_nudge = _nudge.move_toward(Vector3.ZERO, 12.0 * delta)
	var flat = Vector3(velocity.x, 0.0, velocity.z)
	flat = flat.linear_interpolate(target, 1.0 - exp(-(9.0 if is_on_floor() else 4.0) * delta))
	velocity.x = flat.x
	velocity.z = flat.z

	# The snap keeps it on slopes; without it a jump can begin.
	var snap = Vector3.DOWN * 0.3 if velocity.y <= 0.0 and not floating and _air_time < COYOTE_SECONDS else Vector3.ZERO
	var before = flat
	velocity = move_and_slide_with_snap(velocity, snap, Vector3.UP, false, 4, 0.87)
	if pushes_others and move_intent != Vector3.ZERO:
		for i in get_slide_count():
			var other = get_slide_collision(i).collider
			if other != null and other.has_method("be_bumped") and wants_roll and _bump(other, before):
				continue
			if other != null and other.has_method("face_towards"):
				# Slightly sideways too, so it rolls off instead of being herded.
				var away = global_translation.direction_to(other.global_translation)
				away.y = 0.0
				other._nudge = (away + move_intent.cross(Vector3.UP) * 0.5).normalized() * WALK_SPEED

	var grounded = is_on_floor() or floating
	if grounded and velocity.y <= 0.1 or floating:
		_air_time = 0.0
	else:
		_air_time += delta

	if flat.length() > 0.4:
		var yaw = atan2(-flat.x, -flat.z)
		visual.rotation.y = lerp_angle(visual.rotation.y, yaw, 1.0 - exp(-12.0 * delta))
	elif facing < NO_TURN:
		visual.rotation.y = lerp_angle(visual.rotation.y, facing, 1.0 - exp(-8.0 * delta))
	visual.animate(delta, flat.length(), rolling, _air_time < COYOTE_SECONDS)

	if global_translation.y < -25.0 or falling and global_translation.y < FALL_END:
		teleport(respawn_point)
		emit_signal("came_back")
