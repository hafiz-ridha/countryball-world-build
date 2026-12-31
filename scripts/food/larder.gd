class_name Larder
extends VBoxContainer
## Where free cooking begins: a tool, and up to five things to put in. Nothing
## can go wrong; Foods.cook always knows a dish.

signal chosen(tool_id, inside)

const MOST = 5
const COLUMNS = 10

var inside = []
var tool_now = "pot"

var _world
var _first = ""
var _tools
var _grid
var _scroll
var _words
var _go


## `first` is an ingredient that is in already, or empty.
func setup(world, tool_id: String, first: String):
	_world = world
	tool_now = tool_id
	if first != "":
		inside.append(first)


func _ready():
	rect_min_size = Vector2(1138, 366)
	add_constant_override("separation", 6)
	_tools = HBoxContainer.new()
	_tools.alignment = BoxContainer.ALIGN_CENTER
	add_child(_tools)
	for id in Kitchen.TOOLS:
		var button = UiTheme.button(Kitchen.TOOLS[id][0], Cb.new(self, "use", [id]), true)
		button.icon = load("res://assets/icons/menu/%s.svg" % Kitchen.TOOLS[id][1])
		button.rect_min_size = Vector2(150, 44)
		button.set_meta("tool", id)
		_tools.add_child(button)
	_scroll = ScrollContainer.new()
	_scroll.rect_min_size = Vector2(1138, 246)
	_scroll.scroll_horizontal_enabled = false
	_scroll.follow_focus = true
	add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = COLUMNS
	_grid.add_constant_override("hseparation", 4)
	_grid.add_constant_override("vseparation", 4)
	_scroll.add_child(_grid)
	var foot = HBoxContainer.new()
	add_child(foot)
	_words = UiTheme.label("", 17, UiTheme.ACCENT)
	_words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_words.clip_text = true
	foot.add_child(_words)
	_go = UiTheme.button("Masak!", Cb.new(self, "_on_go"))
	_go.rect_min_size = Vector2(200, 50)
	foot.add_child(_go)
	use(tool_now)


## Another tool: what does not belong in it goes back on the shelf.
func use(id: String):
	tool_now = id
	for button in _tools.get_children():
		button.set_pressed_no_signal(button.get_meta("tool") == id)
	var list = Foods.book()["cook"]["goes_in"][id]
	var kept = []
	for need in inside:
		if need in list:
			kept.append(need)
	inside = kept
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	for need in list:
		var tile = UiTheme.tile(Foods.need_name(need), "", Vector2(108, 78), Cb.new(self, "toggle", [need]))
		tile.get_node("Picture").texture = ItemIcons.of("food", "need_" + need)
		tile.set_meta("need", need)
		_grid.add_child(tile)
	_scroll.scroll_vertical = 0
	_grid.get_child(0).grab_focus()
	_refresh()


func toggle(need: String):
	if need in inside:
		inside.erase(need)
	elif inside.size() < MOST:
		inside.append(need)
		_world.life.sounds.play_at("pop", _world.player.global_translation, 0.4)
	else:
		_refresh()
		_words.text = "Sudah penuh! Lepas satu dulu."
		return
	_refresh()


func _refresh():
	for tile in _grid.get_children():
		tile.set_pressed_no_signal(tile.get_meta("need") in inside)
	var names = PoolStringArray()
	for need in inside:
		names.append(U.t(Foods.need_name(need)))
	_words.text = U.t("Pilih alat, lalu pilih sampai %d bahan.") % MOST if inside.empty() else U.t("Di dalam: %s") % names.join(", ")
	_go.disabled = inside.empty()
	_go.focus_mode = Control.FOCUS_NONE if inside.empty() else Control.FOCUS_ALL


func _on_go():
	if not inside.empty():
		emit_signal("chosen", tool_now, inside.duplicate())


## The shoulder buttons change the tool, X cooks at once.
func _input(event):
	for step in [["menu_prev", -1], ["menu_next", 1]]:
		if event.is_action_pressed(step[0]):
			var all = Kitchen.TOOLS.keys()
			get_tree().set_input_as_handled()
			use(all[posmod(all.find(tool_now) + step[1], all.size())])
			return
	if event.is_action_pressed("menu_delete"):
		get_tree().set_input_as_handled()
		_on_go()
