class_name TravelPicture
extends Control
## The journey from one country to the next, drawn while the next one is read:
## a little plane with the Countryball at the window flies from flag to flag,
## clouds drift by and the globe turns below. All drawn with a few shapes, so
## it stays light. Three screens follow each other during a journey; the clock
## and the way already flown are kept in St, so that nobody sees the change.

const FROM = Vector2(210, 452)
const TO = Vector2(1070, 452)
const HIGH = 118.0
const SKY = [Color("6fbfe4"), Color("cfeefb")]

## How far the journey is, 0 to 1.
var progress: float = 0.0
var words = ""
## No plane: something went wrong and there are only words.
var stopped = false

var _flag
var _old_flag
## This ball never tips, and its face is the plain side of the flag.
var _upright = false
var _font
var _ball = PoolVector2Array()
var _uv = PoolVector2Array()


func setup(country: Dictionary):
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_WIDE)
	_flag = _flag_of(country)
	_upright = JsonData.load_dict(country["config"]).get("rolls", true) == false
	if St.travel_from != "" and St.travel_from != country["id"]:
		for other in Countries.all():
			if other["id"] == St.travel_from:
				_old_flag = _flag_of(other)
	words = U.t("Menuju %s...") % U.t(country["name"])
	_font = U.font(30)
	for i in 24:
		var a = TAU * i / 24.0
		_ball.append(Vector2(cos(a), sin(a)))
		_uv.append(Vector2(0.04, 0.06) if _upright else Vector2(0.5 + cos(a) * 0.36, 0.5 + sin(a) * 0.48))


static func _flag_of(country: Dictionary):
	var config = JsonData.load_dict(country["config"])
	return load(config.get("flag_icon", config["flag"]))


func _process(delta: float):
	# A long step may not make the picture leap.
	var step = min(delta, 0.05)
	St.travel_clock += step
	St.travel_shown = min(move_toward(St.travel_shown, progress, step * (0.25 + (progress - St.travel_shown) * 3.0)), 1.0)
	update()


func _draw():
	var size = rect_size
	draw_polygon(PoolVector2Array([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)]), PoolColorArray([SKY[0], SKY[0], SKY[1], SKY[1]]))
	var t = St.travel_clock
	draw_circle(Vector2(1120, 110), 54 + sin(t * 1.4) * 3.0, Color(1, 0.93, 0.62, 0.5))
	draw_circle(Vector2(1120, 110), 42, Color("ffe08a"))
	for i in 5:
		_cloud(Vector2(wrapf(i * 310.0 - t * (18.0 + i * 7.0), -140, size.x + 140), 90 + (i * 97) % 210), 0.6 + (i % 3) * 0.2, 0.75)
	_globe(Vector2(size.x * 0.5, 1330), 760.0, t)
	if not stopped:
		_journey(t)
	for i in 3:
		_cloud(Vector2(wrapf(i * 520.0 + 200 - t * (60.0 + i * 16.0), -200, size.x + 200), 560 + i * 34), 1.15, 0.92)
	var width = _font.get_string_size(words).x
	var at = Vector2((size.x - width) * 0.5, 196)
	draw_style_box(UiTheme.box(U.alpha(UiTheme.CREAM, 0.94), 18, 0), Rect2(at + Vector2(-28, -42), Vector2(width + 56, 60)))
	draw_string(_font, at, words, UiTheme.INK)


func _cloud(at: Vector2, size: float, strength: float):
	var paint = Color(1, 1, 1, strength)
	for puff in [[-46, 6, 26], [-16, -8, 36], [22, -2, 32], [52, 8, 22]]:
		draw_circle(at + Vector2(puff[0], puff[1]) * size, puff[2] * size, paint)


## Land and sea that turn slowly; the land is a row of soft blots.
func _globe(middle: Vector2, radius: float, t: float):
	_disc(middle, radius + 16, Color(1, 1, 1, 0.35))
	_disc(middle, radius, Color("4aa6d6"))
	for i in 16:
		var a = wrapf(i * TAU / 16.0 - t * 0.06, -PI, PI)
		if abs(a) > 1.1:
			continue
		var out = Vector2(sin(a), -cos(a))
		var along = Vector2(cos(a), sin(a))
		var paint = [Color("7cc05e"), Color("93cc6b"), Color("d9c98a"), Color("6fb457")][(i * 7) % 4]
		var deep = 46.0 + (i * 37) % 70
		for blot in [[0.0, 0.0, 44.0], [48.0, 14.0, 32.0], [-44.0, 20.0, 34.0]]:
			draw_circle(middle + out * (radius - deep - blot[1]) + along * blot[0], blot[2] * (0.75 + (i % 3) * 0.2), paint)


