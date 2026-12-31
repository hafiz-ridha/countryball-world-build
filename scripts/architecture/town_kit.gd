class_name TownKit
extends Reference
## Parts from which the buildings of a town are put together: wings with
## windows, roofs in the manner of a country, doors, signs and arcades.
## Measures: a storey is 3 m, a door 2.1 m, a Countryball 1.2 m.

const STOREY = 3.0
const DOOR = 2.1
const WHITE = Color("f6f2e8")
const DARK = Color("33363b")
const STONE = Color("a9a59b")
const GLASS = Color("4f8796")
const WOOD = Color("8a5a36")
const GOLD = Color("d9a441")
const GREEN = Color("5a9e58")
const RED = Color("c8402f")
const BLUE = Color("2f6fae")

const NORMALS = [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(0, 0, -1), Vector3(-1, 0, 0)]


static func known(country: String):
	return style(country).get("code", "") == country


## How a country builds: roof, walls and trim.
static func style(country: String):
	if St.town_styles.empty():
		var all = JsonData.load_dict("res://data/architecture/styles.json")
		for id in all:
			var s = all[id]
			for key in ["wall", "trim", "tile", "second", "shutter", "timber", "lattice"]:
				if s.has(key):
					s[key] = Color(s[key])
			s["code"] = id
			St.town_styles[id] = s
	if St.town_styles.has(country):
		return St.town_styles[country]
	match country:
		"id": return {"id": "id", "roof": "hip", "wall": Color("f3e6cc"), "trim": Color("7a4a2a"), "tile": Color("b5552f"), "second": Color("dfe8d8"), "arch": false}
		"my": return {"id": "my", "roof": "gable", "wall": Color("f2efe6"), "trim": Color("3f6f6a"), "tile": Color("8c3b34"), "second": Color("cfe0e6"), "arch": false}
	return {"id": "sa", "roof": "flat", "wall": Color("dcc092"), "trim": Color("8a6238"), "tile": Color("c49a62"), "second": Color("ecdcb9"), "arch": true}


## Rectangle on one side of a box whose middle is `c` and half size `half`;
## 0 is the front (+Z), then counted to the right.
static func quad(k, side: int, c: Vector3, half: Vector2, u: float, y: float, w: float, h: float, color: Color, out = 0.03):
	var n = NORMALS[side]
	var t = Vector3(n.z, 0, -n.x)
	var at = c + n * ((half.y if side % 2 == 0 else half.x) + out) + t * u
	k.face([at + t * -w * 0.5 + Vector3.UP * y, at + t * w * 0.5 + Vector3.UP * y,
			at + t * w * 0.5 + Vector3.UP * (y + h), at + t * -w * 0.5 + Vector3.UP * (y + h)], at - n + Vector3.UP * (y + h * 0.5), color)


## Block standing on `c` with rows of windows. `kind`: "sash", "tall", "band",
## "arch", "grid" or "none"; `free` lists sides whose ground floor stays empty.
static func wing(k, c: Vector3, size: Vector3, color: Color, floors: int, kind = "sash", free = [0], glass = GLASS):
	k.box(c, size, color, true)
	k.box(c, Vector3(size.x + 0.12, 0.3, size.z + 0.12), color.darkened(0.25))
	var half = Vector2(size.x, size.z) * 0.5
	var storey = size.y / floors
	var lit = MeshKit.window(glass)
	for side in 4:
		var length = size.x if side % 2 == 0 else size.z
		var n = U.maxi(int(length / 2.1), 1)
		for f in floors:
			if kind == "none" or (f == 0 and side in free):
				continue
			var y = f * storey
			if kind == "band":
				quad(k, side, c, half, 0, y + storey * 0.32, length - 0.7, storey * 0.42, lit if (f * 3 + side) % 4 else glass)
				continue
			if kind == "grid":
				quad(k, side, c, half, 0, y + 0.18, length - 0.3, storey - 0.3, glass)
			for i in n:
				var u = (i - (n - 1) * 0.5) * length / n
				var pane = lit if (i * 5 + f * 3 + side) % 3 else glass
				match kind:
					"tall":
						quad(k, side, c, half, u, y + storey * 0.18, 0.86, storey * 0.66, WHITE)
						quad(k, side, c, half, u, y + storey * 0.21, 0.66, storey * 0.6, pane, 0.05)
						_trims(k, side, c, half, u, y + storey * 0.18, 0.86, storey * 0.66, length / n)
					"grid":
						quad(k, side, c, half, u, y + 0.3, length / n - 0.22, storey - 0.54, pane, 0.05)
					"arch":
						quad(k, side, c, half, u, y + storey * 0.28, 0.7, storey * 0.36, pane)
						var nn = NORMALS[side]
						var t = Vector3(nn.z, 0, -nn.x)
						var at = c + nn * ((half.y if side % 2 == 0 else half.x) + 0.03) + t * u + Vector3.UP * (y + storey * 0.64)
						k.face([at - t * 0.35, at + t * 0.35, at + t * 0.22 + Vector3.UP * 0.25, at + Vector3.UP * 0.36, at - t * 0.22 + Vector3.UP * 0.25], at - nn, pane)
					_:
						quad(k, side, c, half, u, y + storey * 0.28, 1.12, storey * 0.44, WHITE)
						quad(k, side, c, half, u, y + storey * 0.31, 0.94, storey * 0.38, pane, 0.05)
						_trims(k, side, c, half, u, y + storey * 0.28, 1.12, storey * 0.44, length / n)
	if floors > 1 and kind != "band" and kind != "grid":
		for f in range(1, floors):
			k.box(c + Vector3.UP * (f * storey - 0.06), Vector3(size.x + 0.08, 0.12, size.z + 0.08), St.town_style.get("timber", color.darkened(0.12)))
	if St.town_style.has("timber") and kind in ["sash", "tall"] and floors < 4:
		# Beams in the walls of the upper floors.
		for side in 4:
			var length = size.x if side % 2 == 0 else size.z
			var m = U.maxi(int(length / 2.1), 1)
			for f in range(1 if floors > 1 else 0, floors):
				for i in m + 1:
					quad(k, side, c, half, (i / float(m) - 0.5) * (length - 0.16), f * storey, 0.16, storey, St.town_style["timber"], 0.02)


