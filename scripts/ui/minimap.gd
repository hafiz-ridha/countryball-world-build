class_name Minimap
extends Control
## The map of the country in the corner, drawn on an old sheet of paper with ink
## and a little water colour: north is up, the ball in the middle.
## Three sizes: small, large with the names of places, and folded to a button.
## The land is painted once, a few rows per frame; the town again after every
## change. Everything that moves is drawn on top.

const SMALL = Vector2(196, 196)
const LARGE = Vector2(600, 450)
const TOP = 84.0
const RIM = 11.0
## Pixels per metre in the small map.
const ZOOM = 2.1
## Metres per point of the painted land.
const CELL = 1.25
## Time for painting in one frame, in microseconds.
const PAINT_USEC = 3500
const STATES = ["small", "large", "folded"]
## What a child may want to find; the first one of each kind is shown.
const PLACES = ["station", "airport_terminal", "ferry_terminal", "subway_entrance", "helipad", "stadium", "football_pitch", "mosque", "masjid", "school", "library", "museum", "playground", "hospital", "police_station", "fire_station",
		"mall", "market_hall", "night_market", "restaurant", "fishing_pond", "camping", "festival_ground", "ferris_wheel", "trampoline", "kite_stand", "garden_plot", "race_gate"]
const PAPER = Color("efdfb6")
const SEA = Color("bfd3c6")
const SEPIA = Color("6b4a2c")

var world
var state = "small"
var _land
var _town
var _image
var _row: int = 0
## Heights of the row before.
var _above = []
var _dirty = true
var _wait: float = 0.0
var _marks = []
var _button
var _fold
var _ink = SEPIA.darkened(0.25)
var _sheet = PoolVector2Array()
var _sheet_size = Vector2.ZERO
var _origin = Vector2.ZERO
var _span = Vector2.ONE


func _init(new_world):
	world = new_world


func _ready():
	mouse_filter = Control.MOUSE_FILTER_STOP
	rect_clip_content = false
	_fold = _corner("Kecilkan peta", "fold")
	_button = _corner("Peta", "unfold")
	var saved = SaveManager.load_settings().get("minimap", "small")
	state = saved if saved in STATES else "small"
	# Everything of the map stays inside its frame.
	set_state(state, false)


func _corner(words: String, action: String):
	var button = Button.new()
	button.icon = UiTheme.icon_for(words)
	button.focus_mode = Control.FOCUS_NONE
	button.hint_tooltip = U.t(words)
	button.connect("pressed", self, "_on_corner", [action])
	add_child(button)
	return button


func _on_corner(action: String):
	set_state("folded" if action == "fold" else "small")


func _on_changed():
	_dirty = true
	_wait = 0.4


## Small, then large, then folded, then small again.
func next():
	set_state(STATES[(STATES.find(state) + 1) % STATES.size()])


func set_state(value: String, keep = true):
	state = value
	var size = LARGE if state == "large" else SMALL
	_fold.visible = state != "folded"
	_button.visible = state == "folded"
	if state == "folded":
		size = Vector2(46, 42)
	rect_size = size
	rect_position = Vector2(1280 - 20 - size.x, TOP)
	_fold.rect_position = Vector2(size.x - 48, 10)
	_button.rect_position = Vector2.ZERO
	_name_button()
	if keep:
		SaveManager.set_setting("minimap", state)
	update()


func _name_button():
	_button.text = U.t("Peta") + " " + (GameInput.sign_of("R3").replace("Tekan stik kanan", "R3") if GameInput.using_gamepad else "" if GameInput.touching else "[%s]" % GameInput.key_of("map"))
	_button.rect_size = Vector2.ZERO
	if state == "folded":
		yield(get_tree(), "idle_frame")
		_button.rect_position = Vector2(rect_size.x - _button.rect_size.x, 0)


func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == BUTTON_LEFT and state != "folded":
		set_state("small" if state == "large" else "large")
		accept_event()


func _process(delta: float):
	if not world._built:
		return
	if not world.objects.is_connected("changed", self, "_on_changed"):
		world.objects.connect("changed", self, "_on_changed")
	# Out of the way of the building panel and of the instruments in a cabin.
	visible = not (world.building and state == "large")
	if state == "folded" or not is_visible_in_tree():
		return
	if _land == null:
		_paint_land()
	_wait -= delta
	if _dirty and _wait <= 0.0:
		_dirty = false
		_paint_town()
	update()


# --- Painting --------------------------------------------------------------------

