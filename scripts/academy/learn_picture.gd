class_name LearnPicture
extends Control
## One picture of the Academy, written as "sheet:id":
##   food:sushi  learn:cow  menu:rain  flag:JP  mark:FR  draw:clock:3:30 ...
## What starts with "draw" is painted here, so it needs no file.

const INK = Color("3b2f2a")
const TONES = {"r": Color("e8574a"), "b": Color("4f9fd0"), "y": Color("ffc23c"), "g": Color("6fb84a"), "p": Color("a878d8")}
const SIDES = {"triangle": 3, "square": 4, "pentagon": 5, "hexagon": 6}
const PLANETS = {"sun": ["ffc23c", 1.0], "mercury": ["a8a099", 0.42], "venus": ["e8c07a", 0.62], "earth": ["4f9fd0", 0.66], "mars": ["d8653a", 0.5], "jupiter": ["d9a878", 0.95],
		"saturn": ["e6cb8f", 0.74], "uranus": ["9fd8dc", 0.7], "neptune": ["3f6fd0", 0.7], "moon": ["dcdcd8", 0.55]}

var spec = ""
var _texture
## What _draw paints with. A texture nobody holds is gone before it is drawn.
var _held = {}


func _init(new_spec = "", size = Vector2(120, 90)):
	rect_min_size = size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_this(new_spec)


func show_this(new_spec: String):
	spec = new_spec
	_texture = null
	var parts = spec.split(":")
	match parts[0]:
		"food", "learn":
			_texture = ItemIcons.of(parts[0], parts[1])
		"menu":
			var large = "res://assets/icons/menu/%s_big.svg" % parts[1]
			_texture = load(large if ResourceLoader.exists(large) else "res://assets/icons/menu/%s.svg" % parts[1])
		"flag":
			_texture = _flat_flag(_country(parts[1]))
		"mark":
			_texture = load(Countries.find(parts[1])["landmark_preview"])
		"draw":
			if parts[1] in ["map", "equator"]:
				_texture = load("res://assets/globe/earth.webp")
	update()


## The flag as it flies; "flag" itself may be drawn to go round a ball.
static func _flat_flag(config: Dictionary):
	return load(config.get("flag_icon", config["flag"]))


static func _country(id: String):
	return JsonData.load_dict(Countries.find(id)["config"])


func _draw():
	if spec == "":
		return
	var parts = spec.split(":")
	var all = Rect2(Vector2.ZERO, rect_size)
	if _texture != null and parts[0] != "draw":
		var wide = _texture.get_size()
		var by = min(all.size.x / wide.x, all.size.y / wide.y)
		var size = wide * by
		var at = Rect2((all.size - size) * 0.5, size)
		draw_texture_rect(_texture, at, false)
		if parts[0] in ["flag", "mark"]:
			draw_rect(at, Color(0.23, 0.18, 0.16, 0.45), false, 2.0)
		return
	if parts[0] != "draw":
		return
	var c = all.size * 0.5
	var r = min(c.x, c.y) * 0.9
	match parts[1]:
		"dots": _dots(int(parts[2]), all)
		"groups": _groups(int(parts[2]), int(parts[3]), all)
		"sum": _sum(int(parts[2]), parts[3], int(parts[4]), all)
		"big": _words(parts[2], c, int(r * (1.1 if parts[2].length() < 3 else 0.72 if parts[2].length() < 6 else 0.52)))
		"shape": _shape(parts[2], c, r, TONES["b"])
		"seq": _sequence(parts[2].split(","), all)
		"num": _words(parts[2], c, int(r * 0.9))
		"clock": _clock(int(parts[2]), int(parts[3]), c, r)
		"ruler": _ruler(int(parts[2]), all)
		"bars": _bars(parts[2].split(","), all)
		"weigh": _weigh(int(parts[2]), all)
		"planet": _planet(parts[2], c, r)
		"thing": _thing(parts[2], c, r)
		"arrow": _arrow(parts[2], c, r)
		"coins": _coins(int(parts[2]), all)
		"mix": _mix(Color(parts[2]), Color(parts[3]), c, r)
		"colour":
			draw_circle(c, r * 0.8, Color(parts[2]))
			draw_arc(c, r * 0.8, 0, TAU, 40, INK, 3.0, true)
		"map": _map(float(parts[2]), float(parts[3]), all)
		"equator": _equator(all)
		"scene": _scene(parts[2].split(","), parts[3].split(","), parts[4], c, r)


