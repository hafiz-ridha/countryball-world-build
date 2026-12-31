class_name Daylight
extends Spatial
## Sun, moon, sky, haze, clouds, rain and sea for a given hour and weather.

const CLOUD_RANGE = 170.0
const SHADOW_DISTANCE = 60.0
const FAIR_CLOUDS = 9
const CLOUDS = 24
const SUNRISE = 5.5
const SUNSET = 18.6
## Hour, sky top, horizon, light colour, light energy, ambient colour and energy.
const KEYS = [
	[0.0, "0c1436", "24335f", "a9bcff", 0.2, "6f82bd", 0.3],
	[4.8, "0f1a40", "33406b", "a9bcff", 0.18, "6f82bd", 0.3],
	[5.5, "3a4f86", "e59a78", "ffb58a", 0.0, "a49bb8", 0.31],
	[6.4, "5590c6", "f6cfa0", "ffc890", 0.42, "bfc0cf", 0.32],
	[8.0, "4c9fd8", "c9e8ee", "fff1d6", 0.6, "bcd6e6", 0.33],
	[15.5, "4c9fd8", "c9e8ee", "fff1d6", 0.6, "bcd6e6", 0.33],
	[17.3, "5a83b8", "f8c98c", "ffb469", 0.5, "d3c2b8", 0.32],
	[18.2, "3d4a84", "e8895f", "ff9257", 0.24, "a493b0", 0.31],
	[18.6, "2a3668", "a8607a", "ff9257", 0.0, "8a86b4", 0.31],
	[19.6, "0c1436", "24335f", "a9bcff", 0.2, "6f82bd", 0.3],
	[24.0, "0c1436", "24335f", "a9bcff", 0.2, "6f82bd", 0.3],
]

## Whether the sun and the moon cast shadows; a setting of the player.
## No flashes for who asked for a calm picture.
var gentle_light = false
var shadows = true setget _set_shadows

## 0 by day, 1 when lamps are fully lit.
var night: float = 0.0

## Name -> node that holds what can be left out of the picture.
var parts = {}

var _sun
var _sky
var _cloud_material = SpatialMaterial.new()
var _environment
var _clouds: Array = []
var _rain_material
var _drops
var _wind: float = 0.6


func _set_shadows(value):
	shadows = value
	if _sun != null:
		_sun.shadow_enabled = value


func set_shadow_reach(metres: float):
	if _sun != null:
		_sun.directional_shadow_max_distance = metres


func build(water_level: float, sea = true):
	_sun = DirectionalLight.new()
	_sun.directional_shadow_mode = DirectionalLight.SHADOW_ORTHOGONAL
	_sun.directional_shadow_max_distance = 40.0 if GameInput.is_console() else SHADOW_DISTANCE
	_sun.shadow_bias = 0.1
	_sun.directional_shadow_normal_bias = 1.4
	_sun.shadow_enabled = shadows
	add_child(_sun)

	_build_sky()
	_environment = Environment.new()
	_environment.background_mode = Environment.BG_COLOR
	_environment.ambient_light_sky_contribution = 0.0
	_environment.fog_enabled = true
	_environment.fog_depth_enabled = true
	_environment.fog_height_enabled = false
	var world_environment = WorldEnvironment.new()
	world_environment.environment = _environment
	add_child(world_environment)

	if sea:
		_build_sea(water_level)
	_build_clouds()
	_build_rain()
	apply(8.0, null)