## Shutters and lattices, where the country has them.
static func _trims(k, side: int, c: Vector3, half: Vector2, u: float, y: float, w: float, h: float, room: float):
	var s = St.town_style
	if s.has("shutter") and room > w + 0.7:
		for end in [-1.0, 1.0]:
			quad(k, side, c, half, u + end * (w * 0.5 + 0.17), y, 0.3, h, s["shutter"], 0.045)
	if s.has("lattice"):
		quad(k, side, c, half, u, y, 0.07, h, s["lattice"], 0.065)
		for part in [0.33, 0.66]:
			quad(k, side, c, half, u, y + h * part, w, 0.06, s["lattice"], 0.065)


## Roof over a rectangle, as the country makes them. `c` is at the eaves.
static func roof(k, s: Dictionary, c: Vector3, w: float, d: float, h: float, color: Color):
	match s["roof"]:
		"hip": hip(k, c, w, d, h, color)
		"gable": gable(k, c, w, d, h, color, s["wall"])
		_: parapet(k, c, w - 0.8, d - 0.8, color)


## A roof of the named kind, whatever the country.
static func top(k, kind: String, c: Vector3, w: float, d: float, h: float, color: Color, wall: Color):
	match kind:
		"hip": _hip(k, c, w, d, h, color)
		"gable": _gable(k, c, w, d, h, color, wall)
		"front":
			# The gable looks at the street.
			var keep = k.xf
			k.xf = keep * Transform(Basis(Vector3.UP, PI * 0.5), c)
			_gable(k, Vector3.ZERO, max(d, w + 0.001), w, h, color, wall)
			k.xf = keep
		"temple": _temple(k, c, w, d, h, color, wall)
		"thai": _thai(k, c, w, d, h, color, wall)
		"mansard": _mansard(k, c, w, d, h, color)
		"barn": _barn(k, c, w, d, h, color, wall)
		"najd": _rim(k, c, w, d, color, "najd")
		"merlon": _rim(k, c, w, d, color, "merlon")
		"rim": _rim(k, c, w, d, color, "plain")
		"deck": deck(k, c, w, d, color)
		"shed":
			var x = w * 0.5
			var z = d * 0.5
			var slab = [c + Vector3(-x, 0, z), c + Vector3(x, 0, z), c + Vector3(x, h, -z), c + Vector3(-x, h, -z)]
			k.face(slab, c + Vector3(0, -30, 0), color)
			k.face(slab, c + Vector3(0, 60, 0), color.darkened(0.4))
			for side in [-1.0, 1.0]:
				k.face([c + Vector3(side * (x - 0.3), 0, z - 0.3), c + Vector3(side * (x - 0.3), 0, -z + 0.3), c + Vector3(side * (x - 0.3), h * 0.96, -z + 0.3)], c, wall)
			k.face([c + Vector3(-x + 0.3, 0, -z + 0.3), c + Vector3(x - 0.3, 0, -z + 0.3), c + Vector3(x - 0.3, h * 0.96, -z + 0.3), c + Vector3(-x + 0.3, h * 0.96, -z + 0.3)], c, wall)