func _words(text: String, at: Vector2, size: int, color = INK):
	var font = U.font(U.clampi(size / 4 * 4, 10, 88))
	var wide = font.get_string_size(text)
	draw_string(font, at + Vector2(-wide.x * 0.5, font.get_ascent() - wide.y * 0.5), text, color)


func _poly(points: Array, color: Color, edge = 3.0):
	var line = PoolVector2Array(points)
	draw_colored_polygon(line, color)
	line.append(points[0])
	draw_polyline(line, INK, edge, true)


func _box(at: Rect2, color: Color, edge = 3.0):
	draw_rect(at, color)
	draw_rect(at, INK, false, edge)


func _ball(at: Vector2, r: float, color: Color):
	draw_circle(at, r, color)
	draw_arc(at, r, 0, TAU, 28, INK, max(r * 0.12, 1.5), true)


## Balls in rows of five, the way one counts on fingers.
func _dots(count: int, all: Rect2, color = TONES["r"]):
	var wide = 5 if count > 4 else max(count, 1)
	if count > 20:
		wide = 10
	var rows = int(ceil(count / float(wide)))
	var step = min(all.size.x / wide, all.size.y / rows)
	step = min(step, 64.0)
	var from = all.position + (all.size - Vector2(wide, rows) * step) * 0.5
	for i in count:
		_ball(from + (Vector2(i % wide, i / wide) + Vector2(0.5, 0.5)) * step, step * 0.38, color if (i / 5) % 2 == 0 else color.lightened(0.35))


func _groups(groups: int, each: int, all: Rect2):
	var step = all.size.x / groups
	for i in groups:
		var box = Rect2(all.position + Vector2(step * i + 4, 4), Vector2(step - 8, all.size.y - 8))
		draw_rect(box, Color("fdeccb"))
		draw_rect(box, INK, false, 2.0)
		_dots(each, box.grow(-6), [TONES["r"], TONES["b"], TONES["g"], TONES["p"]][i % 4])


func _sum(a: int, sign_now: String, b: int, all: Rect2):
	var third = all.size.x * 0.42
	if sign_now == "+":
		_dots(a, Rect2(all.position, Vector2(third, all.size.y)), TONES["r"])
		_dots(b, Rect2(all.position + Vector2(all.size.x - third, 0), Vector2(third, all.size.y)), TONES["b"])
		_words("+", all.size * 0.5, 56)
		return
	# What is taken away is crossed out.
	_dots(a, all, TONES["r"])
	var wide = 5 if a > 4 else max(a, 1)
	var rows = int(ceil(a / float(wide)))
	var step = min(min(all.size.x / wide, all.size.y / rows), 64.0)
	var from = all.position + (all.size - Vector2(wide, rows) * step) * 0.5
	for i in range(a - b, a):
		var at = from + (Vector2(i % wide, i / wide) + Vector2(0.5, 0.5)) * step
		for side in [-1, 1]:
			draw_line(at - Vector2(side, 1) * step * 0.34, at + Vector2(side, 1) * step * 0.34, INK, 5.0, true)


