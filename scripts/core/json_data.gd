class_name JsonData
extends Reference
## Reads the JSON content files in res://data.


static func load_dict(path: String):
	var file = File.new()
	if file.open(path, File.READ) == OK:
		var parsed = JSON.parse(file.get_as_text())
		file.close()
		if parsed.error == OK and typeof(parsed.result) == TYPE_DICTIONARY:
			return parsed.result
	push_error("Invalid or missing data file: %s" % path)
	return {}


static func to_vec3(value, fallback = Vector3.ZERO):
	if typeof(value) == TYPE_ARRAY and (value).size() == 3:
		var a: Array = value
		for n in a:
			if not (typeof(n) == TYPE_REAL or typeof(n) == TYPE_INT):
				return fallback
		var v = Vector3(a[0], a[1], a[2])
		return v if U.fin(v) else fallback
	return fallback


static func from_vec3(v: Vector3):
	return [stepify(v.x, 0.001), stepify(v.y, 0.001), stepify(v.z, 0.001)]