## Hip-and-gable roof with the raised corners of East Asia.
static func _temple(k, c: Vector3, w: float, d: float, h: float, color: Color, wall: Color):
	var keep = k.xf
	if d > w:
		k.xf = keep * Transform(Basis(Vector3.UP, PI * 0.5), c) * Transform(Basis.IDENTITY, -c)
		var t = w
		w = d
		d = t
	var up = 0.32 + min(w, d) * 0.035
	var inner = Vector2(w - d * 0.42, d * 0.5)
	var low = h * 0.42
	var edge = color.darkened(0.3)
	for side in [-1.0, 1.0]:
		# Eaves that rise towards the corners.
		for row in 2:
			var a = row / 2.0
			var b = (row + 1) / 2.0
			var y = [low * a * 0.8, low * b if row == 1 else low * 0.4]
			var half_a = Vector2(w, d).linear_interpolate(inner, a) * 0.5
			var half_b = Vector2(w, d).linear_interpolate(inner, b) * 0.5
			var lift = up if row == 0 else up * 0.35
			var lift_b = up * 0.35 if row == 0 else 0.0
			var shade = color if row == 0 else color.darkened(0.08)
			for flip in [-1.0, 1.0]:
				var strip = [c + Vector3(0, y[0], side * half_a.y), c + Vector3(flip * half_a.x * 0.7, y[0] + lift * 0.12, side * half_a.y), c + Vector3(flip * half_a.x, y[0] + lift, side * half_a.y),
						c + Vector3(flip * half_b.x, y[1] + lift_b, side * half_b.y), c + Vector3(0, y[1], side * half_b.y)]
				_two(k, [strip[0], strip[1], strip[3], strip[4]], c, shade)
				_two(k, [strip[1], strip[2], strip[3]], c, shade)
				strip = [c + Vector3(side * half_a.x, y[0], 0), c + Vector3(side * half_a.x, y[0] + lift * 0.12, flip * half_a.y * 0.7), c + Vector3(side * half_a.x, y[0] + lift, flip * half_a.y),
						c + Vector3(side * half_b.x, y[1] + lift_b, flip * half_b.y), c + Vector3(side * half_b.x, y[1], 0)]
				_two(k, [strip[0], strip[1], strip[3], strip[4]], c, shade)
				_two(k, [strip[1], strip[2], strip[3]], c, shade)
		for flip in [-1.0, 1.0]:
			k.beam(c + Vector3(side * w * 0.5, up + 0.05, flip * d * 0.5), c + Vector3(side * inner.x * 0.5, low, flip * inner.y * 0.5), 0.16, edge)
			k.beam(c + Vector3(side * w * 0.5, up + 0.02, flip * d * 0.5), c + Vector3(side * w * 0.5 + side * 0.18, up + 0.34, flip * d * 0.5 + flip * 0.18), 0.12, edge)
	_gable(k, c + Vector3(0, low - 0.02, 0), inner.x + 0.5, inner.y + 0.1, h - low, color, wall)
	for side in [-1.0, 1.0]:
		k.box(c + Vector3(side * (inner.x * 0.5 + 0.12), h - 0.05, 0), Vector3(0.22, 0.42, 0.34), edge)
	k.xf = keep


static func _two(k, points: Array, c: Vector3, color: Color):
	k.face(points, c + Vector3(0, -30, 0), color)
	k.face(points, c + Vector3(0, 60, 0), color.darkened(0.45))


## Steep gables, one above another, with golden finials.
static func _thai(k, c: Vector3, w: float, d: float, h: float, color: Color, wall: Color):
	var long = max(w, d)
	for i in 3:
		var part = 1.0 - i * 0.2
		var at = c + Vector3.UP * h * 0.11 * i
		var a = w * part if w >= d else w * (1.0 - i * 0.05)
		var b = d * part if d > w else d * (1.0 - i * 0.05)
		_gable(k, at, a, b, h * 0.8, color if i % 2 == 0 else color.lightened(0.12), wall)
		for side in [-1.0, 1.0]:
			var end = (Vector3(side * a * 0.5, 0, 0) if w >= d else Vector3(0, 0, side * b * 0.5)) + at + Vector3.UP * h * 0.8
			var out = (Vector3(side, 0, 0) if w >= d else Vector3(0, 0, side)) * long * 0.02
			k.beam(end, end + out + Vector3.UP * h * 0.12, 0.1, GOLD)
			k.beam(end + out + Vector3.UP * h * 0.12, end - out * 0.4 + Vector3.UP * h * 0.26, 0.07, GOLD)


## Steep slate sides with dormers under a low top.
static func _mansard(k, c: Vector3, w: float, d: float, h: float, color: Color):
	var cut = min(1.3, min(w, d) * 0.16)
	k.box(c, Vector3(w, 0.2, d), WHITE)
	k.frustum(c + Vector3.UP * 0.2, Vector2(w - 0.2, d - 0.2), Vector2(w - cut * 2.0, d - cut * 2.0), h * 0.78, color)
	k.frustum(c + Vector3.UP * (0.2 + h * 0.78), Vector2(w - cut * 2.0 + 0.16, d - cut * 2.0 + 0.16), Vector2(max(w - d, 0.4), 0.4) if w >= d else Vector2(0.4, max(d - w, 0.4)), h * 0.22, color.lightened(0.12), true)
	for side in 4:
		var length = w if side % 2 == 0 else d
		var n = U.maxi(int((length - 1.4) / 2.6), 1)
		var normal = NORMALS[side]
		var along = Vector3(normal.z, 0, -normal.x)
		for i in n:
			var at = c + normal * ((d if side % 2 == 0 else w) * 0.5 - cut * 0.55) + along * (i - (n - 1) * 0.5) * (length - 1.4) / n + Vector3.UP * 0.32
			var size = Vector3(0.95, h * 0.52, 0.7) if side % 2 == 0 else Vector3(0.7, h * 0.52, 0.95)
			k.box(at, size, WHITE)
			quad(k, side, at, Vector2(size.x, size.z) * 0.5, 0, 0.12, 0.6, h * 0.4, MeshKit.window(GLASS))
			k.box(at + Vector3.UP * size.y, size + Vector3(0.14, 0.1 - size.y, 0.14), color.darkened(0.2))


