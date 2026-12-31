class_name Flight
extends Reference
## Flying oneself: the helicopter of a helipad and the parked plane. Only round
## the country that is open. Nothing can crash: the ground and the roofs lift the
## machine gently, and the edge of the map turns it back.

const WORDS = {"fly": "Naik helikopter", "pilot": "Terbangkan pesawat"}
const CEILING = 46.0
const HELI_SPEED = 15.0
const PLANE_SLOW = 13.0
const PLANE_FAST = 25.0
const PLANE_SIZE = 0.62

var world
var pastimes
var actor
var partner
var kind = ""
var phase = ""
## Looking out of the cockpit instead of from behind.
var inside = false

var node
var speed: float = 0.0
var yaw: float = 0.0

var _object
var _rotor
var _cab
var _spin: float = 0.0
var _climb: float = 0.0
var _bank: float = 0.0
var _nose: float = 0.0
var _time: float = 0.0
var _hum: float = 0.0
var _line = {}
var _goals: Array = []
var _view = []
var _floor: float = 0.0
var _floor_in: int = 0


func setup(new_pastimes):
	pastimes = new_pastimes
	world = pastimes.world
	actor = pastimes.actor


func start(object, what: String):
	kind = what
	_object = object
	_time = 0.0
	speed = 0.0
	_climb = 0.0
	_bank = 0.0
	_nose = 0.0
	node = Spatial.new()
	world.add_child(node)
	var body = MeshInstance.new()
	node.add_child(body)
	var tint = Color(world.objects.catalog.items[object.state["item"]]["colors"][int(object.state["color"])])
	if kind == "fly":
		body.mesh = ModelLibrary.get_model("helicopter_body", tint).mesh
		_rotor = MeshInstance.new()
		_rotor.mesh = ModelLibrary.get_model("helicopter_rotor", tint).mesh
		_rotor.translation.y = 2.62
		_rotor.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		node.add_child(_rotor)
		node.global_translation = object.global_translation + Vector3.UP * 0.1
		yaw = object.rotation.y
		phase = "up"
		_say("Baling-baling berputar... naik!")
	else:
		body.mesh = VehicleLibrary._mesh("plane", Color("#f7f7f4"))
		body.scale = Vector3.ONE * PLANE_SIZE
		var line = world.life.scenery.runway()
		if line.empty():
			var ahead = object.global_transform.basis.z
			line = {"middle": object.global_translation + ahead * 16.0, "along": ahead, "half": 14.0}
		_line = line
		node.global_translation = line["middle"] - line["along"] * (float(line["half"]) - 4.0) + Vector3.UP
		yaw = atan2(-line["along"].x, -line["along"].z)
		phase = "roll"
		_say("Siap di landasan. Kita lepas landas!")
	world.objects.lift(object.uid, true)
	if kind == "fly":
		# The pad itself stays where it is.
		var pad = MeshInstance.new()
		pad.mesh = ModelLibrary.get_model("helipad_ground", tint).mesh
		pad.set_as_toplevel(true)
		node.add_child(pad)
		pad.global_transform = object.global_transform
	partner = null
	var other = world.player if pastimes.second else world.player2
	var theirs = world.pastimes if pastimes.second else world.pastimes2
	if other != null and theirs.kind == "" and not other.simplified and other.global_translation.distance_to(actor.global_translation) < 9.0:
		partner = other
		pastimes._hold_one(other, true)
	if not pastimes.second:
		_view = [world.camera_rig.distance, world.camera_rig.pitch]
		world.camera_rig.driving = true
		world.camera_rig.distance = 13.0
		world.camera_rig.pitch = deg2rad(-16.0)
		world.camera_rig.yaw = yaw
	_floor = node.global_translation.y - 1.0
	_place(0.016)
	if not pastimes.second:
		# It begins on its pad or far away on the runway: be there at once.
		world.camera_rig.snap_to_target()
	return true


