class_name RoadNetwork
extends Reference
## Lane graph derived from the placed avenue and parking tiles.
##
## Directions are 0 north, 1 east, 2 south, 3 west. Traffic keeps left
## or right, as the country does.
## A tile where vehicles could cross each other is "exclusive": one at a time.

const SIZE = 4.0
const DIRS = [Vector2(0, -1), Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0)]
const GREEN_SECONDS = 4.0
const AMBER_SECONDS = 0.8
## A green nobody uses gives way to waiting traffic after this long.
const SHORTEST_GREEN = 1.2

## The steps in which the network is worked out, for one frame each.
const PARTS = ["_read_tiles", "_link_tiles", "_place_signals"]

## Set by the country before anything is built.
# In the St singleton: road_network_keeps_right.

## Vector2i -> {"kind", "links": directions, "uid"}. Pieces longer than a tile
## (bridge, tunnel, roundabout) add "open", the sides that may join other roads;
## a bridge also its "rise".
var tiles = {}
## Vector2i -> travel directions that have a bus stop at their kerb.
var stops = {}
## Tiles where something stands in the lane, such as road works. Nobody drives
## there: traffic turns round or goes another way.
var closed = {}
## Tiles with traffic lights -> {"approaches": travel directions, "current",
## "amber", "elapsed", "asked": approach -> seconds since a vehicle waited there}.
var signals = {}


static func to_tile(at: Vector3):
	return Vector2(U.roundi(at.x / SIZE), U.roundi((at.z - 2.0) / SIZE))


static func center(tile: Vector2):
	return Vector3(tile.x * SIZE, 0.0, tile.y * SIZE + 2.0)


static func dir3(direction: int):
	return Vector3(DIRS[direction].x, 0.0, DIRS[direction].y)


## Direction of the nearest kerb, seen from the lane.
static func kerb_side(direction: int):
	return dir3((direction + (1 if St.road_network_keeps_right else 3)) % 4)


static func opposite(direction: int):
	return (direction + 2) % 4


func rebuild(objects):
	for part in PARTS:
		call(part, objects)


## Takes over what another one has worked out, all at once.
func take(other):
	tiles = other.tiles
	stops = other.stops
	signals = other.signals
	closed = other.closed


func _read_tiles(objects):
	tiles.clear()
	stops.clear()
	signals.clear()
	closed.clear()
	for object in objects.objects.values():
		var item: Dictionary = objects.catalog.items[object.state["item"]]
		var kind: String = item.get("tile", "")
		if kind != "" and not item.has("tiles"):
			tiles[to_tile(object.translation)] = {"kind": kind, "links": [] , "uid": object.uid}
		elif kind != "":
			_add_long(object, item, kind)
	_join_canals(objects)


func _link_tiles(objects):
	for tile in tiles:
		var entry: Dictionary = tiles[tile]
		var links: Array = entry["links"]
		var parking = entry["kind"] == "parking"
		var mask: int = 0
		for d in 4:
			var beside = tiles.get(tile + DIRS[d])
			# Parking lots open onto roads, never onto each other.
			if beside == null or parking and beside["kind"] == "parking":
				continue
			if (not entry.has("open") or d in entry["open"]) and (not beside.has("open") or (d + 2) % 4 in beside["open"]):
				links.append(d)
				mask |= 1 << d
		if not entry.has("open"):
			objects.objects[entry["uid"]].set_variant(str(mask), objects.catalog)


func _place_signals(objects):
	for tile in tiles:
		if is_parking(tile) or tiles[tile]["kind"] == "ring":
			continue
		var approaches: Array = []
		for d in links_of(tile):
			if not is_parking(tile + DIRS[d]):
				approaches.append(opposite(d))
		if approaches.size() >= 3:
			signals[tile] = {"approaches": approaches, "current": 0, "amber": false, "elapsed": 0.0, "asked": {}}
	for object in objects.objects.values():
		if objects.catalog.items[object.state["item"]].get("stop", false):
			var front = object.global_transform.basis.z
			var tile = to_tile(object.translation + front * 2.5)
			if tiles.has(tile) and not is_parking(tile):
				for d in 4:
					if kerb_side(d).dot(-front) > 0.9:
						if not stops.has(tile):
							stops[tile] = [] 
						(stops[tile] ).append(d)
	_close(objects)


