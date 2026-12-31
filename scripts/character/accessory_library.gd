class_name AccessoryLibrary
extends Reference
## Accessories any Countryball may combine. Coordinates are relative to the
## centre of the ball; forward is -Z.

## One thing for each of these places on the ball.
const SLOTS = [["head", "Kepala"], ["hair", "Rambut"], ["eyewear", "Kacamata"], ["neck", "Leher"], ["outfit", "Pakaian"],
		["back", "Punggung"], ["side", "Samping"], ["special", "Hiasan"]]
## Places that stay upright while the ball rolls beneath them.
const UPRIGHT = ["head", "hair", "side", "special"]
## Hats that leave the hair in sight.
const OPEN_HATS = ["laurel", "beret", "rose_crown", "headphones", "headband", "bow", "party_hat", "star_crown"]
## What the player may choose from: type, name, usual colour, place.
const CLASSIC = [["peci", "Peci", "#1d1d22", "head"], ["blangkon", "Blangkon", "#6b4226", "head"], ["udeng", "Udeng", "#f4f1ea", "head"],
		["caping", "Caping", "#d9b86a", "head"], ["tengkolok", "Tengkolok", "#7a1f2b", "head"], ["ghutra", "Ghutra", "#f4f1ea", "head"],
		["taqiyah", "Taqiyah", "#f4f1ea", "head"], ["rose_crown", "Mahkota Mawar", "#e36a8a", "head"], ["cap", "Topi", "#2f6fae", "head"],
		["beanie", "Kupluk", "#c8402f", "head"], ["straw_hat", "Topi Pantai", "#e2c27a", "head"], ["explorer", "Topi Petualang", "#8a6a42", "head"],
		["chef", "Topi Koki", "#f4f1ea", "head"], ["helmet", "Helm Proyek", "#f2c230", "head"], ["party_hat", "Topi Pesta", "#7a4fa0", "head"],
		["star_crown", "Mahkota Bintang", "#d9a441", "head"], ["headphones", "Headphone", "#3f7f6b", "head"], ["headband", "Ikat Kepala", "#c8402f", "head"],
		["bow", "Pita", "#e36a8a", "head"], ["graduate", "Topi Wisuda", "#1d1d22", "head"],
		["tuft", "Jambul", "#3a2a20", "hair"], ["curls", "Keriting", "#3a2a20", "hair"], ["ponytail", "Kuncir", "#6b4226", "hair"], ["spikes", "Jabrik", "#1d1d22", "hair"],
		["glasses", "Kacamata Bulat", "#22242a", "eyewear"], ["sunglasses", "Kacamata Hitam", "#22242a", "eyewear"], ["goggles", "Kacamata Selam", "#2f6fae", "eyewear"],
		["scarf", "Syal", "#c8402f", "neck"], ["medal", "Medali", "#d9a441", "neck"], ["bowtie", "Dasi Kupu", "#c8402f", "neck"],
		["necktie", "Dasi", "#2f6fae", "neck"], ["garland", "Kalung Bunga", "#e36a8a", "neck"], ["bandana", "Bandana", "#3f7f6b", "neck"],
		["sarong", "Sarung", "#7a1f2b", "outfit"], ["apron", "Celemek", "#f4f1ea", "outfit"], ["vest", "Rompi", "#e4872e", "outfit"],
		["sash", "Selempang", "#d9a441", "outfit"], ["overalls", "Baju Kodok", "#2f6fae", "outfit"],
		["cape", "Jubah", "#8c2f3d", "back"], ["backpack", "Ransel", "#3f7f6b", "back"], ["wings", "Sayap Kupu", "#7a4fa0", "back"],
		["guitar", "Gitar", "#b5713a", "back"], ["basket", "Keranjang Bambu", "#c99f5c", "back"],
		["payung", "Payung", "#d8473b", "side"], ["umbul", "Umbul-umbul", "#c8402f", "side"], ["balloon", "Balon", "#c8402f", "side"],
		["lantern", "Lentera", "#d9a441", "side"], ["satchel", "Tas Selempang", "#8a6a42", "side"], ["kite", "Layang-layang", "#2f6fae", "side"],
		["flower", "Bunga", "#ef7fa5", "special"], ["butterflies", "Kupu-kupu", "#f2a33c", "special"], ["stars", "Bintang", "#f2c230", "special"], ["leaves", "Daun Muda", "#5f9f4a", "special"]]
const COLORS = ["#1d1d22", "#f4f1ea", "#c8402f", "#e36a8a", "#d9a441", "#3f7f6b", "#2f6fae", "#7a4fa0", "#6b4226"]



## Everything that can be worn; the clothes come first in their places.
static func choices():
	if St.accessory_library__choices.empty():
		St.accessory_library__choices = ClothingLibrary.CHOICES + CLASSIC
	return St.accessory_library__choices


## Keeps what a save may contain and drops everything else.
static func sanitize(entries):
	var result = []
	if typeof(entries) == TYPE_ARRAY:
		for entry in entries:
			if typeof(entry) == TYPE_DICTIONARY and typeof(entry.get("type")) == TYPE_STRING and typeof(entry.get("color")) == TYPE_STRING \
					and entry["color"].is_valid_html_color() and U.any(choices(), Cb.new(load("res://scripts/character/accessory_library.gd"), "_fn_accessory_library0", [entry])) \
					and not U.any(result, Cb.new(load("res://scripts/character/accessory_library.gd"), "_fn_accessory_library1", [entry])):
				result.append({"type": entry["type"], "color": entry["color"]})
	return result


