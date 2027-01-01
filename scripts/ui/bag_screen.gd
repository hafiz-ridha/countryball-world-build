class_name BagScreen
extends ScreenPanel
## Everything there is to build with and to eat, in nine groups. A tile takes it
## in hand at once; the quick slots stand below. Opened at a food stall it shows
## only what is served there.

const COLUMNS = 7
const TILE = Vector2(110, 92)

var _world
var _hands
var _inventory
var _only_food = false
var _place = null
var _group = "blocks"
var _filter: int = 0
var _search = ""
var _picked = ""
## The slot that the next thing is put into.
var _next_slot: int = 0
var _tabs
var _grid
var _scroll
var _side
var _bar
var _filter_button
var _line
## The recipe that was taken from the book, or "".
var _wish = ""
var _kitchen
## Tool and things of the pot while the recipe book is open.
var _kept = []
## Tabs, search and quick slots, which make room while cooking.
var _around = []
## Set when it was opened to cook freely: the tool to begin with.
var cook_with = ""


func _init(world, hands, place = null, only_food = false):
	_world = world
	_hands = hands
	_inventory = hands.inventory
	_only_food = only_food
	_place = place
	_title = "Tas"
	if only_food:
		_title = world.objects_catalog().items[place.state["item"]]["name"] if place != null else "Makanan & Minuman"
		_group = "fresh" if place != null and place.state["item"] == "produce_stall" else "eat"
	else:
		_group = St.bag_group if St.bag_group != "" else "blocks"


func fill():
	_tabs = HBoxContainer.new()
	_tabs.add_constant_override("separation", 5)
	var shelf_row = HBoxContainer.new()
	shelf_row.add_constant_override("separation", 8)
	column.add_child(shelf_row)
	shelf_row.add_child(UiTheme.pad_sign("LB"))
	shelf_row.add_child(_tabs)
	shelf_row.add_child(UiTheme.pad_sign("RB"))
	var groups = [["eat", "Makanan", "food"], ["drink", "Minuman", "cup"], ["home", "Dapur", "pot"], ["fresh", "Buah & Sayur", "apple"]] if _only_food else Inventory.GROUPS + [["favourite", "Favorit", "heart"]]
	for entry in groups:
		var tab = UiTheme.button(entry[1], Cb.new(self, "_show_group", [entry[0]]), true)
		tab.icon = load("res://assets/icons/menu/%s.svg" % entry[2])
		tab.focus_mode = Control.FOCUS_NONE
		tab.add_font_override("font", U.font(14 if not _only_food else 18))
		tab.set_meta("group", entry[0])
		tab.set_meta("words", entry[1])
		tab.hint_tooltip = U.t(entry[1])
		_tabs.add_child(tab)
	var row = HBoxContainer.new()
	column.add_child(row)
	_line = LineEdit.new()
	_line.placeholder_text = U.t("Cari...")
	_line.rect_min_size = Vector2(230, 0)
	_line.connect("text_changed", self, "_on_search")
	_line.visible = not GameInput.is_console()
	row.add_child(_line)
	_filter_button = UiTheme.button("Saring: Semua", Cb.new(self, "_next_filter"))
	_filter_button.text = _filter_words()
	_filter_button.focus_mode = Control.FOCUS_NONE
	row.add_child(_filter_button)
	var help = UiTheme.label("", 15, Color("7a6656"))
	help.text = GameInput.hint("{A} ambil   {LB}{RB} ganti rak") if GameInput.using_gamepad else U.t("Klik: pilih. Klik dua kali: ambil. Seret ke kotak di bawah untuk hotbar.")
	help.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	help.align = Label.ALIGN_RIGHT
	row.add_child(help)
	var body = HBoxContainer.new()
	body.add_constant_override("separation", 14)
	column.add_child(body)
	_scroll = ScrollContainer.new()
	_scroll.rect_min_size = Vector2(COLUMNS * (TILE.x + 4) + 16, 366)
	_scroll.scroll_horizontal_enabled = false
	_scroll.follow_focus = true
	body.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_constant_override("hseparation", 4)
	_grid.add_constant_override("vseparation", 4)
	_scroll.add_child(_grid)
	_side = VBoxContainer.new()
	_side.rect_min_size = Vector2(310, 366)
	_side.add_constant_override("separation", 6)
	body.add_child(_side)
	var foot = CenterContainer.new()
	column.add_child(foot)
	_bar = Hotbar.new()
	foot.add_child(_bar)
	_bar.setup(_inventory, Color("cfe0f6") if _hands.second else Color("f3e3c6"))
	_bar.connect("used", self, "_put_in")
	_around = [shelf_row, row, foot]
	_find_next_slot()
	_show_group(_group)
	if cook_with != "":
		_choose_freely()


