class_name RailNetwork
extends Reference
## Finds straight runs of track long enough for a train, with their stations.
## Catalog fields: "rail", "station", and "elevation" for raised guideways,
## which only connect to track and stations at the same height.

const TILE = 2.0
const MIN_TILES = 10


## Each line is {"key", "origin", "axis", "length", "calls"}, longest first.
static func find_lines(objects):
	var rows = {}
	for object in objects.objects.values():
		if objects.catalog.items[object.state["item"]].get("rail", false):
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
	var lines: Array = []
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
