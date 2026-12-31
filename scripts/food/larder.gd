class_name Larder
extends VBoxContainer
## Where free cooking begins: a tool, and up to five things to put in, which
## then lie in it for all to see. Nothing can go wrong; Foods.cook always knows
## a dish.

signal chosen(tool_id, inside)
## The recipe book is wanted.
signal book_wanted

const MOST = 5
const COLUMNS = 5
const SHELVES = [["fruit", "Buah", "apple"], ["greens", "Sayur", "carrot"], ["main", "Lauk", "chicken"], ["taste", "Bumbu", "honey"], ["drink", "Minum", "tea"]]

var inside = []
var tool_now = "pot"
var shelf = "fruit"

var _world
var _second = false
var _stage
var _tools
var _shelves
var _grid
var _scroll
var _slots
var _words
var _go
var _book
var _time: float = 0.0


## `inside` is what is in already.
func setup(world, tool_id: String, first: Array, second = false):
	_world = world
	_second = second
	tool_now = tool_id
	inside = first.duplicate()


func _ready():
	add_constant_override("separation", 6)
	_tools = HBoxContainer.new()
	_tools.alignment = BoxContainer.ALIGN_CENTER
	_tools.add_constant_override("separation", 10)
	add_child(_tools)
	for id in Kitchen.TOOLS:
		var tile = UiTheme.tile(Kitchen.TOOLS[id][0], load("res://assets/icons/menu/%s_big.svg" % Kitchen.TOOLS[id][1]), Vector2(150, 78), Cb.new(self, "use", [id]))
		tile.get_node("Words").add_font_override("font", U.font(15))
		tile.set_meta("tool", id)
		_tools.add_child(tile)
	var gap = Control.new()
	gap.rect_min_size.x = 24
	_tools.add_child(gap)
	_book = UiTheme.tile("Buku Resep", load("res://assets/icons/menu/recipes_big.svg"), Vector2(170, 78), Cb.new(self, "_open_book"))
	_book.get_node("Words").add_font_override("font", U.font(15))
	_book.toggle_mode = false
	_book.name = "Book"
	if GameInput.using_gamepad:
		_book.get_node("Words").text = U.t("Buku Resep") + "  " + GameInput.sign_of("LT")
	_tools.add_child(_book)
	var body = HBoxContainer.new()
	body.add_constant_override("separation", 14)
	add_child(body)
	_fill_left(body)
	var right = VBoxContainer.new()
	right.add_constant_override("separation", 6)
	body.add_child(right)
	_shelves = HBoxContainer.new()
	var shelf_row = HBoxContainer.new()
	right.add_child(shelf_row)
	shelf_row.add_child(UiTheme.pad_sign("LB"))
	shelf_row.add_child(_shelves)
	shelf_row.add_child(UiTheme.pad_sign("RB"))
	for entry in SHELVES:
		var button = UiTheme.button(entry[1], Cb.new(self, "show_shelf", [entry[0]]), true)
		button.icon = ItemIcons.of("food", "need_" + entry[2])
		button.expand_icon = true
		button.rect_min_size = Vector2(114, 50)
		button.focus_mode = Control.FOCUS_NONE
		button.set_meta("shelf", entry[0])
		_shelves.add_child(button)
	_scroll = ScrollContainer.new()
	_scroll.rect_min_size = Vector2(654, 382)
	_scroll.scroll_horizontal_enabled = false
	_scroll.follow_focus = true
	right.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_constant_override("hseparation", 5)
	_grid.add_constant_override("vseparation", 5)
	_scroll.add_child(_grid)
	var had = inside
	use(tool_now)
	for need in had:
		_stage.put(need, 0.0, true)


## The stage, what is in, and the big button.
func _fill_left(body):
	var left = VBoxContainer.new()
	left.add_constant_override("separation", 6)
	body.add_child(left)
	_stage = CookStage.new()
	_stage.setup(_world, _second, Vector2(470, 292))
	_stage.connect("touched", self, "toggle")
	left.add_child(_stage)
	_words = UiTheme.label("", 24, UiTheme.INK)
	_words.align = Label.ALIGN_CENTER
	_words.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
	_words.margin_top = 6
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_words)
	_slots = HBoxContainer.new()
	_slots.alignment = BoxContainer.ALIGN_CENTER
	left.add_child(_slots)
	for i in MOST:
		var slot = UiTheme.tile("", "", Vector2(88, 58), Cb.new(self, "_on_slot", [i]))
		slot.toggle_mode = false
		slot.get_node("Picture").margin_bottom = -4
		_slots.add_child(slot)
	var row = HBoxContainer.new()
	left.add_child(row)
	var dice = UiTheme.button("Kejutan", Cb.new(self, "surprise"))
	dice.rect_min_size = Vector2(150, 74)
	if GameInput.using_gamepad:
		dice.text = U.t("Kejutan") + " " + GameInput.sign_of("Y")
	row.add_child(dice)
	_go = UiTheme.button("Masak!", Cb.new(self, "_on_go"))
	_go.rect_min_size = Vector2(316, 74)
	_go.rect_pivot_offset = Vector2(158, 37)
	_go.add_font_override("font", U.font(26))
	for state in [["normal", "6fb84a"], ["hover", "86cf5e"], ["pressed", "4f9a3a"]]:
		_go.add_stylebox_override(state[0], UiTheme.box(Color(state[1]), 16, 9))
	row.add_child(_go)


func focus_first():
	_grid.get_child(0).grab_focus()


## With things in it already, the next press may cook them.
func ready_to_go():
	if not inside.empty():
		_go.grab_focus()


