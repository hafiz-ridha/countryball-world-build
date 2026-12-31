class_name ModelLibrary
extends Reference
## Builds and caches the model for a catalog item. Fronts face +Z.

class Model:
	var mesh
	var solids: Array
const STONE = Color("a9a59b")
const STONE_DARK = Color("7f7c75")
const TEAK = Color("7a4a2a")
const TEAK_DARK = Color("4f2f1c")
const TEAK_LIGHT = Color("a87443")
const PLASTER = Color("f0e6d0")
const GOLD = Color("d9a441")
const LEAF = Color("4f9a45")



## `variant` lists connected sides for road tiles, as a bit mask.
static func get_model(model_id: String, tint: Color, variant = ""):
	var key = model_id + tint.to_html() + variant + ("R" if St.road_network_keeps_right and (variant != "" or "bus" in model_id) else "")
	if St.model_library__cache.has(key):
		return St.model_library__cache[key]
	var model = Model.new()
	model.mesh = Baked.fetch("model " + key)
	if model.mesh != null:
		model.mesh.surface_set_material(0, MeshKit.shared_material())
		model.solids = model.mesh.get_meta("solids")
		St.model_library__cache[key] = model
		return model
	var kit = MeshKit.new()
	match model_id:
		"prayer_hall": PrayerHall.draw(kit, tint)
		"joglo": _joglo(kit, tint)
		"limasan": _limasan(kit, tint)
		"warung": _warung(kit, tint)
		"avenue": _avenue(kit, tint, _mask(variant), false)
		"avenue_cross": _avenue(kit, tint, _mask(variant), true)
		"drive_car", "drive_taxi", "drive_teksi", "drive_motorcycle", "drive_bajaj", "drive_suv", "drive_pickup", "drive_truck", "drive_becak", "drive_bicycle", "drive_bus", "drive_bubble", "drive_ape", "drive_scooter", "drive_tuktuk", "drive_minibus", "drive_kei_truck", "drive_camper", "drive_black_cab", "drive_food_truck", "drive_police_car", "drive_police_car_full", "drive_ambulance", "drive_ambulance_full", "drive_fire_truck":
			load("res://scripts/transportation/vehicle_library.gd").shape(kit, model_id.substr(6), tint)
			var bulk = {"motorcycle": Vector3(0.6, 1.0, 1.7), "becak": Vector3(1.1, 1.2, 2.6), "bajaj": Vector3(1.1, 1.6, 2.2), "bicycle": Vector3(0.4, 1.0, 1.6), "scooter": Vector3(0.5, 1.0, 1.6), "bus": Vector3(1.66, 2.2, 5.3), "minibus": Vector3(1.46, 1.7, 3.5), "ape": Vector3(1.1, 1.4, 2.4), "tuktuk": Vector3(1.2, 1.6, 2.2), "ambulance": Vector3(1.5, 2.0, 3.4), "ambulance_full": Vector3(1.5, 2.0, 3.4), "fire_truck": Vector3(1.6, 1.9, 3.8)}.get(model_id.substr(6), Vector3(1.4, 1.3, 2.9))
			kit.solids.append(AABB(Vector3(-bulk.x * 0.5, 0, -bulk.z * 0.5), bulk))
		"parking": _parking(kit, tint, _mask(variant))
		"bus_stop": _bus_stop(kit, tint)
		"station": _station(kit, tint)
		"signal": _signal(kit)
		"road": _road(kit, tint, false)
		"road_cross": _road(kit, tint, true)
		"sidewalk": _sidewalk(kit, tint)
		"plaza": _paving(kit, tint, 4, 4)
		"walk_long": _paving(kit, tint, 4, 2)
		"rail": _rail(kit)
		"coconut_palm": _coconut_palm(kit, tint)
		"oil_palm": _oil_palm(kit, tint)
		"banyan": _banyan(kit, tint)
		"banana": _banana(kit, tint)
		"rock": _rock(kit, tint)
		"flower_bed": _flower_bed(kit, tint)
		"bench": _bench(kit, tint)
		"street_lamp": _street_lamp(kit, tint)
		"bamboo_fence": _bamboo_fence(kit, tint)
		"water_jar": _water_jar(kit, tint)
		"flagpole": _flagpole(kit)
		"fountain": _fountain(kit, tint)
		"stage": _stage(kit, tint)
		"market_stall": _market_stall(kit, tint)
		_:
			if not (load("res://scripts/architecture/life_models.gd").prop(model_id, kit, tint) or load("res://scripts/architecture/infra_models.gd").build(model_id, kit, tint, variant) or load("res://scripts/architecture/indonesia_models.gd").build(model_id, kit, tint) or load("res://scripts/architecture/malaysia_models.gd").build(model_id, kit, tint) or load("res://scripts/architecture/saudi_models.gd").build(model_id, kit, tint) \
					or load("res://scripts/architecture/landmark_models.gd").build(model_id, kit) \
					or load("res://scripts/architecture/town_models.gd").build(model_id, kit, tint) or load("res://scripts/architecture/town_local.gd").build(model_id, kit, tint) or load("res://scripts/architecture/town_props.gd").build(model_id, kit, tint) or load("res://scripts/architecture/drawn_models.gd").build(model_id, kit, tint)):
				push_error("Unknown model: " + model_id)
				kit.box(Vector3.ZERO, Vector3.ONE, Color.magenta, true)
	model.mesh = kit.commit()
	model.solids = kit.solids
	if St.baking:
		model.mesh.set_meta("solids", kit.solids)
		model.mesh.surface_set_material(0, null)
		Baked.keep("model " + key, model.mesh)
		model.mesh.surface_set_material(0, MeshKit.shared_material())
	St.model_library__cache[key] = model
	return model