## Weather may be null for clear skies.
func apply(hour: float, weather):
	var cover = weather.cover if weather != null else 0.0
	var fog = weather.fog if weather != null else 0.0
	var rain = weather.rain if weather != null else 0.0
	var dust = weather.dust if weather != null else 0.0
	var snow = weather.snow if weather != null else 0.0
	_wind = weather.wind if weather != null else 0.6

	var i: int = 0
	while float(KEYS[i + 1][0]) < hour:
		i += 1
	var a: Array = KEYS[i]
	var b: Array = KEYS[i + 1]
	var t = inverse_lerp(a[0], b[0], hour)
	var top = Color(a[1]).linear_interpolate(Color(b[1]), t)
	var horizon = Color(a[2]).linear_interpolate(Color(b[2]), t)
	var energy = lerp(a[4], b[4], t)
	night = max(smoothstep(17.6, 18.7, hour), 1.0 - smoothstep(5.2, 6.3, hour))

	# Overcast skies lose their colour but keep their brightness for the hour.
	var grey = cover * 0.75
	top = top.linear_interpolate(_grey(top, 0.92), grey)
	horizon = horizon.linear_interpolate(_grey(horizon, 0.9), grey)
	# Blown dust colours the whole sky.
	var sand = Color("d9b382") * clamp(U.luminance(horizon) * 1.15, 0.08, 1.0)
	horizon = horizon.linear_interpolate(U.alpha(sand, 1.0), dust * 0.85)
	_sky.set_shader_param("top", top.linear_interpolate(horizon, fog * 0.8))
	_sky.set_shader_param("horizon", horizon)
	_sky.set_shader_param("bottom", top.darkened(0.15).linear_interpolate(horizon, 0.5))
	_sky.set_shader_param("stars_strength", night * (1.0 - cover) * (1.0 - fog))
	_environment.background_color = horizon
	_environment.fog_color = horizon
	# The same haze as an exponential fog of this density, near enough.
	var density = 0.0016 + fog * 0.022
	_environment.fog_depth_begin = 2.0
	_environment.fog_depth_end = 2.1 / density
	_environment.fog_depth_curve = 0.5

	# The energies are meant for light that adds up linearly. This renderer
	# works with display values, so both are converted.
	var ambient = lerp(a[6], b[6], t) * (1.0 + cover * 0.35)
	if weather != null and weather.flash > 0.0 and gentle_light == false:
		ambient += smoothstep(0.0, 1.0, weather.flash) * 0.22
	var direct = energy * (1.0 - cover * 0.62)
	var base = pow(ambient * 0.62, 0.4545)
	var sun_color = Color(a[3]).linear_interpolate(Color(b[3]), t)
	_sun.light_color = sun_color
	_sun.light_energy = (pow(ambient * 0.62 + direct, 0.4545) - base) * 1.95
	_sun.shadow_color = Color(1, 1, 1) * (cover * 0.6)
	_sun.visible = direct > 0.005
	_environment.ambient_light_color = Color(a[5]).linear_interpolate(Color(b[5]), t)
	_environment.ambient_light_energy = pow(ambient, 0.4545)
	var on_water = _environment.ambient_light_color * _environment.ambient_light_energy + sun_color * _sun.light_energy * 0.8
	on_water = Color(min(on_water.r, 1.0), min(on_water.g, 1.0), min(on_water.b, 1.0))
	var waters = St.waters
	if St.fountain_water__mesh != null:
		waters = waters + [St.fountain_water__mesh.surface_get_material(0)]
	for water in waters:
		water.set_shader_param("light", on_water)
		water.set_shader_param("haze", horizon)
		water.set_shader_param("haze_end", _environment.fog_depth_end)
	_sky.set_shader_param("disc", sun_color.lightened(0.35))
	_sky.set_shader_param("disc_strength", (1.0 - cover) * (1.0 - fog) * smoothstep(0.0, 0.15, energy))
	if hour > SUNRISE and hour < SUNSET:
		var arc = inverse_lerp(SUNRISE, SUNSET, hour)
		_sun.rotation_degrees = Vector3(-16.0 - 42.0 * sin(arc * PI), lerp(35.0, -115.0, arc), 0)
	else:
		var arc = wrapf(hour - SUNSET, 0.0, 24.0) / (24.0 - SUNSET + SUNRISE)
		_sun.rotation_degrees = Vector3(-28.0 - 25.0 * sin(arc * PI), lerp(35.0, -80.0, arc), 0)

	_sky.set_shader_param("toward", _sun.transform.basis.z)
	_sky.set_shader_param("veil", (0.55 + cover * 0.3) * (1.0 - fog) * float(Finish.level() > 0))
	_sky.set_shader_param("veil_light", Color(1, 1, 1).linear_interpolate(horizon, 0.35) * lerp(0.3, 1.0, 1.0 - night))
	for water in St.waters:
		water.set_shader_param("toward", _sun.transform.basis.z)
		water.set_shader_param("sky", horizon.linear_interpolate(top, 0.35))
		water.set_shader_param("sparkle", (1.0 - cover) * (1.0 - fog))
	var cloud_light = Color(1, 1, 1).linear_interpolate(horizon, 0.25) * lerp(0.42, 1.0, 1.0 - night) * (1.0 - cover * 0.3)
	_cloud_material.albedo_color = U.alpha(cloud_light, 1.0)
	for c in _clouds.size():
		var shown = 1.0 if c < FAIR_CLOUDS else smoothstep(0.0, 1.0, cover)
		_clouds[c].visible = shown > 0.02
		_clouds[c].scale = Vector3.ONE * max(shown, 0.02) * (1.0 + cover * 0.35)
	_drops.visible = max(rain, snow) > 0.01
	_rain_material.set_shader_param("amount", max(rain, snow))
	_rain_material.set_shader_param("flakes", 1.0 if snow > rain else 0.0)
	_rain_material.set_shader_param("brightness", 1.0 - night * 0.55)
	# Lamps also help on dark, wet days.
	var lit = max(night, rain * 0.35)
	var painted = [MeshKit.shared_material(), Finish.ground()]
	if St.finish__meadow != null:
		painted.append(St.finish__meadow)
	for material in painted:
		material.set_shader_param("night", lit)
		material.set_shader_param("wind", _wind)
		material.set_shader_param("snow", snow)
	MeshKit.shared_material().set_shader_param("sky_tint", horizon.linear_interpolate(top, 0.3))
	NightLights.pool_material().set_shader_param("night", lit)


