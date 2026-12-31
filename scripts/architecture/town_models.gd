class_name TownModels
extends Reference
## Buildings that every country has, each in the manner of that country. The
## model id is the country and the kind, such as "my_clinic". Fronts face +Z.

const T = preload("res://scripts/architecture/town_kit.gd")


## False when the id is not part of this collection.
static func build(model_id: String, k, tint: Color):
	var parts = model_id.split("_", true, 1)
	if parts.size() < 2 or not (parts[0] in ["id", "my", "sa"] or T.known(parts[0])):
		return false
	var s = T.style(parts[0])
	if s.has("code"):
		St.town_style = s
	var done = _build(parts[1], k, s, tint)
	St.town_style = {}
	return done


static func _build(kind: String, k, s: Dictionary, tint: Color):
	match kind:
		"small_house": _small_house(k, s, tint)
		"family_house": _family_house(k, s, tint)
		"terrace_row": _terrace_row(k, s, tint)
		"modern_villa": _modern_villa(k, s, tint)
		"walkup": _walkup(k, s, tint)
		"tower_flats": _tower_flats(k, s, tint)
		"farmhouse": _farmhouse(k, s, tint)
		"minimarket": _minimarket(k, s, tint)
		"restaurant": _restaurant(k, s, tint)
		"cafe": _cafe(k, s, tint)
		"bakery": _bakery(k, s, tint)
		"market_hall": _market_hall(k, s, tint)
		"mall": _mall(k, s, tint)
		"hotel": _hotel(k, s, tint)
		"inn": _inn(k, s, tint)
		"office_mid": _office_mid(k, s, tint)
		"office_glass": _office_glass(k, s, tint)
		"bookshop": _bookshop(k, s, tint)
		"toyshop": _toyshop(k, s, tint)
		"bank": _bank(k, s, tint)
		"ice_cream": _ice_cream(k, s, tint)
		"school": _school(k, s, tint)
		"kindergarten": _kindergarten(k, s, tint)
		"library": _library(k, s, tint)
		"clinic": _clinic(k, s, tint)
		"hospital": _hospital(k, s, tint)
		"fire_station": _fire_station(k, s, tint)
		"police_post": _police_post(k, s, tint)
		"police_station": _police_station(k, s, tint)
		"city_hall": _city_hall(k, s, tint)
		"community_hall": _community_hall(k, s, tint)
		"post_office": _post_office(k, s, tint)
		"university": _university(k, s, tint)
		"stadium": _stadium(k, s, tint)
		"sports_hall": _sports_hall(k, s, tint)
		"pool": _pool(k, s, tint)
		"playground": _playground(k, tint)
		"museum": _museum(k, s, tint)
		"cinema": _cinema(k, s, tint)
		"ferris_wheel": _ferris_wheel(k, tint)
		"factory": _factory(k, s, tint)
		"warehouse": _warehouse(k, s, tint)
		"workshop": _workshop(k, s, tint)
		"water_tower": _water_tower(k, s, tint)
		"solar_field": _solar_field(k)
		"wind_turbine": _wind_turbine(k)
		"lighthouse": _lighthouse(k, tint)
		"observatory": _observatory(k, s, tint)
		"charging": _charging(k, tint)
		"recycling": _recycling(k, s, tint)
		"basket_court": _basket_court(k, tint)
		"badminton_court": _badminton_court(k, tint)
		"football_pitch": _football_pitch(k, tint)
		"fishing_pond": _fishing_pond(k, s, tint)
		"picnic_garden": _picnic_garden(k, s, tint)
		"bus_terminal": _bus_terminal(k, s, tint)
		"taxi_stand": _taxi_stand(k, tint)
		"ferry_terminal": _ferry_terminal(k, s, tint)
		_: return load("res://scripts/architecture/town_more.gd").build(kind, k, s, tint)
	return true


# --- Homes -------------------------------------------------------------------

static func _small_house(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.6), Vector3(5.0, 2.8, 3.8), s["wall"], 1)
	T.roof(k, s, Vector3(0, 2.8, -0.2), 6.0, 5.6, 1.7, tint)
	T.door(k, -1.2, 1.32, s["trim"])
	T.quad(k, 0, Vector3(0, 0, -0.6), Vector2(2.5, 1.9), 1.1, 0.9, 1.5, 1.2, T.WHITE)
	T.quad(k, 0, Vector3(0, 0, -0.6), Vector2(2.5, 1.9), 1.1, 1.0, 1.3, 1.0, MeshKit.window(T.GLASS), 0.05)
	if s["roof"] != "flat":
		T.columns(k, 2.2, -2.5, 2.5, 3, 0.0, 2.75, s["trim"], 0.09)
	else:
		k.box(Vector3(-1.2, 2.35, 1.8), Vector3(2.0, 0.14, 1.2), s["trim"])
	T.hedge(k, 1.6, 2.6, 2.2, 0.4)


static func _family_house(k, s, tint):
	T.wing(k, Vector3(-1.2, 0, -0.8), Vector3(5.2, 5.8, 5.6), s["wall"], 2)
	T.roof(k, s, Vector3(-1.2, 5.8, -0.8), 6.2, 6.6, 2.0, tint)
	T.door(k, -2.6, 2.06, s["trim"])
	T.balcony(k, -0.6, 3.0, 2.0, 2.6, s["second"])
	# Carport with a room beside it.
	T.wing(k, Vector3(2.6, 0, -2.0), Vector3(2.4, 2.8, 3.2), s["second"], 1, "sash", [0, 3])
	k.box(Vector3(2.6, 2.8, -0.2), Vector3(2.7, 0.18, 6.8), tint.darkened(0.15))
	T.columns(k, 2.9, 1.5, 3.7, 2, 0.0, 2.8, T.WHITE, 0.08)
	T.hedge(k, -2.0, 3.5, 3.6, 0.4)


## Three narrow homes under one roofline, each front its own colour.
static func _terrace_row(k, s, tint):
	var fronts = [s["wall"], s["second"], tint.lightened(0.55)]
	for i in 3:
		var x = (i - 1) * 3.8
		T.wing(k, Vector3(x, 0, -0.8), Vector3(3.74, 5.6, 5.8), fronts[i], 2, "tall", [0, 1, 3])
		T.door(k, x - 0.9, 2.16, [s["trim"], T.BLUE, T.GREEN][i])
		T.quad(k, 0, Vector3(x, 0, -0.8), Vector2(1.87, 2.9), 0.8, 0.8, 1.3, 1.4, MeshKit.window(T.GLASS))
		k.box(Vector3(x, 2.75, 2.6), Vector3(3.5, 0.14, 1.1), tint)
		k.box(Vector3(x + 1.87, 0, 2.7), Vector3(0.14, 1.0, 1.6), T.WHITE)
		if s["roof"] == "flat":
			T.parapet(k, Vector3(x, 5.6, -0.8), 3.7, 5.8, fronts[i].darkened(0.08))
	if s["roof"] != "flat":
		T.gable(k, Vector3(0, 5.6, -0.8), 11.9, 6.8, 1.9, tint, s["wall"])
	for x in [-1.9, 1.9]:
		k.box(Vector3(x, 5.6, -0.8), Vector3(0.2, 2.1 if s["roof"] != "flat" else 0.6, 1.4), T.WHITE)


## Stacked white boxes round a small pool.
static func _modern_villa(k, s, tint):
	var wall = T.WHITE if s["id"] != "sa" else Color("eadfc6")
	T.wing(k, Vector3(-1.4, 0, -2.2), Vector3(6.6, 3.0, 4.6), wall, 1, "grid", [])
	T.wing(k, Vector3(0.4, 3.2, -2.4), Vector3(7.4, 2.8, 4.0), wall.darkened(0.05), 1, "grid", [3])
	k.box(Vector3(0.4, 3.0, -2.2), Vector3(7.8, 0.2, 4.8), tint)
	k.box(Vector3(0.4, 6.0, -2.4), Vector3(7.8, 0.22, 4.4), tint)
	for y in 5:
		k.box(Vector3(-3.4, 3.3 + y * 0.5, -0.34), Vector3(0.9, 0.3, 0.1), T.WOOD)
	T.door(k, -3.6, 0.12, T.WOOD)
	k.box(Vector3(3.2, 0, -0.6), Vector3(0.3, 3.0, 0.3), T.DARK, true)
	k.box(Vector3(0.9, 0, 2.7), Vector3(6.6, 0.14, 3.6), Color("d9cfb8"))
	k.box(Vector3(0.9, 0.05, 2.7), Vector3(5.2, 0.14, 2.3), Color("58b9c9"))
	T.tree(k, -3.9, 3.4, 3.4, s)
	T.hedge(k, -3.4, 4.6, 2.4, 0.4)


static func _walkup(k, s, tint):
	var wall = s["second"]
	T.wing(k, Vector3(0, 0, -0.8), Vector3(9.2, 11.6, 5.4), wall, 4, "sash", [0])
	for f in range(1, 4):
		for x in [-3.0, 3.0]:
			T.balcony(k, x, f * 2.9, 1.9, 2.3, tint)
	# Open staircase in the middle.
	k.box(Vector3(0, 0, 2.1), Vector3(2.0, 12.4, 0.5), tint, true)
	for f in 4:
		T.quad(k, 0, Vector3(0, 0, 2.1), Vector2(1, 0.25), 0, f * 2.9 + 1.0, 1.3, 1.3, MeshKit.window(T.GLASS))
	T.door(k, 0, 2.4, s["trim"], true)
	if s["roof"] == "flat":
		T.parapet(k, Vector3(0, 11.6, -0.8), 9.2, 5.4, wall)
	else:
		T.hip(k, Vector3(0, 11.6, -0.8), 10.2, 6.4, 1.8, tint)
	T.hedge(k, -3.2, 3.5, 2.6, 0.4)
	T.hedge(k, 3.2, 3.5, 2.6, 0.4)


## Tall flats in three steps, with gardens on the setbacks.
static func _tower_flats(k, s, tint):
	var wall = s["wall"]
	T.wing(k, Vector3(0, 0, 0), Vector3(9.4, 6.0, 9.4), wall.darkened(0.08), 2, "grid", [0])
	T.shopfront(k, 0, 4.76, 6.4, tint)
	T.wing(k, Vector3(-0.6, 6.0, -0.6), Vector3(7.2, 21.0, 7.2), wall, 7, "tall", [])
	T.wing(k, Vector3(-1.2, 27.0, -1.2), Vector3(4.8, 9.0, 4.8), wall.lightened(0.1), 3, "tall", [])
	for f in 7:
		k.box(Vector3(-0.6, 6.0 + f * 3.0, 3.1), Vector3(3.0, 0.9, 0.7), tint)
		k.box(Vector3(3.1, 6.0 + f * 3.0, -0.6), Vector3(0.7, 0.9, 3.0), tint)
	T.deck(k, Vector3(-1.2, 36.0, -1.2), 4.8, 4.8, tint)
	for at in [Vector3(3.8, 6.0, 3.8), Vector3(-3.6, 6.0, 3.8), Vector3(1.9, 27.0, 1.6)]:
		k.blob(at + Vector3.UP * 0.7, Vector3(0.8, 0.9, 0.8), MeshKit.foliage(Color("4f9a4c")), 0.1, int(at.x * 3) + 9)
	k.box(Vector3(0, 2.7, 5.2), Vector3(3.4, 0.2, 1.1), tint)