static func choice(type: String):
	for entry in choices():
		if entry[0] == type:
			return entry
	return ["", "", "#ffffff", "special"]


static func slot_of(type: String):
	return choice(type)[3]


static func stays_up(type: String):
	return slot_of(type) in UPRIGHT


## One thing for each place, the last one counts; hair hides under most hats.
static func shown(entries: Array):
	var by_slot = {}
	for entry in entries:
		by_slot[slot_of(entry["type"])] = entry
	if by_slot.has("hair") and by_slot.has("head") and not (by_slot["head"]["type"] in OPEN_HATS):
		by_slot.erase("hair")
	return by_slot.values()


static func get_mesh(type: String, color: Color):
	var key = type + color.to_html()
	if not St.accessory_library__cache.has(key):
		var k = MeshKit.new()
		match type:
			"peci": _peci(k, color)
			"blangkon": _blangkon(k, color)
			"caping": _caping(k, color)
			"flower": _flower(k, color)
			"glasses": _glasses(k, color)
			"scarf": _scarf(k, color)
			"payung": _payung(k, color)
			"umbul": _umbul(k, color)
			"tengkolok": _tengkolok(k, color)
			"cap": _cap(k, color)
			"ghutra": _ghutra(k, color)
			"taqiyah": _taqiyah(k, color)
			"rose_crown": _rose_crown(k, color)
			"medal": _medal(k, color)
			"cape": _cape(k, color)
			"backpack": _backpack(k, color)
			"udeng": _udeng(k, color)
			"beanie": _beanie(k, color)
			"straw_hat": _straw_hat(k, color)
			"explorer": _explorer(k, color)
			"chef": _chef(k, color)
			"helmet": _helmet(k, color)
			"party_hat": _party_hat(k, color)
			"star_crown": _star_crown(k, color)
			"headphones": _headphones(k, color)
			"headband": _headband(k, color)
			"bow": _bow(k, color)
			"graduate": _graduate(k, color)
			"tuft": _tuft(k, color)
			"curls": _curls(k, color)
			"ponytail": _ponytail(k, color)
			"spikes": _spikes(k, color)
			"sunglasses": _sunglasses(k, color)
			"goggles": _goggles(k, color)
			"bowtie": _bowtie(k, color)
			"necktie": _necktie(k, color)
			"garland": _garland(k, color)
			"bandana": _bandana(k, color)
			"sarong": _sarong(k, color)
			"apron": _apron(k, color)
			"vest": _vest(k, color)
			"sash": _sash(k, color)
			"overalls": _overalls(k, color)
			"wings": _wings(k, color)
			"guitar": _guitar(k, color)
			"basket": _basket(k, color)
			"balloon": _balloon(k, color)
			"lantern": _lantern(k, color)
			"satchel": _satchel(k, color)
			"kite": _kite(k, color)
			"butterflies": _butterflies(k, color)
			"stars": _stars(k, color)
			"leaves": _leaves(k, color)
			_:
				if not ClothingLibrary.build(type, k, color):
					push_error("Unknown accessory: " + type)
					return null
		St.accessory_library__cache[key] = k.commit()
	return St.accessory_library__cache[key]


static func _peci(k, color: Color):
	k.xf = Transform(U.scale_basis(Vector3(0.85, 1, 1.1)), Vector3(0, 0.46, 0.03))
	k.cylinder(Vector3.ZERO, 0.4, 0.36, 0.32, 14, color)
	k.cylinder(Vector3(0, 0.02, 0), 0.405, 0.4, 0.05, 14, color.lightened(0.15))


static func _blangkon(k, color: Color):
	k.cylinder(Vector3(0, 0.36, 0), 0.5, 0.46, 0.14, 14, color.darkened(0.2))
	k.cylinder(Vector3(0, 0.5, 0), 0.46, 0.2, 0.18, 14, color)
	for i in 8:
		var a = TAU * i / 8.0
		k.box(Vector3(cos(a) * 0.46, 0.4, sin(a) * 0.46), Vector3(0.07, 0.07, 0.07), Color("d9a441"))
	# Mondolan: the knot at the back of the Javanese blangkon.
	k.blob(Vector3(0, 0.44, 0.52), Vector3(0.13, 0.11, 0.1), color.darkened(0.1))


static func _caping(k, color: Color):
	k.cylinder(Vector3(0, 0.4, 0), 0.82, 0.4, 0.22, 14, color)
	k.cylinder(Vector3(0, 0.62, 0), 0.4, 0.03, 0.24, 14, color.lightened(0.1))


static func _flower(k, color: Color):
	var at = Vector3(0.34, 0.47, -0.16)
	for i in 5:
		var a = TAU * i / 5.0
		k.blob(at + Vector3(cos(a) * 0.11, sin(a) * 0.09, sin(a) * -0.05), Vector3(0.085, 0.085, 0.06), color)
	k.blob(at + Vector3(0.0, 0.02, -0.05), Vector3.ONE * 0.06, Color("f2c230"))


static func _glasses(k, color: Color):
	for side in [-1.0, 1.0]:
		var previous = Vector3.ZERO
		for i in 13:
			var a = TAU * i / 12.0
			var point = _surface(side * 0.36 + cos(a) * 0.35, 0.2 + sin(a) * 0.35, 1.1)
			if i > 0:
				k.beam(previous, point, 0.035, color)
			previous = point
		k.beam(_surface(side * 0.7, 0.24, 1.1), _surface(side * 1.35, 0.26, 1.03), 0.03, color)