func _find_next_slot():
	for i in Inventory.SLOTS:
		if _inventory.slots[i] == null:
			_next_slot = i
			return


func _entries():
	var all = []
	match _group:
		"eat", "drink":
			for id in _world.foods.ids():
				if Foods.is_drink(id) == (_group == "drink"):
					all.append(id)
		"favourite":
			for id in _world.hud.favourites():
				all.append(id)
		_:
			all = _inventory.group(_group)
	var result = []
	# Groups without the filter button are never filtered.
	if _filters(_group):
		all = Inventory.filtered(_world.objects_catalog(), all, _filter)
	for id in all:
		if _search != "" and not (_search in U.t(_inventory.name_of(id)).to_lower() or _search in _inventory.name_of(id).to_lower()):
			continue
		result.append(id)
	return result


func _filters(group: String):
	return not (group in ["eat", "drink", "food", "home", "fresh", "tools", "blocks", "special", "favourite"])


func _show_group(group: String):
	_leave_kitchen()
	_group = group
	if not _only_food:
		St.bag_group = group
	for tab in _tabs.get_children():
		tab.set_pressed_no_signal(tab.get_meta("group") == group)
		# So many shelves only fit when the others show just their picture.
		if not _only_food:
			tab.text = tab.get_meta("words") if tab.get_meta("group") == group else ""
			tab.rect_min_size.x = 0 if tab.get_meta("group") == group else 62
	_filter_button.visible = _filters(group)
	_list()
	_focus_grid()


func _list():
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	var entries = _entries()
	for id in entries:
		var tile = UiTheme.tile(_inventory.name_of(id), "", TILE, Cb.new(self, "_on_tile", [id]))
		tile.get_node("Picture").texture = _inventory.picture_of(id)
		tile.toggle_mode = false
		if U.font(13).get_string_size(U.t(_inventory.name_of(id))).x > TILE.x - 6:
			tile.get_node("Words").add_font_override("font", U.font(11))
		tile.connect("focus_entered", self, "_pick", [id])
		tile.connect("gui_input", self, "_on_tile_input", [id])
		tile.set_meta("id", id)
		tile.set_drag_forwarding(self)
		_grid.add_child(tile)
	if entries.empty():
		_grid.add_child(UiTheme.label("Belum ada favorit. Pilih barang lalu tekan Favorit." if _group == "favourite" and _search == "" else "Tidak ada yang cocok.", 17))
	UiTheme.keep_rows(_grid, true)
	_scroll.scroll_vertical = 0
	_pick(entries[0] if not entries.empty() else "")


func _focus_grid():
	if _line != null and _line.has_focus():
		return
	for tile in _grid.get_children():
		if tile is Button:
			tile.grab_focus()
			return


func focus_first():
	if _kitchen != null:
		_kitchen.focus_first()
		return
	_focus_grid()


func _on_search(text: String):
	_search = text.strip_edges().to_lower()
	_list()


func _filter_words():
	return "%s: %s%s" % [U.t("Saring"), U.t(Inventory.FILTERS[_filter][0]), "  " + GameInput.sign_of("LT") if GameInput.using_gamepad else ""]


## The triggers: cook what is chosen, or filter the shelf.
func _process(_delta: float):
	if _kitchen != null or not GameInput.using_gamepad:
		return
	if Input.is_action_just_pressed("menu_filter") and _filter_button.visible:
		_next_filter()
	elif Input.is_action_just_pressed("menu_cook") and _world.foods.has(_picked):
		if _world.foods.of(_picked)["needs"].empty():
			_choose_freely()
		else:
			_start_cooking()


func _next_filter():
	_filter = (_filter + 1) % Inventory.FILTERS.size()
	_filter_button.text = _filter_words()
	_list()
	_focus_grid()


## With a pad or a finger the first press takes it; a mouse looks first.
func _on_tile(id: String):
	var was = _picked
	_pick(id)
	if GameInput.using_gamepad and not GameInput.pointing:
		_take()
	elif was == id and St.bag_click == id:
		_take()
		return
	St.bag_click = id


func _on_tile_input(event, id: String):
	if event is InputEventMouseButton and event.doubleclick and event.button_index == BUTTON_LEFT:
		_pick(id)
		_take()


