class_name Zones
extends Spatial
## Named quarters that the player marks out. They only give a place a name and
## a colour in building mode; nothing in the world depends on them.

const KINDS = [["homes", "Perumahan", "#e2a93b"], ["market", "Kawasan Pasar", "#c8402f"], ["park", "Taman Kota", "#4f9a45"], ["school", "Kawasan Sekolah", "#2f6fae"],
		["office", "Pusat Bisnis", "#7a8b99"], ["fun", "Tempat Bermain", "#e36a8a"], ["old_town", "Kota Tua", "#8a5a36"], ["harbour", "Pelabuhan", "#2f9fb8"], ["craft", "Kawasan Kerajinan", "#7a4fa0"]]
const LIMIT = 24

## [{"kind", "area": [x, z, width, depth]}]
var list = []


static func info(kind: String):
	for entry in KINDS:
		if entry[0] == kind:
			return entry
	return KINDS[0]


## Takes over what a save says, as far as it makes sense.
func load_from(saved):
	list = []
	if typeof(saved) == TYPE_ARRAY:
		for entry in saved:
			if typeof(entry) != TYPE_DICTIONARY or typeof(entry.get("area")) != TYPE_ARRAY or entry["area"].size() != 4 or list.size() >= LIMIT:
				continue
			var fine = true
			for number in entry["area"]:
				fine = fine and (typeof(number) == TYPE_REAL or typeof(number) == TYPE_INT) and abs(number) < 1000.0
			if fine and info(str(entry.get("kind")))[0] == str(entry.get("kind")):
				list.append({"kind": entry["kind"], "area": entry["area"].duplicate()})
	_draw()


func at(point: Vector3):
	for i in range(list.size() - 1, -1, -1):
		var a = list[i]["area"]
		if Rect2(a[0], a[1], a[2], a[3]).has_point(Vector2(point.x, point.z)):
			return list[i]
	return {}


## Gives an area the next name; after the last one it has none. Returns the name.
func step(area: Rect2):
	var middle = area.position + area.size * 0.5
	for i in list.size():
		var a = list[i]["area"]
		if Rect2(a[0], a[1], a[2], a[3]).has_point(middle):
			var next = KINDS.find(info(list[i]["kind"])) + 1
			list.remove(i)
			if next >= KINDS.size():
				_draw()
				return ""
			return _add(KINDS[next], area)
	return _add(KINDS[0], area)


func _add(kind: Array, area: Rect2):
	if list.size() >= LIMIT:
		list.pop_front()
	list.append({"kind": kind[0], "area": [stepify(area.position.x, 0.1), stepify(area.position.y, 0.1), stepify(area.size.x, 0.1), stepify(area.size.y, 0.1)]})
	_draw()
	return kind[1]


func _draw():
	for old in get_children():
		old.queue_free()
	for zone in list:
		var a = zone["area"]
		var look = info(zone["kind"])
		var carpet = MeshInstance.new()
		carpet.mesh = PlaneMesh.new()
		carpet.mesh.size = Vector2(a[2], a[3])
		var color = Color(look[2])
		color.a = 0.28
		carpet.material_override = BuildController._overlay(color)
		carpet.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		carpet.translation = Vector3(a[0] + a[2] * 0.5, 0.2, a[1] + a[3] * 0.5)
		add_child(carpet)
		var words = Label3D.new()
		words.text = U.t(look[1])
		words.font = U.font(40, 6)
		words.outline_modulate = Color(look[2]).darkened(0.35)
		words.billboard = SpatialMaterial.BILLBOARD_ENABLED
		words.pixel_size = 0.03
		words.no_depth_test = true
		words.translation = carpet.translation + Vector3.UP * 4.5
		add_child(words)
