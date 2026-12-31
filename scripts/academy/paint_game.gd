class_name PaintGame
extends HBoxContainer
## A sheet of squares to paint on, alone or along a dotted picture. The last
## drawing is kept and hangs in the school.

signal finished(slips)
signal sound(name)

const WIDE = 24
const HIGH = 16
const TONES = ["ffffff", "3b2f2a", "e8574a", "f58a1f", "ffd21f", "6fb84a", "4f9fd0", "2f4fa0", "a878d8", "f79ab0", "b9804f", "a8a8a8"]
## Drawn along the edge only; the child fills in the colours.
const HELP = {
	"Bebas": [], "Rumahku": [[4, 7, 12, 1], [12, 1, 20, 7], [4, 7, 20, 7], [5, 7, 5, 15], [19, 7, 19, 15], [5, 15, 19, 15], [10, 10, 10, 15], [13, 10, 13, 15], [10, 10, 13, 10]],
	"Ikan": [[4, 8, 9, 3], [9, 3, 14, 4], [14, 4, 17, 8], [17, 8, 14, 12], [14, 12, 9, 13], [9, 13, 4, 8], [17, 8, 21, 4], [21, 4, 21, 12], [21, 12, 17, 8], [7, 7, 7, 7]],
	"Bunga": [[12, 9, 12, 15], [9, 4, 9, 7], [15, 4, 15, 7], [10, 3, 11, 2], [13, 2, 14, 3], [10, 8, 11, 9], [13, 9, 14, 8], [11, 5, 13, 5], [11, 6, 13, 6], [8, 12, 11, 13], [13, 13, 16, 12]],
	"Bola": [[9, 2, 14, 2], [9, 13, 14, 13], [6, 5, 6, 10], [17, 5, 17, 10], [7, 4, 8, 3], [15, 3, 16, 4], [7, 11, 8, 12], [15, 12, 16, 11], [9, 6, 9, 7], [14, 6, 14, 7]]}

var cells = ""
var tone: int = 2
var cursor = Vector2(12, 8)
var sheet
var done_button

var _guide = {}
var _swatches = []
var _texture = ImageTexture.new()
var _image = Image.new()
var _held = false
var _step_in = 0.0
var _painted = 0


static func kept():
	var value = SaveManager.load_settings().get("academy_art")
	return value if typeof(value) == TYPE_STRING and value.length() == WIDE * HIGH else ""


## The drawing as a picture, or null when there is none.
static func picture_of(kept_cells: String):
	if kept_cells == "":
		return null
	var image = Image.new()
	image.create(WIDE * 4, HIGH * 4, false, Image.FORMAT_RGB8)
	image.lock()
	for y in HIGH * 4:
		for x in WIDE * 4:
			image.set_pixel(x, y, Color(TONES[U.clampi("0123456789ab".find(kept_cells[y / 4 * WIDE + x / 4]), 0, 11)]))
	image.unlock()
	var texture = ImageTexture.new()
	texture.create_from_image(image, 0)
	return texture


func setup(_lesson: Dictionary, _level: int):
	cells = kept()
	if cells == "":
		cells = "0".repeat(WIDE * HIGH)


func _ready():
	add_constant_override("separation", 14)
	alignment = ALIGN_CENTER
	sheet = Control.new()
	sheet.rect_min_size = Vector2(WIDE, HIGH) * 32.0
	sheet.focus_mode = Control.FOCUS_ALL
	sheet.connect("draw", self, "_paint_sheet")
	sheet.connect("gui_input", self, "_on_sheet")
	sheet.connect("focus_entered", sheet, "update")
	sheet.connect("focus_exited", sheet, "update")
	add_child(sheet)
	var side = VBoxContainer.new()
	side.add_constant_override("separation", 8)
	side.rect_min_size.x = 260
	add_child(side)
	var signs = HBoxContainer.new()
	side.add_child(signs)
	signs.add_child(UiTheme.pad_sign("LB"))
	signs.add_child(UiTheme.label(U.t("Warna"), 20))
	signs.add_child(UiTheme.pad_sign("RB"))
	var palette = GridContainer.new()
	palette.columns = 4
	side.add_child(palette)
	for i in TONES.size():
		var swatch = Button.new()
		swatch.rect_min_size = Vector2(58, 48)
		swatch.focus_mode = Control.FOCUS_NONE
		swatch.connect("pressed", self, "use", [i])
		palette.add_child(swatch)
		_swatches.append(swatch)
	side.add_child(UiTheme.label(U.t("Contoh garis"), 18))
	var shapes = GridContainer.new()
	shapes.columns = 2
	side.add_child(shapes)
	for name_now in HELP:
		var button = UiTheme.button(name_now, Cb.new(self, "guide", [name_now]))
		button.rect_min_size = Vector2(122, 42)
		shapes.add_child(button)
	var clean = UiTheme.button("Kertas baru", Cb.new(self, "clear"))
	clean.rect_min_size.y = 44
	side.add_child(clean)
	done_button = UiTheme.button("Pajang gambarnya", Cb.new(self, "_done"))
	done_button.rect_min_size.y = 56
	done_button.add_stylebox_override("normal", UiTheme.box(Color("8fd070"), 14, 8))
	side.add_child(done_button)
	for button in U.buttons(side):
		if button.focus_mode != Control.FOCUS_NONE:
			button.focus_neighbour_left = button.get_path_to(sheet)
	use(tone)
	_refresh()