func _pick(id: String):
	if _kitchen != null or id == _picked and _side.get_child_count() > 0:
		return
	_picked = id
	for old in _side.get_children():
		_side.remove_child(old)
		old.queue_free()
	if id == "":
		return
	var picture = TextureRect.new()
	picture.texture = _inventory.picture_of(id)
	picture.expand = true
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.rect_min_size = Vector2(300, 112)
	_side.add_child(picture)
	var words = UiTheme.label(_inventory.name_of(id), 22)
	words.autowrap = true
	_side.add_child(words)
	var about = UiTheme.label(_inventory.about(id), 16, Color("6b594c"))
	about.autowrap = true
	about.rect_min_size.x = 300
	_side.add_child(about)
	if _world.foods.has(id):
		_side.add_child(_needs(_world.foods.of(id)["needs"], Vector2(66, 58), Foods.tool_of(id)))
	var gap = Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_side.add_child(gap)
	var do = "Ambil" if _world.foods.has(id) else ("Pakai" if Inventory.TOOLS.has(id) else "Bangun")
	_side.add_child(_side_button(do, "_take", "A"))
	if _world.foods.has(id):
		# Fruit and vegetables have no recipe; they go into the pot themselves.
		var fresh = _world.foods.of(id)["needs"].empty()
		_side.add_child(_side_button("Masak bebas" if fresh else "Masak sendiri", "_choose_freely" if fresh else "_start_cooking", "RT"))
	var row = HBoxContainer.new()
	_side.add_child(row)
	row.add_child(_side_button("Ke hotbar", "_put_next", "Y"))
	if not Inventory.TOOLS.has(id):
		var heart = _side_button("Favorit", "_toggle_favourite", "X")
		heart.toggle_mode = true
		heart.set_pressed_no_signal(id in _world.hud.favourites())
		row.add_child(heart)


## With a pad these are not walked to: that would choose other things on the way.
## Each one shows the button that does it.
func _side_button(text: String, method: String, sign_now: String):
	var button = UiTheme.button(text, Cb.new(self, method))
	if GameInput.using_gamepad:
		button.text = U.t(text) + "  " + GameInput.sign_of(sign_now)
		button.focus_mode = Control.FOCUS_NONE
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.rect_min_size.y = 40
	return button


## The tool first, then what goes in: the same things in another tool used to
## become another dish.
func _needs(list: Array, size: Vector2, tool_id: String = ""):
	var grid = GridContainer.new()
	grid.columns = 4
	if not list.empty() and tool_id != "":
		var tool_tile = UiTheme.tile(Kitchen.TOOLS[tool_id][0], load("res://assets/icons/menu/%s_big.svg" % Kitchen.TOOLS[tool_id][1]), size, Cb.new(self, "_nothing"))
		tool_tile.get_node("Picture").margin_bottom = -18
		tool_tile.get_node("Words").add_font_override("font", U.font(11))
		tool_tile.get_node("Words").margin_top = -18
		tool_tile.toggle_mode = false
		tool_tile.focus_mode = Control.FOCUS_NONE
		tool_tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tool_tile.add_stylebox_override("normal", UiTheme.box(Color("cfe6f5"), 12, 3))
		grid.add_child(tool_tile)
	for need in list:
		var tile = UiTheme.tile(Foods.need_name(need), "", size, Cb.new(self, "_nothing"))
		tile.get_node("Picture").texture = ItemIcons.of("food", "need_" + need)
		tile.get_node("Picture").margin_bottom = -18
		tile.get_node("Words").add_font_override("font", U.font(11))
		tile.get_node("Words").margin_top = -18
		tile.toggle_mode = false
		tile.focus_mode = Control.FOCUS_NONE
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		grid.add_child(tile)
	return grid


func _nothing():
	pass


## Takes the picked thing in hand and goes back to the world.
func _take():
	var id = _picked
	if id == "":
		return
	var hands = _hands
	close()
	if hands.world.foods.has(id):
		hands.take(id)
		return
	hands.dish = ""
	var inventory = hands.inventory
	var at = -1
	for i in Inventory.SLOTS:
		if inventory.slots[i] != null and inventory.slots[i]["id"] == id:
			at = i
	if at >= 0:
		if inventory.index != at:
			inventory.choose(at)
		hands.use()
	else:
		# Not in a slot: use it once without changing the slots.
		inventory.index = 0
		var kept = inventory.slots[0]
		inventory.slots[0] = {"id": id, "color": 0}
		hands.use()
		inventory.slots[0] = kept
		inventory.index = -1
		inventory.emit_signal("changed")


func _put_next():
	if _picked != "":
		_inventory.put(_next_slot, _picked)
		say(U.t("%s ada di kotak %d.") % [U.t(_inventory.name_of(_picked)), _next_slot + 1])
		_next_slot = (_next_slot + 1) % Inventory.SLOTS


func _put_in(i: int):
	if _picked != "":
		_next_slot = i
		_put_next()


func _toggle_favourite():
	_world.hud.toggle_favourite_of(_picked)
	var kept = _picked
	_picked = ""
	if _group == "favourite":
		_list()
		_focus_grid()
	else:
		_pick(kept)


