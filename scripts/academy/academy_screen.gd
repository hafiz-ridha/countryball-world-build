class_name AcademyScreen
extends ScreenPanel
## The Countryball Academy: subjects, their lessons, a game, and the stars.
## B goes back one step at a time.

const BODY = Vector2(1130, 566)
const GAMES = {"quiz": "res://scripts/academy/quiz_game.gd", "order": "res://scripts/academy/order_game.gd", "sort": "res://scripts/academy/sort_game.gd",
		"robot": "res://scripts/academy/robot_game.gd", "paint": "res://scripts/academy/paint_game.gd", "tune": "res://scripts/academy/tune_game.gd"}

var world
## Only these subjects, as in a museum; all when empty.
var only: Array = []
## "subjects", "lessons", "game", "mission" or "stars"
var view = ""
var game
var body

var _subject
var _lesson
var _head_words
var _level_buttons = []
var _voice
var _tone


func _init(new_world, subjects = []):
	world = new_world
	only = subjects
	_title = "Countryball Academy"


func fill():
	_head_words = head.get_child(0)
	for i in 3:
		var button = UiTheme.button(Academy.said(Academy.LEVELS[i]), Cb.new(self, "use_level", [i + 1]))
		button.icon = null
		button.focus_mode = Control.FOCUS_NONE
		head.add_child(button)
		head.move_child(button, i + 1)
		_level_buttons.append(button)
	var left = UiTheme.pad_sign("LB")
	head.add_child(left)
	head.move_child(left, 1)
	var right = UiTheme.pad_sign("RB")
	head.add_child(right)
	head.move_child(right, 5)
	_level_buttons.append(left)
	_level_buttons.append(right)
	body = CenterContainer.new()
	body.rect_min_size = BODY
	column.add_child(body)
	_voice = AudioStreamPlayer.new()
	add_child(_voice)
	_tone = AudioStreamPlayer.new()
	_tone.stream = load("res://assets/audio/ding.wav")
	add_child(_tone)
	if only.size() == 1:
		show_lessons(only[0])
	else:
		show_subjects()


func focus_first():
	if game != null:
		game.focus_first()
		return
	for button in U.buttons(body):
		if not button.disabled and button.focus_mode != Control.FOCUS_NONE:
			button.grab_focus()
			return


## One step back; the last step leaves the Academy.
func close():
	match view:
		"game", "mission", "stars":
			show_lessons(_subject["id"], _lesson["id"])
		"lessons":
			if only.size() == 1:
				emit_signal("closed")
			else:
				var from = _subject["id"]
				show_subjects()
				_focus_on(from)
		_:
			emit_signal("closed")


func _input(event):
	if view in ["subjects", "lessons"]:
		for step in [["menu_prev", -1], ["menu_next", 1]]:
			if event.is_action_pressed(step[0]):
				get_viewport().set_input_as_handled()
				use_level(U.clampi(Academy.level() + step[1], 1, 3))
				return


func use_level(value: int):
	Academy.set_level(value)
	_show_level()
	say(U.t("Soal sekarang untuk umur %s.") % Academy.said(Academy.LEVELS[value - 1]))


func _show_level():
	var choose = view in ["subjects", "lessons"]
	for i in _level_buttons.size():
		_level_buttons[i].visible = choose and (i < 3 or GameInput.using_gamepad)
	for i in 3:
		var on = Academy.level() == i + 1
		for state in ["normal", "hover", "pressed"]:
			_level_buttons[i].add_stylebox_override(state, UiTheme.box(Color("ffc23c") if on else Color("efe4cc"), 12, 8))


func _clean(new_view: String):
	view = new_view
	game = null
	for old in body.get_children():
		body.remove_child(old)
		old.queue_free()
	if _note != null:
		say("")
	_show_level()


func _focus_on(id: String):
	for button in U.buttons(body):
		if button.has_meta("id") and button.get_meta("id") == id:
			button.grab_focus()