func _shape(name_now: String, c: Vector2, r: float, color: Color):
	match name_now:
		"circle":
			_ball(c, r * 0.85, color)
		"rectangle":
			_box(Rect2(c - Vector2(r * 1.2, r * 0.6), Vector2(r * 2.4, r * 1.2)), color)
		"square":
			_box(Rect2(c - Vector2.ONE * r * 0.75, Vector2.ONE * r * 1.5), color)
		"star":
			var points = []
			for i in 10:
				var a = -PI * 0.5 + PI * i / 5.0
				points.append(c + Vector2(cos(a), sin(a)) * r * (0.95 if i % 2 == 0 else 0.42))
			_poly(points, TONES["y"])
		"leaf":
			var points = []
			for i in 13:
				var t = i / 12.0
				points.append(c + Vector2(lerp(-0.8, 0.8, t), -sin(t * PI) * 0.5).rotated(-0.6) * r)
			for i in range(1, 12):
				var t = 1.0 - i / 12.0
				points.append(c + Vector2(lerp(-0.8, 0.8, t), sin(t * PI) * 0.5).rotated(-0.6) * r)
			_poly(points, TONES["g"])
			draw_line(c + Vector2(-1.0, 0).rotated(-0.6) * r, c + Vector2(0.7, 0).rotated(-0.6) * r, INK, 3.0, true)
		"oval":
			var points = []
			for i in 28:
				points.append(c + Vector2(cos(TAU * i / 28.0) * 1.15, sin(TAU * i / 28.0) * 0.68) * r)
			_poly(points, color)
		"cube":
			var s = r * 0.62
			var d = Vector2(s * 0.6, -s * 0.5)
			var a = c - Vector2(s, s) - d * 0.5 + Vector2(s * 0.0, 0)
			_poly([a, a + Vector2(s * 2, 0), a + Vector2(s * 2, 0) + d, a + d], color.lightened(0.3))
			_poly([a + Vector2(s * 2, 0), a + Vector2(s * 2, s * 2), a + Vector2(s * 2, s * 2) + d, a + Vector2(s * 2, 0) + d], color.darkened(0.2))
			_box(Rect2(a, Vector2(s * 2, s * 2)), color)
		_:
			var sides = SIDES.get(name_now, 3)
			var points = []
			for i in sides:
				var a = -PI * 0.5 + TAU * i / sides
				points.append(c + Vector2(0, r * 0.12 if sides == 3 else 0.0) + Vector2(cos(a), sin(a)) * r * 0.92)
			_poly(points, color)


## "cr" is a red circle, "sb" a blue square, "ty" a yellow triangle.
func _sequence(parts: Array, all: Rect2):
	var step = min(all.size.x / parts.size(), all.size.y)
	var from = all.position + Vector2((all.size.x - step * parts.size()) * 0.5, all.size.y * 0.5)
	for i in parts.size():
		var at = from + Vector2(step * (i + 0.5), 0)
		var part: String = parts[i]
		if part == "?" or part.is_valid_integer():
			_box(Rect2(at - Vector2.ONE * step * 0.4, Vector2.ONE * step * 0.8), Color("fff8ea"))
			_words(part, at, int(step * 0.45), Color("d8572a") if part == "?" else INK)
		else:
			_shape({"c": "circle", "s": "square", "t": "triangle", "x": "star"}[part[0]], at, step * 0.42, TONES[part[1]])


func _clock(hour: int, minute: int, c: Vector2, r: float):
	draw_circle(c, r, Color("fffaf0"))
	draw_arc(c, r, 0, TAU, 48, Color("d8572a"), max(r * 0.1, 3.0), true)
	for i in range(1, 13):
		var a = TAU * i / 12.0 - PI * 0.5
		if r > 60:
			_words(str(i), c + Vector2(cos(a), sin(a)) * r * 0.76, int(r * 0.2))
		else:
			draw_circle(c + Vector2(cos(a), sin(a)) * r * 0.76, 2.0, INK)
	var long = TAU * minute / 60.0 - PI * 0.5
	var short = TAU * (hour % 12 + minute / 60.0) / 12.0 - PI * 0.5
	draw_line(c, c + Vector2(cos(short), sin(short)) * r * 0.44, INK, max(r * 0.09, 4.0), true)
	draw_line(c, c + Vector2(cos(long), sin(long)) * r * 0.66, Color("4f9fd0"), max(r * 0.06, 3.0), true)
	draw_circle(c, max(r * 0.07, 4.0), INK)


