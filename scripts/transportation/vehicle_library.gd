class_name VehicleLibrary
extends Reference
## Vehicle models. They face -Z, stand on y = 0 and share one material.

const GLASS = Color("2f4a5c")
const TYRE = Color("25262b")
const LIGHT = Color("fff3c4")
const RED = Color("c7352b")
const METAL = Color("aab2b8")



## Adds the model and its Countryball riders to a body.
static func dress(body, type: Dictionary, flag):
	var model = MeshInstance.new()
	model.mesh = _mesh(type["model"], Color(type.get("color", "#ffffff")))
	body.add_child(model)
	if type.get("model") == type.get("car_model"):
		return  # trailers carry no driver
	for seat in type["riders"]:
		var rider = _rider(flag, seat[3])
		rider.translation = Vector3(seat[0], seat[1], seat[2])
		body.add_child(rider)


static func lamp_mesh():
	if St.vehicle_library__lamp == null:
		St.vehicle_library__lamp = SphereMesh.new()
		St.vehicle_library__lamp.radius = 0.1
		St.vehicle_library__lamp.height = 0.2
		St.vehicle_library__lamp.radial_segments = 10
		St.vehicle_library__lamp.rings = 5
	return St.vehicle_library__lamp


static func lamp_material(state: String):
	if not St.vehicle_library__lamp_materials.has(state):
		var material = SpatialMaterial.new()
		material.flags_unshaded = true
		material.albedo_color = {"red": Color("ff3b2f"), "amber": Color("ffc02e"), "green": Color("3df07a")}[state]
		St.vehicle_library__lamp_materials[state] = material
	return St.vehicle_library__lamp_materials[state]


## A bright lamp of any colour, for the roof of a rescue vehicle.
static func flash_material(color: String):
	if not St.vehicle_library__lamp_materials.has(color):
		var material = SpatialMaterial.new()
		material.flags_unshaded = true
		material.albedo_color = Color(color)
		St.vehicle_library__lamp_materials[color] = material
	return St.vehicle_library__lamp_materials[color]


## A small Countryball: flag sphere plus eyes.
static func _rider(flag, radius: float):
	var root = Spatial.new()
	var sphere = SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = 16
	sphere.rings = 8
	var material = SpatialMaterial.new()
	material.albedo_texture = flag
	var ball = MeshInstance.new()
	ball.mesh = sphere
	ball.material_override = material
	root.add_child(ball)
	if St.vehicle_library__rider_eyes == null:
		var k = MeshKit.new()
		for side in [-0.36, 0.36]:
			k.blob(Vector3(side, 0.22, -0.88), Vector3(0.27, 0.31, 0.1), TYRE)
			k.blob(Vector3(side, 0.22, -0.91), Vector3(0.22, 0.26, 0.12), Color.white)
			k.blob(Vector3(side * 0.9, 0.2, -0.98), Vector3(0.11, 0.13, 0.09), TYRE)
		St.vehicle_library__rider_eyes = k.commit()
	var eyes = MeshInstance.new()
	eyes.mesh = St.vehicle_library__rider_eyes
	eyes.scale = Vector3.ONE * radius
	eyes.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	root.add_child(eyes)
	return root


static func _mesh(model: String, color: Color):
	var key = model + color.to_html() + ("R" if St.road_network_keeps_right and "bus" in model else "")
	if not St.vehicle_library__meshes.has(key):
		var mesh = Baked.fetch("vehicle " + key)
		if mesh == null:
			var k = MeshKit.new()
			shape(k, model, color)
			mesh = k.commit()
			if St.baking:
				mesh.surface_set_material(0, null)
				Baked.keep("vehicle " + key, mesh)
		mesh.surface_set_material(0, MeshKit.shared_material())
		St.vehicle_library__meshes[key] = mesh
	return St.vehicle_library__meshes[key]


static func shape(k, model: String, color: Color):
	match model:
		"angkot": _angkot(k, color)
		"bajaj": _bajaj(k, color)
		"becak": _becak(k, color)
		"bus": _bus(k, color)
		"car": _car(k, color, false)
		"taxi": _car(k, color, true)
		"motorcycle": _motorcycle(k, color)
		"krl_cab": _rail_car(k, color, true, Color("d8322a"))
		"krl_car": _rail_car(k, color, false, Color("d8322a"))
		"truck": _truck(k, color)
		"ferry": _ferry(k, color)
		"jukung": _jukung(k, color)
		"plane": _plane(k, color)
		"teksi": _teksi(k, color)
		"sampan": _sampan(k, color)
		"suv": _suv(k, color)
		"pickup": _pickup(k, color)
		"metro_cab": _rail_car(k, color, true, Color("2b6cb0"), false)
		"metro_car": _rail_car(k, color, false, Color("2b6cb0"), false)
		"metro_green_cab": _rail_car(k, color, true, Color("2f8f5b"), false)
		"metro_green_car": _rail_car(k, color, false, Color("2f8f5b"), false)
		"lrt_cab": _rail_car(k, color, true, Color("d0355a"), false)
		"lrt_car": _rail_car(k, color, false, Color("d0355a"), false)
		"mrt_cab": _rail_car(k, color, true, Color("1f8a55"), false)
		"mrt_car": _rail_car(k, color, false, Color("1f8a55"), false)
		"police_car": _police_car(k, Color("f4f4f0"), color)
		"police_car_full": _police_car(k, color, Color("f4f4f0"))
		"ambulance": _ambulance(k, Color("f7f7f4"), color)
		"ambulance_full": _ambulance(k, color, Color("2f8f5b"))
		"fire_truck": _fire_truck(k, color)
		"locomotive": _locomotive(k, color)
		"coach": _rail_car(k, color, false, Color("e2762b"))
		_:
			if not DrawnModels.build(model, k, color):
				push_error("Unknown vehicle: " + model)