# --- Subjects and lessons ----------------------------------------------------------

func show_subjects():
	_clean("subjects")
	_head_words.text = "Countryball Academy   %d / %d" % [Academy.total(), Academy.most()]
	var grid = GridContainer.new()
	grid.columns = 3 if only.empty() or only.size() > 4 else 2
	grid.add_constant_override("hseparation", 14)
	grid.add_constant_override("vseparation", 14)
	body.add_child(grid)
	for subject in Academy.book()["subjects"]:
		if not only.empty() and not (subject["id"] in only):
			continue
		var stars = 0
		for lesson in subject["lessons"]:
			stars += Academy.stars_of(lesson["id"])
		var tile = _tile(Vector2(362, 172), Color(subject["color"]), Cb.new(self, "show_lessons", [subject["id"]]))
		tile.set_meta("id", subject["id"])
		var row = HBoxContainer.new()
		_fit(tile, row)
		row.add_child(LearnPicture.new(subject["icon"], Vector2(104, 100)))
		var words = VBoxContainer.new()
		words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		words.alignment = BoxContainer.ALIGN_CENTER
		words.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.add_child(words)
		_words(words, Academy.said(subject["name"]), 23, 210)
		_words(words, Academy.said(subject["about"]), 16, 210)
		var line = HBoxContainer.new()
		line.mouse_filter = Control.MOUSE_FILTER_IGNORE
		line.add_child(LearnPicture.new("menu:star", Vector2(26, 26)))
		var count = UiTheme.label("%d / %d" % [stars, subject["lessons"].size() * 3], 18)
		line.add_child(count)
		if Academy.has_badge(subject["id"]):
			line.add_child(LearnPicture.new("menu:medal", Vector2(34, 34)))
		words.add_child(line)
		grid.add_child(tile)
	UiTheme.keep_rows(grid, true)
	focus_first()


func show_lessons(id: String, at = ""):
	_clean("lessons")
	_subject = Academy.subject(id)
	_head_words.text = Academy.said(_subject["name"])
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_constant_override("hseparation", 12)
	grid.add_constant_override("vseparation", 12)
	body.add_child(grid)
	for lesson in _subject["lessons"]:
		var color = Color(_subject["color"])
		var tile = _tile(Vector2(270, 176), color.lightened(0.35) if lesson["kind"] != "mission" else Color("bfe6b0"), Cb.new(self, "open_lesson", [lesson["id"]]))
		tile.set_meta("id", lesson["id"])
		var inside = VBoxContainer.new()
		inside.alignment = BoxContainer.ALIGN_CENTER
		_fit(tile, inside)
		inside.add_child(LearnPicture.new(lesson["icon"], Vector2(120, 76)))
		_words(inside, Academy.said(lesson["name"]), 19, 250, Label.ALIGN_CENTER)
		inside.add_child(StarRow.new(Academy.stars_of(lesson["id"]), 24))
		grid.add_child(tile)
	UiTheme.keep_rows(grid, true)
	focus_first()
	if at != "":
		_focus_on(at)


func _tile(size: Vector2, color: Color, action):
	var tile = Button.new()
	tile.rect_min_size = size
	for state in [["normal", color], ["hover", color.lightened(0.2)], ["pressed", color.darkened(0.12)]]:
		tile.add_stylebox_override(state[0], UiTheme.box(state[1], 20, 10))
	tile.connect("pressed", action, "run")
	tile.set_meta("action", action)  # keeps it alive
	return tile


func _fit(tile, inside):
	inside.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inside.set_anchors_and_margins_preset(Control.PRESET_WIDE, Control.PRESET_MODE_MINSIZE, 10)
	tile.add_child(inside)


func _words(into, text: String, size: int, wide: float, align = Label.ALIGN_LEFT):
	var label = UiTheme.label(text, size)
	label.autowrap = true
	label.align = align
	label.rect_min_size = Vector2(wide, 0)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	into.add_child(label)


