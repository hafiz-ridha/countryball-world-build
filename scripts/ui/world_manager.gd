class_name WorldManager
extends ScreenPanel
## All worlds of one country: open, name, copy, delete and fill them. A on a
## world shows what can be done with it; A on an empty place starts a new one.

const LAYOUTS = [["town", "Kota lengkap"], ["village", "Desa kecil"], ["empty", "Lahan kosong"]]

## Gets the chosen slot.
signal chosen(slot)
signal country_changed(country)

var _country = {}
var _slot = 1
## The slot that is being played, 0 in the main menu.
var _playing = 0
var _rows = []
var _picture
var _about
var _actions
var _new
var _box
## True while a button on the right is in hand.
var _in_deeds = false


func _init(country: Dictionary, slot: int, playing = 0):
	_country = country
	_slot = slot
	_playing = playing
	_title = U.t("Dunia %s") % U.t(country["name"])


func fill():
	var both = HBoxContainer.new()
	both.add_constant_override("separation", 16)
	column.add_child(both)
	var list = VBoxContainer.new()
	list.rect_min_size.x = 520
	both.add_child(list)
	_new = UiTheme.button("Dunia baru", Cb.new(self, "_new_world"))
	_new.align = Button.ALIGN_LEFT
	_new.rect_min_size.y = 50
	list.add_child(_new)
	for i in SaveManager.SLOT_COUNT:
		var row = UiTheme.button("", Cb.new(self, "_press", [i + 1]), true)
		row.align = Button.ALIGN_LEFT
		row.clip_text = true
		row.rect_min_size.y = 52
		row.connect("focus_entered", self, "_select", [i + 1])
		_rows.append(row)
		list.add_child(row)
	var side = VBoxContainer.new()
	side.rect_min_size.x = 400
	both.add_child(side)
	_picture = TextureRect.new()
	_picture.expand = true
	_picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_picture.rect_min_size = Vector2(400, 200)
	side.add_child(_picture)
	_about = UiTheme.label("", 15)
	_about.autowrap = true
	_about.rect_min_size = Vector2(400, 62)
	side.add_child(_about)
	_actions = GridContainer.new()
	_actions.columns = 2
	side.add_child(_actions)
	var line = GameInput.hint("{Up}{Down} dunia   {A} pilih   {Y} ganti nama   {X} hapus" if GameInput.using_gamepad else "Del: hapus   M: ganti nama")
	if _playing == 0:
		line += GameInput.hint("   {LB}{RB} negara lain" if GameInput.using_gamepad else "   PgUp/PgDn: negara lain")
	column.add_child(UiTheme.label(line, 16))
	var at = _playing if _playing > 0 else U.clampi(_slot, 1, SaveManager.SLOT_COUNT)
	_slot = 0
	_select(at)


func focus_first():
	_rows[_slot - 1].grab_focus()


func _select(slot: int):
	if slot == _slot:
		_mark()
		return
	_slot = slot
	_refresh()


## A press on a row: an empty place asks for a new world, a world shows what
## can be done with it, with the most usual in hand.
func _press(slot: int):
	_select(slot)
	if slot == _playing:
		if SaveManager.summary(_country["id"], slot)["state"] == "empty":
			return
	elif SaveManager.summary(_country["id"], slot)["state"] == "empty":
		_ask_layout()
		return
	if _actions.get_child_count() > 0:
		_actions.get_child(0).grab_focus()


## A question over this screen; the answer goes to `method`.
func _ask(words: String, options: Array, first: int, method: String):
	if _box != null:
		return
	_box = ChoiceBox.new(words, options, first)
	_box.connect("picked", self, "_answered", [method])
	add_child(_box)


func _answered(value, method: String):
	_box = null
	focus_first()
	call(method, value)


## The first empty place, ready to be filled.
func _new_world():
	var free = SaveManager.first_empty(_country["id"], _playing)
	if free == 0:
		say("Semua slot terisi. Pilih satu dunia, lalu tekan Hapus.")
		return
	_select(free)
	_ask_layout()


func _ask_layout():
	_ask(U.t("Dunia baru di slot %d. Mau mulai dari mana?") % _slot, layouts_and_no(), 0, "_begin_if")


static func layouts_and_no():
	var result = []
	for layout in LAYOUTS:
		result.append([layout[1], layout[0]])
	return result + [["Batal", ""]]


func _begin_if(layout: String):
	if layout != "":
		_begin(layout)


func _process(_delta: float):
	# B in the list of deeds goes back to the worlds first.
	_in_deeds = _box == null and get_focus_owner() != null and get_focus_owner().get_parent() == _actions


func _input(event):
	if _box != null:
		return
	if _in_deeds and GameInput.using_gamepad and event.is_action_pressed("build_cancel"):
		get_viewport().set_input_as_handled()
		focus_first()
		return
	for entry in [["menu_prev", -1], ["menu_next", 1]]:
		if _playing == 0 and event.is_action_pressed(entry[0]):
			get_viewport().set_input_as_handled()
			_other_country(entry[1])
			return
	var state = SaveManager.summary(_country["id"], _slot)["state"]
	if event.is_action_pressed("menu_delete"):
		get_viewport().set_input_as_handled()
		if state == "empty" or state == "unreadable" or _slot == _playing:
			say("Dunia ini sedang dimainkan. Buka dunia lain dulu, lalu hapus yang ini." if _slot == _playing else "Tidak ada yang dihapus di slot ini.")
		else:
			_remove()
	elif event.is_action_pressed("menu_more"):
		get_viewport().set_input_as_handled()
		if state != "empty" and state != "unreadable":
			_rename()