## Takes the tiles with something in a lane out of the network. They keep
## their looks.
func _close(objects):
	for object in objects.objects.values():
		if not objects.catalog.items[object.state["item"]].get("on_road", false):
			continue
		var tile = to_tile(object.translation)
		if not tiles.has(tile):
			continue
		var size: Vector2 = objects.catalog.footprint(object.state["item"]) * 0.5 - Vector2(0.1, 0.1)
		var b = object.transform.basis
		var half = Vector2(abs(b.x.x) * size.x + abs(b.z.x) * size.y, abs(b.x.z) * size.x + abs(b.z.z) * size.y)
		for dx in [-1, 0, 1]:
			for dz in [-1, 0, 1]:
				var near: Vector2 = tile + Vector2(dx, dz)
				if tiles.has(near) and not closed.has(near) and _in_a_lane(near, object.translation - center(near), half):
					closed[near] = true
	for tile in closed:
		for d in links_of(tile):
			if not closed.has(tile + DIRS[d]):
				links_of(tile + DIRS[d]).erase(opposite(d))
		tiles[tile]["links"] = []


## Does something this large reach into where wheels go? At the kerb and on the
## line in the middle of a straight road it is in nobody's way.
func _in_a_lane(tile: Vector2, off: Vector3, half: Vector2):
	if abs(off.x) - half.x > 1.95 or abs(off.z) - half.y > 1.95:
		return false
	var links = links_of(tile)
	if links.size() == 2 and opposite(links[0]) == links[1]:
		var side = abs(off.x) if links[0] in [0, 2] else abs(off.z)
		var wide = half.x if links[0] in [0, 2] else half.y
		return side + wide > 0.27 and side - wide < 1.72
	return abs(off.x) - half.x < 1.72 and abs(off.z) - half.y < 1.72


func on_a_road(at: Vector3):
	return tiles.has(to_tile(at)) or tiles.has(to_tile(at + Vector3(1.5, 0, 1.5))) or tiles.has(to_tile(at - Vector3(1.5, 0, 1.5)))


## A bridge, tunnel or roundabout: "tiles" lists [x, z] of its tiles from the
## middle, before it is turned.
func _add_long(object, item: Dictionary, kind: String):
	var basis: Basis = object.transform.basis
	var along = int(abs(basis.z.x) > 0.5)
	for part in item["tiles"]:
		var step: Vector3 = basis.xform(Vector3(float(part[0]) * SIZE, 0, float(part[1]) * SIZE))
		var at = to_tile(object.translation + step)
		var entry = {"kind": kind, "links": [], "uid": object.uid, "open": [1, 3] if along else [0, 2]}
		if kind == "ring":
			var off = Vector2(U.roundi(step.x / SIZE), U.roundi(step.z / SIZE))
			entry["ring"] = off
			entry["open"] = []
			for d in 4:
				var to: Vector2 = off + DIRS[d]
				# Round the island, and outwards from the middle of each side.
				if to != Vector2.ZERO and (max(abs(to.x), abs(to.y)) <= 1.0 or off.x == 0.0 or off.y == 0.0):
					entry["open"].append(d)
		if item.has("rise"):
			entry["rise"] = item["rise"]
			entry["middle"] = object.translation
			entry["axis"] = along
		tiles[at] = entry


## Height of the road surface above the ground: only bridges have any.
func lift(tile: Vector2, x: float, z: float):
	var entry = tiles.get(tile)
	if entry == null or not entry.has("rise"):
		return 0.0
	var away = abs(x - entry["middle"].x) if entry["axis"] == 1 else abs(z - entry["middle"].z)
	return bridge_height(entry["rise"], away)


## `rise` is [height, half length of the level part, half length in all].
static func bridge_height(rise: Array, away: float):
	return float(rise[0]) * clamp((float(rise[2]) - away) / (float(rise[2]) - float(rise[1])), 0.0, 1.0)