static func _farmhouse(k, s, tint):
	T.wing(k, Vector3(-2.2, 0, -0.6), Vector3(4.4, 2.8, 4.6), s["wall"], 1)
	T.roof(k, s, Vector3(-2.2, 2.8, -0.6), 5.4, 5.6, 1.9, tint)
	T.door(k, -2.2, 1.72, s["trim"])
	# Barn with a hayloft.
	k.box(Vector3(2.4, 0, -0.8), Vector3(3.8, 3.4, 5.2), T.RED.darkened(0.1) if s["id"] != "sa" else Color("b98a58"), true)
	for x in [-0.75, 0.75]:
		k.box(Vector3(2.4 + x, 0, 1.84), Vector3(1.4, 2.5, 0.1), T.WHITE)
		k.beam(Vector3(2.4 + x - 0.6, 0.1, 1.92), Vector3(2.4 + x + 0.6, 2.4, 1.92), 0.12, s["trim"])
	T.gable(k, Vector3(2.4, 3.4, -0.8), 4.4, 6.0, 2.0, tint.darkened(0.2), T.RED.darkened(0.1) if s["id"] != "sa" else Color("b98a58"))
	T.quad(k, 0, Vector3(2.4, 3.5, -0.8), Vector2(1.9, 2.75), 0, 0.2, 0.9, 0.9, T.DARK)
	k.cylinder(Vector3(-4.2, 0, 3.0), 0.55, 0.55, 0.9, 10, Color("e2bf5c"))
	k.cylinder(Vector3(-3.1, 0, 3.2), 0.55, 0.55, 0.9, 10, Color("d6b04e"))
	for i in 6:
		k.box(Vector3(-0.6 + i * 1.0, 0, 3.6), Vector3(0.12, 0.9, 0.12), T.WHITE)
	for y in [0.3, 0.65]:
		k.box(Vector3(1.9, y, 3.6), Vector3(5.2, 0.1, 0.08), T.WHITE)


# --- Shops -------------------------------------------------------------------

static func _minimarket(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.5), Vector3(7.4, 3.4, 4.6), T.WHITE, 1, "none")
	T.shopfront(k, 0, 1.84, 6.8, T.DARK)
	k.box(Vector3(0, 2.75, 2.0), Vector3(7.8, 0.95, 0.5), tint)
	k.box(Vector3(0, 2.75, 2.28), Vector3(7.8, 0.22, 0.06), T.WHITE)
	T.picture(k, "bag", Vector3(-3.0, 3.3, 2.32), 0.32, T.WHITE)
	T.deck(k, Vector3(0, 3.4, -0.5), 7.4, 4.6, tint.darkened(0.1))
	for x in [-3.2, 3.2]:
		k.box(Vector3(x, 0, 2.3), Vector3(0.8, 1.0, 0.5), T.BLUE if x < 0 else T.GREEN, true)
	k.box(Vector3(3.4, 0, 2.75), Vector3(0.14, 5.0, 0.14), T.DARK)
	k.box(Vector3(3.4, 4.4, 2.75), Vector3(1.1, 1.1, 0.2), tint)
	T.picture(k, "bag", Vector3(3.4, 4.95, 2.87), 0.4, T.WHITE)


static func _restaurant(k, s, tint):
	T.wing(k, Vector3(0, 0, -1.6), Vector3(7.2, 3.6, 4.4), s["wall"], 1, "arch" if s["arch"] else "tall")
	T.roof(k, s, Vector3(0, 3.6, -1.6), 8.0, 5.4, 1.9, tint)
	T.shopfront(k, 0, 0.64, 6.4, s["trim"], 2.6)
	T.awning(k, 0, 3.1, 0.7, 7.0, tint)
	T.sign_board(k, 0, 3.25, 0.68, 1.6, 1.1, s["trim"], "fork")
	k.box(Vector3(0, 0, 2.4), Vector3(7.6, 0.08, 2.8), Color("cdb893"))
	for x in [-2.4, 0.0, 2.4]:
		T.table(k, x, 2.7, tint)


## The big cup on the roof tells what is served.
static func _cafe(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.8), Vector3(5.2, 3.2, 3.8), s["second"], 1, "grid", [0])
	T.shopfront(k, 0, 1.14, 4.8, s["trim"])
	k.box(Vector3(0, 3.2, -0.8), Vector3(5.7, 0.3, 4.3), tint)
	T.awning(k, 0, 2.95, 1.2, 5.0, tint, 1.0)
	k.cylinder(Vector3(0, 3.5, -0.4), 1.3, 1.3, 0.12, 14, T.WHITE)
	k.cylinder(Vector3(0, 3.62, -0.4), 0.7, 1.05, 1.3, 14, tint.lightened(0.15))
	k.cylinder(Vector3(0, 4.8, -0.4), 0.95, 0.95, 0.14, 14, Color("6b4226"))
	for i in 5:
		var a = PI * (i / 4.0) - PI * 0.5
		k.blob(Vector3(1.0 + cos(a) * 0.45, 4.3 + sin(a) * 0.42, -0.4), Vector3(0.14, 0.14, 0.14), tint)
	for i in 2:
		k.beam(Vector3(-0.3 + i * 0.6, 5.1, -0.4), Vector3(-0.15 + i * 0.6, 5.9, -0.4), 0.14, T.WHITE)
	T.table(k, -1.6, 2.3, tint)
	T.table(k, 1.6, 2.3, tint)


static func _bakery(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.6), Vector3(5.0, 3.2, 4.0), Color("f4dcc0"), 1)
	T.shopfront(k, 0, 1.44, 4.6, s["trim"])
	T.awning(k, 0, 3.0, 1.5, 4.8, tint)
	if s["roof"] == "flat":
		T.parapet(k, Vector3(0, 3.2, -0.6), 5.0, 4.0, Color("e6c79e"))
	else:
		T.gable(k, Vector3(0, 3.2, -0.6), 5.8, 5.0, 2.2, tint.darkened(0.25), Color("f4dcc0"))
	k.box(Vector3(1.7, 3.2, -1.6), Vector3(0.9, 3.2, 0.9), Color("b5654a"))
	k.box(Vector3(1.7, 6.4, -1.6), Vector3(1.1, 0.25, 1.1), T.STONE)
	# A loaf above the door.
	for i in 4:
		k.blob(Vector3(-0.9 + i * 0.6, 3.75, 1.9), Vector3(0.42, 0.4, 0.42), Color("dda552") if i % 2 else Color("e6b566"))
	k.box(Vector3(-1.9, 0, 2.3), Vector3(0.9, 0.9, 0.5), T.WOOD, true)
	for i in 3:
		k.blob(Vector3(-2.15 + i * 0.25, 1.0, 2.3), Vector3(0.14, 0.12, 0.2), Color("dda552"))


## Long hall with a vaulted roof and stalls under it.
static func _market_hall(k, s, tint):
	k.box(Vector3.ZERO, Vector3(13.6, 0.12, 9.6), Color("cfc6b2"))
	T.arcade(k, 0, 3.9, 13.0, 3.6, 5, s["wall"], 0.0)
	T.arcade(k, 0, -3.9, 13.0, 3.6, 5, s["wall"], 0.0)
	for i in 8:
		var a = PI * i / 8.0
		var b = PI * (i + 1) / 8.0
		var p = Vector3(0, 3.9 + sin(a) * 2.6, cos(a) * 4.4)
		var q = Vector3(0, 3.9 + sin(b) * 2.6, cos(b) * 4.4)
		var strip = [p - Vector3(6.8, 0, 0), p + Vector3(6.8, 0, 0), q + Vector3(6.8, 0, 0), q - Vector3(6.8, 0, 0)]
		k.face(strip, Vector3(0, 0, 0), tint if i % 2 else tint.lightened(0.2))
		k.face(strip, Vector3(0, 30, 0), tint.darkened(0.4))
	for side in [-1.0, 1.0]:
		var fan = []
		for i in 9:
			fan.append(Vector3(side * 6.4, 3.9 + sin(PI * i / 8.0) * 2.45, cos(PI * i / 8.0) * 4.2))
		k.face(fan, Vector3(0, 4, 0), MeshKit.window(Color("9ccad0")))
		k.face(fan, Vector3(side * 20.0, 4, 0), Color("9ccad0"))
	T.sign_board(k, 0, 4.0, 4.3, 2.6, 1.5, s["trim"], "bag")
	var goods = [Color("e8762d"), Color("7fb24a"), Color("d8433b"), Color("f0c43c")]
	for i in 4:
		for z in [-1.6, 1.6]:
			var at = Vector3(-4.6 + i * 3.1, 0.12, z)
			k.box(at, Vector3(2.0, 0.8, 1.0), T.WOOD, true)
			for j in 3:
				k.blob(at + Vector3(-0.6 + j * 0.6, 0.9, 0), Vector3(0.3, 0.2, 0.36), goods[(i + j + int(z)) % 4])


static func _mall(k, s, tint):
	T.wing(k, Vector3(-3.0, 0, -1.4), Vector3(11.4, 9.0, 10.4), s["second"], 3, "band", [0])
	T.wing(k, Vector3(5.6, 0, -2.0), Vector3(6.0, 6.6, 9.0), s["wall"], 2, "band", [0])
	# Round glass entrance between the two blocks.
	k.cylinder(Vector3(2.4, 0, 3.2), 2.9, 2.9, 10.0, 16, MeshKit.window(Color("7fb6c2")))
	k.solids.append(AABB(Vector3(0.0, 0, 1.0), Vector3(4.8, 10.0, 4.4)))
	for y in [0.0, 3.2, 6.4, 9.6]:
		k.cylinder(Vector3(2.4, y, 3.2), 3.0, 3.0, 0.3, 16, tint)
	k.box(Vector3(2.4, 0, 6.05), Vector3(2.2, 2.4, 0.3), T.DARK)
	T.quad(k, 0, Vector3(2.4, 0, 6.05), Vector2(1, 0.15), 0, 0.05, 1.8, 2.2, MeshKit.window(Color("a7d4da")))
	k.frustum(Vector3(2.4, 9.9, 3.2), Vector2(4.2, 4.2), Vector2(0.3, 0.3), 1.8, tint.lightened(0.15))
	for i in 3:
		var x = -7.2 + i * 3.4
		T.quad(k, 0, Vector3(-3.0, 0, -1.4), Vector2(5.7, 5.2), x + 3.0, 0.3, 2.8, 2.4, MeshKit.window(Color("8fc3cc")))
		T.awning(k, x, 3.2, 3.8, 3.0, [tint, T.BLUE, T.GREEN][i], 1.0)
		T.sign_board(k, x, 6.6, 3.85, 2.2, 1.6, [T.RED, T.BLUE, T.GREEN][i], ["bag", "cup", "ball"][i])
	T.deck(k, Vector3(-3.0, 9.0, -1.4), 11.4, 10.4, tint)
	T.deck(k, Vector3(5.6, 6.6, -2.0), 6.0, 9.0, tint.darkened(0.1))
	T.tree(k, 7.0, 4.6, 3.2, s)
	T.tree(k, -7.8, 5.6, 3.2, s)


static func _hotel(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.4), Vector3(11.2, 4.0, 8.4), s["wall"], 1, "arch" if s["arch"] else "tall")
	T.wing(k, Vector3(0, 4.0, -1.2), Vector3(9.4, 18.0, 5.8), s["wall"].lightened(0.15), 6, "arch" if s["arch"] else "sash", [])
	for f in 6:
		for x in [-3.2, 0.0, 3.2]:
			T.balcony(k, x, 4.0 + f * 3.0, 1.7, 1.9, tint)
	if s["roof"] == "flat":
		T.parapet(k, Vector3(0, 22.0, -1.2), 9.4, 5.8, s["wall"])
		for x in [-3.6, 3.6]:
			T.dome(k, Vector3(x, 22.4, -1.2), 1.0, tint)
	else:
		T.hip(k, Vector3(0, 22.0, -1.2), 10.6, 7.0, 2.6, tint)
	T.shopfront(k, 0, 3.84, 7.0, T.DARK, 2.9)
	k.box(Vector3(0, 3.2, 4.4), Vector3(5.4, 0.3, 1.2), tint)
	T.columns(k, 4.7, -2.4, 2.4, 2, 0.0, 3.2, T.WHITE, 0.14)
	T.sign_board(k, 0, 3.5, 4.6, 1.8, 1.2, tint.darkened(0.3), "bed")
	T.hedge(k, -4.6, 4.5, 1.8, 0.6)
	T.hedge(k, 4.6, 4.5, 1.8, 0.6)


