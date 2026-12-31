class_name Wardrobe
extends Control
## Gallery of looks and everything a Countryball may wear. The ball stands
## beside the panel and shows each choice at once.

const TILE = Vector2(126, 118)
const COLUMNS = 4

var _world
var _second = false
var _tabs = [["gallery", "Galeri"], ["liked", "Favorit"], ["own", "Milikku"], ["eyes", "Mata"], ["brows", "Alis"], ["cheeks", "Pipi"]]
var _tab = "gallery"
var _tab_button
var _signs = []
var _dots
var _grid
var _scroll
var _colors
var _own_row
var _note
var _last = ""
var _chosen_own = -1
var _asked = false
var _view = []
var _before = {}
var _studio
## Look -> the tiles that wait for its picture.
var _asked_for = {}


func _init(world, second = false):
	_world = world
	_second = second


func _ready():
	for slot in AccessoryLibrary.SLOTS:
		if slot[0] != "back" or _world.player.can_roll:
			_tabs.append(slot)
	_before = _world.look_of(_second)
	var body = _world.player2 if _second else _world.player
	var rig = _world.camera_rig
	_view = [rig.yaw, rig.pitch, rig.distance, rig.target]
	rig.target = body
	rig.yaw = body.visual.rotation.y + PI - 0.25
	rig.pitch = deg2rad(-8.0)
	rig.distance = 4.4
	rig.aside = 1.15
	var panel = PanelContainer.new()
	panel.set_anchors_and_margins_preset(Control.PRESET_CENTER_LEFT)
	panel.margin_left = 20
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(panel)
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 8)
	panel.add_child(column)

	var head = HBoxContainer.new()
	column.add_child(head)
	for direction in [-1, 1]:
		var step = UiTheme.button("", Cb.new(self, "_step_tab", [direction]))
		step.focus_mode = Control.FOCUS_NONE
		step.add_font_override("font", U.font(22))
		_signs.append(step)
	head.add_child(_signs[0])
	_tab_button = UiTheme.label("", 24)
	_tab_button.align = Label.ALIGN_CENTER
	_tab_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_tab_button)
	head.add_child(_signs[1])
	_dots = UiTheme.label("", 14, Color("a98f76"))
	_dots.align = Label.ALIGN_CENTER
	column.add_child(_dots)

	_scroll = ScrollContainer.new()
	_scroll.rect_min_size = Vector2(COLUMNS * (TILE.x + 4) + 14, 368)
	_scroll.scroll_horizontal_enabled = false
	_scroll.follow_focus = true
	column.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_scroll.add_child(_grid)

	_colors = HBoxContainer.new()
	column.add_child(_colors)
	for color in AccessoryLibrary.COLORS:
		var swatch = UiTheme.button("", Cb.new(self, "_paint", [color]))
		swatch.rect_min_size = Vector2(44, 32)
		for state in ["normal", "hover", "pressed"]:
			var style = UiTheme.box(Color(color), 8, 6)
			style.bg_color = Color(color)
			style.border_color = Color("c9b596")
			style.set_border_width_all(2)
			swatch.add_stylebox_override(state, style)
		_colors.add_child(swatch)
	_own_row = HBoxContainer.new()
	column.add_child(_own_row)
	_own_row.add_child(UiTheme.button("Ganti nama", Cb.new(self, "_rename")))
	_own_row.add_child(UiTheme.button("Hapus dari Milikku", Cb.new(self, "_forget")))

	var row = HBoxContainer.new()
	column.add_child(row)
	for entry in [["Acak", "Y", "_shuffle"], ["Simpan", "X", "_keep"], ["Polos", "Back", "_reset"], ["Favorit", "L3", "_like"], ["Selesai", "B", "close"]]:
		var button = UiTheme.button(U.t(entry[0]) + ("  " + GameInput.sign_of(entry[1]) if GameInput.using_gamepad else ""), Cb.new(self, entry[2]))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.icon = UiTheme.icon_for(entry[0])
		row.add_child(button)
	_note = UiTheme.label("", 14, Color("7a6656"))
	column.add_child(_note)
	_show_tab("gallery")


func close():
	var look = _world.look_of(_second)
	if not U.same(look, _before):
		_remember(_before)
	var rig = _world.camera_rig
	rig.yaw = _view[0]
	rig.pitch = _view[1]
	rig.distance = _view[2]
	rig.target = _view[3]
	rig.aside = 0.0
	_world.hud.close_overlay()


func _input(event):
	if event.is_echo():
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("build_cancel"):
		close()
	elif event.is_action_pressed("photo_filter"):
		_step_tab(1)
	elif event.is_action_pressed("build_prev_category") and not event.is_action_pressed("build_duplicate"):
		_step_tab(-1)
	elif event.is_action_pressed("build_toggle") and GameInput.using_gamepad:
		_shuffle()
	elif event.is_action_pressed("build_rotate") and GameInput.using_gamepad:
		_keep()
	elif event.is_action_pressed("photo_face") and GameInput.using_gamepad:
		_reset()
	elif event.is_action_pressed("build_grid"):
		_like()
	else:
		return
	get_viewport().set_input_as_handled()


