class_name DragFrom
extends Control
## Lets the things on the shelves of the build panel be dragged to a quick slot.

var sheet = ""


func get_drag_data_fw(_position, button):
	var id = button.get_meta("id")
	button.set_drag_preview(Hotbar.preview(ItemIcons.of(sheet, id)))
	return {"id": id}


func can_drop_data_fw(_position, _data, _button):
	return false


func drop_data_fw(_position, _data, _button):
	pass