## Javanese joglo: open veranda, saka columns on umpak stones, carved gebyok
## front, and the three-pitch roof rising to a steep brunjung.
static func _joglo(k, roof: Color):
	k.box(Vector3.ZERO, Vector3(11.4, 0.2, 9.4), STONE_DARK, true)
	k.box(Vector3(0, 0.2, 0), Vector3(10.8, 0.2, 8.8), Color("b5603f"), true)
	k.box(Vector3(0, 0, 4.75), Vector3(3.0, 0.14, 0.45), STONE, true)

	# House body, set back to leave a deep front veranda.
	k.box(Vector3(0, 0.4, -1.1), Vector3(8.4, 2.7, 5.2), TEAK, true)
	var front: float = 1.5
	for i in 9:
		var x = -4.0 + i
		k.box(Vector3(x, 0.4, front + 0.03), Vector3(0.12, 2.7, 0.1), TEAK_DARK)
	k.box(Vector3(0, 0.4, front + 0.03), Vector3(8.4, 0.25, 0.14), TEAK_DARK)
	k.box(Vector3(0, 2.55, front + 0.03), Vector3(8.4, 0.12, 0.14), TEAK_DARK)
	for i in 8:
		# Carved panels above and below the gebyok rail.
		var x = -3.5 + i
		k.box(Vector3(x, 2.72, front + 0.02), Vector3(0.6, 0.26, 0.08), GOLD)
		if i != 3 and i != 4:
			k.box(Vector3(x, 0.85, front + 0.02), Vector3(0.62, 0.55, 0.08), TEAK_LIGHT)
			k.box(Vector3(x, 1.55, front + 0.02), Vector3(0.62, 0.85, 0.08), MeshKit.window(TEAK_LIGHT) if i % 3 == 0 else TEAK_LIGHT)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 0.5, 0.5, front + 0.04), Vector3(0.84, 2.0, 0.1), TEAK_LIGHT)
		k.box(Vector3(side * 0.5, 0.8, front + 0.07), Vector3(0.5, 0.5, 0.1), TEAK_DARK)
		k.box(Vector3(side * 0.5, 1.5, front + 0.07), Vector3(0.5, 0.75, 0.1), MeshKit.window(TEAK_DARK))
		k.box(Vector3(side * 0.14, 1.35, front + 0.1), Vector3(0.07, 0.16, 0.09), GOLD)
		for z in [-2.4, -0.2]:
			k.box(Vector3(side * 4.22, 1.2, z), Vector3(0.1, 1.2, 1.1), TEAK_DARK)
			k.box(Vector3(side * 4.26, 1.3, z), Vector3(0.08, 1.0, 0.42), TEAK_LIGHT)

	# Veranda columns.
	for x in [-4.9, -2.45, 2.45, 4.9]:
		_saka(k, Vector3(x, 0.4, 3.9), 2.45)
	for z in [-3.9, -1.3, 1.3]:
		_saka(k, Vector3(-4.9, 0.4, z), 2.45)
		_saka(k, Vector3(4.9, 0.4, z), 2.45)
	for z in [-3.9, 3.9]:
		k.box(Vector3(0, 2.72, z), Vector3(10.0, 0.2, 0.2), TEAK_DARK)
	for x in [-4.9, 4.9]:
		k.box(Vector3(x, 2.72, 0), Vector3(0.2, 0.2, 8.0), TEAK_DARK)

	# Roof pitches: emper, penanggap, brunjung.
	k.roof_tier(Vector3(0, 2.7, 0), Vector2(11.8, 9.8), Vector2(8.2, 6.2), 0.75, roof, 3)
	k.roof_tier(Vector3(0, 3.45, 0), Vector2(8.2, 6.2), Vector2(4.8, 2.9), 1.2, roof, 4)
	k.roof_tier(Vector3(0, 4.65, 0), Vector2(4.8, 2.9), Vector2(2.7, 0.12), 2.3, roof, 6)
	var ridge = roof.darkened(0.3)
	k.box(Vector3(0, 6.9, 0), Vector3(2.9, 0.18, 0.26), ridge)
	for side in [-1.0, 1.0]:
		k.frustum(Vector3(side * 1.4, 7.05, 0), Vector2(0.3, 0.2), Vector2(0.05, 0.05), 0.45, ridge)
	k.frustum(Vector3(0, 7.05, 0), Vector2(0.45, 0.24), Vector2(0.06, 0.06), 0.6, GOLD)


static func _saka(k, base: Vector3, height: float):
	k.frustum(base, Vector2(0.46, 0.46), Vector2(0.3, 0.3), 0.25, STONE, true)
	k.box(base + Vector3.UP * 0.25, Vector3(0.22, height - 0.25, 0.22), TEAK)
	k.box(base + Vector3.UP * (height - 0.3), Vector3(0.32, 0.12, 0.32), GOLD)
	k.solids.append(AABB(base - Vector3(0.18, 0, 0.18), Vector3(0.36, height, 0.36)))