static func _barn(k, c: Vector3, w: float, d: float, h: float, color: Color, wall: Color):
	var x = w * 0.5
	var z = d * 0.5
	for side in [-1.0, 1.0]:
		var low = [c + Vector3(side * x, 0, -z), c + Vector3(side * x, 0, z), c + Vector3(side * x * 0.68, h * 0.62, z), c + Vector3(side * x * 0.68, h * 0.62, -z)]
		var high = [low[3], low[2], c + Vector3(0, h, z), c + Vector3(0, h, -z)]
		_two(k, low, c, color)
		_two(k, high, c, color.lightened(0.08))
		k.face([c + Vector3(-x, 0, side * (z - 0.3)), c + Vector3(x, 0, side * (z - 0.3)), c + Vector3(x * 0.68, h * 0.6, side * (z - 0.3)), c + Vector3(0, h * 0.97, side * (z - 0.3)), c + Vector3(-x * 0.68, h * 0.6, side * (z - 0.3))], c, wall)
	k.box(c + Vector3(0, h - 0.05, 0), Vector3(0.26, 0.14, d + 0.1), color.darkened(0.3))


static func _rim(k, c: Vector3, w: float, d: float, color: Color, kind: String):
	for side in [-1.0, 1.0]:
		k.box(c + Vector3(0, 0, side * (d * 0.5 - 0.1)), Vector3(w + 0.1, 0.55, 0.22), color)
		k.box(c + Vector3(side * (w * 0.5 - 0.1), 0, 0), Vector3(0.22, 0.55, d + 0.1), color)
		if kind == "plain":
			k.box(c + Vector3(0, 0.5, side * (d * 0.5 - 0.1)), Vector3(w + 0.3, 0.12, 0.36), color.lightened(0.12))
			k.box(c + Vector3(side * (w * 0.5 - 0.1), 0.5, 0), Vector3(0.36, 0.12, d + 0.3), color.lightened(0.12))
	if kind == "merlon":
		for side in 2:
			var length = w if side == 0 else d
			var n = U.clampi(int(length / 1.0), 2, 18)
			for i in n:
				for end in [-1.0, 1.0]:
					var u = (i - (n - 1) * 0.5) * (length - 0.4) / max(n - 1, 1)
					var at = Vector3(u, 0.55, end * (d * 0.5 - 0.1)) if side == 0 else Vector3(end * (w * 0.5 - 0.1), 0.55, u)
					k.box(c + at, Vector3(0.44, 0.4, 0.22) if side == 0 else Vector3(0.22, 0.4, 0.44), color)
	elif kind == "najd":
		_najd(k, c, w, d, color)


## Hip roof, or what the country at work has in its place.
static func hip(k, c: Vector3, w: float, d: float, h: float, color: Color):
	match St.town_style.get("top", ""):
		"temple": _temple(k, c, w, d, h * 1.15, color, St.town_style["wall"])
		"mansard": _mansard(k, c, w, d, max(h, 1.9), color)
		"thai": _thai(k, c, w, d, h * 1.5, color, St.town_style["wall"])
		"rim": _rim(k, c, w - 0.6, d - 0.6, color, "plain")
		"merlon": _rim(k, c, w - 0.6, d - 0.6, color, "merlon")
		_:
			_hip(k, c, w, d, h, color)
			_chimney(k, c, w, d, h)


static func _chimney(k, c: Vector3, w: float, d: float, h: float):
	if St.town_style.get("chimney", false) and min(w, d) > 4.0:
		var at = c + Vector3(w * 0.28, h * 0.2, -d * 0.12)
		k.box(at, Vector3(0.8, h * 0.8 + 0.7, 0.6), Color("a35a42"))
		k.box(at + Vector3.UP * (h * 0.8 + 0.7), Vector3(0.94, 0.14, 0.74), Color("7f4634"))
		for side in [-0.2, 0.2]:
			k.cylinder(at + Vector3(side, h * 0.8 + 0.84, 0), 0.11, 0.09, 0.3, 6, Color("c98f6a"))


static func _hip(k, c: Vector3, w: float, d: float, h: float, color: Color):
	var ridge = Vector2(max(w - d, 0.12), 0.12) if w >= d else Vector2(0.12, max(d - w, 0.12))
	k.roof_tier(c, Vector2(w, d), ridge, h, color, 4)
	k.box(c + Vector3.UP * (h - 0.06), Vector3(ridge.x + 0.25, 0.16, ridge.y + 0.25), color.darkened(0.3))


static func gable(k, c: Vector3, w: float, d: float, h: float, color: Color, wall: Color):
	match St.town_style.get("top", ""):
		"temple": _temple(k, c, w, d, h * 1.1, color, wall)
		"mansard": _mansard(k, c, w, d, max(h, 1.9), color)
		"thai": _thai(k, c, w, d, h * 1.35, color, wall)
		"rim": _rim(k, c, w - 0.6, d - 0.6, color, "plain")
		"merlon": _rim(k, c, w - 0.6, d - 0.6, color, "merlon")
		_:
			_gable(k, c, w, d, h * float(St.town_style.get("pitch", 1.0)), color, wall)
			_chimney(k, c, w, d, h * float(St.town_style.get("pitch", 1.0)))


