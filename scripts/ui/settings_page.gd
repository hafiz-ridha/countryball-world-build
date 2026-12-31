class_name SettingsPage
extends VBoxContainer
## Everything the player can set, on three pages. Used by the main menu and
## inside a world; `world` is null in the main menu.

const LOUDNESS = [["Mati", 0.0], ["Pelan", 0.35], ["Sedang", 0.7], ["Penuh", 1.0]]
const PAGES = [["Suara", [["Suara utama", "volume", LOUDNESS], ["Musik", "music", LOUDNESS], ["Suasana", "ambience", LOUDNESS], ["Efek", "effects", LOUDNESS],
			["Teks suara", "captions", [["Mati", false], ["Nyala", true]]]]],
		["Kamera & Tombol", [["Putaran kamera", "camera_speed", [["Lambat", 0.6], ["Sedang", 1.0], ["Cepat", 1.5]]],
			["Kamera naik-turun", "camera_inverted", [["Biasa", false], ["Terbalik", true]]], ["Gerak kamera", "calm", [["Halus", false], ["Tenang", true]]],
			["Susunan tombol", "buttons", [["Biasa", 0], ["Tukar lompat & sapa", 1], ["Tukar lompat & gulir", 2]]]]],
		["Gambar", [["Grafik", "graphics", [["Ringan", "low"], ["Sedang", "normal"], ["Bagus", "high"]]], ["Bayangan", "shadows", [["Nyala", true], ["Mati", false]]],
			["Keramaian kota", "density", [["Sepi", "low"], ["Sedang", "normal"], ["Ramai", "high"]]], ["Angka FPS", "fps", [["Mati", false], ["Nyala", true]]]]],
		["Bacaan", [["Bahasa", "language", [["Indonesia", "id"], ["English", "en"]]], ["Ukuran tulisan", "text_size", [["Biasa", 1.0], ["Besar", 1.12], ["Lebih besar", 1.25]]],
			["Ukuran pesan", "big_text", [["Biasa", false], ["Besar", true]]], ["Kontras tinggi", "contrast", [["Mati", false], ["Nyala", true]]],
			["Petunjuk", "tips", [["Nyala", true], ["Mati", false]]]]]]
const USUAL = {"shadows": true, "tips": true, "graphics": "normal", "camera_speed": 1.0, "density": "normal", "language": "id", "text_size": 1.0, "buttons": 0, "touch": true}
## Seen everywhere only after the next screen opens.
const LATER = ["density", "language", "text_size", "contrast", "fps"]

var world
var _choices = {}
var _tabs = []
var _pages = []
var _note
var _page = 0
var _own = []
var _listening = null
var _listen_left: float = 0.0


func _init(new_world = null):
	world = new_world


func _ready():
	add_constant_override("separation", 6)
	var top = HBoxContainer.new()
	add_child(top)
	for i in PAGES.size():
		var tab = UiTheme.button(PAGES[i][0], Cb.new(self, "_open", [i]), true)
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tab.add_font_override("font", U.font(16))
		_tabs.append(tab)
		top.add_child(tab)
	for page in PAGES:
		var column = VBoxContainer.new()
		column.add_constant_override("separation", 6)
		column.rect_min_size.y = 252
		_pages.append(column)
		add_child(column)
		for line in page[1]:
			_row(column, line[0], line[1], line[2])
		# The console only has its own controllers.
		if page[0].begins_with("Kamera") and not GameInput.is_console():
			_row(column, "Tombol di layar sentuh", "touch", [["Nyala", true], ["Mati", false]])
			_row(column, "Label tombol", "controller", [["Otomatis", 0], ["Xbox", 1], ["Switch", 2]])
	_add_buttons_page(top)
	_note = UiTheme.label("", 14, Color("7a6656"))
	add_child(_note)
	_open(0)
	refresh()


func _open(page: int):
	_page = page
	for i in _pages.size():
		_pages[i].visible = i == page
		_tabs[i].set_pressed_no_signal(i == page)


func refresh():
	for button in _choices:
		button.set_pressed_no_signal(_is_chosen(_choices[button][0], _choices[button][1]))


static func value_of(kind: String):
	var saved = SaveManager.load_settings()
	if kind in ["music", "ambience", "effects"]:
		var levels = saved.get("levels", {})
		return levels.get(kind, 1.0) if typeof(levels) == TYPE_DICTIONARY else 1.0
	return saved.get(kind, USUAL.get(kind, false))