static func _wheels(k, x: float, z_positions: Array, radius: float):
	for z in z_positions:
		z = float(z)
		for side in [-1.0, 1.0]:
			_wheel(k, Vector3(side * x, radius, z), radius, 0.16)


static func _wheel(k, at: Vector3, radius: float, thickness: float):
	k.xf = Transform(Basis(Vector3.BACK, PI * 0.5), at)
	k.cylinder(Vector3(0, -thickness * 0.5, 0), radius, radius, thickness, 12, TYRE)
	k.cylinder(Vector3(0, -thickness * 0.5 - 0.01, 0), radius * 0.5, radius * 0.5, thickness + 0.02, 8, METAL)
	k.xf = Transform.IDENTITY


static func _lights(k, x: float, y: float, front: float, back: float):
	for side in [-x, x]:
		side = float(side)
		k.box(Vector3(side, y, front), Vector3(0.22, 0.15, 0.06), MeshKit.lamp(LIGHT))
		k.box(Vector3(side, y, back), Vector3(0.18, 0.15, 0.06), MeshKit.lamp(RED))


## City minivan with an open side door on the kerb side.
static func _angkot(k, c: Color):
	k.box(Vector3(0, 0.28, 0), Vector3(1.4, 0.62, 3.1), c)
	k.frustum(Vector3(0, 0.9, 0.1), Vector2(1.4, 2.8), Vector2(1.24, 2.3), 0.72, c, true)
	k.box(Vector3(0, 1.62, 0.1), Vector3(1.26, 0.06, 2.3), Color.white)
	k.box(Vector3(0, 0.72, 0), Vector3(1.43, 0.12, 3.12), Color.white)
	k.frustum(Vector3(0, 0.98, -0.02), Vector2(1.22, 2.72), Vector2(1.1, 2.32), 0.5, GLASS)
	for side in [-0.68, 0.68]:
		k.box(Vector3(side, 1.0, 0.75), Vector3(0.05, 0.42, 1.1), GLASS)
		k.box(Vector3(side, 1.0, -0.65), Vector3(0.05, 0.42, 0.6), GLASS)
	k.box(Vector3(-0.7, 0.36, 0.05), Vector3(0.04, 1.14, 0.62), Color("3a2f2b"))
	k.box(Vector3(0, 1.68, -0.75), Vector3(0.75, 0.2, 0.12), MeshKit.lamp(Color("ffe27a")))
	_lights(k, 0.5, 0.5, -1.56, 1.56)
	_wheels(k, 0.64, [-1.0, 1.0], 0.29)


## Three-wheeled motor taxi with a canvas roof.
static func _bajaj(k, c: Color):
	k.frustum(Vector3(0, 0.25, -0.75), Vector2(0.7, 0.5), Vector2(1.0, 0.55), 0.65, c, true)
	k.box(Vector3(0, 0.25, 0.3), Vector3(1.2, 0.2, 1.7), c)
	k.box(Vector3(0, 0.45, 1.05), Vector3(1.2, 0.75, 0.2), c)
	for side in [-0.57, 0.57]:
		k.box(Vector3(side, 0.45, 0.65), Vector3(0.06, 0.4, 0.8), c)
		k.box(Vector3(side * 0.86, 0.9, -0.72), Vector3(0.06, 0.75, 0.06), TYRE)
		k.box(Vector3(side, 1.15, 1.08), Vector3(0.06, 0.5, 0.06), TYRE)
	k.box(Vector3(0, 0.45, 0.75), Vector3(1.0, 0.25, 0.45), Color("4a3a33"))
	k.frustum(Vector3(0, 1.62, 0.2), Vector2(1.24, 1.98), Vector2(1.0, 1.6), 0.16, Color("33353b"), true, true)
	k.box(Vector3(0, 0.62, -1.04), Vector3(0.2, 0.18, 0.08), MeshKit.lamp(LIGHT))
	_wheel(k, Vector3(0, 0.26, -0.85), 0.26, 0.14)
	_wheels(k, 0.56, [0.75], 0.26)


