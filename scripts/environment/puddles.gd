class_name Puddles
extends MeshInstance
## Water that stays on the ground after a shower and dries up slowly. One flat
## mesh for the whole town, so one draw call, and none when it is dry.

const COUNT = 70
const FILL_SECONDS = 24.0
const DRY_SECONDS = 80.0

## 0 dry, 1 full.
var wet: float = 0.0
var _npcs
var _terrain
var _area = Rect2()


func setup(world):
	_npcs = world.npcs
	_terrain = world.terrain
	_area = world.objects.build_area
	cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	var paint = SpatialMaterial.new()
	paint.flags_unshaded = true
	paint.flags_transparent = true
	paint.vertex_color_use_as_albedo = true
	paint.params_cull_mode = SpatialMaterial.CULL_DISABLED
	material_override = paint
	visible = false


## Where there is open ground at this moment.
func _lay():
	var rng = RandomNumberGenerator.new()
	rng.seed = 77
	var tool_now = SurfaceTool.new()
	tool_now.begin(Mesh.PRIMITIVE_TRIANGLES)
	var made = 0
	for attempt in COUNT * 4:
		if made >= COUNT:
			break
		var at = Vector3(rng.randf_range(_area.position.x + 3, _area.end.x - 3), 0, rng.randf_range(_area.position.y + 3, _area.end.y - 3))
		if not _npcs.nav.is_free(at) or abs(_terrain.height_at(at.x, at.z)) > 0.02:
			continue
		made += 1
		at.y = 0.075 if _npcs.nav.is_road(at) else 0.03
		var wide = rng.randf_range(0.5, 1.5)
		var long = rng.randf_range(0.6, 1.2)
		var spin = rng.randf() * TAU
		var rim = []
		for i in 11:
			var a = TAU * i / 11.0
			var r = wide * rng.randf_range(0.78, 1.1)
			rim.append(at + Vector3(cos(a) * r, 0, sin(a) * r * long).rotated(Vector3.UP, spin))
		for i in 11:
			tool_now.add_color(Color(1.12, 1.12, 1.12, 1.0))
			tool_now.add_vertex(at)
			for point in [rim[(i + 1) % 11], rim[i]]:
				tool_now.add_color(Color(0.82, 0.86, 0.9, 0.75))
				tool_now.add_vertex(point)
	mesh = tool_now.commit() if made > 0 else null


func step(delta: float, rain: float, sky: Color):
	var was = wet
	if rain > 0.3:
		wet = min(wet + delta / FILL_SECONDS, 1.0)
	else:
		wet = max(wet - delta / DRY_SECONDS, 0.0)
	if was <= 0.0 and wet > 0.0:
		_lay()
	visible = wet > 0.02 and mesh != null
	if visible:
		material_override.albedo_color = U.alpha(sky.darkened(0.12), smoothstep(0.0, 1.0, wet) * 0.62)
