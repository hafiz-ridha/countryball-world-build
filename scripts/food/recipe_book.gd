class_name RecipeBook
extends VBoxContainer
## The book beside free cooking: on the left every dish that a tool can make in
## this country, on the right what goes in, in pictures. One press puts it all
## into the pot.

signal chosen(tool_id, needs, dish)

const COLUMNS = 5

var tool_now = "pot"
var dish = ""

var _world
var _tools
var _scroll
var _grid
var _page


func setup(world, tool_id: String):
	_world = world
	tool_now = tool_id


func _ready():
	add_constant_override("separation", 8)
	_tools = HBoxContainer.new()
	_tools.alignment = BoxContainer.ALIGN_CENTER
	_tools.add_constant_override("separation", 10)
	add_child(_tools)
	_tools.add_child(UiTheme.pad_sign("LB"))
	for id in Kitchen.TOOLS:
		var tile = UiTheme.tile(Kitchen.TOOLS[id][0], load("res://assets/icons/menu/%s_big.svg" % Kitchen.TOOLS[id][1]), Vector2(132, 78), Cb.new(self, "use", [id]))
		tile.get_node("Words").add_font_override("font", U.font(15))
		tile.focus_mode = Control.FOCUS_NONE
		tile.set_meta("tool", id)
		_tools.add_child(tile)
	_tools.add_child(UiTheme.pad_sign("RB"))
	var body = HBoxContainer.new()
	body.add_constant_override("separation", 16)
	add_child(body)
	_scroll = ScrollContainer.new()
	_scroll.rect_min_size = Vector2(742, 424)
	_scroll.scroll_horizontal_enabled = false
	_scroll.follow_focus = true
	body.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_constant_override("hseparation", 5)
	_grid.add_constant_override("vseparation", 5)
	_scroll.add_child(_grid)
	var paper = PanelContainer.new()
	paper.add_stylebox_override("panel", UiTheme.box(Color("fffaf0"), 16, 12))
	paper.rect_min_size = Vector2(374, 424)
	body.add_child(paper)
	_page = VBoxContainer.new()
	_page.add_constant_override("separation", 6)
	paper.add_child(_page)
	use(tool_now)


func focus_first():
	_grid.get_child(0).grab_focus()


func use(id: String):
	tool_now = id
	for tile in _tools.get_children():
		if tile.has_meta("tool"):
			tile.set_pressed_no_signal(tile.get_meta("tool") == id)
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	dish = ""
	for one in _world.foods.recipes(id):
		var tile = UiTheme.tile(_world.foods.of(one)["name"], "", Vector2(140, 98), Cb.new(self, "_on_tile", [one]))
		tile.get_node("Picture").texture = ItemIcons.of("food", one.substr(5))
		tile.get_node("Words").add_font_override("font", U.font(13))
		tile.set_meta("dish", one)
		tile.connect("focus_entered", self, "open_page", [one])
		_grid.add_child(tile)
	UiTheme.keep_rows(_grid, true)
	_scroll.scroll_vertical = 0
	focus_first()
	open_page(_grid.get_child(0).get_meta("dish"))


## With a controller one press is enough; a mouse or finger looks first.
func _on_tile(one: String):
	var was = dish
	open_page(one)
	if was == one or GameInput.using_gamepad and not GameInput.pointing:
		_on_take()


func open_page(one: String):
	for tile in _grid.get_children():
		tile.set_pressed_no_signal(tile.get_meta("dish") == one)
	if one == dish:
		return
	dish = one
	for old in _page.get_children():
		_page.remove_child(old)
		old.queue_free()
	var food = _world.foods.of(one)
	var picture = TextureRect.new()
	picture.texture = ItemIcons.of("food", one.substr(5))
	picture.expand = true
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.rect_min_size = Vector2(340, 104)
	_page.add_child(picture)
	var name_now = UiTheme.label(food["name"], 24, UiTheme.ACCENT)
	name_now.align = Label.ALIGN_CENTER
	name_now.clip_text = true
	_page.add_child(name_now)
	var needs = GridContainer.new()
	needs.columns = 3
	needs.add_constant_override("hseparation", 6)
	needs.add_constant_override("vseparation", 6)
	needs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	needs.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_page.add_child(needs)
	# First the tool, then what goes in.
	_part(needs, Kitchen.TOOLS[tool_now][0], load("res://assets/icons/menu/%s_big.svg" % Kitchen.TOOLS[tool_now][1]), Color("cfe6f5"))
	for need in food["needs"]:
		_part(needs, Foods.need_name(need), ItemIcons.of("food", "need_" + need), Color("fdeccb"))
	var take = UiTheme.button("Masukkan bahannya", Cb.new(self, "_on_take"))
	if GameInput.using_gamepad:
		take.text = U.t("Masukkan bahannya") + "  " + GameInput.sign_of("A")
	take.focus_mode = Control.FOCUS_NONE
	take.rect_min_size = Vector2(340, 56)
	for state in [["normal", "6fb84a"], ["hover", "86cf5e"], ["pressed", "4f9a3a"]]:
		take.add_stylebox_override(state[0], UiTheme.box(Color(state[1]), 16, 8))
	_page.add_child(take)


func _part(row, words: String, picture, color: Color):
	var tile = PanelContainer.new()
	tile.add_stylebox_override("panel", UiTheme.box(color, 12, 3))
	tile.rect_min_size = Vector2(110, 86)
	row.add_child(tile)
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 0)
	tile.add_child(column)
	var image = TextureRect.new()
	image.texture = picture
	image.expand = true
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.size_flags_vertical = Control.SIZE_EXPAND_FILL
	column.add_child(image)
	var name_now = UiTheme.label(words, 14)
	name_now.align = Label.ALIGN_CENTER
	name_now.clip_text = true
	column.add_child(name_now)


func _on_take():
	emit_signal("chosen", tool_now, _world.foods.of(dish)["needs"].duplicate(), dish)


## The shoulder buttons turn to the next tool.
func _input(event):
	for step in [["menu_prev", -1], ["menu_next", 1]]:
		if event.is_action_pressed(step[0]):
			var all = Kitchen.TOOLS.keys()
			get_tree().set_input_as_handled()
			use(all[posmod(all.find(tool_now) + step[1], all.size())])
			return
