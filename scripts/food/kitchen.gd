class_name Kitchen
extends VBoxContainer
## Cooking for fun: put everything in, stir, done. There is no clock, nothing
## burns and nothing can go wrong.

signal ready_to_eat
signal left

const STIRS = 3

var _world
var _dish = ""
var _needs = []
var _inside = []
var _stirred: int = 0
var _pot
var _pieces
var _words
var _grid
var _stir
var _take
var _time: float = 0.0
var _shake: float = 0.0
var _done = false


func setup(world, dish: String):
	_world = world
	_dish = dish
	_needs = world.foods.of(dish)["needs"]


func _ready():
	rect_min_size = Vector2(1138, 366)
	add_constant_override("separation", 10)
	var name_now = UiTheme.label("", 22)
	name_now.text = U.t("Memasak %s") % U.t(_world.foods.of(_dish)["name"])
	name_now.align = Label.ALIGN_CENTER
	add_child(name_now)
	var stage = Control.new()
	stage.rect_min_size = Vector2(1138, 170)
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(stage)
	_pot = TextureRect.new()
	_pot.texture = preload("res://assets/icons/menu/pot_big.svg")
	_pot.expand = true
	_pot.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_pot.rect_size = Vector2(220, 165)
	_pot.rect_position = Vector2(459, 4)
	_pot.rect_pivot_offset = Vector2(110, 150)
	_pieces = Control.new()
	_pieces.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.add_child(_pieces)
	stage.add_child(_pot)
	_words = UiTheme.label("Masukkan semua bahannya!", 18, UiTheme.ACCENT)
	_words.align = Label.ALIGN_CENTER
	add_child(_words)
	_grid = HBoxContainer.new()
	_grid.alignment = BoxContainer.ALIGN_CENTER
	add_child(_grid)
	for need in _needs:
		var tile = UiTheme.tile(Foods.need_name(need), "", Vector2(130, 84), Cb.new(self, "_put", [need]))
		tile.get_node("Picture").texture = ItemIcons.of("food", "need_" + need)
		tile.toggle_mode = false
		tile.set_meta("need", need)
		_grid.add_child(tile)
	_stir = UiTheme.button("Aduk", Cb.new(self, "_on_stir"))
	_stir.rect_min_size = Vector2(190, 84)
	_stir.visible = false
	_grid.add_child(_stir)
	_take = UiTheme.button("Ambil", Cb.new(self, "emit_signal", ["ready_to_eat"]))
	_take.rect_min_size = Vector2(190, 84)
	_take.visible = false
	_grid.add_child(_take)
	_grid.get_child(0).grab_focus()


func _put(need: String):
	if need in _inside:
		return
	_inside.append(need)
	var next = null
	for tile in _grid.get_children():
		if tile.has_meta("need"):
			if tile.get_meta("need") == need:
				tile.disabled = true
				tile.modulate.a = 0.35
			elif next == null and not (tile.get_meta("need") in _inside):
				next = tile
	var piece = TextureRect.new()
	piece.texture = ItemIcons.of("food", "need_" + need)
	piece.rect_position = Vector2(520, -70)
	piece.set_meta("fall", 0.0)
	_pieces.add_child(piece)
	_sound("stir")
	if next != null:
		next.grab_focus()
	else:
		for tile in _grid.get_children():
			if tile.has_meta("need"):
				tile.visible = false
		_stir.visible = true
		_stir.grab_focus()
		_words.text = "Sekarang aduk!"


func _on_stir():
	if _done:
		return
	_stirred += 1
	_shake = 0.5
	_sound("sizzle" if _stirred == STIRS else "stir")
	if _stirred < STIRS:
		_words.text = ["Aduk lagi!", "Hampir matang!"][U.mini(_stirred - 1, 1)]
		return
	_done = true
	_stir.visible = false
	_words.text = U.t("Jadi! %s siap disantap.") % U.t(_world.foods.of(_dish)["name"])
	_pot.texture = ItemIcons.of("food", _dish.substr(5))
	_shake = 0.8
	_take.visible = true
	_take.grab_focus()
	_world.life.sounds.play_at("ding", _world.player.global_translation, 0.5)


func _sound(what: String):
	_world.life.sounds.play_at(what, _world.player.global_translation, 0.5)


func _process(delta: float):
	_time += delta
	_shake = max(_shake - delta, 0.0)
	var wobble = sin(_time * 26.0) * _shake
	_pot.rect_rotation = wobble * 9.0
	_pot.rect_scale = Vector2.ONE * (1.0 + sin(_time * 2.2) * 0.012 + _shake * 0.12)
	for piece in _pieces.get_children():
		var fall = piece.get_meta("fall") + delta * 2.4
		piece.set_meta("fall", fall)
		piece.rect_position = Vector2(520, -70 + 110 * min(fall, 1.0) * min(fall, 1.0))
		piece.rect_rotation = fall * 60.0
		if fall >= 1.0:
			piece.queue_free()
			_shake = max(_shake, 0.2)