func _step_tab(direction: int):
	for i in _tabs.size():
		if _tabs[i][0] == _tab:
			_show_tab(_tabs[posmod(i + direction, _tabs.size())][0])
			return


func _show_tab(id: String):
	_tab = id
	_chosen_own = -1
	_asked = false
	for key in _asked_for:
		_asked_for[key] = []
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	var line = PoolStringArray()
	for entry in _tabs:
		if entry[0] == id:
			_tab_button.text = entry[1]
		line.append("[ %s ]" % U.t(entry[1]) if entry[0] == id else "·")
	_dots.text = "  ".join(line)
	for i in 2:
		_signs[i].text = GameInput.sign_of(["LB", "RB"][i]) if GameInput.using_gamepad else ["<", ">"][i]
	var folder = "res://assets/icons/avatars/"
	match id:
		"gallery":
			for preset in AvatarLibrary.presets(_world.config["id"]):
				_add(preset["name"], _preset_picture(preset), "_use", preset)
		"liked":
			for preset in AvatarLibrary.presets(_world.config["id"]):
				if preset["id"] in _liked():
					_add(preset["name"], _preset_picture(preset), "_use", preset)
		"own":
			for look in AvatarLibrary.own():
				_add(look["name"], _picture_for(look), "_use_own", _grid.get_child_count())
			for look in _recent():
				_add("Baru dipakai", _picture_for(look), "_use", look)
		"eyes", "brows", "cheeks":
			for option in {"eyes": FaceLibrary.EYES, "brows": FaceLibrary.BROWS, "cheeks": FaceLibrary.CHEEKS}[id]:
				_add(option[1], "%s%s_%s.png" % [folder, id, option[0]], "_use_face", option[0])
		_:
			_add("Tanpa", "", "_take_off", id)
			for choice in AccessoryLibrary.choices():
				if choice[3] == id:
					_add(choice[1], "%sitem_%s.png" % [folder, choice[0]], "_put_on", choice)
	_colors.visible = not (id in ["gallery", "liked", "own", "eyes", "brows", "cheeks"])
	_own_row.visible = id == "own"
	UiTheme.keep_rows(_grid)
	_scroll.scroll_vertical = 0
	_say("")
	if id == "own" and _grid.get_child_count() == 0:
		_say("Belum ada. Tekan Simpan untuk menyimpan gaya yang sedang dipakai.")
	if id == "liked" and _grid.get_child_count() == 0:
		_say("Belum ada. Pilih gaya di Galeri, lalu tekan Favorit.")
	_refresh()
	if _grid.get_child_count() > 0:
		_grid.get_child(0).call_deferred("grab_focus")


func _add(text: String, picture, action: String, value):
	var tile = UiTheme.tile(text, picture, TILE, Cb.new(self, action, [value]))
	tile.set_meta("value", value)
	_grid.add_child(tile)


func _preset_picture(preset: Dictionary):
	return AvatarLibrary.picture(_world.config["id"], preset["id"])


func _liked():
	var saved = SaveManager.load_settings().get("liked_looks")
	return saved if typeof(saved) == TYPE_ARRAY else []


## Marks the ready look that is worn now, or takes the mark away.
func _like():
	var now = _now()
	for preset in AvatarLibrary.presets(_world.config["id"]):
		if U.same(AvatarLibrary.fitting(preset, _world.player.can_roll), now):
			var list = _liked().duplicate()
			var on = not (preset["id"] in list)
			if on:
				list.append(preset["id"])
			else:
				list.erase(preset["id"])
			SaveManager.set_setting("liked_looks", list)
			if _tab == "liked":
				_show_tab("liked")
			_say("%s: %s" % [U.t(preset["name"]), U.t("masuk ke Favorit" if on else "keluar dari Favorit")])
			return
	_say("Pilih dulu gaya dari Galeri. Gaya buatanmu bisa disimpan di Milikku.")


## Looks that the player made have their picture taken now; until it is there
## the first thing worn stands for them.
func _picture_for(look: Dictionary):
	var bare = AvatarLibrary.fitting(look, _world.player.can_roll)
	var key = _world.config["id"] + JSON.print(bare)
	if St.look_pictures.has(key):
		return St.look_pictures[key]
	if _studio == null:
		_studio = LookStudio.new()
		add_child(_studio)
		_studio.connect("taken", self, "_on_taken")
	if not _asked_for.has(key):
		_asked_for[key] = []
		_studio.ask(key, load(_world.config["flag"]), bare)
	_asked_for[key].append(_grid.get_child_count())
	for entry in look["accessories"]:
		return "res://assets/icons/avatars/item_%s.png" % entry["type"]
	return "res://assets/icons/avatars/eyes_%s.png" % look["eyes"]


func _on_taken(key, image):
	var picture = ImageTexture.new()
	picture.create_from_image(image, Texture.FLAG_FILTER)
	if St.look_pictures.size() >= LookStudio.MAX_KEPT:
		St.look_pictures.clear()
	St.look_pictures[key] = picture
	if _tab == "own":
		for place in _asked_for[key]:
			if place < _grid.get_child_count():
				_grid.get_child(place).get_node("Picture").texture = picture
	_asked_for.erase(key)


