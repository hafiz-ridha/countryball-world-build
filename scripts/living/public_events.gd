class_name PublicEvents
extends Spatial
## Public life by the calendar: morning market, parade, evening festival,
## fireworks and seasonal days. An event needs its venue to be built.

signal started(event)
signal ended(event)
signal sound(name, at)

const BUNTING_SPAN = 13.0
const BURSTS = 7
## Seconds a rocket climbs.
const CLIMB = 0.95

## The running event, or an empty dictionary.
var current = {}
var venue
var quiet = false
## Month and day; tests set it. Empty means the date of this device.
var today: Array = []

## What someone celebrates on a festival ground, whatever the calendar says.
var _held = {}
var _held_at

var _events: Array = []
var _pennants: Array = []
var _seasons: Array = []
var _objects
var _clock
var _weather
var _bunting
var _bunting_key = ""
## Kind of venue -> its object or null, until the town changes.
var _venues = {}
var _bursts: Array = []
var _next_burst: int = 0
var _burst_in: float = 0.0
## Rockets on their way: [node, from, to, 0..1].
var _rockets: Array = []


func setup(data: Dictionary, objects, clock, weather):
	_events = data["events"]
	_seasons = data["seasons"]
	_pennants = data["pennants"]
	_objects = objects
	_clock = clock
	_weather = weather
	_bunting = MeshInstance.new()
	_bunting.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(_bunting)
	for i in BURSTS:
		_bursts.append(_make_burst())
	objects.connect("changed", self, "_fn_public_events0", [objects])


## The season on this date, or an empty dictionary.
func season():
	var date = Time.get_date_dict_from_system()
	var now: int = (int(today[0]) * 100 + int(today[1])) if not today.empty() else int(date["month"]) * 100 + int(date["day"])
	if now == 0:
		return {}  # a console that does not tell the date
	for entry in _seasons:
		var first = int(entry["from"][0]) * 100 + int(entry["from"][1])
		var last = int(entry["to"][0]) * 100 + int(entry["to"][1])
		if (first <= last and now >= first and now <= last) or (first > last and (now >= first or now <= last)):
			return entry
	return {}


func is_today(event: Dictionary):
	return (_clock.day - 1 + int(event.get("offset", 0))) % int(event["every"]) == 0 or event["id"] in season().get("daily", [])


func has_fireworks():
	return not current.empty() and current.has("fireworks") and _clock.hour >= float(current["fireworks"])


func restart():
	current = {}
	venue = null
	release()
	_bunting_key = ""


func _process(delta: float):
	if not _rockets.empty():
		_fly_rockets(delta)
	var next = {}
	var place
	for event in _events:
		if _clock.hour >= float(event["from"]) and _clock.hour < float(event["to"]) and is_today(event) and not _weather.is_raining():
			place = _find_venue(event["venue"])
			if place != null:
				next = event
				break
	if not _held.empty():
		if is_instance_valid(_held_at) and _held_at.is_inside_tree():
			next = _held
			place = _held_at
		else:
			release()
	venue = place
	if next.get("id") != current.get("id"):
		var before = current
		current = next
		if not before.empty():
			emit_signal("ended", before)
		if not current.empty():
			emit_signal("started", current)
	_update_bunting()
	if has_fireworks() and not quiet:
		_burst_in -= delta
		if _burst_in <= 0.0:
			_burst_in = rand_range(0.7, 2.0)
			_launch()


func _find_venue(kind: String):
	if not _venues.has(kind) or _venues[kind] != null and not is_instance_valid(_venues[kind]):
		_venues[kind] = _look_for_venue(kind)
	return _venues[kind]


func _look_for_venue(kind: String):
	for object in _objects.objects.values():
		if _objects.catalog.items[object.state["item"]].get("venue", "") == kind:
			return object
	return null


## A celebration at this object, until `release` or until the object is gone.
func hold(object, title: String, activity: String):
	var music = ""
	for event in _events:
		if event["id"] == "festival":
			music = event.get("music", "")
	_held = {"id": "own " + title, "name": title, "activity": activity, "music": music, "festive": true}
	_held_at = object


func release():
	_held = {}
	_held_at = null


## A rocket from this box. It climbs with a tail of light and bursts in the part
## of the sky one is looking at, so that whoever lit it sees it.
func launch_from(at: Vector3):
	var from = at + Vector3(rand_range(-0.4, 0.4), 1.0, rand_range(-0.2, 0.2))
	var goal = at + Vector3(rand_range(-5, 5), rand_range(12, 16), rand_range(-5, 5))
	var camera = get_viewport().get_camera()
	if camera != null and camera.global_translation.distance_to(at) < 60.0:
		var eye = camera.global_translation
		var way = Vector3(0, 0, -rand_range(24, 29)).rotated(Vector3.UP, camera.global_rotation.y + rand_range(-0.42, 0.42))
		goal = eye + way
		goal.y = max(eye.y + rand_range(4.0, 7.5), at.y + 9.0)
	var rocket = MeshInstance.new()
	var kit = MeshKit.new()
	kit.cylinder(Vector3(0, -2.6, 0), 0.02, 0.13, 2.6, 6, MeshKit.lamp(Color("ffb84a")))
	kit.blob(Vector3.ZERO, Vector3(0.2, 0.32, 0.2), MeshKit.lamp(Color("fff3c4")))
	rocket.mesh = kit.commit()
	rocket.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(rocket)
	rocket.global_translation = from
	_rockets.append([rocket, from, goal, 0.0])
	emit_signal("sound", "pop", at)