## Limasan: long ridge over a hipped roof with a lower front veranda pitch.
static func _limasan(k, roof: Color):
	k.box(Vector3.ZERO, Vector3(9.4, 0.3, 7.4), STONE, true)
	k.box(Vector3(0, 0.3, -0.8), Vector3(8.0, 2.6, 4.8), PLASTER, true)
	k.box(Vector3(0, 0.3, -0.8), Vector3(8.1, 0.45, 4.9), STONE_DARK)
	var front: float = 1.62
	k.box(Vector3(0, 0.3, front), Vector3(1.5, 2.15, 0.12), TEAK_DARK)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 0.35, 0.36, front + 0.05), Vector3(0.62, 1.98, 0.1), TEAK_LIGHT)
		k.box(Vector3(side * 2.5, 1.05, front), Vector3(1.5, 1.3, 0.12), TEAK_DARK)
		for pane in [-0.35, 0.35]:
			k.box(Vector3(side * 2.5 + pane, 1.13, front + 0.05), Vector3(0.6, 1.14, 0.1), MeshKit.window(Color("5f8f86")))
		k.box(Vector3(side * 4.02, 1.05, -0.8), Vector3(0.12, 1.2, 1.4), TEAK_DARK)
	for x in [-4.2, -1.5, 1.5, 4.2]:
		_saka(k, Vector3(x, 0.3, 3.2), 2.3)
	k.box(Vector3(0, 2.5, 3.2), Vector3(8.7, 0.18, 0.18), TEAK_DARK)
	k.roof_tier(Vector3(0, 2.55, 0), Vector2(10.0, 8.0), Vector2(8.2, 5.6), 0.65, roof, 3)
	k.roof_tier(Vector3(0, 3.2, 0), Vector2(8.2, 5.6), Vector2(4.4, 0.12), 2.1, roof, 6)
	k.box(Vector3(0, 5.24, 0), Vector3(4.6, 0.18, 0.26), roof.darkened(0.3))


## Village food stall: wooden counter, snack jars and a striped awning.
static func _warung(k, cloth: Color):
	k.box(Vector3.ZERO, Vector3(3.8, 0.12, 3.4), STONE, true)
	k.box(Vector3(0, 0.12, -1.45), Vector3(3.5, 2.58, 0.12), TEAK_LIGHT, true)
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 1.7, 0.12, -0.55), Vector3(0.12, 2.2, 1.9), TEAK_LIGHT, true)
		k.box(Vector3(side * 1.7, 0.12, 1.4), Vector3(0.12, 2.15, 0.12), TEAK_DARK, true)
	k.box(Vector3(0, 0.12, 0.45), Vector3(3.3, 0.85, 0.6), TEAK, true)
	k.box(Vector3(0, 0.97, 0.45), Vector3(3.5, 0.07, 0.75), TEAK_LIGHT)
	for i in 5:
		var at = Vector3(-1.3 + i * 0.65, 1.04, 0.45)
		k.cylinder(at, 0.15, 0.15, 0.3, 8, [Color("f2c879"), Color("e98d5b"), Color("f4ead2")][i % 3])
		k.cylinder(at + Vector3.UP * 0.3, 0.16, 0.16, 0.06, 8, Color("c33b2e"))
	k.box(Vector3(0, 1.5, -1.3), Vector3(3.2, 0.06, 0.3), TEAK_DARK)
	for i in 8:
		k.box(Vector3(-1.4 + i * 0.4, 1.56, -1.3), Vector3(0.16, 0.3, 0.16), Color("e6b23c") if i % 2 else Color("5a9e6f"))
	# Awning sloping down to the front.
	for i in 10:
		var x = -1.8 + i * 0.4
		var stripe = cloth if i % 2 == 0 else Color("fbf3e0")
		var top: Array = [Vector3(x - 0.2, 2.75, -1.6), Vector3(x + 0.2, 2.75, -1.6),
				Vector3(x + 0.2, 2.25, 1.75), Vector3(x - 0.2, 2.25, 1.75)]
		k.face(top, Vector3(x, 0, 0), stripe)
		k.face(top, Vector3(x, 9, 0), stripe.darkened(0.25))
		var hem: Array = [Vector3(x - 0.2, 2.25, 1.75), Vector3(x + 0.2, 2.25, 1.75), Vector3(x, 1.98, 1.75)]
		k.face(hem, Vector3(x, 2, 0), stripe)
		k.face(hem, Vector3(x, 2, 4), stripe.darkened(0.25))


## Without neighbours a road tile shows as a straight piece running east-west.
static func _mask(variant: String):
	var mask = variant.to_int()
	return mask if mask != 0 else 10


const _SIDES = [Vector3(0, 0, -1), Vector3(1, 0, 0), Vector3(0, 0, 1), Vector3(-1, 0, 0)]
const _PAINT = Color("f4f1e6")
const _KERB = Color("c9c4b8")