static func _scarf(k, color: Color):
	k.cylinder(Vector3(0, -0.36, 0), 0.52, 0.6, 0.17, 18, color)
	k.box(Vector3(0.2, -0.52, -0.56), Vector3(0.17, 0.3, 0.05), color.darkened(0.12))


## Umbrella held above the head.
static func _payung(k, color: Color):
	k.beam(Vector3(0.42, 0.2, 0.2), Vector3(0.12, 1.32, 0.08), 0.05, Color("5b4030"))
	var top = Vector3(0.12, 1.5, 0.08)
	for i in 10:
		var a = TAU * i / 10.0
		var b = TAU * (i + 1) / 10.0
		var rim: Array = [top, top + Vector3(cos(a) * 0.98, -0.42, sin(a) * 0.98), top + Vector3(cos(b) * 0.98, -0.42, sin(b) * 0.98)]
		k.face(rim, top + Vector3.DOWN * 3.0, color if i % 2 else color.lightened(0.35))
		k.face(rim, top + Vector3.UP * 3.0, color.darkened(0.3))
	k.box(top - Vector3.UP * 0.03, Vector3(0.05, 0.13, 0.05), Color("d9a441"))


## Umbul-umbul: a tall parade pennant.
static func _umbul(k, color: Color):
	k.beam(Vector3(0.45, -0.1, 0.35), Vector3(0.5, 1.75, 0.4), 0.05, Color("c9b05c"))
	for i in 4:
		var y = 1.68 - i * 0.28
		var width = 0.5 - i * 0.09
		k.box(Vector3(0.5 + width * 0.5, y - 0.28, 0.4), Vector3(width, 0.28, 0.02), color if i % 2 == 0 else Color("fbf8f1"))


## Tengkolok: folded songket headcloth worn on formal Malay occasions.
static func _tengkolok(k, color: Color):
	var gold = Color("d9a441")
	k.cylinder(Vector3(0, 0.38, 0), 0.5, 0.45, 0.17, 12, color)
	k.cylinder(Vector3(0, 0.42, 0), 0.505, 0.49, 0.04, 12, gold)
	k.cylinder(Vector3(0, 0.55, 0), 0.4, 0.22, 0.12, 12, color.darkened(0.15))
	for back in [-1.0, 1.0]:
		var fold: Array = [Vector3(-0.32, 0.5, -0.32), Vector3(0.3, 0.52, -0.32), Vector3(0.4, 0.98, -0.2), Vector3(0.02, 0.74, -0.27)]
		k.face(fold, Vector3(0, 0.6, back * 9.0), color.lightened(0.06) if back > 0.0 else color.darkened(0.2))
	k.beam(Vector3(-0.32, 0.51, -0.335), Vector3(0.3, 0.53, -0.335), 0.05, gold)
	k.beam(Vector3(0.3, 0.53, -0.33), Vector3(0.4, 0.98, -0.21), 0.04, gold)


static func _cap(k, color: Color):
	k.cylinder(Vector3(0, 0.36, 0), 0.49, 0.42, 0.16, 14, color)
	k.cylinder(Vector3(0, 0.52, 0), 0.42, 0.18, 0.13, 14, color.lightened(0.05))
	k.blob(Vector3(0, 0.66, 0), Vector3.ONE * 0.05, Color.white)
	k.box(Vector3(0, 0.36, -0.58), Vector3(0.56, 0.045, 0.38), color.darkened(0.2))


## Ghutra held by a black agal. It ends high on the back, so that it never
## covers the inscription of the flag.
static func _ghutra(k, color: Color):
	k.cylinder(Vector3(0, 0.34, 0), 0.53, 0.44, 0.16, 16, color)
	k.cylinder(Vector3(0, 0.5, 0), 0.44, 0.2, 0.13, 16, color.lightened(0.05))
	for y in [0.47, 0.53]:
		k.cylinder(Vector3(0, y, 0), 0.46, 0.45, 0.045, 16, Color("1d1a1a"))
	for side in [-1.0, 1.0]:
		var fold: Array = [Vector3(side * 0.5, 0.4, -0.16), Vector3(side * 0.5, 0.4, 0.16), Vector3(side * 0.67, -0.05, 0.12), Vector3(side * 0.67, -0.05, -0.1)]
		k.face(fold, Vector3.ZERO, color)
		k.face(fold, Vector3(side * 9.0, 0, 0), color.darkened(0.2))
	if color.s > 0.3:
		for i in 14:
			var a = TAU * i / 14.0
			k.box(Vector3(cos(a) * 0.5, 0.38, sin(a) * 0.5), Vector3(0.07, 0.07, 0.07), Color.white)


static func _taqiyah(k, color: Color):
	k.cylinder(Vector3(0, 0.4, 0), 0.46, 0.42, 0.13, 16, color)
	k.cylinder(Vector3(0, 0.53, 0), 0.42, 0.14, 0.12, 16, color.lightened(0.04))
	for i in 16:
		var a = TAU * i / 16.0
		k.box(Vector3(cos(a) * 0.455, 0.44, sin(a) * 0.455), Vector3(0.04, 0.06, 0.04), Color("d9a441"))


