class_name Saddle
extends Reference
## Riding a camel or a horse. The animal kneels or waits, the ball hops on, and
## then it walks or runs where the stick points. It never throws anyone off.

const WORDS = {"saddle": "Naik"}
## Model -> where the rider sits, walking and running speed.
const MOUNTS = {"camel": {"seat": Vector3(0, 2.62, 0.05), "walk": 3.0, "run": 6.8, "kneels": true, "food": "rumput kering"},
		"horse": {"seat": Vector3(0, 1.72, 0.12), "walk": 3.6, "run": 8.8, "kneels": false, "food": "wortel"}}
const HOP_SECONDS = 0.75

var world
var pastimes
var actor
var beast
## "up", "ride" or "down".
var phase = ""
var speed: float = 0.0

var _info = {}
var _time: float = 0.0
var _from = Vector3.ZERO
var _yaw: float = 0.0
var _feed: float = 0.0
var _hoof: float = 0.0
var _told: float = 0.0
## The side on which it last went round something.
var _side: float = 1.0


func setup(new_pastimes):
	pastimes = new_pastimes
	world = pastimes.world
	actor = pastimes.actor


static func carries(animal):
	return MOUNTS.has(animal.type["model"])


func start(animal):
	beast = animal
	_info = MOUNTS[animal.type["model"]]
	beast.rider = actor
	beast.kneeling = _info["kneels"]
	phase = "up"
	speed = 0.0
	_time = 0.0
	_feed = 0.0
	_from = actor.global_translation
	_yaw = beast.rotation.y
	pastimes._say(U.t("Kita jalan-jalan dengan %s!") % U.t(beast.type["name"]))


func help():
	var b = GameInput.hint("{Use}") if GameInput.using_gamepad else GameInput.key_of("interact")
	var a = GameInput.hint("{Jump}") if GameInput.using_gamepad else "Spasi"
	var c = GameInput.hint("{Roll}") if GameInput.using_gamepad else "Shift"
	return U.t("Tahan %s: lari   %s beri makan   %s turun") % [c, a, b]


## The button to get off; the ball hops down first.
func let_off():
	if phase == "ride":
		phase = "down"
		_time = 0.0
		speed = 0.0
		beast.kneeling = _info["kneels"]
	return false


## Something to eat, whenever it stands still.
func press():
	if phase != "ride":
		return
	if speed > 0.6:
		beast.speak()
		return
	if _feed <= 0.0:
		_feed = 2.8
		beast.speak()
		pastimes._say(U.t("Nyam! %s suka %s.") % [U.t(beast.type["name"]), U.t(_info["food"])])
		world.note_activity("feed")


func step(delta: float):
	if not is_instance_valid(beast):
		pastimes.stop()
		return
	_time += delta
	_feed -= delta
	_told -= delta
	match phase:
		"up":
			_hop(clamp(_time - 0.35, 0.0, HOP_SECONDS) / HOP_SECONDS, _from, _seat())
			if _time > HOP_SECONDS + 0.35:
				phase = "ride"
				beast.kneeling = false
		"down":
			_hop(clamp(_time - 0.35, 0.0, HOP_SECONDS) / HOP_SECONDS, _seat(), _beside())
			if _time > HOP_SECONDS + 0.35:
				pastimes.stop()
				return
		"ride":
			_walk(delta)
			actor.global_translation = _seat()
	beast.carry(delta, speed, _feed > 0.0)
	actor.visual.rotation.y = beast.rotation.y
	actor.visual.animate(max(delta, 0.0001), 0.0, false, true)
	actor.visual.scale *= Ride.SCALE


func _seat():
	var size = float(beast.type["scale"])
	var at: Vector3 = _info["seat"] * size
	at.y += beast.sway()
	return beast.global_transform.xform(at)


func _beside():
	var at = beast.global_transform.xform(Vector3(float(beast.type["radius"]) + 0.7, 0, 0))
	at.y = max(world.terrain.height_at(at.x, at.z), 0.0) + 0.1
	return at


func _hop(t: float, from: Vector3, to: Vector3):
	actor.global_translation = from.linear_interpolate(to, t) + Vector3.UP * sin(t * PI) * 1.1


func _walk(delta: float):
	var suffix = "_2" if pastimes.second else ""
	var free = not world.get_tree().paused and world.hud.overlay == null
	var way = world.camera_rig.to_world_direction(GameInput.move_vector(suffix)) if free else Vector3.ZERO
	var run = free and (Input.is_action_pressed("roll" + suffix) or Input.get_action_strength("zoom_in" + suffix) > 0.4)
	var wish = 0.0
	if way.length() > 0.15 and _feed < 1.0:
		_feed = 0.0
		var goal = atan2(-way.x, -way.z)
		_yaw = lerp_angle(_yaw, goal, 1.0 - exp(-(3.2 if speed > 5.0 else 5.0) * delta))
		# It turns on the spot first, like any animal does.
		var off = abs(wrapf(goal - _yaw, -PI, PI))
		wish = float(_info["run" if run else "walk"]) * min(way.length(), 1.0) * clamp(1.4 - off, 0.15, 1.0)
	speed = move_toward(speed, wish, (5.0 if wish > speed else 9.0) * delta)
	beast.rotation.y = _yaw
	if speed < 0.02:
		return
	var ahead = Vector3(0, 0, -1).rotated(Vector3.UP, _yaw)
	var at = beast.global_translation
	var went = false
	# It finds its own way round a tree or a corner.
	for turn in [0.0, 0.5, -0.5, 1.0, -1.0, 1.45, -1.45, 1.8, -1.8]:
		var way_now = ahead.rotated(Vector3.UP, turn * _side)
		var next = at + way_now * speed * delta * (1.0 - abs(turn) * 0.35)
		if _may_go(at + way_now * (speed * delta + 0.7)) and _may_go(next):
			beast.global_translation = next
			if turn != 0.0:
				_side = sign(turn * _side)
			went = true
			break
	if not went:
		speed = min(speed, 0.4)
		# Never locked in by what was built around it.
		if not world.npcs.nav.is_free(at):
			var out = world.life.animals.open_spot(at, beast.type)
			if U.fin(out):
				beast.global_translation = out
	_hoof -= delta * speed
	if _hoof <= 0.0:
		_hoof = 2.6
		world.life.sounds.play_at("bump", beast.global_translation, 0.12)


func _may_go(point: Vector3):
	if world.landmarks.is_quiet_at(point):
		if _told <= 0.0:
			_told = 5.0
			pastimes._say("Di tempat ini kita berjalan kaki.")
		return false
	# Whom it already stands next to may not lock it in.
	var here = beast.global_translation
	var herd = world.life.animals
	return world.npcs.nav.is_free(point) \
			and (not herd.is_someone_at(point, beast, actor) or herd.is_someone_at(here, beast, actor))


func stop():
	if is_instance_valid(beast):
		var out = _beside()
		beast.let_go()
		if world.npcs.nav.is_road(beast.global_translation):
			# Not in the middle of the traffic.
			beast.on_world_changed()
		if phase != "up":
			actor.teleport(out, actor.visual.rotation.y)
		else:
			actor.teleport(_from, actor.visual.rotation.y)
	beast = null
	phase = ""
