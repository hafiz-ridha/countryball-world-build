class_name AddressScreen
extends ScreenPanel
## The address of the other console, typed on big keys, for networks where the
## two do not find each other by themselves.

## What was chosen, or "" when the player went back.
var address = ""
var _typed = ""
var _shown


func _init():
	_title = "Alamat Switch teman"


func fill():
	var hint = UiTheme.label("Alamat itu tertulis di layar Ajak Switch lain, atau di Pengaturan Sistem > Internet > Status Koneksi pada Switch temanmu.", 16)
	hint.autowrap = true
	hint.rect_min_size = Vector2(520, 48)
	column.add_child(hint)
	_typed = str(SaveManager.load_settings().get("friend_address", ""))
	if _typed == "":
		_typed = Link.own.substr(0, Link.own.find_last(".") + 1) if Link.own != "" else "192.168."
	_shown = UiTheme.label("", 30)
	_shown.align = Label.ALIGN_CENTER
	_shown.add_stylebox_override("normal", UiTheme.box(Color.white, 12, 10))
	column.add_child(_shown)
	for signs in ["123", "456", "789", ".0"]:
		var row = HBoxContainer.new()
		row.add_constant_override("separation", 8)
		row.alignment = BoxContainer.ALIGN_CENTER
		column.add_child(row)
		for one in signs:
			_key(row, one, "_type", [one], 110)
		if signs == ".0":
			_key(row, "Hapus", "_rub_out", [], 110)
	var last = UiTheme.button("Sambungkan", Cb.new(self, "_done"))
	last.rect_min_size.y = 48
	column.add_child(last)
	_show()


func _key(row, text: String, method: String, binds: Array, wide: int):
	var button = UiTheme.button(text, Cb.new(self, method, binds))
	button.rect_min_size = Vector2(wide, 50)
	row.add_child(button)


func _show():
	_shown.text = _typed if _typed != "" else "..."


func _type(one: String):
	if _typed.length() < 15:
		_typed += one
	_show()


func _rub_out():
	_typed = _typed.substr(0, U.maxi(_typed.length() - 1, 0))
	_show()


func _done():
	if not Link.is_address(_typed):
		say("Alamat harus empat angka dengan titik, misalnya 192.168.1.23.")
		return
	address = _typed
	close()


func _input(event):
	if event is InputEventKey and event.pressed:
		if event.scancode == KEY_BACKSPACE:
			get_viewport().set_input_as_handled()
			_rub_out()
			return
		var one = char(event.unicode) if event.unicode > 32 and event.unicode < 127 else ""
		if one != "" and one in "0123456789.":
			get_viewport().set_input_as_handled()
			_type(one)
			return
	._input(event)
