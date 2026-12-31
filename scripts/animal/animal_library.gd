class_name AnimalLibrary
extends Reference
## Low-poly animals facing -Z. Each is a body, a head and legs that can move.

const DARK = Color("2b2523")



## {"body": Mesh, "head": Mesh, "neck": Vector3, "leg": Mesh, "hips": Array[Vector3]}
static func parts(kind: String):
	if not St.animal_library__cache.has(kind):
		match kind:
			"cow": St.animal_library__cache[kind] = _cow()
			"cat": St.animal_library__cache[kind] = _cat()
			"chicken": St.animal_library__cache[kind] = _chicken()
			"monkey": St.animal_library__cache[kind] = _monkey()
			"tapir": St.animal_library__cache[kind] = _tapir()
			"camel": St.animal_library__cache[kind] = _camel()
			"horse": St.animal_library__cache[kind] = _horse()
			_: St.animal_library__cache[kind] = _drawn(kind)
	return St.animal_library__cache[kind]


## Sapi Bali: reddish brown with white stockings and a white rump.
static func _cow():
	var coat = Color("a4623a")
	var white = Color("f3ead9")
	var body = MeshKit.new()
	body.blob(Vector3(0, 1.08, 0), Vector3(0.52, 0.5, 1.02), coat, 0.03, 2)
	body.blob(Vector3(0, 1.0, 0.82), Vector3(0.36, 0.36, 0.26), white, 0.02, 3)
	body.box(Vector3(0, 1.5, 0.05), Vector3(0.09, 0.06, 1.3), coat.darkened(0.35))
	body.beam(Vector3(0, 1.25, 0.98), Vector3(0, 0.62, 1.14), 0.07, coat.darkened(0.2))
	body.blob(Vector3(0, 0.56, 1.15), Vector3(0.08, 0.13, 0.08), DARK)
	var head = MeshKit.new()
	head.beam(Vector3(0, 0, 0.12), Vector3(0, 0.16, -0.36), 0.4, coat)
	head.frustum(Vector3(0, -0.02, -0.52), Vector2(0.34, 0.5), Vector2(0.4, 0.42), 0.42, coat, true, true)
	head.box(Vector3(0, -0.04, -0.82), Vector3(0.29, 0.24, 0.2), white)
	for side in [-1.0, 1.0]:
		head.box(Vector3(side * 0.08, 0.06, -0.93), Vector3(0.05, 0.05, 0.02), DARK)
		head.blob(Vector3(side * 0.2, 0.24, -0.62), Vector3(0.05, 0.07, 0.07), DARK)
		head.beam(Vector3(side * 0.16, 0.36, -0.42), Vector3(side * 0.34, 0.6, -0.46), 0.07, Color("e4d8bd"))
		head.blob(Vector3(side * 0.34, 0.26, -0.38), Vector3(0.17, 0.07, 0.09), coat.lightened(0.1))
	var leg = MeshKit.new()
	leg.box(Vector3(0, -0.36, 0), Vector3(0.22, 0.4, 0.24), coat)
	leg.box(Vector3(0, -0.68, 0), Vector3(0.17, 0.34, 0.18), white)
	leg.box(Vector3(0, -0.74, 0), Vector3(0.2, 0.08, 0.21), DARK)
	return _pack(body, head, Vector3(0, 1.26, -0.86), leg,
			[Vector3(-0.3, 0.74, -0.62), Vector3(0.3, 0.74, -0.62), Vector3(-0.3, 0.74, 0.62), Vector3(0.3, 0.74, 0.62)])