## A pencil above a ruler of twelve centimetres.
func _ruler(length: int, all: Rect2):
	var step = all.size.x / 13.0
	var y = all.size.y * 0.55
	_box(Rect2(step * 0.3, y, step * 12.4, all.size.y * 0.38), Color("ffe08a"))
	for i in 13:
		var x = step * (0.5 + i)
		draw_line(Vector2(x, y), Vector2(x, y + all.size.y * 0.14), INK, 2.0)
		_words(str(i), Vector2(x, y + all.size.y * 0.25), int(min(step * 0.6, 20)))
	var from = step * 0.5
	var to = step * (0.5 + length)
	var top = all.size.y * 0.2
	var high = all.size.y * 0.2
	_box(Rect2(from, top, max(to - from - high, 2.0), high), TONES["r"], 2.0)
	_poly([Vector2(to - high, top), Vector2(to, top + high * 0.5), Vector2(to - high, top + high)], Color("f0d0a0"), 2.0)


func _bars(lengths: Array, all: Rect2):
	var high = all.size.y / lengths.size()
	for i in lengths.size():
		var tone = [TONES["r"], TONES["b"], TONES["g"], TONES["y"]][i % 4]
		_box(Rect2(2, high * i + high * 0.2, all.size.x * 0.1 * float(lengths[i]) - 4, high * 0.6), tone)


## Below zero the left side is heavier.
func _weigh(side: int, all: Rect2):
	var c = Vector2(all.size.x * 0.5, all.size.y * 0.72)
	var reach = min(all.size.x * 0.4, all.size.y * 0.9)
	var tilt = 0.24 * sign(side)
	_poly([c, c + Vector2(-18, all.size.y * 0.24), c + Vector2(18, all.size.y * 0.24)], Color("b9804f"))
	var way = Vector2(cos(tilt), sin(tilt)) * reach
	draw_line(c - way, c + way, INK, 8.0, true)
	var up = Vector2(0, -reach * 0.24)
	_ball(c - way * 0.82 + up, reach * 0.22, TONES["r"])
	var at = c + way * 0.82 + up
	_box(Rect2(at - Vector2.ONE * reach * 0.2, Vector2.ONE * reach * 0.4), TONES["b"])


func _planet(name_now: String, c: Vector2, r: float):
	var info = PLANETS[name_now]
	var color = Color(info[0])
	var size = r * info[1] * 0.92
	if name_now == "sun":
		for i in 12:
			var a = TAU * i / 12.0
			draw_line(c + Vector2(cos(a), sin(a)) * r * 0.7, c + Vector2(cos(a), sin(a)) * r, Color("f39a3e"), 5.0, true)
		size = r * 0.62
	if name_now == "saturn":
		_ring(c, r, PI, TAU)
	_ball(c, size, color)
	match name_now:
		"earth":
			for spot in [[-0.35, -0.3, 0.32], [0.3, 0.15, 0.36], [-0.2, 0.5, 0.2]]:
				draw_circle(c + Vector2(spot[0], spot[1]) * size, spot[2] * size, Color("6fb84a"))
		"jupiter":
			for y in [-0.45, -0.1, 0.3]:
				var half = sqrt(1.0 - y * y) * size * 0.94
				draw_line(c + Vector2(-half, y * size), c + Vector2(half, y * size), Color("b9784f"), size * 0.13)
			draw_circle(c + Vector2(0.35, 0.32) * size, size * 0.16, Color("d8553a"))
		"moon", "mercury":
			for spot in [[-0.3, -0.2, 0.2], [0.35, 0.25, 0.16], [-0.1, 0.5, 0.13]]:
				draw_circle(c + Vector2(spot[0], spot[1]) * size, spot[2] * size, color.darkened(0.15))
		"mars":
			draw_circle(c + Vector2(0, -0.78) * size, size * 0.16, Color("fff0e4"))
		"saturn":
			_ring(c, r, 0.0, PI)


