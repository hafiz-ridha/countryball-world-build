class_name SpareLand
extends StaticBody
## A flat piece of land off the west coast of every country with nothing on it,
## so that nobody has to clear the town to build something of their own. A
## bridge leads there. Its top lies at zero, like the plain of the town.

const AREA = Rect2(-218, -44, 72, 72)
const SHORE = 5.0
const DEEP = 3.0
## The bridge, along z.
const BRIDGE_Z = 20.0
const BRIDGE_HALF = 3.0
const SQUARE = 4.0
## Where one arrives.
const DOOR = Vector3(-151, 0.1, 20)

## Where the bridge leaves the coast, and how high that is.
var start = Vector2(-124, 0.0)

var _terrain
var _dry = false


func setup(terrain, config: Dictionary):
	_terrain = terrain
	_dry = not config.get("sea", true)
	collision_layer = 1
	collision_mask = 0
	var x = -112.0
	while x > -137.0 and terrain.height_at(x - 1.0, BRIDGE_Z) > 0.0:
		x -= 1.0
	start = Vector2(x + 1.0, max(terrain.height_at(x + 1.0, BRIDGE_Z), 0.0) + 0.05)
	_build()
	terrain.spare = self


## Height of this land and its bridge, or below -90 where there is neither.
func height_at(x: float, z: float):
	if x < start.x and x >= AREA.end.x and abs(z - BRIDGE_Z) <= BRIDGE_HALF:
		return start.y * (x - AREA.end.x) / (start.x - AREA.end.x)
	var out = max(max(AREA.position.x - x, x - AREA.end.x), max(AREA.position.y - z, z - AREA.end.y))
	if out <= 0.0:
		return 0.0
	if _dry and x < -139.0:
		return max(-DEEP * out / SHORE, -0.45)
	return -DEEP * out / SHORE if out < SHORE else -99.0


func _build():
	var kit = MeshKit.new()
	var grass = _terrain._color(Vector3(-40, 0.3, 10), 0.0)
	# Squares to measure by; they lie side by side, so nothing flickers.
	var squares = int(AREA.size.x / SQUARE)
	for i in squares:
		for j in squares:
			var at = AREA.position + Vector2(i, j) * SQUARE
			var tone = grass.lightened(0.09) if (i + j) % 2 else grass.darkened(0.03)
			kit.face([Vector3(at.x, 0, at.y), Vector3(at.x + SQUARE, 0, at.y), Vector3(at.x + SQUARE, 0, at.y + SQUARE), Vector3(at.x, 0, at.y + SQUARE)], Vector3(at.x, -9, at.y), tone)
	var middle = AREA.get_center()
	var sand = _terrain._beach_sand()
	var top = _ring(0.0, 0.0)
	var foot = _ring(SHORE, -DEEP)
	for i in 4:
		var next = (i + 1) % 4
		kit.face([top[i], top[next], foot[next], foot[i]], Vector3(middle.x, -9, middle.y), sand)
	# Flags on the corners.
	for i in 4:
		var at = top[i] + (Vector3(middle.x, 0, middle.y) - top[i]).normalized() * 1.2
		kit.cylinder(at, 0.09, 0.07, 3.2, 6, Color("f6f2e8"))
		kit.box(at + Vector3(0.62, 2.3, 0), Vector3(1.1, 0.75, 0.06), [Color("e8674f"), Color("ffc94d"), Color("6fb84a"), Color("4f9fd0")][i])
	# The sign at the bridge: a house to be, with a plus.
	var board = Vector3(AREA.end.x - 3.0, 0, BRIDGE_Z - BRIDGE_HALF - 2.2)
	for side in [-1, 1]:
		kit.box(board + Vector3(0, 0, side * 1.1), Vector3(0.16, 2.6, 0.16), Color("8a6240"))
	kit.box(board + Vector3(0, 1.0, 0), Vector3(0.18, 1.7, 2.8), Color("fff3d8"))
	for side in [-1, 1]:
		var face = board + Vector3(side * 0.1, 0, 0)
		kit.box(face + Vector3(0, 1.2, 0.45), Vector3(0.04, 0.6, 0.9), Color("f0a04a"))
		kit.face([face + Vector3(side * 0.02, 1.8, -0.15), face + Vector3(side * 0.02, 1.8, 1.05), face + Vector3(side * 0.02, 2.4, 0.45)], board + Vector3(0, 1.8, 0), Color("c8402f"))
		kit.box(face + Vector3(0, 1.62, -0.75), Vector3(0.04, 0.18, 0.75), Color("5f9f4a"))
		kit.box(face + Vector3(0, 1.34, -0.75), Vector3(0.04, 0.75, 0.18), Color("5f9f4a"))
	_draw_bridge(kit)
	var node = MeshInstance.new()
	node.mesh = kit.commit()
	node.name = "Land"
	add_child(node)
	var hull = ConvexPolygonShape.new()
	hull.points = PoolVector3Array(top + foot)
	_shape(hull, Vector3.ZERO)
	var deck = ConvexPolygonShape.new()
	var points = []
	for z in [BRIDGE_Z - BRIDGE_HALF, BRIDGE_Z + BRIDGE_HALF]:
		for drop in [0.0, 0.6]:
			points.append(Vector3(start.x, start.y - drop, z))
			points.append(Vector3(AREA.end.x, -drop, z))
	deck.points = PoolVector3Array(points)
	_shape(deck, Vector3.ZERO)
	if _dry:
		# Desert goes on around it, so that nobody sinks into the sand.
		var floor_now = BoxShape.new()
		floor_now.extents = Vector3(46, 1, 114)
		_shape(floor_now, Vector3(-184, -1.45, _terrain.MIDDLE - 20.0))


