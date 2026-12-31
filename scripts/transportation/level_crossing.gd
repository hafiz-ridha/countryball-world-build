class_name LevelCrossing
extends Spatial
## The gates where a railway crosses a road: two posts with lamps, bells and
## arms that close by themselves before a train and open behind it.

const SWING = 1.3
const SEEN_FROM = 75.0

var tile = Vector2.ZERO
## Is a train coming, and how far the arms are down, 0..1.
var closed = false
var down: float = 0.0

var _arms = []
var _lamps = []
var _blink: float = 0.0
var _bell: float = 0.0


func setup(new_tile: Vector2, at: Transform):
	tile = new_tile
	transform = at
	var side = -1.0 if St.road_network_keeps_right else 1.0
	for end in [-1.0, 1.0]:
		# One gate before the track and one behind it, each at the kerb of those
		# who arrive there.
		var gate = Spatial.new()
		gate.translation = Vector3(end * side * -2.25, 0, 1.0 + end * 1.62)
		gate.rotation.y = 0.0 if end * side > 0.0 else PI
		add_child(gate)
		var post = MeshInstance.new()
		post.mesh = VehicleLibrary._mesh("gate_post", Color.white)
		gate.add_child(post)
		var arm = MeshInstance.new()
		arm.mesh = VehicleLibrary._mesh("gate_arm", Color.white)
		arm.translation.y = 0.95
		gate.add_child(arm)
		_arms.append(arm)
		for face in [-1.0, 1.0]:
			for x in [-0.2, 0.2]:
				var lamp = MeshInstance.new()
				lamp.mesh = VehicleLibrary.lamp_mesh()
				lamp.translation = Vector3(x, 1.75, 0.05 + face * 0.08)
				lamp.material_override = VehicleLibrary.lamp_material("red")
				lamp.visible = false
				gate.add_child(lamp)
				_lamps.append(lamp)
	_turn_arms()


func step(delta: float, eye: Vector3, sounds):
	var before = down
	down = move_toward(down, 1.0 if closed else 0.0, delta / SWING)
	if down != before:
		_turn_arms()
	visible = global_translation.distance_squared_to(eye) < SEEN_FROM * SEEN_FROM
	var on = closed or down > 0.0
	_blink += delta
	if on and _blink > 0.45 or not on and _lamps[0].visible != _lamps[1].visible or not on and _lamps[0].visible:
		_blink = 0.0
		var left = on and not _lamps[0].visible
		for i in _lamps.size():
			_lamps[i].visible = on and (left == (i % 2 == 0))
	_bell -= delta
	if closed and _bell <= 0.0 and sounds != null:
		_bell = 1.6
		if global_translation.distance_squared_to(eye) < 1600.0:
			sounds.play_at("crossing", global_translation, 0.4)


func _turn_arms():
	for arm in _arms:
		arm.rotation.z = lerp(deg2rad(82.0), 0.0, smoothstep(0.0, 1.0, down))
