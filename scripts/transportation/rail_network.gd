class_name RailNetwork
extends Reference
## Finds straight runs of track long enough for a train, with their stations.
## Catalog fields: "rail", "station", and "elevation" for raised guideways,
## which only connect to track and stations at the same height.

const TILE = 2.0
const MIN_TILES = 10
## Radius of a bend, and how finely a train follows it.
const BEND = 5.0
const BEND_STEPS = 10


## Each line is {"key", "origin", "axis", "length", "calls"}, longest first. One
## with bends also has "curve", and "closed" when it comes back to its start.
static func find_lines(objects):
	var rows = {}
	var in_bends = {}
	var lines: Array = _bent_lines(objects, in_bends)
	for object in objects.objects.values():
		if objects.catalog.items[object.state["item"]].get("rail", false) and not in_bends.has(object.uid):
			var item = objects.catalog.items[object.state["item"]]
			var along_x = abs(object.global_transform.basis.z.x) > 0.5
			var at = object.translation
			if item.has("tile"):
				# A level crossing: the track runs across the road, off its middle.
				along_x = not along_x
				at += object.global_transform.basis.z
			var key = Vector3(int(along_x), U.roundi(at.z if along_x else at.x), _level(object, objects))
			if not rows.has(key):
				rows[key] = [] 
			var tiles = U.roundi(objects.catalog.footprint(object.state["item"]).y / TILE)
			for i in tiles:
				(rows[key] ).append(U.roundi((at.x if along_x else at.z) + (i - (tiles - 1) * 0.5) * TILE))
	for key in rows:
		var positions: Array = rows[key]
		positions.sort()
		var first: int = 0
		for i in range(1, positions.size() + 1):
			if i < positions.size() and positions[i] - positions[i - 1] == int(TILE):
				continue
			if i - first >= MIN_TILES:
				lines.append(_line(key, positions[first], i - first, objects))
			first = i
	lines.sort_custom(load("res://scripts/transportation/rail_network.gd"), "_fn_rail_network0")
	return lines


## Where a piece of track can be joined: [place, direction outwards] twice.
static func ends(object, catalog):
	var item = catalog.items[object.state["item"]]
	var turn = object.transform.basis
	var at = object.translation
	if item.get("bend", false):
		return [[at + turn.xform(Vector3(-2, 0, 3)), turn.z], [at + turn.xform(Vector3(3, 0, -2)), turn.x]]
	if item.has("tile"):
		at += turn.z
		return [[at - turn.x * TILE, -turn.x], [at + turn.x * TILE, turn.x]]
	var half = catalog.footprint(item["id"]).y * 0.5
	return [[at - turn.z * half, -turn.z], [at + turn.z * half, turn.z]]


static func _spot(at: Vector3, level):
	return Vector3(U.roundi(at.x), level, U.roundi(at.z))


## Place -> the pieces that end there, as [uid, number of that end].
static func joints(objects):
	var result = {}
	for object in objects.objects.values():
		if objects.catalog.items[object.state["item"]].get("rail", false):
			var both = ends(object, objects.catalog)
			for i in 2:
				var spot = _spot(both[i][0], _level(object, objects))
				if not result.has(spot):
					result[spot] = []
				result[spot].append([object.uid, i])
	return result


## Goes on from one end of a piece: [[uid, end it is entered by], ...].
static func _walk(uid: int, end: int, objects, places: Dictionary):
	var result = []
	var seen = {uid: true}
	while true:
		var object = objects.objects[uid]
		var out = ends(object, objects.catalog)[end]
		var next = null
		for other in places.get(_spot(out[0], _level(object, objects)), []):
			if other[0] != uid and ends(objects.objects[other[0]], objects.catalog)[other[1]][1].dot(out[1]) < -0.9:
				next = other
		if next == null:
			return result
		result.append(next)
		if seen.has(next[0]):
			return result
		seen[next[0]] = true
		uid = next[0]
		end = 1 - next[1]
	return result


## Every piece that is joined to this one, itself included.
static func run_of(uid: int, objects):
	var places = joints(objects)
	var result = [uid]
	for end in 2:
		for entry in _walk(uid, end, objects, places):
			if not (entry[0] in result):
				result.append(entry[0])
	return result


