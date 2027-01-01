class_name Hud
extends CanvasLayer
## Exploration hints, the building panel and the pause menu.

const BROWSE = ["build_prev_category", "build_next_category", "build_prev_item", "build_next_item"]

var world
var overlay
var _root
var _hint
var _toast
var _prompt
var _toast_left: float = 0.0
var _build_button
var _panel
var _tabs
var _tab_signs = []
var _items
var _status
var _tools = {}
var _crosshair
var _menu
var _menu_first
var _category = ""
var _fps
var _clock
var _sky_icons = []
var _sky_now = ""
var _choices = {}
var _page: int = 0
var _pages
var _shelf
## The panel can be folded to a slim bar, to see more of the land.
var folded = false
var _fold_button
var _open_parts = []
var _fold_held = -1.0
var _filter: int = 0
var _filter_button
var _favourites = []
var _recent = []
var _prompt2
var _help
var _tip
var _tip_left: float = 0.0
var _tips = []
var _tips_seen = []
var _tip_wait: float = 6.0
var _together
var _wardrobe2
var _caption
var _caption_left: float = 0.0
var _bars
var _bar
var _bar2
var _bag_swapped = false
var _drag = DragFrom.new()
var _touch = TouchPad.new()
var lesson = Tutorial.new()
## Buttons that make no sense in the world of a friend.
var _own_only = []
var map
## The mission of the Academy.
var quest
var _lesson_button
var _kept_last = -1

const PER_PAGE = 10
## Two shelves of the player's own behind the categories of the country.
const OWN = [["hotbar", "Hotbar"], ["favourite", "Favorit"], ["recent", "Terakhir dipakai"]]


func _ready():
	_root = Control.new()
	_root.theme = UiTheme.create()
	_root.set_anchors_preset(Control.PRESET_WIDE)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)
	_drag.sheet = world.config["id"]
	_drag.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_drag)
	lesson.hud = self
	add_child(lesson)
	_touch.hud = self
	_root.add_child(_touch)
	Guard.step("layar build header")
	_build_header()
	Guard.step("layar build panel")
	_build_panel()
	Guard.step("layar build menu")
	_build_menu()
	GameInput.connect("device_changed", self, "_fn_hud0")
	world.get_node("BuildController").connect("changed", self, "refresh")
	world.get_node("BuildController").connect("wants_filter", self, "_next_filter")
	world.get_node("BuildController").connect("wants_favourite", self, "_toggle_favourite")
	_category = world.objects_catalog().categories[0]["id"]
	_favourites = _own_items("favourites")
	_recent = _own_items("recent_items")
	var seen = SaveManager.load_settings().get("tips_seen", [])
	_tips_seen = seen.duplicate() if typeof(seen) == TYPE_ARRAY else []
	Guard.step("layar fill tabs")
	_fill_tabs()
	Guard.step("layar fill items")
	_fill_items()


func toast(text: String, is_error: bool):
	_toast.text = text
	_toast.add_stylebox_override("normal", UiTheme.box(Color("b8321f") if is_error else UiTheme.INK, 14, 10))
	_toast.modulate.a = 1.0
	_toast_left = 3.5 if is_error else 2.0


func refresh():
	# Children become ready before the world has filled in its references.
	if world.hud == null:
		return
	var pad = GameInput.using_gamepad
	var on = world.building
	_panel.visible = on
	_build_button.icon = UiTheme.icon_for("Selesai" if on else "Bangun")
	_build_button.text = U.t("Selesai" if on else "Bangun") + ("  " + GameInput.sign_of("Y") if pad else ("" if GameInput.touching else "  [%s]" % GameInput.key_of("build_toggle")))
	_crosshair.visible = on and pad
	map._name_button()
	_hint.visible = not on
	var quiet = world.life.quiet
	if pad:
		_hint.text = GameInput.hint(U.t("{LS} gerak   {Jump} lompat   %s{RS} kamera   {ZoomOut}{ZoomIn} zoom%s   {Start} menu") % [U.t("{Roll} gelinding   ") if world.player.can_roll else "", "" if quiet else U.t("   {Prev}{Next} hotbar   {Bag} tas")])
	else:
		var words = U.t("WASD: gerak   {Jump}: lompat   %sSeret mouse: kamera%s") % [U.t("{Roll}: menggelinding   ") if world.player.can_roll else "", "" if quiet else U.t("   1-9: hotbar   {Bag}: tas")]
		for token in GameInput.TOKENS:
			words = words.replace("{%s}" % token, GameInput.key_of(GameInput.TOKENS[token]))
		_hint.text = words
		if GameInput.touching:
			_hint.text = "Geser lingkaran untuk jalan, geser layar untuk melihat"
	if on:
		_note_recent()
		_refresh_build()


func open_menu():
	# The picture of this world is what the player saw just now.
	var seen = get_viewport().get_texture()
	world.picture = seen.get_data() if seen != null else null
	if world.picture != null:
		world.picture.flip_y()
	_together.text = "Pemain 2 keluar" if world.player2 != null else ("Batal menunggu" if GameInput.waiting else "Main berdua")
	_wardrobe2.visible = world.player2 != null
	_lesson_button.text = "Hentikan pelajaran" if lesson.running() else "Belajar bermain"
	_refresh_choices()
	_menu.visible = true
	# With a friend here the world goes on.
	get_tree().paused = world.shared == null
	world.controller.enabled = world.shared == null
	for button in _own_only:
		button.disabled = world.visiting
	for button in _choices:
		button.disabled = world.visiting
	_together.disabled = world.shared != null
	_menu_first.grab_focus()


## The bag with everything to build with and to eat.
func open_bag(hands):
	_open_bag(BagScreen.new(world, hands), hands)


## What a stall, or the picnic basket, has to offer.
func open_food(hands, place):
	_open_bag(BagScreen.new(world, hands, place, true), hands, true)


## Learning: everything, or what belongs to a school or a museum.
func open_academy(hands, subjects = []):
	if overlay == null:
		_open_bag(AcademyScreen.new(world, subjects), hands, true)


## Cooking with whatever one likes, at a stove, a barbecue or anywhere.
func open_cooking(hands, tool_id: String):
	var screen = BagScreen.new(world, hands, null, true)
	screen.cook_with = tool_id
	_open_bag(screen, hands, true)


func _open_bag(screen, hands, stay = false):
	if overlay != null:
		return
	screen.connect("closed", self, "close_overlay")
	# The second player leafs through it with their own controller.
	var swaps = hands.second and not world.second_builds and GameInput.second >= 0
	open_overlay(screen, stay, swaps)