## Ring of roses, as grown in the mountains of Taif.
static func _rose_crown(k, color: Color):
	k.cylinder(Vector3(0, 0.4, 0), 0.47, 0.45, 0.05, 16, Color("5f8f4a"))
	for i in 11:
		var a = TAU * i / 11.0
		var at = Vector3(cos(a) * 0.46, 0.46, sin(a) * 0.46)
		k.blob(at, Vector3.ONE * 0.1, color if i % 2 else color.lightened(0.25), 0.1, i)
		k.blob(at + Vector3.UP * 0.05, Vector3.ONE * 0.05, color.darkened(0.15))


static func _medal(k, color: Color):
	var at = _surface(0.42, -0.42, 1.03)
	k.beam(at + Vector3(-0.07, 0.17, 0.03), at, 0.05, Color("c8402f"))
	k.beam(at + Vector3(0.07, 0.17, 0.03), at, 0.05, Color("f4f1ea"))
	k.blob(at + Vector3(0, -0.05, -0.02), Vector3(0.1, 0.1, 0.05), color)


static func _cape(k, color: Color):
	var PARTS: int = 8
	for i in PARTS:
		var a = PI - 1.15 + 2.3 * i / PARTS
		var b = PI - 1.15 + 2.3 * (i + 1) / PARTS
		var rows: Array = [[0.32, 1.05], [-0.15, 1.12], [-0.75, 1.32]]
		for r in rows.size() - 1:
			var quad: Array = [_surface(a, rows[r][0], rows[r][1]), _surface(b, rows[r][0], rows[r][1]),
					_surface(b, rows[r + 1][0], rows[r + 1][1]), _surface(a, rows[r + 1][0], rows[r + 1][1])]
			k.face(quad, Vector3.ZERO, color if i % 2 else color.lightened(0.06))
			k.face(quad, quad[0] * 6.0, color.darkened(0.25))
	for side in [-1.0, 1.0]:
		k.blob(_surface(PI + side * 1.15, 0.32, 1.06), Vector3.ONE * 0.06, Color("d9a441"))


static func _backpack(k, color: Color):
	k.box(Vector3(0, -0.32, 0.66), Vector3(0.56, 0.6, 0.26), color)
	k.box(Vector3(0, 0.12, 0.67), Vector3(0.6, 0.2, 0.3), color.darkened(0.15))
	k.box(Vector3(0, -0.26, 0.82), Vector3(0.38, 0.28, 0.1), color.lightened(0.1))
	for side in [-1.0, 1.0]:
		var previous = Vector3(side * 0.22, 0.28, 0.6)
		for i in range(1, 7):
			var point = _surface(PI - side * 0.35 - side * 1.9 * i / 6.0, 0.42 - 0.12 * i, 1.03)
			k.beam(previous, point, 0.07, color.darkened(0.3))
			previous = point


## Udeng: the Balinese headcloth, higher on one side with a knot in front.
static func _udeng(k, color: Color):
	k.cylinder(Vector3(0, 0.36, 0), 0.5, 0.46, 0.13, 14, color)
	k.cylinder(Vector3(0, 0.39, 0), 0.505, 0.5, 0.035, 14, Color("d9a441"))
	k.cylinder(Vector3(0, 0.49, 0), 0.44, 0.2, 0.1, 14, color.darkened(0.08))
	for back in [-1.0, 1.0]:
		k.face([Vector3(-0.34, 0.46, -0.3), Vector3(0.36, 0.46, -0.3), Vector3(0.22, 0.86, -0.18), Vector3(-0.1, 0.66, -0.24)], Vector3(0, 0.6, back * 9.0), color.darkened(0.05) if back > 0.0 else color.darkened(0.2))
	k.blob(Vector3(0, 0.47, -0.47), Vector3(0.08, 0.07, 0.06), color.darkened(0.12))


static func _beanie(k, color: Color):
	k.cylinder(Vector3(0, 0.32, 0), 0.54, 0.52, 0.13, 16, color.lightened(0.2))
	k.cylinder(Vector3(0, 0.45, 0), 0.5, 0.4, 0.14, 16, color)
	k.cylinder(Vector3(0, 0.59, 0), 0.4, 0.14, 0.12, 16, color.darkened(0.06))
	k.blob(Vector3(0, 0.76, 0), Vector3.ONE * 0.11, Color.white)


static func _straw_hat(k, color: Color):
	k.cylinder(Vector3(0, 0.4, 0), 0.8, 0.78, 0.05, 18, color)
	k.cylinder(Vector3(0, 0.45, 0), 0.42, 0.38, 0.09, 16, Color("c8402f"))
	k.cylinder(Vector3(0, 0.54, 0), 0.4, 0.3, 0.16, 16, color.lightened(0.08))


static func _explorer(k, color: Color):
	k.xf = Transform(U.scale_basis(Vector3(0.92, 1, 1.12)), Vector3(0, 0.4, 0))
	k.cylinder(Vector3.ZERO, 0.68, 0.7, 0.05, 16, color)
	k.cylinder(Vector3(0, 0.05, 0), 0.43, 0.41, 0.07, 16, color.darkened(0.45))
	k.cylinder(Vector3(0, 0.12, 0), 0.42, 0.34, 0.2, 16, color.lightened(0.05))
	k.box(Vector3(0, 0.3, 0), Vector3(0.12, 0.03, 0.46), color.darkened(0.2))
	k.xf = Transform.IDENTITY