func _draw_bridge(kit):
	var wood = Color("b9804f")
	var long = start.x - AREA.end.x
	var planks = int(long / 1.0)
	for i in planks:
		var x0 = AREA.end.x + long * i / planks
		var x1 = AREA.end.x + long * (i + 1) / planks
		var y0 = start.y * i / planks
		var y1 = start.y * (i + 1) / planks
		var tone = wood.lightened(0.1) if i % 2 else wood
		var a = BRIDGE_Z - BRIDGE_HALF
		var b = BRIDGE_Z + BRIDGE_HALF
		kit.face([Vector3(x0, y0, a), Vector3(x1, y1, a), Vector3(x1, y1, b), Vector3(x0, y0, b)], Vector3(x0, -20, BRIDGE_Z), tone)
		for z in [a, b]:
			kit.face([Vector3(x0, y0, z), Vector3(x1, y1, z), Vector3(x1, y1 - 0.35, z), Vector3(x0, y0 - 0.35, z)], Vector3(x0, y0, BRIDGE_Z), wood.darkened(0.25))
	for i in range(0, planks + 1, 4):
		var at = Vector3(AREA.end.x + long * i / planks, start.y * i / planks, 0)
		for z in [BRIDGE_Z - BRIDGE_HALF, BRIDGE_Z + BRIDGE_HALF]:
			kit.cylinder(at + Vector3(0, -5, z), 0.2, 0.2, 5.0, 6, wood.darkened(0.35))
			kit.box(at + Vector3(0, 0, z), Vector3(0.18, 0.95, 0.18), wood.darkened(0.2))
	for z in [BRIDGE_Z - BRIDGE_HALF, BRIDGE_Z + BRIDGE_HALF]:
		kit.beam(Vector3(AREA.end.x, 0.85, z), Vector3(start.x, start.y + 0.85, z), 0.12, Color("f6f2e8"))


func _ring(out: float, y: float):
	var a = AREA.grow(out)
	return [Vector3(a.position.x, y, a.position.y), Vector3(a.end.x, y, a.position.y), Vector3(a.end.x, y, a.end.y), Vector3(a.position.x, y, a.end.y)]


func _shape(shape, at: Vector3):
	var node = CollisionShape.new()
	node.shape = shape
	node.translation = at
	add_child(node)
