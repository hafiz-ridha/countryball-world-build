class_name TrafficManager
extends Spatial
## Spawns and drives everything on the roads and rails the player has built.

const MAX_ACTIVE = 8
const MAX_TRAINS = 2
const TILES_PER_VEHICLE = 6
## The gates close this long before a train arrives.
const GATE_SECONDS = 5.0

var roads = RoadNetwork.new()
var vehicles: Array = []
var trains: Array = []
## Everyone traffic must give way to.
var characters: Array = []
var npcs
## The Soundscape, for the bells at level crossings.
var sounds
var rescues: int = 0
## Tile -> LevelCrossing.
var crossings = {}

var _objects
var _types: Array = []
## Police car, ambulance and fire engine: one of them is about at a time, and
## another takes its turn while nobody looks.
var _rescue_types: Array = []
var _rescue_turn = 0
var _rescue_time: float = 0.0
var _train_types: Array = []
var _flag
var _holders = {}
var _lamps = {}
var _signals_root
var _dirty = false
var _layout = 0
## The network that is being worked out, or null, and how far it is.
var _coming = null
var _coming_part: int = 0
var _begun_again: int = 0
## Like _layout, of the rails and stations alone: now, and when it was used.
var _rails = 0
var _rails_used = 0
## "tile direction" -> its pole, and part of town -> [what stands there, mesh].
var _poles = {}
var _pole_parts = {}
var _matters = {}
## Whether junctions are too close for a bus: 1, 0, or -1 for not known yet.
var _dense = -1
var _tick: int = 0
var _since_signals: float = 0.0


func setup(config: Dictionary, objects, player, residents):
	_objects = objects
	npcs = residents
	var data = JsonData.load_dict(config["transportation"])
	for type in data["road"]:
		(_rescue_types if type.has("flash") else _types).append(type)
	_rescue_turn = randi() % U.maxi(_rescue_types.size(), 1)
	_train_types = data["rail"]
	_flag = load(config["flag"])
	characters = [player]
	for brain in npcs.brains:
		characters.append(brain.character)
	_signals_root = Spatial.new()
	add_child(_signals_root)
	objects.connect("changed", self, "_fn_traffic_manager0")


## Call after loading a world, so nothing drives on the previous one.
func reset():
	for vehicle in vehicles:
		vehicle.queue_free()
	vehicles.clear()
	_holders.clear()
	_refresh()


func _physics_process(delta: float):
	if _dirty or _coming != null:
		_refresh_on()
	_since_signals += delta
	_tick += 1
	var turn = _tick % 6 == 0
	if turn:
		roads.step_signals(_since_signals)
		_since_signals = 0.0
		_update_lamps()
	for vehicle in vehicles:
		vehicle.drive(delta)
	for train in trains:
		train.drive(delta)
	_step_crossings(delta, turn)
	if not turn:
		return
	# A queue behind someone who gives way to a Countryball is not a jam.
	var courteous = U.any(vehicles, Cb.new(self, "_fn_traffic_manager1", []))
	for vehicle in vehicles.duplicate() :
		if courteous:
			vehicle.blocked_time = min(vehicle.blocked_time, Vehicle.GIVE_UP_SECONDS - 5.0)
		elif vehicle.is_stuck():
			rescues += 1
			if OS.has_environment("TRAFFIC_DEBUG"):
				_describe(vehicle)
			_respawn(vehicle)
	_change_rescue(delta * 6.0)


const RESCUE_SECONDS = 70.0
const OUT_OF_SIGHT = 34.0


func _rescue_vehicle():
	for vehicle in vehicles:
		if vehicle.type.has("flash"):
			return vehicle
	return null


func _change_rescue(delta: float):
	_rescue_time += delta
	if _rescue_time < RESCUE_SECONDS or _rescue_types.size() < 2:
		return
	var vehicle = _rescue_vehicle()
	if vehicle == null:
		return
	for i in U.mini(characters.size(), 1):
		if vehicle.global_translation.distance_to(characters[i].global_translation) < OUT_OF_SIGHT:
			return
	_rescue_time = 0.0
	_rescue_turn = (_rescue_turn + 1) % _rescue_types.size()
	_remove(vehicle)
	_spawn()


