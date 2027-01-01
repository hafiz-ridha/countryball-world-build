class_name CookStage
extends ViewportContainer
## The little stage on which a dish is made: the player's own Countryball behind
## the pot, everything that went in lying big on top, and at the end the lid
## that jumps off. No reading needed.

## Something in the pot was touched.
signal touched(need)
## The dish is there and stays there.
signal revealed

const HOME = Vector3(0, 0.42, -1.5)
const PLACES = [Vector3(-0.42, 0, 0.3), Vector3(0.42, 0, 0.3), Vector3(0, 0, -0.35), Vector3(-0.62, 0, -0.32), Vector3(0.62, 0, -0.32)]
## In a blender things lie on top of each other.
const STACK = [Vector3(-0.27, 0, 0.12), Vector3(0.27, 0, 0.12), Vector3(0, 0.36, 0.16), Vector3(-0.27, 0.68, 0.1), Vector3(0.27, 0.68, 0.1)]
const TOPS = {"pot": 0.62, "pan": 0.35, "grill": 0.6, "oven": 0.59, "bowl": 0.58, "blender": 0.4}
const LID_TOPS = {"pot": 0.68, "pan": 0.42, "grill": 0.6, "oven": 0.58, "bowl": 0.64, "blender": 1.44}
## Soft colours, easy on the eyes: a pale sky, a glow in it, a light table.
const SKY = Color("c5e4ec")
const GLOW = Color("f1faf7")
const TABLE = Color("ecd3bd")
## Seconds under the lid before it jumps off.
const SUSPENSE = 1.7
const PARTY = [Color("ff9d92"), Color("ffe08a"), Color("9fe0a8"), Color("8fc7f2"), Color("f5b0e2")]

var tool_now = ""

var _world
var _view
var _camera
var _ball
var _pot
var _glass
var _lid
var _dish
var _glow
var _party
## What lies in the pot: need -> its node.
var _things = {}
var _time: float = 0.0
var _shake: float = 0.0
var _spin: float = 0.0
## Seconds since the lid went on; below zero there is no lid.
var _covered: float = -1.0
var _open = false
var _drum: int = 0


func setup(world, second: bool, size: Vector2):
	_world = world
	stretch = true
	rect_min_size = size
	_view = Viewport.new()
	_view.own_world = true
	_view.gui_disable_input = true
	_view.size = size
	add_child(_view)
	_camera = Camera.new()
	_camera.fov = 34.0
	var air = Environment.new()
	air.background_mode = Environment.BG_COLOR
	air.background_color = SKY
	air.ambient_light_sky_contribution = 0.0
	air.ambient_light_color = Color("fff4e2")
	air.ambient_light_energy = 0.75
	_camera.environment = air
	_view.add_child(_camera)
	_camera.current = true
	var sun = DirectionalLight.new()
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 0.5
	_view.add_child(sun)
	var table = MeshKit.new()
	table.cylinder(Vector3(0, -0.3, 0), 3.6, 3.7, 0.28, 32, TABLE)
	_mesh(table.commit())
	_glow = _mesh(_halo())
	_glow.visible = false
	_ball = CountryballVisual.new()
	_ball.set_flag(load(world.config["flag"]))
	_ball.upright = not world.config.get("rolls", true)
	_ball.rotation.y = PI
	_ball.translation = HOME
	_view.add_child(_ball)
	AvatarLibrary.apply(_ball, world.look_of(second))
	_pot = _mesh(null)
	_glass = MeshInstance.new()
	var jug = CylinderMesh.new()
	jug.top_radius = 0.74
	jug.bottom_radius = 0.62
	jug.height = 1.04
	jug.radial_segments = 20
	jug.rings = 1
	var clear = SpatialMaterial.new()
	clear.flags_transparent = true
	clear.flags_unshaded = true
	clear.albedo_color = Color(0.75, 0.92, 1.0, 0.28)
	jug.material = clear
	_glass.mesh = jug
	_glass.translation.y = 0.9
	_pot.add_child(_glass)
	_lid = _mesh(ModelLibrary.get_model("tool_lid", Color.white).mesh)
	_lid.visible = false
	_dish = _mesh(null)
	_dish.visible = false
	_party = _confetti()


func _mesh(mesh):
	var node = MeshInstance.new()
	node.mesh = mesh
	_view.add_child(node)
	return node