## Two slopes; the ridge runs along X, or along Z where the house is deeper.
static func _gable(k, c: Vector3, w: float, d: float, h: float, color: Color, wall: Color):
	var keep = k.xf
	if d > w:
		k.xf = keep * Transform(Basis(Vector3.UP, PI * 0.5), c) * Transform(Basis.IDENTITY, -c)
		var t = w
		w = d
		d = t
	var hw = w * 0.5
	var hd = d * 0.5
	for side in [-1.0, 1.0]:
		for i in 3:
			var a = i / 3.0
			var b = (i + 1) / 3.0
			var strip = [c + Vector3(-hw, h * a, side * hd * (1.0 - a)), c + Vector3(hw, h * a, side * hd * (1.0 - a)),
					c + Vector3(hw, h * b, side * hd * (1.0 - b)), c + Vector3(-hw, h * b, side * hd * (1.0 - b))]
			k.face(strip, c + Vector3(0, -9, 0), color if i % 2 == 0 else color.darkened(0.1))
			k.face(strip, c + Vector3(0, 30, 0), color.darkened(0.45))
		k.face([c + Vector3(side * (hw - 0.4), 0, -hd * 0.94), c + Vector3(side * (hw - 0.4), 0, hd * 0.94), c + Vector3(side * (hw - 0.4), h * 0.95, 0)], c, wall)
	k.box(c + Vector3(0, h - 0.05, 0), Vector3(w + 0.1, 0.14, 0.26), color.darkened(0.3))
	k.xf = keep


## Flat roof with a raised rim and the stepped corners of Najd.
static func parapet(k, c: Vector3, w: float, d: float, color: Color):
	if St.town_style.has("code"):
		_rim(k, c, w, d, color, St.town_style.get("rim", "plain"))
		return
	_najd(k, c, w, d, color)


static func _najd(k, c: Vector3, w: float, d: float, color: Color):
	for side in [-1.0, 1.0]:
		k.box(c + Vector3(0, 0, side * (d * 0.5 - 0.1)), Vector3(w + 0.1, 0.55, 0.22), color)
		k.box(c + Vector3(side * (w * 0.5 - 0.1), 0, 0), Vector3(0.22, 0.55, d + 0.1), color)
		for end in [-1.0, 1.0]:
			var corner = c + Vector3(side * (w * 0.5 - 0.1), 0.55, end * (d * 0.5 - 0.1))
			k.box(corner, Vector3(0.5, 0.3, 0.5), color)
			k.frustum(corner + Vector3.UP * 0.3, Vector2(0.3, 0.3), Vector2(0.05, 0.05), 0.35, WHITE)
	var n = U.clampi(int(w / 1.3), 2, 14)
	for i in n:
		k.frustum(c + Vector3((i - (n - 1) * 0.5) * (w - 1.2) / n, 0.55, d * 0.5 - 0.1), Vector2(0.4, 0.2), Vector2(0.06, 0.2), 0.32, color)


## Plain modern roof edge with a few machines on top.
static func deck(k, c: Vector3, w: float, d: float, color: Color):
	k.box(c, Vector3(w + 0.3, 0.3, d + 0.3), color)
	k.box(c + Vector3(w * 0.22, 0.3, -d * 0.18), Vector3(1.4, 0.8, 1.1), STONE)
	k.cylinder(c + Vector3(-w * 0.24, 0.3, -d * 0.2), 0.55, 0.55, 1.1, 8, Color("b9c4c6"))


static func door(k, x: float, z: float, color: Color, double = false, y = 0.0):
	var w = 1.7 if double else 1.0
	k.box(Vector3(x, y, z), Vector3(w + 0.26, DOOR + 0.14, 0.1), WHITE)
	k.box(Vector3(x, y, z + 0.04), Vector3(w, DOOR, 0.1), color)
	quad(k, 0, Vector3(x, y, z), Vector2(1, 0.09), 0, 1.1, w - 0.36, 0.76, MeshKit.window(GLASS))
	k.box(Vector3(x, y, z + 0.35), Vector3(w + 0.5, 0.1, 0.7), STONE, false)


## Shop front: glass from side to side with a door in the middle.
static func shopfront(k, x: float, z: float, w: float, frame: Color, h = 2.5):
	k.box(Vector3(x, 0, z), Vector3(w, h, 0.08), frame)
	var c = Vector3(x, 0, z)
	var pane = (w - 1.7) * 0.5
	for side in [-1.0, 1.0]:
		quad(k, 0, c, Vector2(1, 0.04), side * (0.75 + pane * 0.5), 0.5, pane - 0.1, h - 0.75, MeshKit.window(Color("8fc3cc")))
	quad(k, 0, c, Vector2(1, 0.04), 0, 0.06, 1.2, DOOR, MeshKit.window(Color("6fa7b4")))