func focus_first():
	sheet.grab_focus()


func use(i: int):
	tone = i
	for k in _swatches.size():
		for state in ["normal", "hover", "pressed"]:
			var box = UiTheme.box(Color(TONES[k]), 10, 4)
			box.border_color = UiTheme.FOCUS if k == tone else Color("b8a888")
			box.set_border_width_all(6 if k == tone else 2)
			_swatches[k].add_stylebox_override(state, box)
	if sheet != null:
		sheet.update()


func guide(name_now: String):
	_guide = {}
	for line in HELP[name_now]:
		var from = Vector2(line[0], line[1])
		var to = Vector2(line[2], line[3])
		var steps = int(max(max(abs(to.x - from.x), abs(to.y - from.y)), 1))
		for i in steps + 1:
			_guide[(from.linear_interpolate(to, i / float(steps))).round()] = true
	sheet.update()
	sheet.grab_focus()


func clear():
	cells = "0".repeat(WIDE * HIGH)
	_refresh()


func dab(at: Vector2):
	if at.x < 0 or at.y < 0 or at.x >= WIDE or at.y >= HIGH:
		return
	var i = int(at.y) * WIDE + int(at.x)
	var mark = "0123456789ab"[tone]
	if cells[i] != mark:
		cells[i] = mark
		_painted += 1
		_refresh()


func _refresh():
	_image.create(WIDE, HIGH, false, Image.FORMAT_RGB8)
	_image.lock()
	for i in cells.length():
		_image.set_pixel(i % WIDE, i / WIDE, Color(TONES[U.clampi("0123456789ab".find(cells[i]), 0, 11)]))
	_image.unlock()
	_texture.create_from_image(_image, 0)
	if sheet != null:
		sheet.update()


func _paint_sheet():
	var size = sheet.rect_size / Vector2(WIDE, HIGH)
	sheet.draw_texture_rect(_texture, Rect2(Vector2.ZERO, sheet.rect_size), false)
	for x in WIDE + 1:
		sheet.draw_line(Vector2(x * size.x, 0), Vector2(x * size.x, sheet.rect_size.y), Color(0, 0, 0, 0.08))
	for y in HIGH + 1:
		sheet.draw_line(Vector2(0, y * size.y), Vector2(sheet.rect_size.x, y * size.y), Color(0, 0, 0, 0.08))
	for at in _guide:
		sheet.draw_circle((at + Vector2.ONE * 0.5) * size, 5.0, Color(0.35, 0.3, 0.3, 0.55))
	sheet.draw_rect(Rect2(Vector2.ZERO, sheet.rect_size), LearnPicture.INK, false, 3.0)
	if sheet.has_focus():
		var box = Rect2(cursor * size, size).grow(3)
		sheet.draw_rect(box, Color(TONES[tone]))
		sheet.draw_rect(box, UiTheme.FOCUS, false, 5.0)


func _on_sheet(event):
	if event is InputEventMouseButton and event.button_index == BUTTON_LEFT:
		_held = event.pressed
		if _held:
			cursor = _cell_at(event.position)
			dab(cursor)
	elif event is InputEventMouseMotion and _held and Input.get_mouse_button_mask() & 1:
		cursor = _cell_at(event.position)
		dab(cursor)
	else:
		for way in [["ui_left", Vector2(-1, 0)], ["ui_right", Vector2(1, 0)], ["ui_up", Vector2(0, -1)], ["ui_down", Vector2(0, 1)]]:
			if event.is_action_pressed(way[0], true):
				# Out at the right side to the buttons.
				if way[0] == "ui_right" and cursor.x >= WIDE - 1:
					return
				sheet.accept_event()
				_move(way[1])
				return
		if event.is_action_pressed("ui_accept"):
			sheet.accept_event()
			dab(cursor)


func _cell_at(at: Vector2):
	var cell = (at / sheet.rect_size * Vector2(WIDE, HIGH)).floor()
	return Vector2(clamp(cell.x, 0, WIDE - 1), clamp(cell.y, 0, HIGH - 1))


func _move(way: Vector2):
	cursor = Vector2(clamp(cursor.x + way.x, 0, WIDE - 1), clamp(cursor.y + way.y, 0, HIGH - 1))
	if Input.is_action_pressed("ui_accept"):
		dab(cursor)
	sheet.update()


## Holding a direction keeps moving, also on a controller.
func _process(delta: float):
	if not sheet.has_focus():
		_step_in = 0.35
		return
	for way in [["ui_left", Vector2(-1, 0)], ["ui_right", Vector2(1, 0)], ["ui_up", Vector2(0, -1)], ["ui_down", Vector2(0, 1)]]:
		if Input.is_action_pressed(way[0]):
			_step_in -= delta
			if _step_in <= 0.0:
				_step_in = 0.09
				_move(way[1])
			return
	_step_in = 0.35


func _input(event):
	for step in [["menu_prev", -1], ["menu_next", 1]]:
		if event.is_action_pressed(step[0]):
			get_tree().set_input_as_handled()
			use(posmod(tone + step[1], TONES.size()))
			return


func _done():
	SaveManager.set_setting("academy_art", cells)
	emit_signal("finished", 0 if _painted > 15 else 2)