## A soft round glow behind the dish that fades into the sky.
func _halo():
	var kit = SurfaceTool.new()
	kit.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings = 10
	for ring in rings:
		for i in 40:
			for corner in [[ring, i], [ring + 1, i + 1], [ring + 1, i], [ring, i], [ring, i + 1], [ring + 1, i + 1]]:
				var far = float(corner[0]) / rings
				kit.add_color(GLOW.linear_interpolate(SKY, smoothstep(0.0, 1.0, far)))
				kit.add_vertex(Vector3(cos(TAU * corner[1] / 40.0), sin(TAU * corner[1] / 40.0), 0) * far * 3.6)
	var light = SpatialMaterial.new()
	light.flags_unshaded = true
	light.vertex_color_use_as_albedo = true
	light.params_cull_mode = SpatialMaterial.CULL_DISABLED
	kit.set_material(light)
	return kit.commit()


func _confetti():
	var burst = CPUParticles.new()
	var piece = QuadMesh.new()
	piece.size = Vector2(0.13, 0.13)
	var paint = SpatialMaterial.new()
	paint.flags_unshaded = true
	paint.vertex_color_use_as_albedo = true
	paint.params_cull_mode = SpatialMaterial.CULL_DISABLED
	piece.material = paint
	burst.mesh = piece
	burst.emitting = false
	burst.one_shot = true
	burst.explosiveness = 0.95
	burst.amount = 70
	burst.lifetime = 2.6
	burst.direction = Vector3.UP
	burst.spread = 65.0
	burst.initial_velocity = 5.5
	burst.initial_velocity_random = 0.6
	burst.gravity = Vector3(0, -5.0, 0)
	burst.angular_velocity = 300.0
	burst.angular_velocity_random = 1.0
	var colors = Gradient.new()
	for i in PARTY.size():
		if i < 2:
			colors.set_offset(i, float(i) / PARTY.size())
			colors.set_color(i, PARTY[i])
		else:
			colors.add_point(float(i) / PARTY.size(), PARTY[i])
	burst.color_initial_ramp = colors
	burst.translation = Vector3(0, 0.8, 0)
	_view.add_child(burst)
	return burst


func use_tool(id: String):
	tool_now = id
	_pot.mesh = ModelLibrary.get_model("tool_" + id, Color.white).mesh
	_glass.visible = id == "blender"
	_shake = 0.3
	_place_all()


## Drops something in; `at_once` when it was there already.
func put(need: String, after = 0.0, at_once = false):
	if _things.has(need):
		return
	var node = _mesh(ModelLibrary.get_model("need_" + need, Color.white).mesh)
	node.set_meta("fall", 1.0 if at_once else -after)
	node.set_meta("landed", at_once)
	node.visible = at_once
	_things[need] = node
	_place_all()
	if not at_once:
		_ball.play_emote("happy")


func take_out(need: String):
	if _things.has(need):
		_things[need].queue_free()
		_things.erase(need)
		_shake = max(_shake, 0.15)
		_place_all()


func _place_all():
	var blender = tool_now == "blender"
	var i = 0
	for need in _things:
		var node = _things[need]
		var bulk = node.mesh.get_aabb()
		var size = (0.5 if blender else 0.8) / max(bulk.size.x, max(bulk.size.y, bulk.size.z))
		node.scale = Vector3.ONE * size
		var middle = bulk.position + bulk.size * 0.5
		var place = (STACK if blender else PLACES)[i % PLACES.size()]
		if _things.size() == 1 and not blender:
			place = Vector3(0, 0, 0.1)
		node.set_meta("home", place + Vector3(-middle.x * size, TOPS[tool_now] - bulk.position.y * size, -middle.z * size))
		node.set_meta("turn", 0.0)
		i += 1


## One stir, toss or whirl.
func stir():
	_shake = 0.55
	_spin += TAU * 0.5
	_ball.play_emote("happy")


## The lid goes on, it rattles, and off it jumps with the dish.
func cover(dish: String):
	_dish.mesh = Foods.mesh(dish)
	_lid.mesh = ModelLibrary.get_model("tool_hood" if tool_now == "oven" else "tool_lid", Color.white).mesh
	_covered = 0.0
	_drum = 0
	_lid.visible = true
	_ball.stop_emote()


func _reveal():
	_open = true
	_covered = -1.0
	_time = 0.0
	_pot.visible = false
	for need in _things:
		_things[need].visible = false
	_dish.visible = true
	_glow.visible = true
	_party.restart()
	_party.emitting = true
	_ball.play_emote("surprised")
	_world.life.sounds.play_at("firework", _world.player.global_translation, 0.25)
	_world.life.sounds.play_at("ding", _world.player.global_translation, 0.6)
	emit_signal("revealed")