func _process(delta: float):
	for cloud in _clouds:
		cloud.translation.x = wrapf(cloud.translation.x + delta * (0.4 + _wind), -CLOUD_RANGE, CLOUD_RANGE)


func _grey(color: Color, brightness: float):
	var value = U.luminance(color) * brightness
	return Color(value * 0.96, value, value * 1.04)


func _part(title: String):
	if not parts.has(title):
		parts[title] = Spatial.new()
		add_child(parts[title])
	return parts[title]


## The colour of the sky low down, for water that mirrors it.
func horizon():
	return _environment.background_color


func try_rain():
	_drops.visible = true


func _build_sea(water_level: float):
	var plane = PlaneMesh.new()
	plane.size = Vector2(900, 900)
	var material = Finish.new_sea()
	var sea = MeshInstance.new()
	sea.mesh = plane
	sea.material_override = material
	sea.translation.y = water_level
	sea.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	_part("laut").add_child(sea)


func _build_clouds():
	_cloud_material.flags_unshaded = true
	_cloud_material.vertex_color_use_as_albedo = true
	var rng = RandomNumberGenerator.new()
	rng.seed = 11
	for i in CLOUDS:
		var kit = MeshKit.new()
		for j in 4:
			kit.blob(Vector3((j - 1.5) * 5.0, rng.randf_range(-0.6, 0.8), rng.randf_range(-2, 2)),
					Vector3(4.8, rng.randf_range(1.8, 3.2), 3.6), Color("fbfdff"), 0.08, i * 10 + j)
		var cloud = MeshInstance.new()
		cloud.mesh = kit.commit()
		cloud.material_override = _cloud_material
		cloud.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		cloud.translation = Vector3(rng.randf_range(-CLOUD_RANGE, CLOUD_RANGE), rng.randf_range(42, 62),
				rng.randf_range(-CLOUD_RANGE, CLOUD_RANGE))
		_part("awan").add_child(cloud)
		_clouds.append(cloud)


func _build_rain():
	var rng = RandomNumberGenerator.new()
	rng.seed = 3
	var tool_now = SurfaceTool.new()
	tool_now.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 700:
		var at = Vector3(rng.randf() * 30.0, rng.randf() * 16.0, rng.randf() * 30.0)
		for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
			tool_now.add_uv(corner)
			tool_now.add_vertex(at)
	_rain_material = ShaderMaterial.new()
	_rain_material.shader = preload("res://scripts/environment/rain.shader")
	_drops = MeshInstance.new()
	_drops.mesh = tool_now.commit()
	_drops.material_override = _rain_material
	_drops.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	_drops.set_custom_aabb(AABB(Vector3(-500, -100, -500), Vector3(1000, 300, 1000)))
	_part("hujan").add_child(_drops)


func _build_sky():
	_sky = ShaderMaterial.new()
	_sky.shader = preload("res://scripts/environment/sky.shader")
	_sky.render_priority = 100
	_sky.set_shader_param("stars", _star_texture())
	_sky.set_shader_param("grain", Finish.GRAIN)
	var ball = SphereMesh.new()
	ball.radius = 1.0
	ball.height = 2.0
	ball.radial_segments = 32
	ball.rings = 16
	var dome = MeshInstance.new()
	dome.mesh = ball
	dome.material_override = _sky
	dome.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	dome.set_custom_aabb(AABB(Vector3(-500, -300, -500), Vector3(1000, 600, 1000)))
	_part("langit").add_child(dome)


func _star_texture():
	var rng = RandomNumberGenerator.new()
	rng.seed = 21
	var image = Image.new()
	image.create(1024, 512, false, Image.FORMAT_RGB8)
	image.fill(Color(0, 0, 0, 1))
	image.lock()
	for i in 420:
		var bright = rng.randf_range(0.35, 1.0)
		image.set_pixel(rng.randi() % 1024, rng.randi() % 240, Color(bright, bright, bright * 0.95, 1))
	image.unlock()
	var texture = ImageTexture.new()
	texture.create_from_image(image, Texture.FLAG_FILTER)
	return texture