# --- Games -------------------------------------------------------------------------

func open_lesson(id: String):
	_lesson = Academy.lesson(id)
	if _lesson["kind"] == "mission":
		_show_mission()
		return
	_clean("game")
	_head_words.text = Academy.said(_lesson["name"])
	game = load(GAMES[_lesson["kind"]]).new()
	game.setup(_lesson, Academy.level())
	game.connect("finished", self, "_on_finished")
	game.connect("sound", self, "_ring")
	if game.has_signal("tone"):
		game.connect("tone", self, "_play_tone")
	body.add_child(game)
	game.focus_first()


func _ring(sound: String):
	var level = world.life.sounds._own("effects")
	if level <= 0.001:
		return
	_voice.stream = load("res://assets/audio/%s.wav" % sound)
	_voice.volume_db = linear2db(level * 0.7)
	_voice.play()


func _play_tone(pitch: float):
	var level = world.life.sounds._own("effects")
	if level <= 0.001:
		return
	_tone.pitch_scale = pitch
	_tone.volume_db = linear2db(level * 0.8)
	_tone.play()


func _on_finished(slips: int):
	var stars = Academy.stars_for(slips)
	var badge = Academy.give(_lesson["id"], stars)
	_clean("stars")
	_ring("ding")
	var inside = VBoxContainer.new()
	inside.alignment = BoxContainer.ALIGN_CENTER
	inside.add_constant_override("separation", 20)
	body.add_child(inside)
	var ball = LearnPicture.new("menu:happy" if not badge else "menu:medal", Vector2(130, 130))
	ball.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	inside.add_child(ball)
	inside.add_child(StarRow.new(stars, 84))
	_words(inside, U.t("Hebat! Semua soal selesai.") if stars == 3 else U.t("Bagus! Kamu tidak menyerah."), 30, 900, Label.ALIGN_CENTER)
	_words(inside, U.t("Lencana baru: %s!") % Academy.said(_subject["name"]) if badge else U.t("Bintangmu di Academy: %d dari %d") % [Academy.total(), Academy.most()], 22, 900, Label.ALIGN_CENTER)
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGN_CENTER
	row.add_constant_override("separation", 14)
	inside.add_child(row)
	for one in [["Belajar yang lain", "close", []], ["Main lagi", "open_lesson", [_lesson["id"]]]]:
		var button = UiTheme.button(one[0], Cb.new(self, one[1], one[2]))
		button.rect_min_size = Vector2(260, 60)
		row.add_child(button)
	focus_first()


# --- Missions ----------------------------------------------------------------------

func _show_mission():
	_clean("mission")
	_head_words.text = Academy.said(_lesson["name"])
	var inside = VBoxContainer.new()
	inside.alignment = BoxContainer.ALIGN_CENTER
	inside.add_constant_override("separation", 20)
	body.add_child(inside)
	var picture = LearnPicture.new(_lesson["icon"], Vector2(220, 160))
	picture.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	inside.add_child(picture)
	_words(inside, Academy.said(_lesson["text"]), 27, 860, Label.ALIGN_CENTER)
	inside.add_child(StarRow.new(Academy.stars_of(_lesson["id"]), 44))
	var quest = world.hud.quest
	var runs = quest.id == _lesson["id"]
	_words(inside, quest.words() if runs else U.t("Misi ini dikerjakan di duniamu, sambil bermain."), 20, 860, Label.ALIGN_CENTER)
	var button = UiTheme.button("Hentikan misi" if runs else "Mulai misi", Cb.new(self, "_stop_mission" if runs else "_start_mission"))
	button.rect_min_size = Vector2(300, 64)
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	inside.add_child(button)
	focus_first()


func _start_mission():
	world.hud.quest.begin(_lesson["id"])
	emit_signal("closed")


func _stop_mission():
	world.hud.quest.end()
	_show_mission()