static func _cat():
	var coat = Color("e59a4a")
	var white = Color("fbf3e6")
	var body = MeshKit.new()
	body.blob(Vector3(0, 0.33, 0), Vector3(0.16, 0.16, 0.34), coat, 0.02, 2)
	body.blob(Vector3(0, 0.27, -0.12), Vector3(0.13, 0.11, 0.2), white)
	for i in 3:
		body.box(Vector3(0, 0.45, -0.08 + i * 0.14), Vector3(0.2, 0.04, 0.05), coat.darkened(0.25))
	body.beam(Vector3(0, 0.38, 0.3), Vector3(0.04, 0.6, 0.46), 0.07, coat)
	body.beam(Vector3(0.04, 0.6, 0.46), Vector3(0.0, 0.78, 0.4), 0.06, coat.darkened(0.25))
	var head = MeshKit.new()
	head.blob(Vector3(0, 0.05, -0.1), Vector3(0.18, 0.16, 0.16), coat)
	head.blob(Vector3(0, 0.0, -0.22), Vector3(0.08, 0.06, 0.06), white)
	head.box(Vector3(0, 0.02, -0.285), Vector3(0.035, 0.025, 0.02), Color("d9707a"))
	for side in [-1.0, 1.0]:
		head.frustum(Vector3(side * 0.1, 0.15, -0.08), Vector2(0.11, 0.06), Vector2(0.01, 0.01), 0.14, coat.darkened(0.1))
		head.blob(Vector3(side * 0.07, 0.08, -0.235), Vector3(0.028, 0.038, 0.03), DARK)
	var leg = MeshKit.new()
	leg.box(Vector3(0, -0.24, 0), Vector3(0.07, 0.26, 0.08), coat)
	leg.box(Vector3(0, -0.25, -0.01), Vector3(0.08, 0.06, 0.1), white)
	return _pack(body, head, Vector3(0, 0.44, -0.3), leg,
			[Vector3(-0.09, 0.25, -0.2), Vector3(0.09, 0.25, -0.2), Vector3(-0.09, 0.25, 0.2), Vector3(0.09, 0.25, 0.2)])


## A village rooster.
static func _chicken():
	var coat = Color("b8502c")
	var gold = Color("e2a23c")
	var body = MeshKit.new()
	body.blob(Vector3(0, 0.36, 0), Vector3(0.17, 0.17, 0.24), coat, 0.03, 4)
	body.blob(Vector3(0, 0.44, -0.14), Vector3(0.12, 0.15, 0.12), gold, 0.03, 5)
	for i in 5:
		var spread = (i - 2) * 0.055
		body.beam(Vector3(spread * 0.4, 0.42, 0.18), Vector3(spread, 0.68 - abs(spread), 0.36), 0.06, Color("1f4a42"))
		body.beam(Vector3(spread, 0.68 - abs(spread), 0.36), Vector3(spread * 1.4, 0.52, 0.5), 0.05, Color("2a6155"))
	for side in [-1.0, 1.0]:
		body.blob(Vector3(side * 0.16, 0.37, 0.03), Vector3(0.05, 0.11, 0.17), coat.darkened(0.25))
	var head = MeshKit.new()
	head.blob(Vector3(0, 0.05, -0.02), Vector3(0.09, 0.12, 0.09), gold)
	head.frustum(Vector3(0, 0.05, -0.13), Vector2(0.06, 0.1), Vector2(0.03, 0.06), 0.05, Color("f3c445"), true, true)
	for i in 3:
		head.box(Vector3(0, 0.14, -0.07 + i * 0.05), Vector3(0.03, 0.09 - i * 0.015, 0.05), Color("d62f2a"))
	head.box(Vector3(0, -0.04, -0.12), Vector3(0.04, 0.08, 0.03), Color("d62f2a"))
	for side in [-1.0, 1.0]:
		head.blob(Vector3(side * 0.075, 0.09, -0.06), Vector3(0.02, 0.025, 0.025), DARK)
	var leg = MeshKit.new()
	leg.box(Vector3(0, -0.22, 0), Vector3(0.03, 0.22, 0.03), gold)
	leg.box(Vector3(0, -0.22, -0.04), Vector3(0.1, 0.02, 0.12), gold)
	return _pack(body, head, Vector3(0, 0.55, -0.2), leg, [Vector3(-0.07, 0.22, 0), Vector3(0.07, 0.22, 0)])