static func awning(k, x: float, y: float, z: float, w: float, color: Color, deep = 1.3):
	var n = U.maxi(int(w / 0.5), 3)
	for i in n:
		var a = x - w * 0.5 + w * i / n
		var b = a + w / n
		var strip = [Vector3(a, y, z), Vector3(b, y, z), Vector3(b, y - 0.45, z + deep), Vector3(a, y - 0.45, z + deep)]
		var tint = color if i % 2 == 0 else WHITE
		k.face(strip, Vector3(a, y - 9, z), tint)
		k.face(strip, Vector3(a, y + 9, z), tint.darkened(0.25))
		k.face([strip[3], strip[2], strip[2] + Vector3.DOWN * 0.2, strip[3] + Vector3.DOWN * 0.2], Vector3(a, y, z), tint)


static func stairs(k, x: float, z: float, w: float, steps: int, color: Color):
	for i in steps:
		k.box(Vector3(x, 0, z + 0.32 * (steps - i - 0.5)), Vector3(w, 0.14 * (i + 1), 0.34), color, true)


static func columns(k, z: float, from: float, to: float, n: int, y: float, h: float, color: Color, r = 0.2):
	for i in n:
		var x = lerp(from, to, i / float(U.maxi(n - 1, 1)))
		k.cylinder(Vector3(x, y, z), r, r * 0.85, h, 8, color)
		k.box(Vector3(x, y, z), Vector3(r * 2.8, 0.18, r * 2.8), color.darkened(0.1))
		k.box(Vector3(x, y + h - 0.18, z), Vector3(r * 2.8, 0.18, r * 2.8), color.darkened(0.1))
		k.solids.append(k.xf.xform(AABB(Vector3(x - r, y, z - r), Vector3(r * 2, h, r * 2))))


## Row of `n` round arches along X, `w` long, with their piers.
static func arcade(k, x: float, z: float, w: float, h: float, n: int, color: Color, y = 0.0):
	var bay = w / n
	for i in n + 1:
		k.box(Vector3(x - w * 0.5 + i * bay, y, z), Vector3(0.34, h, 0.4), color, true)
	for i in n:
		var middle = Vector3(x - w * 0.5 + (i + 0.5) * bay, y, z)
		var r = bay * 0.5 - 0.17
		var spring = max(h - r - 0.25, 0.6)
		for side in [-1.0, 1.0]:
			for j in 4:
				var a = PI * j / 8.0
				var b = PI * (j + 1) / 8.0
				var p = Vector3(side * cos(a) * r, spring + sin(a) * r, 0)
				var q = Vector3(side * cos(b) * r, spring + sin(b) * r, 0)
				for face in [-1.0, 1.0]:
					var o = Vector3(0, 0, face * 0.2)
					k.face([middle + p + o, middle + q + o, middle + Vector3(q.x, h, 0) + o, middle + Vector3(p.x, h, 0) + o], middle + Vector3(0, spring, 0), color)
				k.face([middle + p + Vector3(0, 0, 0.2), middle + q + Vector3(0, 0, 0.2), middle + q - Vector3(0, 0, 0.2), middle + p - Vector3(0, 0, 0.2)], middle + p * 3.0, color.darkened(0.2))
	k.box(Vector3(x, y + h, z), Vector3(w + 0.4, 0.3, 0.5), color.lightened(0.08))


static func dome(k, c: Vector3, r: float, color: Color, finial = GOLD):
	var rows = [[1.0, 0.0], [1.06, 0.3], [0.9, 0.68], [0.55, 1.0], [0.0, 1.22]]
	for i in rows.size() - 1:
		k.cylinder(c + Vector3.UP * rows[i][1] * r, rows[i][0] * r, max(rows[i + 1][0] * r, 0.03), (rows[i + 1][1] - rows[i][1]) * r, 14, color if i % 2 == 0 else color.darkened(0.06))
	k.cylinder(c + Vector3.UP * r * 1.2, 0.06, 0.03, r * 0.35 + 0.2, 5, finial)


static func balcony(k, x: float, y: float, z: float, w: float, color: Color):
	k.box(Vector3(x, y, z + 0.5), Vector3(w, 0.12, 1.0), color)
	k.box(Vector3(x, y + 0.12, z + 0.96), Vector3(w, 0.75, 0.07), color.lightened(0.12))
	for side in [-1.0, 1.0]:
		k.box(Vector3(x + side * w * 0.5, y + 0.12, z + 0.5), Vector3(0.07, 0.75, 1.0), color.lightened(0.12))
	quad(k, 0, Vector3(x, y, z), Vector2(1, 0.0), 0, 0.12, w * 0.6, DOOR, MeshKit.window(GLASS), 0.06)