## Ids of the things that are marked with a heart, food included.
func favourites():
	var result = []
	for id in _favourites:
		if world.objects_catalog().items.has(id) or world.foods.has(id):
			result.append(id)
	return result


func toggle_favourite_of(id: String):
	if id in _favourites:
		_favourites.erase(id)
	else:
		_favourites.append(id)
	SaveManager.set_setting("favourites_" + world.config["id"], _favourites)
	_fill_items()


func open_overlay(control, stay = false, swaps = false):
	close_menu()
	world.set_building(false)
	if not stay:
		world.stop_pastimes()
	if swaps:
		_bag_swapped = true
		GameInput.swap()
	overlay = control
	overlay.theme = _root.theme
	overlay.set_anchors_preset(Control.PRESET_WIDE)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.visible = false
	world.controller.enabled = false
	if world.controller2 != null:
		world.controller2.enabled = false
	add_child(overlay)


func close_overlay():
	if overlay == null:
		return
	overlay.queue_free()
	if _bag_swapped:
		_bag_swapped = false
		GameInput.swap()
	if world.controller2 != null:
		world.controller2.enabled = true
	overlay = null
	_root.visible = true
	world.controller.enabled = true
	refresh()


## Words for sounds that tell something, for who does not hear them.
func caption(text: String):
	if SaveManager.load_settings().get("captions", false) != true or text == "":
		return
	_caption.text = "( %s )" % U.t(text)
	_caption.visible = true
	_caption_left = 2.6


func close_menu():
	if _menu.visible and overlay == null and not world.building:
		world.controller.enabled = true
	_menu.visible = false
	get_tree().paused = false


func _process(delta: float):
	_browse(delta)
	var clock = world.life.clock
	var here = world.zones.at(world.camera_rig.global_translation if world.building else world.player.global_translation)
	var sky = "%s %s" % [WorldClock.NAMES[clock.period()], Weather.NAMES[world.life.weather.kind]]
	if sky != _sky_now:
		_sky_now = sky
		_sky_icons[0].texture = UiTheme.icon_for(WorldClock.NAMES[clock.period()])
		_sky_icons[1].texture = UiTheme.icon_for(Weather.NAMES[world.life.weather.kind])
	_clock.text = "%s  %s, %s%s" % [clock.text(), U.t(WorldClock.NAMES[clock.period()]), U.t(Weather.NAMES[world.life.weather.kind]), "  -  " + U.t(Zones.info(here["kind"])[1]) if not here.empty() else ""]
	# The world opens step by step; before the end some of it is not there.
	if world._built:
		_place_bars()
		_show_prompts()
		_show_tips(delta)
	if _fps != null:
		_fps.text = U.t("%d fps  %d gambar") % [Engine.get_frames_per_second(), Performance.get_monitor(Performance.RENDER_DRAW_CALLS_IN_FRAME)]
	_caption_left -= delta
	_caption.visible = _caption_left > 0.0
	_toast_left -= delta
	if _toast_left < 0.0:
		_toast.modulate.a = move_toward(_toast.modulate.a, 0.0, delta * 3.0)


func _show_prompts():
	var words = _words_for(world.controller, world.player)
	_prompt.visible = words != "" and not world.building
	if _prompt.visible:
		_prompt.text = words if GameInput.touching else "%s   %s" % [GameInput.hint("{Use}"), words]
	var second = _words_for(world.controller2, world.player2) if world.player2 != null else ""
	_prompt2.visible = second != "" and not world.building
	if _prompt2.visible:
		_prompt2.text = U.t("Pemain 2:  %s   %s") % [GameInput.hint("{Use}"), second]
	var help = world.pastimes.help()
	_help.visible = help != "" and not world.building
	if _help.visible and _help.text != help:
		_help.text = help
	_hint.visible = not world.building and not _help.visible


func _words_for(hands, body):
	if hands == null or hands.pastimes.kind != "":
		return ""
	match hands.target():
		"pastime":
			return hands.pastimes.prompt()
		"friend":
			return "Sapa temanmu"
		"share":
			return hands.hands.share_words()
		"place":
			return hands.hands.place_words()
		"hand":
			return hands.hands.prompt()
		"resident":
			return world.npcs.words_for(hands.character)
		"animal":
			return hands.animal_words()
		"landmark":
			return U.t("Kisah %s") % U.t(world.landmarks.definition["name"])
	return ""


# --- Tips ------------------------------------------------------------------------

## Shows a tip once ever, when its moment comes.
func tip(id: String, text: String):
	if id in _tips_seen or SaveManager.load_settings().get("tips", true) != true:
		return
	_tips_seen.append(id)
	_tips.append(text)
	SaveManager.set_setting("tips_seen", _tips_seen)


func _show_tips(delta: float):
	if lesson.running():
		lesson.watch()
		_tip.visible = lesson.running() and overlay == null
		if lesson.running():
			_tip.text = lesson.words()
		_tip_left = 0.0
		return
	_tip_wait -= delta
	if _tip_wait <= 0.0 and _tip_left <= 0.0:
		_tip_wait = 1.5
		_look_for_tips()
	if _tip_left > 0.0:
		_tip_left -= delta
		if _tip_left <= 0.0:
			_tip.visible = false
			_tip_wait = 8.0
	elif not _tips.empty():
		_tip.text = GameInput.hint(_tips.pop_front())
		_tip.visible = true
		_tip_left = 9.0


func _look_for_tips():
	var pad = GameInput.using_gamepad
	if world.building:
		tip("build", "{LB}{RB} ganti rak, {Left}{Right} ganti barang, {A} taruh." if pad else "Tab ganti rak, klik gambar barang, lalu klik tanah.")
		tip("area", "{Back} menandai area untuk memindah atau menyalin banyak benda sekaligus." if pad else "X menandai area untuk memindah atau menyalin banyak benda sekaligus.")
		return
	tip("walk", "Jalan-jalan dulu! Kalau ada tulisan oranye di bawah, tekan {Use}." if pad else "Jalan-jalan dulu! Kalau ada tulisan oranye di bawah, tekan {Use}.")
	if world.pastimes.prompt().begins_with("Kemudikan"):
		tip("drive", "Kendaraan ini bisa dikemudikan. Tidak ada bensin dan tidak bisa rusak.")
	if world.pastimes.kind == "" and "walk" in _tips_seen:
		tip("build_start", "Tekan {Y} kapan saja untuk membangun." if pad else "Tekan {Build} kapan saja untuk membangun.")
	if "build" in _tips_seen:
		tip("menu", "Di menu {Start} ada Penampilan, Mode Foto, Panduan, dan Main Berdua." if pad else "Di menu (Esc) ada Penampilan, Mode Foto, Panduan, dan Main Berdua.")