func _ring(c: Vector2, r: float, from: float, to: float):
	var line = PoolVector2Array()
	for i in 21:
		var a = lerp(from, to, i / 20.0)
		line.append(c + Vector2(cos(a) * r * 1.15, sin(a) * r * 0.3).rotated(-0.25))
	draw_polyline(line, Color("b08a4a"), r * 0.13, true)


func _arrow(way: String, c: Vector2, r: float):
	var turn = {"right": 0.0, "down": PI * 0.5, "left": PI, "up": -PI * 0.5}[way]
	var points = []
	for p in [[-0.8, -0.28], [0.1, -0.28], [0.1, -0.7], [0.9, 0], [0.1, 0.7], [0.1, 0.28], [-0.8, 0.28]]:
		points.append(c + Vector2(p[0], p[1]).rotated(turn) * r)
	_poly(points, TONES["g"])


func _coins(count: int, all: Rect2):
	var wide = U.clampi(count, 1, 5 if count <= 10 else 10)
	var rows = int(ceil(count / float(wide)))
	var step = min(min(all.size.x / wide, all.size.y / rows), 56.0)
	var from = (all.size - Vector2(wide, rows) * step) * 0.5
	for i in count:
		var at = from + (Vector2(i % wide, i / wide) + Vector2(0.5, 0.5)) * step
		_ball(at, step * 0.42, Color("ffc23c"))
		draw_arc(at, step * 0.28, 0, TAU, 20, Color("b07a1a"), 2.0, true)


func _mix(a: Color, b: Color, c: Vector2, r: float):
	_ball(c - Vector2(r * 1.05, 0), r * 0.6, a)
	_words("+", c, int(r * 0.7))
	_ball(c + Vector2(r * 1.05, 0), r * 0.6, b)


## The world with the line round its middle.
func _equator(all: Rect2):
	var part = Rect2(0, 1024 * 0.08, 2048, 1024 * 0.76)
	var by = min(all.size.x / part.size.x, all.size.y / part.size.y)
	var at = Rect2((all.size - part.size * by) * 0.5, part.size * by)
	draw_texture_rect_region(_texture, at, part)
	var y = at.position.y + (512 - part.position.y) * by
	for i in 24:
		var x = at.position.x + at.size.x * i / 24.0
		draw_line(Vector2(x, y), Vector2(x + at.size.x / 36.0, y), Color("e8372a"), 5.0)
	draw_rect(at, INK, false, 3.0)


## Two Countryballs with something between them; how they feel shows in the
## eyes and the mouth.
func _scene(one: Array, two: Array, thing: String, c: Vector2, r: float):
	var apart = r * (1.75 if thing != "" else 0.95)
	_countryball(c + Vector2(-apart, r * 0.1), r * 0.8, one[0], one[1], 1.0)
	_countryball(c + Vector2(apart, r * 0.1), r * 0.8, two[0], two[1], -1.0)
	if thing != "":
		var path = thing.split("/")
		if not _held.has(thing):
			_held[thing] = ItemIcons.of("learn", path[1]) if path[0] == "learn" else load("res://assets/icons/menu/%s_big.svg" % path[1])
		var picture = _held[thing]
		if picture != null:
			var size = picture.get_size() * min(r * 1.75 / picture.get_width(), r * 1.5 / picture.get_height())
			draw_texture_rect(picture, Rect2(c + Vector2(0, r * 0.15) - size * 0.5, size), false)