## Next piece of route when entering `tile` travelling in direction `from`.
func next_segment(vehicle, tile: Vector2, from: int):
	var back = RoadNetwork.opposite(from)
	var segment = {"tile": tile, "from": from, "to": back}
	if roads.is_parking(tile):
		segment["stop_at"] = roads.curve(from, back).get_baked_length() * 0.5
		segment["stop_seconds"] = rand_range(5.0, 11.0)
		return segment
	var options: Array = []
	var leave = -1
	for d in roads.ways(tile, from):
		if roads.tiles[tile]["kind"] == "ring" and roads.tiles[tile + RoadNetwork.DIRS[d]]["kind"] != "ring":
			leave = d
		if not roads.is_parking(tile + RoadNetwork.DIRS[d]):
			options.append(d)
		elif vehicle.type["parks"] and vehicle.last_stop != "parking" and randf() < 0.5:
			segment["to"] = d
			return segment
	if not options.empty():
		segment["to"] = U.pick(options)
	if leave >= 0 and vehicle.rounds() >= 5:
		segment["to"] = leave
	if vehicle.type["stops"] and segment["to"] == from and from in roads.stops.get(tile, []):
		segment["stop_at"] = 2.0
		segment["stop_seconds"] = 4.0
	if vehicle.last_stop == "parking" and randf() < 0.1:
		vehicle.last_stop = ""
	return segment


## Reserves the exclusive tile at route[index] together with any that follow it
## directly, so nobody ever waits inside a junction. All or nothing.
func request(vehicle, index: int):
	var first = vehicle.route[index]
	if not roads.ask_green(first["tile"], first["from"]):
		return false
	var wanted: Array = []
	var open: float = 0.0
	for i in range(index, vehicle.route.size()):
		var segment = vehicle.route[i]
		var tile: Vector2 = segment["tile"]
		if not roads.is_exclusive(tile):
			if not _has_room(vehicle, segment):
				return false
			# A stretch too short to stop in belongs to the junction before it.
			open += roads.curve(segment["from"], segment["to"]).get_baked_length()
			if open >= vehicle.length + 0.6:
				break
			continue
		open = 0.0
		if _holders.has(tile) and _holders[tile] != vehicle:
			if roads.is_parking(tile):
				vehicle.skip_parking(index)
			return false
		wanted.append(tile)
		if roads.is_parking(tile):
			break
	for tile in wanted:
		_holders[tile] = vehicle
		vehicle.held[tile] = -1.0
	return true


func release(tile: Vector2, vehicle):
	vehicle.held.erase(tile)
	if _holders.get(tile) == vehicle:
		_holders.erase(tile)


func release_all(vehicle):
	for tile in vehicle.held.keys():
		release(tile, vehicle)


func walker_on(tile: Vector2):
	var middle = RoadNetwork.center(tile)
	for character in characters:
		var offset = character.global_translation - middle
		if abs(offset.x) < 2.3 and abs(offset.z) < 2.3 and offset.y < 1.5:
			return character
	return null


## A resident is standing in the way; the player may stay as long as they like.
func ask_to_move(character, vehicle):
	npcs.clear_the_road(character, vehicle)


## Is there space for the whole vehicle just past the junction?
func _has_room(vehicle, segment: Dictionary):
	var travel = RoadNetwork.dir3(segment["from"])
	var entry = RoadNetwork.center(segment["tile"]) - travel * 2.0 + RoadNetwork.kerb_side(segment["from"])
	for other in vehicles:
		if other == vehicle or other.direction().dot(travel) < 0.1:
			continue
		var offset = other.global_translation - entry
		var ahead = offset.dot(travel)
		if abs(offset.dot(travel.cross(Vector3.UP))) < 0.8 and ahead > -1.0 and \
				ahead - other.length * 0.5 < vehicle.length + 0.6:
			return false
	return true


func _refresh():
	_dirty = false
	_coming = null
	_layout = _layout_now()
	roads.rebuild(_objects)
	_use_roads(true)


## The same with one step in every frame, so that laying a road never stops the
## picture. Until all is known, traffic goes on along the roads it had.
func _refresh_on():
	if _dirty:
		_dirty = false
		_layout = _layout_now()
		_coming = RoadNetwork.new()
		_coming_part = 0
		_begun_again += 1
	while _coming_part < RoadNetwork.PARTS.size():
		_coming.call(RoadNetwork.PARTS[_coming_part], _objects)
		_coming_part += 1
		# Someone who lays roads without a pause must not be left waiting.
		if _begun_again < 12:
			return
	roads.take(_coming)
	_coming = null
	_begun_again = 0
	_use_roads(false)