static func tree(k, x: float, z: float, h: float, s: Dictionary):
	match s.get("tree", ""):
		"pine":
			k.cylinder(Vector3(x, 0, z), 0.16, 0.12, h * 0.3, 6, Color("6b4a32"))
			for i in 3:
				k.cylinder(Vector3(x, h * (0.2 + i * 0.23), z), h * (0.27 - i * 0.065), 0.04, h * 0.36, 7, MeshKit.foliage(Color("2f6b46").lightened(i * 0.05)))
			return
		"cypress":
			k.cylinder(Vector3(x, 0, z), 0.12, 0.1, h * 0.2, 5, Color("6b4a32"))
			k.blob(Vector3(x, h * 0.58, z), Vector3(h * 0.13, h * 0.46, h * 0.13), MeshKit.foliage(Color("3f6b3c")), 0.06, int(x * 7 + z * 3) + 5)
			return
		"cherry", "maple", "jacaranda":
			k.cylinder(Vector3(x, 0, z), 0.16, 0.11, h * 0.5, 6, Color("5f4334"))
			var tone = {"cherry": Color("f2a9c0"), "maple": Color("d9702f"), "jacaranda": Color("9a7fd0")}[s["tree"]]
			for i in 3:
				k.blob(Vector3(x + cos(i * 2.1) * h * 0.13, h * (0.66 + i * 0.06), z + sin(i * 2.1) * h * 0.13), Vector3(h * 0.2, h * 0.18, h * 0.2), MeshKit.foliage(tone.lightened(i * 0.06)), 0.12, i + int(x * 5) + 7)
			return
		"palm":
			s = {"id": "sa"}
	if s["id"] == "sa":
		k.beam(Vector3(x, 0, z), Vector3(x + 0.1, h * 0.8, z), 0.22, Color("8a6b48"))
		for i in 7:
			var a = TAU * i / 7.0
			var top = Vector3(x + 0.1, h * 0.8, z)
			var tip = top + Vector3(cos(a) * h * 0.42, -0.1, sin(a) * h * 0.42)
			var side = Vector3(-sin(a), 0, cos(a)) * 0.22
			for up in [-9.0, 9.0]:
				k.face([top, (top + tip) * 0.5 + side + Vector3.UP * 0.4, tip, (top + tip) * 0.5 - side + Vector3.UP * 0.4], top + Vector3.UP * up, MeshKit.foliage(Color("6f9a4a")))
		return
	k.cylinder(Vector3(x, 0, z), 0.16, 0.12, h * 0.5, 6, Color("7d5a3a"))
	k.blob(Vector3(x, h * 0.7, z), Vector3(h * 0.27, h * 0.32, h * 0.27), MeshKit.foliage(Color("4f9a4c")), 0.12, int(x * 7 + z * 3) + 5)


static func hedge(k, x: float, z: float, w: float, d: float):
	k.box(Vector3(x, 0, z), Vector3(w, 0.7, d), MeshKit.foliage(Color("4c8f47")), true)


static func table(k, x: float, z: float, color: Color):
	k.cylinder(Vector3(x, 0, z), 0.06, 0.06, 0.72, 6, DARK)
	k.cylinder(Vector3(x, 0.72, z), 0.5, 0.5, 0.06, 10, WHITE)
	for a in [0.0, PI]:
		k.cylinder(Vector3(x + cos(a) * 0.8, 0, z), 0.2, 0.22, 0.42, 7, color)
	k.beam(Vector3(x, 0.7, z), Vector3(x, 2.2, z), 0.06, DARK)
	k.cylinder(Vector3(x, 1.95, z), 1.05, 0.05, 0.45, 8, color)


## Board on the wall with a picture instead of words.
static func sign_board(k, x: float, y: float, z: float, w: float, h: float, color: Color, icon: String):
	k.box(Vector3(x, y, z), Vector3(w, h, 0.14), color)
	picture(k, icon, Vector3(x, y + h * 0.5, z + 0.1), h * 0.36, WHITE)


static func _disc(k, c: Vector3, r: float, color: Color, n = 12, from = 0.0, to = TAU):
	var points = []
	for i in n + int(to - from < TAU - 0.01):
		var a = from + (to - from) * i / n
		points.append(c + Vector3(cos(a), sin(a), 0) * r)
	k.face(points, c + Vector3(0, 0, -1), color)


static func _flat(k, c: Vector3, points: Array, s: float, color: Color):
	var all = []
	for p in points:
		all.append(c + Vector3(p[0], p[1], 0) * s)
	k.face(all, c + Vector3(0, 0, -1), color)