func _process(delta: float):
	_time += delta
	_shake = max(_shake - delta, 0.0)
	if _covered >= 0.0:
		_covered += delta
		# Faster and faster, like a drum roll.
		_shake = max(_shake, 0.1 + _covered * 0.22)
		var beat = int(_covered * _covered * 4.0)
		if beat > _drum:
			_drum = beat
			_world.life.sounds.play_at("drum", _world.player.global_translation, 0.3)
		if _covered >= SUSPENSE:
			_reveal()
	_ball.animate(delta, 0.0, false, true)
	if _open:
		_show_dish(delta)
	else:
		_show_pot(delta)


func _show_pot(delta: float):
	var wobble = sin(_time * 34.0) * _shake
	_pot.rotation.z = wobble * 0.13
	_pot.translation = Vector3(0, abs(wobble) * 0.09, 0)
	var turned = _spin * min(delta * 5.0, 1.0)
	_spin -= turned
	for need in _things:
		var node = _things[need]
		var fall = node.get_meta("fall") + delta * 2.6
		node.set_meta("fall", fall)
		node.visible = fall > 0.0
		if fall >= 1.0 and not node.get_meta("landed"):
			node.set_meta("landed", true)
			_shake = max(_shake, 0.28)
			_world.life.sounds.play_at("pop", _world.player.global_translation, 0.4)
		var turn = node.get_meta("turn") + turned
		node.set_meta("turn", turn)
		var home = node.get_meta("home").rotated(Vector3.UP, turn)
		var t = clamp(fall, 0.0, 1.0)
		node.translation = _pot.transform.xform(home) + Vector3(0, 2.4 * (1.0 - t * t) + abs(sin(_time * 17.0 + home.x * 9.0)) * _shake * 0.4, 0)
		node.rotation.y = turn + (1.0 - t) * 4.0
	if _lid.visible:
		var down = clamp(_covered / 0.3, 0.0, 1.0)
		var size = 0.74 if tool_now == "blender" else 1.02
		_lid.scale = Vector3(size, 1.0, size)
		# High enough to hold what is inside.
		_lid.translation = Vector3(0, LID_TOPS[tool_now] + 2.4 * (1.0 - down * down) + abs(wobble) * 0.5, 0)
		_lid.rotation.z = -wobble * 0.35
		if down >= 1.0:
			for need in _things:
				_things[need].visible = false
	var high = 0.25 if tool_now == "blender" else 0.0
	_ball.translation = HOME + Vector3(0, high, 0)
	_camera.look_at_from_position(Vector3(0, 2.75 + high, 4.5), Vector3(0, 0.82 + high, -0.4), Vector3.UP)


## The ball in front, the dish held up high, turning round for everyone to see.
func _show_dish(_delta: float):
	var t = clamp(_time / 0.55, 0.0, 1.0)
	# Beyond its size and back, so that it seems to jump out.
	var grown = t * (1.0 + 0.9 * sin(t * PI) * (1.0 - t) * 1.6)
	var bulk = _dish.mesh.get_aabb()
	var size = 1.75 / max(bulk.size.x, max(bulk.size.y * 1.9, bulk.size.z)) * max(grown, 0.01)
	var middle = bulk.position + bulk.size * 0.5
	# Tipped forward a little, so that one looks into the plate.
	var turn = Basis(Vector3.RIGHT, 0.32) * Basis(Vector3.UP, _time * 0.7)
	_dish.transform = Transform(turn.scaled(Vector3.ONE * size), Vector3(0, lerp(0.7, 1.5, t) + sin(_time * 2.4) * 0.04, 0.1) + turn.xform(Vector3(-middle.x, -bulk.position.y, -middle.z) * size))
	_ball.translation = HOME.linear_interpolate(Vector3.ZERO, t)
	if _ball.emote == "":
		_ball.play_emote("surprised" if int(_time / 2.4) % 3 == 0 else "happy")
	_lid.translation += Vector3(2.4, 5.0 - _time * 9.0, 0.6) * _delta
	_lid.rotation.z -= _delta * 5.0
	_lid.visible = _time < 1.5
	_glow.translation = Vector3(0, 1.5, -3.2)
	_glow.scale = Vector3.ONE * max(t, 0.01) * (1.0 + sin(_time * 1.6) * 0.03)
	_camera.look_at_from_position(Vector3(0, 2.2, 5.9), Vector3(0, 1.3, 0), Vector3.UP)


## A finger or the mouse takes things out again by touching them.
func _gui_input(event):
	if not (event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT) or _covered >= 0.0 or _open:
		return
	var found = ""
	var best = 60.0
	for need in _things:
		var at = _camera.unproject_position(_things[need].global_translation + Vector3(0, 0.2, 0))
		if at.distance_to(event.position) < best:
			best = at.distance_to(event.position)
			found = need
	if found != "":
		accept_event()
		emit_signal("touched", found)