func _fly_rockets(delta: float):
	for rocket in _rockets.duplicate():
		rocket[3] += delta / CLIMB
		var t = min(rocket[3], 1.0)
		var node = rocket[0]
		var before = node.global_translation
		# Straight up at first, then over to its place.
		var now = Vector3(lerp(rocket[1].x, rocket[2].x, t * t), lerp(rocket[1].y, rocket[2].y, 1.0 - (1.0 - t) * (1.0 - t)), lerp(rocket[1].z, rocket[2].z, t * t))
		var up = now - before
		if up.length() > 0.01:
			up = up.normalized()
			var side = up.cross(Vector3(0.31, 0.11, 0.94)).normalized()
			node.global_transform = Transform(Basis(side, up, side.cross(up)), now)
		if t >= 1.0:
			_rockets.erase(rocket)
			node.queue_free()
			_burst_at(rocket[2])


## Bursts go off at a distance, in the part of the sky the player looks at.
func _launch():
	var camera = get_viewport().get_camera()
	var turn = camera.global_rotation.y if camera != null else 0.0
	var from = camera.global_translation if camera != null else venue.global_translation
	_burst_at(Vector3(from.x, rand_range(15, 25), from.z) + Vector3(0, 0, rand_range(-62, -48)).rotated(Vector3.UP, turn + rand_range(-0.6, 0.6)))


func _burst_at(place: Vector3):
	var burst = _bursts[_next_burst]
	_next_burst = (_next_burst + 1) % BURSTS
	burst.global_translation = place
	var color: Color = U.pick([Color("ff5a4a"), Color("ffd24a"), Color("6fe07a"), Color("6fc3ff"), Color("ff8ae0"), Color("ffffff")])
	burst.color = color
	burst.restart()
	burst.emitting = true
	emit_signal("sound", "firework", burst.global_translation)


func _make_burst():
	var burst = CPUParticles.new()
	var spark = SphereMesh.new()
	spark.radius = 0.34
	spark.height = 0.68
	spark.radial_segments = 4
	spark.rings = 2
	var material = SpatialMaterial.new()
	material.flags_unshaded = true
	material.vertex_color_use_as_albedo = true
	spark.material = material
	burst.mesh = spark
	burst.emitting = false
	burst.one_shot = true
	burst.explosiveness = 1.0
	burst.amount = 100
	burst.lifetime = 1.7
	burst.direction = Vector3.UP
	burst.spread = 180.0
	burst.initial_velocity = 12.0
	burst.initial_velocity_random = 0.55
	burst.damping = 3.0
	burst.gravity = Vector3(0, -2.2, 0)
	var shrink = Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(0.6, 0.8))
	shrink.add_point(Vector2(1, 0))
	burst.scale_amount_curve = shrink
	burst.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	add_child(burst)
	return burst


## Red and white pennants between neighbouring street lamps on festive days.
func _update_bunting():
	var festive = not season().empty()
	for event in _events:
		festive = festive or (event.get("festive", false) and is_today(event))
	var key = "on" if festive else "off"
	if key == _bunting_key:
		return
	_bunting_key = key
	var poles: Array = []
	if festive:
		for object in _objects.objects.values():
			if _objects.catalog.items[object.state["item"]].get("bunting", false):
				poles.append(object.global_translation + Vector3.UP * 3.0)
	var kit = MeshKit.new()
	var strings: int = 0
	for i in poles.size():
		for j in range(i + 1, poles.size()):
			if poles[i].distance_to(poles[j]) <= BUNTING_SPAN and strings < 24:
				strings += 1
				_string(kit, poles[i], poles[j])
	_bunting.mesh = kit.commit() if strings > 0 else null


func _string(kit, a: Vector3, b: Vector3):
	var count = U.maxi(int(a.distance_to(b) / 0.6), 2)
	var previous = a
	var along = (b - a).normalized()
	var facing = along.cross(Vector3.UP)
	for i in range(1, count + 1):
		var t = float(i) / count
		var point = a.linear_interpolate(b, t) + Vector3.DOWN * sin(t * PI) * 0.2
		kit.beam(previous, point, 0.025, Color("5b4a3c"))
		var middle = (previous + point) * 0.5
		var pennant: Array = [middle - along * 0.2, middle + along * 0.2, middle + Vector3.DOWN * 0.36]
		var color = Color(_pennants[i % _pennants.size()])
		kit.face(pennant, middle - facing, color)
		kit.face(pennant, middle + facing, color)
		previous = point


func _fn_public_events0(objects):
	_venues.clear()
	_bunting_key = ""
	if venue != null and not objects.objects.has(venue.uid):
		venue = null