## Two-lane road tile, 4 m square. Kerbs close every side without a neighbour.
static func _avenue(k, color: Color, mask: int, crossing: bool):
	if mask in [3, 6, 9, 12]:
		_avenue_bend(k, color, mask)
		return
	k.box(Vector3.ZERO, Vector3(4, 0.05, 4), color)
	_kerbs(k, mask)
	var links: int = 0
	for i in 4:
		links += (mask >> i) & 1
	var straight = mask == 5 or mask == 10
	for i in 4:
		if (mask >> i) & 1 == 0:
			continue
		var side = _SIDES[i]
		var across = Vector3(side.z, 0, -side.x)
		if crossing and straight:
			continue
		if links <= 2:
			k.box(side * 1.0, _flat_size(side, 1.1, 0.12, 0.062), _PAINT)
		elif links >= 3:
			# Stop line across the lane that enters from this side.
			k.box(side * 1.78 - across * (-0.95 if St.road_network_keeps_right else 0.95), _flat_size(across, 1.6, 0.2, 0.062), _PAINT)
	if crossing and straight:
		var along = _SIDES[1] if mask == 10 else _SIDES[0]
		var across = Vector3(along.z, 0, -along.x)
		for i in 7:
			k.box(across * (-1.5 + i * 0.5), _flat_size(along, 2.0, 0.28, 0.062), _PAINT)


## A quarter circle between two sides that meet.
static func _avenue_bend(k, color: Color, mask: int):
	var corner = Vector3.ZERO
	for i in 4:
		if (mask >> i) & 1:
			corner += _SIDES[i] * 2.0
	# A quarter turn from here stays inside the tile.
	var from = atan2(-corner.z, -corner.x) - PI * 0.25
	var infra = load("res://scripts/architecture/infra_models.gd")
	infra.band(k, corner + Vector3.UP * 0.05, 0.12, 4.0, from, from + PI * 0.5, 9, color)
	infra.rim(k, corner, 3.94, 0.12, from, from + PI * 0.5, 9, 0.11, _KERB)
	infra.rim(k, corner, 0.09, 0.12, from, from + PI * 0.5, 3, 0.11, _KERB)
	for i in 3:
		var a = from + (i * 2 + 0.5) * PI / 12.0
		infra.band(k, corner + Vector3.UP * 0.062, 1.94, 2.06, a, a + PI / 12.0, 2, _PAINT)


static func _kerbs(k, mask: int):
	for i in 4:
		if (mask >> i) & 1 == 0:
			var side = _SIDES[i]
			k.box(side * 1.94, _flat_size(Vector3(side.z, 0, side.x), 4.0, 0.12, 0.11), _KERB)
	for x in [-1.94, 1.94]:
		for z in [-1.94, 1.94]:
			k.box(Vector3(x, 0, z), Vector3(0.12, 0.11, 0.12), _KERB)


## Box size that is `length` long in one horizontal direction.
static func _flat_size(direction: Vector3, length: float, thickness: float, height: float):
	return Vector3(length, height, thickness) if abs(direction.x) > 0.5 else Vector3(thickness, height, length)


static func _parking(k, color: Color, mask: int):
	k.box(Vector3.ZERO, Vector3(4, 0.05, 4), color)
	_kerbs(k, mask)
	for x in [-1.5, 1.5]:
		k.box(Vector3(x, 0, 0), Vector3(0.1, 0.062, 3.2), _PAINT)
	# Letter P.
	k.box(Vector3(-0.25, 0, 0.1), Vector3(0.18, 0.062, 1.4), _PAINT)
	k.box(Vector3(0.1, 0, -0.51), Vector3(0.6, 0.062, 0.18), _PAINT)
	k.box(Vector3(0.1, 0, 0.1), Vector3(0.6, 0.062, 0.18), _PAINT)
	k.box(Vector3(0.36, 0, -0.2), Vector3(0.18, 0.062, 0.7), _PAINT)


static func _bus_stop(k, color: Color):
	k.box(Vector3.ZERO, Vector3(3.9, 0.1, 1.9), STONE)
	k.box(Vector3(0, 0.1, -0.85), Vector3(3.6, 2.1, 0.08), Color("9fc4cf"), true)
	for x in [-1.8, 1.8]:
		k.box(Vector3(x, 0.1, -0.85), Vector3(0.12, 2.2, 0.14), color, true)
	k.box(Vector3(0, 2.3, -0.2), Vector3(3.9, 0.12, 1.5), color)
	k.box(Vector3(-0.9, 0.5, -0.62), Vector3(1.6, 0.08, 0.36), TEAK_LIGHT, true)
	k.box(Vector3(1.7, 0.1, 0.8), Vector3(0.07, 2.0, 0.07), STONE_DARK)
	k.box(Vector3(1.7, 2.0, 0.8), Vector3(0.6, 0.6, 0.07), color)
	k.box(Vector3(1.7, 2.12, 0.8), Vector3(0.38, 0.3, 0.1), _PAINT)


## Platform with a canopy on the track side (+Z) and a small hall behind it.
static func _station(k, roof: Color):
	k.box(Vector3.ZERO, Vector3(8, 0.4, 3.9), STONE, true)
	k.box(Vector3(0, 0.4, 1.8), Vector3(8, 0.03, 0.2), Color("f2c230"))
	k.box(Vector3(0, 0.4, -0.95), Vector3(6.0, 2.2, 1.9), PLASTER, true)
	k.box(Vector3(0, 0.4, 0.02), Vector3(1.4, 1.8, 0.08), TEAK_DARK)
	k.box(Vector3(0, 0.4, -1.92), Vector3(1.4, 1.8, 0.08), TEAK_DARK)
	for x in [-2.1, 2.1]:
		k.box(Vector3(x, 1.0, 0.02), Vector3(1.3, 1.0, 0.08), Color("5f8f86"))
		k.box(Vector3(x, 1.0, -1.92), Vector3(1.3, 1.0, 0.08), Color("5f8f86"))
	for x in [-3.6, -1.2, 1.2, 3.6]:
		k.box(Vector3(x, 0.4, 1.3), Vector3(0.14, 2.2, 0.14), TEAK_DARK, true)
	k.roof_tier(Vector3(0, 2.6, 0), Vector2(8.3, 4.0), Vector2(5.0, 0.12), 1.3, roof, 4)
	k.box(Vector3(0, 2.25, 1.55), Vector3(2.6, 0.4, 0.08), Color("23456b"))
	k.box(Vector3(0, 2.37, 1.58), Vector3(2.0, 0.12, 0.08), _PAINT)


