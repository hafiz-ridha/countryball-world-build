class_name Hotbar
extends HBoxContainer
## Nine quick slots at the bottom of the screen. A click, a key or the shoulder
## buttons choose one; things can be dragged between slots and out of the bag.

signal used(index)

const TILE = Vector2(58, 54)

var inventory
var paper = Color("f3e3c6")
var _tiles = []


func setup(new_inventory, color = Color("f3e3c6")):
	inventory = new_inventory
	paper = color
	add_constant_override("separation", 4)
	for i in Inventory.SLOTS:
		var tile = Button.new()
		tile.rect_min_size = TILE
		tile.focus_mode = Control.FOCUS_NONE
		tile.toggle_mode = true
		for state in ["normal", "hover", "pressed"]:
			var box = UiTheme.box({"normal": U.alpha(paper, 0.9), "hover": Color("fbd793"), "pressed": Color("ffe9b8")}[state], 11, 2)
			if state == "pressed":
				box.set_border_width_all(4)
				box.border_color = UiTheme.ACCENT
			tile.add_stylebox_override(state, box)
		var picture = TextureRect.new()
		picture.name = "Picture"
		picture.expand = true
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		picture.set_anchors_and_margins_preset(Control.PRESET_WIDE)
		picture.margin_left = 5
		picture.margin_top = 5
		picture.margin_right = -5
		picture.margin_bottom = -5
		tile.add_child(picture)
		var number = UiTheme.label(str(i + 1), 11, Color("8a7565"))
		number.rect_position = Vector2(5, 1)
		number.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(number)
		var count = UiTheme.label("∞", 13, Color("8a7565"))
		count.name = "Count"
		count.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_RIGHT)
		count.margin_left = -18
		count.margin_top = -19
		count.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(count)
		tile.connect("pressed", self, "_on_pressed", [i])
		tile.set_meta("slot", i)
		tile.set_drag_forwarding(self)
		add_child(tile)
		_tiles.append(tile)
	inventory.connect("changed", self, "refresh")
	refresh()


func refresh():
	for i in _tiles.size():
		var slot = inventory.slots[i]
		_tiles[i].set_pressed_no_signal(i == inventory.index)
		_tiles[i].get_node("Picture").texture = inventory.picture_of(slot["id"]) if slot != null else null
		_tiles[i].get_node("Count").visible = slot != null and not Inventory.TOOLS.has(slot["id"])
		_tiles[i].hint_tooltip = U.t(inventory.name_of(slot["id"])) if slot != null else ""


## What the chosen slot holds, in words.
func words():
	var slot = inventory.held()
	return U.t(inventory.name_of(slot["id"])) if slot != null else ""


func _on_pressed(i: int):
	refresh()
	emit_signal("used", i)


## Rolling the wheel over the slots walks along them.
func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index in [BUTTON_WHEEL_UP, BUTTON_WHEEL_DOWN]:
		inventory.step(-1 if event.button_index == BUTTON_WHEEL_UP else 1)
		accept_event()


func get_drag_data_fw(_position, tile):
	var i = tile.get_meta("slot")
	if inventory.slots[i] == null:
		return null
	tile.set_drag_preview(preview(inventory.picture_of(inventory.slots[i]["id"])))
	return {"slot": i, "of": inventory, "id": inventory.slots[i]["id"]}


func can_drop_data_fw(_position, data, _tile):
	return typeof(data) == TYPE_DICTIONARY and data.has("id")


func drop_data_fw(_position, data, tile):
	var i = tile.get_meta("slot")
	if data.has("slot") and data["of"] == inventory:
		inventory.swap(data["slot"], i)
	else:
		inventory.put(i, data["id"])


static func preview(picture):
	var image = TextureRect.new()
	image.texture = picture
	image.expand = true
	image.rect_size = Vector2(80, 60)
	image.rect_position = Vector2(-40, -30)
	var holder = Control.new()
	holder.add_child(image)
	return holder
