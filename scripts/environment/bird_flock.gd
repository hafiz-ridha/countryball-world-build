class_name BirdFlock
extends MultiMeshInstance
## Birds circling over the village by day: herons, or what the country sets.

const COUNT = 9

var _time: float = 0.0
var _presence: float = 1.0


func build():
	var tool_now = SurfaceTool.new()
	tool_now.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1.0, 1.0]:
		for point in [Vector3(0, 0, -0.25), Vector3(side * 0.95, 0, 0.12), Vector3(0, 0, 0.25)]:
			tool_now.add_normal(Vector3.UP)
			tool_now.add_vertex(point)
	for point in [Vector3(0, 0.01, -0.75), Vector3(0.1, 0, 0.1), Vector3(0, 0, 0.6), Vector3(0, 0.01, -0.75), Vector3(0, 0, 0.6), Vector3(-0.1, 0, 0.1)]:
		tool_now.add_normal(Vector3.UP)
		tool_now.add_vertex(point)
	var material = ShaderMaterial.new()
	material.shader = preload("res://scripts/environment/bird.shader")
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.custom_data_format = MultiMesh.CUSTOM_DATA_8BIT
	multimesh.mesh = tool_now.commit()
	multimesh.instance_count = COUNT
	material_override = material
	cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	set_custom_aabb(AABB(Vector3(-90, 0, -70), Vector3(180, 60, 140)))
	for i in COUNT:
		multimesh.set_instance_custom_data(i, Color(i / float(COUNT), 0, 0))


## `wanted` is 0 at night and in the rain: the flock climbs away and vanishes.
func fly(delta: float, wanted: float):
	_presence = move_toward(_presence, wanted, delta * 0.2)
	visible = _presence > 0.01
	if not visible:
		return
	_time += delta
	for i in COUNT:
		# A loose V along a slow figure-of-eight.
		var row = (i + 1) / 2
		var side = row * (1.0 if i % 2 else -1.0)
		var at = _point(_time - row * 0.35)
		var ahead = (_point(_time - row * 0.35 + 0.1) - at).normalized()
		at += ahead.cross(Vector3.UP).normalized() * side * 1.5
		multimesh.set_instance_transform(i, Transform(U.look_basis(ahead).scaled(Vector3.ONE * _presence),
				at + Vector3.UP * (1.0 - _presence) * 20.0))


func _point(time: float):
	var a = time * 0.13
	return Vector3(sin(a) * 58.0 - 14.0, 17.0 + sin(a * 2.7) * 4.0, sin(a * 2.0) * 26.0 - 2.0)