func _is_chosen(kind: String, value):
	match kind:
		"volume":
			return is_equal_approx(CountryWorld.saved_volume(), value)
		"controller":
			return value == GameInput.layout
	var now = value_of(kind)
	if typeof(value) == TYPE_REAL or typeof(value) == TYPE_INT:
		return (typeof(now) == TYPE_REAL or typeof(now) == TYPE_INT) and is_equal_approx(float(now), float(value))
	return typeof(now) == typeof(value) and now == value


func _choose(kind: String, value):
	match kind:
		"volume":
			SaveManager.set_setting("volume", value)
			Soundscape.set_master(value)
		"controller":
			GameInput.set_layout(value)
		"music", "ambience", "effects":
			var levels = SaveManager.load_settings().get("levels", {})
			levels = levels.duplicate() if typeof(levels) == TYPE_DICTIONARY else {}
			levels[kind] = value
			SaveManager.set_setting("levels", levels)
			if world != null:
				world.life.sounds.levels_of = levels
		_:
			SaveManager.set_setting(kind, value)
	match kind:
		"language":
			Lang.use()
		"text_size", "contrast":
			UiTheme.use_settings()
		"buttons":
			GameInput.own_pads = {}
			SaveManager.set_setting("own_pads", {})
			GameInput.use_settings()
			_show_own()
	_note.text = "Berlaku penuh saat layar berikutnya dibuka." if kind in LATER else ""
	if world != null:
		world.use_settings()
	refresh()


# --- One's own keys and buttons ----------------------------------------------------

func _add_buttons_page(top):
	var tab = UiTheme.button("Atur tombol", Cb.new(self, "_open", [_pages.size()]), true)
	tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tab.add_font_override("font", U.font(16))
	_tabs.append(tab)
	top.add_child(tab)
	var scroll = ScrollContainer.new()
	scroll.rect_min_size.y = 252
	scroll.follow_focus = true
	scroll.scroll_horizontal_enabled = false
	_pages.append(scroll)
	add_child(scroll)
	var column = VBoxContainer.new()
	column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(column)
	column.add_child(UiTheme.button("Kembalikan semua", Cb.new(self, "_forget")))
	for entry in GameInput.REMAP:
		var pad = not (entry[0] in GameInput.KEYS_ONLY)
		if GameInput.is_console() and not pad:
			continue
		var row = HBoxContainer.new()
		column.add_child(row)
		var label = UiTheme.label(entry[1], 15)
		label.rect_min_size.x = 230
		row.add_child(label)
		for kind in (["pad"] if GameInput.is_console() else ["key", "pad"]):
			if kind == "pad" and not pad:
				var empty = Control.new()
				empty.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(empty)
				continue
			var button = UiTheme.button("", Cb.new(self, "_show_own"))
			button.connect("pressed", self, "_listen", [button])
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.rect_min_size.y = 38
			button.set_meta("action", entry[0])
			button.set_meta("kind", kind)
			row.add_child(button)
			_own.append(button)
	_show_own()


func _show_own():
	for button in _own:
		var action = button.get_meta("action")
		button.text = GameInput.key_of(action) if button.get_meta("kind") == "key" else GameInput.sign_of(GameInput.pad_of(action))


func _listen(button):
	_show_own()
	_listening = button
	_listen_left = 6.0
	button.text = "Tekan tombol baru..."


func _process(delta: float):
	if _listening != null:
		_listen_left -= delta
		if _listen_left <= 0.0:
			_listening = null
			_show_own()


func _input(event):
	if _listening == null or not event.is_pressed() or event.is_echo():
		return
	var key = _listening.get_meta("kind") == "key"
	if not (event is InputEventKey if key else event is InputEventJoypadButton):
		return
	get_tree().set_input_as_handled()
	_note.text = GameInput.remap(_listening.get_meta("action"), event)
	_listening = null
	_show_own()
	if world != null:
		world.hud.refresh()


func _forget():
	GameInput.forget_remaps()
	_show_own()


func _row(column, title: String, kind: String, options: Array):
	var row = HBoxContainer.new()
	var label = UiTheme.label(title, 15)
	label.rect_min_size.x = 158
	row.add_child(label)
	for option in options:
		var button = UiTheme.button(option[0], Cb.new(self, "_choose", [kind, option[1]]), true)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.rect_min_size = Vector2(88, 36)
		button.add_font_override("font", U.font(15))
		for state in ["normal", "hover", "pressed"]:
			button.add_stylebox_override(state, UiTheme.box({"normal": Color("f3e3c6"), "hover": Color("fbd793"), "pressed": UiTheme.ACCENT}[state], 9, 5))
		_choices[button] = [kind, option[1]]
		row.add_child(button)
	column.add_child(row)