func _use_roads(all: bool):
	_dense = -1
	if all or _rails != _rails_used:
		_rails_used = _rails
		_refresh_trains()
		_build_crossings()
	# Large paved areas are nothing but junctions, so count open road as well.
	var open = U.filter(roads.tiles.keys(), Cb.new(self, "_fn_traffic_manager2", [])).size()
	var wanted = U.mini(U.mini(int(float(roads.tiles.size()) / TILES_PER_VEHICLE), int(open / 3.0)), MAX_ACTIVE - trains.size())
	wanted = int(ceil(wanted * {"low": 0.5, "high": 1.4}.get(SaveManager.load_settings().get("density", "normal"), 1.0)))
	for vehicle in vehicles.duplicate() :
		if not _fits(vehicle.type):
			_remove(vehicle)
	while vehicles.size() > wanted:
		_remove(vehicles[-1])
	_holders.clear()
	for vehicle in vehicles.duplicate() :
		vehicle.held.clear()
		var here = vehicle.route[0]
		var tile: Vector2 = here["tile"]
		var next: Vector2 = tile + RoadNetwork.DIRS[here["to"]]
		var behind = RoadNetwork.opposite(here["from"])
		if roads.tiles.has(tile) and roads.tiles.has(next) and here["to"] in roads.links_of(tile) \
				and behind in roads.links_of(tile):
			vehicle.route.resize(1)
			vehicle.look_now()
		elif roads.tiles.has(tile) and behind in roads.links_of(tile) and here["from"] == here["to"] and roads.closed.has(next) and vehicle.along < 2.2:
			# Road works ahead: round it goes, back where it came from.
			vehicle.turn_back()
		else:
			_respawn(vehicle)
			continue
		if roads.tiles.has(tile):
			if roads.is_exclusive(tile):
				_holders[tile] = vehicle
				vehicle.held[tile] = -1.0
	while vehicles.size() < wanted:
		if not _spawn():
			break
	_build_signals()


## Gates wherever a railway crosses a road.
func _build_crossings():
	var wanted = {}
	for object in _objects.objects.values():
		var item = _objects.catalog.items[object.state["item"]]
		if item.get("tile", "") == "railway":
			wanted[RoadNetwork.to_tile(object.translation)] = object.transform
	for tile in crossings.keys():
		if not wanted.has(tile) or not wanted[tile].is_equal_approx(crossings[tile].transform):
			crossings[tile].queue_free()
			crossings.erase(tile)
	for tile in wanted:
		if not crossings.has(tile):
			crossings[tile] = LevelCrossing.new()
			add_child(crossings[tile])
			crossings[tile].setup(tile, wanted[tile])


func _step_crossings(delta: float, look: bool):
	if crossings.empty():
		return
	var camera = get_viewport().get_camera()
	var eye = camera.global_transform.origin if camera != null else Vector3.ZERO
	for tile in crossings:
		var gate = crossings[tile]
		if look:
			gate.closed = false
			var track = gate.global_transform.xform(Vector3(0, 0, 1))
			for train in trains:
				var point = train.offset_of(track)
				if point > -999.0 and train.seconds_to(point) < GATE_SECONDS:
					gate.closed = true
		gate.step(delta, eye, sounds)


## Closed gates, or a crossing that one could not leave again.
func rail_is_shut(vehicle, index: int):
	var tile = vehicle.route[index]["tile"]
	if crossings.has(tile) and crossings[tile].closed:
		return true
	return index + 1 < vehicle.route.size() and not _has_room(vehicle, vehicle.route[index + 1])


## Is there a closed gate between this place and the next one?
func gate_between(from: Vector3, to: Vector3):
	if crossings.empty():
		return false
	var gate = crossings.get(RoadNetwork.to_tile(to))
	if gate == null or not gate.closed:
		return false
	var a = gate.global_transform.affine_inverse().xform(from).z - 1.0
	var b = gate.global_transform.affine_inverse().xform(to).z - 1.0
	return abs(a) > 1.3 and abs(b) < abs(a)


func train_between(from: Vector3, to: Vector3):
	for train in trains:
		if train.is_coming_at(from, to):
			return true
	return false