## Kera: the long-tailed macaque.
static func _monkey():
	var coat = Color("8f7b63")
	var skin = Color("dba98a")
	var body = MeshKit.new()
	body.blob(Vector3(0, 0.44, 0.02), Vector3(0.18, 0.19, 0.32), coat, 0.03, 2)
	body.blob(Vector3(0, 0.38, -0.06), Vector3(0.13, 0.13, 0.22), coat.lightened(0.25))
	var tail: Array = [Vector3(0, 0.5, 0.3), Vector3(0, 0.72, 0.5), Vector3(0, 0.98, 0.56), Vector3(0.05, 1.16, 0.44), Vector3(0.08, 1.12, 0.3)]
	for i in tail.size() - 1:
		body.beam(tail[i], tail[i + 1], 0.07 - i * 0.008, coat.darkened(0.12))
	var head = MeshKit.new()
	head.blob(Vector3(0, 0.07, -0.06), Vector3(0.18, 0.18, 0.16), coat)
	head.blob(Vector3(0, 0.05, -0.15), Vector3(0.13, 0.13, 0.08), skin)
	head.blob(Vector3(0, 0.0, -0.21), Vector3(0.075, 0.055, 0.05), skin.lightened(0.12))
	head.frustum(Vector3(0, 0.2, -0.05), Vector2(0.14, 0.16), Vector2(0.02, 0.03), 0.12, coat.darkened(0.2))
	for side in [-1.0, 1.0]:
		head.blob(Vector3(side * 0.18, 0.08, -0.04), Vector3(0.04, 0.07, 0.055), skin)
		head.blob(Vector3(side * 0.055, 0.09, -0.215), Vector3(0.026, 0.034, 0.024), DARK)
	var leg = MeshKit.new()
	leg.box(Vector3(0, -0.36, 0), Vector3(0.08, 0.38, 0.09), coat)
	leg.box(Vector3(0, -0.37, -0.02), Vector3(0.09, 0.05, 0.15), skin.darkened(0.2))
	return _pack(body, head, Vector3(0, 0.58, -0.28), leg,
			[Vector3(-0.1, 0.37, -0.19), Vector3(0.1, 0.37, -0.19), Vector3(-0.1, 0.37, 0.2), Vector3(0.1, 0.37, 0.2)])


## Tapir (cipan): black in front and behind, with a white saddle.
static func _tapir():
	var black = Color("35343a")
	var white = Color("eeebe2")
	var body = MeshKit.new()
	body.blob(Vector3(0, 0.78, 0.22), Vector3(0.43, 0.42, 0.68), white, 0.02, 3)
	body.blob(Vector3(0, 0.76, -0.38), Vector3(0.38, 0.38, 0.42), black, 0.02, 4)
	body.blob(Vector3(0, 0.55, 0.3), Vector3(0.36, 0.24, 0.6), black)
	body.box(Vector3(0, 0.78, 0.86), Vector3(0.08, 0.12, 0.08), black)
	var head = MeshKit.new()
	head.beam(Vector3(0, -0.04, 0.16), Vector3(0, 0.04, -0.2), 0.42, black)
	head.blob(Vector3(0, 0.04, -0.32), Vector3(0.22, 0.24, 0.32), black)
	head.beam(Vector3(0, 0.0, -0.5), Vector3(0, -0.2, -0.74), 0.17, black.lightened(0.08))
	for side in [-1.0, 1.0]:
		head.blob(Vector3(side * 0.18, 0.26, -0.18), Vector3(0.07, 0.11, 0.05), black)
		head.blob(Vector3(side * 0.185, 0.35, -0.18), Vector3(0.045, 0.03, 0.04), white)
		head.blob(Vector3(side * 0.185, 0.1, -0.46), Vector3(0.035, 0.045, 0.045), white)
		head.blob(Vector3(side * 0.205, 0.1, -0.47), Vector3(0.025, 0.032, 0.032), DARK)
	var leg = MeshKit.new()
	leg.box(Vector3(0, -0.5, 0), Vector3(0.18, 0.52, 0.2), black)
	leg.box(Vector3(0, -0.52, -0.02), Vector3(0.2, 0.08, 0.24), black.lightened(0.15))
	return _pack(body, head, Vector3(0, 0.9, -0.66), leg,
			[Vector3(-0.23, 0.52, -0.46), Vector3(0.23, 0.52, -0.46), Vector3(-0.23, 0.52, 0.5), Vector3(0.23, 0.52, 0.5)])


