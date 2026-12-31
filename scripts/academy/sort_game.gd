class_name SortGame
extends VBoxContainer
## One thing after the other goes into the basket where it belongs.

signal finished(slips)
signal sound(name)

const HOW_MANY = [6, 8, 10]

var slips: int = 0
var now: int = 0
var items = []
var baskets = []

var _ask_words = ""
var _names = []
var _count
var _picture
var _words
var _note
var _filled = []


func setup(lesson: Dictionary, level: int):
	if lesson.get("make", "") == "continent":
		_ask_words = U.t("Negara ini ada di benua mana?")
		var book = Academy.book()
		_names = book["continents"]
		for c in Countries.all():
			if book["continent_of"].has(c["id"]):
				items.append(["flag:" + c["id"], U.t(c["name"]), int(book["continent_of"][c["id"]])])
	else:
		_ask_words = Academy.said(lesson["ask"])
		_names = lesson["baskets"]
		for one in lesson["items"]:
			items.append([one[0], Academy.said([one[1], one[2]]), int(one[3])])
	items.shuffle()
	# Something for every basket.
	var some = []
	for basket in _names.size():
		for one in items:
			if one[2] == basket:
				some.append(one)
				break
	for one in items:
		if some.size() < HOW_MANY[level - 1] and not (one in some):
			some.append(one)
	some.shuffle()
	items = some


func _ready():
	add_constant_override("separation", 12)
	alignment = ALIGN_CENTER
	_count = Steps.new()
	add_child(_count)
	var ask = UiTheme.label(_ask_words, 25)
	ask.align = Label.ALIGN_CENTER
	add_child(ask)
	var card = PanelContainer.new()
	card.add_stylebox_override("panel", UiTheme.box(Color("fffaf0"), 18, 12))
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	add_child(card)
	var column = VBoxContainer.new()
	card.add_child(column)
	_picture = LearnPicture.new("", Vector2(360, 150))
	column.add_child(_picture)
	_words = UiTheme.label("", 25)
	_words.align = Label.ALIGN_CENTER
	column.add_child(_words)
	_note = UiTheme.label("", 21, Color("3f7f3a"))
	_note.align = Label.ALIGN_CENTER
	_note.rect_min_size = Vector2(1080, 34)
	add_child(_note)
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGN_CENTER
	row.add_constant_override("separation", 14)
	add_child(row)
	for i in _names.size():
		var button = Button.new()
		button.rect_min_size = Vector2(min(330, 1080.0 / _names.size() - 14), 216 if _names[i].size() > 3 else 150)
		for state in [["normal", 0.0], ["hover", 0.12], ["pressed", -0.12]]:
			button.add_stylebox_override(state[0], UiTheme.box(Color(_names[i][2]).lightened(state[1]) if state[1] >= 0 else Color(_names[i][2]).darkened(-state[1]), 18, 10))
		button.connect("pressed", self, "_choose", [i])
		var inside = VBoxContainer.new()
		inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.set_anchors_and_margins_preset(Control.PRESET_WIDE, Control.PRESET_MODE_MINSIZE, 8)
		button.add_child(inside)
		var name_now = UiTheme.label(Academy.said(_names[i]), 21)
		name_now.align = Label.ALIGN_CENTER
		name_now.autowrap = true
		name_now.rect_min_size = Vector2(button.rect_min_size.x - 16, 0)
		name_now.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_child(name_now)
		if _names[i].size() > 3:
			var sign_now = LearnPicture.new(_names[i][3], Vector2(136, 98))
			sign_now.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			inside.add_child(sign_now)
		var pile = GridContainer.new()
		pile.columns = int(button.rect_min_size.x / 52)
		pile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		inside.add_child(pile)
		_filled.append(pile)
		row.add_child(button)
		baskets.append(button)
	_open()


func focus_first():
	baskets[0].grab_focus()


func _open():
	_count.show_step(now, items.size())
	_picture.show_this(items[now][0])
	_words.text = items[now][1]


func _choose(i: int):
	if now >= items.size():
		return
	if i != items[now][2]:
		slips += 1
		emit_signal("sound", "bump")
		_note.add_color_override("font_color", Color("b5672a"))
		_note.text = U.t("Belum tepat. Coba lagi, ya!")
		return
	emit_signal("sound", "ding" if now == items.size() - 1 else "pop")
	_note.add_color_override("font_color", Color("3f7f3a"))
	_note.text = U.t(["Benar!", "Hebat!", "Tepat sekali!"][randi() % 3])
	_filled[i].add_child(LearnPicture.new(items[now][0], Vector2(44, 34)))
	now += 1
	if now >= items.size():
		emit_signal("finished", slips)
	else:
		_open()
