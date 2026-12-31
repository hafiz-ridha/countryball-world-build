class_name Finish
extends Reference
## How finely the world is painted. "Sedang" and "Bagus" use the ground with
## brush strokes, the sea with foam and depth and the soft light of the sky;
## "Ringan" falls back to the plain shaders of version 2, which every device
## with OpenGL ES 2 can draw.

const GRAIN = preload("res://assets/textures/grain.png")
const LEVELS = {"low": 0, "normal": 1, "high": 2}


static func level():
	if St.finish__level < 0:
		St.finish__level = LEVELS.get(str(SaveManager.load_settings().get("graphics", "normal")), 1)
	return St.finish__level


static func set_level(name: String):
	St.finish__level = LEVELS.get(name, 1)
	_paint(ground(), _ground_shader())
	for sea in St.finish__seas:
		_paint(sea, _sea_shader())
	MeshKit.shared_material().set_shader_param("finish", 1.0 if level() > 0 else 0.0)


static func _paint(material, shader):
	if material.shader != shader:
		material.shader = shader


static func _ground_shader():
	return load("res://scripts/environment/ground.shader") if level() > 0 else load("res://scripts/environment/world.shader")


static func _sea_shader():
	return load("res://scripts/environment/sea.shader") if level() > 0 else load("res://scripts/environment/water.shader")


## The material of the land.
static func ground():
	if St.finish__ground == null:
		St.finish__ground = ShaderMaterial.new()
		St.finish__ground.shader = _ground_shader()
		St.finish__ground.set_shader_param("grain", GRAIN)
	return St.finish__ground


static func new_sea():
	var material = ShaderMaterial.new()
	material.shader = _sea_shader()
	material.set_shader_param("grain", GRAIN)
	St.waters.append(material)
	St.finish__seas.append(material)
	_lay(material)
	return material


## Sand of the beaches and depth of the sea of the country that opens.
static func set_land(sand: Color, seabed, area: Rect2):
	ground().set_shader_param("sand", sand)
	St.finish__bed = [seabed, Plane(area.position.x, area.position.y, 1.0 / area.size.x, 1.0 / area.size.y)]
	for sea in St.finish__seas:
		_lay(sea)


static func _lay(sea):
	if St.finish__bed.empty():
		return
	sea.set_shader_param("seabed", St.finish__bed[0])
	sea.set_shader_param("frame", St.finish__bed[1])