static func _signal(k):
	k.box(Vector3.ZERO, Vector3(0.1, 2.0, 0.1), Color("3f4448"))
	k.box(Vector3(0, 2.0, 0), Vector3(0.3, 0.8, 0.2), Color("24262a"))


## Tiles fill one 2 m cell and run along Z.
static func _road(k, color: Color, crossing: bool):
	k.box(Vector3.ZERO, Vector3(2, 0.05, 2), color)
	if crossing:
		for i in 4:
			k.box(Vector3(-0.75 + i * 0.5, 0.05, 0), Vector3(0.26, 0.012, 1.5), Color("f4f1e6"))
	else:
		k.box(Vector3(0, 0.05, 0), Vector3(0.14, 0.012, 1.0), Color("f4f1e6"))


static func _sidewalk(k, color: Color):
	k.box(Vector3.ZERO, Vector3(2, 0.08, 2), color.darkened(0.25))
	for x in 2:
		for z in 2:
			var shade = color if (x + z) % 2 == 0 else color.darkened(0.08)
			k.box(Vector3(x - 0.5, 0.08, z - 0.5), Vector3(0.94, 0.02, 0.94), shade)


## Paving that covers much ground with few pieces.
static func _paving(k, color: Color, w: int, d: int):
	k.box(Vector3.ZERO, Vector3(w, 0.08, d), color.darkened(0.25))
	for x in w:
		for z in d:
			var at = Vector3(x - (w - 1) * 0.5, 0.085, z - (d - 1) * 0.5)
			var shade = color if (x + z) % 2 == 0 else color.darkened(0.08)
			if w == d and (x in [1, 2]) and (z in [1, 2]):
				shade = color.lightened(0.18)
			k.face([at + Vector3(-0.47, 0, -0.47), at + Vector3(0.47, 0, -0.47), at + Vector3(0.47, 0, 0.47), at + Vector3(-0.47, 0, 0.47)], at + Vector3.DOWN, shade)


static func _rail(k):
	k.frustum(Vector3.ZERO, Vector2(2, 2), Vector2(1.8, 2), 0.1, Color("8d867b"), true)
	for i in 3:
		k.box(Vector3(0, 0.1, -0.67 + i * 0.67), Vector3(1.6, 0.06, 0.24), TEAK_DARK)
	for side in [-0.53, 0.53]:
		k.box(Vector3(side, 0.16, 0), Vector3(0.08, 0.1, 2), Color("9aa3ab"))


static func _coconut_palm(k, leaf: Color):
	leaf = MeshKit.foliage(leaf)
	var points: Array = [Vector3.ZERO, Vector3(0.15, 1.7, 0), Vector3(0.45, 3.4, 0), Vector3(0.95, 5.1, 0)]
	for i in 3:
		k.beam(points[i], points[i + 1], 0.34 - i * 0.05, Color("9b7b55") if i % 2 == 0 else Color("8a6b48"))
	var crown = points[3]
	for i in 9:
		var a = TAU * i / 9.0
		var dir = Vector3(cos(a), 0, sin(a))
		var side = Vector3(-dir.z, 0, dir.x) * 0.36
		var mid = crown + dir * 1.15 + Vector3.UP * 0.35
		var tip = crown + dir * 2.3 - Vector3.UP * (0.7 + 0.25 * (i % 2))
		var shade = leaf if i % 2 == 0 else leaf.darkened(0.12)
		# Two folded halves, drawn on both sides.
		for s in [-1.0, 1.0]:
			var edge = mid + side * s - Vector3.UP * 0.14
			for inside in [crown - Vector3.UP * 5.0, crown + Vector3.UP * 8.0]:
				k.face([crown, mid, edge], inside, shade)
				k.face([mid, tip, edge], inside, shade)
	for i in 4:
		var a = TAU * i / 4.0
		k.blob(crown + Vector3(cos(a) * 0.24, -0.18, sin(a) * 0.24), Vector3.ONE * 0.17, Color("8a9a3c"))
	k.solids.append(AABB(Vector3(-0.2, 0, -0.2), Vector3(0.5, 3.0, 0.4)))