static func _chef(k, color: Color):
	k.cylinder(Vector3(0, 0.38, 0), 0.42, 0.42, 0.24, 16, color)
	for i in 7:
		var a = TAU * i / 7.0
		k.blob(Vector3(cos(a) * 0.27, 0.72, sin(a) * 0.27), Vector3(0.24, 0.19, 0.24), color)
	k.blob(Vector3(0, 0.82, 0), Vector3(0.28, 0.16, 0.28), color)


static func _helmet(k, color: Color):
	k.cylinder(Vector3(0, 0.34, 0), 0.56, 0.54, 0.05, 18, color.darkened(0.1))
	k.cylinder(Vector3(0, 0.39, 0), 0.52, 0.42, 0.2, 18, color)
	k.cylinder(Vector3(0, 0.59, 0), 0.42, 0.16, 0.12, 18, color.lightened(0.08))
	k.box(Vector3(0, 0.34, -0.56), Vector3(0.6, 0.05, 0.28), color.darkened(0.1))
	k.box(Vector3(0, 0.6, 0), Vector3(0.12, 0.15, 0.62), color.lightened(0.18))


static func _party_hat(k, color: Color):
	for i in 5:
		var r = 0.3 - i * 0.055
		k.cylinder(Vector3(0, 0.5 + i * 0.15, 0), r, r - 0.055, 0.15, 14, color if i % 2 == 0 else Color("f2c230"))
	k.blob(Vector3(0, 1.28, 0), Vector3.ONE * 0.1, Color.white)


static func _star_crown(k, color: Color):
	k.cylinder(Vector3(0, 0.42, 0), 0.46, 0.47, 0.12, 15, color)
	for i in 5:
		var a = TAU * i / 5.0 - PI * 0.5
		var out = Vector3(cos(a), 0, sin(a))
		var across = out.cross(Vector3.UP) * 0.2
		var at = out * 0.46 + Vector3.UP * 0.54
		k.face([at - across, at + across, at + Vector3.UP * 0.26 + out * 0.04], Vector3.UP * 0.6, color.lightened(0.08))
		k.face([at - across, at + across, at + Vector3.UP * 0.26 + out * 0.04], out * 9.0, color.darkened(0.2))
		k.blob(at + Vector3.UP * 0.27 + out * 0.04, Vector3.ONE * 0.06, [Color("c8402f"), Color("2f6fae"), Color("3f9f6b")][i % 3])


static func _headphones(k, color: Color):
	var previous = Vector3.ZERO
	for i in 11:
		var a = PI * i / 10.0
		var at = Vector3(cos(a) * 0.68, 0.1 + sin(a) * 0.6, 0.06)
		if i > 0:
			k.beam(previous, at, 0.07, Color("2a2c32"))
		previous = at
	for side in [-1.0, 1.0]:
		k.xf = Transform(Basis(Vector3.BACK, PI * 0.5), Vector3(side * 0.64, 0.08, 0.06))
		k.cylinder(Vector3(0, -0.08, 0), 0.2, 0.2, 0.16, 14, color)
		k.cylinder(Vector3(0, -0.1, 0), 0.12, 0.12, 0.2, 10, color.lightened(0.35))
		k.xf = Transform.IDENTITY


static func _headband(k, color: Color):
	k.cylinder(Vector3(0, 0.36, 0), 0.505, 0.45, 0.1, 18, color)
	k.blob(Vector3(0.1, 0.4, 0.5), Vector3(0.08, 0.07, 0.06), color.darkened(0.1))
	for x in [0.04, 0.2]:
		k.beam(Vector3(0.1, 0.4, 0.52), Vector3(x, 0.08, 0.72), 0.08, color.darkened(0.12))


static func _bow(k, color: Color):
	for side in [-1.0, 1.0]:
		for back in [-1.0, 1.0]:
			k.face([Vector3(0, 0.62, -0.12), Vector3(side * 0.34, 0.84, -0.12), Vector3(side * 0.36, 0.5, -0.12)], Vector3(0, 0.6, back * 9.0), color if back > 0.0 else color.darkened(0.15))
		k.blob(Vector3(side * 0.2, 0.66, -0.12), Vector3(0.15, 0.11, 0.09), color)
	k.blob(Vector3(0, 0.63, -0.13), Vector3(0.08, 0.1, 0.1), color.darkened(0.2))


static func _graduate(k, color: Color):
	k.cylinder(Vector3(0, 0.4, 0), 0.44, 0.42, 0.16, 14, color)
	k.box(Vector3(0, 0.56, 0), Vector3(0.92, 0.05, 0.92), color.lightened(0.06))
	k.beam(Vector3(0, 0.63, 0), Vector3(0.44, 0.62, -0.3), 0.025, Color("d9a441"))
	k.beam(Vector3(0.44, 0.62, -0.3), Vector3(0.45, 0.36, -0.31), 0.03, Color("d9a441"))
	k.box(Vector3(0.45, 0.26, -0.31), Vector3(0.07, 0.12, 0.07), Color("d9a441"))


static func _tuft(k, color: Color):
	for i in 5:
		var side = (i - 2) * 0.1
		k.beam(Vector3(side * 0.6, 0.56, -0.05), Vector3(side * 1.6, 0.84 - abs(side) * 0.5, -0.2), 0.09, color if i % 2 else color.lightened(0.1))