## Pedal rickshaw: passengers in front, driver behind.
static func _becak(k, c: Color):
	k.box(Vector3(0, 0.4, -0.55), Vector3(1.1, 0.14, 0.9), c)
	k.box(Vector3(0, 0.54, -0.2), Vector3(1.1, 0.6, 0.12), c)
	for side in [-0.52, 0.52]:
		k.box(Vector3(side, 0.54, -0.55), Vector3(0.08, 0.3, 0.8), c.darkened(0.15))
		k.beam(Vector3(side, 0.8, -0.2), Vector3(side, 1.62, -0.25), 0.05, METAL)
	k.box(Vector3(0, 0.54, -0.5), Vector3(0.95, 0.12, 0.6), Color("e8d9b0"))
	# Folding hood.
	k.frustum(Vector3(0, 1.6, -0.45), Vector2(1.2, 1.0), Vector2(1.0, 0.7), 0.16, Color("d9b03a"), true, true)
	k.beam(Vector3(0, 0.5, -0.2), Vector3(0, 0.75, 0.75), 0.07, METAL)
	k.beam(Vector3(0, 0.75, 0.75), Vector3(0, 0.36, 1.05), 0.06, METAL)
	k.box(Vector3(0, 0.75, 0.72), Vector3(0.26, 0.08, 0.32), TYRE)
	k.box(Vector3(0, 1.1, 0.1), Vector3(0.8, 0.05, 0.05), METAL)
	k.beam(Vector3(0, 0.7, -0.1), Vector3(0, 1.1, 0.1), 0.05, METAL)
	_wheels(k, 0.6, [-0.5], 0.36)
	_wheel(k, Vector3(0, 0.36, 1.05), 0.36, 0.08)


static func _bus(k, c: Color):
	k.box(Vector3(0, 0.3, 0), Vector3(1.66, 0.85, 5.4), c)
	k.box(Vector3(0, 1.15, 0), Vector3(1.6, 0.8, 5.3), MeshKit.window(GLASS))
	for i in 7:
		k.box(Vector3(0, 1.15, -2.6 + i * 0.87), Vector3(1.64, 0.8, 0.1), Color("f3f1ea"))
	k.box(Vector3(0, 1.95, 0), Vector3(1.66, 0.3, 5.4), Color("f3f1ea"))
	k.box(Vector3(0, 0.78, 0), Vector3(1.69, 0.14, 5.42), Color("f3f1ea"))
	k.box(Vector3(0, 1.1, -2.68), Vector3(1.5, 0.82, 0.08), GLASS)
	k.box(Vector3(0, 2.0, -2.7), Vector3(1.1, 0.2, 0.06), MeshKit.lamp(Color("ffb52e")))
	k.box(Vector3(0, 2.25, 0.6), Vector3(1.0, 0.16, 1.4), METAL)
	for z in [-1.75, 0.5]:
		k.box(Vector3(0.83 if St.road_network_keeps_right else -0.83, 0.4, z), Vector3(0.05, 1.5, 0.7), Color("23313c"))
	_lights(k, 0.6, 0.45, -2.72, 2.72)
	_wheels(k, 0.76, [-1.8, 1.7], 0.36)


static func _car(k, c: Color, taxi: bool):
	k.box(Vector3(0, 0.26, 0), Vector3(1.4, 0.45, 3.0), c)
	k.frustum(Vector3(0, 0.71, 0.2), Vector2(1.32, 2.0), Vector2(1.08, 1.2), 0.55, GLASS)
	k.box(Vector3(0, 1.24, 0.2), Vector3(1.12, 0.07, 1.26), c)
	for side in [-1.0, 1.0]:
		k.beam(Vector3(side * 0.62, 0.71, -0.75), Vector3(side * 0.52, 1.27, -0.38), 0.08, c)
		k.beam(Vector3(side * 0.62, 0.71, 1.15), Vector3(side * 0.52, 1.27, 0.78), 0.08, c)
		k.box(Vector3(side * 0.6, 0.71, 0.2), Vector3(0.08, 0.55, 0.08), c)
	if taxi:
		k.box(Vector3(0, 1.31, 0.2), Vector3(0.5, 0.18, 0.2), MeshKit.lamp(Color("ffe27a")))
	k.box(Vector3(0, 0.26, -1.52), Vector3(1.3, 0.14, 0.08), METAL)
	_lights(k, 0.5, 0.48, -1.51, 1.51)
	_wheels(k, 0.64, [-0.95, 0.95], 0.29)


const BLUE = Color("2f6fd0")


## A blue shield with a star, flat against a side of a car.
static func _shield(k, x: float, y: float, z: float, r: float):
	var side = sign(x)
	var points = []
	for p in [[-0.8, 0.8], [0.8, 0.8], [0.8, -0.1], [0.0, -1.0], [-0.8, -0.1]]:
		points.append(Vector3(x, y + p[1] * r, z + p[0] * r))
	k.face(points, Vector3(x - side, y, z), Color("f2c230"))
	points = []
	for i in 5:
		points.append(Vector3(x + side * 0.012, y + sin(TAU * i / 5.0 + PI * 0.5) * r * 0.45, z + cos(TAU * i / 5.0 + PI * 0.5) * r * 0.45))
	k.face(points, Vector3(x - side, y, z), Color.white)