## Puts everything back; the machine is on its pad again.
func stop():
	look_inside(false)
	var out = node.global_translation if phase == "down" else _object_front()
	if is_instance_valid(_object):
		world.objects.lift(_object.uid, false)
	if not pastimes.second:
		world.camera_rig.driving = false
		if not _view.empty():
			world.camera_rig.distance = _view[0]
			world.camera_rig.pitch = _view[1]
	var riders = _riders()
	for i in riders.size():
		var one = riders[i]
		one.visual.visible = true
		pastimes._hold_one(one, false)
		var at = out + Vector3(2.2 + i * 1.3, 0, 0).rotated(Vector3.UP, yaw)
		at.y = max(world.terrain.height_at(at.x, at.z), 0.0) + 0.15
		one.teleport(at, yaw)
		world.free_from_walls(one)
	node.queue_free()
	node = null
	_rotor = null
	partner = null
	kind = ""


func _object_front():
	if not is_instance_valid(_object) or not _object.is_inside_tree():
		return node.global_translation
	var size = world.objects.catalog.footprint(_object.state["item"])
	return _object.global_transform.xform(Vector3(0, 0, size.y * 0.5 + 1.2))


func _riders():
	return [actor, partner] if partner != null and is_instance_valid(partner) else [actor]


func help():
	var b = GameInput.hint("{Use}") if GameInput.using_gamepad else GameInput.key_of("interact")
	if phase in ["down", "home"]:
		return "Mendarat..."
	if kind == "fly":
		return GameInput.hint("{LS} terbang   {RT} naik   {LT} turun   {Roll} kokpit   {Use} mendarat") if GameInput.using_gamepad \
				else U.t("WASD: terbang   %s/%s: naik, turun   Shift: kokpit   %s: mendarat") % [GameInput.key_of("zoom_in"), GameInput.key_of("zoom_out"), b]
	return GameInput.hint("{LS} belok, naik, turun   {RT}{LT} cepat, pelan   {Roll} kokpit   {Use} pulang") if GameInput.using_gamepad \
			else U.t("WASD: belok, naik, turun   %s/%s: cepat, pelan   Shift: kokpit   %s: pulang") % [GameInput.key_of("zoom_in"), GameInput.key_of("zoom_out"), b]


## The button to get out: first it lands. True when the ride is over.
func let_off():
	if phase in ["down", "home"]:
		return false
	if kind == "pilot":
		phase = "home"
		var along = _line["along"]
		var touch = _line["middle"] - along * (float(_line["half"]) - 3.0)
		_goals = [touch - along * 62.0 + Vector3.UP * 17.0, touch - along * 26.0 + Vector3.UP * 7.0, touch + Vector3.UP, _line["middle"] + along * (float(_line["half"]) - 10.0) + Vector3.UP]
		# Coming from the front it first flies round to the beginning.
		if (node.global_translation - touch).dot(along) > 0.0:
			var side = Vector3(along.z, 0, -along.x)
			side *= 1.0 if (node.global_translation - touch).dot(side) > 0.0 else -1.0
			_goals.push_front(touch - along * 40.0 + side * 34.0 + Vector3.UP * 20.0)
			_goals.push_front(touch + along * 10.0 + side * 40.0 + Vector3.UP * 20.0)
		_say("Baik, kita pulang ke landasan.")
		return false
	if not _can_land(node.global_translation):
		_say("Belum bisa mendarat di sini. Cari tanah yang lapang.")
		return false
	phase = "down"
	_say("Turun pelan-pelan...")
	return false


## Open ground without a roof, a tree or water below.
func _can_land(at: Vector3):
	for off in [Vector3.ZERO, Vector3(1.4, 0, 0), Vector3(-1.4, 0, 0), Vector3(0, 0, 1.6), Vector3(0, 0, -1.6)]:
		var p = at + off
		var ground = world.terrain.height_at(p.x, p.z)
		if ground < world.config["water_level"] + 0.25 or _top_at(p) > ground + 0.5:
			return false
	return true


## The highest solid thing here: ground, water, roof or tree.
func _top_at(at: Vector3):
	var top = max(world.terrain.height_at(at.x, at.z), world.config["water_level"])
	var hit = world.get_world().direct_space_state.intersect_ray(Vector3(at.x, 90.0, at.z), Vector3(at.x, top - 0.5, at.z), [], 2)
	return max(top, hit["position"].y) if not hit.empty() else top


