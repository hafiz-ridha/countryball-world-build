class_name ClothingLibrary
extends Reference
## Clothes, and hats and things to carry from many countries. The same measures
## as in AccessoryLibrary. Clothes stay below the face, so that the flag shows.

const GOLD = Color("d9a441")
const WHITE = Color("f6f2e8")
const DARK = Color("26272c")
const RED = Color("c8402f")
const AROUND = 24

## Type, name, usual colour, place.
const CHOICES = [
	["shirt", "Kaus", "#2f6fae", "outfit"], ["striped_shirt", "Kaus Garis", "#2f4f7a", "outfit"], ["hoodie", "Hoodie", "#7a8b99", "outfit"],
	["jacket", "Jaket", "#8a5a36", "outfit"], ["puffer", "Jaket Musim Dingin", "#c8402f", "outfit"], ["sweater", "Sweter Rajut", "#3f7f6b", "outfit"],
	["trousers", "Celana Panjang", "#3b4a66", "outfit"], ["dress", "Gaun", "#e36a8a", "outfit"], ["raincoat", "Jas Hujan", "#f2c230", "outfit"],
	["suit", "Setelan Jas", "#2b2f3a", "outfit"], ["jersey", "Seragam Bola", "#c8402f", "outfit"], ["lab_coat", "Jas Dokter", "#f4f1ea", "outfit"],
	["batik", "Kemeja Batik", "#7a4a2a", "outfit"], ["baju_melayu", "Baju Melayu", "#3f8f9a", "outfit"], ["thobe", "Tsaub", "#f4f1ea", "outfit"],
	["kaftan", "Kaftan", "#7a4fa0", "outfit"], ["tatreez", "Baju Tatreez", "#26272c", "outfit"], ["kimono", "Kimono", "#c8402f", "outfit"],
	["hanbok", "Hanbok", "#e36a8a", "outfit"], ["tangzhuang", "Tangzhuang", "#b52a2a", "outfit"], ["thai_silk", "Sutra Thailand", "#d9a441", "outfit"],
	["poncho", "Ponco", "#c8402f", "outfit"], ["kilt", "Kilt", "#3f6f5a", "outfit"], ["dashiki", "Dashiki", "#e4872e", "outfit"],
	["safari", "Baju Safari", "#c2a878", "outfit"], ["gaucho", "Baju Gaucho", "#3a3f4a", "outfit"], ["edelweiss", "Baju Alpen", "#6f9ac4", "outfit"],
	["police_uniform", "Seragam Polisi", "#2f4f8a", "outfit"], ["fire_coat", "Jaket Pemadam", "#c8402f", "outfit"], ["medic_uniform", "Seragam Medis", "#3f9a94", "outfit"],
	["police_cap", "Topi Polisi", "#23395d", "head"], ["fire_helmet", "Helm Pemadam", "#c8402f", "head"], ["medic_cap", "Topi Medis", "#f4f1ea", "head"],
	["stethoscope", "Stetoskop", "#26272c", "neck"], ["first_aid", "Kotak P3K", "#f4f1ea", "side"],
	["beret", "Baret", "#c8402f", "head"], ["sombrero", "Sombrero", "#d9b86a", "head"], ["fez", "Tarbus", "#a82f2f", "head"],
	["cowboy", "Topi Koboi", "#a8764a", "head"], ["bowler", "Topi Bowler", "#26272c", "head"], ["top_hat", "Topi Tinggi", "#26272c", "head"],
	["kufiya", "Kufiyah", "#26272c", "head"], ["nemes", "Penutup Kepala Firaun", "#2f6fae", "head"], ["turban", "Serban", "#e4872e", "head"],
	["gat", "Topi Gat", "#26272c", "head"], ["kerudung", "Kerudung", "#d98a9a", "head"], ["flat_cap", "Topi Pet", "#6d6a66", "head"],
	["laurel", "Mahkota Daun Zaitun", "#6f9a4a", "head"], ["sailor", "Topi Pelaut", "#f4f1ea", "head"], ["earflaps", "Topi Penutup Telinga", "#8a5a36", "head"],
	["bucket_hat", "Topi Ember", "#5a9e58", "head"], ["bun", "Cepol", "#3a2a20", "hair"], ["pigtails", "Kepang Dua", "#6b4226", "hair"], ["bob", "Rambut Bob", "#3a2a20", "hair"],
	["star_glasses", "Kacamata Bintang", "#e36a8a", "eyewear"], ["monocle", "Monokel", "#d9a441", "eyewear"], ["camera", "Kamera", "#2a2c32", "neck"],
	["lei", "Kalung Manik", "#2f7d8f", "neck"], ["surfboard", "Papan Selancar", "#2f9fb8", "back"], ["fan", "Kipas", "#c8402f", "side"],
	["baguette", "Baguette", "#c98f4a", "side"], ["hockey", "Tongkat Hoki", "#a8764a", "side"], ["maracas", "Marakas", "#e4872e", "side"],
	["teddy", "Boneka Beruang", "#a8764a", "side"], ["hearts", "Hati", "#e36a8a", "special"], ["maple", "Daun Maple", "#c8402f", "special"], ["snowflakes", "Kepingan Salju", "#bfe3ef", "special"]]


static func at(yaw: float, pitch: float, out: float):
	return Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)) * 0.6 * out


static func patch(k, from: float, to: float, low: float, high: float, out: float, color: Color, wide = 0.0):
	k.face([at(from, low, out + wide), at(to, low, out + wide), at(to, high, out), at(from, high, out)], Vector3.ZERO, color)


## Cloth all round the ball in rows. `rows` are pitches from the top down;
## `colors` has a list of colours for every row, which repeats round the ball.
static func wrap(k, rows: Array, colors: Array, out = 1.045, flare = 0.0, n = AROUND):
	for r in rows.size() - 1:
		var list: Array = colors[r % colors.size()]
		var a = out + flare * r / max(rows.size() - 1, 1)
		var b = out + flare * (r + 1) / max(rows.size() - 1, 1)
		for i in n:
			var from = TAU * i / n - TAU * 0.5 / n
			var to = from + TAU / n
			k.face([at(from, rows[r + 1], b), at(to, rows[r + 1], b), at(to, rows[r], a), at(from, rows[r], a)], Vector3.ZERO, list[i % list.size()])
	if flare > 0.0:
		var hem = out + flare
		for i in n:
			var from = TAU * i / n - TAU * 0.5 / n
			k.face([at(from, rows[-1], hem), at(from + TAU / n, rows[-1], hem), Vector3(0, -0.5, 0)], Vector3.ZERO, colors[-1][0].darkened(0.4))