## A red heart: the sign of care in this game.
static func _heart(k, x: float, y: float, z: float, r: float):
	var side = sign(x)
	var points = []
	for p in [[0.0, -1.0], [0.95, 0.1], [0.85, 0.65], [0.45, 0.85], [0.0, 0.5], [-0.45, 0.85], [-0.85, 0.65], [-0.95, 0.1]]:
		points.append(Vector3(x, y + p[1] * r, z + p[0] * r))
	# Two halves, because the outline turns inwards at the top.
	k.face([points[0], points[1], points[2], points[3], points[4]], Vector3(x - side, y, z), RED)
	k.face([points[4], points[5], points[6], points[7], points[0]], Vector3(x - side, y, z), RED)


static func _light_bar(k, y: float, z: float, wide: float):
	k.box(Vector3(0, y, z), Vector3(wide, 0.07, 0.24), Color("3a3f46"))
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * wide * 0.3, y + 0.07, z), Vector3(wide * 0.36, 0.13, 0.2), MeshKit.lamp(BLUE if side < 0.0 else RED))
	k.box(Vector3(0, y + 0.07, z), Vector3(wide * 0.2, 0.1, 0.18), Color("e8e8e4"))


## Patrol car: `c` is the paint, `band` the broad stripe and the doors.
static func _police_car(k, c: Color, band: Color):
	_car(k, c, false)
	for side in [-0.705, 0.705]:
		k.box(Vector3(side, 0.32, 0.22), Vector3(0.03, 0.36, 1.44), band)
		k.box(Vector3(side, 0.5, -0.98), Vector3(0.03, 0.12, 0.92), band)
		k.box(Vector3(side, 0.5, 1.2), Vector3(0.03, 0.12, 0.5), band)
		_shield(k, side * 1.03, 0.51, 0.2, 0.15)
	k.box(Vector3(0, 0.712, -1.05), Vector3(0.8, 0.02, 0.5), band)
	_light_bar(k, 1.31, 0.2, 0.95)


## Van with a low cab and a high room for the patient behind it.
static func _ambulance(k, c: Color, band: Color):
	k.box(Vector3(0, 0.28, 0), Vector3(1.46, 0.6, 3.4), c)
	k.frustum(Vector3(0, 0.88, -1.02), Vector2(1.4, 1.24), Vector2(1.24, 0.8), 0.62, GLASS)
	k.box(Vector3(0, 1.48, -0.98), Vector3(1.28, 0.07, 0.84), c)
	for side in [-1.0, 1.0]:
		k.beam(Vector3(side * 0.67, 0.88, -1.6), Vector3(side * 0.6, 1.5, -1.38), 0.08, c)
	k.box(Vector3(0, 0.88, 0.62), Vector3(1.5, 1.14, 2.16), c)
	k.box(Vector3(0, 2.02, 0.62), Vector3(1.42, 0.06, 2.08), c.darkened(0.06))
	for side in [-0.755, 0.755]:
		k.box(Vector3(side, 0.92, 0.62), Vector3(0.02, 0.2, 2.16), band)
		for i in 5:
			k.box(Vector3(side * 1.004, 0.66, -0.3 + i * 0.45), Vector3(0.02, 0.18, 0.22), band)
		_heart(k, side * 1.03, 1.52, 0.7, 0.27)
		k.box(Vector3(side * 0.985, 1.36, -0.24), Vector3(0.03, 0.42, 0.34), MeshKit.window(GLASS))
	for side in [-0.735, 0.735]:
		k.box(Vector3(side, 0.62, -1.05), Vector3(0.02, 0.2, 1.16), band)
	# Doors at the back.
	k.box(Vector3(0, 0.5, 1.71), Vector3(0.04, 1.4, 0.03), Color("8a9096"))
	for side in [-0.34, 0.34]:
		k.box(Vector3(side, 1.4, 1.71), Vector3(0.44, 0.38, 0.03), GLASS)
	k.box(Vector3(0, 0.28, -1.72), Vector3(1.3, 0.14, 0.08), METAL)
	_lights(k, 0.52, 0.56, -1.71, 1.72)
	_light_bar(k, 1.54, -0.98, 1.0)
	_wheels(k, 0.67, [-1.08, 1.02], 0.31)