func _refresh_trains():
	# Every train begins and ends at a station.
	var lines = U.slice(U.filter(RailNetwork.find_lines(_objects), Cb.new(self, "_has_station", [])), 0, MAX_TRAINS)
	var keep: Array = []
	for i in lines.size():
		var found = null
		for train in trains:
			if train.line["key"] == lines[i]["key"]:
				found = train
		if found == null:
			found = Train.new()
			add_child(found)
			found.setup(lines[i], _train_types[i % _train_types.size()], _flag)
			found.characters = characters
			found.npcs = npcs
			found.vehicles = vehicles
		keep.append(found)
	for train in trains:
		if not (train in keep):
			train.queue_free()
	trains = keep


## Variety first: tries the types that are least common right now.
## A bus cannot clear a junction where most stretches are a single tile, and
## would jam a dense grid. There it stays away.
func _fits(type: Dictionary):
	if float(type["length"]) <= RoadNetwork.SIZE:
		return true
	if _dense >= 0:
		return _dense == 0
	var open: int = 0
	var short: int = 0
	for tile in roads.tiles:
		if roads.is_exclusive(tile):
			continue
		open += 1
		var links = roads.links_of(tile)
		if roads.is_exclusive(tile + RoadNetwork.DIRS[links[0]]) and roads.is_exclusive(tile + RoadNetwork.DIRS[links[1]]):
			short += 1
	_dense = int(short * 2 > open)
	return _dense == 0


func _spawn():
	var counts = {}
	for vehicle in vehicles:
		counts[vehicle.type["id"]] = int(counts.get(vehicle.type["id"], 0)) + 1
	# National vehicles first, then a random mix of the ordinary ones.
	var order = U.filter(_types, Cb.new(self, "_fn_traffic_manager3", []))
	var others = U.filter(_types, Cb.new(self, "_fn_traffic_manager4", []))
	others.shuffle()
	order.append_array(others)
	order = U.filter(order, Cb.new(self, "_fits", []))
	if vehicles.size() >= 2 and not _rescue_types.empty() and _rescue_vehicle() == null and _fits(_rescue_types[_rescue_turn]):
		var helper = Vehicle.new()
		add_child(helper)
		helper.setup(_rescue_types[_rescue_turn], self, _flag)
		vehicles.append(helper)
		if _respawn(helper):
			return true
	for round_number in _types.size() + 1:
		for type in order:
			if int(counts.get(type["id"], 0)) != round_number:
				continue
			var vehicle = Vehicle.new()
			add_child(vehicle)
			vehicle.setup(type, self, _flag)
			vehicles.append(vehicle)
			if _respawn(vehicle):
				return true
	return false


## Moves a vehicle to a quiet stretch of road. Removes it if there is none.
func _respawn(vehicle):
	var choices: Array = roads.tiles.keys()
	choices.shuffle()
	for tile in choices:
		if roads.is_exclusive(tile) or roads.tiles[tile].has("open") or _is_busy(tile, vehicle):
			continue
		var links = roads.links_of(tile)
		var enter = randi() % 2
		# Long vehicles must not appear with their nose or tail in a junction.
		if vehicle.length > 3.3 and (roads.is_exclusive(tile + RoadNetwork.DIRS[links[0]]) or roads.is_exclusive(tile + RoadNetwork.DIRS[links[1]])):
			continue
		vehicle.place(tile, RoadNetwork.opposite(links[enter]), links[1 - enter])
		return true
	_remove(vehicle)
	return false


func _is_busy(tile: Vector2, vehicle):
	var at = RoadNetwork.center(tile)
	for other in vehicles:
		if other != vehicle and not other.route.empty() and other.global_translation.distance_to(at) < 7.0:
			return true
	for character in characters:
		if character.global_translation.distance_to(at) < 5.0:
			return true
	return false


func _describe(stuck):
	print("  stuck")
	for v in vehicles:
		if v.global_translation.distance_to(stuck.global_translation) < 14.0:
			print("    %s%s at %.1f %.1f wait %.0f held %s junction %.1f traffic %.1f route %s" % ["* " if v == stuck else "", v.type["id"],
					v.global_translation.x, v.global_translation.z, v.blocked_time, v.held.keys(), v._gap_to_junction(INF), v._gap_to_traffic(),
					U.map(U.slice(v.route, 0, 4), Cb.new(self, "_fn_traffic_manager5", []))])