func _on_shelf(need: String):
	return need in Foods.book()["cook"]["goes_in"][tool_now]


## Another tool: what does not belong in it goes back on the shelf.
func use(id: String):
	tool_now = id
	for tile in _tools.get_children():
		if tile.has_meta("tool"):
			tile.set_pressed_no_signal(tile.get_meta("tool") == id)
	for need in inside.duplicate():
		if not _on_shelf(need):
			inside.erase(need)
			_stage.take_out(need)
	_stage.use_tool(id)
	show_shelf(shelf)


func show_shelf(which: String):
	var all = Foods.book()["cook"]["shelves"]
	var filled = []
	for button in _shelves.get_children():
		button.visible = not U.filter(all[button.get_meta("shelf")], Cb.new(self, "_on_shelf")).empty()
		if button.visible:
			filled.append(button.get_meta("shelf"))
	shelf = which if which in filled else filled[0]
	var focus = get_focus_owner()
	for button in _shelves.get_children():
		button.set_pressed_no_signal(button.get_meta("shelf") == shelf)
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	for need in U.filter(all[shelf], Cb.new(self, "_on_shelf")):
		var tile = UiTheme.tile(Foods.need_name(need), "", Vector2(122, 92), Cb.new(self, "toggle", [need]))
		tile.get_node("Picture").texture = ItemIcons.of("food", "need_" + need)
		tile.get_node("Words").add_font_override("font", U.font(15))
		tile.set_meta("need", need)
		_grid.add_child(tile)
	UiTheme.keep_rows(_grid)
	for i in range(COLUMNS - 1, _grid.get_child_count(), COLUMNS):
		_grid.get_child(i).focus_neighbour_right = NodePath(".")
	_grid.get_child(_grid.get_child_count() - 1).focus_neighbour_right = NodePath(".")
	_scroll.scroll_vertical = 0
	# Whoever is walking along the tools stays there.
	if focus == null or not is_instance_valid(focus) or focus.get_parent() != _tools:
		_grid.get_child(0).grab_focus()
	_refresh("")


func toggle(need: String):
	if need in inside:
		inside.erase(need)
		_stage.take_out(need)
		_world.life.sounds.play_at("bump", _world.player.global_translation, 0.3)
		_refresh("")
	elif inside.size() < MOST:
		inside.append(need)
		_stage.put(need)
		_refresh(U.t(Foods.need_name(need)) + "!")
	else:
		_refresh("Sudah penuh!")


func _on_slot(i: int):
	if i < inside.size():
		toggle(inside[i])


## Everything for some dish at once, for who cannot choose.
func surprise():
	for need in inside.duplicate():
		_stage.take_out(need)
	inside = []
	var dishes = []
	for id in _world.foods.recipes(tool_now):
		if _world.foods.of(id)["needs"].size() > 1:
			dishes.append(id)
	var wait = 0.0
	for need in _world.foods.of(U.pick(dishes))["needs"]:
		inside.append(need)
		_stage.put(need, wait)
		wait += 0.4
	_refresh("Hore!")
	_go.grab_focus()


func _refresh(words: String):
	for tile in _grid.get_children():
		tile.set_pressed_no_signal(tile.get_meta("need") in inside)
		tile.modulate.a = 0.5 if inside.size() >= MOST and not (tile.get_meta("need") in inside) else 1.0
	for i in MOST:
		var slot = _slots.get_child(i)
		var filled = i < inside.size()
		slot.get_node("Picture").texture = ItemIcons.of("food", "need_" + inside[i]) if filled else load("res://assets/icons/menu/plus.svg")
		slot.get_node("Picture").modulate.a = 1.0 if filled else 0.25
		slot.focus_mode = Control.FOCUS_ALL if filled else Control.FOCUS_NONE
	if words == "":
		words = "Mau masak apa?" if inside.empty() else "Tambah lagi, atau masak!"
	_words.text = words
	_go.text = U.t("Masak!") + ("  " + GameInput.sign_of("X") if GameInput.using_gamepad else "")
	if inside.empty() and _go.has_focus():
		_grid.get_child(0).grab_focus()
	_go.disabled = inside.empty()
	_go.focus_mode = Control.FOCUS_NONE if inside.empty() else Control.FOCUS_ALL


## The button breathes as soon as there is something to cook.
func _process(delta: float):
	_time += delta
	if GameInput.using_gamepad and Input.is_action_just_pressed("menu_filter"):
		_open_book()
	_go.rect_scale = Vector2.ONE * (1.0 + (0.0 if _go.disabled else abs(sin(_time * 3.0)) * 0.035))


func _open_book():
	emit_signal("book_wanted")


func _on_go():
	if inside.empty():
		_words.text = "Pilih bahannya dulu, ya!"
		_stage._ball.play_emote("greet")
	else:
		emit_signal("chosen", tool_now, inside.duplicate())


## The shoulder buttons change the shelf, X cooks at once, Y surprises.
func _input(event):
	for step in [["menu_prev", -1], ["menu_next", 1]]:
		if event.is_action_pressed(step[0]):
			var all = []
			for button in _shelves.get_children():
				if button.visible:
					all.append(button.get_meta("shelf"))
			get_tree().set_input_as_handled()
			show_shelf(all[posmod(all.find(shelf) + step[1], all.size())])
			_grid.get_child(0).grab_focus()
			return
	if event.is_action_pressed("menu_delete"):
		get_tree().set_input_as_handled()
		_on_go()
	elif event.is_action_pressed("menu_more"):
		get_tree().set_input_as_handled()
		surprise()