## Fire engine with a ladder on its back and hoses at the sides.
static func _fire_truck(k, c: Color):
	k.box(Vector3(0, 0.34, 0), Vector3(1.4, 0.2, 3.8), TYRE)
	k.box(Vector3(0, 0.46, -1.3), Vector3(1.56, 0.66, 1.2), c)
	k.frustum(Vector3(0, 1.12, -1.28), Vector2(1.52, 1.14), Vector2(1.44, 0.94), 0.6, GLASS)
	for side in [-1.0, 1.0]:
		k.beam(Vector3(side * 0.73, 1.12, -1.82), Vector3(side * 0.69, 1.74, -1.72), 0.09, c)
		k.beam(Vector3(side * 0.73, 1.12, -0.74), Vector3(side * 0.69, 1.74, -0.82), 0.09, c)
	k.box(Vector3(0, 1.72, -1.28), Vector3(1.52, 0.08, 1.02), c)
	k.box(Vector3(0, 0.54, 0.62), Vector3(1.56, 1.12, 2.5), c)
	k.box(Vector3(0, 0.62, 0), Vector3(1.6, 0.14, 3.72), Color("f4f4f0"))
	for side in [-0.785, 0.785]:
		# Shutters, a hose on its reel and a dial.
		for z in [0.0, 1.3]:
			k.box(Vector3(side, 0.84, z), Vector3(0.03, 0.66, 0.62), Color("c9ced2"))
			for i in 4:
				k.box(Vector3(side * 1.01, 0.9 + i * 0.16, z), Vector3(0.03, 0.02, 0.6), Color("8a9096"))
		k.xf = Transform(Basis(Vector3.BACK, PI * 0.5), Vector3(side * 1.03, 1.18, 0.66))
		k.cylinder(Vector3(0, -0.04, 0), 0.27, 0.27, 0.08, 12, Color("e8c84a"))
		k.cylinder(Vector3(0, -0.05, 0), 0.11, 0.11, 0.1, 8, TYRE)
		k.xf = Transform.IDENTITY
	# The ladder, resting on the roof of the cab.
	for side in [-0.24, 0.24]:
		k.beam(Vector3(side, 1.78, 1.8), Vector3(side, 2.02, -1.7), 0.07, METAL)
	for i in 9:
		var t = i / 8.0
		k.beam(Vector3(-0.24, lerp(1.8, 2.0, t), lerp(1.7, -1.6, t)), Vector3(0.24, lerp(1.8, 2.0, t), lerp(1.7, -1.6, t)), 0.05, METAL)
	k.box(Vector3(0, 1.66, 1.4), Vector3(0.6, 0.12, 0.3), TYRE)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 0.52, 1.76, -1.28), Vector3(0.34, 0.16, 0.24), MeshKit.lamp(BLUE if side < 0.0 else RED))
	k.box(Vector3(0, 0.36, -1.92), Vector3(1.5, 0.18, 0.1), METAL)
	_lights(k, 0.58, 0.62, -1.91, 1.89)
	_wheels(k, 0.7, [-1.2, 1.12], 0.36)


static func _motorcycle(k, c: Color):
	_wheel(k, Vector3(0, 0.3, -0.62), 0.3, 0.11)
	_wheel(k, Vector3(0, 0.3, 0.62), 0.3, 0.13)
	k.box(Vector3(0, 0.36, 0.1), Vector3(0.26, 0.3, 0.8), c)
	k.box(Vector3(0, 0.66, 0.3), Vector3(0.28, 0.09, 0.75), TYRE)
	k.frustum(Vector3(0, 0.35, -0.45), Vector2(0.4, 0.14), Vector2(0.3, 0.1), 0.6, c, true)
	k.beam(Vector3(0, 0.3, -0.62), Vector3(0, 0.98, -0.42), 0.07, METAL)
	k.box(Vector3(0, 0.98, -0.42), Vector3(0.62, 0.05, 0.05), TYRE)
	k.box(Vector3(0, 0.82, -0.54), Vector3(0.16, 0.13, 0.08), MeshKit.lamp(LIGHT))
	k.box(Vector3(0, 0.55, 0.72), Vector3(0.14, 0.09, 0.06), MeshKit.lamp(RED))


static func _bogies(k):
	k.box(Vector3(0, 0.12, 0), Vector3(1.3, 0.3, 4.6), Color("3b3e44"))
	_wheels(k, 0.53, [-1.9, -1.2, 1.2, 1.9], 0.24)


static func _rail_car(k, c: Color, cab: bool, stripe: Color, overhead_wire = true):
	_bogies(k)
	k.box(Vector3(0, 0.4, 0), Vector3(1.66, 1.9, 5.2), c)
	k.frustum(Vector3(0, 2.3, 0), Vector2(1.66, 5.2), Vector2(1.2, 5.0), 0.22, METAL, true)
	k.box(Vector3(0, 0.72, 0), Vector3(1.69, 0.2, 5.21), stripe)
	k.box(Vector3(0, 2.05, 0), Vector3(1.69, 0.12, 5.21), stripe.linear_interpolate(Color("f2c230"), 0.6))
	for side in [-0.83, 0.83]:
		for z in [-1.6, 0.0, 1.6]:
			k.box(Vector3(side, 1.2, z), Vector3(0.05, 0.7, 0.8), MeshKit.window(GLASS))
		for z in [-0.8, 0.8]:
			k.box(Vector3(side, 0.5, z), Vector3(0.05, 1.5, 0.6), METAL)
	if cab:
		k.box(Vector3(0, 1.15, -2.6), Vector3(1.4, 0.8, 0.06), GLASS)
		k.box(Vector3(0, 0.42, -2.62), Vector3(1.5, 0.55, 0.06), stripe)
		k.box(Vector3(0, 2.02, -2.62), Vector3(0.8, 0.18, 0.06), MeshKit.lamp(Color("ffb52e")))
		_lights(k, 0.55, 0.6, -2.66, 2.62)
		if not overhead_wire:
			return
		# Pantograph.
		k.beam(Vector3(0, 2.52, 0.5), Vector3(0, 2.95, 0.0), 0.05, TYRE)
		k.beam(Vector3(0, 2.95, 0.0), Vector3(0, 3.2, 0.5), 0.05, TYRE)
		k.box(Vector3(0, 3.2, 0.5), Vector3(1.1, 0.05, 0.08), TYRE)