## Oil palm: a stout trunk with the stubs of old leaves, a full round crown and
## heavy bunches of orange fruit where the leaves begin.
static func _oil_palm(k, leaf: Color):
	leaf = MeshKit.foliage(leaf)
	var tall = 2.7
	for i in 5:
		var y = tall * i / 5.0
		k.cylinder(Vector3(0, y, 0), 0.4 - i * 0.012, 0.33 - i * 0.012, tall / 5.0, 8, Color("6f5a43") if i % 2 == 0 else Color("5f4c39"))
	for i in 15:
		var a = i * 2.4
		var y = 0.35 + i * 0.15
		var out = Vector3(cos(a), 0, sin(a))
		k.beam(out * 0.3 + Vector3.UP * y, out * 0.52 + Vector3.UP * (y + 0.2), 0.1, Color("8a7350") if i % 2 == 0 else Color("6c7a45"))
	var crown = Vector3(0, tall, 0)
	k.blob(crown, Vector3(0.42, 0.36, 0.42), Color("6c7a45"))
	for ring in 3:
		var count = [9, 7, 5][ring]
		var reach: float = [2.35, 2.0, 1.25][ring]
		var rise: float = [0.55, 1.15, 1.6][ring]
		for i in count:
			var a = TAU * (i + 0.5 * ring) / count
			var dir = Vector3(cos(a), 0, sin(a))
			var side = Vector3(-dir.z, 0, dir.x)
			var mid = crown + dir * reach * 0.5 + Vector3.UP * rise
			var tip = crown + dir * reach + Vector3.UP * (rise * 0.55 - 0.75 + ring * 0.35)
			var shade = leaf.darkened(0.2 - ring * 0.1) if i % 2 == 0 else leaf.darkened(0.12 - ring * 0.06)
			for s in [-1.0, 1.0]:
				var edge = mid + side * s * 0.42 - Vector3.UP * 0.2
				for inside in [crown - Vector3.UP * 6.0, crown + Vector3.UP * 9.0]:
					k.face([crown, mid, edge], inside, shade)
					k.face([mid, tip, edge], inside, shade)
	for i in 5:
		var a = TAU * i / 5.0 + 0.4
		var at = crown + Vector3(cos(a) * 0.46, -0.22, sin(a) * 0.46)
		k.blob(at, Vector3(0.23, 0.28, 0.23), Color("d8572a") if i % 2 == 0 else Color("8f2f22"), 0.16, i)
		k.blob(at + Vector3(cos(a) * 0.08, 0.16, sin(a) * 0.08), Vector3(0.13, 0.12, 0.13), Color("f0962e"), 0.1, i + 7)
	k.solids.append(AABB(Vector3(-0.38, 0, -0.38), Vector3(0.76, tall, 0.76)))


static func _banyan(k, leaf: Color):
	leaf = MeshKit.foliage(leaf)
	var bark = Color("7d6248")
	k.cylinder(Vector3.ZERO, 0.75, 0.42, 2.2, 7, bark)
	for i in 6:
		var a = TAU * i / 6.0 + 0.3
		var dir = Vector3(cos(a), 0, sin(a))
		k.beam(dir * 1.0, dir * 0.4 + Vector3.UP * 1.1, 0.2, bark.darkened(0.1))
		k.beam(dir * 1.7 + Vector3.UP * 1.3, dir * 1.5 + Vector3.UP * 3.0, 0.05, bark)
	k.blob(Vector3(0, 3.6, 0), Vector3(2.3, 1.5, 2.3), leaf, 0.12, 3)
	k.blob(Vector3(1.2, 3.0, 0.5), Vector3(1.4, 0.9, 1.4), leaf.darkened(0.08), 0.12, 4)
	k.blob(Vector3(-1.1, 3.1, -0.6), Vector3(1.4, 1.0, 1.4), leaf.lightened(0.06), 0.12, 5)
	k.solids.append(AABB(Vector3(-0.55, 0, -0.55), Vector3(1.1, 2.4, 1.1)))


static func _banana(k, leaf: Color):
	leaf = MeshKit.foliage(leaf)
	k.cylinder(Vector3.ZERO, 0.17, 0.11, 1.5, 6, Color("a9b56a"))
	var crown = Vector3(0, 1.45, 0)
	for i in 6:
		var a = TAU * i / 6.0
		var dir = Vector3(cos(a), 0, sin(a))
		var side = Vector3(-dir.z, 0, dir.x) * 0.24
		var mid = crown + dir * 0.6 + Vector3.UP * 0.75
		var tip = crown + dir * 1.25 + Vector3.UP * 0.3
		var shade = leaf if i % 2 == 0 else leaf.lightened(0.1)
		for inside in [crown - Vector3.UP * 5.0, crown + Vector3.UP * 8.0]:
			k.face([crown, mid + side, tip, mid - side], inside, shade)
	k.solids.append(AABB(Vector3(-0.15, 0, -0.15), Vector3(0.3, 1.5, 0.3)))


static func _rock(k, color: Color):
	k.blob(Vector3(0, 0.3, 0), Vector3(0.75, 0.55, 0.6), color, 0.18, 7)
	k.blob(Vector3(0.6, 0.15, 0.3), Vector3(0.32, 0.28, 0.3), color.darkened(0.1), 0.15, 9)
	k.solids.append(AABB(Vector3(-0.6, 0, -0.45), Vector3(1.2, 0.65, 0.9)))


