class_name LivingWorld
extends Spatial
## Everything that makes a country feel alive while the player does nothing.
## Owns time, weather, animals, events, scenery and sound, and links them.

var clock = WorldClock.new()
var weather = Weather.new()
var animals = AnimalManager.new()
var events = PublicEvents.new()
var scenery = ScenicRoutes.new()
var sounds = Soundscape.new()
var puddles = Puddles.new()

## The player is at a holy place: no event music, crowd noise or fireworks.
var quiet = false setget _set_quiet

## Name -> node that holds what can be left out of the picture.
var parts = {"lampu": Spatial.new(), "burung": Spatial.new(), "pemandangan": Spatial.new()}

var _world
var _lights = NightLights.new()
var _birds = BirdFlock.new()
var _light_in: float = 0.0
var _lights_dirty = true
var _fountains: Array = []


func _set_quiet(value):
	quiet = value
	events.quiet = value


func setup(world):
	_world = world
	var config = world.config
	var data = JsonData.load_dict(config["living"])
	for node in [clock, weather, animals, events, sounds] + parts.values():
		add_child(node)
	parts["lampu"].add_child(_lights)
	parts["burung"].add_child(_birds)
	parts["pemandangan"].add_child(scenery)
	add_child(puddles)
	puddles.setup(world)
	Guard.step("hidup: cuaca")
	weather.setup(data["weather"])
	Guard.step("hidup: hewan")
	animals.setup(config, world.objects, world.player, world.npcs, clock, weather)
	Guard.step("hidup: acara")
	events.setup(data, world.objects, clock, weather)
	Guard.step("hidup: kapal")
	scenery.setup(config, world.player, world.objects)
	Guard.step("hidup: burung")
	_birds.build()
	if config.has("bird_color"):
		(_birds.material_override).set_shader_param("plumage", Color(config["bird_color"]))
	_birds.translation.y = config.get("bird_height", 0.0)
	Guard.step("hidup: jadwal")
	world.npcs.join_life(self, data["schedule"])

	sounds.connect("heard", world.hud, "caption")
	animals.connect("sound", self, "_fn_living_world0")
	events.connect("sound", self, "_fn_living_world1")
	weather.connect("thunder", self, "_on_thunder")
	world.daylight.gentle_light = SaveManager.load_settings().get("calm", false) == true
	events.connect("started", self, "_fn_living_world2", [world])
	world.objects.connect("changed", self, "_fn_living_world3")


func load_from(data: Dictionary):
	var time: Dictionary = data["time"] if typeof(data.get("time")) == TYPE_DICTIONARY else {}
	clock.running = time.get("running", true) == true
	clock.set_time(int(_number(time.get("day"), 1.0)), _number(time.get("hour"), 8.0))
	var sky: Dictionary = data["weather"] if typeof(data.get("weather")) == TYPE_DICTIONARY else {}
	weather.automatic = sky.get("automatic", true) == true
	weather.set_kind(str(sky.get("kind", "sunny")), true)
	animals.load_from(data.get("animals"))
	events.restart()
	_lights_dirty = true
	refresh()


func to_save():
	return {
		"time": {"day": clock.day, "hour": clock.hour, "running": clock.running},
		"weather": {"kind": weather.kind, "automatic": weather.automatic},
		"animals": animals.to_save(),
	}


## Brings light and lamps up to date now; also works while the game is paused.
func refresh():
	_world.daylight.apply(clock.hour, weather)
	if _lights_dirty:
		_lights_dirty = false
		_lights.rebuild(_world.objects)
		_fountains.clear()
		for object in _world.objects.objects.values():
			if object.state["item"] == "fountain":
				_fountains.append(object.global_translation)


func _process(delta: float):
	_light_in -= delta
	puddles.step(delta, weather.rain, _world.daylight.horizon())
	if _light_in <= 0.0 or _lights_dirty or weather.flash > 0.0:
		_light_in = 0.1
		refresh()
		_mix()
	_birds.fly(delta, (1.0 - _world.daylight.night) * (1.0 - weather.rain))


func _mix():
	var ear = _world.camera_rig.global_translation
	var night = _world.daylight.night
	var dry = 1.0 - weather.rain
	var shore = max(max(abs(ear.x) / 132.0, ear.z / 46.0), -ear.z / 116.0)
	var stream = INF
	for point in _world.terrain.water_points():
		stream = min(stream, point.distance_to(ear))
	var road = INF
	for vehicle in _world.traffic.vehicles:
		if vehicle.speed > 0.5:
			road = min(road, vehicle.global_translation.distance_to(ear))
	var rail = INF
	for train in _world.traffic.trains:
		if train.speed > 0.5:
			rail = min(rail, train.position_now().distance_to(ear))
	var spray = INF
	for fountain in _fountains:
		spray = min(spray, fountain.distance_to(ear))
	var crowd: float = 0.0
	var music = {}
	if not events.current.empty() and events.venue != null and not quiet:
		var level = Soundscape.near(events.venue.global_translation.distance_to(ear), 48.0)
		crowd = level * 0.5
		if events.current.get("music", "") in Soundscape.MUSIC:
			music[events.current["music"]] = level * 0.8
	sounds.wanted = {
		"wind": 0.1 + weather.wind * 0.14 + clamp(ear.y / 30.0, 0.0, 0.3),
		"waves": smoothstep(0.55, 1.05, shore) * 0.7 if _world.config.get("sea", true) else 0.0,
		"rain": weather.rain * 0.6,
		"river": Soundscape.near(stream, 22.0) * 0.6,
		"birds": (1.0 - night) * dry * 0.3,
		"crickets": night * dry * 0.28,
		"crowd": crowd,
		"traffic": Soundscape.near(road, 26.0) * 0.45,
		"train": Soundscape.near(rail, 42.0) * 0.8,
		"fountain": Soundscape.near(spray, 16.0) * 0.5,
	}
	sounds.wanted.merge(music)


func _number(value, fallback: float):
	return float(value) if (typeof(value) == TYPE_REAL or typeof(value) == TYPE_INT) and U.finite(float(value)) else fallback


func _on_thunder():
	var ear = _world.camera_rig.global_translation
	sounds.play_at("thunder", ear + Vector3(rand_range(-25, 25), 14, rand_range(-25, 25)), 0.0 if quiet else 0.5)


func _fn_living_world0(sound, at):
	sounds.play_at(sound, at)


func _fn_living_world1(sound, at):
	sounds.play_at(sound, at)


func _fn_living_world2(event, world):
	if quiet:
		return
	var season = events.season()
	world.hud.toast(U.t(event["name"]) + (" - " + U.t(str(season["name"])) if not season.empty() else "") + U.t(" dimulai!"), false)


func _fn_living_world3():
	_lights_dirty = true