func _paint_land():
	if _image == null:
		var all = world.terrain.whole()
		_origin = all.position
		_span = all.size
		_image = Image.new()
		_image.create(int(_span.x / CELL), int(_span.y / CELL), false, Image.FORMAT_RGBA8)
		_row = 0
	var level = float(world.config["water_level"])
	var ink = SEPIA
	var began = OS.get_ticks_usec()
	_image.lock()
	while _row < _image.get_height() and OS.get_ticks_usec() - began < PAINT_USEC:
		var z = _origin.y + (_row + 0.5) * CELL
		var left = world.terrain.height_at(_origin.x - CELL * 0.5, z)
		var above = _above
		_above = []
		for i in _image.get_width():
			var x = _origin.x + (i + 0.5) * CELL
			var y = world.terrain.height_at(x, z)
			var up = above[i] if not above.empty() else y
			_above.append(y)
			var paint = SEA
			if (y > level) != (left > level) or (y > level) != (up > level):
				paint = SEA.linear_interpolate(ink, 0.85)  # the coast
			elif y > level:
				# Thin colour that lets the paper through.
				paint = PAPER.linear_interpolate(world.terrain._color(Vector3(x, y, z), clamp(abs(y - left) * 0.4, 0.0, 1.0)), 0.36)
				var slope = (y - left) + (y - up)
				paint = paint.lightened(clamp(slope * 0.05, 0.0, 0.2)) if slope > 0.0 else paint.darkened(clamp(-slope * 0.06, 0.0, 0.28))
				if y > 1.5 and (int(y / 4.0) != int(left / 4.0) or int(y / 4.0) != int(up / 4.0)):
					paint = paint.linear_interpolate(ink, 0.32)  # a contour
			elif _row % 9 == (i / 7) % 3 and (i + _row * 5) % 14 < 7:
				paint = SEA.linear_interpolate(ink, 0.2)  # strokes for waves
			# The grain of the paper.
			paint = paint.darkened(float((i * 73 + _row * 151 + i * _row * 7) % 17) * 0.0028)
			paint.a = 1.0
			_image.set_pixel(i, _row, paint)
			left = y
		_row += 1
	_image.unlock()
	if _row >= _image.get_height():
		_land = ImageTexture.new()
		_land.create_from_image(_image, Texture.FLAG_FILTER)
		_image = null


func _paint_town():
	var area = world.objects.build_area.merge(world.objects.spare_area)
	var image = Image.new()
	image.create(int(area.size.x) * 2, int(area.size.y) * 2, false, Image.FORMAT_RGBA8)
	image.fill(Color(0, 0, 0, 0))
	var catalog = world.objects.catalog
	var later = []
	var streets = []
	var rails = []
	var trees = []
	var found = {}
	_marks = []
	for uid in world.objects.objects:
		var state_now = world.objects.objects[uid].state
		var id = state_now["item"]
		var item = catalog.items[id]
		var at = JsonData.to_vec3(state_now["position"])
		var size = catalog.footprint(id)
		if int(round(float(state_now["rotation"]) / 90.0)) % 2 != 0:
			size = Vector2(size.y, size.x)
		var box = Rect2((Vector2(at.x, at.z) - size * 0.5 - area.position) * 2.0, size * 2.0)
		var kind = item.get("category", "")
		if kind == "road" and size.x * size.y >= 8.0:
			streets.append(box)
		elif id in ["rail", "rail_curve"]:
			rails.append([box, size])
		elif size.x * size.y >= 9.0 and not kind in ["nature", "decor", "utility"] or world.landmarks.is_landmark(id):
			var paint = Color(item["colors"][posmod(int(state_now["color"]), item["colors"].size())])
			later.append([box.grow(-0.5), SEPIA])
			later.append([box.grow(-1.5), PAPER.linear_interpolate(paint, 0.5)])
		elif kind == "nature" and size.x * size.y >= 1.0:
			trees.append(box)
		if world.landmarks.is_landmark(id):
			_marks.push_front({"at": Vector2(at.x, at.z), "name": world.landmarks.definition["name"], "landmark": true, "icon": UiTheme.icon_for("Belajar bermain")})
		elif id in PLACES and not found.has(id):
			found[id] = true
			_marks.append({"at": Vector2(at.x, at.z), "name": item["name"], "landmark": false, "icon": ItemIcons.of(world.config["id"], id)})
	_marks.append({"at": SpareLand.AREA.get_center(), "name": "Lahan kosong", "landmark": false, "icon": UiTheme.icon_for("Lahan kosong")})
	# Ink first, then the light of the road in it, so that crossings stay open.
	for box in streets:
		image.fill_rect(box.grow(1.0), SEPIA.lightened(0.15))
	for box in streets:
		image.fill_rect(box, Color("fbf1d3"))
	for rail in rails:
		var along_x = rail[1].x > rail[1].y
		var middle = rail[0].get_center()
		image.fill_rect(Rect2(rail[0].position.x, middle.y - 0.5, rail[0].size.x, 1) if along_x else Rect2(middle.x - 0.5, rail[0].position.y, 1, rail[0].size.y), SEPIA)
		image.fill_rect(Rect2(middle.x, middle.y - 2, 1, 5) if along_x else Rect2(middle.x - 2, middle.y, 5, 1), SEPIA)
	for box in trees:
		var middle = box.get_center().floor()
		image.fill_rect(Rect2(middle - Vector2(1, 1), Vector2(3, 2)), Color("8f9a5c"))
		image.fill_rect(Rect2(middle + Vector2(0, 1), Vector2(1, 1)), SEPIA)
	for entry in later:
		image.fill_rect(entry[0], entry[1])
	if _town == null:
		_town = ImageTexture.new()
	_town.create_from_image(image, Texture.FLAG_FILTER)