static func _flower_bed(k, petals: Color):
	k.box(Vector3.ZERO, Vector3(1.8, 0.2, 0.8), STONE)
	k.box(Vector3(0, 0.2, 0), Vector3(1.64, 0.04, 0.64), Color("6b4a32"))
	for i in 10:
		var at = Vector3(-0.68 + (i % 5) * 0.34, 0.2, -0.16 + (i % 2) * 0.32)
		k.box(at, Vector3(0.05, 0.28, 0.05), LEAF)
		k.blob(at + Vector3.UP * 0.12, Vector3(0.14, 0.09, 0.14), LEAF)
		k.blob(at + Vector3.UP * 0.33, Vector3(0.12, 0.08, 0.12), petals if i % 3 else petals.lightened(0.3))
	k.solids.append(AABB(Vector3(-0.9, 0, -0.4), Vector3(1.8, 0.24, 0.8)))


static func _bench(k, wood: Color):
	for side in [-0.7, 0.7]:
		k.box(Vector3(side, 0, 0), Vector3(0.1, 0.42, 0.5), Color("3f4448"))
		k.box(Vector3(side, 0.42, -0.24), Vector3(0.08, 0.5, 0.08), Color("3f4448"))
	for i in 3:
		k.box(Vector3(0, 0.42, -0.16 + i * 0.17), Vector3(1.8, 0.06, 0.14), wood)
	for i in 2:
		k.box(Vector3(0, 0.6 + i * 0.2, -0.2), Vector3(1.8, 0.14, 0.05), wood)
	k.solids.append(AABB(Vector3(-0.9, 0, -0.28), Vector3(1.8, 0.48, 0.55)))


static func _street_lamp(k, metal: Color):
	k.cylinder(Vector3.ZERO, 0.2, 0.13, 0.35, 8, metal)
	k.cylinder(Vector3(0, 0.35, 0), 0.06, 0.05, 2.5, 6, metal)
	k.box(Vector3(0, 2.55, 0), Vector3(0.9, 0.06, 0.06), metal)
	for side in [-0.42, 0.42]:
		k.frustum(Vector3(side, 2.6, 0), Vector2(0.18, 0.18), Vector2(0.28, 0.28), 0.32, MeshKit.lamp(Color("ffe9a8")), true, true)
		k.frustum(Vector3(side, 2.92, 0), Vector2(0.36, 0.36), Vector2(0.06, 0.06), 0.16, metal, true, true)
	k.solids.append(AABB(Vector3(-0.15, 0, -0.15), Vector3(0.3, 2.9, 0.3)))


static func _bamboo_fence(k, bamboo: Color):
	for i in 9:
		var height = 0.95 + 0.1 * (i % 2)
		k.cylinder(Vector3(-0.92 + i * 0.23, 0, 0), 0.06, 0.055, height, 6, bamboo if i % 2 else bamboo.darkened(0.1))
	for y in [0.28, 0.72]:
		k.box(Vector3(0, y, 0.07), Vector3(2.0, 0.08, 0.06), bamboo.darkened(0.25))
	k.solids.append(AABB(Vector3(-1, 0, -0.1), Vector3(2, 1.05, 0.2)))


## Gentong: clay jar offered to passers-by in front of Javanese homes.
static func _water_jar(k, clay: Color):
	k.cylinder(Vector3.ZERO, 0.26, 0.45, 0.35, 10, clay.darkened(0.1))
	k.cylinder(Vector3(0, 0.35, 0), 0.45, 0.28, 0.35, 10, clay)
	k.cylinder(Vector3(0, 0.7, 0), 0.34, 0.34, 0.08, 10, clay.lightened(0.1))
	k.cylinder(Vector3(0, 0.78, 0), 0.26, 0.26, 0.01, 10, Color("4c93b8"))
	k.solids.append(AABB(Vector3(-0.38, 0, -0.38), Vector3(0.76, 0.78, 0.76)))


static func _flagpole(k):
	k.box(Vector3.ZERO, Vector3(1.4, 0.2, 1.4), STONE, true)
	k.box(Vector3(0, 0.2, 0), Vector3(0.9, 0.2, 0.9), PLASTER, true)
	k.cylinder(Vector3(0, 0.4, 0), 0.06, 0.04, 5.4, 6, Color("e8e8e8"))
	k.blob(Vector3(0, 5.85, 0), Vector3.ONE * 0.1, GOLD)
	k.box(Vector3(0.82, 5.15, 0), Vector3(1.56, 0.52, 0.03), Color("d8222f"))
	k.box(Vector3(0.82, 4.63, 0), Vector3(1.56, 0.52, 0.03), Color("fbf8f1"))
	k.solids.append(AABB(Vector3(-0.1, 0.4, -0.1), Vector3(0.2, 5.4, 0.2)))


static func _fountain(k, stone: Color):
	k.cylinder(Vector3.ZERO, 1.95, 1.95, 0.16, 16, stone.darkened(0.15))
	for i in 16:
		var a = TAU * i / 16.0
		var b = TAU * (i + 1) / 16.0
		k.beam(Vector3(cos(a), 0.34, sin(a)) * Vector3(1.75, 1, 1.75), Vector3(cos(b), 0.34, sin(b)) * Vector3(1.75, 1, 1.75), 0.36, stone)
	k.cylinder(Vector3(0, 0.16, 0), 0.34, 0.2, 1.0, 10, stone)
	k.cylinder(Vector3(0, 1.1, 0), 0.25, 0.85, 0.24, 12, stone.lightened(0.08))
	k.cylinder(Vector3(0, 1.3, 0), 0.13, 0.09, 0.5, 8, stone)
	k.blob(Vector3(0, 1.84, 0), Vector3(0.15, 0.13, 0.15), GOLD)
	k.solids.append(AABB(Vector3(-1.9, 0, -1.4), Vector3(3.8, 0.52, 2.8)))
	k.solids.append(AABB(Vector3(-1.4, 0, -1.9), Vector3(2.8, 0.52, 3.8)))
	k.solids.append(AABB(Vector3(-0.3, 0.5, -0.3), Vector3(0.6, 1.4, 0.6)))


