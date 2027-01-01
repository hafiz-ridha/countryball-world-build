class_name FoodTables
extends Spatial
## Food and drinks that were put down. What stands on a table stays there, also
## in the save; what was thrown away lies on the ground for a moment and is gone
## by itself, so the town never gets dirty.

## How near one stands to reach a table or a bin.
const REACH = 1.1
const SHOWN_FROM = 42.0
## Seconds that something lies on the ground, and how long it takes to go.
const LIES = 7.0
const GOES = 0.7
const FLIES = 0.55
## More than this is never lying about.
const MOST = 8

## Uid of a table -> its dishes, "" where a place is free.
var tables = {}

var world
var _spots: Array = []
var _bins: Array = []
## Uid -> the pictures on that table.
var _shown = {}
## What was thrown away: [node, from, to, seconds, into a bin].
var _litter: Array = []
var _look_in: float = 0.0


func setup(new_world):
	world = new_world
	world.objects.connect("changed", self, "_on_changed")
	_on_changed()


func _on_changed():
	_spots = []
	_bins = []
	for uid in world.objects.objects:
		var item = world.objects.catalog.items[world.objects.objects[uid].state["item"]]
		if item.has("places"):
			_spots.append(uid)
		elif item.get("bin", false):
			_bins.append(uid)
	for uid in tables.keys():
		if not world.objects.objects.has(uid):
			tables.erase(uid)
	_look_in = 0.0


## The nearest table within reach as {"uid", "gap"}, or null. `full` looks for one
## with something on it, otherwise for one with a free place.
func table_near(who, full: bool):
	var best = null
	for uid in _spots:
		var gap = _gap(uid, who)
		if gap < REACH and (best == null or gap < best["gap"]):
			var dishes = tables.get(uid, [])
			if full and _last(dishes) >= 0 or not full and (dishes.empty() or "" in dishes):
				best = {"uid": uid, "gap": gap}
	return best


func bin_near(who):
	for uid in _bins:
		if _gap(uid, who) < REACH:
			return uid
	return 0


func _gap(uid: int, who):
	var object = world.objects.objects.get(uid)
	if object == null or object.translation.distance_to(who.global_translation) > 6.0:
		return 99.0
	var here = object.transform.affine_inverse().xform(who.global_translation)
	var half = world.objects.catalog.footprint(object.state["item"]) * 0.5
	return Vector2(max(abs(here.x) - half.x, 0.0), max(abs(here.z) - half.y, 0.0)).length()


static func _last(dishes: Array):
	for i in range(dishes.size() - 1, -1, -1):
		if dishes[i] != "":
			return i
	return -1


## The dish on top of the pile, so to say: the one that was put there last.
func on_table(uid: int):
	var dishes = tables.get(uid, [])
	var at = _last(dishes)
	return dishes[at] if at >= 0 else ""


func put(uid: int, dish: String):
	var dishes = tables.get(uid, []).duplicate()
	while dishes.size() < _places(uid).size():
		dishes.append("")
	var at = dishes.find("")
	if at < 0:
		return false
	dishes[at] = dish
	_lay(uid, dishes)
	Link.tell("table", [uid, dishes])
	return true


func pick(uid: int):
	var dishes = tables.get(uid, []).duplicate()
	var at = _last(dishes)
	if at < 0:
		return ""
	var dish = dishes[at]
	dishes[at] = ""
	_lay(uid, dishes)
	Link.tell("table", [uid, dishes])
	return dish


func _lay(uid: int, dishes: Array):
	if _last(dishes) < 0:
		tables.erase(uid)
	else:
		tables[uid] = dishes
	world._dirty = true
	_look_in = 0.0


func _places(uid: int):
	return world.objects.catalog.items[world.objects.objects[uid].state["item"]]["places"]


## What the other console says; anything odd is left out.
func hear(data):
	if typeof(data) == TYPE_ARRAY and data.size() == 2 and typeof(data[0]) == TYPE_INT and data[0] in _spots:
		_lay(data[0], _sane(data[0], data[1]))


func _sane(uid: int, dishes):
	var result = []
	if typeof(dishes) == TYPE_ARRAY:
		for dish in dishes:
			if result.size() < _places(uid).size():
				result.append(dish if typeof(dish) == TYPE_STRING and (world.foods.has(dish)) else "")
	return result


## A table is found again by its place, as its number is new in every session.
func to_save():
	var result = {}
	for uid in tables:
		if world.objects.objects.has(uid):
			result[world._bed_name(world.objects.objects[uid])] = tables[uid]
	return result


