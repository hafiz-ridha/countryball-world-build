class_name OrderGame
extends VBoxContainer
## Press the parts in the right order: steps, letters of a word, words of a
## sentence, planets.

signal finished(slips)
signal sound(name)

var rounds = []
var now: int = 0
var slips: int = 0
var tiles = []
var order = []
var next_button

var _done: int = 0
var _count
var _ask
var _show
var _slots
var _pool
var _note


func setup(lesson: Dictionary, level: int):
	if lesson.get("make", "") == "spell":
		for i in 60:
			var entry = QuestionMaker._entry(level)
			var word: String = entry[2 if Lang.now() == "en" else 1].to_upper()
			var letters = []
			for k in word.length():
				letters.append([word[k], ""])
			var one = {"ask": U.t("Susun hurufnya!"), "show": entry[0], "parts": letters, "why": word}
			if word.length() <= 9 and U.find_custom(rounds, Cb.new(self, "_same_word", [word])) < 0 and rounds.size() < 4:
				rounds.append(one)
		return
	var sets = lesson["sets"].duplicate()
	if not lesson.has("words"):
		sets.shuffle()
	else:
		# Longer sentences come later in the list.
		var from = [0, 2, 4][level - 1]
		sets = U.slice(sets, from, from + 4)
		sets.shuffle()
	for one in U.slice(sets, 0, 4 if lesson.has("words") else 3):
		var parts = []
		if lesson.has("words"):
			for word in Academy.said(one).split(" "):
				parts.append([word, ""])
		else:
			for step in one:
				parts.append([Academy.said(step), step[2] if step.size() > 2 else ""])
		rounds.append({"ask": Academy.said(lesson["ask"]), "show": "", "parts": parts, "why": Academy.said(one) if lesson.has("words") else ""})


func _same_word(one, word: String):
	return one["why"] == word


func _ready():
	add_constant_override("separation", 12)
	alignment = ALIGN_CENTER
	_count = Steps.new()
	add_child(_count)
	_ask = UiTheme.label("", 25)
	_ask.align = Label.ALIGN_CENTER
	_ask.autowrap = true
	_ask.rect_min_size = Vector2(1080, 0)
	add_child(_ask)
	_show = LearnPicture.new("", Vector2(300, 130))
	_show.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(_show)
	_slots = HBoxContainer.new()
	_slots.alignment = BoxContainer.ALIGN_CENTER
	_slots.add_constant_override("separation", 8)
	add_child(_slots)
	_pool = HBoxContainer.new()
	_pool.alignment = BoxContainer.ALIGN_CENTER
	_pool.add_constant_override("separation", 8)
	add_child(_pool)
	_note = UiTheme.label("", 21, Color("3f7f3a"))
	_note.align = Label.ALIGN_CENTER
	_note.rect_min_size = Vector2(1080, 34)
	add_child(_note)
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


func _open():
	var one = rounds[now]
	var parts = one["parts"]
	_done = 0
	_count.show_step(now, rounds.size())
	_ask.text = one["ask"]
	_show.show_this(one["show"])
	_show.visible = one["show"] != ""
	_note.text = ""
	next_button.modulate.a = 0.0
	next_button.disabled = true
	next_button.focus_mode = Control.FOCUS_NONE
	for row in [_slots, _pool]:
		for old in row.get_children():
			row.remove_child(old)
			old.queue_free()
	var letters = one["show"] != ""
	var pictures = parts[0][1] != ""
	var size = Vector2(min(84 if letters else 210, 1080.0 / parts.size() - 8), 84 if letters else 150 if pictures else 104)
	for i in parts.size():
		var slot = PanelContainer.new()
		slot.add_stylebox_override("panel", UiTheme.box(Color("efe4cc"), 12, 4))
		slot.rect_min_size = size
		var number = UiTheme.label("" if letters else str(i + 1), 24, Color("b8a888"))
		number.align = Label.ALIGN_CENTER
		number.valign = Label.VALIGN_CENTER
		slot.add_child(number)
		_slots.add_child(slot)
	order = range(parts.size())
	for i in 20:
		order.shuffle()
		if order != range(parts.size()):
			break
	tiles = []
	for i in order:
		var tile = Button.new()
		tile.rect_min_size = size
		tile.connect("pressed", self, "_choose", [tiles.size()])
		tile.add_child(_face(parts[i], size, letters))
		_pool.add_child(tile)
		tiles.append(tile)
	focus_first()


func _face(part: Array, size: Vector2, letters: bool):
	var column = VBoxContainer.new()
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_margins_preset(Control.PRESET_WIDE, Control.PRESET_MODE_MINSIZE, 4)
	column.alignment = ALIGN_CENTER
	if part[1] != "":
		var picture = LearnPicture.new(part[1], Vector2(size.x - 20, 60))
		picture.size_flags_vertical = Control.SIZE_EXPAND_FILL
		column.add_child(picture)
	var words = UiTheme.label(part[0], 34 if letters else 19)
	words.align = Label.ALIGN_CENTER
	words.autowrap = not letters
	words.rect_min_size = Vector2(size.x - 10, 0)
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	column.add_child(words)
	return column


## The tile that comes next; two equal letters are as good as one another.
func fits(i: int):
	var parts = rounds[now]["parts"]
	return not tiles[i].disabled and _done < parts.size() and parts[order[i]] == parts[_done]


func _choose(i: int):
	if tiles[i].disabled:
		return
	var parts = rounds[now]["parts"]
	if not fits(i):
		slips += 1
		emit_signal("sound", "bump")
		_note.text = U.t("Hampir! Mana yang lebih dulu?")
		_note.add_color_override("font_color", Color("b5672a"))
		return
	emit_signal("sound", "pop")
	tiles[i].disabled = true
	tiles[i].modulate = Color(1, 1, 1, 0.0)
	tiles[i].focus_mode = Control.FOCUS_NONE
	var slot = _slots.get_child(_done)
	slot.get_child(0).visible = false
	slot.add_stylebox_override("panel", UiTheme.box(Color("bfe6b0"), 12, 4))
	slot.add_child(_face(parts[_done], slot.rect_min_size, rounds[now]["show"] != ""))
	_done += 1
	_note.text = ""
	if _done < parts.size():
		# To the nearest one that is left.
		var best = -1
		for k in tiles.size():
			if not tiles[k].disabled and (best < 0 or abs(k - i) < abs(best - i)):
				best = k
		tiles[best].grab_focus()
		return
	emit_signal("sound", "ding")
	_note.add_color_override("font_color", Color("3f7f3a"))
	_note.text = U.t(["Benar!", "Hebat!", "Tepat sekali!"][randi() % 3]) + "  " + rounds[now]["why"]
	next_button.modulate.a = 1.0
	next_button.disabled = false
	next_button.focus_mode = Control.FOCUS_ALL
	next_button.grab_focus()


func _next():
	now += 1
	if now >= rounds.size():
		now = rounds.size() - 1
		emit_signal("finished", slips)
	else:
		_open()