static func picture(k, icon: String, c: Vector3, r: float, color: Color):
	var up = Vector3(0, 0, 0.02)
	match icon:
		"heart":
			_disc(k, c + Vector3(-0.42, 0.25, 0) * r, r * 0.5, RED)
			_disc(k, c + Vector3(0.42, 0.25, 0) * r, r * 0.5, RED)
			_flat(k, c + up * 0.5, [[-0.86, 0.05], [0.86, 0.05], [0, -1.0]], r, RED)
		"book":
			for side in [-1.0, 1.0]:
				_flat(k, c, [[0, -0.6], [side * 1.0, -0.42], [side * 1.0, 0.72], [0, 0.54]], r, color if side < 0 else color.darkened(0.12))
		"cup":
			_flat(k, c, [[-0.7, 0.5], [0.5, 0.5], [0.32, -0.7], [-0.52, -0.7]], r, color)
			_disc(k, c + Vector3(0.55, 0.05, 0) * r, r * 0.3, color.darkened(0.15))
		"bread":
			_disc(k, c + Vector3(-0.35, 0.1, 0) * r, r * 0.55, Color("e6b066"))
			_disc(k, c + Vector3(0.35, 0.1, 0) * r, r * 0.55, Color("e6b066"))
			_flat(k, c + up, [[-0.75, -0.55], [0.75, -0.55], [0.75, 0.1], [-0.75, 0.1]], r, Color("f2cf94"))
		"shield":
			_flat(k, c, [[-0.7, 0.8], [0.7, 0.8], [0.7, 0.0], [0, -0.9], [-0.7, 0.0]], r, color)
			_disc(k, c + up, r * 0.32, GOLD, 5, PI * 0.5, TAU + PI * 0.5)
		"mail":
			_flat(k, c, [[-1.0, -0.6], [1.0, -0.6], [1.0, 0.65], [-1.0, 0.65]], r, color)
			_flat(k, c + up, [[-1.0, 0.65], [1.0, 0.65], [0, -0.1]], r, color.darkened(0.2))
		"flame":
			_flat(k, c, [[-0.6, -0.3], [0, -0.9], [0.6, -0.3], [0.45, 0.2], [0, 1.0], [-0.45, 0.2]], r, Color("ffb13b"))
			_flat(k, c + up, [[-0.3, -0.4], [0, -0.8], [0.3, -0.4], [0, 0.25]], r, RED)
		"coin":
			_disc(k, c, r * 0.85, GOLD)
			_disc(k, c + up, r * 0.6, GOLD.lightened(0.3))
		"film":
			_flat(k, c, [[-1.0, -0.6], [1.0, -0.6], [1.0, 0.6], [-1.0, 0.6]], r, color)
			_flat(k, c + up, [[-0.3, -0.4], [0.45, 0.0], [-0.3, 0.4]], r, RED)
		"bag":
			_flat(k, c, [[-0.75, -0.8], [0.75, -0.8], [0.6, 0.35], [-0.6, 0.35]], r, color)
			_disc(k, c + Vector3(0, 0.35, 0) * r, r * 0.4, color.darkened(0.2), 8, 0, PI)
		"gear":
			_disc(k, c, r * 0.9, color, 8)
			_disc(k, c + up, r * 0.4, DARK)
		"ball":
			_disc(k, c, r * 0.85, Color("e8762d"))
			_flat(k, c + up, [[-0.85, -0.06], [0.85, -0.06], [0.85, 0.06], [-0.85, 0.06]], r, DARK)
		"bed":
			_flat(k, c, [[-1.0, -0.5], [1.0, -0.5], [1.0, 0.0], [-1.0, 0.0]], r, color)
			_disc(k, c + Vector3(-0.6, 0.25, 0) * r, r * 0.28, color)
		"fork":
			_flat(k, c, [[-0.5, -0.9], [-0.3, -0.9], [-0.3, 0.9], [-0.5, 0.9]], r, color)
			_flat(k, c, [[0.3, -0.9], [0.5, -0.9], [0.6, 0.9], [0.2, 0.9]], r, color)
		"cone":
			_flat(k, c, [[-0.45, 0.1], [0.45, 0.1], [0, -0.95]], r, Color("e2a45c"))
			_disc(k, c + Vector3(0, 0.35, 0) * r + up, r * 0.5, Color("f6a9c0"))
		"leaf":
			_flat(k, c, [[-0.8, -0.8], [0.2, -0.6], [0.8, 0.8], [-0.6, 0.2]], r, GREEN.lightened(0.2))
		"maple":
			_flat(k, c, [[-0.95, 0.15], [-0.4, -0.45], [0, -0.35], [0.4, -0.45], [0.95, 0.15], [0.42, 0.2], [0, 1.0], [-0.42, 0.2]], r, RED)
			_flat(k, c, [[-0.07, -1.0], [0.07, -1.0], [0.07, -0.3], [-0.07, -0.3]], r, RED)
		"ice":
			_flat(k, c, [[-0.42, 0.05], [0.42, 0.05], [0, -0.95]], r, Color("e2a45c"))
			_disc(k, c + Vector3(-0.2, 0.25, 0) * r + up, r * 0.36, Color("f6a9c0"))
			_disc(k, c + Vector3(0.22, 0.25, 0) * r + up, r * 0.36, Color("f7efd8"))
			_disc(k, c + Vector3(0, 0.58, 0) * r + up * 1.5, r * 0.36, Color("9fd6b8"))
		"note":
			_disc(k, c + Vector3(-0.4, -0.6, 0) * r, r * 0.3, color)
			_disc(k, c + Vector3(0.5, -0.45, 0) * r, r * 0.3, color)
			_flat(k, c, [[-0.24, -0.6], [-0.1, -0.6], [-0.1, 0.7], [-0.24, 0.7]], r, color)
			_flat(k, c, [[0.66, -0.45], [0.8, -0.45], [0.8, 0.9], [0.66, 0.9]], r, color)
			_flat(k, c, [[-0.24, 0.45], [0.8, 0.65], [0.8, 0.95], [-0.24, 0.75]], r, color)
		"bus":
			_flat(k, c, [[-0.95, -0.55], [0.95, -0.55], [0.95, 0.65], [-0.95, 0.65]], r, color)
			_flat(k, c + up, [[-0.75, 0.0], [0.75, 0.0], [0.75, 0.45], [-0.75, 0.45]], r, BLUE)
			for x in [-0.5, 0.5]:
				_disc(k, c + Vector3(x, -0.55, 0.02) * r, r * 0.22, DARK, 8)
		_:
			_disc(k, c, r * 0.95, GOLD, 5, PI * 0.5, TAU + PI * 0.5)