## Panggung: raised stage with a pendopo roof, gongs and drums.
static func _stage(k, roof: Color):
	k.box(Vector3.ZERO, Vector3(5.8, 0.6, 3.8), TEAK, true)
	for i in 9:
		k.box(Vector3(-2.56 + i * 0.64, 0.05, 1.9), Vector3(0.5, 0.48, 0.05), roof if i % 2 else Color("f3e6c8"))
	k.box(Vector3(0, 0.6, 0), Vector3(5.8, 0.06, 3.8), TEAK_LIGHT)
	for x in [-2.6, 2.6]:
		for z in [-1.6, 1.6]:
			_saka(k, Vector3(x, 0.66, z), 2.3)
	k.box(Vector3(0, 0.66, -1.68), Vector3(5.2, 2.2, 0.08), Color("8c2f39"))
	for i in 7:
		k.box(Vector3(-2.25 + i * 0.75, 0.66, -1.62), Vector3(0.1, 2.2, 0.06), GOLD)
	k.roof_tier(Vector3(0, 2.9, 0), Vector2(6.0, 4.0), Vector2(3.4, 1.7), 0.6, roof, 3)
	k.roof_tier(Vector3(0, 3.5, 0), Vector2(3.4, 1.7), Vector2(1.8, 0.1), 1.1, roof, 4)
	for i in 5:
		k.box(Vector3(-2.0 + i, 2.6, 1.7), Vector3(0.07, 0.3, 0.07), TEAK_DARK)
		k.blob(Vector3(-2.0 + i, 2.5, 1.7), Vector3(0.17, 0.2, 0.17), MeshKit.lamp(Color("ff9a4a") if i % 2 else Color("ffd873")))
	# Gong frame, bonang row and a kendang.
	for x in [-1.0, 1.0]:
		k.box(Vector3(x, 0.66, -1.1), Vector3(0.12, 1.5, 0.12), TEAK_DARK)
	k.box(Vector3(0, 2.1, -1.1), Vector3(2.3, 0.14, 0.14), GOLD)
	for x in [-0.45, 0.45]:
		k.xf = Transform(Basis(Vector3.RIGHT, PI * 0.5), Vector3(x, 1.55, -1.1))
		k.cylinder(Vector3.ZERO, 0.38, 0.34, 0.12, 14, Color("b98a2e"))
		k.cylinder(Vector3(0, 0.12, 0), 0.1, 0.07, 0.06, 8, GOLD)
		k.xf = Transform.IDENTITY
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 1.75, 0.66, -0.4), Vector3(0.6, 0.35, 1.5), TEAK_DARK)
		for i in 4:
			k.cylinder(Vector3(side * 1.75, 1.01, -0.95 + i * 0.37), 0.15, 0.12, 0.13, 8, GOLD)
	k.solids.append(AABB(Vector3(-2.7, 0.66, -1.75), Vector3(5.4, 2.2, 0.8)))


## Lapak pasar: produce crates under a canvas roof.
static func _market_stall(k, cloth: Color):
	for x in [-1.75, 1.75]:
		k.box(Vector3(x, 0, -0.7), Vector3(0.09, 2.3, 0.09), TEAK_DARK)
		k.box(Vector3(x, 0, 0.7), Vector3(0.09, 2.0, 0.09), TEAK_DARK)
	k.box(Vector3(0, 0, 0.1), Vector3(3.4, 0.62, 1.1), TEAK_LIGHT, true)
	k.box(Vector3(0, 0.62, 0.1), Vector3(3.6, 0.07, 1.3), TEAK)
	var goods: Array = [Color("d8432f"), Color("f0a62c"), Color("5fa044"), Color("7a3f86")]
	for i in 4:
		var x = -1.3 + i * 0.87
		k.box(Vector3(x, 0.69, 0.1), Vector3(0.78, 0.16, 1.0), Color("c79a5c"))
		for j in 6:
			k.blob(Vector3(x - 0.2 + (j % 2) * 0.4, 0.9, -0.22 + (j / 2) * 0.32), Vector3(0.18, 0.14, 0.15), goods[i], 0.05, i * 7 + j)
	for i in 3:
		k.blob(Vector3(-0.8 + i * 0.8, 1.75, 0.5), Vector3(0.1, 0.24, 0.1), Color("f2cf45"), 0.1, i)
	for i in 9:
		var x = -1.8 + i * 0.45
		var stripe = cloth if i % 2 == 0 else Color("fbf3e0")
		var top: Array = [Vector3(x - 0.2, 2.4, -0.95), Vector3(x + 0.2, 2.4, -0.95), Vector3(x + 0.2, 2.0, 0.95), Vector3(x - 0.2, 2.0, 0.95)]
		k.face(top, Vector3(x, 0, 0), stripe)
		k.face(top, Vector3(x, 9, 0), stripe.darkened(0.25))
	k.blob(Vector3(0, 1.95, 0.2), Vector3(0.12, 0.14, 0.12), MeshKit.lamp(Color("ffe9a8")))
