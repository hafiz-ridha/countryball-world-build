class_name PlayBall
extends Spatial
## A ball to kick about on a court. It rolls, bounces and stays near its court.

signal scored(side)
## The ball came down on one side of a net.
signal landed(side)
## Somebody sent it over the net.
signal crossed(foe)

const GRAVITY = 14.0
## How a point is made on every court, in its own measures: "goal" is a pair of
## goals, "hoop" a pair of baskets, "ring" one basket and "spot" one mark for
## both teams, and over a "net" the ball must not stay on one's own side.
const RULES = {
	"football_pitch": {"way": "goal", "x": 7.35, "z": 1.35, "y": 1.7, "players": 3},
	"rink_hoki": {"way": "goal", "narrow": true, "x": 6.25, "z": 0.8, "y": 1.2, "half": Vector2(7.35, 4.35), "players": 3},
	"basket_court": {"way": "hoop", "at": Vector3(4.5, 2.35, 0), "players": 3},
	"ring_basket": {"way": "ring", "at": Vector3(0, 2.7, 0.38), "middle": Vector3(0, 0, 2.9), "half": Vector2(2.8, 2.5), "players": 1},
	"petanque": {"way": "spot", "at": Vector3(0.9, 0.1, 0.1), "start": Vector3(-1.1, 0, 0), "players": 1},
	"tennis_court": {"way": "net", "players": 1},
	"badminton_court": {"way": "net", "players": 1},
}

var world
var court
var item = {}
var rules = {}
## Who plays against the player, and who touched the ball last.
var foes = []
var last = null
## The side of the net it is served to: 1 or -1.
var serve: float = -1.0
var radius: float = 0.32
var velocity = Vector3.ZERO
var _half = Vector2.ZERO
var _rest = 0.0
var _middle = Vector3.ZERO
var _was_x: float = 0.0


func setup(new_world, object, new_item: Dictionary):
	world = new_world
	court = object
	item = new_item
	rules = RULES.get(object.state["item"], {"way": ""})
	_half = rules.get("half", world.objects.catalog.footprint(object.state["item"]) * 0.5)
	_middle = rules.get("middle", Vector3.ZERO)
	var k = MeshKit.new()
	var paint = {"basket_court": Color("d9722e"), "ring_basket": Color("d9722e"), "tennis_court": Color("cfe04a"), "rink_hoki": Color("3a3d44"), "badminton_court": Color("f4f1ea")}.get(object.state["item"], Color("f4f1ea"))
	radius = {"badminton_court": 0.24, "tennis_court": 0.26, "petanque": 0.2}.get(object.state["item"], radius)
	k.blob(Vector3.ZERO, Vector3.ONE * radius, paint)
	for i in 6:
		var a = TAU * i / 6.0
		k.blob(Vector3(cos(a), 0.5 * (1 if i % 2 else -1), sin(a)).normalized() * radius * 0.82, Vector3.ONE * radius * 0.3, Color("2a2c32"))
	var model = MeshInstance.new()
	model.mesh = k.commit()
	add_child(model)
	reset()


func reset():
	velocity = Vector3.ZERO
	last = null
	var at = rules.get("start", _middle)
	if rules["way"] == "net":
		at = Vector3(serve * _half.x * 0.45, 0, 0)
	_was_x = at.x
	translation = court.global_transform.xform(at + Vector3.UP * (radius + 0.1))


func kick(from: Vector3, power: float):
	if _aimed(from):
		world.life.sounds.play_at("kick", global_translation, 0.5)
		return
	var away = translation - from
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else Vector3.FORWARD
	if rules.get("narrow", false):
		# A small goal: who pushes more or less towards it, hits it.
		var here = court.global_transform.affine_inverse().xform(global_translation)
		for side in [1.0, -1.0]:
			var mouth = court.global_transform.basis.xform(Vector3(side * (rules["x"] + 0.3), 0, 0) - Vector3(here.x, 0, here.z))
			if abs(here.x) < rules["x"] and mouth.length() < 5.0 and away.dot(mouth.normalized()) > 0.8:
				away = mouth.normalized()
	velocity = away * power + Vector3.UP * power * 0.35
	world.life.sounds.play_at("kick", global_translation, 0.5)


