class_name PrayerHall
extends Reference
## The inside of a mosque, for praying together. It is made only while somebody
## prays and stands far below the land, so it never adds to what is drawn in
## town. The wall of the qibla is at -Z. No writing: only patterns.

const SIZE = Vector3(15, 6.4, 17)


static func draw(k, _tint):
	var wall = Color("f3ead6")
	var stone = Color("dccba6")
	var wood = Color("7a4a2a")
	var gold = Color("d9a441")
	var green = Color("2f7d5f")
	var carpet = Color("8f2f38")
	var w = SIZE.x * 0.5
	var d = SIZE.z * 0.5
	k.box(Vector3(0, -0.4, 0), Vector3(SIZE.x + 1.0, 0.4, SIZE.z + 1.0), carpet)
	k.box(Vector3(0, SIZE.y, 0), Vector3(SIZE.x + 1.0, 0.4, SIZE.z + 1.0), Color("faf5e8"))
	for side in [-1.0, 1.0]:
		k.box(Vector3(side * (w + 0.25), 0, 0), Vector3(0.5, SIZE.y, SIZE.z), wall)
		k.box(Vector3(side * (w - 0.06), 0, 0), Vector3(0.12, 1.1, SIZE.z), green)
		k.box(Vector3(side * (w - 0.08), 1.1, 0), Vector3(0.16, 0.1, SIZE.z), gold)
		for z in [-5.4, -1.8, 1.8, 5.4]:
			_window(k, Vector3(side * (w - 0.04), 1.9, z), side, stone)
		# Columns that carry arches, along both sides.
		for z in [-6.6, -3.0, 0.6, 4.2]:
			_column(k, Vector3(side * 5.6, 0, z), stone, gold)
		k.box(Vector3(side * 5.6, 4.55, 0), Vector3(0.7, 0.55, SIZE.z), stone)
		k.box(Vector3(side * 5.24, 4.75, 0), Vector3(0.04, 0.14, SIZE.z), gold)
	k.box(Vector3(0, 0, d + 0.25), Vector3(SIZE.x, SIZE.y, 0.5), wall)
	k.box(Vector3(0, 0, -d - 0.25), Vector3(SIZE.x, SIZE.y, 0.5), wall)
	k.box(Vector3(0, 0, -d + 0.06), Vector3(SIZE.x, 1.1, 0.12), green)
	k.box(Vector3(0, 1.1, -d + 0.08), Vector3(SIZE.x, 0.1, 0.16), gold)
	# A band of eight-pointed stars under the ceiling.
	k.box(Vector3(0, 5.3, -d + 0.04), Vector3(SIZE.x, 0.7, 0.08), green.darkened(0.15))
	for i in 11:
		_star(k, Vector3(-6.5 + i * 1.3, 5.65, -d + 0.1), 0.26, gold)
	_mihrab(k, -d, green, gold, stone)
	_minbar(k, Vector3(3.6, 0, -d + 1.3), wood, gold)
	# Rows on the carpet, to stand in a straight line.
	for z in [-3.2, -1.2, 0.8, 2.8, 4.8]:
		k.box(Vector3(0, 0, z + 0.72), Vector3(10.0, 0.012, 0.1), Color("e6c878"))
		for i in 7:
			var x = (i - 3) * 1.3
			k.box(Vector3(x, 0, z), Vector3(1.08, 0.008, 1.2), carpet.lightened(0.09))
			k.box(Vector3(x, 0, z - 0.5), Vector3(0.36, 0.014, 0.1), Color("e6c878"))
	k.box(Vector3(0, 0, -5.4), Vector3(1.2, 0.012, 1.5), green)
	# Books on a shelf and a clock.
	k.box(Vector3(-5.0, 0, -d + 0.4), Vector3(1.9, 1.5, 0.5), wood)
	for row in 2:
		for i in 9:
			k.box(Vector3(-5.72 + i * 0.18, 0.16 + row * 0.66, -d + 0.62), Vector3(0.14, 0.46, 0.14), [green, carpet, Color("2f5f8f")][(i + row) % 3])
	# Lamps.
	for z in [-3.4, 2.6]:
		k.cylinder(Vector3(0, 4.9, z), 0.03, 0.03, 1.5, 6, gold)
		k.cylinder(Vector3(0, 4.75, z), 0.95, 0.95, 0.09, 12, gold)
		for i in 8:
			var a = TAU * i / 8.0
			k.blob(Vector3(cos(a) * 0.95, 4.98, z + sin(a) * 0.95), Vector3(0.12, 0.17, 0.12), Color("fff3c8"))