static func _curls(k, color: Color):
	for ring in 3:
		var count: int = [10, 7, 1][ring]
		for i in count:
			var a = TAU * (i + 0.5 * ring) / count
			var r: float = [0.44, 0.25, 0.0][ring]
			k.blob(Vector3(cos(a) * r, [0.45, 0.6, 0.66][ring], sin(a) * r), Vector3.ONE * 0.165, color if i % 2 else color.lightened(0.07), 0.08, i + ring)


static func _ponytail(k, color: Color):
	k.cylinder(Vector3(0, 0.42, 0.04), 0.45, 0.36, 0.1, 16, color)
	k.cylinder(Vector3(0, 0.52, 0.04), 0.36, 0.1, 0.09, 16, color.lightened(0.06))
	k.blob(Vector3(0, 0.6, 0.36), Vector3(0.09, 0.09, 0.09), Color("e36a8a"))
	k.blob(Vector3(0, 0.56, 0.55), Vector3(0.15, 0.17, 0.17), color)
	k.blob(Vector3(0, 0.36, 0.7), Vector3(0.12, 0.2, 0.12), color.darkened(0.06))


static func _spikes(k, color: Color):
	for i in 7:
		var z = -0.34 + i * 0.12
		var y = sqrt(max(0.36 - z * z, 0.0))
		k.cylinder(Vector3(0, y - 0.05, z), 0.1, 0.01, 0.26, 6, color if i % 2 else color.lightened(0.14))


static func _sunglasses(k, color: Color):
	for side in [-1.0, 1.0]:
		var previous = Vector3.ZERO
		var middle = _surface(side * 0.36, 0.2, 1.13)
		for i in 13:
			var a = TAU * i / 12.0
			var point = _surface(side * 0.36 + cos(a) * 0.31, 0.2 + sin(a) * 0.23, 1.11)
			if i > 0:
				k.face([middle, previous, point], Vector3.ZERO, color if i < 8 else color.lightened(0.16))
			previous = point
		k.beam(_surface(side * 0.66, 0.26, 1.1), _surface(side * 1.35, 0.26, 1.03), 0.04, color)
	k.beam(_surface(-0.08, 0.24, 1.12), _surface(0.08, 0.24, 1.12), 0.05, color)


static func _goggles(k, color: Color):
	for side in [-1.0, 1.0]:
		var previous = Vector3.ZERO
		for i in 13:
			var a = TAU * i / 12.0
			var point = _surface(side * 0.37 + cos(a) * 0.33, 0.2 + sin(a) * 0.33, 1.1)
			if i > 0:
				k.beam(previous, point, 0.075, color)
			previous = point
	var last = _surface(0.68, 0.2, 1.06)
	for i in range(1, 9):
		var at = _surface(0.68 + (TAU - 1.36) * i / 8.0, 0.2, 1.05)
		k.beam(last, at, 0.05, Color("2a2c32"))
		last = at


static func _bowtie(k, color: Color):
	var at = _surface(0.0, -0.38, 1.06)
	for side in [-1.0, 1.0]:
		k.face([at, at + Vector3(side * 0.24, 0.12, 0.0), at + Vector3(side * 0.24, -0.1, 0.0)], Vector3.ZERO, color)
		k.blob(at + Vector3(side * 0.13, 0, 0), Vector3(0.11, 0.08, 0.05), color)
	k.blob(at, Vector3(0.05, 0.07, 0.06), color.darkened(0.2))


static func _necktie(k, color: Color):
	_patch(k, -0.07, 0.07, -0.42, -0.3, 1.05, color.darkened(0.15))
	var previous = [0.05, -0.42]
	for step in [[0.1, -0.6], [0.14, -0.86], [0.0, -1.02]]:
		k.face([_surface(-previous[0], previous[1], 1.05), _surface(previous[0], previous[1], 1.05), _surface(step[0] * 1.2, step[1], 1.05), _surface(-step[0] * 1.2, step[1], 1.05)], Vector3.ZERO, color)
		previous = [step[0] * 1.2, step[1]]


static func _garland(k, color: Color):
	for i in 18:
		var a = TAU * i / 18.0
		var at = _surface(a, -0.42 - 0.18 * cos(a), 1.07)
		k.blob(at, Vector3.ONE * 0.085, color if i % 3 else Color("fbf8f1"), 0.12, i)


static func _bandana(k, color: Color):
	k.cylinder(Vector3(0, -0.34, 0), 0.56, 0.6, 0.09, 18, color)
	k.face([_surface(-0.75, -0.42, 1.06), _surface(0.75, -0.42, 1.06), _surface(0.0, -0.95, 1.08)], Vector3.ZERO, color.lightened(0.07))
	for x in [-0.3, 0.0, 0.3]:
		k.blob(_surface(x, -0.55, 1.07), Vector3.ONE * 0.03, Color.white)


## Woven cloth round the lower part, with a lighter head panel in front.
static func _sarong(k, color: Color):
	for i in 24:
		var a = TAU * i / 24.0
		var b = TAU * (i + 1) / 24.0
		var panel = i in [0, 1, 23, 22]
		for r in 3:
			var top = [-0.52, -0.75, -0.95][r]
			var end = [-0.75, -0.95, -1.2][r]
			var shade = color.lightened(0.22) if panel else color
			_patch(k, a, b, end, top, 1.04, shade.darkened(0.14) if (i + r) % 2 else shade)
	var last = _surface(0.0, -0.52, 1.05)
	for i in range(1, 19):
		var at = _surface(TAU * i / 18.0, -0.52, 1.05)
		k.beam(last, at, 0.04, Color("d9a441"))
		last = at