## Guest house round a little garden.
static func _inn(k, s, tint):
	T.wing(k, Vector3(0, 0, -2.2), Vector3(9.2, 5.6, 3.2), s["wall"], 2)
	T.roof(k, s, Vector3(0, 5.6, -2.2), 10.0, 4.2, 1.6, tint)
	for side in [-1.0, 1.0]:
		T.wing(k, Vector3(side * 3.5, 0, 1.0), Vector3(2.2, 2.8, 3.2), s["second"], 1)
		T.roof(k, s, Vector3(side * 3.5, 2.8, 1.0), 2.9, 4.0, 1.1, tint)
		T.door(k, side * 3.5, 2.62, s["trim"])
	T.door(k, 0, -0.58, s["trim"], true)
	k.box(Vector3(0, 2.75, 0.0), Vector3(4.6, 0.14, 1.3), s["trim"])
	T.columns(k, 0.5, -2.0, 2.0, 3, 0.0, 2.75, s["trim"], 0.08)
	k.cylinder(Vector3(0, 0, 2.1), 0.8, 0.8, 0.35, 12, T.STONE)
	k.cylinder(Vector3(0, 0.3, 2.1), 0.65, 0.65, 0.08, 12, Color("58b9c9"))
	T.sign_board(k, 0, 3.4, -0.5, 1.6, 1.0, s["trim"], "bed")


## Offices with a rounded corner.
static func _office_mid(k, s, tint):
	T.wing(k, Vector3(-1.0, 0, -1.0), Vector3(7.4, 15.0, 7.4), s["wall"], 5, "band", [0])
	k.cylinder(Vector3(2.5, 0, 2.5), 2.1, 2.1, 16.2, 14, s["second"])
	k.solids.append(AABB(Vector3(0.8, 0, 0.8), Vector3(3.4, 16.0, 3.4)))
	for f in 5:
		k.cylinder(Vector3(2.5, f * 3.0 + 1.0, 2.5), 2.16, 2.16, 1.4, 14, MeshKit.window(T.GLASS))
		k.box(Vector3(-1.0, f * 3.0 + 2.8, -1.0), Vector3(7.7, 0.2, 7.7), tint)
	k.cylinder(Vector3(2.5, 16.2, 2.5), 2.3, 1.6, 0.5, 14, tint)
	T.deck(k, Vector3(-1.0, 15.0, -1.0), 7.4, 7.4, tint)
	T.shopfront(k, -1.8, 2.74, 4.6, T.DARK)
	k.cylinder(Vector3(2.5, 16.7, 2.5), 0.05, 0.04, 3.0, 5, T.DARK)


## Glass tower with a slanted top and a cut along one edge.
static func _office_glass(k, s, tint):
	var pane = MeshKit.window(Color("6fa3b8").linear_interpolate(tint, 0.25))
	T.wing(k, Vector3.ZERO, Vector3(9.0, 4.0, 9.0), s["wall"].darkened(0.1), 1, "none")
	T.shopfront(k, 0, 4.56, 7.6, T.DARK, 3.0)
	k.box(Vector3(0, 4.0, 0), Vector3(7.6, 34.0, 7.6), T.DARK, true)
	var c = Vector3(0, 4.0, 0)
	for side in 4:
		for f in 11:
			for i in 3:
				T.quad(k, side, c, Vector2(3.8, 3.8), (i - 1) * 2.45, f * 3.05 + 0.2, 2.25, 2.75, pane if (f + i * 2 + side) % 4 else pane.lightened(0.18))
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 3.9, 4.0, 3.9), Vector3(0.4, 35.0 + side * 1.4, 0.4), tint)
	var top = [Vector3(-3.8, 38.0, 3.8), Vector3(3.8, 41.6, 3.8), Vector3(3.8, 41.6, -3.8), Vector3(-3.8, 38.0, -3.8)]
	k.face(top, Vector3(0, 30, 0), tint)
	k.face([top[0], top[1], Vector3(3.8, 38, 3.8)], Vector3.UP * 38.0, pane)
	k.face([top[3], top[2], Vector3(3.8, 38, -3.8)], Vector3.UP * 38.0, pane)
	k.face([Vector3(3.8, 38, 3.8), top[1], top[2], Vector3(3.8, 38, -3.8)], Vector3.UP * 38.0, pane)
	k.box(Vector3(0, 3.2, 5.0), Vector3(4.4, 0.24, 1.2), tint)


static func _bookshop(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.7), Vector3(5.0, 5.4, 3.8), tint.lightened(0.5), 2, "tall")
	T.shopfront(k, 0, 1.24, 4.6, tint.darkened(0.3))
	k.box(Vector3(0, 2.7, 1.4), Vector3(5.2, 0.4, 0.4), tint.darkened(0.3))
	k.box(Vector3(0, 5.4, -0.7), Vector3(5.4, 0.25, 4.2), tint.darkened(0.3))
	# An open book as a roof.
	for side in [-1.0, 1.0]:
		var page = [Vector3(0, 5.8, 1.2), Vector3(0, 5.8, -2.4), Vector3(side * 2.4, 7.0, -2.4), Vector3(side * 2.4, 7.0, 1.2)]
		k.face(page, Vector3(0, 0, 0), T.WHITE)
		k.face(page, Vector3(0, 30, 0), tint)
		for i in 4:
			var x = 0.4 + i * 0.45
			k.box(Vector3(side * x, 5.86 + x * 0.5, -0.6), Vector3(0.12, 0.04, 2.6), T.STONE)
	k.box(Vector3(1.8, 0, 2.3), Vector3(1.0, 0.8, 0.6), T.WOOD, true)
	for i in 4:
		k.box(Vector3(1.45 + i * 0.22, 0.8, 2.3), Vector3(0.16, 0.36, 0.42), [T.RED, T.BLUE, T.GREEN, T.GOLD][i])


static func _toyshop(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.8), Vector3(5.2, 3.4, 3.8), Color("f7e3a1"), 1, "sash")
	T.shopfront(k, 0, 1.14, 4.8, tint)
	T.awning(k, 0, 3.1, 1.2, 5.0, tint, 0.9)
	k.box(Vector3(0, 3.4, -0.8), Vector3(5.6, 0.25, 4.2), T.BLUE)
	# Building blocks and a ball on the roof.
	k.box(Vector3(-1.5, 3.65, -0.6), Vector3(1.3, 1.3, 1.3), T.RED)
	k.box(Vector3(-0.1, 3.65, -0.8), Vector3(1.3, 1.3, 1.3), T.GREEN)
	k.box(Vector3(-0.8, 4.95, -0.7), Vector3(1.3, 1.3, 1.3), T.GOLD)
	k.blob(Vector3(1.7, 4.5, -0.6), Vector3(0.85, 0.85, 0.85), T.BLUE.lightened(0.2))
	k.frustum(Vector3(-0.8, 6.25, -0.7), Vector2(1.4, 1.4), Vector2(0.06, 0.06), 1.0, T.RED)
	T.picture(k, "star", Vector3(-1.5, 4.3, 0.08), 0.42, T.WHITE)
	T.picture(k, "ball", Vector3(-0.1, 4.3, -0.12), 0.42, T.WHITE)


static func _bank(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.8), Vector3(7.2, 5.2, 5.2), s["wall"].lightened(0.2), 2, "tall")
	T.columns(k, 2.6, -3.0, 3.0, 5, 0.4, 4.4, T.WHITE, 0.24)
	k.box(Vector3(0, 0, 2.3), Vector3(7.4, 0.4, 1.3), T.STONE, true)
	T.stairs(k, 0, 2.95, 3.0, 3, T.STONE)
	k.box(Vector3(0, 4.8, 0.0), Vector3(7.6, 0.7, 6.4), T.WHITE)
	T.gable(k, Vector3(0, 5.5, 0.0), 6.4, 7.6, 1.6, tint, T.WHITE)
	T.picture(k, "coin", Vector3(0, 6.05, 3.0), 0.5, T.WHITE)
	k.box(Vector3(0, 0.4, 1.86), Vector3(1.8, 2.3, 0.1), T.DARK)
	T.quad(k, 0, Vector3(0, 0.4, 1.86), Vector2(1, 0.05), 0, 0.05, 1.5, 2.1, MeshKit.window(T.GLASS))


static func _ice_cream(k, s, tint):
	k.box(Vector3(0, 0, -0.2), Vector3(2.8, 1.0, 2.4), tint, true)
	k.box(Vector3(0, 1.0, -0.2), Vector3(2.6, 1.3, 2.2), MeshKit.window(Color("bfe3e6")), true)
	for x in [-1.3, 1.3]:
		for z in [-1.3, 0.9]:
			k.box(Vector3(x, 1.0, z), Vector3(0.14, 1.3, 0.14), T.WHITE)
	k.box(Vector3(0, 1.0, 1.1), Vector3(2.9, 0.1, 0.5), T.WHITE)
	T.awning(k, 0, 2.7, 0.9, 3.0, tint, 0.9)
	k.box(Vector3(0, 2.3, -0.2), Vector3(3.0, 0.2, 2.6), T.WHITE)
	k.cylinder(Vector3(0, 2.5, -0.2), 0.12, 0.85, 1.7, 10, Color("e2a45c"))
	k.blob(Vector3(0, 4.6, -0.2), Vector3(1.0, 0.85, 1.0), Color("f6a9c0"))
	k.blob(Vector3(0, 5.5, -0.2), Vector3(0.75, 0.65, 0.75), Color("fff1d0"))
	k.blob(Vector3(0, 6.15, -0.2), Vector3(0.2, 0.2, 0.2), T.RED)


# --- Public ------------------------------------------------------------------

static func _school(k, s, tint):
	T.wing(k, Vector3(0, 0, -3.0), Vector3(15.0, 6.0, 3.4), s["wall"], 2)
	T.roof(k, s, Vector3(0, 6.0, -3.0), 15.8, 4.4, 1.5, tint)
	T.wing(k, Vector3(-6.0, 0, 0.8), Vector3(3.2, 3.0, 4.4), s["second"], 1)
	T.roof(k, s, Vector3(-6.0, 3.0, 0.8), 3.9, 5.2, 1.2, tint)
	# Gallery along the classrooms.
	k.box(Vector3(1.6, 2.9, -0.8), Vector3(11.6, 0.14, 1.2), tint.darkened(0.2))
	T.columns(k, -0.4, -3.8, 7.2, 6, 0.0, 2.9, s["trim"], 0.08)
	k.box(Vector3(0, 0, -1.0), Vector3(2.4, 8.4, 0.8), T.WHITE, true)
	k.box(Vector3(0, 8.4, -1.0), Vector3(2.7, 0.25, 1.1), tint)
	T._disc(k, Vector3(0, 7.2, -0.57), 0.72, T.DARK)
	T._disc(k, Vector3(0, 7.2, -0.55), 0.62, T.WHITE)
	k.box(Vector3(0, 7.2, -0.52), Vector3(0.07, 0.45, 0.03), T.DARK)
	k.box(Vector3(0.14, 7.17, -0.52), Vector3(0.32, 0.07, 0.03), T.DARK)
	T.door(k, 0, -0.56, s["trim"], true)
	T.picture(k, "book", Vector3(0, 5.0, -0.57), 0.6, tint)
	# Yard with painted games.
	k.box(Vector3(2.4, 0, 2.4), Vector3(10.2, 0.05, 4.6), Color("c98a5e"))
	for i in 6:
		k.box(Vector3(-1.6 + i * 0.75, 0.05, 2.2), Vector3(0.62, 0.02, 0.62), [T.GOLD, T.BLUE, T.WHITE][i % 3])
	k.box(Vector3(6.4, 0, 2.6), Vector3(0.1, 6.0, 0.1), T.WHITE)
	T.hedge(k, -5.6, 4.5, 4.0, 0.4)


