class_name TownProps
extends Reference
## Small things for streets, parks and squares. Fronts face +Z.

const T = preload("res://scripts/architecture/town_kit.gd")


static func build(model_id: String, k, tint: Color):
	match model_id:
		"trash_bins":
			for i in 3:
				var paint = [T.GREEN, T.GOLD, T.BLUE][i]
				k.box(Vector3(-0.55 + i * 0.55, 0, 0), Vector3(0.46, 0.9, 0.46), paint, true)
				k.frustum(Vector3(-0.55 + i * 0.55, 0.9, 0), Vector2(0.52, 0.52), Vector2(0.3, 0.3), 0.16, paint.darkened(0.25), true)
				T._disc(k, Vector3(-0.55 + i * 0.55, 0.62, 0.25), 0.13, T.WHITE)
		"mailbox":
			k.cylinder(Vector3.ZERO, 0.34, 0.34, 1.25, 10, tint)
			k.cylinder(Vector3(0, 1.25, 0), 0.4, 0.14, 0.26, 10, tint.darkened(0.15))
			k.box(Vector3(0, 0.95, 0.33), Vector3(0.36, 0.08, 0.06), T.DARK)
			T.picture(k, "mail", Vector3(0, 0.62, 0.36), 0.17, T.WHITE)
			_solid(k, 0.34, 1.3)
		"hydrant":
			k.cylinder(Vector3.ZERO, 0.26, 0.26, 0.12, 8, tint.darkened(0.2))
			k.cylinder(Vector3(0, 0.12, 0), 0.18, 0.18, 0.5, 8, tint)
			k.blob(Vector3(0, 0.68, 0), Vector3(0.22, 0.2, 0.22), tint.lightened(0.1))
			for side in [-1.0, 1.0]:
				k.box(Vector3(side * 0.24, 0.34, 0), Vector3(0.14, 0.18, 0.18), T.STONE)
			_solid(k, 0.24, 0.8)
		"bollards":
			for i in 3:
				k.cylinder(Vector3(-0.8 + i * 0.8, 0, 0), 0.12, 0.1, 0.72, 8, tint)
				k.blob(Vector3(-0.8 + i * 0.8, 0.76, 0), Vector3(0.12, 0.1, 0.12), T.WHITE)
				if i:
					k.beam(Vector3(-1.6 + i * 0.8, 0.6, 0), Vector3(-0.8 + i * 0.8, 0.6, 0), 0.04, T.DARK)
			k.solids.append(AABB(Vector3(-0.92, 0, -0.12), Vector3(1.84, 0.75, 0.24)))
		"traffic_cone":
			k.box(Vector3.ZERO, Vector3(0.56, 0.06, 0.56), T.DARK)
			k.cylinder(Vector3(0, 0.06, 0), 0.22, 0.14, 0.26, 10, tint)
			k.cylinder(Vector3(0, 0.32, 0), 0.14, 0.1, 0.16, 10, T.WHITE)
			k.cylinder(Vector3(0, 0.48, 0), 0.1, 0.04, 0.22, 10, tint)
		"signpost":
			k.box(Vector3.ZERO, Vector3(0.14, 2.6, 0.14), T.WOOD, true)
			for i in 3:
				var side = 1.0 if i % 2 else -1.0
				var y = 2.3 - i * 0.42
				k.box(Vector3(side * 0.42, y - 0.15, 0), Vector3(0.95, 0.3, 0.08), [tint, T.GOLD, T.GREEN][i])
				T._flat(k, Vector3(side * 0.9, y, 0.04), [[0, -0.15], [side * 0.22, 0], [0, 0.15]], 1.0, [tint, T.GOLD, T.GREEN][i])
		"billboard":
			for x in [-1.3, 1.3]:
				k.box(Vector3(x, 0, 0), Vector3(0.18, 3.6, 0.18), T.DARK, true)
			k.box(Vector3(0, 1.8, 0), Vector3(3.6, 1.9, 0.18), T.WHITE)
			k.box(Vector3(0, 1.9, 0.08), Vector3(3.4, 1.7, 0.06), tint)
			T._disc(k, Vector3(-0.9, 2.75, 0.13), 0.55, T.GOLD)
			for i in 3:
				k.box(Vector3(0.7, 2.2 + i * 0.36, 0.13), Vector3(1.4 - i * 0.2, 0.18, 0.02), T.WHITE)
		"post_clock":
			k.cylinder(Vector3.ZERO, 0.24, 0.18, 0.4, 8, tint)
			k.cylinder(Vector3(0, 0.4, 0), 0.08, 0.07, 2.4, 8, tint)
			k.box(Vector3(0, 2.8, 0), Vector3(0.86, 0.86, 0.24), tint)
			for z in [0.13, -0.13]:
				k.cylinder(Vector3(0, 0, 0), 0.01, 0.01, 0.01, 3, tint)
			T._disc(k, Vector3(0, 3.23, 0.14), 0.36, MeshKit.lamp(Color("fff6dc")))
			k.box(Vector3(0, 3.22, 0.16), Vector3(0.05, 0.26, 0.02), T.DARK)
			k.box(Vector3(0.09, 3.2, 0.16), Vector3(0.2, 0.05, 0.02), T.DARK)
			_solid(k, 0.2, 3.0)
		"phone_booth":
			for x in [-0.5, 0.5]:
				for z in [-0.5, 0.5]:
					k.box(Vector3(x, 0, z), Vector3(0.1, 2.3, 0.1), tint)
			k.box(Vector3.ZERO, Vector3(1.1, 0.12, 1.1), tint)
			k.box(Vector3(0, 2.3, 0), Vector3(1.2, 0.3, 1.2), tint)
			k.box(Vector3(0, 0.12, -0.5), Vector3(0.9, 2.18, 0.04), MeshKit.window(Color("bfe3e6")))
			k.box(Vector3(0, 0.95, -0.38), Vector3(0.4, 0.6, 0.2), T.DARK)
			k.solids.append(AABB(Vector3(-0.55, 0, -0.55), Vector3(1.1, 2.4, 0.3)))
		"vending":
			k.box(Vector3.ZERO, Vector3(1.0, 1.95, 0.8), tint, true)
			k.box(Vector3(-0.12, 0.7, 0.4), Vector3(0.62, 1.1, 0.04), MeshKit.window(Color("dff2f2")))
			for i in 3:
				for j in 3:
					k.box(Vector3(-0.32 + i * 0.2, 0.78 + j * 0.34, 0.43), Vector3(0.12, 0.22, 0.02), [T.RED, T.GOLD, T.GREEN, T.BLUE][(i + j * 2) % 4])
			k.box(Vector3(0.36, 1.1, 0.41), Vector3(0.16, 0.36, 0.03), T.DARK)
			k.box(Vector3(-0.12, 0.25, 0.41), Vector3(0.6, 0.26, 0.03), T.DARK)
		"twin_lamp":
			k.cylinder(Vector3.ZERO, 0.22, 0.14, 0.4, 8, tint)
			k.cylinder(Vector3(0, 0.4, 0), 0.08, 0.06, 3.4, 8, tint)
			for side in [-1.0, 1.0]:
				k.beam(Vector3(0, 3.6, 0), Vector3(side * 0.7, 3.8, 0), 0.08, tint)
				k.frustum(Vector3(side * 0.7, 3.35, 0), Vector2(0.18, 0.18), Vector2(0.36, 0.36), 0.42, MeshKit.lamp(Color("ffedb0")))
				k.frustum(Vector3(side * 0.7, 3.77, 0), Vector2(0.46, 0.46), Vector2(0.08, 0.08), 0.2, tint)
			_solid(k, 0.16, 3.0)
		"solar_lamp":
			k.cylinder(Vector3.ZERO, 0.1, 0.07, 3.6, 8, T.WHITE)
			k.beam(Vector3(0, 3.5, 0), Vector3(0, 3.7, 0.9), 0.09, T.WHITE)
			k.box(Vector3(0, 3.6, 0.95), Vector3(0.3, 0.1, 0.6), MeshKit.lamp(Color("f1f7ff")))
			k.face([Vector3(-0.5, 3.75, 0.3), Vector3(0.5, 3.75, 0.3), Vector3(0.5, 4.15, -0.5), Vector3(-0.5, 4.15, -0.5)], Vector3(0, 0, 0), Color("27406b"))
			k.face([Vector3(-0.5, 3.75, 0.3), Vector3(0.5, 3.75, 0.3), Vector3(0.5, 4.15, -0.5), Vector3(-0.5, 4.15, -0.5)], Vector3(0, 9, 0), T.STONE)
			_solid(k, 0.12, 3.0)
		"planter":
			k.box(Vector3.ZERO, Vector3(1.7, 0.5, 0.7), tint, true)
			for i in 5:
				k.blob(Vector3(-0.64 + i * 0.32, 0.62, 0.06 * (i % 2)), Vector3(0.22, 0.26, 0.24), MeshKit.foliage(Color("4f9a4c")), 0.1, i + 2)
				k.blob(Vector3(-0.64 + i * 0.32, 0.9, 0.06), Vector3(0.11, 0.11, 0.11), [T.RED, T.GOLD, Color("e36a8a")][i % 3])
		"hedge":
			k.box(Vector3.ZERO, Vector3(2.0, 0.85, 0.6), MeshKit.foliage(tint), true)
			for i in 4:
				k.blob(Vector3(-0.75 + i * 0.5, 0.86, 0), Vector3(0.3, 0.14, 0.3), MeshKit.foliage(tint.lightened(0.08)), 0.1, i)
		"topiary":
			k.box(Vector3.ZERO, Vector3(0.7, 0.45, 0.7), T.STONE, true)
			k.cylinder(Vector3(0, 0.45, 0), 0.07, 0.07, 0.5, 6, T.WOOD)
			k.blob(Vector3(0, 1.15, 0), Vector3(0.52, 0.42, 0.52), MeshKit.foliage(tint), 0.06, 3)
			k.blob(Vector3(0, 1.75, 0), Vector3(0.38, 0.32, 0.38), MeshKit.foliage(tint), 0.06, 4)
			k.blob(Vector3(0, 2.18, 0), Vector3(0.22, 0.2, 0.22), MeshKit.foliage(tint), 0.06, 5)
		"picnic_table":
			k.box(Vector3(0, 0.7, 0), Vector3(1.9, 0.08, 0.8), T.WOOD.lightened(0.1), true)
			for z in [-0.75, 0.75]:
				k.box(Vector3(0, 0.38, z), Vector3(1.9, 0.07, 0.34), T.WOOD)
			for x in [-0.7, 0.7]:
				k.beam(Vector3(x, 0, -0.8), Vector3(x, 0.72, 0.1), 0.09, T.WOOD.darkened(0.2))
				k.beam(Vector3(x, 0, 0.8), Vector3(x, 0.72, -0.1), 0.09, T.WOOD.darkened(0.2))
			k.box(Vector3(0, 0.78, 0), Vector3(0.9, 0.015, 0.82), tint)
			k.cylinder(Vector3(0.2, 0.79, 0.1), 0.16, 0.2, 0.07, 9, T.WHITE)
		"parasol_table":
			T.table(k, 0, 0, tint)
			k.solids.append(AABB(Vector3(-0.4, 0, -0.4), Vector3(0.8, 0.75, 0.8)))
		"swing":
			build("swing_frame", k, tint)
			k.xf = Transform(Basis(), Vector3(0, 2.4, 0))
			build("swing_seat", k, tint)
			k.xf = Transform.IDENTITY
		"swing_seat":
			for x in [-0.35, 0.35]:
				k.beam(Vector3(x, 0, 0), Vector3(x, -1.8, 0), 0.04, T.DARK)
			k.box(Vector3(0, -1.85, 0), Vector3(0.85, 0.08, 0.4), T.GOLD)
		"swing_frame":
			for x in [-1.1, 1.1]:
				k.beam(Vector3(x, 0, -0.6), Vector3(x, 2.4, 0), 0.12, tint)
				k.beam(Vector3(x, 0, 0.6), Vector3(x, 2.4, 0), 0.12, tint)
			k.beam(Vector3(-1.1, 2.4, 0), Vector3(1.1, 2.4, 0), 0.12, tint)
		"slide":
			k.box(Vector3(0, 0, -1.0), Vector3(0.9, 1.7, 0.5), T.BLUE, true)
			for i in 4:
				k.box(Vector3(0, 0.3 + i * 0.36, -1.32), Vector3(0.7, 0.08, 0.16), T.WHITE)
			k.beam(Vector3(0, 1.75, -0.8), Vector3(0, 0.2, 1.2), 0.62, tint)
			for x in [-0.42, 0.42]:
				k.beam(Vector3(x, 2.1, -0.8), Vector3(x, 0.45, 1.2), 0.08, T.GOLD)
		"see_saw":
			build("see_saw_base", k, tint)
			k.xf = Transform(Basis(Vector3.BACK, 0.17), Vector3(0, 0.54, 0))
			build("see_saw_board", k, tint)
			k.xf = Transform.IDENTITY
		"see_saw_base":
			k.frustum(Vector3.ZERO, Vector2(0.5, 0.7), Vector2(0.1, 0.4), 0.5, T.BLUE)
		"see_saw_board":
			k.beam(Vector3(-1.4, 0, 0), Vector3(1.4, 0, 0), 0.24, tint)
			for side in [-1.0, 1.0]:
				k.box(Vector3(side * 0.8, 0.1, 0), Vector3(0.08, 0.3, 0.5), T.DARK)
		"globe_statue":
			k.box(Vector3.ZERO, Vector3(1.4, 0.3, 1.4), T.STONE, true)
			k.box(Vector3(0, 0.3, 0), Vector3(0.9, 0.8, 0.9), T.STONE.lightened(0.15), true)
			k.blob(Vector3(0, 1.85, 0), Vector3(0.75, 0.75, 0.75), tint)
			for i in 12:
				var a = TAU * i / 12.0
				var b = TAU * (i + 1) / 12.0
				k.beam(Vector3(cos(a) * 0.9, 1.85 + sin(a) * 0.9, 0), Vector3(cos(b) * 0.9, 1.85 + sin(b) * 0.9, 0), 0.07, T.GOLD)
		"bike_rack":
			for i in 3:
				var x = -0.7 + i * 0.7
				for z in [-0.38, 0.38]:
					for j in 8:
						var a = TAU * j / 8.0
						var b = TAU * (j + 1) / 8.0
						k.beam(Vector3(x, 0.32 + sin(a) * 0.3, z + cos(a) * 0.3), Vector3(x, 0.32 + sin(b) * 0.3, z + cos(b) * 0.3), 0.05, T.DARK)
				var paint = [tint, T.BLUE, T.GOLD][i]
				k.beam(Vector3(x, 0.32, -0.38), Vector3(x, 0.72, -0.1), 0.06, paint)
				k.beam(Vector3(x, 0.72, -0.1), Vector3(x, 0.7, 0.3), 0.06, paint)
				k.beam(Vector3(x, 0.32, 0.38), Vector3(x, 0.85, 0.28), 0.06, paint)
				k.box(Vector3(x, 0.8, -0.16), Vector3(0.12, 0.06, 0.26), T.DARK)
				k.box(Vector3(x, 0.84, 0.28), Vector3(0.4, 0.05, 0.05), T.DARK)
			k.beam(Vector3(-1.0, 0.5, -0.75), Vector3(1.0, 0.5, -0.75), 0.07, T.STONE)
			k.solids.append(AABB(Vector3(-0.95, 0, -0.75), Vector3(1.9, 0.85, 1.45)))
		"food_cart":
			k.box(Vector3(0, 0.45, 0), Vector3(1.7, 0.75, 0.9), tint, true)
			k.box(Vector3(0, 1.2, 0), Vector3(1.8, 0.07, 1.0), T.WOOD)
			for x in [-0.8, 0.8]:
				k.box(Vector3(x, 1.2, -0.4), Vector3(0.07, 1.1, 0.07), T.WOOD)
				k.box(Vector3(x, 1.2, 0.4), Vector3(0.07, 1.1, 0.07), T.WOOD)
			k.roof_tier(Vector3(0, 2.3, 0), Vector2(2.1, 1.4), Vector2(1.2, 0.1), 0.45, T.WHITE, 3)
			for z in [-0.5, 0.5]:
				k.xf = Transform(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0.45, 0.36, z))
				k.cylinder(Vector3(0, -0.04, 0), 0.36, 0.36, 0.08, 12, T.DARK)
				k.xf = Transform.IDENTITY
			k.cylinder(Vector3(-0.4, 1.27, 0), 0.26, 0.3, 0.22, 10, T.STONE)
			for i in 3:
				k.blob(Vector3(0.1 + i * 0.28, 1.36, 0.1), Vector3(0.12, 0.1, 0.12), [T.GOLD, T.RED, T.GREEN][i])
		"white_fence":
			for i in 5:
				k.box(Vector3(-0.8 + i * 0.4, 0, 0), Vector3(0.2, 0.8, 0.06), tint)
				k.frustum(Vector3(-0.8 + i * 0.4, 0.8, 0), Vector2(0.2, 0.06), Vector2(0.02, 0.06), 0.14, tint)
			for y in [0.22, 0.56]:
				k.box(Vector3(0, y, -0.05), Vector3(2.0, 0.09, 0.05), tint.darkened(0.08))
			k.solids.append(AABB(Vector3(-1, 0, -0.06), Vector3(2, 0.85, 0.12)))
		"flower_arch":
			for side in [-1.0, 1.0]:
				k.box(Vector3(side * 1.0, 0, 0), Vector3(0.16, 2.2, 0.5), T.WHITE, true)
			for i in 11:
				var a = PI * i / 10.0
				k.blob(Vector3(cos(a) * 1.0, 2.15 + sin(a) * 0.75, 0), Vector3(0.28, 0.26, 0.34), MeshKit.foliage(Color("4f9a4c")), 0.1, i)
				k.blob(Vector3(cos(a) * 1.02, 2.2 + sin(a) * 0.78, 0.26), Vector3(0.13, 0.13, 0.1), tint if i % 2 else T.WHITE)
		"map_board":
			for x in [-0.75, 0.75]:
				k.box(Vector3(x, 0, 0), Vector3(0.12, 2.0, 0.12), T.WOOD, true)
			k.box(Vector3(0, 0.8, 0), Vector3(1.6, 1.05, 0.1), T.WHITE)
			k.box(Vector3(0, 0.86, 0.04), Vector3(1.46, 0.93, 0.04), Color("bfe3c0"))
			k.box(Vector3(0.1, 0.9, 0.06), Vector3(0.1, 0.84, 0.02), T.STONE)
			k.box(Vector3(0, 1.25, 0.06), Vector3(1.4, 0.1, 0.02), T.STONE)
			T._disc(k, Vector3(-0.4, 1.55, 0.09), 0.1, T.RED)
			k.roof_tier(Vector3(0, 1.95, 0), Vector2(1.9, 0.6), Vector2(1.6, 0.05), 0.25, tint, 2)
		"power_pole":
			k.cylinder(Vector3.ZERO, 0.16, 0.11, 6.4, 7, T.WOOD.darkened(0.15))
			for y in [5.4, 6.0]:
				k.box(Vector3(0, y, 0), Vector3(1.8, 0.12, 0.12), T.WOOD)
				for x in [-0.8, -0.3, 0.3, 0.8]:
					k.cylinder(Vector3(x, y + 0.12, 0), 0.06, 0.04, 0.18, 6, T.WHITE)
			k.cylinder(Vector3(0.32, 4.4, 0), 0.24, 0.24, 0.7, 9, T.STONE)
			_solid(k, 0.16, 5.0)
		"transformer":
			k.box(Vector3.ZERO, Vector3(1.6, 0.12, 1.2), T.STONE, true)
			k.box(Vector3(0, 0.12, 0), Vector3(1.4, 1.3, 1.0), tint, true)
			for i in 5:
				k.box(Vector3(-0.5 + i * 0.25, 0.3, 0.5), Vector3(0.12, 0.8, 0.04), tint.darkened(0.25))
			T._flat(k, Vector3(0, 1.2, 0.53), [[-0.16, -0.12], [0.16, -0.12], [0, 0.16]], 1.0, T.GOLD)
		"water_tank":
			for x in [-0.45, 0.45]:
				for z in [-0.45, 0.45]:
					k.box(Vector3(x, 0, z), Vector3(0.1, 1.5, 0.1), T.STONE)
			k.box(Vector3(0, 1.5, 0), Vector3(1.2, 0.08, 1.2), T.STONE)
			k.cylinder(Vector3(0, 1.58, 0), 0.56, 0.56, 1.1, 12, tint)
			k.cylinder(Vector3(0, 2.68, 0), 0.58, 0.16, 0.22, 12, tint.darkened(0.15))
			k.solids.append(AABB(Vector3(-0.5, 0, -0.5), Vector3(1.0, 2.6, 1.0)))
		"bird_bath":
			k.cylinder(Vector3.ZERO, 0.42, 0.3, 0.16, 10, T.STONE)
			k.cylinder(Vector3(0, 0.16, 0), 0.14, 0.12, 0.6, 8, T.STONE)
			k.cylinder(Vector3(0, 0.76, 0), 0.25, 0.6, 0.18, 12, T.STONE.lightened(0.1))
			k.cylinder(Vector3(0, 0.9, 0), 0.5, 0.5, 0.05, 12, Color("58b9c9"))
			k.blob(Vector3(0.3, 1.08, 0.1), Vector3(0.12, 0.1, 0.16), tint)
			k.blob(Vector3(0.3, 1.2, 0.22), Vector3(0.07, 0.07, 0.07), tint)
			_solid(k, 0.4, 0.9)
		"flower_pots":
			for i in 3:
				var x = -0.55 + i * 0.55
				k.cylinder(Vector3(x, 0, 0.1 * (i % 2)), 0.16, 0.24, 0.36, 9, tint)
				k.blob(Vector3(x, 0.55, 0.1 * (i % 2)), Vector3(0.24, 0.24, 0.24), MeshKit.foliage(Color("4f9a4c")), 0.12, i + 1)
				for j in 3:
					k.blob(Vector3(x + 0.13 * (j - 1), 0.74, 0.1), Vector3(0.08, 0.08, 0.08), [T.RED, T.GOLD, Color("e36a8a")][(i + j) % 3])
		"balloons":
			k.box(Vector3.ZERO, Vector3(0.7, 0.5, 0.7), T.WHITE, true)
			var paints = [tint, T.GOLD, T.GREEN, T.BLUE, Color("e36a8a"), T.RED]
			for i in 6:
				var a = TAU * i / 6.0
				var top = Vector3(cos(a) * 0.55, 2.1 + 0.35 * (i % 3), sin(a) * 0.55)
				k.beam(Vector3(0, 0.5, 0), top, 0.02, T.DARK)
				k.blob(top + Vector3.UP * 0.3, Vector3(0.28, 0.34, 0.28), paints[i])
		"sand_pit":
			k.box(Vector3.ZERO, Vector3(2.4, 0.12, 2.4), Color("efd79b"))
			for side in [-1.0, 1.0]:
				k.box(Vector3(side * 1.2, 0, 0), Vector3(0.18, 0.24, 2.6), tint)
				k.box(Vector3(0, 0, side * 1.2), Vector3(2.6, 0.24, 0.18), tint)
			k.cylinder(Vector3(0.4, 0.12, -0.3), 0.36, 0.3, 0.4, 10, Color("e2c27c"))
			k.cylinder(Vector3(0.4, 0.52, -0.3), 0.18, 0.02, 0.26, 10, Color("e2c27c"))
			k.cylinder(Vector3(-0.5, 0.12, 0.4), 0.13, 0.18, 0.26, 9, T.RED)
		"barrier":
			for x in [-0.8, 0.8]:
				k.beam(Vector3(x, 0, -0.25), Vector3(x, 0.8, 0), 0.08, T.DARK)
				k.beam(Vector3(x, 0, 0.25), Vector3(x, 0.8, 0), 0.08, T.DARK)
			for i in 6:
				k.box(Vector3(-0.92 + i * 0.367, 0.62, 0), Vector3(0.367, 0.26, 0.08), tint if i % 2 else T.WHITE)
			k.solids.append(AABB(Vector3(-1, 0, -0.1), Vector3(2, 0.85, 0.2)))
		# --- Only in one country.
		"gapura":
			for side in [-1.0, 1.0]:
				for i in 5:
					var h = 1.1
					var w = 1.5 - i * 0.24
					k.box(Vector3(side * (1.05 + w * 0.5), i * h, 0), Vector3(w, h, 1.3 - i * 0.16), tint if i % 2 == 0 else tint.lightened(0.12), i < 2)
					k.box(Vector3(side * (1.05 + w * 0.5 + 0.05), i * h + h - 0.14, 0), Vector3(w + 0.16, 0.16, 1.5 - i * 0.16), T.STONE)
				k.frustum(Vector3(side * 1.25, 5.5, 0), Vector2(0.4, 0.5), Vector2(0.08, 0.08), 0.7, T.STONE)
		"penjor":
			var last = Vector3.ZERO
			for i in 8:
				var t = (i + 1) / 8.0
				var at = Vector3(0, 6.0 * sin(t * 1.9) / sin(1.55), 0) + Vector3(0, 0, 2.2 * t * t)
				at.y = 6.4 * t * (1.35 - 0.5 * t)
				k.beam(last, at, 0.12 - 0.01 * i, Color("d9c06a"))
				if i > 1:
					k.face([at + Vector3(-0.2, 0, 0), at + Vector3(0.2, 0, 0), at + Vector3(0, -0.6, 0)], at - Vector3(0, 0, 1), tint)
					k.face([at + Vector3(-0.2, 0, 0), at + Vector3(0.2, 0, 0), at + Vector3(0, -0.6, 0)], at + Vector3(0, 0, 1), tint)
				last = at
			k.beam(last, last - Vector3(0, 1.3, 0), 0.05, Color("d9c06a"))
			k.blob(last - Vector3(0, 1.4, 0), Vector3(0.26, 0.3, 0.26), T.GOLD)
			k.box(Vector3(0, 1.1, 0.2), Vector3(0.5, 0.5, 0.4), T.WOOD)
		"bedug":
			k.xf = Transform(Basis(Vector3.BACK, PI * 0.5), Vector3(0, 1.1, 0))
			k.cylinder(Vector3(0, -0.8, 0), 0.55, 0.62, 0.8, 12, tint)
			k.cylinder(Vector3.ZERO, 0.62, 0.55, 0.8, 12, tint)
			for y in [-0.84, 0.8]:
				k.cylinder(Vector3(0, y, 0), 0.56, 0.56, 0.05, 12, Color("f0dfb8"))
			k.xf = Transform.IDENTITY
			for x in [-0.6, 0.6]:
				k.beam(Vector3(x, 0, -0.55), Vector3(x, 0.7, 0.4), 0.12, T.WOOD)
				k.beam(Vector3(x, 0, 0.55), Vector3(x, 0.7, -0.4), 0.12, T.WOOD)
			k.solids.append(AABB(Vector3(-0.8, 0, -0.5), Vector3(1.6, 1.6, 1.0)))
		"gong":
			for x in [-0.8, 0.8]:
				k.box(Vector3(x, 0, 0), Vector3(0.14, 1.9, 0.14), T.RED.darkened(0.2), true)
				k.box(Vector3(x, 0, 0), Vector3(0.3, 0.12, 0.8), T.RED.darkened(0.3))
			k.beam(Vector3(-1.05, 1.95, 0), Vector3(1.05, 1.95, 0), 0.16, T.RED.darkened(0.2))
			k.xf = Transform(Basis(Vector3.RIGHT, PI * 0.5), Vector3(0, 1.05, 0))
			k.cylinder(Vector3(0, -0.08, 0), 0.62, 0.55, 0.16, 16, tint)
			k.cylinder(Vector3(0, 0.08, 0), 0.18, 0.12, 0.1, 10, tint.lightened(0.15))
			k.xf = Transform.IDENTITY
		"gasing":
			k.cylinder(Vector3.ZERO, 0.6, 0.5, 0.25, 12, T.STONE)
			k.cylinder(Vector3(0, 0.25, 0), 0.05, 0.9, 0.55, 14, tint)
			k.cylinder(Vector3(0, 0.8, 0), 0.95, 0.95, 0.24, 14, T.GOLD)
			k.cylinder(Vector3(0, 1.04, 0), 0.9, 0.3, 0.22, 14, tint.darkened(0.15))
			k.cylinder(Vector3(0, 1.26, 0), 0.13, 0.09, 0.5, 8, T.WOOD)
			_solid(k, 0.6, 1.3)
		"pelita":
			for i in 5:
				var x = -0.9 + i * 0.45
				var h = 1.0 + 0.35 * (2 - U.absi(i - 2))
				k.cylinder(Vector3(x, 0, 0), 0.05, 0.05, h, 6, Color("c9b05c"))
				k.cylinder(Vector3(x, h, 0), 0.12, 0.1, 0.2, 8, tint)
				k.blob(Vector3(x, h + 0.32, 0), Vector3(0.07, 0.14, 0.07), MeshKit.lamp(Color("ffc24a")))
			k.beam(Vector3(-0.95, 0.8, 0), Vector3(0.95, 0.8, 0), 0.05, Color("c9b05c"))
		"bunga_manggar":
			k.cylinder(Vector3.ZERO, 0.24, 0.18, 0.3, 8, T.GOLD)
			k.beam(Vector3.ZERO, Vector3(0, 2.6, 0), 0.06, T.GOLD)
			for i in 14:
				var a = TAU * i / 14.0
				var tip = Vector3(cos(a) * 0.8, 1.7 + 0.35 * (i % 3), sin(a) * 0.8)
				k.beam(Vector3(0, 2.6, 0), tip + Vector3.UP * 0.5, 0.03, T.GOLD)
				k.blob(tip + Vector3.UP * 0.45, Vector3(0.1, 0.14, 0.1), [tint, T.GOLD, T.GREEN, Color("e36a8a")][i % 4])
		"kain_batik":
			for x in [-1.0, 1.0]:
				k.box(Vector3(x, 0, 0), Vector3(0.1, 1.9, 0.1), T.WOOD, true)
			k.beam(Vector3(-1.1, 1.85, 0), Vector3(1.1, 1.85, 0), 0.08, T.WOOD)
			for i in 2:
				var x = -0.5 + i * 1.0
				k.box(Vector3(x, 0.4, 0), Vector3(0.9, 1.45, 0.05), tint if i else T.BLUE)
				for j in 3:
					for m in 2:
						T._disc(k, Vector3(x - 0.2 + m * 0.4, 0.7 + j * 0.42, 0.04), 0.13, T.GOLD, 5)
						T._disc(k, Vector3(x - 0.2 + m * 0.4, 0.7 + j * 0.42, 0.05), 0.06, T.WHITE, 6)
		"unta":
			# A stone camel, resting.
			var sand = tint
			k.box(Vector3.ZERO, Vector3(2.4, 0.3, 1.2), T.STONE, true)
			k.blob(Vector3(0, 0.8, 0), Vector3(0.95, 0.5, 0.45), sand)
			k.blob(Vector3(-0.05, 1.3, 0), Vector3(0.4, 0.42, 0.32), sand.lightened(0.05))
			k.beam(Vector3(0.75, 0.8, 0), Vector3(1.15, 1.6, 0), 0.26, sand)
			k.blob(Vector3(1.28, 1.72, 0), Vector3(0.32, 0.18, 0.17), sand.lightened(0.05))
			for z in [-0.32, 0.32]:
				k.box(Vector3(0.5, 0.3, z), Vector3(0.7, 0.2, 0.2), sand.darkened(0.08))
				k.box(Vector3(-0.55, 0.3, z), Vector3(0.6, 0.2, 0.2), sand.darkened(0.08))
			k.box(Vector3(-0.05, 1.0, 0), Vector3(0.7, 0.14, 0.95), T.RED)
			k.solids.append(AABB(Vector3(-1, 0, -0.45), Vector3(2.2, 1.6, 0.9)))
		"gerbang_najdi":
			for side in [-1.0, 1.0]:
				k.frustum(Vector3(side * 1.75, 0, 0), Vector2(1.3, 1.3), Vector2(1.0, 1.0), 4.6, tint, true)
				k.solids.append(AABB(Vector3(side * 1.75 - 0.6, 0, -0.6), Vector3(1.2, 4.6, 1.2)))
				for i in 3:
					T._flat(k, Vector3(side * 1.75, 3.2 + i * 0.4, 0.62 - i * 0.02), [[-0.14, 0], [0.14, 0], [0, 0.24]], 1.0, T.DARK)
				k.frustum(Vector3(side * 1.75, 4.6, 0), Vector2(0.9, 0.9), Vector2(0.1, 0.1), 0.7, T.WHITE)
			k.box(Vector3(0, 3.0, 0), Vector3(2.6, 0.9, 0.8), tint)
			for i in 4:
				k.frustum(Vector3(-0.9 + i * 0.6, 3.9, 0), Vector2(0.4, 0.5), Vector2(0.06, 0.5), 0.36, tint)
		"fanous":
			k.box(Vector3.ZERO, Vector3(0.7, 0.35, 0.7), T.STONE, true)
			k.cylinder(Vector3(0, 0.35, 0), 0.42, 0.42, 0.12, 6, T.GOLD)
			k.cylinder(Vector3(0, 0.47, 0), 0.32, 0.42, 0.8, 6, MeshKit.lamp(tint.lightened(0.3)))
			for i in 6:
				var a = TAU * i / 6.0
				k.beam(Vector3(cos(a) * 0.33, 0.47, sin(a) * 0.33), Vector3(cos(a) * 0.43, 1.27, sin(a) * 0.43), 0.05, T.GOLD)
			k.cylinder(Vector3(0, 1.27, 0), 0.5, 0.12, 0.45, 6, T.GOLD)
			k.blob(Vector3(0, 1.84, 0), Vector3(0.1, 0.12, 0.1), T.GOLD)
		"permadani":
			k.box(Vector3.ZERO, Vector3(2.4, 0.03, 1.5), tint)
			k.box(Vector3.ZERO, Vector3(2.1, 0.035, 1.2), T.GOLD)
			k.box(Vector3.ZERO, Vector3(1.9, 0.04, 1.0), tint.darkened(0.25))
			for i in 3:
				k.xf = Transform(Basis(Vector3.UP, PI * 0.25), Vector3(-0.6 + i * 0.6, 0, 0))
				k.box(Vector3.ZERO, Vector3(0.4, 0.045, 0.4), T.WHITE)
				k.box(Vector3.ZERO, Vector3(0.24, 0.05, 0.24), T.RED)
				k.xf = Transform.IDENTITY
		"tempat_elang":
			k.cylinder(Vector3.ZERO, 0.32, 0.26, 0.12, 10, T.STONE)
			k.cylinder(Vector3(0, 0.12, 0), 0.07, 0.07, 0.95, 8, T.WOOD)
			k.cylinder(Vector3(0, 1.07, 0), 0.16, 0.2, 0.12, 10, tint)
			k.blob(Vector3(0, 1.48, 0), Vector3(0.17, 0.3, 0.2), Color("7a5a3c"))
			k.blob(Vector3(0, 1.8, 0.06), Vector3(0.12, 0.12, 0.13), Color("f0e6d0"))
			k.box(Vector3(0, 1.76, 0.2), Vector3(0.05, 0.06, 0.08), T.GOLD)
			k.beam(Vector3(0, 1.35, -0.12), Vector3(0, 1.05, -0.35), 0.14, Color("5a4030"))
			_solid(k, 0.2, 1.5)
		_: return false
	return true


static func _solid(k, r: float, h: float):
	k.solids.append(AABB(Vector3(-r, 0, -r), Vector3(r * 2, h, r * 2)))