static func _apron(k, color: Color):
	for i in 6:
		var a = -0.6 + 0.2 * i
		_patch(k, a, a + 0.2, -0.72, -0.3, 1.04, color)
		_patch(k, a * 1.3, (a + 0.2) * 1.3, -1.1, -0.72, 1.05, color.darkened(0.04))
	_patch(k, -0.28, 0.28, -0.9, -0.68, 1.075, color.darkened(0.16))
	for side in [-1.0, 1.0]:
		k.beam(_surface(side * 0.6, -0.32, 1.04), _surface(side * 1.5, -0.1, 1.03), 0.035, color.darkened(0.2))


static func _vest(k, color: Color):
	for side in [-1.0, 1.0]:
		for i in 5:
			var a = 0.22 + i * 0.27
			for r in 3:
				var top = [-0.16, -0.45, -0.72][r]
				var end = [-0.45, -0.72, -1.05][r]
				_patch(k, side * a, side * (a + 0.27), end, top, 1.04, Color("e8e6dc") if r == 1 else color)
		k.beam(_surface(side * 0.22, -0.16, 1.05), _surface(side * 0.22, -1.05, 1.05), 0.03, color.darkened(0.3))


static func _sash(k, color: Color):
	for i in 12:
		var a = -1.0 + 2.0 * i / 12.0
		var b = -1.0 + 2.0 * (i + 1) / 12.0
		var y = -0.25 - 0.5 * (a + 1.0) * 0.6
		var z = -0.25 - 0.5 * (b + 1.0) * 0.6
		k.face([_surface(a, y, 1.05), _surface(b, z, 1.05), _surface(b, z - 0.2, 1.05), _surface(a, y - 0.2, 1.05)], Vector3.ZERO, color if i % 2 else color.lightened(0.12))
	k.blob(_surface(1.0, -0.95, 1.06), Vector3.ONE * 0.08, Color("c8402f"))


static func _overalls(k, color: Color):
	for i in 20:
		var a = TAU * i / 20.0
		_patch(k, a, a + TAU / 20.0, -1.2, -0.66, 1.035, color)
	_patch(k, -0.42, 0.0, -0.68, -0.34, 1.045, color.lightened(0.05))
	_patch(k, 0.0, 0.42, -0.68, -0.34, 1.045, color.lightened(0.05))
	_patch(k, -0.18, 0.18, -0.6, -0.44, 1.07, color.darkened(0.15))
	for side in [-1.0, 1.0]:
		k.beam(_surface(side * 0.36, -0.36, 1.05), _surface(side * 1.2, 0.05, 1.03), 0.07, color.darkened(0.08))
		k.blob(_surface(side * 0.36, -0.38, 1.07), Vector3.ONE * 0.04, Color("d9a441"))


static func _wings(k, color: Color):
	for side in [-1.0, 1.0]:
		for part in [[Vector3(0.08, 0.15, 0.62), Vector3(0.5, 0.75, 0.8), Vector3(0.98, 0.7, 0.9), Vector3(0.92, 0.2, 0.86), Vector3(0.1, -0.05, 0.63)],
				[Vector3(0.1, 0.0, 0.62), Vector3(0.8, 0.08, 0.84), Vector3(0.74, -0.4, 0.82), Vector3(0.3, -0.38, 0.7)]]:
			var outline = []
			var middle = Vector3.ZERO
			for p in part:
				outline.append(Vector3(p.x * side, p.y, p.z))
				middle += outline[-1] / part.size()
			var inner = []
			for p in outline:
				inner.append(middle.linear_interpolate(p, 0.6))
			for back in [-1.0, 1.0]:
				k.face(outline, middle + Vector3(0, 0, back * 9.0), color)
				var lifted = []
				for p in inner:
					lifted.append(p - Vector3(0, 0, back * 0.015))
				k.face(lifted, middle + Vector3(0, 0, back * 9.0), color.lightened(0.45))


static func _guitar(k, color: Color):
	k.xf = Transform(Basis(Vector3.BACK, 0.6), Vector3(0, -0.1, 0.72))
	for part in [[-0.22, 0.3], [0.1, 0.22]]:
		k.blob(Vector3(0, part[0], 0), Vector3(part[1], part[1], 0.1), color)
	k.box(Vector3(0, 0.2, 0), Vector3(0.09, 0.72, 0.06), color.darkened(0.45))
	k.box(Vector3(0, 0.92, 0), Vector3(0.16, 0.18, 0.06), color.darkened(0.55))
	k.blob(Vector3(0, -0.04, 0.08), Vector3(0.08, 0.08, 0.04), Color("22242a"))
	k.xf = Transform.IDENTITY


static func _basket(k, color: Color):
	for i in 4:
		var r = 0.27 + i * 0.03
		k.cylinder(Vector3(0, -0.42 + i * 0.16, 0.72), r, r + 0.03, 0.16, 12, color if i % 2 else color.darkened(0.12))
	for i in 5:
		k.blob(Vector3(cos(i * 1.3) * 0.17, 0.26, 0.72 + sin(i * 1.3) * 0.17), Vector3(0.13, 0.12, 0.13), [Color("e4572e"), Color("7fae4a"), Color("f2c230")][i % 3])