func _countryball(at: Vector2, r: float, country: String, mood: String, side: float):
	var ring = PoolVector2Array()
	var places = PoolVector2Array()
	for i in 32:
		var way = Vector2(cos(TAU * i / 32.0), sin(TAU * i / 32.0))
		ring.append(at + way * r)
		places.append(Vector2(0.5 + way.x / 3.0, 0.5 + way.y * 0.5))
	if not _held.has(country):
		_held[country] = _flat_flag(_country(country))
	draw_colored_polygon(ring, Color.white, places, _held[country])
	draw_arc(at, r, 0, TAU, 40, INK, 4.0, true)
	var wide = r * (0.27 if mood == "surprised" else 0.23)
	for k in [-1, 1]:
		var eye = at + Vector2(side * r * 0.2 + k * r * 0.3, -r * 0.15)
		draw_circle(eye, wide, Color.white)
		draw_arc(eye, wide, 0, TAU, 20, INK, 2.5, true)
		draw_circle(eye + Vector2(side * wide * 0.35, wide * (0.4 if mood == "sad" else 0.1)), wide * 0.42, INK)
	var mouth = at + Vector2(side * r * 0.2, r * 0.38)
	match mood:
		"happy": draw_arc(mouth - Vector2(0, r * 0.12), r * 0.24, 0.25, PI - 0.25, 14, INK, 4.0, true)
		"sad": draw_arc(mouth + Vector2(0, r * 0.2), r * 0.2, PI + 0.35, TAU - 0.35, 14, INK, 4.0, true)
		_: draw_circle(mouth + Vector2(0, r * 0.04), r * 0.1, INK)


## The world with one pin.
func _map(longitude: float, latitude: float, all: Rect2):
	# Without the ice at both ends there is more room for the rest.
	var part = Rect2(0, 1024 * 0.08, 2048, 1024 * 0.76)
	var by = min(all.size.x / part.size.x, all.size.y / part.size.y)
	var at = Rect2((all.size - part.size * by) * 0.5, part.size * by)
	draw_texture_rect_region(_texture, at, part)
	draw_rect(at, INK, false, 3.0)
	var spot = Vector2((longitude + 180.0) / 360.0 * 2048.0, (90.0 - latitude) / 180.0 * 1024.0)
	var tip = at.position + (spot - part.position) * by
	_poly([tip, tip + Vector2(-9, -24), tip + Vector2(9, -24)], Color("e8372a"), 2.0)
	_ball(tip + Vector2(0, -30), 13, Color("e8372a"))
	draw_circle(tip + Vector2(0, -30), 5, Color.white)