func press():
	world.life.sounds.play_at("horn", node.global_translation, 0.4)
	for brain in world.npcs.brains:
		if brain.is_available() and brain.character.global_translation.distance_to(node.global_translation) < 24.0:
			brain.start("look", [{"act": "greet", "seconds": 2.0, "face": node.global_translation, "say": "Halo, pilot!"}])


## From behind, or out of the cockpit.
func look_inside(on: bool):
	if inside == on or pastimes.second:
		return
	inside = on
	if on:
		_cab = world.camera_rig.make_cab("cabin_heli" if kind == "fly" else "cabin_plane")
		node.add_child(_cab)
		_cab.translation = Vector3(0, 1.45, -0.7) if kind == "fly" else Vector3(0, 0.95, -2.6)
	elif _cab != null:
		_cab.queue_free()
		_cab = null
	world.camera_rig.look_out_of(_cab)
	node.get_child(0).visible = not on
	for one in _riders():
		one.visual.visible = not on


func step(delta: float):
	_time += delta
	var suffix = "_2" if pastimes.second else ""
	var free = world.hud.overlay == null
	var stick = GameInput.move_vector(suffix) if free else Vector2.ZERO
	var pedal = (Input.get_action_strength("zoom_in" + suffix) - Input.get_action_strength("zoom_out" + suffix)) if free else 0.0
	if kind == "fly":
		_hover(stick, pedal, delta)
	else:
		_glide(stick, pedal, delta)
	if node == null:
		return
	_place(delta)
	_hum -= delta
	if _hum <= 0.0:
		_hum = 0.4
		world.life.sounds.play_at("engine", node.global_translation, 0.3)
	if phase == "landed":
		pastimes.stop()


func _hover(stick: Vector2, pedal: float, delta: float):
	var at = node.global_translation
	_look_down(at)
	match phase:
		"up":
			_climb = move_toward(_climb, 3.0 if _time > 1.2 else 0.0, 3.0 * delta)
			if at.y > _floor + 7.0:
				phase = "fly"
		"fly":
			_climb = move_toward(_climb, pedal * 7.0, 12.0 * delta)
			speed = move_toward(speed, -stick.y * HELI_SPEED * (1.0 if stick.y < 0.0 else 0.6), 11.0 * delta)
			yaw = wrapf(yaw - stick.x * 1.5 * delta, -PI, PI)
		"down":
			speed = move_toward(speed, 0.0, 14.0 * delta)
			_climb = -min(4.0, 0.8 + (at.y - _floor) * 0.7)
			if at.y <= _floor + 0.15:
				_say("Mendarat! Helikopternya pulang sendiri ke landasan.")
				world.note_activity("fly")
				pastimes.stop()
				return
	_bank = lerp(_bank, -stick.x * 0.22 if phase == "fly" else 0.0, 1.0 - exp(-5.0 * delta))
	_nose = lerp(_nose, -speed / HELI_SPEED * 0.24, 1.0 - exp(-4.0 * delta))
	var next = at + Vector3(-sin(yaw), 0, -cos(yaw)) * speed * delta
	next = _keep_in(next)
	next.y = at.y + _climb * delta
	var least = _floor + (2.2 if phase == "fly" else 0.0)
	if next.y < least:
		# Roofs and hills lift it, quicker the deeper it is.
		next.y = min(next.y + max(6.0, (least - next.y) * 5.0) * delta, least) if phase == "fly" else least
	next.y = min(next.y, CEILING)
	node.global_translation = next