## Dromedary with a woven saddle cloth.
static func _camel():
	var coat = Color("c79a62")
	var cream = coat.lightened(0.18)
	var body = MeshKit.new()
	body.blob(Vector3(0, 1.72, 0), Vector3(0.52, 0.52, 1.05), coat, 0.03, 2)
	body.blob(Vector3(0, 2.24, 0.08), Vector3(0.36, 0.48, 0.5), coat.darkened(0.07), 0.05, 3)
	body.blob(Vector3(0, 1.5, 0), Vector3(0.44, 0.36, 0.85), cream)
	body.box(Vector3(0, 2.02, -0.42), Vector3(0.94, 0.06, 0.34), Color("a33327"))
	body.box(Vector3(0, 2.02, 0.62), Vector3(0.94, 0.06, 0.3), Color("a33327"))
	for side in [-1.0, 1.0]:
		body.box(Vector3(side * 0.5, 1.42, 0.08), Vector3(0.07, 0.66, 1.2), Color("a33327"))
		for i in 4:
			body.box(Vector3(side * 0.54, 1.5 + (i % 2) * 0.26, -0.36 + i * 0.3), Vector3(0.05, 0.2, 0.16), Color("d9a441") if i % 2 else Color("f3ead8"))
		for i in 5:
			body.box(Vector3(side * 0.52, 1.28, -0.4 + i * 0.24), Vector3(0.05, 0.14, 0.05), Color("f3ead8"))
	body.beam(Vector3(0, 1.85, 1.0), Vector3(0, 1.2, 1.16), 0.07, coat.darkened(0.15))
	body.blob(Vector3(0, 1.14, 1.17), Vector3(0.07, 0.13, 0.07), coat.darkened(0.45))
	var head = MeshKit.new()
	head.beam(Vector3(0, -0.12, 0.22), Vector3(0, -0.06, -0.42), 0.42, coat)
	head.beam(Vector3(0, -0.12, -0.34), Vector3(0, 0.98, -0.66), 0.32, coat)
	head.blob(Vector3(0, 1.08, -0.78), Vector3(0.22, 0.23, 0.32), coat, 0.02, 4)
	head.blob(Vector3(0, 0.98, -1.1), Vector3(0.17, 0.15, 0.22), cream)
	for side in [-1.0, 1.0]:
		head.blob(Vector3(side * 0.19, 1.16, -0.9), Vector3(0.05, 0.07, 0.07), DARK)
		head.box(Vector3(side * 0.07, 1.02, -1.31), Vector3(0.05, 0.03, 0.02), DARK)
		head.blob(Vector3(side * 0.18, 1.3, -0.6), Vector3(0.06, 0.1, 0.05), coat.darkened(0.12))
	head.box(Vector3(0, 0.88, -1.06), Vector3(0.37, 0.05, 0.05), Color("a33327"))
	head.beam(Vector3(0, 0.0, -0.4), Vector3(0, 0.02, -0.62), 0.12, Color("d9a441"))
	var leg = MeshKit.new()
	leg.frustum(Vector3(0, -0.75, 0), Vector2(0.17, 0.18), Vector2(0.27, 0.32), 0.75, coat, true, true)
	leg.blob(Vector3(0, -0.76, 0), Vector3(0.12, 0.11, 0.12), coat.darkened(0.12))
	leg.box(Vector3(0, -1.36, 0), Vector3(0.14, 0.6, 0.15), cream)
	leg.box(Vector3(0, -1.44, -0.03), Vector3(0.25, 0.1, 0.3), coat.darkened(0.3))
	return _pack(body, head, Vector3(0, 1.78, -0.86), leg,
			[Vector3(-0.27, 1.44, -0.62), Vector3(0.27, 1.44, -0.62), Vector3(-0.27, 1.44, 0.64), Vector3(0.27, 1.44, 0.64)])