# --- Cooking: no clock and nothing that can go wrong ---------------------------

## First the tool and what goes in; the pot then says what it has become.
func _choose_freely(inside = null):
	_leave_kitchen()
	var choice = Larder.new()
	choice.setup(_world, cook_with if cook_with != "" else "pot", inside if inside != null else ([_picked.substr(10)] if _picked.begins_with("food:need_") else []), _hands.second)
	choice.connect("chosen", self, "_on_chosen")
	choice.connect("book_wanted", self, "_open_book")
	_open_kitchen(choice)


## The recipe book; whatever is in stays in until a recipe takes its place.
func _open_book():
	if not _kitchen is Larder:
		return
	_kept = [_kitchen.tool_now, _kitchen.inside.duplicate()]
	_leave_kitchen()
	var book = RecipeBook.new()
	book.setup(_world, _kept[0])
	book.connect("chosen", self, "_from_book")
	_open_kitchen(book)
	head.get_child(0).text = "Buku Resep"


func _from_book(tool_id: String, inside: Array, wish: String = ""):
	_wish = wish
	cook_with = tool_id
	_choose_freely(inside)
	_kitchen.ready_to_go()


func _on_chosen(tool_id: String, inside: Array):
	_picked = Foods.cook(tool_id, inside, _world.foods.country, _wish)
	cook_with = tool_id
	_start_cooking(inside)


func _start_cooking(inside = null):
	_leave_kitchen()
	var kitchen = Kitchen.new()
	kitchen.setup(_world, _picked, inside, _hands.second)
	if inside != null:
		kitchen.use_tool(cook_with)
	kitchen.connect("once_more", self, "_choose_freely", [[]])
	kitchen.connect("ready_to_eat", self, "_on_cooked")
	_open_kitchen(kitchen)


func _open_kitchen(kitchen):
	_kitchen = kitchen
	_scroll.visible = false
	# The whole panel is the kitchen now: nothing else to look at or to press.
	for part in _around:
		part.visible = false
	head.get_child(0).text = "Masak bebas" if cook_with != "" or not kitchen is Kitchen or kitchen.free else "Masak sendiri"
	var body = _scroll.get_parent()
	body.add_child(_kitchen)
	body.move_child(_kitchen, 0)
	_side.visible = false


func _on_left_kitchen():
	_leave_kitchen()
	if cook_with != "":
		close()
		return
	_focus_grid()


func _leave_kitchen():
	if _kitchen == null:
		return
	_kitchen.queue_free()
	_kitchen = null
	for part in _around:
		part.visible = true
	head.get_child(0).text = _title
	_line.visible = not GameInput.is_console()
	_scroll.visible = true
	_side.visible = true


func _on_cooked():
	_world.note_activity("cook")
	_leave_kitchen()
	var hands = _hands
	_take()
	hands.marvel()


func get_drag_data_fw(_position, tile):
	var id = tile.get_meta("id")
	tile.set_drag_preview(Hotbar.preview(_inventory.picture_of(id)))
	return {"id": id}


func can_drop_data_fw(_position, _data, _tile):
	return false


func drop_data_fw(_position, _data, _tile):
	pass


func _input(event):
	if event.is_action_pressed("bag") and (GameInput.using_gamepad or not _line.has_focus()):
		get_tree().set_input_as_handled()
		close()
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("build_cancel"):
		get_tree().set_input_as_handled()
		if _kitchen != null:
			if _kitchen is RecipeBook:
				_from_book(_kept[0], _kept[1])
			elif _kitchen is Kitchen and _kitchen.free:
				# Back with everything still in it; after the dish, an empty pot.
				_choose_freely([] if _kitchen._done else _kitchen._needs)
			else:
				_on_left_kitchen()
		else:
			close()
		return
	if _kitchen != null or _line.has_focus():
		return
	for step in [["menu_prev", -1], ["menu_next", 1]]:
		if event.is_action_pressed(step[0]):
			var all = _tabs.get_children()
			for i in all.size():
				if all[i].get_meta("group") == _group:
					_show_group(all[posmod(i + step[1], all.size())].get_meta("group"))
					break
			get_tree().set_input_as_handled()
			return
	if event.is_action_pressed("menu_more"):
		_put_next()
		get_tree().set_input_as_handled()
	elif event.is_action_pressed("menu_delete") and not Inventory.TOOLS.has(_picked):
		_toggle_favourite()
		get_tree().set_input_as_handled()
	else:
		for i in Inventory.SLOTS:
			if event.is_action_pressed("slot_%d" % (i + 1)):
				_put_in(i)
				get_tree().set_input_as_handled()
				return