func _glide(stick: Vector2, pedal: float, delta: float):
	var at = node.global_translation
	_look_down(at)
	match phase:
		"roll":
			speed = move_toward(speed, 20.0, 7.0 * delta)
			_nose = lerp(_nose, 0.2 if speed > 14.0 else 0.0, 1.0 - exp(-3.0 * delta))
			if at.y > 9.0 + _floor:
				phase = "fly"
				_say("Kita terbang! Lihat ke bawah.")
			at.y += max(_nose - 0.05, 0.0) * speed * delta * 1.4
		"fly":
			speed = move_toward(speed, 18.0 + pedal * (PLANE_FAST - 18.0 if pedal > 0.0 else 18.0 - PLANE_SLOW), 6.0 * delta)
			_bank = lerp(_bank, -stick.x * 0.6, 1.0 - exp(-3.0 * delta))
			_nose = lerp(_nose, -stick.y * 0.4, 1.0 - exp(-3.0 * delta))
			at.y += sin(_nose) * speed * delta
		"home":
			var goal = _goals[0]
			var way = goal - at
			var last = _goals.size() == 1
			speed = move_toward(speed, clamp(way.length() * 0.9, 1.5, 11.0) if last else 21.0, 9.0 * delta)
			var turn = wrapf(atan2(-way.x, -way.z) - yaw, -PI, PI) if Vector2(way.x, way.z).length() > 1.0 else 0.0
			yaw += clamp(turn, -1.5 * delta, 1.5 * delta) if not last else turn * min(delta * 4.0, 1.0)
			_bank = lerp(_bank, clamp(turn, -0.6, 0.6), 1.0 - exp(-3.0 * delta))
			at.y = move_toward(at.y, goal.y, (3.0 + abs(way.y) * 0.5) * delta)
			_nose = lerp(_nose, clamp(way.y * 0.02, -0.12, 0.2), 1.0 - exp(-3.0 * delta))
			var near = Vector2(way.x, way.z).length()
			if near < (1.6 if last else 9.0) or last and _time > 200.0:
				_goals.pop_front()
				if _goals.empty():
					_say("Mendarat dengan mulus. Hebat, pilot!")
					world.note_activity("fly")
					phase = "landed"
					return
			elif not last and near < 26.0 and abs(turn) > 1.2:
				_goals.pop_front()  # flown past it: on to the next
	if phase == "fly":
		yaw = wrapf(yaw - stick.x * 0.95 * delta, -PI, PI)
	var next = at + Vector3(-sin(yaw), 0, -cos(yaw)) * speed * delta
	if phase == "fly":
		var kept = _keep_in(next)
		if kept != next:
			# At the edge the nose comes round to the middle by itself.
			var home = wrapf(atan2(next.x, next.z - world.terrain.MIDDLE) - yaw, -PI, PI)
			yaw += clamp(home, -1.6 * delta, 1.6 * delta)
		next = kept
	var least = _floor + (4.0 if phase == "fly" else 1.0)
	if next.y < least and phase != "home":
		next.y = min(next.y + max(6.0, (least - next.y) * 4.0) * delta, least)
	next.y = min(next.y, CEILING)
	node.global_translation = next


func _keep_in(at: Vector3):
	var edge = world.terrain.half_size
	at.x = clamp(at.x, -edge.x, edge.x)
	at.z = clamp(at.z, world.terrain.MIDDLE - edge.y, world.terrain.MIDDLE + edge.y)
	return at


## Height of what is below and just ahead; a few times a second is enough.
func _look_down(at: Vector3):
	_floor_in -= 1
	if _floor_in > 0:
		return
	_floor_in = 4
	var ahead = Vector3(-sin(yaw), 0, -cos(yaw))
	_floor = _top_at(at)
	if phase == "fly":
		for far in [3.0, 7.0]:
			_floor = max(_floor, _top_at(at + ahead * far * sign(speed)))


func _place(delta: float):
	node.transform.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, _nose) * Basis(Vector3.BACK, _bank)
	if _rotor != null:
		_spin = min(_time * 9.0, 22.0)
		_rotor.rotate_y(_spin * delta)
	var riders = _riders()
	for i in riders.size():
		var one = riders[i]
		one.global_translation = node.global_transform.xform(Vector3(-0.42 + i * 0.84 if riders.size() > 1 else 0.0, 0.52, -0.55) if kind == "fly" else Vector3(0, 0.55, 0.6 + i))
		one.visual.rotation.y = yaw
		one.visual.animate(max(delta, 0.0001), 0.0, false, true)
		one.visual.scale *= Ride.SCALE
		if kind == "pilot":
			one.visual.visible = false
	if not pastimes.second and not inside:
		var rig = world.camera_rig
		if GameInput.look_vector() == Vector2.ZERO:
			rig.yaw = lerp_angle(rig.yaw, yaw, 1.0 - exp(-2.4 * delta))
	elif inside:
		world.camera_rig.show_speed(abs(speed) / PLANE_FAST, node.global_translation.y / CEILING)


func _say(text: String):
	pastimes._say(text)