static func _kindergarten(k, s, tint):
	var paints = [Color("f2b33d"), Color("5fb3a8"), Color("e8776a")]
	for i in 3:
		var x = -3.1 + i * 3.1
		T.wing(k, Vector3(x, 0, -1.4), Vector3(3.0, 2.9, 4.2), paints[i].lightened(0.35), 1, "none", [0])
		k.frustum(Vector3(x, 2.9, -1.4), Vector2(3.5, 4.8), Vector2(0.15, 0.15), 2.0, paints[i], false, true)
		k.blob(Vector3(x, 5.0, -1.4), Vector3(0.24, 0.24, 0.24), T.WHITE)
		T._disc(k, Vector3(x, 1.75, 0.74), 0.62, T.WHITE)
		T._disc(k, Vector3(x, 1.75, 0.76), 0.5, MeshKit.window(T.GLASS))
	T.door(k, 0, 0.72, T.RED, true)
	k.box(Vector3(0, 2.4, 1.2), Vector3(2.6, 0.16, 1.2), tint)
	# Fence like coloured pencils.
	for i in 17:
		var x = -4.6 + i * 0.575
		if abs(x) < 0.9:
			continue
		var paint = [T.RED, T.GOLD, T.GREEN, T.BLUE][i % 4]
		k.box(Vector3(x, 0, 3.6), Vector3(0.24, 0.8, 0.24), paint)
		k.frustum(Vector3(x, 0.8, 3.6), Vector2(0.24, 0.24), Vector2(0.03, 0.03), 0.28, Color("f0d9ae"))
	k.box(Vector3(-3.0, 0, 2.2), Vector3(1.6, 0.25, 1.6), Color("ead29a"))
	k.box(Vector3(3.0, 0, 2.2), Vector3(0.5, 1.3, 0.5), T.BLUE)
	k.beam(Vector3(3.0, 1.3, 2.2), Vector3(1.7, 0.1, 2.2), 0.4, T.GOLD)


static func _library(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.9), Vector3(9.0, 6.6, 5.4), s["wall"], 2, "arch" if s["arch"] else "tall")
	k.box(Vector3(0, 6.6, -0.9), Vector3(9.5, 0.4, 5.9), tint)
	# The front is a shelf of giant books.
	var paints = [T.RED, T.BLUE, T.GOLD, T.GREEN, Color("7a4fa0"), Color("e8776a"), Color("3f7f6b")]
	var x = -4.1
	for i in 11:
		var w = 0.5 + 0.12 * (i * 7 % 3)
		var h = 5.0 + 0.5 * (i * 5 % 4)
		if abs(x + w * 0.5) > 1.1:
			k.box(Vector3(x + w * 0.5, 0, 1.95), Vector3(w - 0.05, h, 0.55), paints[i % 7], true)
			k.box(Vector3(x + w * 0.5, h * 0.75, 2.24), Vector3(w - 0.2, 0.3, 0.05), T.WHITE)
		x += w + 0.08
	k.box(Vector3(0, 0, 1.9), Vector3(2.0, 4.6, 0.4), T.WHITE)
	T.door(k, 0, 2.12, s["trim"], true)
	T.picture(k, "book", Vector3(0, 3.5, 2.14), 0.7, tint)
	T.stairs(k, 0, 2.6, 2.6, 2, T.STONE)
	k.frustum(Vector3(0, 7.0, -0.9), Vector2(3.4, 3.4), Vector2(1.0, 1.0), 1.4, MeshKit.window(Color("8fc3cc")), true)


static func _clinic(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.8), Vector3(7.0, 3.4, 5.0), T.WHITE, 1)
	T.roof(k, s, Vector3(0, 3.4, -0.8), 7.8, 6.0, 1.5, tint)
	T.door(k, 0, 1.76, Color("5fb3a8"), true)
	k.box(Vector3(0, 2.7, 2.4), Vector3(3.2, 0.2, 1.6), tint)
	T.columns(k, 3.0, -1.4, 1.4, 2, 0.0, 2.7, T.WHITE, 0.1)
	T.sign_board(k, 0, 2.95, 3.1, 1.5, 1.3, T.WHITE, "heart")
	k.box(Vector3(2.6, 0, 1.9), Vector3(1.6, 0.45, 0.5), T.WOOD, true)
	T.hedge(k, -2.6, 2.2, 1.8, 0.5)


static func _hospital(k, s, tint):
	var wall = Color("f4f4ee")
	T.wing(k, Vector3(-3.8, 0, -1.4), Vector3(7.6, 15.0, 7.0), wall, 5, "band", [0])
	T.wing(k, Vector3(4.0, 0, -1.4), Vector3(7.4, 9.0, 7.0), wall.darkened(0.04), 3, "band", [0])
	k.box(Vector3(0.1, 0, 0.6), Vector3(2.2, 16.6, 4.0), tint, true)
	T.sign_board(k, 0.1, 13.4, 2.62, 2.0, 2.2, T.WHITE, "heart")
	for f in 4:
		T.quad(k, 0, Vector3(0.1, 0, 0.6), Vector2(1, 2.0), 0, 3.6 + f * 2.4, 1.3, 1.5, MeshKit.window(T.GLASS))
	# Entrance canopy for ambulances.
	k.box(Vector3(0.1, 3.0, 4.0), Vector3(8.0, 0.3, 3.4), tint.lightened(0.15))
	T.columns(k, 5.2, -3.6, 3.8, 3, 0.0, 3.0, T.WHITE, 0.16)
	T.shopfront(k, 0.1, 2.66, 5.0, T.DARK)
	T.sign_board(k, -3.8, 1.0, 2.2, 2.4, 1.4, Color("5fb3a8"), "heart")
	# Helicopter deck.
	k.cylinder(Vector3(4.0, 9.0, -1.4), 3.0, 3.0, 0.5, 16, T.STONE)
	k.cylinder(Vector3(4.0, 9.5, -1.4), 2.5, 2.5, 0.04, 16, T.GREEN.darkened(0.2))
	for side in [-0.7, 0.7]:
		k.box(Vector3(4.0 + side, 9.54, -1.4), Vector3(0.3, 0.03, 2.2), T.WHITE)
	k.box(Vector3(4.0, 9.54, -1.4), Vector3(1.4, 0.03, 0.3), T.WHITE)
	T.deck(k, Vector3(-3.8, 15.0, -1.4), 7.6, 7.0, tint)
	T.hedge(k, -6.0, 4.6, 3.0, 0.6)
	T.hedge(k, 6.2, 4.6, 3.0, 0.6)


static func _fire_station(k, s, tint):
	T.wing(k, Vector3(0.9, 0, -0.6), Vector3(7.2, 5.6, 5.8), T.RED, 2, "sash")
	for i in 2:
		var x = -0.8 + i * 3.4
		k.box(Vector3(x, 0, 2.34), Vector3(2.9, 2.9, 0.08), T.WHITE)
		for y in 5:
			k.box(Vector3(x, 0.08 + y * 0.54, 2.38), Vector3(2.6, 0.46, 0.08), Color("d9d4c8") if y != 3 else MeshKit.window(T.GLASS))
	k.box(Vector3(0.9, 3.0, 2.5), Vector3(7.4, 0.24, 0.6), T.WHITE)
	k.box(Vector3(0.9, 5.6, -0.6), Vector3(7.6, 0.35, 6.2), T.WHITE)
	T.sign_board(k, 0.9, 3.5, 2.35, 1.8, 1.6, T.WHITE, "flame")
	# Hose tower.
	T.wing(k, Vector3(-3.8, 0, -1.2), Vector3(2.0, 10.0, 2.6), T.RED.darkened(0.12), 3, "tall", [0])
	T.roof(k, s, Vector3(-3.8, 10.0, -1.2), 2.7, 3.3, 1.3, tint)
	k.blob(Vector3(-3.8, 9.2, 0.25), Vector3(0.3, 0.3, 0.2), T.GOLD)
	T.door(k, -3.8, 0.14, T.WHITE)
	k.box(Vector3(0.9, 0, 3.2), Vector3(7.2, 0.04, 1.4), Color("8d9094"))


static func _police_post(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.5), Vector3(6.6, 3.2, 3.8), T.WHITE, 1, "tall")
	k.box(Vector3(0, 0, -0.5), Vector3(6.7, 1.0, 3.9), T.BLUE)
	T.roof(k, s, Vector3(0, 3.2, -0.5), 7.4, 4.8, 1.5, tint)
	T.door(k, 0, 1.42, T.BLUE.darkened(0.3), true)
	T.sign_board(k, 0, 2.4, 1.6, 1.4, 1.2, T.BLUE, "shield")
	for x in [-1.6, 1.6]:
		k.cylinder(Vector3(x, 0, 2.2), 0.06, 0.06, 2.2, 6, T.DARK)
		k.blob(Vector3(x, 2.35, 2.2), Vector3(0.2, 0.2, 0.2), MeshKit.lamp(Color("7fc4ff")))
	k.box(Vector3(2.6, 3.4, -0.5), Vector3(0.1, 3.6, 0.1), T.DARK)
	T.hedge(k, -2.6, 2.4, 1.4, 0.4)
	T.hedge(k, 2.6, 2.4, 1.4, 0.4)


## Two storeys of offices with a garage for the patrol car beside them.
static func _police_station(k, s, tint):
	var wall = Color("f4f4ee")
	T.wing(k, Vector3(-1.6, 0, -1.2), Vector3(7.6, 6.0, 5.6), wall, 2, "tall")
	k.box(Vector3(-1.6, 2.86, -1.2), Vector3(7.7, 0.34, 5.7), T.BLUE)
	T.roof(k, s, Vector3(-1.6, 6.0, -1.2), 8.2, 6.2, 1.4, tint)
	# The entrance under its porch, with the shield above.
	k.box(Vector3(-1.6, 2.9, 2.2), Vector3(3.6, 0.22, 1.7), T.BLUE)
	T.columns(k, 2.8, -3.0, -0.2, 2, 0.0, 2.9, T.WHITE, 0.12)
	T.door(k, -1.6, 1.62, T.BLUE.darkened(0.3), true)
	T.sign_board(k, -1.6, 3.7, 1.72, 1.7, 1.6, T.BLUE, "shield")
	# Garage.
	T.wing(k, Vector3(3.9, 0, -1.4), Vector3(3.2, 3.3, 5.2), wall.darkened(0.05), 1, "sash", [0])
	k.box(Vector3(3.9, 3.3, -1.4), Vector3(3.4, 0.24, 5.4), T.BLUE)
	k.box(Vector3(3.9, 0, 1.24), Vector3(2.6, 2.5, 0.08), T.WHITE)
	for y in 5:
		k.box(Vector3(3.9, 0.08 + y * 0.48, 1.28), Vector3(2.36, 0.4, 0.08), Color("c9ced2") if y != 3 else MeshKit.window(T.GLASS))
	k.box(Vector3(3.9, 0, 3.0), Vector3(3.0, 0.04, 3.2), Color("8d9094"))
	for x in [-3.6, 0.4]:
		k.cylinder(Vector3(x, 0, 3.4), 0.06, 0.06, 2.2, 6, T.DARK)
		k.blob(Vector3(x, 2.35, 3.4), Vector3(0.2, 0.2, 0.2), MeshKit.lamp(Color("7fc4ff")))
	k.cylinder(Vector3(3.9, 3.5, -2.8), 0.05, 0.04, 3.4, 6, T.DARK)
	for y in 3:
		k.box(Vector3(3.9, 5.4 + y * 0.5, -2.8), Vector3(1.0 - y * 0.25, 0.05, 0.05), T.DARK)
	T.hedge(k, -4.6, 3.4, 1.6, 0.5)