## Takes over the size of the words.
func use_settings():
	var size = 22 if SaveManager.load_settings().get("big_text", false) == true else 17
	for label in [_hint, _prompt, _prompt2, _help, _toast, _tip, _status, _caption]:
		label.add_font_override("font", U.font(size - (2 if label == _hint and size > 17 else 0)))


func _input(event):
	if overlay != null:
		return
	if _menu.visible:
		if event.is_action_pressed("pause") or event.is_action_pressed("build_cancel"):
			close_menu()
			get_viewport().set_input_as_handled()
		return
	if not world.building:
		if event.is_action_pressed("map") and not event.is_echo():
			map.next()
			get_viewport().set_input_as_handled()
		return
	# What they do is read in _browse(); here they only stay out of the panel.
	for action in BROWSE:
		if event.is_action_pressed(action) and not (action == "build_prev_category" and event.is_action_pressed("build_duplicate") and world.builder.can_duplicate()):
			get_viewport().set_input_as_handled()


## The buttons that leaf through the categories and items.
func _browse(delta: float):
	if not world.building or _menu.visible or overlay != null:
		GameInput.hold_off(BROWSE)
		return
	var copies = Input.is_action_pressed("build_duplicate") and world.builder.can_duplicate()
	_read_fold(delta)
	if GameInput.repeats("build_next_category", delta):
		_cycle_category(1)
	if copies:
		GameInput.hold_off(["build_prev_category"])
	elif GameInput.repeats("build_prev_category", delta):
		_cycle_category(-1)
	if GameInput.repeats("build_next_item", delta):
		_cycle_item(1)
	if GameInput.repeats("build_prev_item", delta):
		_cycle_item(-1)


## The fold button: a tap folds the panel or opens it, holding it puts what is
## in hand on the next quick slot.
func _read_fold(delta: float):
	if Input.is_action_just_pressed("build_fold"):
		_fold_held = 0.0
	if _fold_held < 0.0:
		return
	_fold_held += delta
	if _fold_held > 0.5:
		_fold_held = -1.0
		keep_in_hotbar()
	elif not Input.is_action_pressed("build_fold"):
		_fold_held = -1.0
		fold(not folded)


func fold(on: bool):
	folded = on
	SaveManager.set_setting("panel_folded", on)
	if on and world.building:
		toast(U.t("Rak dilipat. Tekan %s untuk membukanya.") % (GameInput.sign_of("Down") if GameInput.using_gamepad else "V"), false)
	refresh()


## Puts the thing in hand on the first free quick slot, else on the next one.
func keep_in_hotbar():
	var b = world.builder
	var id = b.item_id if b.tool_now == BuildController.Tool.PLACE else ""
	if id == "" or world.landmarks.is_landmark(id):
		toast("Pilih barang dulu, baru simpan ke hotbar", false)
		return
	var inventory = world.builder_hands().inventory
	var at = -1
	for i in Inventory.SLOTS:
		if inventory.slots[i] != null and inventory.slots[i]["id"] == id:
			at = i
	if at < 0:
		at = inventory.slots.find(null)
	if at < 0:
		at = posmod(_kept_last + 1, Inventory.SLOTS)
	_kept_last = at
	var color = b.color_now()
	inventory.index = -1  # so that this does not take something else in hand
	inventory.put(at, id, color)
	toast(U.t("%s masuk ke hotbar nomor %d") % [U.t(world.objects_catalog().items[id]["name"]), at + 1], false)


func _cycle_category(direction: int):
	if folded:
		world.builder_hands().inventory.step(direction)
		return
	var ids = []
	for category in world.objects_catalog().categories:
		ids.append(category["id"])
	for own in OWN:
		if not _list(own[0]).empty():
			ids.append(own[0])
	_show_category(ids[posmod(ids.find(_category) + direction, ids.size())])
	# Whoever is placing goes on with the first thing of the new category.
	if world.builder.tool_now == BuildController.Tool.PLACE:
		if _category == LandmarkManager.CATEGORY or _list(_category).empty():
			world.builder.cancel()
		else:
			_cycle_item(1)


func _cycle_item(direction: int):
	var list = _list(_category)
	if list.empty():
		return
	var index = -1 if direction > 0 else 0
	for i in list.size():
		if list[i]["id"] == world.builder.item_id:
			index = i
	index = posmod(index + direction, list.size())
	if index / PER_PAGE != _page:
		_page = index / PER_PAGE
		_fill_items()
	world.builder.choose_item(list[index]["id"])


## What stands on a shelf, after the filter.
func _list(id: String):
	var catalog = world.objects_catalog()
	if id in ["hotbar", "favourite", "recent"]:
		var own = []
		for item_id in _slot_items() if id == "hotbar" else (_favourites if id == "favourite" else _recent):
			if catalog.items.has(item_id):
				own.append(catalog.items[item_id])
		return own
	var ids = []
	for item in catalog.in_category(id):
		ids.append(item["id"])
	var result = []
	for item_id in Inventory.filtered(catalog, ids, _filter):
		result.append(catalog.items[item_id])
	return result


func _next_filter():
	_use_filter((_filter + 1) % Inventory.FILTERS.size())
	toast(U.t("Saring: %s%s") % [U.t(Inventory.FILTERS[_filter][0]), ""], false)


func _use_filter(which: int):
	_filter = which
	_page = 0
	_fill_items()
	refresh()


## The name of the shelf, and how much of it the filter shows.
func _shelf_words(words: String):
	words = U.t(words)
	if _category in ["hotbar", "favourite", "recent", LandmarkManager.CATEGORY]:
		return words
	var all = world.objects_catalog().in_category(_category).size()
	var shown = _list(_category).size()
	if shown < all:
		return U.t("%s: %d dari %d") % [words, shown, all]
	return "%s: %d" % [words, all]


func _turn_page(step: int):
	var count = U.maxi(U.ceili(_list(_category).size() / float(PER_PAGE)), 1)
	_page = posmod(_page + step, count)
	_fill_items()
	refresh()


## The quick slots that hold something to build with.
func _slot_items():
	var result = []
	for slot in world.builder_hands().inventory.slots if world._built else []:
		if slot != null and world.objects_catalog().items.has(slot["id"]) and not (slot["id"] in result):
			result.append(slot["id"])
	return result