## A large circle with an edge that is really round.
func _disc(middle: Vector2, radius: float, paint: Color):
	var cap = PoolVector2Array()
	for i in 49:
		var a = lerp(-1.15, 1.15, i / 48.0)
		cap.append(middle + Vector2(sin(a), -cos(a)) * radius)
	draw_colored_polygon(cap, paint)


func _way(x: float):
	return FROM.linear_interpolate(TO, x) - Vector2(0, sin(x * PI) * HIGH)


func _journey(t: float):
	var here = clamp(St.travel_shown, 0.0, 1.0)
	for i in 31:
		var x = i / 30.0
		draw_circle(_way(x), 5.0 if x <= here else 4.0, UiTheme.ACCENT if x <= here else Color(1, 1, 1, 0.8))
	_plaque(FROM + Vector2(-50, 0), _old_flag, 1.0)
	_plaque(TO + Vector2(50, 0), _flag, 1.0 + sin(t * 3.0) * 0.05)
	var at = _way(here) + Vector2(0, sin(t * 2.6) * 6.0 - 26.0)
	var ahead = _way(min(here + 0.02, 1.0)) - _way(max(here - 0.02, 0.0))
	_plane(at, clamp(ahead.angle(), -0.45, 0.45) + sin(t * 1.7) * 0.03, t)


func _plaque(at: Vector2, flag, size: float):
	draw_line(at + Vector2(0, 28), at + Vector2(0, 62), UiTheme.INK, 5.0)
	if flag == null:
		draw_circle(at, 17, UiTheme.INK)
		draw_circle(at, 13, UiTheme.CREAM)
		return
	var box = Vector2(84, 56) * size
	draw_rect(Rect2(at - box * 0.5 - Vector2.ONE * 4, box + Vector2.ONE * 8), UiTheme.INK)
	draw_texture_rect(flag, Rect2(at - box * 0.5, box), false)


func _plane(at: Vector2, angle: float, t: float):
	draw_set_transform(at, angle, Vector2.ONE * 1.15)
	var ink = UiTheme.INK
	# Puffs behind the tail.
	for i in 4:
		var age = fmod(t * 1.6 + i * 0.25, 1.0)
		draw_circle(Vector2(-82 - age * 62, 4 + sin(i * 2.0) * 4), 5 + age * 9, Color(1, 1, 1, 0.75 * (1.0 - age)))
	var tail = [Vector2(-72, -4), Vector2(-88, -44), Vector2(-64, -44), Vector2(-40, -14)]
	_shape(tail, UiTheme.ACCENT, ink)
	var body = []
	for i in 28:
		var a = TAU * i / 28.0
		body.append(Vector2(cos(a) * (82 if cos(a) < 0 else 74), sin(a) * 27))
	_shape(body, Color("fffaf0"), ink)
	draw_line(Vector2(-70, 12), Vector2(66, 12), UiTheme.ACCENT, 5.0)
	# The traveller looks out of the big window.
	var seat = Vector2(26, -20 + sin(t * 5.0) * 1.5)
	draw_circle(seat, 27, ink)
	var rim = PoolVector2Array()
	for point in _ball:
		rim.append(seat + point * 24.0)
	if _upright:
		draw_set_transform(at + seat.rotated(angle) * 1.15 - seat * 1.15, 0.0, Vector2.ONE * 1.15)
	draw_polygon(rim, PoolColorArray([Color.white]), _uv, _flag)
	var blink = fmod(t, 3.2) < 0.14
	for x in [3.0, 15.0]:
		var eye = seat + Vector2(x, -3)
		if blink:
			draw_line(eye + Vector2(-5, 0), eye + Vector2(5, 0), ink, 2.5)
		else:
			draw_circle(eye, 7.0, ink)
			draw_circle(eye, 5.6, Color.white)
			draw_circle(eye + Vector2(1.6, 0.4), 2.7, ink)
	draw_set_transform(at, angle, Vector2.ONE * 1.15)
	for i in 3:
		draw_circle(Vector2(-54 + i * 17, -6), 5.0, Color("7fc4e4"))
	_shape([Vector2(-18, 8), Vector2(18, 8), Vector2(-20, 46), Vector2(-42, 46)], Color("e4572e").lightened(0.1), ink)
	# The propeller.
	var blade = abs(sin(t * 31.0)) * 30.0 + 5.0
	draw_line(Vector2(77, -blade), Vector2(77, blade), Color(0.23, 0.18, 0.16, 0.65), 5.0)
	draw_circle(Vector2(76, 0), 6.0, ink)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _shape(points: Array, paint: Color, ink: Color):
	var outline = PoolVector2Array(points)
	draw_colored_polygon(outline, paint)
	outline.append(points[0])
	draw_polyline(outline, ink, 3.5, true)