func _thing(name_now: String, c: Vector2, r: float):
	match name_now:
		"stop":
			var points = []
			for i in 8:
				points.append(c + Vector2(cos(TAU * (i + 0.5) / 8.0), sin(TAU * (i + 0.5) / 8.0)) * r * 0.9)
			_poly(points, TONES["r"])
			_words("STOP", c, int(r * 0.52), Color.white)
		"look":
			_arrow("left", c + Vector2(-r * 0.95, 0), r * 0.5)
			_arrow("right", c + Vector2(r * 0.95, 0), r * 0.5)
			_countryball(c, r * 0.5, "ID", "surprised", 0.0)
		"bottle":
			_box(Rect2(c + Vector2(-0.3, -0.3) * r, Vector2(0.6, 1.15) * r), Color("a8dcf0"))
			_box(Rect2(c + Vector2(-0.14, -0.68) * r, Vector2(0.28, 0.38) * r), Color("a8dcf0"))
			_box(Rect2(c + Vector2(-0.18, -0.9) * r, Vector2(0.36, 0.22) * r), TONES["b"])
			_box(Rect2(c + Vector2(-0.3, 0.0) * r, Vector2(0.6, 0.4) * r), Color("fffaf0"))
		"paper":
			_poly([c + Vector2(-0.6, -0.8) * r, c + Vector2(0.3, -0.8) * r, c + Vector2(0.6, -0.5) * r, c + Vector2(0.6, 0.8) * r, c + Vector2(-0.6, 0.8) * r], Color("fffaf0"))
			for y in [-0.35, -0.05, 0.25, 0.55]:
				draw_line(c + Vector2(-0.4, y) * r, c + Vector2(0.4, y) * r, Color("a8a099"), 3.0)
		"can":
			_box(Rect2(c + Vector2(-0.45, -0.7) * r, Vector2(0.9, 1.4) * r), Color("c9cfd4"))
			_box(Rect2(c + Vector2(-0.45, -0.35) * r, Vector2(0.9, 0.7) * r), TONES["r"])
		"box":
			_box(Rect2(c + Vector2(-0.8, -0.4) * r, Vector2(1.6, 1.1) * r), Color("d0a068"))
			_poly([c + Vector2(-0.8, -0.4) * r, c + Vector2(-0.5, -0.8) * r, c + Vector2(0.5, -0.8) * r, c + Vector2(0.8, -0.4) * r], Color("e0b880"))
			draw_line(c + Vector2(0, -0.4) * r, c + Vector2(0, 0.1) * r, Color("b9804f"), 8.0)
		"jar":
			_box(Rect2(c + Vector2(-0.55, -0.5) * r, Vector2(1.1, 1.3) * r), Color("d4eef4"))
			_box(Rect2(c + Vector2(-0.45, -0.8) * r, Vector2(0.9, 0.3) * r), TONES["y"])
		"lamp", "lamp_off":
			var on = name_now == "lamp"
			if on:
				for i in 7:
					var a = PI + PI * i / 6.0
					draw_line(c + Vector2(cos(a), sin(a) - 0.2) * r * 0.72, c + Vector2(cos(a), sin(a) - 0.2) * r * 0.95, Color("f39a3e"), 4.0, true)
			_ball(c + Vector2(0, -0.2) * r, r * 0.52, Color("ffe04a") if on else Color("c9cfd4"))
			_box(Rect2(c + Vector2(-0.24, 0.3) * r, Vector2(0.48, 0.45) * r), Color("8a8f94"))
		"tap":
			_box(Rect2(c + Vector2(-0.8, -0.4) * r, Vector2(1.1, 0.34) * r), Color("c9cfd4"))
			_box(Rect2(c + Vector2(0.0, -0.4) * r, Vector2(0.34, 0.7) * r), Color("c9cfd4"))
			_box(Rect2(c + Vector2(-0.45, -0.8) * r, Vector2(0.5, 0.22) * r), TONES["r"])
			for y in [0.45, 0.72]:
				_ball(c + Vector2(0.17, y) * r, r * 0.1, TONES["b"])
		"tv":
			_box(Rect2(c + Vector2(-0.95, -0.65) * r, Vector2(1.9, 1.15) * r), Color("4a4f58"))
			_box(Rect2(c + Vector2(-0.82, -0.53) * r, Vector2(1.64, 0.9) * r), Color("8fd0ea"))
			_ball(c + Vector2(0, -0.08) * r, r * 0.26, TONES["r"])
			_box(Rect2(c + Vector2(-0.4, 0.6) * r, Vector2(0.8, 0.14) * r), Color("4a4f58"))
		"fridge":
			_box(Rect2(c + Vector2(-0.6, -0.9) * r, Vector2(0.9, 1.8) * r), Color("eaf4f8"))
			for y in [-0.35, 0.15, 0.55]:
				draw_line(c + Vector2(-0.6, y) * r, c + Vector2(0.3, y) * r, INK, 2.0)
			_poly([c + Vector2(0.3, -0.9) * r, c + Vector2(0.8, -0.7) * r, c + Vector2(0.8, 0.95) * r, c + Vector2(0.3, 0.9) * r], Color("c4dfe8"))
			_ball(c + Vector2(-0.3, 0.02) * r, r * 0.12, TONES["r"])
			_ball(c + Vector2(0.0, 0.42) * r, r * 0.12, TONES["g"])
		"note":
			_ball(c + Vector2(-0.35, 0.5) * r, r * 0.26, TONES["p"])
			_ball(c + Vector2(0.45, 0.35) * r, r * 0.26, TONES["p"])
			draw_line(c + Vector2(-0.12, 0.5) * r, c + Vector2(-0.12, -0.6) * r, INK, 5.0)
			draw_line(c + Vector2(0.68, 0.35) * r, c + Vector2(0.68, -0.75) * r, INK, 5.0)
			draw_line(c + Vector2(-0.12, -0.6) * r, c + Vector2(0.68, -0.75) * r, INK, 10.0)