# --- Drawing ---------------------------------------------------------------------

## The spot in the middle of the map and its pixels per metre.
func _view():
	var inside = Rect2(Vector2.ZERO, rect_size - Vector2.ONE * RIM * 2.0)
	if state == "large":
		# The town with its edge; whoever walks further out takes it along.
		var town = world.objects.build_area.grow(11)
		var zoom = min(inside.size.x / town.size.x, inside.size.y / town.size.y)
		var seen = inside.size / zoom * 0.5 - Vector2.ONE * 8.0
		var here = world.player.global_translation
		var middle = town.get_center()
		middle.x += here.x - clamp(here.x, middle.x - seen.x, middle.x + seen.x)
		middle.y += here.z - clamp(here.z, middle.y - seen.y, middle.y + seen.y)
		return [middle, zoom]
	var eye = world.camera_rig.global_translation if world.building else world.player.global_translation
	return [Vector2(eye.x, eye.z), ZOOM]


func _put(texture, area: Rect2, view, inside: Rect2):
	# Only the part that fits in the frame.
	var on_map = Rect2(inside.get_center() + (area.position - view[0]) * view[1], area.size * view[1])
	var seen = on_map.clip(inside)
	if seen.size.x < 1.0 or seen.size.y < 1.0:
		return
	var scale = texture.get_size() / on_map.size
	draw_texture_rect_region(texture, seen, Rect2((seen.position - on_map.position) * scale, seen.size * scale))


func _draw():
	if state == "folded" or not world._built:
		return
	if _sheet_size != rect_size:
		_cut_sheet()
	var frame = Rect2(Vector2.ZERO, rect_size)
	draw_set_transform(Vector2(3, 5), 0.0, Vector2.ONE)
	draw_colored_polygon(_sheet, Color(0.2, 0.13, 0.08, 0.35))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_colored_polygon(_sheet, Color("d9bd84"))
	var edge = _sheet
	edge.append(edge[0])
	draw_polyline(edge, Color("a9834e"), 2.0, true)
	var inside = frame.grow(-RIM)
	draw_rect(inside, SEA)
	if _land == null:
		return
	var view = _view()
	_put(_land, Rect2(_origin, _span), view, inside)
	if _town != null:
		_put(_town, world.objects.build_area.merge(world.objects.spare_area), view, inside)
	var font = U.font(13)
	var large = state == "large"
	var taken = []
	for mark in _marks:
		var spot = _spot(mark["at"], view, inside)
		var half = 13.0 if large else 11.0
		var there = inside.grow(-half).has_point(spot)
		if not there:
			if not mark["landmark"]:
				continue
			spot = _to_rim(spot, inside.grow(-half))
		draw_circle(spot, half + 1.5, UiTheme.ACCENT if mark["landmark"] else _ink)
		draw_circle(spot, half, Color("fff6dd"))
		if mark["icon"] != null:
			var wide = Vector2(half * 1.75, half * 1.75 * (1.0 if mark["landmark"] else 0.75))
			draw_texture_rect(mark["icon"], Rect2(spot - wide * 0.5, wide), false, UiTheme.ACCENT if mark["landmark"] else Color.white)
		if large:
			var words = U.t(mark["name"])
			var size = font.get_string_size(words)
			var plate = Rect2(spot + Vector2(-size.x * 0.5 - 4, half + 2), size + Vector2(8, 1))
			plate.position.x = clamp(plate.position.x, inside.position.x, inside.end.x - plate.size.x)
			var free = plate.end.y < inside.end.y
			for other in taken:
				free = free and not other.intersects(plate)
			if free:
				taken.append(plate)
				draw_rect(plate, U.alpha(PAPER, 0.92))
				draw_string(font, plate.position + Vector2(4, font.get_ascent()), words, _ink)
	for car in world.traffic.vehicles:
		if is_instance_valid(car):
			_dot(car.global_translation, view, inside, 2.4, Color("f3c14b"))
	for brain in world.npcs.brains:
		_dot(brain.character.global_translation, view, inside, 3.0, Color("ffffff"))
	for train in world.traffic.trains:
		_dot(train.nose().origin if typeof(train.nose()) == TYPE_TRANSFORM else train.nose(), view, inside, 4.0, Color("d8473b"))
	if world.player2 != null:
		_dot(world.player2.global_translation, view, inside, 5.5, Color("2f6fae"))
	if world.shared != null and world.shared.friend != null and is_instance_valid(world.shared.friend):
		_dot(world.shared.friend.global_translation, view, inside, 5.5, Color("2f6fae"), true)
	_crease(inside)
	# The player: an arrow the way the camera looks.
	var here = world.player.global_translation
	var spot = _spot(Vector2(here.x, here.z), view, inside)
	if not inside.grow(-9).has_point(spot):
		spot = _to_rim(spot, inside.grow(-9))
	var yaw = -world.camera_rig.yaw
	var arrow = PoolVector2Array()
	for point in [Vector2(0, -11), Vector2(8, 8), Vector2(0, 4), Vector2(-8, 8)]:
		arrow.append(spot + point.rotated(yaw))
	draw_colored_polygon(arrow, UiTheme.ACCENT)
	arrow.append(arrow[0])
	draw_polyline(arrow, Color.white, 2.0, true)
	_rose(inside.end - Vector2(24, 24), 15.0)
	var sign_now = GameInput.sign_of("R3").replace("Tekan stik kanan", "R3") if GameInput.using_gamepad else "" if GameInput.touching else "[%s]" % GameInput.key_of("map")
	if sign_now != "":
		draw_string(U.font(14), Vector2(inside.position.x + 8, inside.end.y - 8), sign_now, _ink)