func _own_items(key: String):
	var saved = SaveManager.load_settings().get(key + "_" + world.config["id"], [])
	var result = []
	if typeof(saved) == TYPE_ARRAY:
		for id in saved:
			if typeof(id) == TYPE_STRING and (world.objects_catalog().items.has(id) or id.begins_with("food:")):
				result.append(id)
	return result


func _toggle_favourite():
	var id = world.builder.item_id
	if id == "" or world.landmarks.is_landmark(id):
		return
	var on = not (id in _favourites)
	if on:
		_favourites.append(id)
	else:
		_favourites.erase(id)
	SaveManager.set_setting("favourites_" + world.config["id"], _favourites)
	toast(U.t("%s %s Favorit") % [U.t(world.objects_catalog().items[id]["name"]), U.t("masuk ke" if on else "keluar dari")], false)
	_fill_items()
	refresh()


## The last things that were taken in hand, newest first.
func _note_recent():
	var id = world.builder.item_id
	if world.builder.tool_now != BuildController.Tool.PLACE or id == "" or _category == "recent" or world.landmarks.is_landmark(id) or not _recent.empty() and _recent[0] == id:
		return
	_recent.erase(id)
	_recent.push_front(id)
	if _recent.size() > PER_PAGE:
		_recent.pop_back()


func _show_category(id: String):
	if _category == "recent" or world.builder.tool_now == BuildController.Tool.SELECT:
		SaveManager.set_setting("recent_items_" + world.config["id"], _recent)
	_category = id
	_page = 0
	_fill_items()
	refresh()


func _refresh_build():
	var b = world.builder
	var pad = GameInput.using_gamepad
	for part in _open_parts:
		part.visible = not folded
	_status.rect_min_size.x = 640.0 if folded else 0.0
	_fold_button.icon = UiTheme.icon_for("Buka panel" if folded else "Kecilkan panel")
	_fold_button.text = U.t("Buka panel" if folded else "Kecilkan panel") + " " + (GameInput.sign_of("Down").replace("D-pad ", "") if pad else "[V]")
	var shelf = ""
	for tab in _tabs.get_children():
		tab.set_pressed_no_signal(tab.get_meta("id") == _category)
		if tab.get_meta("id") == _category:
			shelf = tab.get_meta("words")
	_shelf.text = _shelf_words(shelf)
	_pages.text = "%d/%d" % [_page + 1, U.maxi(U.ceili(_list(_category).size() / float(PER_PAGE)), 1)]
	_filter_button.text = U.t("Saring: %s%s") % [U.t(Inventory.FILTERS[_filter][0]), " " + GameInput.sign_of("X") if pad and b.tool_now == BuildController.Tool.SELECT and b.selected_uid == 0 else ""]
	_filter_button.set_pressed_no_signal(_filter > 0)
	for button in _items.get_children():
		if not button.has_meta("id"):
			continue  # the words on an empty shelf
		button.set_pressed_no_signal(b.tool_now == BuildController.Tool.PLACE and button.get_meta("id") == b.item_id)
		if world.landmarks.is_landmark(button.get_meta("id")):
			button.disabled = not world.landmarks.can_place()
			button.get_node("Words").text = "%s\n%s" % [world.landmarks.definition["name"], world.landmarks.status()]

	# The keys and pad buttons of these tools; see GameInput for the actions.
	for i in 2:
		_tab_signs[i].visible = pad
		_tab_signs[i].text = GameInput.sign_of(["LB", "RB"][i])
	var keys = {"rotate": "R", "color": "C", "move": "M", "duplicate": "F", "delete": "X", "undo": "Z", "redo": "Y", "grid": "G"}
	if pad:
		keys = {"rotate": "X", "color": "R3", "move": "A", "duplicate": "Up", "delete": "Back", "undo": "LT", "redo": "RT", "grid": "L3"}
	keys["area"] = "Back" if pad else "X"
	keys["eraser"] = "" if pad else "T"
	for id in _tools:
		_tools[id].text = U.t(_tools[id].get_meta("words")) + (" " + GameInput.sign_of(keys[id]).replace("Tekan stik kiri", "L3").replace("Tekan stik kanan", "R3").replace("D-pad ", "") if pad and keys[id] != "" else ("" if pad else " [%s]" % keys[id]))
	if b.on_track():
		_tools["color"].text = _tools["color"].text.replace(U.t("Warna"), U.t("Satu jalur"))
	_tools["eraser"].set_pressed_no_signal(b.eraser)

	var has_selection = b.tool_now == BuildController.Tool.SELECT and b.selected_uid != 0
	var holding = b.tool_now != BuildController.Tool.SELECT
	(_tools["rotate"]).disabled = not (has_selection or holding)
	var landmark = b.has_landmark() or (holding and world.landmarks.is_landmark(b.item_id))
	(_tools["color"]).disabled = landmark or not (has_selection or holding)
	(_tools["move"]).disabled = not has_selection
	(_tools["duplicate"]).disabled = landmark or not has_selection
	(_tools["delete"]).disabled = landmark or not has_selection
	if b.tool_now == BuildController.Tool.AREA:
		var step = b.district.step
		(_tools["rotate"]).disabled = step < District.Step.CHOSEN
		(_tools["color"]).disabled = step != District.Step.CHOSEN
		(_tools["move"]).disabled = step != District.Step.CHOSEN
		(_tools["duplicate"]).disabled = step != District.Step.CHOSEN
		(_tools["delete"]).disabled = step != District.Step.CHOSEN
	(_tools["area"]).set_pressed_no_signal(b.tool_now == BuildController.Tool.AREA)
	(_tools["undo"]).disabled = not world.objects.can_undo()
	(_tools["redo"]).disabled = not world.objects.can_redo()
	(_tools["grid"]).set_pressed_no_signal(b.snap_enabled)
	# With a pad only what can be done now is shown, so that there is less to read.
	for id in _tools:
		_tools[id].visible = not pad or not _tools[id].disabled

	var catalog = world.objects_catalog()
	var place = GameInput.sign_of("A") if pad else U.t("Klik kiri")
	var stop = GameInput.sign_of("B") if pad else "Esc"
	match b.tool_now:
		BuildController.Tool.SELECT:
			if b.eraser:
				_status.text = U.t("Penghapus: tahan %s lalu geser di atas benda yang sama,  %s selesai") % [place, stop]
			elif b.on_track():
				_status.text = U.t("%s dipilih.  %s hapus, tahan untuk menghapus terus,  %s pilih satu jalur") % [U.t(catalog.items[b.selected_state()["item"]]["name"]), GameInput.sign_of("Back") if pad else "X", GameInput.sign_of("R3") if pad else "C"]
			elif has_selection:
				_status.text = U.t("%s dipilih") % U.t(catalog.items[b.selected_state()["item"]]["name"])
			elif _category == LandmarkManager.CATEGORY:
				_status.text = "%s, %s. %s" % [U.t(world.landmarks.definition["title"]), U.t(world.landmarks.definition["place"]), U.t(world.landmarks.definition["about"])]
			else:
				_status.text = GameInput.hint("{Left}{Right} barang   {A} pilih benda   {Back} tandai area   {R3} tempel   {X} saring") if pad else "Pilih barang, atau klik objek untuk mengubahnya"
		BuildController.Tool.PLACE:
			_status.text = U.t("%s:  %s taruh,  %s selesai,  %s %s") % [U.t(catalog.items[b.item_id]["name"]), place, stop, GameInput.sign_of("Back") if pad else "X", U.t("hapus dari favorit" if b.item_id in _favourites else "jadikan favorit")]
		BuildController.Tool.MOVE:
			_status.text = U.t("Pindahkan %s:  %s taruh,  %s batal") % [U.t(catalog.items[b.item_id]["name"]), place, stop]
		BuildController.Tool.AREA:
			var count = b.district.uids.size()
			match b.district.step:
				District.Step.FIRST:
					_status.text = U.t("Tandai area:  %s sudut pertama,  %s selesai") % [place, stop]
				District.Step.SECOND:
					_status.text = U.t("Tandai area:  %s sudut seberangnya,  %s ulangi") % [place, stop]
				District.Step.CHOSEN:
					_status.text = (U.t("%d benda ditandai:  ") % count) + (GameInput.hint("{A} pindah   {Up} salin   {X} putar   {R3} nama kawasan   {Back} hapus   {B} batal") if pad else U.t("M pindah   F salin   R putar   C beri nama kawasan   X hapus   Esc batal"))
				District.Step.CARRY:
					_status.text = U.t("%s area:  %s taruh,  %s putar,  %s selesai") % [U.t("Salin" if b.district.copying else "Pindahkan"), place, GameInput.sign_of("X") if pad else "R", stop]


