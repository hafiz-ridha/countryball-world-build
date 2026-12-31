class_name QuizGame
extends VBoxContainer
## A picture, a question and three or four answers. A wrong answer only goes
## grey, and one tries again.

signal finished(slips)
signal sound(name)

var rounds = []
var now: int = 0
var slips: int = 0
var tiles = []
var next_button

var _count
var _ask
var _show
var _row
var _why


func setup(lesson: Dictionary, level: int):
	rounds = QuestionMaker.rounds(lesson, level)


func _ready():
	add_constant_override("separation", 10)
	alignment = ALIGN_CENTER
	_count = Steps.new()
	add_child(_count)
	_ask = UiTheme.label("", 25)
	_ask.align = Label.ALIGN_CENTER
	_ask.autowrap = true
	_ask.rect_min_size = Vector2(1080, 0)
	add_child(_ask)
	_show = LearnPicture.new("", Vector2(560, 190))
	_show.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(_show)
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGN_CENTER
	_row.add_constant_override("separation", 14)
	add_child(_row)
	_why = UiTheme.label("", 21, Color("3f7f3a"))
	_why.align = Label.ALIGN_CENTER
	_why.autowrap = true
	_why.rect_min_size = Vector2(1080, 34)
	add_child(_why)
	next_button = UiTheme.button("Lanjut", Cb.new(self, "_next"))
	next_button.rect_min_size = Vector2(240, 54)
	next_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	for state in [["normal", "8fd070"], ["hover", "a4e086"], ["pressed", "4f9a3a"]]:
		next_button.add_stylebox_override(state[0], UiTheme.box(Color(state[1]), 16, 8))
	add_child(next_button)
	_open()


func focus_first():
	for tile in tiles:
		if not tile.disabled:
			tile.grab_focus()
			return


func right_tile():
	return tiles[rounds[now]["right"]]


func _open():
	var q = rounds[now]
	_count.show_step(now, rounds.size())
	_ask.text = q["ask"]
	_show.show_this(q["show"])
	_show.visible = q["show"] != ""
	var map = q["show"].begins_with("draw:map") or q["show"] == "draw:equator"
	_show.rect_min_size = Vector2(700, 262) if map else Vector2(560, 190 if q["ask"].count("\n") == 0 else 130)
	_why.text = ""
	next_button.modulate.a = 0.0
	next_button.disabled = true
	next_button.focus_mode = Control.FOCUS_NONE
	for old in _row.get_children():
		_row.remove_child(old)
		old.queue_free()
	tiles = []
	var pictures = U.any(q["answers"], Cb.new(self, "_has_picture"))
	var wide = 250 if q["answers"].size() > 3 else 330
	for i in q["answers"].size():
		var tile = Button.new()
		tile.rect_min_size = Vector2(wide, (104 if map else 146) if pictures else 76)
		tile.connect("pressed", self, "_choose", [i])
		var column = VBoxContainer.new()
		column.mouse_filter = Control.MOUSE_FILTER_IGNORE
		column.set_anchors_and_margins_preset(Control.PRESET_WIDE, Control.PRESET_MODE_MINSIZE, 8)
		column.alignment = ALIGN_CENTER
		tile.add_child(column)
		if q["answers"][i][1] != "":
			var picture = LearnPicture.new(q["answers"][i][1], Vector2(wide - 30, 54))
			picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
			column.add_child(picture)
		if q["answers"][i][0] != "":
			var words = UiTheme.label(q["answers"][i][0], 21 if q["answers"][i][0].length() < 26 else 17)
			words.align = Label.ALIGN_CENTER
			words.autowrap = true
			words.rect_min_size = Vector2(wide - 16, 0)
			words.mouse_filter = Control.MOUSE_FILTER_IGNORE
			column.add_child(words)
		_row.add_child(tile)
		tiles.append(tile)
	for i in tiles.size():
		tiles[i].focus_neighbour_left = tiles[i].get_path_to(tiles[posmod(i - 1, tiles.size())])
		tiles[i].focus_neighbour_right = tiles[i].get_path_to(tiles[(i + 1) % tiles.size()])
	focus_first()


func _has_picture(answer):
	return answer[1] != ""


func _choose(i: int):
	var q = rounds[now]
	if not next_button.disabled or tiles[i].disabled:
		return
	if i == q["right"]:
		emit_signal("sound", "ding")
		for state in ["normal", "hover", "focus"]:
			tiles[i].add_stylebox_override(state, UiTheme.box(Color("a4e086"), 14, 9))
		_why.text = U.t(["Benar!", "Hebat!", "Tepat sekali!"][randi() % 3]) + "  " + q["why"]
		_why.add_color_override("font_color", Color("3f7f3a"))
		next_button.modulate.a = 1.0
		next_button.disabled = false
		next_button.focus_mode = Control.FOCUS_ALL
		next_button.grab_focus()
	else:
		slips += 1
		emit_signal("sound", "bump")
		tiles[i].disabled = true
		tiles[i].modulate = Color(1, 1, 1, 0.45)
		tiles[i].focus_mode = Control.FOCUS_NONE
		_why.text = U.t("Belum tepat. Coba lagi, ya!")
		_why.add_color_override("font_color", Color("b5672a"))
		focus_first()


func _next():
	now += 1
	if now >= rounds.size():
		now = rounds.size() - 1
		emit_signal("finished", slips)
	else:
		_open()