## Short sleeves that stand out at the sides.
static func sleeves(k, color: Color, cuff: Color, pitch = -0.5, size = 0.17):
	for side in [-1.0, 1.0]:
		var from = at(side * PI * 0.5, pitch + 0.12, 0.98)
		var to = at(side * PI * 0.5, pitch - 0.22, 1.34)
		k.beam(from, to, size, color)
		k.beam(to, to + (to - from).normalized() * 0.05, size * 1.12, cuff)


static func collar(k, color: Color, pitch = -0.3, out = 1.07, thick = 0.06, gap = 0.0):
	var last = null
	for i in 21:
		var p = at(gap + (TAU - gap * 2.0) * i / 20.0, pitch, out)
		if last != null:
			k.beam(last, p, thick, color)
		last = p


## Buttons down the middle of the front.
static func buttons(k, color: Color, n = 4, from = -0.42, to = -1.0):
	for i in n:
		k.blob(at(0.0, lerp(from, to, float(i) / max(n - 1, 1)), 1.075), Vector3(0.026, 0.026, 0.02), color)


static func v_neck(k, color: Color, wide = 0.32, top = -0.3, bottom = -0.72, thick = 0.07):
	for side in [-1.0, 1.0]:
		k.beam(at(side * wide, top, 1.07), at(0.02 * side, bottom, 1.075), thick, color)


static func shade(color: Color):
	return [color, color.darkened(0.06)]