func _remove(vehicle):
	release_all(vehicle)
	vehicles.erase(vehicle)
	vehicle.queue_free()


## Keeps every pole that stays where it was.
func _build_signals():
	# The poles of one part of town are one mesh; a lamp is only lit near by.
	var places = {}
	var wanted = {}
	for tile in roads.signals:
		for travel in roads.signals[tile]["approaches"]:
			travel = int(travel)
			var key = "%d %d %d" % [tile.x, tile.y, travel]
			wanted[key] = true
			if not _poles.has(key):
				_poles[key] = _make_pole(tile, travel)
			var pole = _poles[key]
			var part = Vector2(floor(pole.translation.x / 40.0), floor(pole.translation.z / 40.0))
			if not places.has(part):
				places[part] = {}
			places[part][key] = pole.transform
	for key in _poles.keys():
		if not wanted.has(key):
			_lamps.erase(_poles[key].get_child(0))
			_poles[key].queue_free()
			_poles.erase(key)
	for part in _pole_parts.keys():
		if not places.has(part):
			_pole_parts[part][1].queue_free()
			_pole_parts.erase(part)
	for part in places:
		var keys = places[part].keys()
		keys.sort()
		var standing = PoolStringArray(keys).join(",")
		if not _pole_parts.has(part):
			var poles = MeshInstance.new()
			_signals_root.add_child(poles)
			_pole_parts[part] = ["", poles]
		if _pole_parts[part][0] != standing:
			_pole_parts[part][0] = standing
			_pole_parts[part][1].mesh = U.merged(ModelLibrary.get_model("signal", Color.white).mesh, places[part].values())


func _make_pole(tile: Vector2, travel: int):
	var pole = Spatial.new()
	# At the kerb, on the near side of the junction, facing the approach.
	pole.translation = RoadNetwork.center(tile) - RoadNetwork.dir3(travel) * 1.86 + RoadNetwork.kerb_side(travel) * 1.86
	pole.rotation.y = atan2(-RoadNetwork.dir3(travel).x, -RoadNetwork.dir3(travel).z)
	_signals_root.add_child(pole)
	var lamp = MeshInstance.new()
	lamp.mesh = VehicleLibrary.lamp_mesh()
	lamp.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	pole.add_child(lamp)
	_lamps[lamp] = [tile, travel, ""]
	return pole


func _update_lamps():
	var camera = get_viewport().get_camera()
	var eye = camera.global_transform.origin if camera != null else Vector3.ZERO
	for lamp in _lamps:
		lamp.visible = lamp.global_transform.origin.distance_squared_to(eye) < 2500.0
		var entry: Array = _lamps[lamp]
		var state = roads.light(entry[0], entry[1])
		if state != entry[2]:
			entry[2] = state
			lamp.translation = Vector3(0, {"red": 2.62, "amber": 2.4, "green": 2.18}[state], 0.14)
			lamp.material_override = VehicleLibrary.lamp_material(state)


## Most edits have nothing to do with roads or rails.
func _fn_traffic_manager0():
	if _layout_now() != _layout:
		_dirty = true


## Changes with every object that roads, stops or trains are made of.
func _layout_now():
	var items = _objects.catalog.items
	if _matters.empty():
		for id in items:
			_matters[id] = items[id].get("on_road", false) or items[id].has("tile") or items[id].has("canal") or items[id].get("stop", false) or items[id].get("rail", false) or items[id].get("station", false)
	var result = 0
	_rails = 0
	for object in _objects.objects.values():
		if _matters[object.state["item"]] and (not items[object.state["item"]].get("on_road", false) or roads.on_a_road(object.translation)):
			result = (result * 31 + object.get_instance_id()) % 1000000007
			if items[object.state["item"]].get("rail", false) or items[object.state["item"]].get("station", false) or items[object.state["item"]].get("tile", "") == "railway":
				_rails = (_rails * 31 + object.get_instance_id()) % 1000000007
	return result


func _fn_traffic_manager1(v):
	return v.waits_for_character()


func _fn_traffic_manager2(tile):
	return not roads.is_exclusive(tile)


func _fn_traffic_manager3(type):
	return type.get("national", false)


func _fn_traffic_manager4(type):
	return not type.get("national", false)


func _has_station(line):
	return not line["platforms"].empty()


func _fn_traffic_manager5(s):
	return "%s:%d>%d" % [s["tile"], s["from"], s["to"]]