static func _city_hall(k, s, tint):
	T.wing(k, Vector3(0, 0, -1.6), Vector3(13.0, 6.4, 5.8), s["wall"].lightened(0.15), 2, "arch" if s["arch"] else "tall")
	T.roof(k, s, Vector3(0, 6.4, -1.6), 13.8, 6.6, 1.7, tint)
	k.box(Vector3(0, 0, 1.6), Vector3(6.4, 0.5, 2.8), T.STONE, true)
	T.stairs(k, 0, 3.0, 4.2, 4, T.STONE)
	T.columns(k, 2.6, -2.8, 2.8, 4, 0.5, 5.0, T.WHITE, 0.26)
	k.box(Vector3(0, 5.5, 1.6), Vector3(6.6, 0.6, 2.9), T.WHITE)
	T.door(k, 0, 1.36, s["trim"], true, 0.5)
	match s.get("hall", s["id"]):
		"sa":
			T.arcade(k, 0, 3.0, 6.4, 5.0, 3, s["wall"], 0.5)
			k.box(Vector3(0, 6.1, -1.6), Vector3(4.4, 1.6, 4.4), s["wall"])
			T.dome(k, Vector3(0, 7.7, -1.6), 2.1, tint)
		"my":
			k.box(Vector3(0, 6.1, -0.6), Vector3(2.8, 6.2, 2.8), T.WHITE, true)
			for side in 4:
				var at = Vector3(0, 6.1, -0.6)
				T.quad(k, side, at, Vector2(1.4, 1.4), 0, 3.6, 1.7, 1.7, T.DARK)
				T.quad(k, side, at, Vector2(1.4, 1.4), 0, 3.75, 1.4, 1.4, T.WHITE, 0.05)
				T.quad(k, side, at, Vector2(1.4, 1.4), 0, 4.4, 0.1, 0.62, T.DARK, 0.07)
				T.quad(k, side, at, Vector2(1.4, 1.4), 0.2, 4.4, 0.45, 0.1, T.DARK, 0.07)
			T.dome(k, Vector3(0, 12.3, -0.6), 1.5, tint)
		"temple":
			T.wing(k, Vector3(0, 7.2, -1.6), Vector3(8.0, 2.4, 4.2), s["wall"], 1, "tall", [])
			T.hip(k, Vector3(0, 9.6, -1.6), 9.6, 5.8, 2.0, tint)
		"spire":
			k.box(Vector3(0, 6.1, -0.6), Vector3(2.8, 7.4, 2.8), s["wall"], true)
			for side in 4:
				T.quad(k, side, Vector3(0, 6.1, -0.6), Vector2(1.4, 1.4), 0, 4.9, 1.6, 1.6, T.WHITE)
				T.quad(k, side, Vector3(0, 6.1, -0.6), Vector2(1.4, 1.4), 0, 5.7, 0.1, 0.6, T.DARK, 0.06)
				T.quad(k, side, Vector3(0, 6.1, -0.6), Vector2(1.4, 1.4), 0.2, 5.7, 0.45, 0.1, T.DARK, 0.06)
			k.frustum(Vector3(0, 13.5, -0.6), Vector2(3.2, 3.2), Vector2(0.1, 0.1), 4.2, tint)
			k.frustum(Vector3(0, 17.6, -0.6), Vector2(0.12, 0.12), Vector2(0.02, 0.02), 1.0, T.GOLD)
		_:
			k.box(Vector3(0, 7.2, -1.6), Vector3(4.6, 1.4, 4.0), s["wall"])
			T.hip(k, Vector3(0, 8.6, -1.6), 6.0, 5.4, 1.2, tint)
			k.frustum(Vector3(0, 9.6, -1.6), Vector2(2.4, 2.4), Vector2(0.2, 0.2), 2.4, tint.lightened(0.06))
			k.frustum(Vector3(0, 12.0, -1.6), Vector2(0.3, 0.3), Vector2(0.03, 0.03), 0.9, T.GOLD)
	for side in [-1.0, 1.0]:
		T.tree(k, side * 5.4, 3.4, 3.4, s)
		k.box(Vector3(side * 4.0, 0, 3.8), Vector3(0.1, 6.5, 0.1), T.WHITE)


## Open pavilion where the neighbourhood meets.
static func _community_hall(k, s, tint):
	k.box(Vector3.ZERO, Vector3(11.4, 0.45, 9.0), T.STONE, true)
	T.stairs(k, 0, 4.4, 3.4, 3, T.STONE)
	for z in [-3.8, 3.8]:
		T.columns(k, z, -4.9, 4.9, 5, 0.45, 2.9, s["trim"], 0.16)
	k.box(Vector3(0, 0.45, -3.9), Vector3(10.4, 2.9, 0.2), s["wall"], true)
	if St.town_style.has("top"):
		T.hip(k, Vector3(0, 3.35, 0), 12.0, 9.8, 2.9, tint)
	elif s["id"] == "id":
		k.roof_tier(Vector3(0, 3.35, 0), Vector2(12.0, 9.8), Vector2(7.0, 4.6), 1.1, tint, 3)
		k.roof_tier(Vector3(0, 4.45, 0), Vector2(7.0, 4.6), Vector2(3.4, 0.12), 2.8, tint, 5)
	elif s["id"] == "my":
		T.gable(k, Vector3(0, 3.35, 0), 12.0, 9.8, 2.4, tint, s["wall"])
		T.gable(k, Vector3(0, 5.0, 0), 6.0, 5.4, 2.1, tint.lightened(0.07), s["wall"])
	else:
		k.box(Vector3(0, 3.35, 0), Vector3(11.6, 0.4, 9.2), s["trim"])
		T.parapet(k, Vector3(0, 3.75, 0), 11.4, 9.0, s["wall"])
		k.box(Vector3(0, 3.75, 0), Vector3(5.0, 1.6, 4.0), tint)
		T.parapet(k, Vector3(0, 5.35, 0), 5.0, 4.0, s["wall"])
	for x in [-3.0, 0.0, 3.0]:
		k.box(Vector3(x, 0.45, -1.4), Vector3(2.0, 0.42, 0.5), T.WOOD, true)
	k.box(Vector3(0, 0.45, -3.2), Vector3(4.0, 0.3, 1.0), T.WOOD)
	k.blob(Vector3(0, 3.0, 0), Vector3(0.3, 0.35, 0.3), MeshKit.lamp(Color("ffe2a0")))


static func _post_office(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.5), Vector3(7.0, 3.6, 4.0), Color("f2d9a0") if s["id"] != "sa" else s["wall"], 1)
	T.roof(k, s, Vector3(0, 3.6, -0.5), 7.8, 4.9, 1.6, tint)
	T.shopfront(k, 0, 1.54, 4.4, T.RED.darkened(0.15))
	T.sign_board(k, 0, 2.6, 1.62, 1.9, 1.0, T.RED.darkened(0.1), "mail")
	for x in [-2.7, 2.7]:
		k.cylinder(Vector3(x, 0, 2.2), 0.34, 0.34, 1.2, 10, T.RED)
		k.cylinder(Vector3(x, 1.2, 2.2), 0.38, 0.12, 0.25, 10, T.RED.darkened(0.15))
		k.box(Vector3(x, 0.9, 2.53), Vector3(0.36, 0.08, 0.06), T.DARK)


static func _university(k, s, tint):
	var kind = "arch" if s["arch"] else "tall"
	T.wing(k, Vector3(0, 0, -4.2), Vector3(17.0, 9.0, 3.2), s["wall"], 3, kind)
	for side in [-1.0, 1.0]:
		T.wing(k, Vector3(side * 7.2, 0, 0.4), Vector3(2.8, 6.0, 6.2), s["wall"].lightened(0.1), 2, kind)
		T.roof(k, s, Vector3(side * 7.2, 6.0, 0.4), 3.6, 7.0, 1.3, tint)
	T.roof(k, s, Vector3(0, 9.0, -4.2), 17.8, 4.2, 1.6, tint)
	T.wing(k, Vector3(0, 0, -2.4), Vector3(4.4, 13.0, 3.4), s["second"], 4, kind)
	if s["roof"] == "flat":
		T.dome(k, Vector3(0, 13.0, -2.4), 1.8, tint)
	else:
		k.frustum(Vector3(0, 13.0, -2.4), Vector2(5.2, 4.2), Vector2(0.2, 0.2), 3.6, tint, false, true)
	T.arcade(k, 0, -0.3, 11.0, 3.2, 5, s["second"])
	T.stairs(k, 0, 0.0, 4.0, 3, T.STONE)
	k.box(Vector3(0, 0, 3.0), Vector3(3.0, 0.05, 5.4), Color("cfc6b2"))
	for x in [-3.4, 3.4]:
		T.tree(k, x, 3.0, 3.8, s)
		k.box(Vector3(x, 0, 1.2), Vector3(3.2, 0.06, 1.6), MeshKit.foliage(Color("6fb257")))
	T.picture(k, "book", Vector3(0, 11.2, -0.62), 0.9, tint)


# --- Fun, sights and work ----------------------------------------------------

static func _stadium(k, s, tint):
	k.box(Vector3.ZERO, Vector3(12.0, 0.06, 7.6), Color("5fae4f"))
	for i in 3:
		k.box(Vector3(-4.0 + i * 4.0, 0.06, 0), Vector3(2.0, 0.01, 7.6), Color("6dbb5b"))
	for line in [[0, 0, 0.12, 7.2], [-5.7, 0, 0.12, 7.2], [5.7, 0, 0.12, 7.2], [0, 3.6, 11.5, 0.12], [0, -3.6, 11.5, 0.12]]:
		k.box(Vector3(line[0], 0.07, line[1]), Vector3(line[2], 0.02, line[3]), T.WHITE)
	k.cylinder(Vector3(0, 0.07, 0), 1.3, 1.3, 0.015, 16, T.WHITE)
	k.cylinder(Vector3(0, 0.08, 0), 1.18, 1.18, 0.015, 16, Color("5fae4f"))
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 5.7, 0, 0), Vector3(0.1, 1.2, 0.1), T.WHITE)
		for z in [-1.0, 1.0]:
			k.box(Vector3(side * 5.7, 0, z), Vector3(0.1, 1.2, 0.1), T.WHITE)
		k.box(Vector3(side * 5.7, 1.2, 0), Vector3(0.1, 0.1, 2.1), T.WHITE)
		# Stands in steps, seats in the colours of the club.
		for row in 5:
			var h = 0.6 * (row + 1)
			k.box(Vector3(0, 0, side * (4.5 + row * 0.7)), Vector3(18.0, h, 0.7), T.STONE, true)
			k.box(Vector3(0, h, side * (4.5 + row * 0.7)), Vector3(17.6, 0.22, 0.34), tint if row % 2 == 0 else T.WHITE)
			if row < 4:
				k.box(Vector3(side * (6.8 + row * 0.7), 0, 0), Vector3(0.7, h, 8.2), T.STONE, true)
				k.box(Vector3(side * (6.8 + row * 0.7), h, 0), Vector3(0.34, 0.22, 7.8), tint if row % 2 == 0 else T.WHITE)
		k.box(Vector3(0, 5.6, side * 6.6), Vector3(18.6, 0.25, 2.6), T.WHITE)
		for x in [-8.6, -4.3, 0.0, 4.3, 8.6]:
			k.box(Vector3(x, 0, side * 7.7), Vector3(0.3, 5.6, 0.3), tint, true)
		for z in [-7.2, 7.2]:
			k.box(Vector3(side * 9.4, 0, z), Vector3(0.3, 10.0, 0.3), T.DARK, true)
			k.box(Vector3(side * 9.3, 9.4, z * 0.98), Vector3(0.5, 1.2, 1.6), MeshKit.lamp(Color("fff4cf")))


