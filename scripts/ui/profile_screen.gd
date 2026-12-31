class_name ProfileScreen
extends ScreenPanel
## The name of the player, for friends who play along. Typed on a board of big
## keys, since a console has no other keyboard here; real keys work as well.

const LONGEST = 12
const ROWS = ["ABCDEFGHI", "JKLMNOPQR", "STUVWXYZ-", "123456789", "0'."]
const IDEAS = ["Bintang", "Pelangi", "Komet", "Awan", "Ombak", "Kilat", "Mentari", "Bola Hebat", "Petualang", "Kapten"]

var _name = ""
var _shown


func _init():
	_title = "Nama pemain"


## The name as it is known, or a plain word when none was chosen yet.
static func own():
	var name_now = clean(SaveManager.load_settings().get("profile_name"))
	return name_now if name_now != "" else U.t("Pemain")


## Only letters, figures and a few signs, also when it comes from elsewhere.
static func clean(value):
	if typeof(value) != TYPE_STRING:
		return ""
	var result = ""
	for sign_now in value.substr(0, 60):
		if sign_now.to_upper() in "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789-'. " and result.length() < LONGEST:
			if sign_now != " " or result != "" and not result.ends_with(" "):
				result += sign_now
	return result.strip_edges()


func fill():
	_name = clean(SaveManager.load_settings().get("profile_name"))
	_shown = UiTheme.label("", 30)
	_shown.align = Label.ALIGN_CENTER
	_shown.add_stylebox_override("normal", UiTheme.box(Color.white, 12, 10))
	column.add_child(_shown)
	for letters in ROWS:
		var row = HBoxContainer.new()
		row.add_constant_override("separation", 6)
		row.alignment = BoxContainer.ALIGN_CENTER
		column.add_child(row)
		for letter in letters:
			_key(row, letter, "_type", [letter], 58)
		if letters == ROWS[-1]:
			_key(row, "Spasi", "_type", [" "], 150)
			_key(row, "Hapus huruf", "_rub_out", [], 190)
	var last = HBoxContainer.new()
	last.add_constant_override("separation", 8)
	column.add_child(last)
	for pair in [["Selesai", "_done"], ["Nama acak", "_surprise"]]:
		var button = UiTheme.button(pair[0], Cb.new(self, pair[1]))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.rect_min_size.y = 48
		last.add_child(button)
	_show()


func _key(row, text: String, method: String, binds: Array, wide: int):
	var button = UiTheme.button(text, Cb.new(self, method, binds))
	button.rect_min_size = Vector2(wide, 50)
	row.add_child(button)


func _show():
	_shown.text = _name if _name != "" else U.t("Tulis namamu")
	_shown.modulate.a = 1.0 if _name != "" else 0.5


## Capitals at the beginning of a word, small letters after it.
func _type(letter: String):
	if _name.length() >= LONGEST:
		say(U.t("Paling banyak %d huruf.") % LONGEST)
		return
	if letter == " " and (_name == "" or _name.ends_with(" ")):
		return
	_name += letter if _name == "" or _name.ends_with(" ") else letter.to_lower()
	_show()


func _rub_out():
	_name = _name.substr(0, U.maxi(_name.length() - 1, 0))
	_show()


func _surprise():
	var idea = U.t(U.pick(IDEAS))
	while idea == _name:
		idea = U.t(U.pick(IDEAS))
	_name = clean(idea)
	_show()


func _done():
	SaveManager.set_setting("profile_name", clean(_name))
	close()


func _input(event):
	if event is InputEventKey and event.pressed:
		if event.scancode == KEY_BACKSPACE:
			get_viewport().set_input_as_handled()
			_rub_out()
			return
		var letter = char(event.unicode).to_upper() if event.unicode > 32 and event.unicode < 127 else ""
		if letter != "" and clean(letter) != "":
			get_viewport().set_input_as_handled()
			_type(letter)
			return
	._input(event)
