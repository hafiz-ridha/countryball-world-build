class_name Baked
extends Reference
## Results of slow building code, kept as files in assets/baked. They are made
## by tests/bake.tscn; run that again after changing a model or a terrain.

const FOLDER = "res://assets/baked/"


## The kept resource, or null when it has to be built.
static func fetch(key: String):
	if St.baking:
		return null
	var path = FOLDER + key.md5_text() + ".res"
	return load(path) if ResourceLoader.exists(path) else null


static func keep(key: String, resource):
	if St.baking:
		ResourceSaver.save(FOLDER + key.md5_text() + ".res", resource, ResourceSaver.FLAG_COMPRESS)