static func _bent_lines(objects, used: Dictionary):
	var result = []
	var bends = []
	for object in objects.objects.values():
		if objects.catalog.items[object.state["item"]].get("bend", false):
			bends.append(object.uid)
	if bends.empty():
		return result
	var places = joints(objects)
	for uid in bends:
		if used.has(uid):
			continue
		# To one end of the track first, then all of it from there.
		var back = _walk(uid, 0, objects, places)
		var closed = not back.empty() and back[-1][0] == uid
		var chain = []
		if closed:
			chain = [[uid, 1]] + back.slice(0, back.size() - 2) if back.size() > 1 else [[uid, 1]]
		else:
			var first = [uid, 0] if back.empty() else [back[-1][0], 1 - back[-1][1]]
			chain = [first] + _walk(first[0], 1 - first[1], objects, places)
		var curve = Curve3D.new()
		curve.bake_interval = 0.4
		var key = PoolStringArray()
		for entry in chain:
			used[entry[0]] = true
			key.append("%d.%d" % entry)
			var object = objects.objects[entry[0]]
			var both = ends(object, objects.catalog)
			var from = both[entry[1]][0]
			var to = both[1 - entry[1]][0]
			from.y = _level(object, objects) * 0.01
			to.y = from.y
			_add_point(curve, from)
			if objects.catalog.items[object.state["item"]].get("bend", false):
				var middle = object.translation + object.transform.basis.xform(Vector3(3, 0, 3))
				middle.y = from.y
				for i in range(1, BEND_STEPS):
					_add_point(curve, middle + (from - middle).slerp(to - middle, float(i) / BEND_STEPS))
			_add_point(curve, to)
		var length = curve.get_baked_length()
		if length < MIN_TILES * TILE:
			continue
		result.append(_bent_line(objects, curve, length, closed, "/".join(key)))
	return result


static func _add_point(curve, at: Vector3):
	if curve.get_point_count() == 0 or curve.get_point_position(curve.get_point_count() - 1).distance_to(at) > 0.05:
		curve.add_point(at)


static func _bent_line(objects, curve, length: float, closed: bool, key: String):
	var platforms: Array = []
	var level = curve.get_point_position(0).y
	for object in objects.objects.values():
		if objects.catalog.items[object.state["item"]].get("station", false) and abs(_level(object, objects) * 0.01 - level) < 0.1:
			var track = object.translation + object.transform.basis.z * 3.0
			track.y = level
			var along = curve.get_closest_offset(track)
			var there = curve.interpolate_baked(along)
			if there.distance_to(track) > 1.5:
				continue
			var axis = (curve.interpolate_baked(min(along + 0.5, length)) - curve.interpolate_baked(max(along - 0.5, 0.0))).normalized()
			# A platform stands beside straight track, not in a bend.
			if abs(axis.dot(object.transform.basis.x)) > 0.95:
				platforms.append({"along": along, "track": there, "axis": axis, "at": object.transform.xform(Vector3(0, 0, -2.9))})
	platforms.sort_custom(load("res://scripts/transportation/rail_network.gd"), "_fn_rail_network1")
	var calls: Array = []
	for i in platforms.size():
		calls.append(platforms[i]["along"])
		platforms[i]["name"] = "Stasiun" if platforms.size() == 1 else U.t("Stasiun %d") % (i + 1)
	var from = curve.interpolate_baked(0.0)
	return {"key": "%s/%s" % [key, calls], "origin": from, "axis": (curve.interpolate_baked(0.5) - from).normalized(),
			"length": length, "calls": calls, "platforms": platforms, "curve": curve, "closed": closed}


## Height of the track in centimetres, so that it can be part of a key.
static func _level(object, objects):
	return U.roundi(float(objects.catalog.items[object.state["item"]].get("elevation", 0.0)) * 100.0)


static func _line(key: Vector3, start: int, count: int, objects):
	var axis = Vector3.RIGHT if key.x == 1 else Vector3.BACK
	var side = float(key.y)
	var from = start - TILE * 0.5
	var origin = Vector3(from, 0, side) if key.x == 1 else Vector3(side, 0, from)
	origin.y = key.z * 0.01
	var calls: Array = []
	var platforms: Array = []
	for object in objects.objects.values():
		if objects.catalog.items[object.state["item"]].get("station", false) and _level(object, objects) == key.z:
			var track_side = object.translation + object.global_transform.basis.z * 3.0 - origin
			var along = track_side.dot(axis)
			if abs(track_side.dot(axis.cross(Vector3.UP))) < 1.5 and along > 0.0 and along < count * TILE:
				calls.append(along)
				platforms.append({"along": along, "track": origin + axis * along, "at": object.transform.xform(Vector3(0, 0, -2.9))})
	platforms.sort_custom(load("res://scripts/transportation/rail_network.gd"), "_fn_rail_network1")
	var names = ["Stasiun Barat", "Stasiun Tengah", "Stasiun Timur"] if key.x == 1 else ["Stasiun Utara", "Stasiun Tengah", "Stasiun Selatan"]
	for i in platforms.size():
		platforms[i]["name"] = "Stasiun" if platforms.size() == 1 else names[0] if i == 0 else names[2] if i == platforms.size() - 1 else names[1]
	return {"key": "%s/%d/%d/%s" % [key, start, count, calls], "origin": origin, "axis": axis,
			"length": count * TILE, "calls": calls, "platforms": platforms}


static func _fn_rail_network0(a, b):
	return a["length"] > b["length"]


static func _fn_rail_network1(a, b):
	return a["along"] < b["along"]
