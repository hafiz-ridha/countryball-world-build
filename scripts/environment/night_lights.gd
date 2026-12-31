class_name NightLights
extends MeshInstance
## Pools of light under everything whose catalog entry has "light": [x, z, radius].



static func pool_mesh():
	if St.night_lights__pool == null:
		St.night_lights__pool = PlaneMesh.new()
		St.night_lights__pool.size = Vector2(2, 2)
		var material = ShaderMaterial.new()
		material.shader = preload("res://scripts/environment/light_pool.shader")
		St.night_lights__pool.material = material
	return St.night_lights__pool


static func pool_material():
	return pool_mesh().material


## Headlight glow for a vehicle that faces -Z.
static func headlights(length: float):
	var node = MeshInstance.new()
	node.mesh = pool_mesh()
	node.scale = Vector3(1.3, 1.0, 2.1)
	node.translation = Vector3(0, 0.1, -length * 0.5 - 1.5)
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	return node


func rebuild(objects):
	var places: Array = []
	for object in objects.objects.values():
		var item: Dictionary = objects.catalog.items[object.state["item"]]
		if item.has("light"):
			var light: Array = item["light"]
			places.append(object.transform * Transform(U.scale_basis(Vector3(light[2], 1, light[2])),
					Vector3(light[0], 0.13, light[1])))
	cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	mesh = U.merged(pool_mesh(), places) if not places.empty() else null