## Arabian horse: dished face, arched neck and a high tail.
static func _horse():
	var coat = Color("8d5330")
	var mane = Color("33241d")
	var white = Color("f3ead9")
	var body = MeshKit.new()
	body.blob(Vector3(0, 1.28, 0), Vector3(0.4, 0.43, 0.94), coat, 0.02, 2)
	body.blob(Vector3(0, 1.32, 0.58), Vector3(0.4, 0.42, 0.42), coat, 0.02, 3)
	body.beam(Vector3(0, 1.6, 0.88), Vector3(0, 1.72, 1.16), 0.15, mane)
	body.beam(Vector3(0, 1.72, 1.14), Vector3(0, 0.82, 1.42), 0.17, mane)
	var head = MeshKit.new()
	head.beam(Vector3(0, -0.12, 0.18), Vector3(0, 0.68, -0.34), 0.36, coat)
	head.beam(Vector3(0, 0.12, 0.26), Vector3(0, 0.92, -0.2), 0.12, mane)
	head.blob(Vector3(0, 0.74, -0.44), Vector3(0.18, 0.21, 0.26), coat, 0.02, 5)
	head.beam(Vector3(0, 0.72, -0.52), Vector3(0, 0.46, -0.9), 0.22, coat)
	head.box(Vector3(0, 0.6, -0.76), Vector3(0.09, 0.09, 0.12), white)
	head.blob(Vector3(0, 0.44, -0.94), Vector3(0.12, 0.11, 0.11), coat.darkened(0.35))
	for side in [-1.0, 1.0]:
		head.blob(Vector3(side * 0.16, 0.8, -0.56), Vector3(0.045, 0.06, 0.06), DARK)
		head.frustum(Vector3(side * 0.09, 0.9, -0.36), Vector2(0.09, 0.06), Vector2(0.01, 0.02), 0.19, coat)
	head.beam(Vector3(0, 0.95, -0.42), Vector3(0, 0.76, -0.68), 0.09, mane)
	var leg = MeshKit.new()
	leg.frustum(Vector3(0, -0.5, 0), Vector2(0.13, 0.14), Vector2(0.24, 0.3), 0.5, coat, true, true)
	leg.box(Vector3(0, -0.88, 0), Vector3(0.11, 0.4, 0.12), coat.darkened(0.1))
	leg.box(Vector3(0, -0.92, 0), Vector3(0.13, 0.14, 0.14), white)
	leg.frustum(Vector3(0, -1.0, 0), Vector2(0.19, 0.2), Vector2(0.14, 0.15), 0.1, DARK, true, true)
	return _pack(body, head, Vector3(0, 1.42, -0.78), leg,
			[Vector3(-0.21, 1.0, -0.6), Vector3(0.21, 1.0, -0.6), Vector3(-0.21, 1.0, 0.62), Vector3(0.21, 1.0, 0.62)])


## One of the animals of data/models/animals.json. The neck and the hips are
## kept with the baked body.
static func _drawn(kind: String):
	var key = "animal " + kind
	var kept = Baked.fetch(key + " body")
	if kept != null:
		var out = {"body": kept, "head": Baked.fetch(key + " head"), "leg": Baked.fetch(key + " leg"), "neck": kept.get_meta("neck"), "hips": kept.get_meta("hips")}
		for part in ["body", "head", "leg"]:
			out[part].surface_set_material(0, MeshKit.shared_material())
		return out
	var data = DrawnModels.parts(key)
	if data == null:
		push_error("Unknown animal: " + kind)
		return _chicken()
	var kits = {}
	for part in ["body", "head", "leg"]:
		kits[part] = MeshKit.new()
		DrawnModels.draw(kits[part], data[part], Color.white)
	var hips = []
	for hip in data["hips"]:
		hips.append(JsonData.to_vec3(hip))
	var pack = _pack(kits["body"], kits["head"], JsonData.to_vec3(data["neck"]), kits["leg"], hips)
	if St.baking:
		pack["body"].set_meta("neck", pack["neck"])
		pack["body"].set_meta("hips", hips)
		for part in ["body", "head", "leg"]:
			pack[part].surface_set_material(0, null)
			Baked.keep(key + " " + part, pack[part])
			pack[part].surface_set_material(0, MeshKit.shared_material())
	return pack


static func _pack(body, head, neck: Vector3, leg, hips: Array):
	return {"body": body.commit(), "head": head.commit(), "neck": neck, "leg": leg.commit(), "hips": hips}