static func _locomotive(k, c: Color):
	_bogies(k)
	k.box(Vector3(0, 0.4, 0), Vector3(1.66, 0.25, 5.2), Color("d8322a"))
	k.box(Vector3(0, 0.65, 0.7), Vector3(1.2, 1.35, 3.7), c)
	k.box(Vector3(0, 0.65, -1.75), Vector3(1.6, 1.75, 1.4), c)
	k.box(Vector3(0, 1.5, -1.75), Vector3(1.64, 0.55, 1.1), GLASS)
	k.box(Vector3(0, 1.5, -2.46), Vector3(1.3, 0.55, 0.05), GLASS)
	k.box(Vector3(0, 2.4, -1.75), Vector3(1.7, 0.1, 1.5), METAL)
	k.box(Vector3(0, 1.0, 0), Vector3(1.63, 0.16, 5.0), Color("e2762b"))
	for i in 4:
		k.box(Vector3(0, 2.0, -0.4 + i * 0.75), Vector3(0.6, 0.08, 0.4), TYRE)
	_lights(k, 0.5, 0.8, -2.5, 2.58)


## Small open truck with a load of vegetables.
static func _truck(k, c: Color):
	k.xf = Transform(U.scale_basis(Vector3(1, 1, 0.79)), Vector3.ZERO)
	k.box(Vector3(0, 0.36, 0), Vector3(1.3, 0.18, 3.8), TYRE)
	k.box(Vector3(0, 0.4, -1.4), Vector3(1.5, 0.7, 1.1), c)
	k.frustum(Vector3(0, 1.1, -1.35), Vector2(1.46, 1.0), Vector2(1.3, 0.76), 0.6, GLASS)
	k.box(Vector3(0, 1.7, -1.32), Vector3(1.36, 0.08, 0.86), c)
	k.box(Vector3(0, 0.55, 0.55), Vector3(1.56, 0.12, 2.6), Color("9a6b3f"))
	for side in [-0.75, 0.75]:
		k.box(Vector3(side, 0.67, 0.55), Vector3(0.07, 0.5, 2.6), Color("e2b23c"))
	for z in [-0.72, 1.82]:
		k.box(Vector3(0, 0.67, z), Vector3(1.5, 0.5, 0.07), Color("e2b23c"))
	for i in 9:
		k.blob(Vector3(-0.45 + (i % 3) * 0.45, 0.95, -0.25 + (i / 3) * 0.75), Vector3(0.27, 0.26, 0.32),
				[Color("5a9e4a"), Color("d8693a"), Color("8fc24a")][i % 3], 0.08, i)
	_lights(k, 0.55, 0.5, -1.97, 1.92)
	k.xf = Transform.IDENTITY
	_wheels(k, 0.66, [-0.99, 0.88], 0.32)


## Passenger ferry; y = 0 is the waterline.
static func _ferry(k, c: Color):
	k.xf = Transform(Basis(Vector3.UP, PI), Vector3.ZERO)
	var hull = Color("2f6fa8")
	k.frustum(Vector3(0, -0.5, -0.6), Vector2(2.0, 6.8), Vector2(2.8, 7.8), 1.2, hull, true, true)
	var bow: Array = [Vector3(-1.4, 0.7, 3.3), Vector3(1.4, 0.7, 3.3), Vector3(0, 0.85, 5.0)]
	k.face(bow, Vector3(0, -2, 3), Color("c49a62"))
	for side in [-1.0, 1.0]:
		var plate: Array = [Vector3(side * 1.4, 0.7, 3.3), Vector3(0, 0.85, 5.0), Vector3(0, -0.5, 4.2), Vector3(side * 1.0, -0.5, 2.8)]
		k.face(plate, Vector3(0, 0, 2.5), hull)
	k.box(Vector3(0, 0.55, -0.6), Vector3(2.86, 0.16, 7.84), Color.white)
	k.box(Vector3(0, 0.7, -0.7), Vector3(2.2, 1.0, 5.4), c)
	for i in 6:
		k.box(Vector3(0, 1.0, -2.9 + i * 0.88), Vector3(2.24, 0.42, 0.55), MeshKit.window(GLASS))
	k.box(Vector3(0, 1.7, -0.7), Vector3(2.5, 0.1, 5.8), Color("e2762b"))
	k.box(Vector3(0, 1.8, 1.0), Vector3(1.6, 0.85, 1.3), c)
	k.box(Vector3(0, 2.05, 1.66), Vector3(1.4, 0.42, 0.05), MeshKit.window(GLASS))
	k.cylinder(Vector3(0, 1.8, -1.6), 0.3, 0.26, 1.1, 8, Color("d8322a"))
	k.box(Vector3(0, 2.65, 1.0), Vector3(1.7, 0.08, 1.4), Color("e2762b"))
	k.beam(Vector3(0, 2.7, 0.7), Vector3(0, 3.7, 0.7), 0.06, METAL)
	k.box(Vector3(0, 3.6, 0.7), Vector3(0.14, 0.14, 0.14), MeshKit.lamp(LIGHT))
	k.xf = Transform.IDENTITY