func _build_header():
	var header = PanelContainer.new()
	header.rect_position = Vector2(20, 18)
	var row = HBoxContainer.new()
	row.add_constant_override("separation", 10)
	var flag = TextureRect.new()
	flag.texture = load(world.config.get("flag_icon", world.config["flag"]))
	flag.expand = true
	flag.rect_min_size = Vector2(42, 28)
	var frame = PanelContainer.new()
	frame.add_stylebox_override("panel", UiTheme.box(Color("c9b596"), 3, 2))
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	frame.add_child(flag)
	row.add_child(frame)
	var title = Label.new()
	title.text = world.config["name"]
	title.add_font_override("font", U.font(21))
	row.add_child(title)
	for i in 2:
		var picture = TextureRect.new()
		picture.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		_sky_icons.append(picture)
		row.add_child(picture)
	_clock = Label.new()
	_clock.add_font_override("font", U.font(16))
	_clock.add_color_override("font_color", Color("7a6656"))
	_clock.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(_clock)
	header.add_child(row)
	_root.add_child(header)

	var buttons = HBoxContainer.new()
	buttons.set_anchors_and_margins_preset(Control.PRESET_TOP_RIGHT)
	buttons.margin_top = 18
	buttons.margin_right = -20
	buttons.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_build_button = _button("Bangun", Cb.new(self, "_fn_hud1", []))
	buttons.add_child(_button("Tas", Cb.new(self, "_fn_hud15")))
	buttons.add_child(_build_button)
	buttons.add_child(_button("Menu", Cb.new(self, "open_menu")))
	_root.add_child(buttons)

	quest = QuestBox.new()
	quest.setup(world)
	quest.rect_position = Vector2(20, 88)
	_root.add_child(quest)
	map = Minimap.new(world)
	_root.add_child(map)

	_hint = Label.new()
	_hint.add_stylebox_override("normal", UiTheme.box(U.alpha(UiTheme.CREAM, 0.85), 14, 10))
	_centre(_hint, Control.PRESET_CENTER_BOTTOM, -18)
	_hint.grow_vertical = Control.GROW_DIRECTION_BEGIN

	_prompt = Label.new()
	_prompt.add_stylebox_override("normal", UiTheme.box(UiTheme.ACCENT, 14, 10))
	_prompt.add_color_override("font_color", UiTheme.CREAM)
	_centre(_prompt, Control.PRESET_CENTER_BOTTOM, -76)
	_prompt.grow_vertical = Control.GROW_DIRECTION_BEGIN

	_prompt2 = Label.new()
	_prompt2.add_stylebox_override("normal", UiTheme.box(Color("2f6fae"), 14, 10))
	_prompt2.add_color_override("font_color", UiTheme.CREAM)
	_centre(_prompt2, Control.PRESET_CENTER_BOTTOM, -128)
	_prompt2.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_prompt2.visible = false

	_help = Label.new()
	_help.add_stylebox_override("normal", UiTheme.box(U.alpha(UiTheme.CREAM, 0.92), 14, 10))
	_centre(_help, Control.PRESET_CENTER_BOTTOM, -18)
	_help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_help.visible = false

	_tip = Label.new()
	_tip.add_stylebox_override("normal", UiTheme.box(Color("dff0e4"), 14, 12))
	_tip.autowrap = true
	_tip.rect_position = Vector2(20, 84)
	_tip.rect_min_size.x = 380
	_tip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tip.visible = false
	_root.add_child(_tip)

	_caption = Label.new()
	_caption.add_stylebox_override("normal", UiTheme.box(U.alpha(UiTheme.INK, 0.8), 10, 7))
	_caption.add_color_override("font_color", UiTheme.CREAM)
	_caption.set_anchors_and_margins_preset(Control.PRESET_CENTER_RIGHT)
	_caption.margin_right = -20
	_caption.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption.visible = false
	_root.add_child(_caption)

	_toast = Label.new()
	_toast.add_color_override("font_color", UiTheme.CREAM)
	_toast.modulate.a = 0.0
	_centre(_toast, Control.PRESET_CENTER_TOP, 22)

	if SaveManager.load_settings().get("fps", false):
		_fps = Label.new()
		_fps.add_stylebox_override("normal", UiTheme.box(U.alpha(UiTheme.CREAM, 0.85), 10, 6))
		_centre(_fps, Control.PRESET_CENTER_LEFT, 0)
		_fps.margin_left = 20

	_bars = VBoxContainer.new()
	_bars.add_constant_override("separation", 4)
	_centre(_bars, Control.PRESET_CENTER_BOTTOM, -12)
	_bars.grow_vertical = Control.GROW_DIRECTION_BEGIN

	_crosshair = Label.new()
	_crosshair.text = "+"
	_crosshair.add_font_override("font", U.font(34))
	_centre(_crosshair, Control.PRESET_CENTER, 0)
	_crosshair.grow_vertical = Control.GROW_DIRECTION_BOTH