static func _sports_hall(k, s, tint):
	T.wing(k, Vector3(0, 0, -0.4), Vector3(12.8, 4.2, 8.0), s["wall"], 1, "band", [0])
	for i in 8:
		var a = PI * i / 8.0
		var b = PI * (i + 1) / 8.0
		var p = Vector3(-cos(a) * 6.7, 4.2 + sin(a) * 2.8, 0)
		var q = Vector3(-cos(b) * 6.7, 4.2 + sin(b) * 2.8, 0)
		var strip = [p + Vector3(0, 0, 4.0), p - Vector3(0, 0, 4.8), q - Vector3(0, 0, 4.8), q + Vector3(0, 0, 4.0)]
		k.face(strip, Vector3(0, 2, 0), tint if i % 2 else tint.lightened(0.12))
	var fan = []
	for i in 9:
		fan.append(Vector3(-cos(PI * i / 8.0) * 6.4, 4.2 + sin(PI * i / 8.0) * 2.6, 3.65))
	k.face(fan, Vector3(0, 4, 0), MeshKit.window(Color("9ccad0")))
	for i in fan.size():
		fan[i].z = -4.45
	k.face(fan, Vector3(0, 4, 0), s["second"])
	T.shopfront(k, 0, 3.64, 6.0, T.DARK, 2.8)
	k.box(Vector3(0, 2.9, 4.2), Vector3(6.6, 0.2, 1.2), tint)
	T.sign_board(k, 0, 4.4, 3.8, 2.0, 1.8, tint.darkened(0.35), "ball")


static func _pool(k, s, tint):
	k.box(Vector3.ZERO, Vector3(11.6, 0.2, 7.6), Color("e6dcc6"), true)
	k.box(Vector3(-0.8, 0.02, 0.4), Vector3(8.4, 0.22, 5.0), Color("55bcd2"))
	for i in 3:
		k.box(Vector3(-0.8, 0.24, -1.0 + i * 1.4), Vector3(8.2, 0.02, 0.1), T.WHITE)
	T.wing(k, Vector3(0, 0.2, -3.1), Vector3(9.6, 2.6, 1.2), s["second"], 1, "none")
	for i in 5:
		k.box(Vector3(-3.6 + i * 1.8, 0.2, -2.46), Vector3(1.0, 2.1, 0.06), [T.RED, T.BLUE, T.GOLD, T.GREEN, tint][i])
	k.box(Vector3(0, 2.8, -2.9), Vector3(10.0, 0.18, 1.8), tint)
	# Slide.
	k.box(Vector3(4.7, 0.2, -1.4), Vector3(0.9, 2.4, 0.9), T.BLUE, true)
	k.beam(Vector3(4.7, 2.6, -1.0), Vector3(4.3, 1.2, 1.0), 0.5, T.GOLD)
	k.beam(Vector3(4.3, 1.2, 1.0), Vector3(2.9, 0.35, 1.9), 0.5, T.GOLD)
	for x in [-4.6, -2.8]:
		k.box(Vector3(x, 0.2, 3.3), Vector3(0.7, 0.25, 0.9), T.WHITE)
	k.beam(Vector3(-3.7, 0.2, 3.3), Vector3(-3.7, 2.2, 3.3), 0.07, T.DARK)
	k.cylinder(Vector3(-3.7, 1.9, 3.3), 1.0, 0.05, 0.5, 8, tint)


static func _playground(k, tint):
	k.box(Vector3.ZERO, Vector3(7.8, 0.08, 5.8), Color("e4c98d"))
	# Climbing tower with a slide.
	for x in [-2.9, -1.5]:
		for z in [-1.9, -0.5]:
			k.box(Vector3(x, 0, z), Vector3(0.14, 3.0, 0.14), T.BLUE, true)
	k.box(Vector3(-2.2, 1.4, -1.2), Vector3(1.6, 0.12, 1.6), T.WOOD)
	k.frustum(Vector3(-2.2, 3.0, -1.2), Vector2(2.0, 2.0), Vector2(0.05, 0.05), 1.0, tint)
	k.beam(Vector3(-2.2, 1.5, -0.4), Vector3(-2.2, 0.15, 1.9), 0.55, T.GOLD)
	for i in 4:
		k.box(Vector3(-3.1, 0.3 + i * 0.32, -1.2), Vector3(0.1, 0.08, 1.2), T.RED)
	# Swings.
	for x in [0.2, 3.4]:
		k.beam(Vector3(x, 0, -2.0), Vector3(x, 2.5, -1.4), 0.12, T.RED)
		k.beam(Vector3(x, 0, -0.8), Vector3(x, 2.5, -1.4), 0.12, T.RED)
	k.beam(Vector3(0.2, 2.5, -1.4), Vector3(3.4, 2.5, -1.4), 0.12, T.RED)
	for x in [1.1, 2.5]:
		for side in [-0.3, 0.3]:
			k.beam(Vector3(x + side, 2.5, -1.4), Vector3(x + side, 0.6, -1.4), 0.04, T.DARK)
		k.box(Vector3(x, 0.52, -1.4), Vector3(0.75, 0.08, 0.36), T.BLUE)
	# See-saw and springy animals.
	k.frustum(Vector3(1.8, 0, 1.4), Vector2(0.5, 0.5), Vector2(0.1, 0.3), 0.5, T.GREEN)
	k.beam(Vector3(0.4, 0.3, 1.4), Vector3(3.2, 0.75, 1.4), 0.22, T.GOLD)
	k.cylinder(Vector3(-0.2, 0.08, 1.9), 0.1, 0.1, 0.35, 6, T.DARK)
	k.blob(Vector3(-0.2, 0.7, 1.9), Vector3(0.3, 0.32, 0.5), T.RED)


static func _museum(k, s, tint):
	k.box(Vector3.ZERO, Vector3(13.4, 0.5, 8.4), T.STONE, true)
	T.wing(k, Vector3(0, 0.5, -1.0), Vector3(12.2, 5.0, 5.8), s["wall"].lightened(0.2), 1, "none")
	T.stairs(k, 0, 4.2, 5.0, 4, T.STONE)
	if s["arch"]:
		T.arcade(k, 0, 2.8, 12.0, 4.4, 5, s["wall"], 0.5)
	else:
		T.columns(k, 2.8, -5.4, 5.4, 8, 0.5, 4.6, T.WHITE, 0.24)
	k.box(Vector3(0, 5.2, 0.4), Vector3(12.8, 0.7, 8.0), T.WHITE)
	T.roof(k, s, Vector3(0, 5.9, 0.2), 13.0, 8.0, 1.7, tint)
	T.door(k, 0, 1.96, s["trim"], true, 0.5)
	for x in [-3.8, 3.8]:
		k.box(Vector3(x, 1.6, 1.95), Vector3(1.5, 3.0, 0.08), tint)
		T.picture(k, "star", Vector3(x, 3.4, 2.02), 0.5, T.WHITE)
	k.box(Vector3(-5.6, 0.5, 3.6), Vector3(0.7, 0.9, 0.7), T.STONE, true)
	k.cylinder(Vector3(-5.6, 1.4, 3.6), 0.2, 0.42, 0.8, 9, T.GOLD)
	k.box(Vector3(5.6, 0.5, 3.6), Vector3(0.7, 0.9, 0.7), T.STONE, true)
	k.blob(Vector3(5.6, 1.85, 3.6), Vector3(0.45, 0.45, 0.45), T.GOLD)


static func _cinema(k, s, tint):
	T.wing(k, Vector3(0, 0, -1.0), Vector3(9.0, 7.4, 7.2), tint.darkened(0.25), 2, "none")
	k.box(Vector3(0, 0, 2.7), Vector3(9.2, 3.0, 0.3), T.DARK)
	T.shopfront(k, 0, 2.86, 5.4, T.GOLD)
	k.box(Vector3(0, 3.0, 3.3), Vector3(9.4, 0.9, 1.8), T.WHITE)
	for i in 14:
		k.blob(Vector3(-4.4 + i * 0.68, 2.98, 4.16), Vector3(0.12, 0.12, 0.12), MeshKit.lamp(Color("ffe08a")))
	for i in 5:
		k.box(Vector3(-3.6 + i * 1.8, 3.2, 4.2), Vector3(1.4, 0.5, 0.06), [T.RED, T.BLUE, T.GOLD, T.GREEN, T.RED][i])
	# Fin with the film sign.
	k.box(Vector3(0, 3.9, 2.9), Vector3(1.3, 7.0, 0.9), T.RED, true)
	T.picture(k, "film", Vector3(0, 9.4, 3.38), 0.55, T.WHITE)
	for i in 4:
		T._disc(k, Vector3(0, 5.0 + i * 1.0, 3.37), 0.3, MeshKit.lamp(Color("ffe08a")))
	for x in [-3.2, 3.2]:
		k.box(Vector3(x, 0.5, 2.88), Vector3(1.2, 1.9, 0.06), T.GOLD if x < 0 else T.BLUE)
	k.box(Vector3(0, 7.4, -1.0), Vector3(9.4, 0.3, 7.6), T.GOLD)


static func _ferris_wheel(k, tint):
	var hub = Vector3(0, 6.4, 0)
	k.box(Vector3.ZERO, Vector3(6.4, 0.3, 3.6), T.STONE, true)
	for z in [-0.9, 0.9]:
		for x in [-2.4, 2.4]:
			k.beam(Vector3(x, 0.3, z * 1.5), hub + Vector3(0, 0, z), 0.3, T.WHITE)
	k.solids.append(AABB(Vector3(-2.6, 0, -1.6), Vector3(5.2, 2.6, 3.2)))
	k.beam(hub - Vector3(0, 0, 1.0), hub + Vector3(0, 0, 1.0), 0.5, T.DARK)
	for i in 12:
		var a = TAU * i / 12.0
		var b = TAU * (i + 1) / 12.0
		var p = Vector3(cos(a), sin(a), 0) * 5.2
		var q = Vector3(cos(b), sin(b), 0) * 5.2
		for z in [-0.6, 0.6]:
			k.beam(hub + p + Vector3(0, 0, z), hub + q + Vector3(0, 0, z), 0.16, tint)
			k.beam(hub + Vector3(0, 0, z), hub + p + Vector3(0, 0, z), 0.08, T.WHITE)
		k.blob(hub + p + Vector3(0, 0, 0.72), Vector3(0.1, 0.1, 0.1), MeshKit.lamp(Color("ffe08a")))
		var cabin = hub + p - Vector3(0, 0.95, 0)
		k.box(cabin, Vector3(0.9, 0.5, 0.9), [T.RED, T.BLUE, T.GOLD, T.GREEN][i % 4])
		k.box(cabin + Vector3.UP * 0.85, Vector3(1.0, 0.1, 1.0), T.WHITE)
		k.box(cabin + Vector3.UP * 0.5, Vector3(0.08, 0.4, 0.08), T.WHITE)


## Saw-tooth roof, two chimneys and a big door.
static func _factory(k, s, tint):
	var wall = Color("b9705a") if s["id"] != "sa" else Color("cfae80")
	T.wing(k, Vector3(0, 0, -0.6), Vector3(12.8, 4.6, 7.6), wall, 1, "tall", [0])
	for i in 4:
		var x = -4.8 + i * 3.2
		var a = [Vector3(x - 1.6, 4.6, 3.2), Vector3(x - 1.6, 6.6, 3.2), Vector3(x + 1.6, 4.6, 3.2)]
		var b = [Vector3(x - 1.6, 4.6, -4.4), Vector3(x - 1.6, 6.6, -4.4), Vector3(x + 1.6, 4.6, -4.4)]
		var c = Vector3(x - 0.5, 5.0, -0.6)
		k.face(a, c, wall)
		k.face(b, c, wall)
		k.face([a[1], a[2], b[2], b[1]], c, tint)
		k.face([a[0], a[1], b[1], b[0]], c, MeshKit.window(Color("9ccad0")))
	for x in [3.6, 5.2]:
		k.cylinder(Vector3(x, 0, -2.6), 0.62, 0.42, 11.0, 10, Color("d9d4c8"))
		k.cylinder(Vector3(x, 9.4, -2.6), 0.5, 0.48, 0.7, 10, T.RED)
	k.box(Vector3(-2.6, 0, 3.24), Vector3(3.6, 3.2, 0.1), T.DARK)
	for y in 6:
		k.box(Vector3(-2.6, 0.06 + y * 0.52, 3.3), Vector3(3.3, 0.44, 0.06), T.STONE)
	T.door(k, 1.2, 3.26, s["trim"])
	T.sign_board(k, 3.9, 2.6, 3.26, 1.6, 1.5, tint.darkened(0.3), "gear")
	k.cylinder(Vector3(5.6, 0, 3.9), 0.8, 0.8, 2.0, 12, T.STONE)