## Jukung: outrigger fishing boat with a striped lateen sail.
static func _jukung(k, c: Color):
	k.frustum(Vector3(0, -0.25, 0), Vector2(0.4, 3.6), Vector2(0.75, 4.4), 0.6, c, false, true)
	k.box(Vector3(0, 0.12, 0), Vector3(0.6, 0.05, 4.0), Color("b98a55"))
	k.beam(Vector3(0, 0.25, -2.1), Vector3(0, 0.8, -2.9), 0.16, Color("f2c230"))
	k.beam(Vector3(0, 0.25, 2.1), Vector3(0, 0.7, 2.7), 0.14, Color("f2c230"))
	for side in [-1.5, 1.5]:
		k.beam(Vector3(side, 0.02, -1.9), Vector3(side, 0.02, 1.9), 0.15, Color("d9c48a"))
	for z in [-0.9, 0.9]:
		k.beam(Vector3(-1.5, 0.1, z), Vector3(0, 0.5, z), 0.07, Color("b98a55"))
		k.beam(Vector3(1.5, 0.1, z), Vector3(0, 0.5, z), 0.07, Color("b98a55"))
	k.beam(Vector3(0, 0.2, -0.6), Vector3(0, 2.6, -0.6), 0.08, Color("b98a55"))
	for i in 5:
		var low = i / 5.0
		var high = (i + 1) / 5.0
		var stripe = Color("f7efdc") if i % 2 else Color("e0683c")
		var cloth: Array = [Vector3(0.1, 0.7, 1.7).linear_interpolate(Vector3(0, 3.5, 0.5), low), Vector3(0.1, 0.7, 1.7).linear_interpolate(Vector3(0, 3.5, 0.5), high),
				Vector3(0.1, 0.9, -1.6).linear_interpolate(Vector3(0, 3.5, 0.5), high), Vector3(0.1, 0.9, -1.6).linear_interpolate(Vector3(0, 3.5, 0.5), low)]
		k.face(cloth, Vector3(-9, 1, 0), stripe)
		k.face(cloth, Vector3(9, 1, 0), stripe.darkened(0.08))


## Airliner in plain colours, no airline.
static func _plane(k, c: Color):
	var keep = k.xf
	k.xf = keep * Transform(Basis(Vector3.RIGHT, -PI * 0.5), Vector3.ZERO)
	k.cylinder(Vector3(0, -6, 0), 0.8, 0.8, 10, 10, c)
	k.cylinder(Vector3(0, 4, 0), 0.8, 0.2, 1.8, 10, c)
	k.cylinder(Vector3(0, -9, 0), 0.25, 0.8, 3, 10, c)
	k.xf = keep
	var red = Color("d8322a")
	for side in [-1.0, 1.0]:
		for part in [[Vector3(0, -0.3, -1.4), Vector3(8, 0.3, 2.2), 2.6, 1.0], [Vector3(0, 0.3, 7.0), Vector3(3, 0.5, 8.4), 1.5, 0.7]]:
			var root: Vector3 = part[0]
			var tip: Vector3 = part[1]
			var wing: Array = [root, root + Vector3(0, 0, part[2]), Vector3(tip.x * side, tip.y, tip.z + float(part[3])), Vector3(tip.x * side, tip.y, tip.z)]
			k.face(wing, root + Vector3.DOWN * 9.0, METAL)
			k.face(wing, root + Vector3.UP * 9.0, METAL.darkened(0.15))
		k.beam(Vector3(side * 2.8, -0.7, -0.9), Vector3(side * 2.8, -0.7, 0.8), 0.7, red)
		k.box(Vector3(side * 8.0, 0.25, 2.5), Vector3(0.25, 0.2, 0.4), MeshKit.lamp(Color("ff5040") if side < 0.0 else Color("50ff70")))
		for i in 9:
			k.box(Vector3(side * 0.78, 0.1, -3.4 + i), Vector3(0.08, 0.24, 0.3), MeshKit.window(GLASS))
		var fin: Array = [Vector3(0, 0.6, 6.4), Vector3(0, 0.4, 8.6), Vector3(0, 3.0, 9.2), Vector3(0, 3.0, 8.2)]
		k.face(fin, Vector3(side * 9.0, 1, 7), red)