## Over the net, or into the basket when it is pushed that way from near by.
func _aimed(from: Vector3):
	var here = court.global_transform.affine_inverse().xform(global_translation)
	if rules["way"] == "net":
		var to = Vector3(-sign(here.x if here.x != 0.0 else serve) * _half.x * rand_range(0.3, 0.7), radius, _half.y * rand_range(-0.5, 0.5))
		_throw(here, to, rand_range(1.15, 1.35))
		emit_signal("crossed", last in foes)
		return true
	if not rules["way"] in ["hoop", "ring"]:
		return false
	var away = here - court.global_transform.affine_inverse().xform(from)
	away.y = 0.0
	for side in ([1.0, -1.0] if rules["way"] == "hoop" else [1.0]):
		var hoop = rules["at"] * Vector3(side, 1, 1)
		var way = hoop - here
		way.y = 0.0
		if way.length() > 3.4 or way.length() < 0.25 or away.normalized().dot(way.normalized()) < 0.7:
			continue
		var miss = Vector3.ZERO
		if randf() > (0.7 if last in foes else 0.85):
			miss = Vector3(rand_range(0.9, 1.3), 0, 0).rotated(Vector3.UP, rand_range(0, TAU))
		_throw(here, hoop + miss, 0.85 + way.length() * 0.07)
		return true
	return false


func _throw(here: Vector3, to: Vector3, seconds: float):
	var go = (to - here) / seconds
	go.y += 0.5 * GRAVITY * seconds
	velocity = court.global_transform.basis.xform(go)


func _physics_process(delta: float):
	if not is_instance_valid(court):
		return
	_rest -= delta
	if _rest > 0.0:
		return
	for body in world.traffic.characters:
		var away = translation - body.global_translation
		if away.y < 1.6 and Vector2(away.x, away.z).length() < radius + 0.68 and (velocity.length() < 7.0 or rules["way"] in ["net", "hoop", "ring"] and velocity.y < 0.0) and _rest <= -0.25:
			last = body
			var pace = body.velocity.length() if body is KinematicBody and body.get("velocity") != null else 3.0
			kick(body.global_translation, clamp(pace * 1.25, 3.0, 9.0))
			_rest = -0.0
	velocity.y -= GRAVITY * delta
	translation += velocity * delta
	var here = court.global_transform.affine_inverse().xform(global_translation)
	if here.y < radius + 0.08:
		here.y = radius + 0.08
		if velocity.y < -1.0 and rules["way"] == "net":
			emit_signal("landed", sign(here.x))
		velocity.y = -velocity.y * 0.55 if velocity.y < -1.0 else 0.0
		velocity.x *= 1.0 - 0.9 * delta
		velocity.z *= 1.0 - 0.9 * delta
	var local = court.global_transform.basis.xform_inv(velocity)
	var goal = false
	match rules["way"]:
		"goal":
			goal = abs(here.z) < rules["z"] and abs(here.x) > rules["x"] and abs(_was_x) <= rules["x"] and here.y < rules["y"]
		"hoop":
			goal = Vector2(abs(here.x) - rules["at"].x, here.z).length() < 0.6 and here.y > 1.6 and here.y < 2.5 and velocity.y < 0.0
		"ring":
			goal = Vector2(here.x - rules["at"].x, here.z - rules["at"].z).length() < 0.6 and here.y > 1.9 and here.y < 2.85 and velocity.y < 0.0
		"spot":
			goal = Vector2(here.x - rules["at"].x, here.z - rules["at"].z).length() < 0.34 and last != null
	_was_x = here.x
	if goal:
		emit_signal("scored", sign(here.x) if rules["way"] in ["goal", "hoop"] else -1.0 if last in foes else 1.0)
		_rest = 1.2
		reset()
		return
	# Low boards run round every court, so the ball never gets away.
	here -= _middle
	if abs(here.x) > _half.x - 0.1:
		here.x = sign(here.x) * (_half.x - 0.1)
		local.x = -local.x * 0.6
	if abs(here.z) > _half.y - 0.1:
		here.z = sign(here.z) * (_half.y - 0.1)
		local.z = -local.z * 0.6
	# The corners are round, else the ball would lie there and nobody gets behind it.
	var corner = Vector2(abs(here.x) - _half.x + 1.5, abs(here.z) - _half.y + 1.5)
	if rules["way"] == "goal" and corner.x > 0.0 and corner.y > 0.0 and corner.length() > 1.4:
		var out = corner.normalized() * Vector2(sign(here.x), sign(here.z))
		here.x -= out.x * (corner.length() - 1.4)
		here.z -= out.y * (corner.length() - 1.4)
		var against = Vector2(local.x, local.z).dot(out)
		if against > -1.0:
			local.x -= out.x * (against * 1.5 + 1.2)
			local.z -= out.y * (against * 1.5 + 1.2)
	here += _middle
	velocity = court.global_transform.basis.xform(local)
	global_translation = court.global_transform.xform(here)
	if velocity.length() > 0.2:
		rotate(Vector3.UP.cross(velocity).normalized() if Vector3.UP.cross(velocity).length() > 0.01 else Vector3.RIGHT, velocity.length() / radius * delta)
