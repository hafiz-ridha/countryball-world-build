class_name FaceLibrary
extends Reference
## Faces of the Countryballs: eyes, brows and cheeks as one mesh for each
## expression, so that a face costs a single draw call. Forward is -Z.

const RADIUS = 0.6
const INK = Color(0.09, 0.09, 0.12)
const EYES = [["round", "Bulat"], ["big", "Besar"], ["tall", "Lonjong"], ["sleepy", "Kalem"], ["sparkle", "Berbinar"], ["dot", "Titik"], ["wide", "Lebar"], ["glance", "Melirik"]]
const BROWS = [["none", "Tanpa Alis"], ["soft", "Lembut"], ["curious", "Penasaran"], ["brave", "Mantap"], ["shy", "Malu"], ["thick", "Tebal"]]
const CHEEKS = [["none", "Polos"], ["blush", "Merona"], ["freckles", "Bintik"], ["star", "Bintang"], ["stripes", "Garis Suporter"]]


static func has(list: Array, id):
	for entry in list:
		if entry[0] == id:
			return true
	return false


## `state` is "open", "happy", "sleep", "sad", "laugh" or "wow".
static func mesh(eyes: String, brows: String, cheeks: String, state: String):
	var key = "%s %s %s %s" % [eyes, brows, cheeks, state]
	if not St.face_library__cache.has(key):
		var k = MeshKit.new()
		match state:
			"happy": _arcs(k, 0.16, 1.0)
			"sleep": _arcs(k, 0.24, -1.0)
			"laugh": _squeezed(k)
			"wow": _wide_open(k)
			_: _open(k, eyes)
		if state == "sad":
			_brow(k, 0.36, 0.56, 0.42, 0.045)
			_brow(k, -0.36, 0.56, 0.42, 0.045)
		elif state == "wow":
			_brow(k, -0.36, 0.78, 0.0, 0.05)
			_brow(k, 0.36, 0.78, 0.0, 0.05)
		elif state != "sleep":
			_brows(k, brows)
		_cheeks(k, cheeks)
		St.face_library__cache[key] = k.commit()
	return St.face_library__cache[key]


static func _open(k, eyes: String):
	for side in [-1.0, 1.0]:
		match eyes:
			"big":
				_disc(k, side * 0.4, 0.2, 0.235, 0.004, INK)
				_disc(k, side * 0.4, 0.2, 0.208, 0.012, Color.white)
				_disc(k, side * 0.36, 0.18, 0.12, 0.02, INK)
				_disc(k, side * 0.36 + 0.07, 0.27, 0.042, 0.028, Color.white)
			"tall":
				_disc(k, side * 0.32, 0.2, 0.15, 0.004, INK, 1.6)
				_disc(k, side * 0.32, 0.2, 0.126, 0.012, Color.white, 1.68)
				_disc(k, side * 0.3, 0.16, 0.072, 0.02, INK, 1.5)
				_disc(k, side * 0.3 + 0.04, 0.25, 0.026, 0.028, Color.white)
			"sleepy":
				_disc(k, side * 0.36, 0.2, 0.185, 0.004, INK)
				_disc(k, side * 0.36, 0.2, 0.16, 0.012, Color.white)
				_disc(k, side * 0.34, 0.13, 0.085, 0.02, INK)
				_lid(k, side * 0.36, 0.2, 0.19, 0.03)
			"sparkle":
				_disc(k, side * 0.37, 0.2, 0.2, 0.004, INK)
				_disc(k, side * 0.37, 0.2, 0.176, 0.012, Color.white)
				_disc(k, side * 0.35, 0.19, 0.125, 0.02, Color("3a2a5a"))
				_disc(k, side * 0.35 + 0.07, 0.29, 0.048, 0.028, Color.white)
				_disc(k, side * 0.35 - 0.07, 0.11, 0.03, 0.028, Color.white)
				_disc(k, side * 0.35 + 0.06, 0.12, 0.018, 0.028, Color("bfe3ff"))
			"dot":
				_disc(k, side * 0.34, 0.2, 0.09, 0.01, INK, 1.35)
				_disc(k, side * 0.34 + 0.04, 0.27, 0.028, 0.02, Color.white)
			"wide":
				_disc(k, side * 0.52, 0.2, 0.18, 0.004, INK)
				_disc(k, side * 0.52, 0.2, 0.155, 0.012, Color.white)
				_disc(k, side * 0.48, 0.18, 0.08, 0.02, INK)
				_disc(k, side * 0.48 + 0.05, 0.25, 0.03, 0.028, Color.white)
			"glance":
				_disc(k, side * 0.36, 0.2, 0.185, 0.004, INK)
				_disc(k, side * 0.36, 0.2, 0.16, 0.012, Color.white)
				_disc(k, side * 0.36 + 0.11, 0.2, 0.085, 0.02, INK)
				_disc(k, side * 0.36 + 0.15, 0.27, 0.028, 0.028, Color.white)
			_:
				_disc(k, side * 0.36, 0.2, 0.185, 0.004, INK)
				_disc(k, side * 0.36, 0.2, 0.16, 0.012, Color.white)
				_disc(k, side * 0.33, 0.18, 0.085, 0.02, INK)
				_disc(k, side * 0.33 + 0.05, 0.25, 0.03, 0.028, Color.white)