## The quick slots; made when there is a player to own them.
func _make_bar(hands, color: Color):
	var bar = Hotbar.new()
	bar.setup(hands.inventory, color)
	bar.connect("used", self, "_on_slot", [hands])
	hands.inventory.connect("changed", self, "_on_inventory", [hands])
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_bars.add_child(bar)
	return bar


func _on_slot(i: int, hands):
	hands.inventory.choose(i)


## While building, a slot is another way to take something in hand.
func _on_inventory(hands):
	if not world.building or hands != world.builder_hands():
		return
	var slot = hands.inventory.held()
	if slot == null:
		return
	if world.objects_catalog().items.has(slot["id"]):
		var shelf = world.objects_catalog().items[slot["id"]].get("category", _category)
		if shelf != _category:
			_show_category(shelf)
		world.builder.choose_item(slot["id"])
		world.builder.use_color(slot["color"])
	elif slot["id"] == "tool:area":
		world.builder.toggle_area()


func _place_bars():
	if _bar == null:
		_bar = _make_bar(world.hands, Color("f3e3c6"))
	if (_bar2 != null) != (world.hands2 != null):
		if _bar2 != null:
			_bar2.queue_free()
			_bar2 = null
		else:
			_bar2 = _make_bar(world.hands2, Color("cfe0f6"))
			_bars.move_child(_bar2, 0)
	_bar.visible = not (world.building and world.second_builds)
	if _bar2 != null:
		_bar2.visible = not world.building or world.second_builds
	# In a cabin the instruments are where the slots would be.
	var riding = world.pastimes.kind == "drive" or world.camera_rig.cab != null or world.pastimes.transit.driving
	_bars.visible = not riding
	var foot = _panel.rect_size.y + 24.0 if world.building else 12.0
	_bars.margin_bottom = -foot
	_bars.margin_top = -foot
	var lift = 8.0 if riding else 76.0 + (58.0 if _bar2 != null else 0.0)
	for pair in [[_hint, 0.0], [_help, 0.0], [_prompt, 52.0], [_prompt2, 104.0]]:
		pair[0].margin_bottom = -lift - pair[1]
		pair[0].margin_top = -lift - pair[1]


func _build_panel():
	_panel = PanelContainer.new()
	_centre(_panel, Control.PRESET_CENTER_BOTTOM, -16)
	_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 8)
	_panel.add_child(column)

	var top = HBoxContainer.new()
	top.add_constant_override("separation", 10)
	column.add_child(top)
	_tabs = HBoxContainer.new()
	_tabs.add_constant_override("separation", 4)
	for i in 2:
		var button_sign = Label.new()
		button_sign.add_font_override("font", U.font(24))
		_tab_signs.append(button_sign)
	top.add_child(_tab_signs[0])
	top.add_child(_tabs)
	top.add_child(_tab_signs[1])
	var row = HBoxContainer.new()
	row.add_constant_override("separation", 10)
	column.add_child(row)
	_shelf = Label.new()
	_shelf.add_font_override("font", U.font(19))
	_shelf.add_color_override("font_color", UiTheme.ACCENT)
	row.add_child(_shelf)
	_status = Label.new()
	_status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status.add_font_override("font", U.font(17))
	# A row of its own, wrapped: a long text must not push the categories away.
	_status.autowrap = true
	row.add_child(_status)
	_filter_button = _button("", Cb.new(self, "_next_filter"))
	_filter_button.toggle_mode = true
	row.add_child(_filter_button)
	_fold_button = _button("Kecilkan panel", Cb.new(self, "_fn_hud17"))
	row.add_child(_fold_button)
	var tools = HBoxContainer.new()
	column.add_child(tools)
	var b = world.get_node("BuildController")
	for entry in [
		["rotate", "Putar", Cb.new(b, "rotate_step")], ["color", "Warna", Cb.new(b, "next_color")],
		["move", "Pindah", Cb.new(b, "start_move")], ["duplicate", "Duplikat", Cb.new(b, "duplicate_selected")],
		["delete", "Hapus", Cb.new(b, "delete_selected")], ["undo", "Urungkan", Cb.new(b, "undo")],
		["redo", "Ulangi", Cb.new(b, "redo")], ["grid", "Grid", Cb.new(b, "toggle_snap")], ["area", "Area", Cb.new(b, "toggle_area")], ["eraser", "Penghapus", Cb.new(b, "toggle_eraser")],
	]:
		var action = entry[2]
		var button = _button(entry[1], Cb.new(self, "_fn_hud2", [action]))
		button.toggle_mode = entry[0] in ["grid", "area", "eraser"]
		button.set_meta("words", entry[1])
		button.add_font_override("font", U.font(14))
		_tools[entry[0]] = button
		tools.add_child(button)

	var shelf_row = HBoxContainer.new()
	column.add_child(shelf_row)
	shelf_row.add_child(_button("<", Cb.new(self, "_turn_page", [-1])))
	_items = HBoxContainer.new()
	_items.add_constant_override("separation", 4)
	_items.rect_min_size = Vector2(1096, 104)
	_items.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shelf_row.add_child(_items)
	_pages = Label.new()
	_pages.add_font_override("font", U.font(15))
	shelf_row.add_child(_pages)
	shelf_row.add_child(_button(">", Cb.new(self, "_turn_page", [1])))
	_open_parts = [top, _filter_button, tools, shelf_row]
	folded = SaveManager.load_settings().get("panel_folded", false) == true