## Where a vehicle that enters `tile` in direction `from` may go on to.
func ways(tile: Vector2, from: int):
	var result: Array = []
	var back = opposite(from)
	if tiles[tile]["kind"] != "ring":
		for d in links_of(tile):
			if d != back:
				result.append(d)
		return result
	# One way round the island, with the kerb always on the outside.
	var off: Vector2 = tiles[tile]["ring"]
	var turn = 3 if St.road_network_keeps_right else 1
	for d in links_of(tile):
		if d == back:
			continue
		var to: Vector2 = off + DIRS[d]
		if max(abs(to.x), abs(to.y)) > 1.0 or off.cross(DIRS[d]) * (1.0 if turn == 1 else -1.0) > 0.0:
			result.append(d)
	return result


## Canals take their shape from their neighbours, like roads.
func _join_canals(objects):
	var water = {}
	for object in objects.objects.values():
		if objects.catalog.items[object.state["item"]].get("canal", false):
			water[to_tile(object.translation)] = object
	for tile in water:
		var mask: int = 0
		for d in 4:
			if water.has(tile + DIRS[d]):
				mask |= 1 << d
		water[tile].set_variant(str(mask), objects.catalog)


func links_of(tile: Vector2):
	return tiles[tile]["links"]


func is_parking(tile: Vector2):
	return tiles[tile]["kind"] == "parking"


func is_exclusive(tile: Vector2):
	if is_parking(tile) or links_of(tile).size() != 2 or tiles[tile]["kind"] == "ring":
		return true
	for d in links_of(tile):
		if is_parking(tile + DIRS[d]):
			return true
	return false


## Asks for a green light. True when the approach may go now.
func ask_green(tile: Vector2, travel: int):
	if not signals.has(tile):
		return true
	signals[tile]["asked"][travel] = 0.0
	return light(tile, travel) == "green"


func light(tile: Vector2, travel: int):
	var signal_state: Dictionary = signals[tile]
	if signal_state["approaches"][signal_state["current"]] != travel:
		return "red"
	return "amber" if signal_state["amber"] else "green"


## One approach is green at a time; waiting traffic is served in turn.
func step_signals(delta: float):
	for state in signals.values():
		var approaches: Array = state["approaches"]
		var asked: Dictionary = state["asked"]
		for travel in asked.keys():
			travel = int(travel)
			asked[travel] += delta
			if asked[travel] > 0.3:
				asked.erase(travel)
		state["elapsed"] += delta
		if state["amber"]:
			if state["elapsed"] < AMBER_SECONDS:
				continue
			for i in range(1, approaches.size() + 1):
				var next: int = (state["current"] + i) % approaches.size()
				if asked.empty() or asked.has(approaches[next]):
					state["current"] = next
					break
			state["amber"] = false
			state["elapsed"] = 0.0
		else:
			var unused: bool = not asked.empty() and not asked.has(approaches[state["current"]])
			if state["elapsed"] >= GREEN_SECONDS or (unused and state["elapsed"] >= SHORTEST_GREEN):
				state["amber"] = true
				state["elapsed"] = 0.0


## Lane through a tile, relative to its centre.
func curve(from: int, to: int):
	var key = from * 4 + to
	if St.road_network__curves.has(key):
		return St.road_network__curves[key]
	var a = dir3(from) * -SIZE * 0.5 + kerb_side(from)
	var b = dir3(to) * SIZE * 0.5 + kerb_side(to)
	var result = Curve3D.new()
	result.bake_interval = 0.1
	if from == to:
		result.add_point(a)
		result.add_point(b)
	elif to == opposite(from):
		result.add_point(a, Vector3.ZERO, dir3(from) * 3.4)
		result.add_point(b, dir3(from) * 3.4, Vector3.ZERO)
	else:
		# Both lanes meet at this corner; 0.55 approximates a circular arc.
		var corner = kerb_side(from) + kerb_side(to)
		result.add_point(a, Vector3.ZERO, (corner - a) * 0.55)
		result.add_point(b, (corner - b) * 0.55, Vector3.ZERO)
	St.road_network__curves[key] = result
	return result
