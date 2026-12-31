class_name TitleMenu
extends Control
## Main menu: continue, worlds, countries, album, settings and the controls.

const CONTROLS = [
	["Gerak / kamera", "WASD / seret mouse", "{LS} / {RS}"],
	["Lompat / gelinding (tekan atau tahan)", "Spasi / Shift", "{Jump} / {Roll}"],
	["Sapa, elus, naik, pakai", "F", "{Use}"],
	["Mengemudi: gas / rem / klakson", "W / S / Spasi", "{RT} / {LT} / {Jump}"],
	["Emote (senang 2x tertawa, sedih 2x kaget)", "H J K L N", "{Up} {Right} {Down} {Left} {L3}"],
	["Peta: kecil, besar, tutup", "M", "{R3}"],
	["Hotbar / tas", "1-9 / I", "{Prev} {Next} / {Bag}"],
	["Makan, minum, beri makanan", "F", "{Use}"],
	["Zoom", "Roda", "{LT} / {RT}"],
	["Mode bangun", "B", "{Y}"],
	["Taruh / batal", "Klik kiri / Esc", "{A} / {B}"],
	["Putar barang", "R", "{X}"],
	["Warna, grid", "C, G", "{R3}, {L3}"],
	["Pindahkan yang dipilih", "M", "{A}"],
	["Duplikat, hapus", "F, X", "{Up}, {Back}"],
	["Urungkan / ulangi", "Z / Y", "{LT} / {RT}"],
	["Ganti kategori", "Tab", "{LB} {RB}"],
	["Ganti barang", ", .", "{Left} {Right}"],
	["Tandai area, tempel salinan", "X", "{Back}, {R3}"],
	["Menu", "Esc", "{Start}"],
]

var _host
var _pages: Array = []
var _buttons
var _settings
var _help
var _table
var _start
var _country
var _hint
var _globe
var _sheet
var _logo
var _credits
var _screen
var _side


func _init(host):
	_host = host