func _fill_tabs():
	var shelves = []
	for category in world.objects_catalog().categories:
		shelves.append([category["id"], category["name"]])
	# All shelves side by side, however many a country has.
	var wide = min(56.0, floor(1130.0 / (shelves.size() + OWN.size())) - 4.0)
	for shelf in shelves + OWN:
		var id: String = shelf[0]
		var picture = "res://assets/icons/tab_%s.png" % id
		var drawn = null
		if id in ["hotbar", "blocks"]:
			drawn = load("res://assets/icons/menu/%s.svg" % ("slots" if id == "hotbar" else "grid"))
		elif not ResourceLoader.exists(picture):
			var first = world.objects_catalog().in_category(id)
			picture = ""
			drawn = ItemIcons.of(world.config["id"], first[0]["id"]) if not first.empty() else null
		var tab = _button("", Cb.new(self, "_fn_hud3", [id]))
		tab.toggle_mode = true
		tab.rect_min_size = Vector2(wide, 48)
		for state in ["normal", "hover", "pressed"]:
			tab.add_stylebox_override(state, UiTheme.box({"normal": Color("f3e3c6"), "hover": Color("fbd793"), "pressed": UiTheme.ACCENT}[state], 10, 2))
		tab.set_meta("id", id)
		tab.set_meta("words", shelf[1])
		if drawn != null or ResourceLoader.exists(picture):
			var image = TextureRect.new()
			image.texture = drawn if drawn != null else load(picture)
			image.expand = true
			image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			image.mouse_filter = Control.MOUSE_FILTER_IGNORE
			image.set_anchors_and_margins_preset(Control.PRESET_WIDE)
			image.margin_left = 3
			image.margin_right = -3
			image.margin_top = 3
			image.margin_bottom = -3
			tab.add_child(image)
		else:
			tab.text = shelf[1].left(5)
			tab.add_font_override("font", U.font(13))
		_tabs.add_child(tab)


func _fill_items():
	for old in _items.get_children():
		_items.remove_child(old)
		old.queue_free()
	var list = _list(_category)
	_page = U.clampi(_page, 0, U.maxi(U.ceili(list.size() / float(PER_PAGE)) - 1, 0))
	if list.empty():
		_items.add_child(UiTheme.label({"favourite": "Belum ada favorit. Tandai barang sebagai favorit saat menaruhnya.", "recent": "Belum ada barang yang dipakai. Ambil barang dari rak lain dulu.",
				"hotbar": "Belum ada barang bangunan di hotbar."}.get(_category, "Rak ini kosong."), 16))
	for i in range(_page * PER_PAGE, U.mini((_page + 1) * PER_PAGE, list.size())):
		var item = list[i]
		var id: String = item["id"]
		var tall = world.landmarks.is_landmark(id)
		var button = UiTheme.tile(item["name"], "", Vector2(240, 124) if tall else Vector2(106, 104), Cb.new(self, "_fn_hud4", [id]))
		button.get_node("Picture").texture = ItemIcons.of(world.config["id"], id)
		button.focus_mode = Control.FOCUS_NONE
		button.set_meta("id", id)
		button.set_drag_forwarding(_drag)
		var words = button.get_node("Words")
		if tall:
			button.get_node("Picture").margin_bottom = -44
			words.margin_top = -44
		elif U.font(13).get_string_size(item["name"]).x > 102.0:
			words.add_font_override("font", U.font(11))
		_items.add_child(button)


func _build_menu():
	_menu = ColorRect.new()
	(_menu).color = Color(0.1, 0.12, 0.16, 0.55)
	_menu.set_anchors_preset(Control.PRESET_WIDE)
	_menu.visible = false
	_root.add_child(_menu)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_WIDE)
	_menu.add_child(center)
	var panel = PanelContainer.new()
	center.add_child(panel)
	var column = VBoxContainer.new()
	column.rect_min_size.x = 600
	column.add_constant_override("separation", 10)
	panel.add_child(column)
	column.add_child(UiTheme.logo(Vector2(230, 82)))

	_menu_first = _button("Lanjutkan", Cb.new(self, "close_menu"))
	_together = _button("Main berdua", Cb.new(self, "_fn_hud13"))
	_wardrobe2 = _button("Penampilan pemain 2", Cb.new(self, "_fn_hud14"))
	var first = [_menu_first, _button("Simpan sekarang", Cb.new(self, "_fn_hud5", [])), _button("Kembali ke Globe", Cb.new(self, "_fn_hud6", []))]
	var second = [_button("Penampilan", Cb.new(self, "_fn_hud7", [])), _button("Mode Foto", Cb.new(self, "_fn_hud8", [])), _button("Album", Cb.new(self, "_open_screen", ["album"]))]
	var third = [_button("Dunia lain", Cb.new(self, "_open_screen", ["worlds"])), _button("Panduan", Cb.new(self, "_open_screen", ["guide"])), _button("Pengaturan", Cb.new(self, "_open_screen", ["settings"]))]
	var visit = _button("Ajak Switch lain", Cb.new(self, "_open_screen", ["together"]))
	_own_only = [third[0], visit]
	var home = _button("Kembali ke kota", Cb.new(self, "_fn_hud_town"))
	home.icon = UiTheme.icon_for("Kembali ke kota")
	var plot = _button("Ke lahan kosong", Cb.new(self, "_fn_hud_plot"))
	plot.icon = UiTheme.icon_for("Lahan kosong")
	for buttons in [first, [home, plot], [_together, visit], second, third, [_wardrobe2]]:
		var row = HBoxContainer.new()
		column.add_child(row)
		for button in buttons:
			button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			button.rect_min_size.y = 46
			row.add_child(button)
	var countries = _button("Pindah negara (%d)" % Countries.all().size(), Cb.new(self, "_open_screen", ["countries"]))
	countries.icon = UiTheme.icon_for("Pindah negara")
	countries.text = U.t("Pindah negara: %d negara") % Countries.all().size()
	countries.rect_min_size.y = 44
	_own_only.append(countries)
	column.add_child(countries)
	_choice_row(column, "Waktu", "period", [["Pagi", "morning"], ["Siang", "day"], ["Sore", "afternoon"], ["Malam", "night"], ["Jeda", "hold"]])
	_choice_row(column, "Cuaca", "weather", [["Acak", "auto"]] + U.map((JsonData.load_dict(world.config["living"])["weather"]).keys(), Cb.new(self, "_fn_hud10", [])))
	_lesson_button = _button("Belajar bermain", Cb.new(self, "_fn_hud16"))
	var last_row = HBoxContainer.new()
	column.add_child(last_row)
	for button in [_button("Countryball Academy", Cb.new(self, "_fn_hud_academy")), _lesson_button, _button("Kisah landmark", Cb.new(self, "tell_story"))]:
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.rect_min_size.y = 44
		last_row.add_child(button)
	var note = Label.new()
	note.text = "Pindah dunia atau negara menyimpan dunia yang sedang dibuka lebih dulu."
	note.add_font_override("font", U.font(14))
	column.add_child(note)
	for button in U.buttons(column):
		button.focus_mode = Control.FOCUS_ALL


