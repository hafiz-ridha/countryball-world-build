class_name LandmarkManager
extends Spatial
## The one national landmark of a country. It owns the persistent record, so
## whether the landmark exists never depends on which nodes are in the scene.
##
## A landmark is either placed once by the player, after which it can only be
## moved, or "fixed": it stands on its own ground outside the building area from
## the beginning and cannot be edited in any way. See data/landmarks.

const CATEGORY = "landmark"

## Contents of data/landmarks/<id>.json.
var definition = {}
## {"id", "placed", "position", "rotation"}, exactly as it is saved.
var record = {}
## Object that shows the landmark, 0 when it is fixed or not placed.
var uid: int = 0

var _country_id = ""
var _objects
var _pools: Array = []


## Reads the definition and adds it to the building menu of its own country.
func configure(config: Dictionary, objects):
	_country_id = config["id"]
	_objects = objects
	objects.landmarks = self
	definition = JsonData.load_dict(config["landmark"])
	assert(definition["id"] == config["landmark_id"] and definition["country_id"] == _country_id)
	definition["country_name"] = config["name"]
	record = _empty_record()
	objects.catalog.categories.append({"id": CATEGORY, "name": "Landmark Nasional"})
	var item: Dictionary = (definition["item"]).duplicate(true)
	item.merge({"id": id(), "name": definition["name"], "category": CATEGORY, "placement": "grid", "layer": "structure"})
	objects.catalog.items[id()] = item


func id():
	return definition["id"]


func is_fixed():
	return definition.get("fixed", false)


func is_placed():
	return record.get("placed", false)


func is_landmark(item_id):
	return item_id == id()


func status():
	return "Sudah ditempatkan" if is_placed() else "Belum ditempatkan"


## Whether the building menu may start placing it.
func can_place():
	return not is_fixed() and not is_placed()


## Why this state may not be placed; empty when the landmark rules allow it.
func problem_with(state: Dictionary, own_uid: int):
	if definition.get("country_id") != _country_id or not is_landmark(state.get("item")):
		return "Landmark ini bukan milik negara ini"
	if is_fixed():
		return U.t("%s mempunyai tempatnya sendiri") % U.t(definition["name"])
	if is_placed() and own_uid != uid:
		return U.t("%s sudah ditempatkan") % U.t(definition["name"])
	return ""


## Called by WorldObjects for every change of the landmark, undo included.
func on_applied(object_uid: int, state: Dictionary):
	if state.empty():
		record = _empty_record()
		uid = 0
	else:
		record = {"id": id(), "placed": true, "position": state["position"], "rotation": state["rotation"]}
		uid = object_uid


## Puts back what the save says. Returns a message when that was not possible.
func restore(saved):
	if is_fixed():
		_stand_on_own_ground()
		return ""
	var data: Dictionary = saved if typeof(saved) == TYPE_DICTIONARY else {}
	if not (typeof(data.get("placed")) == TYPE_BOOL and data["placed"]):
		return ""
	var at = JsonData.to_vec3(data.get("position"), Vector3.INF)
	var turn = data.get("rotation", 0.0)
	if data.get("id") != id() or not U.fin(at) or not (typeof(turn) == TYPE_REAL or typeof(turn) == TYPE_INT):
		return U.t("Catatan landmark tidak terbaca. Tempatkan %s sekali lagi.") % U.t(definition["name"])
	var state = WorldObjects.make_state(id(), _objects.snap(id(), at, stepify(float(turn), 90.0), false), stepify(float(turn), 90.0), 0)
	if not _objects.is_inside(state):
		return U.t("Letak %s tidak sah. Tempatkan sekali lagi.") % U.t(definition["name"])
	_objects.restore_landmark(state)
	return ""


func to_save():
	return record.duplicate(true)


## True on the ground of a fixed landmark, where the game keeps quiet.
func is_quiet_at(point: Vector3):
	if not definition.has("quiet_zone"):
		return false
	var zone: Array = definition["quiet_zone"]
	return Rect2(zone[0], zone[1], zone[2], zone[3]).has_point(Vector2(point.x, point.z))


func _empty_record():
	return {"id": id(), "placed": false}


func _stand_on_own_ground():
	record = {"id": id(), "placed": true, "position": definition["position"], "rotation": definition["rotation"]}
	if get_child_count() > 0:
		return
	for part in definition["parts"]:
		var model = ModelLibrary.get_model(part["model"], Color.white)
		var node = MeshInstance.new()
		node.mesh = model.mesh
		node.translation = JsonData.to_vec3(part["position"])
		node.rotation_degrees.y = part["rotation"]
		add_child(node)
		var body = StaticBody.new()
		# Walls here also stop the camera.
		body.collision_layer = 3
		body.collision_mask = 0
		for solid in model.solids:
			PlacedObject.add_box(body, solid)
		node.add_child(body)
	for light in definition.get("lights", []):
		var pool = MeshInstance.new()
		pool.mesh = NightLights.pool_mesh()
		pool.translation = Vector3(light[0], 0.1, light[1])
		pool.scale = Vector3(light[2], 1, light[2])
		pool.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(pool)