static func build(type: String, k, c: Color):
	var full = [-0.32, -0.62, -0.92, -1.24]
	match type:
		"shirt":
			wrap(k, full, [shade(c)])
			sleeves(k, c, c.lightened(0.25))
			collar(k, c.lightened(0.25))
		"striped_shirt":
			wrap(k, [-0.32, -0.46, -0.6, -0.74, -0.88, -1.02, -1.24], [[c], [WHITE]])
			sleeves(k, c, WHITE)
			collar(k, WHITE)
		"hoodie":
			wrap(k, full, [shade(c)])
			sleeves(k, c, c.darkened(0.2), -0.5, 0.2)
			collar(k, c.lightened(0.1), -0.27, 1.09, 0.12)
			patch(k, -0.34, 0.34, -1.0, -0.72, 1.075, c.darkened(0.14))
			for side in [-1.0, 1.0]:
				k.beam(at(side * 0.12, -0.32, 1.12), at(side * 0.14, -0.58, 1.1), 0.025, WHITE)
		"jacket":
			wrap(k, full, [shade(c)])
			sleeves(k, c, c.darkened(0.3), -0.5, 0.2)
			patch(k, -0.13, 0.13, -1.2, -0.32, 1.06, WHITE)
			v_neck(k, c.lightened(0.18), 0.34, -0.3, -0.7, 0.09)
			k.beam(at(0.14, -0.7, 1.07), at(0.14, -1.2, 1.07), 0.025, GOLD)
			for side in [-1.0, 1.0]:
				patch(k, side * 0.4 - 0.12, side * 0.4 + 0.12, -0.86, -0.7, 1.07, c.darkened(0.2))
		"puffer":
			for i in 3:
				wrap(k, [-0.3 - i * 0.3, -0.42 - i * 0.3, -0.56 - i * 0.3], [[c.lightened(0.06)], [c.darkened(0.08)]], 1.06, 0.03)
			sleeves(k, c, WHITE, -0.5, 0.24)
			collar(k, WHITE, -0.27, 1.09, 0.13)
			k.beam(at(0.0, -0.36, 1.11), at(0.0, -1.1, 1.11), 0.03, GOLD)
		"sweater":
			wrap(k, [-0.32, -0.5, -0.6, -0.7, -0.8, -1.24], [[c], [WHITE, c], [c, RED], [WHITE, c], [c]])
			sleeves(k, c, WHITE, -0.5, 0.2)
			collar(k, WHITE, -0.29, 1.07, 0.08)
		"trousers":
			wrap(k, [-0.68, -0.95, -1.3], [shade(c)])
			collar(k, Color("6b4226"), -0.68, 1.06, 0.055)
			k.box(at(0.0, -0.68, 1.09) - Vector3(0, 0.035, 0), Vector3(0.1, 0.07, 0.03), GOLD)
			patch(k, -0.02, 0.02, -1.25, -0.72, 1.06, c.darkened(0.3))
			for side in [-1.0, 1.0]:
				patch(k, side * 0.42 - 0.11, side * 0.42 + 0.11, -0.94, -0.78, 1.06, c.lightened(0.12))
		"dress":
			wrap(k, [-0.32, -0.62], [shade(c)])
			wrap(k, [-0.6, -0.8, -1.0], [[c, c.lightened(0.12)]], 1.05, 0.34)
			sleeves(k, WHITE, c, -0.45, 0.14)
			collar(k, WHITE)
			collar(k, WHITE, -0.6, 1.07, 0.05)
			for i in 12:
				var p = at(TAU * i / 12.0, -0.88, 1.27)
				k.blob(p, Vector3(0.035, 0.035, 0.035), WHITE)
		"raincoat":
			wrap(k, [-0.3, -0.62, -0.92], [shade(c)], 1.06, 0.16)
			sleeves(k, c, c.darkened(0.12), -0.46, 0.22)
			collar(k, c.darkened(0.12), -0.27, 1.09, 0.11)
			buttons(k, DARK, 3, -0.45, -0.85)
			collar(k, WHITE, -0.8, 1.17, 0.03)
		"suit":
			wrap(k, full, [shade(c)])
			sleeves(k, c, WHITE, -0.5, 0.18)
			patch(k, -0.26, 0.26, -0.5, -0.31, 1.055, WHITE)
			patch(k, -0.15, 0.15, -0.72, -0.5, 1.055, WHITE)
			v_neck(k, c.lightened(0.14), 0.36, -0.3, -0.78, 0.08)
			k.beam(at(0.0, -0.36, 1.09), at(0.0, -0.74, 1.085), 0.06, RED)
			buttons(k, GOLD, 2, -0.86, -1.0)
		"jersey":
			wrap(k, full, [[c, c, WHITE, c]])
			sleeves(k, c, WHITE)
			collar(k, WHITE)
			patch(k, -0.17, 0.17, -0.86, -0.52, 1.06, c)
			# The number one.
			patch(k, -0.035, 0.035, -0.82, -0.56, 1.075, WHITE)
		"lab_coat":
			wrap(k, [-0.32, -0.62, -0.95], [shade(c)], 1.05, 0.08)
			sleeves(k, c, c.darkened(0.08), -0.48, 0.19)
			patch(k, -0.18, 0.18, -0.95, -0.32, 1.062, Color("7fb7c9"), 0.07)
			v_neck(k, c.lightened(0.1), 0.34, -0.3, -0.74, 0.08)
			collar(k, DARK, -0.36, 1.1, 0.035)
			k.blob(at(0.2, -0.62, 1.12), Vector3(0.05, 0.05, 0.03), Color("a9b4ba"))
		"police_uniform":
			wrap(k, full, [shade(c)])
			sleeves(k, c, c.darkened(0.25), -0.5, 0.18)
			collar(k, c.lightened(0.16), -0.3, 1.075, 0.07)
			k.beam(at(0.0, -0.36, 1.08), at(0.0, -0.8, 1.08), 0.06, c.darkened(0.45))
			for side in [-1.0, 1.0]:
				patch(k, side * 0.36 - 0.12, side * 0.36 + 0.12, -0.74, -0.56, 1.065, c.lightened(0.1))
				k.box(at(side * PI * 0.42, -0.3, 1.13), Vector3(0.2, 0.05, 0.16), GOLD)
			k.blob(at(0.36, -0.5, 1.09), Vector3(0.055, 0.06, 0.03), GOLD)
			collar(k, DARK, -0.92, 1.07, 0.07)
			k.box(at(0.0, -0.92, 1.1) - Vector3(0, 0.04, 0), Vector3(0.12, 0.08, 0.03), GOLD)
		"fire_coat":
			wrap(k, [-0.32, -0.58, -0.68, -0.86, -0.96, -1.22], [[c], [Color("e6e24a")], [c], [Color("e6e24a")], [c]], 1.055, 0.03)
			sleeves(k, c, Color("e6e24a"), -0.5, 0.21)
			collar(k, DARK, -0.29, 1.09, 0.1)
			for side in [-1.0, 1.0]:
				k.beam(at(side * 0.1, -0.36, 1.1), at(side * 0.1, -1.1, 1.12), 0.03, DARK)
				k.box(at(side * 0.1, -0.5, 1.12) - Vector3(0, 0.02, 0), Vector3(0.09, 0.05, 0.03), Color("c9ced2"))
		"medic_uniform":
			wrap(k, full, [shade(c)])
			sleeves(k, c, WHITE, -0.5, 0.18)
			v_neck(k, WHITE, 0.3, -0.3, -0.6, 0.06)
			patch(k, 0.22, 0.52, -0.8, -0.6, 1.065, c.lightened(0.14))
			for side in [-1.0, 1.0]:
				k.blob(at(0.37 + side * 0.03, -0.665, 1.085), Vector3(0.036, 0.036, 0.02), RED)
			k.blob(at(0.37, -0.71, 1.085), Vector3(0.036, 0.036, 0.02), RED)
			collar(k, WHITE, -0.93, 1.06, 0.045)
		"police_cap":
			k.cylinder(Vector3(0, 0.36, 0), 0.47, 0.47, 0.12, 18, DARK)
			k.cylinder(Vector3(0, 0.48, 0), 0.47, 0.58, 0.12, 18, c)
			k.cylinder(Vector3(0, 0.6, 0), 0.58, 0.5, 0.06, 18, c.lightened(0.08))
			k.box(Vector3(0, 0.35, -0.55), Vector3(0.52, 0.045, 0.28), DARK)
			k.blob(Vector3(0, 0.5, -0.53), Vector3(0.075, 0.085, 0.04), GOLD)
			k.beam(Vector3(-0.22, 0.4, -0.44), Vector3(0.22, 0.4, -0.44), 0.03, GOLD)
		"fire_helmet":
			k.cylinder(Vector3(0, 0.33, 0.05), 0.64, 0.58, 0.05, 20, c.darkened(0.15))
			k.cylinder(Vector3(0, 0.38, 0), 0.52, 0.44, 0.2, 18, c)
			k.cylinder(Vector3(0, 0.58, 0), 0.44, 0.17, 0.14, 18, c.lightened(0.06))
			k.box(Vector3(0, 0.6, 0.02), Vector3(0.09, 0.16, 0.76), Color("e6e24a"))
			k.box(Vector3(0, 0.36, -0.52), Vector3(0.3, 0.32, 0.07), GOLD)
			k.blob(Vector3(0, 0.51, -0.56), Vector3(0.07, 0.1, 0.03), RED)
		"medic_cap":
			k.cylinder(Vector3(0, 0.37, 0), 0.45, 0.4, 0.2, 18, c)
			k.cylinder(Vector3(0, 0.57, 0), 0.4, 0.3, 0.05, 18, c.darkened(0.06))
			for side in [-1.0, 1.0]:
				k.blob(Vector3(side * 0.045, 0.5, -0.44), Vector3(0.06, 0.06, 0.03), RED)
			k.blob(Vector3(0, 0.44, -0.445), Vector3(0.06, 0.06, 0.03), RED)
		"stethoscope":
			collar(k, c, -0.36, 1.1, 0.04)
			k.beam(at(0.26, -0.4, 1.11), at(0.3, -0.78, 1.12), 0.04, c)
			k.blob(at(0.3, -0.82, 1.13), Vector3(0.075, 0.075, 0.03), Color("c9ced2"))
		"first_aid":
			k.box(Vector3(0.78, -0.42, -0.02), Vector3(0.2, 0.3, 0.44), c)
			k.box(Vector3(0.78, -0.1, -0.02), Vector3(0.06, 0.05, 0.2), DARK)
			k.box(Vector3(0.78, -0.3, -0.02), Vector3(0.21, 0.03, 0.45), c.darkened(0.15))
			for side in [-1.0, 1.0]:
				k.blob(Vector3(0.885, -0.27, -0.02 + side * 0.045), Vector3(0.02, 0.06, 0.06), RED)
			k.blob(Vector3(0.885, -0.33, -0.02), Vector3(0.02, 0.06, 0.06), RED)
		"batik":
			wrap(k, full, [[c, c.lightened(0.18), GOLD.darkened(0.15), c.lightened(0.18)], [GOLD.darkened(0.15), c, c.lightened(0.18), c]])
			sleeves(k, c, GOLD)
			collar(k, c.darkened(0.2), -0.3, 1.075, 0.07)
			for i in 12:
				k.blob(at(TAU * (i + 0.5) / 12.0, -0.63, 1.05), Vector3(0.05, 0.05, 0.03), WHITE)
			buttons(k, WHITE, 3)
		"baju_melayu":
			wrap(k, [-0.32, -0.55, -0.76], [shade(c)])
			wrap(k, [-0.74, -0.86, -1.0, -1.16], [[RED.darkened(0.3), GOLD], [GOLD, RED.darkened(0.3)]], 1.07)
			sleeves(k, c, c.lightened(0.1), -0.46, 0.2)
			collar(k, c.lightened(0.15), -0.29, 1.07, 0.08)
			buttons(k, GOLD, 3, -0.42, -0.66)
		"thobe":
			# Long, plain and loose: nothing else belongs on it.
			wrap(k, [-0.42, -0.66, -0.9, -1.06], [[c], [c.darkened(0.03)], [c]], 1.045, 0.13)
			sleeves(k, c, c.darkened(0.08), -0.55, 0.18)
			collar(k, c.darkened(0.07), -0.4, 1.065, 0.07)
			patch(k, -0.035, 0.035, -0.78, -0.42, 1.09, c.darkened(0.1), 0.04)
			buttons(k, Color("b9b2a0"), 3, -0.48, -0.7)
		"kaftan":
			wrap(k, [-0.32, -0.6, -0.86, -1.04], [shade(c)], 1.05, 0.16)
			sleeves(k, c, GOLD, -0.42, 0.24)
			for side in [-0.09, 0.0, 0.09]:
				k.beam(at(side, -0.34, 1.075), at(side, -0.98, 1.21), 0.03, GOLD if side != 0.0 else GOLD.lightened(0.3))
			collar(k, GOLD, -0.3, 1.075, 0.07)
			collar(k, GOLD, -0.72, 1.13, 0.09)
		"tatreez":
			wrap(k, [-0.32, -0.62, -0.92, -1.08], [shade(c)], 1.05, 0.14)
			sleeves(k, c, RED, -0.44, 0.2)
			for r in 4:
				for i in 5 - r:
					var u = (i - (4 - r) * 0.5) * 0.12
					patch(k, u - 0.045, u + 0.045, -0.45 - r * 0.11, -0.37 - r * 0.11, 1.085, RED if (i + r) % 2 == 0 else Color("e8b94a"))
			for i in 16:
				var yaw = TAU * i / 16.0
				patch(k, yaw - 0.09, yaw + 0.09, -1.0, -0.9, 1.175, RED if i % 2 else Color("4f8f5a"), 0.01)
			collar(k, RED)
		"kimono":
			wrap(k, full, [shade(c)])
			sleeves(k, c, WHITE, -0.42, 0.26)
			k.beam(at(0.4, -0.3, 1.07), at(-0.1, -0.66, 1.08), 0.08, WHITE)
			k.beam(at(-0.4, -0.3, 1.08), at(0.06, -0.62, 1.09), 0.08, WHITE)
			wrap(k, [-0.66, -0.88], [[GOLD.lightened(0.1), GOLD]], 1.08)
			k.box(at(PI, -0.77, 1.16) - Vector3(0, 0.1, 0), Vector3(0.28, 0.22, 0.12), GOLD)
			for i in 7:
				var p = at(0.6 + i * 0.75, -1.02, 1.05)
				for j in 5:
					var a = TAU * j / 5.0
					k.blob(p + Vector3(cos(a) * 0.05, sin(a) * 0.05, 0), Vector3(0.03, 0.03, 0.03), Color("f7d4dc"))
		"hanbok":
			wrap(k, [-0.32, -0.5, -0.64], [[Color("fbf3e0")]])
			wrap(k, [-0.62, -0.82, -1.0], [[c, c.lightened(0.08)]], 1.06, 0.36)
			sleeves(k, Color("fbf3e0"), RED, -0.42, 0.22)
			k.beam(at(0.36, -0.3, 1.07), at(-0.04, -0.6, 1.08), 0.06, WHITE)
			k.beam(at(-0.36, -0.3, 1.075), at(0.06, -0.6, 1.085), 0.06, WHITE)
			k.beam(at(0.06, -0.58, 1.11), at(0.02, -1.0, 1.42), 0.06, RED)
			k.beam(at(0.08, -0.58, 1.11), at(0.2, -0.9, 1.36), 0.06, RED)
		"tangzhuang":
			wrap(k, full, [shade(c)])
			sleeves(k, c, GOLD, -0.46, 0.2)
			collar(k, GOLD, -0.29, 1.07, 0.08)
			for i in 4:
				var pitch = -0.44 - i * 0.18
				k.beam(at(-0.14, pitch, 1.07), at(0.14, pitch, 1.07), 0.035, GOLD)
				k.blob(at(0.0, pitch, 1.09), Vector3(0.035, 0.035, 0.03), GOLD)
			for i in 6:
				k.blob(at(0.6 + i * 0.82, -0.72, 1.045), Vector3(0.07, 0.07, 0.03), GOLD.darkened(0.1))
		"thai_silk":
			wrap(k, [-0.56, -0.72, -0.88, -1.04, -1.2], [[c, c.darkened(0.12)], [c.darkened(0.12), c.lightened(0.1)]], 1.05, 0.06)
			for i in 14:
				var a = -1.1 + 2.2 * i / 14.0
				var b = a + 2.2 / 14.0
				k.face([at(a, -0.3 - (a + 1.1) * 0.14, 1.06), at(b, -0.3 - (b + 1.1) * 0.14, 1.06), at(b, -0.56 - (b + 1.1) * 0.14, 1.07), at(a, -0.56 - (a + 1.1) * 0.14, 1.07)], Vector3.ZERO, Color("3f8f7a") if i % 2 else Color("4a9f88"))
			collar(k, GOLD, -0.57, 1.08, 0.06)
			for i in 9:
				k.blob(at(-0.6 + i * 0.15, -0.6, 1.1), Vector3(0.03, 0.03, 0.03), RED if i % 2 else Color("fff0c0"))
		"poncho":
			var bands = [c, GOLD, Color("3f8f7a"), WHITE, Color("2f6fae"), c]
			for r in bands.size():
				wrap(k, [-0.3 - r * 0.1, -0.4 - r * 0.1], [[bands[r], bands[r].darkened(0.08)]], 1.08 + r * 0.045, 0.045)
			for i in 28:
				var p = at(TAU * i / 28.0, -0.9, 1.35)
				k.beam(p, p - Vector3(0, 0.08, 0), 0.025, WHITE)
			collar(k, WHITE, -0.29, 1.09, 0.06)
		"kilt":
			wrap(k, [-0.64, -0.78, -0.9, -1.02], [[c, c.darkened(0.3), RED.darkened(0.1), c.darkened(0.3)], [c.darkened(0.3), GOLD.darkened(0.2), c.darkened(0.3), c]], 1.06, 0.16)
			collar(k, Color("3a2a20"), -0.64, 1.08, 0.06)
			k.blob(at(0.0, -0.84, 1.17), Vector3(0.09, 0.09, 0.05), WHITE)
			for i in 3:
				k.beam(at(-0.06 + i * 0.06, -0.9, 1.2), at(-0.06 + i * 0.06, -1.02, 1.24), 0.025, DARK)
		"dashiki":
			wrap(k, [-0.32, -0.6, -0.86, -1.04], [shade(c)], 1.05, 0.12)
			sleeves(k, c, DARK, -0.44, 0.24)
			var ways = [DARK, Color("3f8f5b"), GOLD.lightened(0.1), RED]
			for r in 4:
				k.beam(at(-0.36 + r * 0.07, -0.31, 1.07 + r * 0.004), at(0.0, -0.86 + r * 0.12, 1.12 + r * 0.004), 0.05, ways[r])
				k.beam(at(0.36 - r * 0.07, -0.31, 1.07 + r * 0.004), at(0.0, -0.86 + r * 0.12, 1.12 + r * 0.004), 0.05, ways[r])
			for i in 12:
				patch(k, TAU * i / 12.0 - 0.12, TAU * i / 12.0 + 0.12, -1.02, -0.92, 1.15, ways[i % 4], 0.012)
		"safari":
			wrap(k, full, [shade(c)])
			sleeves(k, c, c.darkened(0.15))
			v_neck(k, c.lightened(0.15), 0.3, -0.3, -0.52, 0.08)
			for side in [-1.0, 1.0]:
				for pitch in [-0.52, -0.92]:
					patch(k, side * 0.42 - 0.14, side * 0.42 + 0.14, pitch - 0.16, pitch, 1.07, c.darkened(0.12))
					patch(k, side * 0.42 - 0.15, side * 0.42 + 0.15, pitch - 0.05, pitch + 0.01, 1.085, c.darkened(0.25))
			collar(k, Color("6b4226"), -0.76, 1.07, 0.06)
			buttons(k, WHITE, 3)
		"gaucho":
			wrap(k, [-0.32, -0.55, -0.76], [[WHITE]])
			wrap(k, [-0.72, -0.86, -1.0, -1.2], [[c, c.lightened(0.08)]], 1.06, 0.1)
			sleeves(k, WHITE, c, -0.44, 0.2)
			collar(k, RED, -0.29, 1.09, 0.1)
			k.beam(at(0.0, -0.3, 1.14), at(0.16, -0.52, 1.12), 0.08, RED)
			wrap(k, [-0.68, -0.8], [[RED, GOLD, RED, WHITE]], 1.075)
		"edelweiss":
			wrap(k, [-0.32, -0.44, -0.56, -0.68, -0.82], [[c, WHITE], [WHITE, c]])
			wrap(k, [-0.8, -1.0, -1.24], [[Color("7a5a3a")]], 1.055)
			sleeves(k, c, WHITE, -0.46, 0.19)
			for side in [-1.0, 1.0]:
				k.beam(at(side * 0.4, -0.3, 1.08), at(side * 0.34, -0.86, 1.08), 0.07, RED)
			k.beam(at(-0.38, -0.58, 1.09), at(0.38, -0.58, 1.09), 0.07, RED)
			for i in 5:
				var a = TAU * i / 5.0
				k.blob(at(0.0, -0.58, 1.13) + Vector3(cos(a) * 0.05, sin(a) * 0.05, 0), Vector3(0.03, 0.03, 0.02), WHITE)
			k.blob(at(0.0, -0.58, 1.15), Vector3(0.025, 0.025, 0.02), GOLD)
		"beret":
			k.cylinder(Vector3(0, 0.38, 0), 0.46, 0.46, 0.07, 16, c.darkened(0.25))
			k.xf = Transform(Basis(Vector3.BACK, 0.2), Vector3(0.07, 0.47, 0))
			k.cylinder(Vector3.ZERO, 0.6, 0.5, 0.1, 16, c)
			k.cylinder(Vector3(0, 0.1, 0), 0.5, 0.12, 0.07, 16, c.lightened(0.06))
			k.beam(Vector3(0, 0.15, 0), Vector3(0.02, 0.26, 0), 0.05, c.darkened(0.2))
			k.xf = Transform.IDENTITY
		"sombrero":
			k.cylinder(Vector3(0, 0.38, 0), 0.92, 1.02, 0.12, 20, c)
			k.cylinder(Vector3(0, 0.42, 0), 0.46, 0.46, 0.1, 16, RED)
			k.cylinder(Vector3(0, 0.5, 0), 0.42, 0.18, 0.44, 16, c.lightened(0.06))
			for i in 16:
				var a = TAU * i / 16.0
				k.blob(Vector3(cos(a) * 0.99, 0.51, sin(a) * 0.99), Vector3(0.05, 0.05, 0.05), [RED, Color("3f8f5b"), WHITE][i % 3])
		"fez":
			k.cylinder(Vector3(0, 0.4, 0), 0.4, 0.3, 0.42, 16, c)
			k.beam(Vector3(0, 0.83, 0), Vector3(0.26, 0.8, 0.06), 0.035, DARK)
			k.beam(Vector3(0.26, 0.8, 0.06), Vector3(0.36, 0.52, 0.08), 0.06, DARK)
		"cowboy":
			k.xf = Transform(U.scale_basis(Vector3(1, 1, 1.12)), Vector3(0, 0.4, 0))
			k.cylinder(Vector3.ZERO, 0.6, 0.62, 0.04, 16, c)
			for side in [-1.0, 1.0]:
				k.face([Vector3(side * 0.5, 0.03, -0.42), Vector3(side * 0.5, 0.03, 0.42), Vector3(side * 0.8, 0.26, 0.3), Vector3(side * 0.8, 0.26, -0.3)], Vector3(0, 9, 0), c.darkened(0.1))
				k.face([Vector3(side * 0.5, 0.03, -0.42), Vector3(side * 0.5, 0.03, 0.42), Vector3(side * 0.8, 0.26, 0.3), Vector3(side * 0.8, 0.26, -0.3)], Vector3(0, -9, 0), c.lightened(0.06))
			k.cylinder(Vector3(0, 0.04, 0), 0.42, 0.42, 0.08, 14, DARK)
			k.cylinder(Vector3(0, 0.11, 0), 0.41, 0.3, 0.3, 14, c.lightened(0.04))
			k.box(Vector3(0, 0.36, 0), Vector3(0.12, 0.06, 0.52), c.darkened(0.2))
			k.xf = Transform.IDENTITY
		"bowler":
			k.cylinder(Vector3(0, 0.4, 0), 0.6, 0.63, 0.05, 18, c)
			k.cylinder(Vector3(0, 0.44, 0), 0.43, 0.43, 0.08, 16, c.lightened(0.2))
			k.cylinder(Vector3(0, 0.52, 0), 0.42, 0.36, 0.16, 16, c)
			k.cylinder(Vector3(0, 0.68, 0), 0.36, 0.12, 0.12, 16, c.lightened(0.04))
		"top_hat":
			k.cylinder(Vector3(0, 0.4, 0), 0.62, 0.64, 0.05, 18, c)
			k.cylinder(Vector3(0, 0.44, 0), 0.4, 0.4, 0.1, 16, RED)
			k.cylinder(Vector3(0, 0.54, 0), 0.39, 0.42, 0.46, 16, c)
		"kufiya":
			k.cylinder(Vector3(0, 0.34, 0), 0.54, 0.44, 0.16, 16, WHITE)
			k.cylinder(Vector3(0, 0.5, 0), 0.44, 0.2, 0.13, 16, WHITE)
			for i in 16:
				var a = TAU * i / 16.0
				k.box(Vector3(cos(a) * 0.5, 0.36 + (i % 2) * 0.07, sin(a) * 0.5), Vector3(0.07, 0.05, 0.07), c)
			for side in [-1.0, 1.0]:
				for j in 3:
					var y = 0.4 - j * 0.15
					var fold = [Vector3(side * (0.5 + j * 0.056), y, -0.15), Vector3(side * (0.5 + j * 0.056), y, 0.16), Vector3(side * (0.556 + j * 0.056), y - 0.15, 0.13), Vector3(side * (0.556 + j * 0.056), y - 0.15, -0.12)]
					k.face(fold, Vector3.ZERO, WHITE if j != 1 else c.lightened(0.55))
					k.face(fold, Vector3(side * 9.0, 0, 0), WHITE.darkened(0.2))
			for y in [0.47, 0.53]:
				k.cylinder(Vector3(0, y, 0), 0.46, 0.45, 0.04, 16, DARK)
		"nemes":
			k.cylinder(Vector3(0, 0.36, 0), 0.52, 0.5, 0.07, 16, GOLD)
			for i in 4:
				k.cylinder(Vector3(0, 0.42 + i * 0.07, 0), 0.5 - i * 0.07, 0.43 - i * 0.07, 0.07, 16, c if i % 2 == 0 else GOLD)
			for side in [-1.0, 1.0]:
				for j in 4:
					var y = 0.42 - j * 0.13
					var x = 0.5 + j * 0.05
					var band = [Vector3(side * x, y, -0.2), Vector3(side * x, y, 0.2), Vector3(side * (x + 0.05), y - 0.13, 0.22), Vector3(side * (x + 0.05), y - 0.13, -0.22)]
					k.face(band, Vector3.ZERO, c if j % 2 == 0 else GOLD)
					k.face(band, Vector3(side * 9.0, 0, 0), GOLD.darkened(0.3))
			k.beam(Vector3(0, 0.42, -0.5), Vector3(0, 0.62, -0.56), 0.07, GOLD)
			k.blob(Vector3(0, 0.66, -0.58), Vector3(0.05, 0.05, 0.05), RED)
		"turban":
			for i in 4:
				k.xf = Transform(Basis(Vector3.BACK, 0.12 if i % 2 else -0.12), Vector3(0, 0.38 + i * 0.09, 0))
				k.cylinder(Vector3.ZERO, 0.54 - i * 0.06, 0.52 - i * 0.07, 0.12, 16, c if i % 2 == 0 else c.lightened(0.1))
			k.xf = Transform.IDENTITY
			k.blob(Vector3(0, 0.54, -0.5), Vector3(0.07, 0.08, 0.05), GOLD)
			k.beam(Vector3(0, 0.58, -0.5), Vector3(0.02, 0.84, -0.46), 0.05, WHITE)
		"gat":
			k.cylinder(Vector3(0, 0.42, 0), 0.8, 0.8, 0.03, 20, c.lightened(0.08))
			k.cylinder(Vector3(0, 0.45, 0), 0.34, 0.28, 0.42, 14, c)
			for side in [-1.0, 1.0]:
				k.beam(Vector3(side * 0.44, 0.42, -0.2), at(side * 0.9, -0.3, 1.04), 0.03, c)
				for i in 5:
					k.blob(Vector3(side * 0.44, 0.42, -0.2).linear_interpolate(at(side * 0.9, -0.3, 1.04), i / 4.0), Vector3(0.03, 0.03, 0.03), GOLD)
		"kerudung":
			k.cylinder(Vector3(0, 0.36, 0), 0.52, 0.42, 0.15, 18, c)
			k.cylinder(Vector3(0, 0.51, 0), 0.42, 0.14, 0.14, 18, c.lightened(0.05))
			for i in 12:
				var from = 1.1 + (TAU - 2.2) * i / 12.0
				var to = from + (TAU - 2.2) / 12.0
				patch(k, from, to, 0.1, 0.68, 1.05, c if i % 2 else c.darkened(0.05))
				patch(k, from, to, -0.38, 0.1, 1.07, c.darkened(0.04) if i % 2 else c, 0.05)
			for side in [-1.0, 1.0]:
				patch(k, min(side * 1.1, side * 0.0), max(side * 1.1, side * 0.0), -0.62, -0.36, 1.07, c.lightened(0.06), 0.03)
				k.beam(at(side * 1.1, 0.66, 1.06), at(side * 1.06, -0.4, 1.09), 0.07, c.lightened(0.1))
			k.blob(at(0.3, -0.42, 1.12), Vector3(0.04, 0.04, 0.03), GOLD)
		"flat_cap":
			k.cylinder(Vector3(0, 0.38, 0), 0.5, 0.54, 0.09, 16, c)
			k.cylinder(Vector3(0, 0.47, 0), 0.54, 0.2, 0.13, 16, c.lightened(0.08))
			k.box(Vector3(0, 0.36, -0.58), Vector3(0.6, 0.05, 0.24), c.darkened(0.2))
		"laurel":
			for side in [-1.0, 1.0]:
				for i in 8:
					var a = 0.25 + i * 0.34
					var p = Vector3(sin(a) * side * 0.5, 0.42, -cos(a) * 0.5)
					k.blob(p, Vector3(0.05, 0.1, 0.09), c if i % 2 else c.lightened(0.15))
			k.blob(Vector3(0, 0.42, -0.51), Vector3(0.05, 0.05, 0.04), GOLD)
		"sailor":
			k.cylinder(Vector3(0, 0.38, 0), 0.46, 0.54, 0.16, 16, c)
			k.cylinder(Vector3(0, 0.5, 0), 0.42, 0.3, 0.14, 16, c.darkened(0.04))
			k.cylinder(Vector3(0, 0.38, 0), 0.475, 0.49, 0.045, 16, Color("2f4f7a"))
		"earflaps":
			k.cylinder(Vector3(0, 0.36, 0), 0.52, 0.5, 0.16, 16, WHITE)
			k.cylinder(Vector3(0, 0.5, 0), 0.47, 0.2, 0.2, 16, c)
			for side in [-1.0, 1.0]:
				k.blob(Vector3(side * 0.58, 0.2, 0), Vector3(0.1, 0.24, 0.17), WHITE)
				k.beam(Vector3(side * 0.6, 0.0, 0), Vector3(side * 0.58, -0.24, 0), 0.04, c)
				k.blob(Vector3(side * 0.58, -0.28, 0), Vector3(0.06, 0.06, 0.06), RED)
		"bucket_hat":
			k.cylinder(Vector3(0, 0.36, 0), 0.68, 0.5, 0.13, 16, c)
			k.cylinder(Vector3(0, 0.49, 0), 0.48, 0.36, 0.24, 16, c.lightened(0.06))
			k.cylinder(Vector3(0, 0.49, 0), 0.5, 0.48, 0.04, 16, WHITE)
		"bun":
			k.cylinder(Vector3(0, 0.44, 0.04), 0.4, 0.2, 0.15, 14, c)
			k.blob(Vector3(0, 0.74, 0.1), Vector3(0.2, 0.18, 0.2), c.lightened(0.06), 0.06, 3)
			k.beam(Vector3(-0.26, 0.76, 0.1), Vector3(0.28, 0.7, 0.1), 0.035, GOLD)
			k.blob(Vector3(0.3, 0.7, 0.1), Vector3(0.05, 0.05, 0.05), RED)
		"pigtails":
			k.cylinder(Vector3(0, 0.44, 0), 0.4, 0.16, 0.16, 14, c)
			for side in [-1.0, 1.0]:
				k.blob(Vector3(side * 0.44, 0.44, 0.05), Vector3(0.09, 0.09, 0.09), RED)
				for i in 4:
					k.blob(Vector3(side * (0.56 + i * 0.06), 0.36 - i * 0.14, 0.06), Vector3(0.1 - i * 0.012, 0.1, 0.1 - i * 0.012), c if i % 2 else c.lightened(0.1))
		"bob":
			k.cylinder(Vector3(0, 0.42, 0), 0.46, 0.16, 0.2, 16, c)
			for i in 9:
				var from = 0.95 + (TAU - 1.9) * i / 9.0
				patch(k, from, from + (TAU - 1.9) / 9.0, 0.02, 0.8, 1.06, c if i % 2 else c.lightened(0.05), 0.05)
			for i in 5:
				patch(k, -0.6 + i * 0.24, -0.36 + i * 0.24, 0.62 - 0.03 * (i % 2), 0.95, 1.05, c.lightened(0.04))
		"star_glasses":
			for side in [-1.0, 1.0]:
				var last = null
				for i in 11:
					var a = PI * 0.5 + TAU * i / 10.0
					var r = 0.4 if i % 2 == 0 else 0.24
					var p = at(side * 0.37 + cos(a) * r, 0.2 + sin(a) * r, 1.1)
					if last != null:
						k.beam(last, p, 0.05, c)
					last = p
				k.beam(at(side * 0.72, 0.24, 1.1), at(side * 1.35, 0.26, 1.03), 0.03, c)
		"monocle":
			var last = null
			for i in 13:
				var a = TAU * i / 12.0
				var p = at(0.36 + cos(a) * 0.33, 0.2 + sin(a) * 0.33, 1.1)
				if last != null:
					k.beam(last, p, 0.045, c)
				last = p
			k.beam(at(0.68, 0.1, 1.1), at(0.8, -0.5, 1.05), 0.02, c)
		"camera":
			for side in [-1.0, 1.0]:
				k.beam(at(side * 1.2, 0.0, 1.03), at(side * 0.2, -0.44, 1.12), 0.035, c.lightened(0.2))
			var p = at(0.0, -0.52, 1.2)
			k.box(p - Vector3(0, 0.11, 0), Vector3(0.34, 0.22, 0.12), c)
			k.box(p + Vector3(0, 0.11, 0), Vector3(0.12, 0.05, 0.1), c.lightened(0.15))
			k.xf = Transform(Basis(Vector3.RIGHT, -PI * 0.5), p)
			k.cylinder(Vector3(0, 0.05, 0), 0.08, 0.07, 0.1, 10, Color("7a8b99"))
			k.cylinder(Vector3(0, 0.15, 0), 0.05, 0.05, 0.01, 10, Color("9fd0e0"))
			k.xf = Transform.IDENTITY
		"lei":
			for i in 22:
				var a = TAU * i / 22.0
				var drop = 0.16 * max(cos(a), 0.0)
				k.blob(at(a, -0.34 - drop, 1.08), Vector3(0.055, 0.055, 0.055), [c, WHITE, GOLD][i % 3])
			k.blob(at(0.0, -0.6, 1.11), Vector3(0.08, 0.1, 0.04), c.lightened(0.1))
		"surfboard":
			k.xf = Transform(Basis(Vector3.BACK, 0.28), Vector3(0, -0.05, 0.72))
			for part in [[-0.95, -0.6, 0.02, 0.2], [-0.6, 0.0, 0.2, 0.27], [0.0, 0.6, 0.27, 0.21], [0.6, 0.98, 0.21, 0.02]]:
				for face in [-1.0, 1.0]:
					k.face([Vector3(-part[2], part[0], face * 0.03), Vector3(part[2], part[0], face * 0.03), Vector3(part[3], part[1], face * 0.03), Vector3(-part[3], part[1], face * 0.03)], Vector3(0, 0, -face), c)
				for side in [-1.0, 1.0]:
					k.face([Vector3(side * part[2], part[0], -0.03), Vector3(side * part[2], part[0], 0.03), Vector3(side * part[3], part[1], 0.03), Vector3(side * part[3], part[1], -0.03)], Vector3.ZERO, WHITE)
			k.box(Vector3(0, -0.8, 0.032), Vector3(0.05, 1.6, 0.01), WHITE)
			k.xf = Transform.IDENTITY
		"fan":
			var hub = Vector3(0.66, -0.16, -0.24)
			for i in 9:
				var a = PI * 0.12 + PI * 0.76 * i / 9.0
				var b = PI * 0.12 + PI * 0.76 * (i + 1) / 9.0
				for back in [-1.0, 1.0]:
					k.face([hub, hub + Vector3(cos(a) * 0.42, sin(a) * 0.42, 0), hub + Vector3(cos(b) * 0.42, sin(b) * 0.42, 0)], hub + Vector3(0, 0.2, back), c if i % 2 else c.lightened(0.3))
			k.blob(hub, Vector3(0.04, 0.04, 0.04), GOLD)
		"baguette":
			k.beam(Vector3(0.6, -0.34, -0.12), Vector3(0.78, 0.6, -0.2), 0.15, c)
			for i in 4:
				k.beam(Vector3(0.62 + i * 0.04, -0.1 + i * 0.18, -0.21), Vector3(0.7 + i * 0.04, -0.02 + i * 0.18, -0.22), 0.04, c.lightened(0.4))
			k.box(Vector3(0.63, -0.3, -0.13), Vector3(0.2, 0.3, 0.2), WHITE)
		"hockey":
			k.beam(Vector3(0.7, -0.52, -0.3), Vector3(0.7, 0.75, 0.24), 0.06, c)
			k.beam(Vector3(0.7, -0.52, -0.3), Vector3(0.7, -0.54, -0.66), 0.1, c.darkened(0.15))
			k.beam(Vector3(0.7, 0.56, 0.16), Vector3(0.7, 0.75, 0.24), 0.075, DARK)
		"maracas":
			for side in [-1.0, 1.0]:
				k.beam(Vector3(side * 0.62, -0.2, -0.2), Vector3(side * 0.74, 0.1, -0.24), 0.05, Color("7a4a2a"))
				k.blob(Vector3(side * 0.78, 0.24, -0.25), Vector3(0.12, 0.15, 0.12), c)
				k.cylinder(Vector3(side * 0.78, 0.22, -0.25), 0.125, 0.125, 0.04, 8, WHITE)
		"teddy":
			var p = Vector3(0.7, -0.2, -0.2)
			k.blob(p, Vector3(0.14, 0.17, 0.12), c)
			k.blob(p + Vector3(0, 0.24, -0.01), Vector3(0.13, 0.12, 0.12), c.lightened(0.05))
			k.blob(p + Vector3(0, 0.21, -0.12), Vector3(0.06, 0.05, 0.04), c.lightened(0.35))
			for side in [-1.0, 1.0]:
				k.blob(p + Vector3(side * 0.1, 0.34, 0), Vector3(0.05, 0.05, 0.04), c.darkened(0.1))
				k.blob(p + Vector3(side * 0.13, 0.05, -0.06), Vector3(0.06, 0.06, 0.07), c)
				k.blob(p + Vector3(side * 0.09, -0.15, -0.08), Vector3(0.07, 0.07, 0.08), c)
				k.blob(p + Vector3(side * 0.045, 0.27, -0.12), Vector3(0.018, 0.022, 0.015), DARK)
			k.blob(p + Vector3(0, 0.1, -0.12), Vector3(0.05, 0.03, 0.03), RED)
		"hearts":
			for p in [Vector3(-0.6, 0.8, -0.1), Vector3(0.56, 0.95, 0.0), Vector3(-0.05, 1.12, 0.1)]:
				for back in [-1.0, 1.0]:
					k.face([p + Vector3(0, -0.13, 0), p + Vector3(0.14, 0.03, 0), p + Vector3(0.09, 0.11, 0), p + Vector3(0, 0.05, 0)], p + Vector3(0, 0, back), c)
					k.face([p + Vector3(0, -0.13, 0), p + Vector3(-0.14, 0.03, 0), p + Vector3(-0.09, 0.11, 0), p + Vector3(0, 0.05, 0)], p + Vector3(0, 0, back), c.lightened(0.1))
		"maple":
			for p in [Vector3(-0.62, 0.7, -0.1), Vector3(0.6, 0.88, 0.05), Vector3(0.0, 1.08, 0.12)]:
				for back in [-1.0, 1.0]:
					for i in 5:
						var a = PI * 0.5 + (i - 2) * 0.82
						k.face([p, p + Vector3(cos(a - 0.28), sin(a - 0.28), 0) * 0.09, p + Vector3(cos(a), sin(a), 0) * (0.18 if i % 2 == 0 else 0.15), p + Vector3(cos(a + 0.28), sin(a + 0.28), 0) * 0.09], p + Vector3(0, 0, back), c if i % 2 else c.lightened(0.1))
				k.beam(p, p + Vector3(0, -0.13, 0), 0.02, c.darkened(0.2))
		"snowflakes":
			for p in [Vector3(-0.64, 0.74, -0.1), Vector3(0.62, 0.9, 0.05), Vector3(0.0, 1.1, 0.12), Vector3(-0.3, 1.0, 0.4)]:
				for i in 3:
					var a = PI * i / 3.0
					var d = Vector3(cos(a), sin(a), 0) * 0.12
					k.beam(p - d, p + d, 0.03, MeshKit.lamp(c))
		_: return false
	return true
