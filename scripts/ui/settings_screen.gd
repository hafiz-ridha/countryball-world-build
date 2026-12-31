class_name SettingsScreen
extends ScreenPanel

var _world


func _init(world = null):
	_world = world
	_title = "Pengaturan"


func fill():
	column.add_child(SettingsPage.new(_world))