static func _warehouse(k, s, tint):
	k.box(Vector3(0, 0, -0.5), Vector3(11.0, 4.0, 6.0), T.STONE.lightened(0.2), true)
	for i in 20:
		k.box(Vector3(-5.4 + i * 0.57, 0, 2.52), Vector3(0.12, 4.0, 0.06), T.STONE)
	T.gable(k, Vector3(0, 4.0, -0.5), 11.6, 6.8, 1.5, tint, T.STONE.lightened(0.2))
	for x in [-3.4, 0.0, 3.4]:
		k.box(Vector3(x, 0, 2.58), Vector3(2.4, 2.9, 0.08), T.WHITE)
		k.box(Vector3(x, 0, 2.62), Vector3(2.1, 2.7, 0.08), tint.lightened(0.2))
	for box in [[-5.0, 3.4, 0.9], [-4.0, 3.5, 0.7], [4.9, 3.3, 1.0]]:
		k.box(Vector3(box[0], 0, box[1]), Vector3.ONE * box[2], T.WOOD.lightened(0.2), true)
	k.box(Vector3(-5.0, 0.9, 3.4), Vector3(0.6, 0.6, 0.6), T.WOOD.lightened(0.1))


static func _workshop(k, s, tint):
	T.wing(k, Vector3(0, 0, -1.0), Vector3(7.2, 3.8, 5.0), s["wall"], 1, "sash", [0])
	k.box(Vector3(0, 3.8, -0.6), Vector3(7.7, 0.35, 6.2), tint)
	k.box(Vector3(-1.4, 0, 1.52), Vector3(3.6, 2.9, 0.06), T.DARK)
	k.box(Vector3(-1.4, 2.9, 1.6), Vector3(3.8, 0.35, 0.4), T.STONE)
	T.door(k, 2.2, 1.56, s["trim"])
	T.sign_board(k, 2.2, 2.55, 1.6, 1.5, 1.1, tint.darkened(0.3), "gear")
	for i in 4:
		k.cylinder(Vector3(3.3, i * 0.26, 2.6), 0.42, 0.42, 0.24, 10, T.DARK.lightened(0.05 * (i % 2)))
	k.box(Vector3(-3.2, 0, 2.5), Vector3(0.9, 1.0, 0.6), T.RED, true)
	for y in 3:
		k.box(Vector3(-3.2, 0.14 + y * 0.3, 2.82), Vector3(0.7, 0.2, 0.04), T.WHITE)
	k.beam(Vector3(-1.4, 2.8, 1.9), Vector3(-1.4, 1.9, 1.9), 0.06, T.GOLD)


static func _water_tower(k, s, tint):
	for x in [-1.1, 1.1]:
		for z in [-1.1, 1.1]:
			k.beam(Vector3(x * 1.25, 0, z * 1.25), Vector3(x, 6.0, z), 0.24, T.STONE)
	for y in [2.0, 4.0]:
		k.box(Vector3(0, y, 0), Vector3(2.5, 0.14, 0.14), T.STONE)
		k.box(Vector3(0, y, 0), Vector3(0.14, 0.14, 2.5), T.STONE)
	k.solids.append(AABB(Vector3(-1.4, 0, -1.4), Vector3(2.8, 9.0, 2.8)))
	k.cylinder(Vector3(0, 6.0, 0), 1.7, 1.7, 2.6, 14, T.WHITE)
	k.cylinder(Vector3(0, 6.9, 0), 1.74, 1.74, 0.7, 14, tint)
	k.cylinder(Vector3(0, 8.6, 0), 1.85, 0.1, 1.1, 14, tint.darkened(0.15))
	k.cylinder(Vector3(0, 0, 0), 0.18, 0.18, 6.0, 8, T.BLUE)


static func _solar_field(k):
	k.box(Vector3.ZERO, Vector3(7.8, 0.06, 5.8), Color("cbbf9f"))
	for row in 3:
		var z = -1.9 + row * 1.9
		for i in 3:
			var x = -2.5 + i * 2.5
			k.box(Vector3(x, 0, z), Vector3(0.12, 0.9, 0.12), T.STONE)
			var a = [Vector3(x - 1.15, 0.45, z + 0.7), Vector3(x + 1.15, 0.45, z + 0.7), Vector3(x + 1.15, 1.45, z - 0.6), Vector3(x - 1.15, 1.45, z - 0.6)]
			k.face(a, Vector3(x, -9, z), Color("27406b"))
			k.face(a, Vector3(x, 9, z), T.STONE)
			for j in 3:
				var t = (j + 1) / 4.0
				k.beam(a[0].linear_interpolate(a[3], t) + Vector3.UP * 0.02, a[1].linear_interpolate(a[2], t) + Vector3.UP * 0.02, 0.04, Color("8fb4d9"))
		k.solids.append(AABB(Vector3(-3.7, 0, z - 0.7), Vector3(7.4, 1.4, 1.4)))


static func _wind_turbine(k):
	k.cylinder(Vector3.ZERO, 0.9, 0.9, 0.3, 12, T.STONE)
	k.cylinder(Vector3(0, 0.3, 0), 0.42, 0.22, 13.0, 10, T.WHITE)
	k.solids.append(AABB(Vector3(-0.45, 0, -0.45), Vector3(0.9, 13.0, 0.9)))
	k.box(Vector3(0, 13.1, 0.1), Vector3(0.6, 0.6, 1.5), T.WHITE)
	var hub = Vector3(0, 13.4, 1.0)
	k.blob(hub, Vector3(0.34, 0.34, 0.4), T.STONE)
	for i in 3:
		var a = TAU * i / 3.0 + 0.3
		var out = Vector3(cos(a), sin(a), 0)
		var side = Vector3(-sin(a), cos(a), 0)
		var blade = [hub + out * 0.2 - side * 0.12, hub + out * 1.2 - side * 0.34, hub + out * 5.2, hub + out * 1.2 + side * 0.14]
		k.face(blade, hub - Vector3(0, 0, 1), T.WHITE)
		k.face(blade, hub + Vector3(0, 0, 1), T.WHITE.darkened(0.1))


static func _lighthouse(k, tint):
	k.cylinder(Vector3.ZERO, 1.8, 1.7, 0.6, 14, T.STONE)
	for i in 5:
		var a = 1.4 - i * 0.11
		k.cylinder(Vector3(0, 0.6 + i * 1.8, 0), a, a - 0.11, 1.8, 14, tint if i % 2 == 0 else T.WHITE)
	k.solids.append(AABB(Vector3(-1.3, 0, -1.3), Vector3(2.6, 12.0, 2.6)))
	k.cylinder(Vector3(0, 9.6, 0), 1.25, 1.25, 0.2, 14, T.DARK)
	k.cylinder(Vector3(0, 9.8, 0), 0.65, 0.65, 1.3, 10, MeshKit.lamp(Color("fff0b0")))
	k.cylinder(Vector3(0, 11.1, 0), 0.95, 0.1, 0.9, 12, tint)
	for i in 10:
		var a = TAU * i / 10.0
		k.box(Vector3(cos(a) * 1.15, 9.8, sin(a) * 1.15), Vector3(0.06, 0.6, 0.06), T.WHITE)
	T.door(k, 0, 1.5, T.WOOD)


static func _observatory(k, s, tint):
	k.cylinder(Vector3.ZERO, 2.7, 2.6, 3.6, 16, s["wall"])
	k.solids.append(AABB(Vector3(-2.3, 0, -2.3), Vector3(4.6, 6.0, 4.6)))
	k.cylinder(Vector3(0, 3.6, 0), 2.85, 2.85, 0.3, 16, tint)
	T.dome(k, Vector3(0, 3.9, 0), 2.4, T.WHITE, T.DARK)
	k.beam(Vector3(0, 5.4, 0.8), Vector3(0, 7.0, 3.0), 0.62, T.DARK)
	k.beam(Vector3(0, 6.9, 2.9), Vector3(0, 7.2, 3.3), 0.78, T.GOLD)
	T.door(k, 0, 2.66, s["trim"])
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 1.5, 1.3, 2.05), Vector3(0.7, 1.0, 0.5), MeshKit.window(T.GLASS))


static func _charging(k, tint):
	k.box(Vector3.ZERO, Vector3(7.6, 0.05, 5.6), Color("84898d"))
	k.box(Vector3(0, 3.4, 0), Vector3(7.2, 0.4, 4.6), T.WHITE)
	k.box(Vector3(0, 3.45, 0), Vector3(7.3, 0.18, 4.7), tint)
	for x in [-2.4, 2.4]:
		k.box(Vector3(x, 0, 0), Vector3(0.36, 3.4, 0.36), T.WHITE, true)
		for z in [-1.0, 1.0]:
			k.box(Vector3(x, 0, z), Vector3(0.6, 1.5, 0.4), tint, true)
			k.box(Vector3(x, 0.95, z + 0.21), Vector3(0.4, 0.34, 0.04), MeshKit.lamp(Color("9ff0c0")))
			k.beam(Vector3(x + 0.3, 1.2, z), Vector3(x + 0.55, 0.5, z), 0.06, T.DARK)
	for i in 3:
		k.box(Vector3(-2.3 + i * 2.3, 3.8, 0), Vector3(2.0, 0.08, 3.8), Color("27406b"))
	T.picture(k, "leaf", Vector3(0, 3.62, 2.38), 0.3, T.GREEN)


static func _recycling(k, s, tint):
	T.wing(k, Vector3(-0.8, 0, -1.4), Vector3(8.0, 4.0, 4.4), T.GREEN.lightened(0.35), 1, "band", [0])
	T.gable(k, Vector3(-0.8, 4.0, -1.4), 8.6, 5.2, 1.3, T.GREEN.darkened(0.15), T.GREEN.lightened(0.35))
	k.box(Vector3(-0.8, 0, 0.84), Vector3(3.4, 3.0, 0.08), T.DARK)
	T.sign_board(k, 2.0, 2.0, 0.86, 1.6, 1.4, T.WHITE, "leaf")
	var paints = [T.BLUE, T.GOLD, T.GREEN, T.RED]
	for i in 4:
		var x = -3.6 + i * 1.7
		k.box(Vector3(x, 0, 2.8), Vector3(1.3, 1.1, 1.0), paints[i], true)
		k.frustum(Vector3(x, 1.1, 2.8), Vector2(1.4, 1.1), Vector2(1.0, 0.6), 0.3, paints[i].darkened(0.2), true)
	k.cylinder(Vector3(4.2, 0, -1.6), 0.7, 0.7, 5.6, 12, T.STONE)
	k.beam(Vector3(4.2, 5.2, -1.6), Vector3(2.2, 4.4, -1.4), 0.4, tint)
	k.solids.append(AABB(Vector3(3.5, 0, -2.3), Vector3(1.4, 5.6, 1.4)))