## The sheet with its uneven, worn edge.
func _cut_sheet():
	_sheet_size = rect_size
	var rng = RandomNumberGenerator.new()
	rng.seed = 9
	_sheet = PoolVector2Array()
	var corners = [Vector2.ZERO, Vector2(rect_size.x, 0), rect_size, Vector2(0, rect_size.y)]
	for side in 4:
		var from = corners[side]
		var to = corners[(side + 1) % 4]
		var inward = (to - from).normalized().rotated(PI * 0.5)
		var steps = int(from.distance_to(to) / 15.0)
		for i in steps:
			var deep = rng.randf_range(0.0, 3.2)
			if i % 9 == 5:
				deep += 3.0  # a small tear
			_sheet.append(from.linear_interpolate(to, i / float(steps)) + inward * (deep + (3.0 if i == 0 else 0.0)))


## Where the sheet was folded, and the ink line round the picture.
func _crease(inside: Rect2):
	for part in [1.0 / 3.0, 2.0 / 3.0]:
		var x = round(inside.position.x + inside.size.x * part)
		draw_line(Vector2(x, inside.position.y), Vector2(x, inside.end.y), Color(0.35, 0.24, 0.13, 0.16), 2.0)
		draw_line(Vector2(x + 2, inside.position.y), Vector2(x + 2, inside.end.y), Color(1, 0.98, 0.9, 0.3), 1.5)
	var y = round(inside.get_center().y)
	draw_line(Vector2(inside.position.x, y), Vector2(inside.end.x, y), Color(0.35, 0.24, 0.13, 0.16), 2.0)
	draw_line(Vector2(inside.position.x, y + 2), Vector2(inside.end.x, y + 2), Color(1, 0.98, 0.9, 0.3), 1.5)
	draw_rect(inside, SEPIA, false, 2.0)
	draw_rect(inside.grow(-4), Color(SEPIA.r, SEPIA.g, SEPIA.b, 0.45), false, 1.0)


func _rose(at: Vector2, size: float):
	draw_circle(at, size + 3, U.alpha(PAPER, 0.85))
	for i in 8:
		var a = i * TAU / 8.0
		var long = size if i % 2 == 0 else size * 0.6
		var tip = at + Vector2(sin(a), -cos(a)) * long
		var flank = Vector2(cos(a), sin(a)) * size * 0.2
		draw_colored_polygon(PoolVector2Array([tip, at + flank, at - flank]), UiTheme.ACCENT if i == 0 else _ink)
	draw_string(U.font(13), at + Vector2(-5, -size - 3), U.t("U"), _ink)


func _spot(at: Vector2, view, inside: Rect2):
	return inside.get_center() + (at - view[0]) * view[1]


func _to_rim(spot: Vector2, inside: Rect2):
	var way = spot - inside.get_center()
	var half = inside.size * 0.5
	return inside.get_center() + way * min(half.x / max(abs(way.x), 0.01), half.y / max(abs(way.y), 0.01))


func _dot(at: Vector3, view, inside: Rect2, size: float, paint: Color, at_rim = false):
	var spot = _spot(Vector2(at.x, at.z), view, inside)
	if not inside.grow(-size).has_point(spot):
		if not at_rim:
			return
		spot = _to_rim(spot, inside.grow(-size))
	draw_circle(spot, size + 1.2, _ink)
	draw_circle(spot, size, paint)
