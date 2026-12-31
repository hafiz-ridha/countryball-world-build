class_name DrawnModels
extends Reference
## Models written down as lists of parts in data/models, one file per country
## and some for all of them. The generators in tools/world write these files.
## They are only read while building; the game itself uses assets/baked.
##
## A part is [what, numbers..., colours...]. A colour is "#rrggbb" or "t", the
## colour the player chose, with "+0.2" lighter or "-0.2" darker behind it and
## in front L lamp, W window, F foliage or D wall under floodlights.

const FOLDER = "res://data/models/"
const T = preload("res://scripts/architecture/town_kit.gd")


static func parts(model_id: String):
	if St.drawn_models.empty():
		for file in U.files_at(FOLDER):
			if file.ends_with(".json"):
				St.drawn_models.merge(JsonData.load_dict(FOLDER + file))
	return St.drawn_models.get(model_id)


static func has(model_id: String):
	return parts(model_id) != null


static func build(model_id: String, k, tint: Color):
	var list = parts(model_id)
	if list == null:
		return false
	draw(k, list, tint)
	return true


static func draw(k, list: Array, tint: Color):
	var before = []
	for p in list:
		match p[0]:
			"b": k.box(_v(p, 1), _v(p, 4), hue(p[7], tint), p.size() > 8)
			"f": k.frustum(_v(p, 1), Vector2(p[4], p[5]), Vector2(p[6], p[7]), p[8], hue(p[9], tint), true, true)
			"c":
				k.cylinder(_v(p, 1), p[4], p[5], p[6], int(p[7]), hue(p[8], tint))
				if p.size() > 9:
					k.solids.append(k.xf.xform(AABB(_v(p, 1) - Vector3(p[4], 0, p[4]) * 0.85, Vector3(p[4] * 1.7, p[6], p[4] * 1.7))))
			"o": k.blob(_v(p, 1), _v(p, 4), hue(p[7], tint), p[8] if p.size() > 8 else 0.0, int(p[9]) if p.size() > 9 else 1)
			"l": k.beam(_v(p, 1), _v(p, 4), p[7], hue(p[8], tint))
			"p":
				# A flat shape, seen from the side that looks away from the point.
				var points = []
				for q in p[1]:
					points.append(Vector3(q[0], q[1], q[2]))
				k.face(points, Vector3(p[2][0], p[2][1], p[2][2]), hue(p[3], tint))
			"pp":
				var points = []
				for q in p[1]:
					points.append(Vector3(q[0], q[1], q[2]))
				var middle = (points[0] + points[1] + points[2]) / 3.0
				var out = (points[1] - points[0]).cross(points[2] - points[0]).normalized()
				k.face(points, middle + out, hue(p[2], tint))
				k.face(points, middle - out, hue(p[3] if p.size() > 3 else p[2], tint))
			"g": T.wing(k, _v(p, 1), _v(p, 4), hue(p[7], tint), int(p[8]), p[9], p[10])
			"r": T.top(k, p[1], _v(p, 2), p[5], p[6], p[7], hue(p[8], tint), hue(p[9], tint) if p.size() > 9 else T.WHITE)
			"d": T.door(k, p[1], p[2], hue(p[3], tint), p[4], p[5])
			"s": T.shopfront(k, p[1], p[2], p[3], hue(p[4], tint))
			"a": T.awning(k, p[1], p[2], p[3], p[4], hue(p[5], tint), p[6])
			"k": T.arcade(k, p[1], p[2], p[3], p[4], int(p[5]), hue(p[6], tint), p[7])
			"m": T.dome(k, _v(p, 1), p[4], hue(p[5], tint), hue(p[6], tint))
			"n": T.sign_board(k, p[1], p[2], p[3], p[4], p[5], hue(p[6], tint), p[7])
			"i": T.picture(k, p[1], _v(p, 2), p[5], hue(p[6], tint))
			"y": T.balcony(k, p[1], p[2], p[3], p[4], hue(p[5], tint))
			"u": T.columns(k, p[1], p[2], p[3], int(p[4]), p[5], p[6], hue(p[7], tint), p[8])
			"e": T.stairs(k, p[1], p[2], p[3], int(p[4]), hue(p[5], tint))
			"q": T.quad(k, int(p[1]), _v(p, 2), Vector2(p[5], p[6]), p[7], p[8], p[9], p[10], hue(p[11], tint), p[12] if p.size() > 12 else 0.03)
			"t": T.table(k, p[1], p[2], hue(p[3], tint))
			"v": T.tree(k, p[1], p[2], p[3], {"id": "id", "tree": p[4]})
			"w":
				for z in p[3]:
					for side in [-1.0, 1.0]:
						_wheel(k, Vector3(side * p[1], p[2], z), p[2], p[4])
			"S": k.solids.append(k.xf.xform(AABB(_v(p, 1) - Vector3(p[4], 0, p[6]) * 0.5, _v(p, 4))))
			"x":
				# Moves, turns (degrees round Y, X, Z) and scales what follows.
				before.append(k.xf)
				var turned = Basis(Vector3.UP, deg2rad(p[4])) * Basis(Vector3.RIGHT, deg2rad(p[5])) * Basis(Vector3.BACK, deg2rad(p[6]))
				k.xf = k.xf * Transform(turned.scaled(Vector3.ONE) * Basis(Vector3(p[7], 0, 0), Vector3(0, p[8], 0), Vector3(0, 0, p[9])), _v(p, 1))
			"z": k.xf = before.pop_back()
			"Y": St.town_style = T.style(p[1]) if p[1] != "" else {}
			_: push_error("Unknown part: " + str(p[0]))
	St.town_style = {}


static func _v(p: Array, i: int):
	return Vector3(p[i], p[i + 1], p[i + 2])


static func hue(text: String, tint: Color):
	var mark = text[0]
	if mark in ["L", "W", "F", "D"]:
		text = text.substr(1)
	var color = tint
	var step = ""
	if text[0] == "#":
		color = Color(text.substr(1, 6))
		step = text.substr(7)
	else:
		step = text.substr(1)
	if step != "":
		color = color.lightened(float(step.substr(1))) if step[0] == "+" else color.darkened(float(step.substr(1)))
	match mark:
		"L": return MeshKit.lamp(color)
		"W": return MeshKit.window(color)
		"F": return MeshKit.foliage(color)
		"D": return MeshKit.floodlit(color)
	return color


static func _wheel(k, at: Vector3, radius: float, thick: float):
	var keep = k.xf
	k.xf = keep * Transform(Basis(Vector3.BACK, PI * 0.5), at)
	k.cylinder(Vector3(0, -thick * 0.5, 0), radius, radius, thick, 12, Color("25262b"))
	k.cylinder(Vector3(0, -thick * 0.5 - 0.01, 0), radius * 0.5, radius * 0.5, thick + 0.02, 8, Color("aab2b8"))
	k.xf = keep