## Red Malaysian taxi with a white roof.
static func _teksi(k, c: Color):
	_car(k, c, true)
	k.box(Vector3(0, 1.27, 0.2), Vector3(1.14, 0.06, 1.28), Color.white)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 0.7, 0.5, 0.1), Vector3(0.03, 0.14, 1.9), Color.white)


## Sampan: river boat with a rounded nipah canopy.
static func _sampan(k, c: Color):
	k.frustum(Vector3(0, -0.25, 0), Vector2(0.7, 3.0), Vector2(1.2, 3.9), 0.6, c, false, true)
	k.box(Vector3(0, 0.1, 0), Vector3(1.0, 0.05, 3.5), Color("b98a55"))
	for end in [-1.0, 1.0]:
		k.beam(Vector3(0, 0.25, end * 1.8), Vector3(0, 0.62, end * 2.45), 0.32, c.darkened(0.15))
	k.box(Vector3(0, 0.33, 0), Vector3(1.24, 0.08, 3.9), Color("f2c230"))
	k.box(Vector3(0, 0.36, 0), Vector3(1.0, 0.07, 3.7), Color("b98a55"))
	for i in 6:
		var a = PI * i / 6.0
		var b = PI * (i + 1) / 6.0
		var strip: Array = [Vector3(cos(a) * 0.6, 0.4 + sin(a) * 1.05, -1.35), Vector3(cos(b) * 0.6, 0.4 + sin(b) * 1.05, -1.35),
				Vector3(cos(b) * 0.6, 0.4 + sin(b) * 1.05, 0.35), Vector3(cos(a) * 0.6, 0.4 + sin(a) * 1.05, 0.35)]
		k.face(strip, Vector3(0, 0.4, -0.5), Color("c9a860") if i % 2 else Color("b59450"))
		k.face(strip, Vector3(0, 9.0 * sin((a + b) * 0.5) + 0.4, -0.5) + Vector3(cos((a + b) * 0.5) * 9.0, 0, 0), Color("7d6536"))
	k.beam(Vector3(0.6, 1.0, 1.5), Vector3(0.95, -0.3, 2.3), 0.07, Color("8a5f38"))


## Tall off-roader with a spare wheel on its tail.
static func _suv(k, c: Color):
	k.box(Vector3(0, 0.36, 0), Vector3(1.46, 0.62, 3.0), c)
	k.frustum(Vector3(0, 0.98, 0.35), Vector2(1.38, 2.2), Vector2(1.24, 1.9), 0.58, GLASS)
	k.box(Vector3(0, 1.55, 0.35), Vector3(1.28, 0.08, 1.96), c)
	for side in [-1.0, 1.0]:
		for z in [-0.6, 0.35, 1.3]:
			k.box(Vector3(side * 0.63, 0.98, z), Vector3(0.09, 0.58, 0.1), c)
		k.box(Vector3(side * 0.74, 0.34, 0), Vector3(0.05, 0.08, 1.4), TYRE)
		k.beam(Vector3(side * 0.55, 1.68, -0.4), Vector3(side * 0.55, 1.68, 1.1), 0.05, METAL)
	k.box(Vector3(0, 0.34, -1.52), Vector3(1.4, 0.2, 0.08), METAL)
	k.box(Vector3(0, 0.62, -1.51), Vector3(0.7, 0.2, 0.05), TYRE)
	_lights(k, 0.55, 0.65, -1.51, 1.51)
	_wheels(k, 0.66, [-0.95, 0.95], 0.36)


## Pickup loaded with crates of dates and a palm shoot.
static func _pickup(k, c: Color):
	k.box(Vector3(0, 0.32, 0), Vector3(1.42, 0.42, 3.0), c)
	k.box(Vector3(0, 0.74, -1.05), Vector3(1.4, 0.14, 0.86), c)
	k.frustum(Vector3(0, 0.74, -0.2), Vector2(1.36, 1.1), Vector2(1.16, 0.74), 0.62, GLASS)
	k.box(Vector3(0, 1.34, -0.17), Vector3(1.2, 0.07, 0.8), c)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 0.68, 0.74, 0.92), Vector3(0.07, 0.34, 1.14), c)
	k.box(Vector3(0, 0.74, 1.46), Vector3(1.42, 0.34, 0.07), c)
	for i in 4:
		var at = Vector3(-0.32 + (i % 2) * 0.64, 0.74, 0.65 + (i / 2) * 0.5)
		k.box(at, Vector3(0.54, 0.3, 0.42), Color("b98a55"))
		k.blob(at + Vector3.UP * 0.34, Vector3(0.23, 0.12, 0.18), [Color("6a3a20"), Color("a8591f")][i % 2], 0.1, i)
	for i in 6:
		var a = TAU * i / 6.0
		k.beam(Vector3(0, 1.05, 0.9), Vector3(cos(a) * 0.4, 1.65, 0.9 + sin(a) * 0.4), 0.06, Color("5fa044"))
	_lights(k, 0.52, 0.55, -1.51, 1.51)
	_wheels(k, 0.65, [-0.97, 0.95], 0.33)
