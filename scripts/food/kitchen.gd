class_name Kitchen
extends VBoxContainer
## Cooking for fun: put everything in, stir, and be surprised. There is no
## clock, nothing burns and nothing can go wrong.

signal ready_to_eat
signal once_more

const STIRS = 3
## The tools: name, picture, and what one does with them.
const TOOLS = {"pot": ["Panci", "pot", "Aduk"], "pan": ["Wajan", "pan", "Balik"], "grill": ["Alat Bakar", "grill", "Balik"], "oven": ["Oven", "oven", "Panggang"], "bowl": ["Mangkuk", "bowl", "Aduk"], "blender": ["Blender", "blender", "Putar"]}
## A child who still presses the stirring button must not miss the dish.
const HOLD_SECONDS = 1.6

var _world
var _second = false
var _dish = ""
var _needs = []
var _inside = []
var _stirred: int = 0
var _stage
var _words
var _name
var _grid
var _stir
var _take
var _again
var _done = false
var _shown_for: float = -1.0
var _time: float = 0.0
var _tool = "pot"
## Cooked without a recipe: everything is in already, and the dish is a
## surprise.
var free = false


func setup(world, dish: String, inside = null, second = false):
	_world = world
	_second = second
	_dish = dish
	free = inside != null
	_needs = inside if free else world.foods.of(dish)["needs"]
	_tool = Foods.tool_of(dish)


## Whoever chose a tool keeps that one.
func use_tool(id: String):
	_tool = id


func _ready():
	add_constant_override("separation", 8)
	var middle = CenterContainer.new()
	middle.rect_min_size = Vector2(1138, 400)
	add_child(middle)
	_stage = CookStage.new()
	_stage.setup(_world, _second, Vector2(860, 400))
	_stage.use_tool(_tool)
	_stage.connect("revealed", self, "_on_revealed")
	middle.add_child(_stage)
	_words = UiTheme.label("", 30, UiTheme.ACCENT)
	_words.text = U.t("Masukkan semuanya!") if free else U.t("Memasak %s") % U.t(_world.foods.of(_dish)["name"])
	_words.align = Label.ALIGN_CENTER
	_words.set_anchors_and_margins_preset(Control.PRESET_TOP_WIDE)
	_words.margin_top = 8
	_words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_words)
	# The name of the dish on a ribbon below, once it is there.
	_name = UiTheme.label("", 32, UiTheme.CREAM)
	_name.align = Label.ALIGN_CENTER
	_name.valign = Label.VALIGN_CENTER
	_name.add_stylebox_override("normal", UiTheme.box(UiTheme.ACCENT, 16, 6))
	_name.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
	_name.margin_left = 150
	_name.margin_right = -150
	_name.margin_top = -66
	_name.margin_bottom = -12
	_name.visible = false
	_name.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_stage.add_child(_name)
	_grid = HBoxContainer.new()
	_grid.alignment = BoxContainer.ALIGN_CENTER
	_grid.rect_min_size.y = 92
	_grid.add_constant_override("separation", 10)
	add_child(_grid)
	for need in _needs:
		var tile = UiTheme.tile(Foods.need_name(need), "", Vector2(140, 92), Cb.new(self, "_put", [need]))
		tile.get_node("Picture").texture = ItemIcons.of("food", "need_" + need)
		tile.get_node("Words").add_font_override("font", U.font(15))
		tile.toggle_mode = false
		tile.set_meta("need", need)
		_grid.add_child(tile)
	_stir = _big(TOOLS[_tool][2], "_on_stir", 320)
	_take = _big("Ambil", "_on_take", 300)
	_again = _big("Masak lagi", "_on_again", 300)
	_grid.get_child(0).grab_focus()
	if free:
		for need in _needs:
			_put(need)


func focus_first():
	for button in _grid.get_children():
		if button.visible and not button.disabled:
			button.grab_focus()
			return


func _big(words: String, method: String, width: int):
	var button = UiTheme.button(words, Cb.new(self, method))
	button.rect_min_size = Vector2(width, 92)
	button.rect_pivot_offset = Vector2(width * 0.5, 46)
	button.add_font_override("font", U.font(28))
	button.visible = false
	if GameInput.using_gamepad and method != "_on_again":
		button.text = U.t(words) + "  " + GameInput.sign_of("A")
	_grid.add_child(button)
	return button


func _put(need: String):
	if need in _inside:
		return
	_inside.append(need)
	_stage.put(need, 0.0, free)
	var next = null
	for tile in _grid.get_children():
		if tile.has_meta("need"):
			if tile.get_meta("need") == need:
				tile.disabled = true
				tile.modulate.a = 0.35
			elif next == null and not (tile.get_meta("need") in _inside):
				next = tile
	if next != null:
		next.grab_focus()
	else:
		for tile in _grid.get_children():
			if tile.has_meta("need"):
				tile.visible = false
		_stir.visible = true
		_stir.grab_focus()
		_words.text = "Sekarang aduk!" if TOOLS[_tool][2] == "Aduk" else "Sekarang tekan tombolnya!"


func _on_stir():
	if _done:
		return
	_stirred += 1
	_stage.stir()
	_sound("sizzle" if _tool in ["pan", "grill", "oven"] or _stirred == STIRS else "stir")
	if _stirred < STIRS:
		_words.text = ["Aduk lagi!" if TOOLS[_tool][2] == "Aduk" else "Sekali lagi!", "Hampir jadi!" if _tool in ["bowl", "blender"] else "Hampir matang!"][U.mini(_stirred - 1, 1)]
		return
	_done = true
	_stir.visible = false
	_words.text = "Jadi apa, ya?"
	_stage.cover(_dish)


func _on_revealed():
	_words.text = "WAH!"
	_words.add_font_override("font", U.font(54))
	_name.text = _world.foods.of(_dish)["name"]
	_name.visible = true
	_shown_for = 0.0


## The dish stays on show until someone takes it.
func _on_take():
	emit_signal("ready_to_eat")


func _on_again():
	emit_signal("once_more")


func _sound(what: String):
	_world.life.sounds.play_at(what, _world.player.global_translation, 0.5)


func _process(delta: float):
	_time += delta
	_stir.rect_scale = Vector2.ONE * (1.0 + abs(sin(_time * 3.5)) * 0.05)
	if _shown_for < 0.0:
		return
	var before = _shown_for
	_shown_for += delta
	_words.rect_pivot_offset = _words.rect_size * 0.5
	_words.rect_scale = Vector2.ONE * (1.0 + 0.35 * max(0.4 - _shown_for, 0.0) / 0.4 + sin(_time * 5.0) * 0.03)
	if before < HOLD_SECONDS and _shown_for >= HOLD_SECONDS:
		_take.visible = true
		_again.visible = free
		_take.grab_focus()
