class_name PlayBall
extends Spatial
## A ball to kick about on a court. It rolls, bounces and stays near its court.

signal scored(side)

const GRAVITY = 14.0

var world
var court
var item = {}
var radius: float = 0.32
var velocity = Vector3.ZERO
var _half = Vector2.ZERO
var _rest = 0.0


func setup(new_world, object, new_item: Dictionary):
	world = new_world
	court = object
	item = new_item
	_half = world.objects.catalog.footprint(object.state["item"]) * 0.5
	var k = MeshKit.new()
	var paint = {"basket_court": Color("d9722e"), "badminton_court": Color("f4f1ea")}.get(object.state["item"], Color("f4f1ea"))
	if object.state["item"] == "badminton_court":
		radius = 0.24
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
	translation = court.global_transform.xform(Vector3(0.9 if item.get("net", false) or court.state["item"] == "badminton_court" else 0.0, radius + 0.1, 0))


func kick(from: Vector3, power: float):
	var away = translation - from
	away.y = 0.0
	away = away.normalized() if away.length() > 0.01 else Vector3.FORWARD
	velocity = away * power + Vector3.UP * power * 0.35
	world.life.sounds.play_at("kick", global_translation, 0.5)


func _physics_process(delta: float):
	if not is_instance_valid(court):
		return
	_rest -= delta
	if _rest > 0.0:
		return
	for body in world.traffic.characters:
		var away = translation - body.global_translation
		if away.y < 1.6 and Vector2(away.x, away.z).length() < radius + 0.68 and velocity.length() < 7.0 and _rest <= -0.25:
			var pace = body.velocity.length() if body is KinematicBody and body.get("velocity") != null else 3.0
			kick(body.global_translation, clamp(pace * 1.25, 3.0, 9.0))
			_rest = -0.0
	velocity.y -= GRAVITY * delta
	translation += velocity * delta
	var here = court.global_transform.affine_inverse().xform(global_translation)
	if here.y < radius + 0.08:
		here.y = radius + 0.08
		velocity.y = -velocity.y * 0.55 if velocity.y < -1.0 else 0.0
		velocity.x *= 1.0 - 0.9 * delta
		velocity.z *= 1.0 - 0.9 * delta
	var local = court.global_transform.basis.xform_inv(velocity)
	var goal = court.state["item"] == "football_pitch" and abs(here.z) < 1.35 and abs(here.x) > 7.35 and here.y < 1.7
	goal = goal or court.state["item"] == "basket_court" and Vector2(abs(here.x) - 4.5, here.z).length() < 0.75 and here.y > 1.6 and velocity.y < 0.0
	if goal:
		emit_signal("scored", sign(here.x))
		_rest = 1.2
		reset()
		return
	# Low boards run round every court, so the ball never gets away.
	if abs(here.x) > _half.x - 0.1:
		here.x = sign(here.x) * (_half.x - 0.1)
		local.x = -local.x * 0.6
	if abs(here.z) > _half.y - 0.1:
		here.z = sign(here.z) * (_half.y - 0.1)
		local.z = -local.z * 0.6
	velocity = court.global_transform.basis.xform(local)
	global_translation = court.global_transform.xform(here)
	if velocity.length() > 0.2:
		rotate(Vector3.UP.cross(velocity).normalized() if Vector3.UP.cross(velocity).length() > 0.01 else Vector3.RIGHT, velocity.length() / radius * delta)
