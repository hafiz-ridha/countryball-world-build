class_name TuneGame
extends VBoxContainer
## Eight coloured bars to play on, and a tune to play after: one tone more each
## time.

signal finished(slips)
signal sound(name)
signal tone(pitch)

const NAMES = ["do", "re", "mi", "fa", "sol", "la", "si", "do"]
const STEPS = [0, 2, 4, 5, 7, 9, 11, 12]
const TONES = ["e8574a", "f58a1f", "ffd21f", "6fb84a", "4fb8c0", "4f7fd0", "a878d8", "f07aa8"]
## The beginnings of old songs that everybody may use.
const SONGS = [[0, 0, 4, 4, 5, 5, 4], [0, 1, 2, 0, 0, 1, 2, 0], [2, 2, 3, 4, 4, 3, 2, 1]]

var bars = []
var song = []
var upto: int = 3
var slips: int = 0
var listening = false

var _at: int = 0
var _playing = -1
var _wait: float = 0.0
var _note
var _count
var _lit = {}


func setup(_lesson: Dictionary, level: int):
	song = SONGS[level - 1]


func _ready():
	add_constant_override("separation", 16)
	alignment = ALIGN_CENTER
	_count = Steps.new()
	add_child(_count)
	_note = UiTheme.label("", 25)
	_note.align = Label.ALIGN_CENTER
	_note.rect_min_size = Vector2(1080, 40)
	add_child(_note)
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGN_CENTER
	row.add_constant_override("separation", 10)
	add_child(row)
	for i in NAMES.size():
		var bar = Button.new()
		bar.rect_min_size = Vector2(118, 290 - i * 18)
		bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bar.text = NAMES[i]
		bar.add_font_override("font", U.font(25))
		_colour(bar, i, false)
		bar.connect("button_down", self, "play", [i])
		row.add_child(bar)
		bars.append(bar)
	var tools = HBoxContainer.new()
	tools.alignment = BoxContainer.ALIGN_CENTER
	tools.add_constant_override("separation", 10)
	add_child(tools)
	for one in [["Dengar lagi", "hear"], ["Main bebas", "play_free"]]:
		var button = UiTheme.button(one[0], Cb.new(self, one[1]))
		button.rect_min_size = Vector2(220, 52)
		tools.add_child(button)
	hear()


func focus_first():
	bars[0].grab_focus()


func _colour(bar, i: int, lit: bool):
	for state in ["normal", "hover", "pressed"]:
		bar.add_stylebox_override(state, UiTheme.box(Color(TONES[i]).lightened(0.55) if lit or state == "pressed" else Color(TONES[i]), 16, 8))


func hear():
	listening = false
	_playing = 0
	_wait = 0.6
	_at = 0
	_count.show_step(upto - 3, song.size() - 2)
	_note.text = U.t("Dengarkan dulu...")


func play_free():
	_playing = -1
	listening = false
	_note.text = U.t("Main sesukamu! Tekan Dengar lagi untuk meneruskan lagunya.")
	bars[0].grab_focus()


func _process(delta: float):
	for i in _lit.keys():
		_lit[i] -= delta
		if _lit[i] <= 0.0:
			_lit.erase(i)
			_colour(bars[i], i, false)
	if _playing < 0:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	if _playing < upto:
		_ring(song[_playing])
		_playing += 1
		_wait = 0.5
		return
	_playing = -1
	listening = true
	_note.text = U.t("Sekarang giliranmu! Ikuti nadanya.")
	bars[song[0]].grab_focus()


func _ring(i: int):
	emit_signal("tone", pow(2.0, STEPS[i] / 12.0))
	_colour(bars[i], i, true)
	_lit[i] = 0.32


func play(i: int):
	if _playing >= 0:
		return
	_ring(i)
	if not listening:
		return
	if i != song[_at]:
		slips += 1
		_note.text = U.t("Hampir! Dengarkan sekali lagi.")
		listening = false
		_playing = 0
		_at = 0
		_wait = 1.1
		return
	_at += 1
	if _at < upto:
		return
	if upto >= song.size():
		listening = false
		emit_signal("finished", slips)
		return
	upto += 1
	hear()
	_note.text = U.t("Bagus! Sekarang satu nada lagi.")
	_wait = 1.2