static func _window(k, at: Vector3, side: float, frame: Color):
	k.box(at + Vector3(-side * 0.02, -0.12, 0), Vector3(0.12, 2.1, 1.5), frame)
	k.box(at + Vector3(-side * 0.07, 0, 0), Vector3(0.1, 1.86, 1.22), Color("bfe3ef"))
	for z in [-0.3, 0.3]:
		k.box(at + Vector3(-side * 0.12, 0, z), Vector3(0.05, 1.86, 0.06), frame)
	for y in [0.6, 1.2]:
		k.box(at + Vector3(-side * 0.12, y, 0), Vector3(0.05, 0.06, 1.22), frame)


static func _column(k, at: Vector3, stone: Color, gold: Color):
	k.box(at, Vector3(0.8, 0.35, 0.8), stone.darkened(0.12))
	k.cylinder(at + Vector3(0, 0.35, 0), 0.26, 0.23, 3.85, 10, stone.lightened(0.25))
	k.cylinder(at + Vector3(0, 4.05, 0), 0.24, 0.42, 0.5, 10, gold)


static func _star(k, at: Vector3, r: float, color: Color):
	for turn in [0.0, PI * 0.25]:
		var points = []
		for i in 4:
			var a = turn + PI * 0.5 * i
			points.append(at + Vector3(cos(a) * r, sin(a) * r, turn * 0.01))
		k.face(points, at + Vector3(0, 0, -1), color)


## The niche that shows the direction of prayer.
static func _mihrab(k, z: float, green: Color, gold: Color, stone: Color):
	k.box(Vector3(0, 0, z + 0.12), Vector3(3.4, 4.7, 0.24), stone)
	k.box(Vector3(0, 0, z + 0.2), Vector3(3.0, 4.4, 0.24), gold)
	var inside = Vector3(0, 1.5, z - 2.0)
	for part in [[1.32, z + 0.33, green], [1.0, z + 0.34, green.darkened(0.28)]]:
		var points = [Vector3(-part[0], 0, part[1]), Vector3(part[0], 0, part[1])]
		for i in 9:
			var a = PI * i / 8.0
			points.append(Vector3(cos(a) * part[0], 2.4 + sin(a) * part[0] * 1.2, part[1]))
		k.face(points, inside, part[2])
	for i in 3:
		_star(k, Vector3(0, 1.0 + i * 0.95, z + 0.35), 0.3 if i == 1 else 0.2, gold)
	for side in [-1.0, 1.0]:
		k.cylinder(Vector3(side * 1.55, 0, z + 0.42), 0.13, 0.13, 3.0, 8, stone.lightened(0.3))


## The steps from which the sermon is given.
static func _minbar(k, at: Vector3, wood: Color, gold: Color):
	for i in 4:
		k.box(at + Vector3(0, 0, 0.75 - i * 0.42), Vector3(1.1, 0.34 * (i + 1), 0.42), wood.lightened(0.05 * i))
	for side in [-1.0, 1.0]:
		k.beam(at + Vector3(side * 0.58, 0.9, 0.95), at + Vector3(side * 0.58, 2.2, -0.55), 0.08, gold)
		k.beam(at + Vector3(side * 0.5, 1.36, -0.72), at + Vector3(side * 0.5, 3.2, -0.72), 0.08, wood)
	k.frustum(at + Vector3(0, 3.2, -0.55), Vector2(1.3, 0.9), Vector2(0.2, 0.2), 0.7, gold, true, true)
