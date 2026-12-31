class_name UiTheme
extends Reference
## Cozy rounded theme shared by all screens.

const INK = Color("3b2f2a")
const CREAM = Color("fff8ea")
const ACCENT = Color("e4572e")
const FOCUS = Color("1f6fe0")


## Size of the words and contrast, as the player set them.
static func use_settings():
	var saved = SaveManager.load_settings()
	var size = saved.get("text_size", 1.0)
	St.text_scale = clamp(float(size), 1.0, 1.4) if typeof(size) == TYPE_REAL or typeof(size) == TYPE_INT else 1.0
	St.contrast = saved.get("contrast", false) == true


static func create():
	var theme = Theme.new()
	theme.default_font = U.font(17)
	theme.set_stylebox("panel", "PanelContainer", box(CREAM, 18, 14))
	theme.set_stylebox("normal", "Button", box(Color("f3e3c6"), 12, 9))
	theme.set_stylebox("hover", "Button", box(Color("fbd793"), 12, 9))
	theme.set_stylebox("pressed", "Button", box(ACCENT, 12, 9))
	theme.set_stylebox("disabled", "Button", box(Color("eee6d8"), 12, 9))
	var focus = box(Color.transparent, 12, 9)
	# Blue, because what is switched on is orange: both have to be seen at once.
	focus.border_color = FOCUS
	focus.set_border_width_all(5 if St.contrast or GameInput.using_gamepad else 3)
	focus.set_expand_margin_all(2)
	theme.set_stylebox("focus", "Button", focus)
	for state in ["font_color", "font_color_hover", "font_color_focus"]:
		theme.set_color(state, "Button", INK)
	theme.set_color("font_color_pressed", "Button", CREAM)
	theme.set_color("font_color_disabled", "Button", Color("a89d8c"))
	theme.set_color("font_color", "Label", INK)
	theme.set_stylebox("normal", "LineEdit", box(Color.white, 12, 9))
	var writing = box(Color.transparent, 12, 9)
	writing.border_color = ACCENT
	writing.set_border_width_all(3)
	theme.set_stylebox("focus", "LineEdit", writing)
	theme.set_color("font_color", "LineEdit", INK)
	theme.set_color("cursor_color", "LineEdit", INK)
	theme.set_stylebox("scroll", "VScrollBar", box(Color("eee6d8"), 5, 4))
	for state in ["grabber", "grabber_highlight", "grabber_pressed"]:
		theme.set_stylebox(state, "VScrollBar", box(Color("d9b98a"), 5, 4))
	return theme


## The little picture that belongs to these words, for those who cannot read
## yet. Words may be followed by a colon and a value.
static func icon_for(text: String):
	var words = text.split(":")[0].split("  ")[0].strip_edges()
	return load(St.menu_icons[words]) if St.menu_icons.has(words) else null


## Button that calls `action` when pressed.
static func button(text: String, action, toggle = false):
	var result = Button.new()
	result.text = "" if text in ["<", ">"] else text
	result.icon = icon_for(text)
	result.toggle_mode = toggle
	result.connect("pressed", load("res://scripts/ui/ui_theme.gd"), "_fn_ui_theme0", [action])
	return result


## The flag of a country file as an icon; buttons show icons at their own size.
static func small_flag(config: Dictionary, size = Vector2(36, 24)):
	var key = "%s %d" % [config["id"], int(size.x)]
	if not St.small_flags.has(key):
		var image = load(config.get("flag_icon", config["flag"])).get_data()
		if image.is_compressed():
			image.decompress()
		image.resize(int(size.x), int(size.y), Image.INTERPOLATE_LANCZOS)
		var texture = ImageTexture.new()
		texture.create_from_image(image, Texture.FLAG_FILTER)
		St.small_flags[key] = texture
	return St.small_flags[key]


static func label(text: String, size: int = 17, color = INK):
	var result = Label.new()
	result.text = text
	result.add_font_override("font", U.font(size))
	if St.contrast and U.luminance(color) < 0.75:
		color = Color.black
	result.add_color_override("font_color", color)
	return result


## In a grid the D-pad stays in its row, and a short last row is still found
## from above. Without this the engine jumps to whatever looks near.
static func keep_rows(grid, left_too = false):
	var all = []
	for child in grid.get_children():
		if child is Button and child.visible and child.focus_mode != Control.FOCUS_NONE:
			all.append(child)
	var wide = grid.columns
	for i in all.size():
		var tile = all[i]
		var here = NodePath(".")
		if i % wide > 0:
			tile.focus_neighbour_left = tile.get_path_to(all[i - 1])
		elif left_too:
			tile.focus_neighbour_left = here
		if i % wide < wide - 1 and i + 1 < all.size():
			tile.focus_neighbour_right = tile.get_path_to(all[i + 1])
		elif left_too or i % wide < wide - 1:
			tile.focus_neighbour_right = here
		if i >= wide:
			tile.focus_neighbour_top = tile.get_path_to(all[i - wide])
		if i + wide < all.size():
			tile.focus_neighbour_bottom = tile.get_path_to(all[i + wide])
		elif i / wide < (all.size() - 1) / wide:
			tile.focus_neighbour_bottom = tile.get_path_to(all[-1])


## The sign of a controller button, to stand beside what it does.
static func pad_sign(button: String, size: int = 26):
	var result = label(GameInput.sign_of(button), size)
	result.visible = GameInput.using_gamepad
	return result


## Button with a picture above its name. `picture` may be a path that is missing.
static func tile(text: String, picture, size: Vector2, action):
	var result = button("", action, true)
	result.rect_min_size = size
	var image = TextureRect.new()
	if typeof(picture) != TYPE_STRING:
		image.texture = picture
	elif picture != "" and ResourceLoader.exists(picture):
		image.texture = load(picture)
	image.expand = true
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.set_anchors_and_margins_preset(Control.PRESET_WIDE)
	image.margin_top = 4
	image.margin_bottom = -25
	image.name = "Picture"
	result.add_child(image)
	var words = label(text, 13)
	words.name = "Words"
	words.align = Label.ALIGN_CENTER
	words.clip_text = true
	words.mouse_filter = Control.MOUSE_FILTER_IGNORE
	words.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_WIDE)
	words.margin_top = -25
	words.margin_bottom = -4
	result.add_child(words)
	return result


static func logo(size: Vector2):
	var result = TextureRect.new()
	result.texture = preload("res://assets/branding/logo_1200.png")
	result.expand = true
	result.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	result.rect_min_size = size
	result.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return result


static func box(color: Color, radius: int, margin: int):
	var style = StyleBoxFlat.new()
	if St.contrast and color.a > 0.3:
		# Light things white, dark things darker, and an edge round everything.
		color = Color.white if U.luminance(color) > 0.5 else color.darkened(0.35)
		style.border_color = Color.black
		style.set_border_width_all(2)
	style.bg_color = color
	style.set_corner_radius_all(radius)
	for side in 4:
		style.set_default_margin(side, margin)
	return style


static func _fn_ui_theme0(action):
	action.run([])
