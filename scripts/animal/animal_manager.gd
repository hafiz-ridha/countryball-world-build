class_name AnimalManager
extends Spatial
## The few animals of one country: where they may go and who is near them.

signal sound(name, at)

const PET_RANGE = 2.4

var animals: Array = []
var player
var nearby
var _npcs
var _objects
var _clock
var _weather
var _tick: int = 0
var _dirty = false


func setup(config: Dictionary, objects, new_player, npcs, clock, weather):
	player = new_player
	_npcs = npcs
	_objects = objects
	_clock = clock
	_weather = weather
	for type in JsonData.load_dict(config["animals"])["animals"]:
		var animal = Animal.new()
		add_child(animal)
		animal.setup(type, self)
		animals.append(animal)
	objects.connect("changed", self, "_fn_animal_manager0")


func load_from(entries):
	_dirty = false
	var saved = {}
	if typeof(entries) == TYPE_ARRAY:
		for entry in entries:
			if typeof(entry) == TYPE_DICTIONARY:
				saved[(entry).get("id")] = (entry).get("position")
	for animal in animals:
		var at = open_spot(JsonData.to_vec3(saved.get(animal.type["id"]), animal.home), animal.type)
		animal.place(at if U.fin(at) else animal.home)


func to_save():
	var result = []
	for animal in animals:
		result.append({"id": animal.type["id"], "position": JsonData.from_vec3(animal.global_translation)})
	return result


func pet_nearby():
	var animal = near_to(player)
	if animal == null:
		return false
	player.face_towards(animal.global_translation)
	animal.pet()
	return true


func is_night():
	return _clock.period() == "night"


func is_raining():
	return _weather.is_raining()


## Free, off the road, and with room for the whole body.
func is_open(point: Vector3, type: Dictionary):
	var reach = ceil(float(type["radius"]) - 0.6)
	for x in range(-int(reach), int(reach) + 1):
		for z in range(-int(reach), int(reach) + 1):
			var at = point + Vector3(x, 0, z)
			if not _npcs.nav.is_free(at) or _npcs.nav.is_road(at):
				return false
	return true


func open_spot(near: Vector3, type: Dictionary):
	var middle = Vector3(floor(near.x) + 0.5, 0, floor(near.z) + 0.5)
	for ring in 30:
		for x in range(-ring, ring + 1):
			for z in range(-ring, ring + 1):
				if U.maxi(U.absi(x), U.absi(z)) == ring and is_open(middle + Vector3(x, 0, z), type):
					return middle + Vector3(x, 0, z)
	return Vector3.INF


## Empty when the way leads over a road or through a gap that is too narrow.
func route(from: Vector3, to: Vector3, type: Dictionary):
	var path = _npcs.nav.path(from, to)
	for i in range(1, path.size()):
		if not is_open(path[i], type):
			path.resize(i if i > 3 else 0)
			break
	return path


func shelter_near(animal):
	var best = Vector3.INF
	for object in _objects.objects.values():
		if _objects.catalog.items[object.state["item"]].get("shelter", false):
			var reach = _objects.catalog.footprint(object.state["item"]).y * 0.5 + 1.0
			var at = open_spot(object.global_translation + object.global_transform.basis.z * reach, animal.type)
			if at.distance_to(animal.global_translation) < min(best.distance_to(animal.global_translation), 16.0):
				best = at
	return best


func is_someone_at(point: Vector3, asking, rider = null):
	var bodies: Array = [player.global_translation] if rider != player else []
	for brain in _npcs.brains:
		bodies.append(brain.character.global_translation)
	for body in bodies:
		if Vector2(body.x - point.x, body.z - point.z).length() < 0.75:
			return true
	for other in animals:
		if other != asking and other.global_translation.distance_to(point) < other.radius() + 0.2:
			return true
	return false


func _physics_process(delta: float):
	if _dirty:
		_dirty = false
		# Residents refresh the shared grid on the same signal; make sure it is current.
		_npcs.refresh_nav_if_needed()
		for animal in animals:
			animal.on_world_changed()
	_tick += 1
	for i in animals.size():
		# Animals far away move in fewer, larger steps.
		if animals[i].translation.distance_squared_to(player.translation) < 900.0:
			animals[i].tick(delta)
		elif (_tick + i) % 4 == 0:
			animals[i].tick(delta * 4.0)
	_find_nearby()


func _find_nearby():
	nearby = near_to(player)


## The animal within reach of this ball, that nobody rides.
func near_to(who):
	var found = null
	var best = INF
	for animal in animals:
		var distance = animal.global_translation.distance_to(who.global_translation)
		if animal.rider == null and distance < PET_RANGE + animal.radius() * 0.5 and distance < best:
			best = distance
			found = animal
	return found


func _fn_animal_manager0():
	_dirty = true