func _use(look: Dictionary):
	_wear(AvatarLibrary.sanitize(look))


func _use_own(index: int):
	_chosen_own = index
	_asked = false
	_wear(AvatarLibrary.sanitize(AvatarLibrary.own()[index]))


func _use_face(id: String):
	var look = _now()
	look[_tab] = id
	_wear(look)


func _take_off(slot: String):
	var look = _now()
	look["accessories"] = _others(look, slot)
	_wear(look)


func _put_on(choice: Array):
	var look = _now()
	var worn = _worn_in(choice[3])
	look["accessories"] = _others(look, choice[3])
	if worn == null or worn["type"] != choice[0]:
		look["accessories"].append({"type": choice[0], "color": choice[2]})
	_wear(look)
	if choice[3] == "hair" and U.any(look["accessories"], Cb.new(self, "_fn_covers", [])):
		_say("Rambut tersembunyi di bawah penutup kepala ini.")


func _paint(color: String):
	var look = _now()
	for entry in look["accessories"]:
		if AccessoryLibrary.slot_of(entry["type"]) == _tab:
			entry["color"] = color
			_wear(look)
			return
	_say("Pilih barangnya dulu, lalu warnanya.")


func _shuffle():
	_wear(AvatarLibrary.random())


func _reset():
	_wear(AvatarLibrary.PLAIN.duplicate(true))


func _keep():
	var own = AvatarLibrary.own()
	if own.size() >= AvatarLibrary.MAX_OWN:
		_say(U.t("Milikku sudah penuh (%d). Hapus satu dulu.") % AvatarLibrary.MAX_OWN)
		return
	var look = _now()
	look["name"] = AvatarLibrary.free_name(own)
	own.append(look)
	AvatarLibrary.keep(own)
	if _tab == "own":
		_show_tab("own")
	_say("Tersimpan di Milikku sebagai \"%s\"." % look["name"])


## A console has no keyboard here, so names come from a list.
func _rename():
	var own = AvatarLibrary.own()
	if _chosen_own < 0 or _chosen_own >= own.size():
		_say("Pilih dulu gaya yang ingin diberi nama.")
		return
	own[_chosen_own]["name"] = AvatarLibrary.free_name(own, own[_chosen_own]["name"])
	AvatarLibrary.keep(own)
	_grid.get_child(_chosen_own).get_node("Words").text = own[_chosen_own]["name"]


func _forget():
	var own = AvatarLibrary.own()
	if _chosen_own < 0 or _chosen_own >= own.size():
		_say("Pilih dulu gaya yang ingin dihapus.")
	elif not _asked:
		_asked = true
		_say("Tekan sekali lagi untuk menghapus \"%s\"." % own[_chosen_own]["name"])
	else:
		own.remove(_chosen_own)
		AvatarLibrary.keep(own)
		_show_tab("own")


func _recent():
	var result = []
	var saved = SaveManager.load_settings().get("recent_looks")
	if typeof(saved) == TYPE_ARRAY:
		for look in saved:
			if result.size() < 4:
				result.append(AvatarLibrary.sanitize(look))
	return result


func _remember(look: Dictionary):
	var list = [look]
	for other in _recent():
		if not U.same(other, look) and list.size() < 4:
			list.append(other)
	SaveManager.set_setting("recent_looks", list)


func _now():
	return _world.look_of(_second).duplicate(true)


func _wear(look: Dictionary):
	_world.wear(look, _second)
	_say("")
	_refresh()


func _worn_in(slot: String):
	for entry in _world.look_of(_second)["accessories"]:
		if AccessoryLibrary.slot_of(entry["type"]) == slot:
			return entry
	return null


func _others(look: Dictionary, slot: String):
	var result = []
	for entry in look["accessories"]:
		if AccessoryLibrary.slot_of(entry["type"]) != slot:
			result.append(entry)
	return result


func _refresh():
	var look = _world.look_of(_second)
	for tile in _grid.get_children():
		var value = tile.get_meta("value")
		var on = false
		match _tab:
			"gallery", "liked":
				on = U.same(AvatarLibrary.fitting(value, _world.player.can_roll), look)
			"own":
				on = typeof(value) == TYPE_INT and value == _chosen_own
			"eyes", "brows", "cheeks":
				on = look[_tab] == value
			_:
				var worn = _worn_in(_tab)
				on = worn == null if typeof(value) == TYPE_STRING else worn != null and worn["type"] == value[0]
		tile.set_pressed_no_signal(on)
		tile.get_node("Words").add_color_override("font_color", UiTheme.CREAM if on else UiTheme.INK)


func _say(text: String):
	_note.text = text if text != "" else GameInput.hint("{RS} putar   {LT}{RT} zoom   {A} pakai") if GameInput.using_gamepad else "Seret mouse di samping panel untuk memutar"


func _fn_covers(entry):
	return AccessoryLibrary.slot_of(entry["type"]) == "head" and not (entry["type"] in AccessoryLibrary.OPEN_HATS)