func _ready():
	theme = UiTheme.create()
	set_anchors_and_margins_preset(Control.PRESET_WIDE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var side = VBoxContainer.new()
	side.set_anchors_and_margins_preset(Control.PRESET_CENTER_RIGHT)
	side.margin_right = -36
	side.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	side.grow_vertical = Control.GROW_DIRECTION_BOTH
	side.add_constant_override("separation", 18)
	add_child(side)
	_side = side
	side.connect("resized", self, "_fit")
	get_viewport().connect("size_changed", self, "_fit")
	_logo = UiTheme.logo(Vector2(500, 179))
	side.add_child(_logo)

	_buttons = _page(side)
	var strip = HBoxContainer.new()
	strip.add_constant_override("separation", 8)
	_buttons.add_child(strip)
	for by in [-1, 1]:
		var arrow = UiTheme.button("<" if by < 0 else ">", Cb.new(_host, "step", [by]))
		arrow.add_font_override("font", U.font(24))
		arrow.focus_mode = Control.FOCUS_NONE
		arrow.rect_min_size = Vector2(54, 50)
		strip.add_child(arrow)
	_country = Button.new()
	_country.flat = true
	_country.focus_mode = Control.FOCUS_NONE
	_country.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_country.add_font_override("font", U.font(24))
	_country.add_color_override("font_color", UiTheme.INK)
	_country.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	strip.add_child(_country)
	strip.move_child(_country, 1)
	_start = _entry(_buttons, "", Cb.new(_host, "enter"))
	_start.focus_neighbour_left = NodePath(".")
	_start.focus_neighbour_right = NodePath(".")
	var column = _buttons
	_buttons = GridContainer.new()
	_buttons.columns = 2
	_buttons.add_constant_override("hseparation", 10)
	_buttons.add_constant_override("vseparation", 10)
	column.add_child(_buttons)
	_globe = _entry(_buttons, "Pilih Negara", Cb.new(self, "_fn_title_menu0", []))
	_entry(_buttons, "Dunia Saya", Cb.new(self, "_open", ["worlds"]))
	_entry(_buttons, "Penampilan", Cb.new(self, "_open", ["avatar"]))
	_entry(_buttons, "Nama pemain", Cb.new(self, "_open", ["name"]))
	_entry(_buttons, "Paspor", Cb.new(self, "_open", ["passport"]))
	_entry(_buttons, "Album Foto", Cb.new(self, "_open", ["album"]))
	_entry(_buttons, "Kunjungi teman", Cb.new(self, "_open", ["visit"]))
	_entry(_buttons, "Pengaturan", Cb.new(self, "_fn_title_menu1", []))
	_entry(_buttons, "Kontrol", Cb.new(self, "_fn_title_menu2", []))
	_entry(_buttons, "Tentang", Cb.new(self, "_fn_title_menu7"))
	if not OS.has_feature("web"):
		_entry(_buttons, "Keluar", Cb.new(self, "_fn_title_menu3", []))

	UiTheme.keep_rows(_buttons)
	_buttons = column
	_hint = UiTheme.label("", 14, Color("7a6656"))
	_hint.align = Label.ALIGN_CENTER
	column.add_child(_hint)

	_settings = _page(side)
	_sheet = SettingsPage.new()
	_settings.add_child(_sheet)
	_entry(_settings, "Kembali", Cb.new(self, "_fn_title_menu4", []))

	_help = _page(side)
	_table = GridContainer.new()
	_table.columns = 2 if GameInput.is_console() else 3
	_table.add_constant_override("hseparation", 20)
	_table.add_constant_override("vseparation", 1)
	_help.add_child(_table)
	_entry(_help, "Kembali", Cb.new(self, "_fn_title_menu5", []))
	_credits = _page(side)
	for line in ["CountryBall World Build", "Permainan membangun dan menjelajah yang santai, tanpa tujuan komersial.", "Dibuat dengan Godot Engine (lisensi MIT).",
			"Model, gambar, dan suara dibuat khusus untuk permainan ini.", "Peta bumi: Natural Earth (domain publik).", "Bangunan ikonik dibuat ulang sederhana untuk mengenalkan tiap negara.",
			"Huruf Open Sans (SIL Open Font License 1.1).", "Gagasan rumput dan air: Walter H. Palladino, GDQuest, Patrick Exner (MIT)."]:
		var text = UiTheme.label(line, 16)
		text.autowrap = true
		text.rect_min_size.x = 440
		_credits.add_child(text)
	_entry(_credits, "Kembali", Cb.new(self, "_fn_title_menu5", []))
	GameInput.connect("device_changed", self, "_fn_title_menu6")
	_refresh()


## Large letters make long pages: what is higher than the screen gets smaller.
func _fit():
	_side.rect_pivot_offset = Vector2(_side.rect_size.x, _side.rect_size.y * 0.5)
	_side.rect_scale = Vector2.ONE * min(1.0, (get_viewport_rect().size.y - 24.0) / max(_side.rect_size.y, 1.0))


func open():
	show_country()
	GameInput.hold_off(["ui_left", "ui_right"])
	_show(_buttons)
	_start.grab_focus()


## The country that is turned to the front, and its world.
func show_country():
	var saved = SaveManager.summary(_host.chosen["id"], _host.slot)
	_country.text = _host.chosen["name"]
	_country.icon = UiTheme.small_flag(JsonData.load_dict(_host.chosen["config"]), Vector2(48, 32))
	_start.text = "Mulai" if saved["state"] == "empty" else U.t("Lanjutkan: %s, slot %d") % [U.t(_host.chosen["name"]), _host.slot]
	_hint.text = GameInput.hint("{Left}{Right} ganti negara   {LB}{RB} ganti benua") if GameInput.using_gamepad else "Panah kiri/kanan: ganti negara   PgUp/PgDn: ganti benua"


func is_home():
	return _screen == null and _buttons.is_visible_in_tree()


func is_on_country():
	return is_home() and _start.has_focus()


func _show(page):
	_logo.visible = page == _buttons or page == _credits
	for other in _pages:
		other.get_parent().visible = other == page
		other.visible = other == page
	_side.margin_top = 0.0
	_side.margin_bottom = 0.0
	if page == _buttons:
		_start.grab_focus()
		return
	for button in U.buttons(page):
		if button.focus_mode != Control.FOCUS_NONE:
			button.grab_focus()
			return


func _input(event):
	if visible and _screen == null and not _buttons.visible and (event.is_action_pressed("pause") or event.is_action_pressed("build_cancel")):
		_show(_buttons)
		get_viewport().set_input_as_handled()


func _refresh():
	if _host.chosen.has("id"):
		show_country()
	for cell in _table.get_children():
		cell.free()
	for title in ["", "Tombol Switch"] if GameInput.is_console() else ["", "Keyboard dan mouse", "Controller Switch" if GameInput.nintendo else "Controller Xbox"]:
		_table.add_child(UiTheme.label(title, 14, UiTheme.ACCENT))
	for line in CONTROLS:
		_table.add_child(UiTheme.label(line[0], 14))
		if not GameInput.is_console():
			_table.add_child(UiTheme.label(line[1], 14))
		_table.add_child(UiTheme.label(GameInput.hint(line[2]), 18 if GameInput.nintendo else 14))


func _page(side):
	var panel = PanelContainer.new()
	side.add_child(panel)
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 10)
	panel.add_child(column)
	_pages.append(column)
	return column


func _entry(page, text: String, action):
	var button = UiTheme.button(text, action)
	button.add_font_override("font", U.font(20))
	button.align = Button.ALIGN_LEFT if page is GridContainer else Button.ALIGN_CENTER
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.rect_min_size = Vector2(236, 50)
	page.add_child(button)
	return button


## The list of worlds or the album, over this menu.
func _open(kind: String):
	var layer = get_parent()
	match kind:
		"worlds": _screen = WorldManager.new(_host.chosen, _host.slot)
		"avatar": _screen = AvatarRoom.new(_host.chosen)
		"passport": _screen = PassportScreen.new()
		"name": _screen = ProfileScreen.new()
		"visit": _screen = TogetherScreen.new()
		_: _screen = AlbumScreen.new()
	# The stage of the wardrobe fills the screen; the Earth need not be drawn.
	_host.visible = kind != "avatar"
	visible = kind != "avatar"
	_screen.connect("closed", self, "_close_screen")
	if kind == "worlds":
		_screen.connect("chosen", self, "_on_world_chosen")
	layer.add_child(_screen)


func _close_screen():
	_host.visible = true
	visible = true
	_screen.queue_free()
	_screen = null
	open()


func _on_world_chosen(slot: int):
	_host.slot = slot
	_host.enter()


func _fn_title_menu7():
	_show(_credits)


func _fn_title_menu0():
	_host.show_title(false)


func _fn_title_menu1():
	_show(_settings)


func _fn_title_menu2():
	_show(_help)


func _fn_title_menu3():
	get_tree().quit()


func _fn_title_menu4():
	_show(_buttons)


func _fn_title_menu5():
	_show(_buttons)


func _fn_title_menu6(_gamepad):
	_refresh()