static func _basket_court(k, tint):
	k.box(Vector3.ZERO, Vector3(11.6, 0.06, 7.6), tint)
	k.box(Vector3.ZERO, Vector3(10.4, 0.07, 6.4), Color("d9925a"))
	for line in [[0, 0, 0.1, 6.4], [-5.15, 0, 0.1, 6.4], [5.15, 0, 0.1, 6.4], [0, 3.15, 10.4, 0.1], [0, -3.15, 10.4, 0.1]]:
		k.box(Vector3(line[0], 0.05, line[1]), Vector3(line[2], 0.04, line[3]), T.WHITE)
	k.cylinder(Vector3(0, 0.07, 0), 0.95, 0.95, 0.02, 14, T.WHITE)
	k.cylinder(Vector3(0, 0.08, 0), 0.82, 0.82, 0.02, 14, Color("d9925a"))
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * 5.4, 0, 0), Vector3(0.2, 3.0, 0.2), T.DARK, true)
		k.box(Vector3(side * 4.95, 2.2, 0), Vector3(0.1, 1.1, 1.7), T.WHITE)
		k.beam(Vector3(side * 5.4, 2.7, 0), Vector3(side * 4.95, 2.7, 0), 0.12, T.DARK)
		for i in 8:
			var a = TAU * i / 8.0
			var b = TAU * (i + 1) / 8.0
			var c = Vector3(side * 4.5, 2.35, 0)
			k.beam(c + Vector3(cos(a), 0, sin(a)) * 0.38, c + Vector3(cos(b), 0, sin(b)) * 0.38, 0.06, T.RED)
			k.beam(c + Vector3(cos(a), 0, sin(a)) * 0.38, c + Vector3(cos(a) * 0.25, -0.5, sin(a) * 0.25), 0.03, T.WHITE)


static func _badminton_court(k, tint):
	k.box(Vector3.ZERO, Vector3(7.8, 0.06, 5.6), tint)
	for line in [[-3.6, 0, 0.09, 4.8], [3.6, 0, 0.09, 4.8], [0, 2.35, 7.2, 0.09], [0, -2.35, 7.2, 0.09], [-1.2, 0, 0.09, 4.8], [1.2, 0, 0.09, 4.8], [-2.4, 0, 2.4, 0.09], [2.4, 0, 2.4, 0.09]]:
		k.box(Vector3(line[0], 0.05, line[1]), Vector3(line[2], 0.03, line[3]), T.WHITE)
	for z in [-2.6, 2.6]:
		k.box(Vector3(0, 0, z), Vector3(0.12, 1.65, 0.12), T.DARK, true)
	k.box(Vector3(0, 1.5, 0), Vector3(0.06, 0.12, 5.2), T.WHITE)
	for i in 12:
		k.box(Vector3(0, 0.85, -2.4 + i * 0.436), Vector3(0.03, 0.7, 0.03), T.DARK)
	for y in [0.85, 1.07, 1.29]:
		k.box(Vector3(0, y, 0), Vector3(0.03, 0.03, 5.2), T.DARK)
	k.solids.append(AABB(Vector3(-0.06, 0, -2.6), Vector3(0.12, 1.6, 5.2)))


static func _football_pitch(k, tint):
	k.box(Vector3.ZERO, Vector3(15.6, 0.05, 9.6), Color("5fae4f"))
	for i in 4:
		k.box(Vector3(-5.8 + i * 3.9, 0.05, 0), Vector3(1.95, 0.01, 9.6), Color("6dbb5b"))
	for line in [[0, 0, 0.12, 9.0], [-7.3, 0, 0.12, 9.0], [7.3, 0, 0.12, 9.0], [0, 4.45, 14.7, 0.12], [0, -4.45, 14.7, 0.12]]:
		k.box(Vector3(line[0], 0.05, line[1]), Vector3(line[2], 0.025, line[3]), T.WHITE)
	k.cylinder(Vector3(0, 0.06, 0), 1.5, 1.5, 0.012, 16, T.WHITE)
	k.cylinder(Vector3(0, 0.065, 0), 1.36, 1.36, 0.012, 16, Color("5fae4f"))
	for side in [-1.0, 1.0]:
		for z in [-1.4, 1.4]:
			k.box(Vector3(side * 7.3, 0, z), Vector3(0.12, 1.7, 0.12), T.WHITE, true)
			k.beam(Vector3(side * 7.3, 1.7, z), Vector3(side * 7.75, 0, z), 0.06, T.WHITE)
		k.box(Vector3(side * 7.3, 1.7, 0), Vector3(0.12, 0.12, 2.92), T.WHITE)
	for x in [-7.5, 7.5]:
		for z in [-4.6, 4.6]:
			k.box(Vector3(x, 0, z), Vector3(0.05, 1.0, 0.05), T.WHITE)
			k.box(Vector3(x + 0.18, 0.7, z), Vector3(0.36, 0.28, 0.03), tint)


static func _fishing_pond(k, s, tint):
	k.cylinder(Vector3.ZERO, 3.9, 3.8, 0.12, 18, Color("c9b98c"))
	k.cylinder(Vector3(0, 0.05, 0), 3.3, 3.3, 0.12, 18, Color("4aa7b8"))
	# A walkway to sit on, low enough to hop onto.
	k.box(Vector3(0, 0.02, 2.2), Vector3(1.8, 0.12, 3.2), T.WOOD.lightened(0.12), false)
	for i in 6:
		k.box(Vector3(0, 0.14, 0.9 + i * 0.52), Vector3(1.8, 0.03, 0.44), T.WOOD.lightened(0.2 if i % 2 else 0.1))
	for i in 9:
		var a = TAU * i / 9.0 + 0.4
		if abs(sin(a) - 1.0) < 0.35:
			continue
		k.blob(Vector3(cos(a) * 3.5, 0.15, sin(a) * 3.5), Vector3(0.42, 0.28, 0.36), T.STONE.darkened(0.06 * (i % 3)), 0.15, i)
		if i % 2:
			for j in 3:
				k.beam(Vector3(cos(a) * 3.1 + j * 0.14, 0.1, sin(a) * 3.1), Vector3(cos(a) * 3.1 + j * 0.2, 1.1 + 0.2 * j, sin(a) * 3.1), 0.05, MeshKit.foliage(Color("7fae4a")))
	for at in [Vector3(-1.4, 0.18, -1.0), Vector3(1.2, 0.18, -1.7), Vector3(-0.4, 0.18, -2.2)]:
		k.cylinder(at, 0.36, 0.36, 0.03, 9, Color("5fae5a"))
	k.blob(Vector3(1.2, 0.3, -1.7), Vector3(0.16, 0.14, 0.16), Color("f3a6c0"))
	k.beam(Vector3(0.6, 0.15, 1.2), Vector3(1.3, 1.5, -0.4), 0.05, tint)


static func _picnic_garden(k, s, tint):
	k.box(Vector3.ZERO, Vector3(7.6, 0.05, 7.6), Color("7cbb58") if s["id"] != "sa" else Color("a9b46a"))
	for i in 5:
		for j in 5:
			k.box(Vector3(-1.2 + i * 0.56, 0.05, 0.4 + j * 0.44), Vector3(0.56, 0.02, 0.44), tint if (i + j) % 2 else T.WHITE)
	k.box(Vector3(-0.5, 0.07, 1.0), Vector3(0.6, 0.34, 0.42), T.WOOD.lightened(0.15))
	k.blob(Vector3(0.6, 0.16, 1.6), Vector3(0.14, 0.12, 0.14), T.RED)
	k.blob(Vector3(0.3, 0.16, 1.9), Vector3(0.14, 0.12, 0.14), T.GOLD)
	T.tree(k, -2.6, -2.4, 4.4, s)
	T.tree(k, 2.7, -2.0, 3.8, s)
	T.table(k, 2.2, 2.2, tint)
	for i in 8:
		k.blob(Vector3(-3.3 + i * 0.35, 0.22, 3.4), Vector3(0.16, 0.2, 0.16), MeshKit.foliage([T.RED, T.GOLD, Color("e36a8a")][i % 3]))
	k.solids.append(AABB(Vector3(-2.8, 0, -2.6), Vector3(0.4, 2.2, 0.4)))
	k.solids.append(AABB(Vector3(2.5, 0, -2.2), Vector3(0.4, 2.0, 0.4)))


# --- Travel ------------------------------------------------------------------

static func _bus_terminal(k, s, tint):
	k.box(Vector3.ZERO, Vector3(13.6, 0.08, 7.6), Color("b9b4a6"))
	T.wing(k, Vector3(0, 0, -2.4), Vector3(12.0, 4.4, 2.6), s["wall"], 1, "tall", [0])
	T.shopfront(k, 0, -1.06, 10.0, T.DARK, 2.8)
	T.roof(k, s, Vector3(0, 4.4, -2.4), 12.8, 3.6, 1.4, tint)
	k.box(Vector3(0, 3.4, 1.2), Vector3(13.2, 0.25, 4.6), tint)
	k.box(Vector3(0, 3.65, 1.2), Vector3(12.6, 0.1, 4.0), T.WHITE)
	T.columns(k, 2.9, -6.0, 6.0, 5, 0.08, 3.32, T.WHITE, 0.14)
	for i in 4:
		var x = -4.5 + i * 3.0
		k.box(Vector3(x, 0.08, 0.8), Vector3(1.8, 0.42, 0.5), T.WOOD, true)
		k.box(Vector3(x, 2.6, 3.0), Vector3(0.9, 0.7, 0.1), [T.RED, T.BLUE, T.GREEN, T.GOLD][i])
	T.sign_board(k, 0, 3.2, 3.55, 2.2, 1.4, tint.darkened(0.35), "bus")


static func _taxi_stand(k, tint):
	k.box(Vector3.ZERO, Vector3(5.6, 0.08, 3.6), Color("b9b4a6"))
	for x in [-2.4, 2.4]:
		k.box(Vector3(x, 0.08, -1.0), Vector3(0.14, 2.5, 0.14), T.DARK, true)
	k.box(Vector3(0, 2.5, -0.5), Vector3(5.4, 0.2, 2.2), T.GOLD)
	for i in 10:
		k.box(Vector3(-2.45 + i * 0.544, 2.52, 0.62), Vector3(0.272, 0.16, 0.04), T.DARK)
	k.box(Vector3(0, 0.08, -0.9), Vector3(3.4, 0.42, 0.5), T.WOOD, true)
	k.box(Vector3(0, 0.6, -1.15), Vector3(4.6, 1.7, 0.06), Color("bfe3e6"))
	k.box(Vector3(0, 2.7, -0.5), Vector3(1.4, 0.7, 0.3), tint)
	T.picture(k, "bus", Vector3(0, 3.05, -0.33), 0.28, T.WHITE)


static func _ferry_terminal(k, s, tint):
	k.box(Vector3.ZERO, Vector3(9.6, 0.3, 7.6), T.WOOD.lightened(0.15), true)
	T.wing(k, Vector3(0, 0.3, -0.6), Vector3(7.0, 3.4, 4.4), T.WHITE, 1, "tall")
	k.box(Vector3(0, 0.3, -0.6), Vector3(7.1, 0.9, 4.5), T.BLUE)
	T.roof(k, s, Vector3(0, 3.7, -0.6), 8.0, 5.6, 1.7, tint)
	T.door(k, 0, 1.64, T.BLUE.darkened(0.2), true, 0.3)
	for x in [-4.4, 4.4]:
		for z in [-3.4, 0.0, 3.4]:
			k.cylinder(Vector3(x, 0, z), 0.18, 0.18, 1.2, 8, T.DARK)
	# Life ring and anchor mast.
	T._disc(k, Vector3(-2.4, 2.1, 1.66), 0.55, T.RED)
	T._disc(k, Vector3(-2.4, 2.1, 1.68), 0.3, T.WHITE)
	k.box(Vector3(3.6, 0.3, 2.6), Vector3(0.12, 6.0, 0.12), T.WHITE)
	for i in 4:
		k.box(Vector3(3.6, 5.8 - i * 0.55, 2.6 - 0.3), Vector3(0.04, 0.34, 0.5), [T.RED, T.WHITE, T.BLUE, T.GOLD][i])