func _other_country(by: int):
	var all = Countries.all()
	_country = all[posmod(all.find(_country) + by, all.size())]
	head.get_child(0).text = U.t("Dunia %s") % U.t(_country["name"])
	emit_signal("country_changed", _country)
	say("")
	_refresh()
	focus_first()


func _mark():
	for i in _rows.size():
		_rows[i].set_pressed_no_signal(i + 1 == _slot)


func _refresh():
	var id = _country["id"]
	for i in _rows.size():
		var saved = SaveManager.summary(id, i + 1)
		var here = "  (sedang dimainkan)" if i + 1 == _playing else ""
		match saved["state"]:
			"empty":
				_rows[i].text = U.t("%d.  Kosong%s") % [i + 1, U.t(here) if here != "" else U.t(" - tekan untuk dunia baru")]
				_rows[i].icon = preload("res://assets/icons/menu/plus.svg")
			"unreadable":
				_rows[i].text = U.t("%d.  Tidak terbaca") % (i + 1)
				_rows[i].icon = preload("res://assets/icons/menu/no.svg")
			_:
				_rows[i].text = "%d.  %s%s" % [i + 1, saved["name"], U.t(here) if here != "" else ""]
				_rows[i].icon = preload("res://assets/icons/menu/world.svg")
	_mark()
	var saved = SaveManager.summary(id, _slot)
	var state = saved["state"]
	var picture = SaveManager.read_picture("user://" + SaveManager.picture_of(id, _slot), 0)
	_picture.texture = picture if picture != null and state != "empty" else load(_country["preview"])
	_picture.modulate = Color(1, 1, 1, 0.4 if state == "empty" else 1.0)
	var focus = get_focus_owner()
	if focus != null and focus.get_parent() == _actions:
		# These buttons go; the choice must not go with them.
		_rows[_slot - 1].grab_focus()
	for old in _actions.get_children():
		_actions.remove_child(old)
		old.queue_free()
	if state == "empty":
		_about.text = "Slot ini kosong. Pilih awal dunia barumu."
		if _slot == _playing:
			_about.text = "Dunia ini sedang dimainkan dan belum disimpan."
		else:
			for layout in LAYOUTS:
				_add(layout[1], "_begin", [layout[0]])
			if SaveManager.can_bring_back(id):
				_add("Kembalikan yang dihapus", "_bring_back")
	elif state == "unreadable":
		_about.text = "Dunia ini dibuat versi lain atau berkasnya rusak. Isinya tidak akan ditimpa."
	else:
		_about.text = U.t("%d objek, dimainkan %d menit\nDisimpan: %s") % [saved["objects"], saved["minutes"], saved["saved_at"]]
		if _slot != _playing:
			_add("Buka", "_open")
			_add("Hapus", "_remove")
			_add("Ganti dunia baru", "_again")
		_add("Ganti nama", "_rename")
		_add("Salin", "_copy")
		if _slot != _playing:
			for kept in SaveManager.backups(id, _slot):
				_add(U.t("Kembali ke %s") % str(kept["saved_at"]).left(16) if str(kept["saved_at"]) != "Tersimpan" else U.t("Kembali ke cadangan %d") % kept["index"], "_use_backup", [kept["index"]])


func _add(text: String, method: String, binds = []):
	var button = UiTheme.button(text, Cb.new(self, method, binds))
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.rect_min_size.x = 196
	_actions.add_child(button)


func _begin(layout: String):
	St.new_world_layout = layout
	emit_signal("chosen", _slot)


func _open():
	emit_signal("chosen", _slot)


func _rename():
	var name_now = SaveManager.next_name(_country["id"], _slot)
	if SaveManager.rename_world(_country["id"], _slot, name_now):
		if _slot == _playing:
			emit_signal("name_changed", name_now)
		_rows[_slot - 1].text = "%d.  %s" % [_slot, name_now]
		say(U.t("Nama sekarang: %s. Tekan lagi untuk nama lain.") % name_now)
	else:
		say("Nama gagal disimpan")


signal name_changed(name_now)


func _copy():
	var to = SaveManager.duplicate_world(_country["id"], _slot)
	say(U.t("Disalin ke slot %d") % to if to > 0 else "Semua slot terisi. Hapus satu dunia dulu.")
	_refresh()
	focus_first()


func _remove():
	var saved = SaveManager.summary(_country["id"], _slot)
	_ask(U.t("Hapus %s dengan %d objek? Dunia yang terakhir dihapus masih bisa dikembalikan.") % [U.t(saved["name"]), saved["objects"]], [["Batal", ""], ["Ya, hapus", "yes"]], 0, "_remove_if")


func _remove_if(answer: String):
	if answer == "":
		return
	say("Dihapus. Slot ini siap untuk dunia baru." if SaveManager.delete_world(_country["id"], _slot) else "Gagal menghapus")
	_refresh()
	focus_first()


## Another world in this place. The present one can be brought back.
func _again():
	_ask(U.t("Ganti isi slot %d dengan dunia baru? Yang sekarang masih bisa dikembalikan dari slot kosong.") % _slot, layouts_and_no(), LAYOUTS.size(), "_replace_if")


func _replace_if(layout: String):
	if layout == "":
		return
	if SaveManager.delete_world(_country["id"], _slot):
		_begin(layout)
	else:
		say("Gagal memulai ulang")


func _use_backup(index: int):
	say("Dunia dikembalikan ke cadangan itu." if SaveManager.use_backup(_country["id"], _slot, index) else "Tidak bisa dikembalikan")
	_refresh()
	focus_first()


func _bring_back():
	var to = SaveManager.bring_back(_country["id"])
	say(U.t("Dikembalikan ke slot %d") % to if to > 0 else "Tidak bisa dikembalikan")
	_refresh()
	focus_first()