static func _brows(k, brows: String):
	match brows:
		"soft":
			_brow(k, -0.37, 0.58, 0.12, 0.035)
			_brow(k, 0.37, 0.58, 0.12, 0.035)
		"curious":
			_brow(k, -0.37, 0.56, -0.1, 0.045)
			_brow(k, 0.37, 0.69, 0.25, 0.045)
		"brave":
			_brow(k, -0.35, 0.54, -0.38, 0.055)
			_brow(k, 0.35, 0.54, -0.38, 0.055)
		"shy":
			_brow(k, -0.37, 0.57, 0.34, 0.032)
			_brow(k, 0.37, 0.57, 0.34, 0.032)
		"thick":
			_brow(k, -0.36, 0.58, -0.08, 0.085)
			_brow(k, 0.36, 0.58, -0.08, 0.085)


static func _cheeks(k, cheeks: String):
	for side in [-1.0, 1.0]:
		match cheeks:
			"blush":
				_disc(k, side * 0.72, -0.12, 0.085, 0.006, Color("f2899a"), 0.72)
			"freckles":
				for i in 3:
					_disc(k, side * (0.6 + i * 0.09), -0.1 - (0.06 if i == 1 else 0.0), 0.018, 0.006, Color("a8683a"))
			"star":
				if side > 0.0:
					var points = []
					for i in 5:
						var a = PI * 0.5 + TAU * i / 5.0
						points.append([0.74 + cos(a) * 0.15, -0.12 + sin(a) * 0.15])
						points.append([0.74 + cos(a + PI / 5.0) * 0.065, -0.12 + sin(a + PI / 5.0) * 0.065])
					for i in 10:
						var j = (i + 1) % 10
						k.face([point(0.74, -0.12, 0.012), point(points[i][0], points[i][1], 0.012), point(points[j][0], points[j][1], 0.012)], Vector3.ZERO, Color("ffd23f"))
			"stripes":
				for i in 2:
					_band(k, side * 0.6, side * 0.86, -0.08 - i * 0.1, 0.05, Color("c8402f") if i == 0 else Color("fbf8f1"))


static func point(yaw: float, pitch: float, out: float):
	return Vector3(sin(yaw) * cos(pitch), sin(pitch), -cos(yaw) * cos(pitch)) * (RADIUS + out)


## Round patch that lies on the ball, `out` above it.
static func _disc(k, yaw: float, pitch: float, radius: float, out: float, color: Color, tall: float = 1.15):
	var c = point(yaw, pitch, 0.0)
	var n = c.normalized()
	var u = Vector3.UP.cross(n).normalized()
	var v = n.cross(u)
	var SIDES: int = 16 if radius > 0.05 else 8
	var middle = n * (RADIUS + out)
	var previous = Vector3.ZERO
	for i in SIDES + 1:
		var a = TAU * i / SIDES
		var rim = (c + u * cos(a) * radius + v * sin(a) * radius * tall).normalized() * (RADIUS + out)
		if i > 0:
			k.face([middle, previous, rim], Vector3.ZERO, color)
		previous = rim


## Upper half of an eye, closed.
static func _lid(k, yaw: float, pitch: float, radius: float, out: float):
	var c = point(yaw, pitch, 0.0)
	var n = c.normalized()
	var u = Vector3.UP.cross(n).normalized()
	var v = n.cross(u)
	var previous = Vector3.ZERO
	var middle = n * (RADIUS + out)
	for i in 9:
		var a = PI * i / 8.0
		var rim = (c + u * cos(a) * radius + v * sin(a) * radius * 1.15).normalized() * (RADIUS + out)
		if i > 0:
			k.face([middle, previous, rim], Vector3.ZERO, Color("4a4038"))
		previous = rim


static func _band(k, from: float, to: float, pitch: float, height: float, color: Color):
	k.face([point(from, pitch, 0.008), point(to, pitch, 0.008), point(to, pitch + height, 0.008), point(from, pitch + height, 0.008)], Vector3.ZERO, color)


## Its outer end hangs lower when `tilt` is positive.
static func _brow(k, yaw: float, pitch: float, tilt: float, thick: float):
	var out = 1.0 if yaw > 0.0 else -1.0
	var previous = Vector3.ZERO
	for i in 4:
		var t = -1.0 + 2.0 * i / 3.0
		var at = point(yaw + t * 0.2, pitch - t * out * tilt * 0.22 + (1.0 - t * t) * 0.03, 0.016)
		if i > 0:
			k.beam(previous, at, thick, INK)
		previous = at


## Eyes pressed together with laughter, and a tear of joy at each side.
static func _squeezed(k):
	for side in [-1.0, 1.0]:
		var tip = point(side * 0.22, 0.2, 0.008)
		k.beam(point(side * 0.52, 0.36, 0.008), tip, 0.055, INK)
		k.beam(tip, point(side * 0.52, 0.06, 0.008), 0.055, INK)
		_disc(k, side * 0.66, 0.08, 0.055, 0.012, Color("8fd3f5"), 1.5)


static func _wide_open(k):
	for side in [-1.0, 1.0]:
		_disc(k, side * 0.38, 0.24, 0.235, 0.004, INK, 1.25)
		_disc(k, side * 0.38, 0.24, 0.21, 0.012, Color.white, 1.28)
		_disc(k, side * 0.38, 0.24, 0.07, 0.02, INK)


static func _arcs(k, pitch: float, direction: float):
	for side in [-0.36, 0.36]:
		var previous = Vector3.ZERO
		for i in 9:
			var t = lerp(-1.0, 1.0, i / 8.0)
			var at = point(side + t * 0.2, pitch + (1.0 - t * t) * 0.17 * direction, 0.006)
			if i > 0:
				k.beam(previous, at, 0.055, INK)
			previous = at