func load_from(saved):
	tables = {}
	for thing in _litter:
		thing[0].queue_free()
	_litter = []
	_on_changed()
	if typeof(saved) == TYPE_DICTIONARY:
		for uid in _spots:
			var name_now = world._bed_name(world.objects.objects[uid])
			if saved.has(name_now):
				var dishes = _sane(uid, saved[name_now])
				if _last(dishes) >= 0:
					tables[uid] = dishes


## The tables of a friend: every object has the same number there.
func load_shared(data):
	load_from({})
	if typeof(data) == TYPE_DICTIONARY:
		for uid in _spots:
			if data.has(uid):
				_lay(uid, _sane(uid, data[uid]))


# --- Thrown away -----------------------------------------------------------------

## In a bow from the hand: into the bin when one is near, else onto the ground.
func throw_away(dish: String, from: Vector3, yaw: float, bin: int = 0):
	var to = from + Vector3(0, 0, -1.3).rotated(Vector3.UP, yaw)
	to.y = max(world.terrain.height_at(to.x, to.z), from.y - 0.6)
	if bin != 0 and world.objects.objects.has(bin):
		to = world.objects.objects[bin].translation + Vector3.UP * 0.75
	Link.tell("litter", [dish, from, to, bin != 0])
	_throw(dish, from, to, bin != 0)


func hear_litter(data):
	if typeof(data) == TYPE_ARRAY and data.size() == 4 and typeof(data[0]) == TYPE_STRING and world.foods.has(data[0]) \
			and typeof(data[1]) == TYPE_VECTOR3 and U.fin(data[1]) and typeof(data[2]) == TYPE_VECTOR3 and U.fin(data[2]):
		_throw(data[0], data[1], data[2], data[3] == true)


func _throw(dish: String, from: Vector3, to: Vector3, into_bin: bool):
	var node = MeshInstance.new()
	node.mesh = Foods.mesh(dish)
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	node.global_translation = from
	_litter.append([node, from, to, 0.0, into_bin])
	while _litter.size() > MOST:
		_litter.pop_front()[0].queue_free()
	world.life.sounds.play_at("pop", from, 0.35)


func litter_count():
	return _litter.size()


func _process(delta: float):
	if world == null:
		return
	if not _litter.empty():
		_clean(delta)
	_look_in -= delta
	if _look_in <= 0.0:
		_look_in = 0.4
		_show_tables()


func _clean(delta: float):
	for thing in _litter.duplicate():
		var was = thing[3]
		thing[3] += delta
		var node = thing[0]
		var t = min(thing[3] / FLIES, 1.0)
		var at = thing[1].linear_interpolate(thing[2], t)
		at.y += sin(t * PI) * 0.7
		node.global_translation = at
		node.rotation = Vector3(t * 0.9 if not thing[4] else t * 3.0, t * 2.0, 0)
		if t < 1.0:
			continue
		if was < FLIES:
			world.life.sounds.play_at("ding" if thing[4] else "bump", at, 0.3)
		var over = thing[3] - FLIES - (0.0 if thing[4] else LIES)
		if over >= GOES or thing[4] and over >= 0.15:
			node.queue_free()
			_litter.erase(thing)
		elif over > 0.0:
			var left = 1.0 - over / (0.16 if thing[4] else GOES)
			node.scale = Vector3.ONE * max(left, 0.02)
			node.translation.y += (1.0 - left) * 0.35


# --- On the tables ---------------------------------------------------------------

func _show_tables():
	var camera = get_viewport().get_camera()
	var eye = camera.global_transform.origin if camera != null else Vector3.ZERO
	for uid in _shown.keys():
		if not tables.has(uid) or not world.objects.objects.has(uid):
			_shown[uid].queue_free()
			_shown.erase(uid)
	for uid in tables:
		var object = world.objects.objects.get(uid)
		if object == null:
			continue
		var near = object.translation.distance_to(eye) < SHOWN_FROM and object.visible
		if not _shown.has(uid):
			if not near:
				continue
			_shown[uid] = Spatial.new()
			add_child(_shown[uid])
		var root = _shown[uid]
		root.visible = near
		root.transform = object.transform
		var key = str(tables[uid], object.state["item"])
		if root.has_meta("key") and root.get_meta("key") == key:
			continue
		root.set_meta("key", key)
		for old in root.get_children():
			old.queue_free()
		var places = _places(uid)
		for i in U.mini(tables[uid].size(), places.size()):
			if tables[uid][i] == "":
				continue
			var plate = MeshInstance.new()
			plate.mesh = Foods.mesh(tables[uid][i])
			plate.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
			plate.translation = Vector3(places[i][0], places[i][1], places[i][2])
			plate.scale = Vector3.ONE * 0.8
			root.add_child(plate)