func _choice_row(column, label: String, kind: String, options: Array):
	var row = HBoxContainer.new()
	var title = Label.new()
	title.text = label
	title.rect_min_size.x = 70
	row.add_child(title)
	for option in options:
		var value = option[1]
		var button = _button(option[0], Cb.new(self, "_fn_hud11", [kind, value]))
		button.toggle_mode = true
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_font_override("font", U.font(15))
		_choices[button] = [kind, value]
		row.add_child(button)
	column.add_child(row)


func _choose(kind: String, value):
	var life = world.life
	match kind:
		"country":
			if value != world.config["id"]:
				close_menu()
				world.travel(value)
			return
		"period":
			if value == "hold":
				life.clock.running = not life.clock.running
			else:
				life.clock.skip_to(value)
		"weather":
			life.weather.automatic = value == "auto"
			if value != "auto":
				life.weather.set_kind(value, true)
		"volume":
			world.set_volume(value)
		"shadows":
			SaveManager.set_setting("shadows", value)
			world.daylight.shadows = value
	life.refresh()


func _refresh_choices():
	var life = world.life
	for button in _choices:
		var value = _choices[button][1]
		var on = false
		match _choices[button][0]:
			"country":
				on = value == world.config["id"]
			"period":
				on = not life.clock.running if value == "hold" else value == life.clock.period()
			"weather":
				on = life.weather.automatic if value == "auto" else not life.weather.automatic and value == life.weather.kind
			"volume":
				on = is_equal_approx(world.volume(), value)
			"shadows":
				on = value == world.daylight.shadows
		button.set_pressed_no_signal(on)


func _use_slot(n: int):
	close_menu()
	if n != world.slot:
		# Never leave a world whose latest changes could not be written.
		if world.can_save() and not world.save(true):
			return
		world.open_slot(n)


## HUD buttons never take focus, so Space and Enter stay with the game.
func _button(text: String, action):
	var button = Button.new()
	button.text = "" if text in ["<", ">"] else text
	button.icon = UiTheme.icon_for(text)
	button.focus_mode = Control.FOCUS_NONE
	button.connect("pressed", self, "_fn_hud12", [action])
	return button


func _centre(control, preset, offset_y: float):
	_root.add_child(control)
	control.set_anchors_and_margins_preset(preset)
	control.grow_horizontal = Control.GROW_DIRECTION_BOTH
	control.margin_top = offset_y
	control.margin_bottom = offset_y
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE


## Opens the album, the guide, the settings or the list of worlds.
func _open_screen(kind: String):
	var screen
	match kind:
		"album":
			screen = AlbumScreen.new()
		"guide":
			screen = GuideScreen.new(world.guide, world.config["name"])
		"settings":
			screen = SettingsScreen.new(world)
		"together":
			screen = TogetherScreen.new(world)
		"countries":
			screen = CountryPicker.new(world.config["id"], "Pindah negara")
			screen.connect("chosen", self, "_on_country_chosen")
		"worlds":
			if world.can_save():
				world.save(true)
			screen = WorldManager.new(Countries.current(), world.slot, world.slot)
			screen.connect("chosen", self, "_on_world_chosen")
			screen.connect("name_changed", self, "_on_world_renamed")
	screen.connect("closed", self, "close_overlay")
	open_overlay(screen)


## Someone knocks: the question comes by itself. Also refreshes it when open.
func show_knock(knocks = true):
	if overlay is TogetherScreen:
		overlay.refresh()
	elif knocks:
		if overlay != null:
			close_overlay()
		var screen = TogetherScreen.new(world)
		screen.connect("closed", self, "close_overlay")
		open_overlay(screen, true)
	refresh()


func _on_world_chosen(slot: int):
	close_overlay()
	_use_slot(slot)


## At the airport or the harbour: where shall we go?
func choose_country(by: String):
	if world.visiting:
		toast("Kamu sedang berkunjung. Pulang dulu lewat Kembali ke Globe.", false)
		return
	var screen = CountryPicker.new(world.config["id"], "Naik pesawat ke mana?" if by == "plane" else "Berlayar ke mana?")
	screen.connect("chosen", self, "_on_ticket", [by])
	screen.connect("closed", self, "close_overlay")
	open_overlay(screen)


func _on_ticket(id: String, by: String):
	close_overlay()
	world.pastimes.transit.leave(by, id)


func _on_country_chosen(id: String):
	close_overlay()
	_choose("country", id)


func _on_world_renamed(name_now: String):
	world.world_name = name_now


## For whoever is stuck somewhere.
func _fn_hud_town():
	close_menu()
	world.back_to_town()


## Room of one's own, without clearing the town.
func _fn_hud_plot():
	close_menu()
	world.to_spare_land()


func _fn_hud13():
	close_menu()
	world.toggle_together()


func _fn_hud_academy():
	close_menu()
	open_academy(world.hands)


func _fn_hud14():
	open_overlay(Wardrobe.new(world, true))


## The history of the landmark; see LandmarkStory.
func tell_story():
	if not LandmarkStory.can_tell(world):
		close_menu()
		toast("Tempatkan landmark negara ini dulu, lalu baca kisahnya.", false)
		return
	open_overlay(LandmarkStory.new(world))


func _fn_hud16():
	close_menu()
	if lesson.running():
		lesson.stop()
		_tip.visible = false
	else:
		world.set_building(false)
		lesson.start()


func touch_covers(at: Vector2):
	return _touch.covers(at)


## The first world ever opens with the lesson.
func offer_lesson():
	var saved = SaveManager.load_settings()
	if saved.get("lesson_done", false) != true and saved.get("tips", true) == true and _tips_seen.empty():
		lesson.start()


func _fn_hud15():
	open_bag(world.builder_hands())


func _fn_hud0(_gamepad):
	refresh()


func _fn_hud1():
	world.set_building(not world.building)


func _fn_hud2(action):
	action.run([])


func _fn_hud3(id):
	_show_category(id)


func _fn_hud4(id):
	world.builder.choose_item(id)


func _fn_hud5():
	close_menu()
	world.save()


func _fn_hud6():
	world.leave_to_globe()


func _fn_hud7():
	open_overlay(Wardrobe.new(world))


func _fn_hud8():
	open_overlay(PhotoMode.new(world))


func _fn_hud10(kind):
	return [Weather.NAMES[kind], kind]


func _fn_hud11(kind, value):
	_choose(kind, value)
	_refresh_choices()


func _fn_hud12(action):
	action.run([])
	refresh()


func _fn_hud17():
	fold(not folded)
