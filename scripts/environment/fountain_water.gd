class_name FountainWater
extends MeshInstance
## Moving water for the fountain model: a pool, eight jets and a spill.



func _init():
	if St.fountain_water__mesh == null:
		St.fountain_water__mesh = _build()
	mesh = St.fountain_water__mesh
	cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF


static func _build():
	var tool_now = SurfaceTool.new()
	tool_now.begin(Mesh.PRIMITIVE_TRIANGLES)
	tool_now.add_normal(Vector3.UP)
	for ring in [[1.62, 0.4], [0.72, 1.3]]:
		for i in 16:
			var a = TAU * i / 16.0
			var b = TAU * (i + 1) / 16.0
			for corner in [[0.0, 0.0], [a, ring[0]], [b, ring[0]]]:
				tool_now.add_uv(Vector2(0.5, float(corner[1])))
				tool_now.add_vertex(Vector3(cos(corner[0]) * float(corner[1]), ring[1], sin(corner[0]) * float(corner[1])))
	for i in 8:
		var a = TAU * i / 8.0
		var out = Vector3(cos(a), 0, sin(a))
		var side = Vector3(-out.z, 0, out.x) * 0.07
		for j in 8:
			var quad: Array = []
			for t in [j / 8.0, (j + 1) / 8.0]:
				t = float(t)
				# Up from the top bowl and down into the pool.
				quad.append(out * (0.12 + t * 1.25) + Vector3.UP * (1.8 + t * 1.5 - t * t * 2.9))
			for corner in [[0, -1.0], [1, -1.0], [1, 1.0], [0, -1.0], [1, 1.0], [0, 1.0]]:
				tool_now.add_uv(Vector2(0.5 + float(corner[1]) * 0.5, (j + int(corner[0])) * 0.35))
				tool_now.add_vertex(quad[corner[0]] + side * float(corner[1]))
	var material = ShaderMaterial.new()
	material.shader = preload("res://scripts/environment/flow.shader")
	material.set_shader_param("speed", 1.6)
	material.set_shader_param("tint", Color("9fdcea"))
	tool_now.set_material(material)
	return tool_now.commit()