static func _balloon(k, color: Color):
	k.beam(Vector3(0.6, -0.15, 0.1), Vector3(0.72, 1.2, 0.15), 0.02, Color("f4f1ea"))
	k.blob(Vector3(0.72, 1.55, 0.15), Vector3(0.32, 0.38, 0.32), color)
	k.cylinder(Vector3(0.72, 1.12, 0.15), 0.06, 0.02, 0.08, 6, color.darkened(0.2))
	k.blob(Vector3(0.6, 1.68, -0.08), Vector3(0.06, 0.08, 0.05), color.lightened(0.6))


static func _lantern(k, color: Color):
	k.beam(Vector3(0.58, 0.1, 0.0), Vector3(0.86, 0.5, -0.1), 0.05, Color("6b4226"))
	k.beam(Vector3(0.86, 0.5, -0.1), Vector3(0.86, 0.32, -0.1), 0.02, Color("2a2c32"))
	k.cylinder(Vector3(0.86, 0.22, -0.1), 0.13, 0.05, 0.1, 8, color)
	k.cylinder(Vector3(0.86, -0.04, -0.1), 0.11, 0.11, 0.26, 8, MeshKit.lamp(Color("ffdf9a")))
	k.cylinder(Vector3(0.86, -0.1, -0.1), 0.13, 0.13, 0.06, 8, color.darkened(0.1))


static func _satchel(k, color: Color):
	k.box(Vector3(0.66, -0.4, 0.05), Vector3(0.18, 0.34, 0.42), color)
	k.box(Vector3(0.7, -0.2, 0.05), Vector3(0.16, 0.16, 0.45), color.darkened(0.15))
	k.blob(Vector3(0.79, -0.18, 0.05), Vector3.ONE * 0.04, Color("d9a441"))
	k.beam(Vector3(0.64, -0.06, 0.2), Vector3(0.42, 0.44, 0.12), 0.05, color.darkened(0.25))


static func _kite(k, color: Color):
	k.beam(Vector3(0.6, -0.1, 0.1), Vector3(0.95, 1.25, 0.3), 0.015, Color("f4f1ea"))
	var c = Vector3(0.98, 1.5, 0.32)
	var points = [c + Vector3(0, 0.42, 0), c + Vector3(0.32, 0.06, 0), c + Vector3(0, -0.44, 0), c + Vector3(-0.32, 0.06, 0)]
	for i in 4:
		for back in [-1.0, 1.0]:
			k.face([c + Vector3(0, 0.06, 0), points[i], points[(i + 1) % 4]], c + Vector3(0, 0, back * 9.0), color if i % 2 else Color("f2c230"))
	for i in 3:
		k.box(c + Vector3(0.04 * (i % 2), -0.6 - i * 0.16, 0), Vector3(0.14, 0.05, 0.02), color.lightened(0.2))


static func _butterflies(k, color: Color):
	for at in [Vector3(-0.72, 0.62, -0.2), Vector3(0.66, 0.86, 0.1), Vector3(-0.35, 1.02, 0.25)]:
		for side in [-1.0, 1.0]:
			for back in [-1.0, 1.0]:
				k.face([at, at + Vector3(side * 0.15, 0.13, -0.05), at + Vector3(side * 0.17, 0.0, 0.0), at + Vector3(side * 0.1, -0.1, 0.04)], at + Vector3(0, 0, back * 9.0), color)
		k.beam(at + Vector3(0, 0.07, -0.02), at + Vector3(0, -0.07, 0.02), 0.03, Color("2a2c32"))


static func _stars(k, color: Color):
	for i in 6:
		var a = TAU * i / 6.0
		var c = Vector3(cos(a) * 0.8, 0.72 + 0.08 * (i % 2), sin(a) * 0.8)
		for back in [-1.0, 1.0]:
			for arm in 5:
				var b = PI * 0.5 + TAU * arm / 5.0
				k.face([c, c + Vector3(cos(b - 0.6), sin(b - 0.6), 0) * 0.055, c + Vector3(cos(b), sin(b), 0) * 0.14, c + Vector3(cos(b + 0.6), sin(b + 0.6), 0) * 0.055], c + Vector3(0, 0, back * 9.0), MeshKit.lamp(color if i % 2 else color.lightened(0.3)))


static func _leaves(k, color: Color):
	k.beam(Vector3(0, 0.56, 0), Vector3(0, 0.78, -0.02), 0.045, color.darkened(0.25))
	for side in [-1.0, 1.0]:
		for back in [-1.0, 1.0]:
			k.face([Vector3(0, 0.76, 0), Vector3(side * 0.16, 0.95, 0), Vector3(side * 0.36, 0.94, 0), Vector3(side * 0.2, 0.78, 0)], Vector3(0, 0.85, back * 9.0), color if side < 0.0 else color.lightened(0.12))


## Piece of cloth that follows the ball.
static func _patch(k, from: float, to: float, low: float, high: float, out: float, color: Color):
	k.face([_surface(from, low, out), _surface(to, low, out), _surface(to, high, out), _surface(from, high, out)], Vector3.ZERO, color)


static func _surface(yaw: float, pitch: float, out: float):
	return Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)) * 0.6 * out


static func _fn_accessory_library0(choice, entry):
	return choice[0] == entry["type"]


static func _fn_accessory_library1(other, entry):
	return other["type"] == entry["type"]
