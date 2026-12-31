class_name Steps
extends Control
## How far one is: a row of dots.

var _now: int = 0
var _all: int = 1


func _init():
	rect_min_size = Vector2(300, 20)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func show_step(now: int, all: int):
	_now = now
	_all = max(all, 1)
	update()


func _draw():
	var step = min(rect_size.x / _all, 34.0)
	var from = rect_size.x * 0.5 - step * (_all - 1) * 0.5
	for i in _all:
		var at = Vector2(from + step * i, rect_size.y * 0.5)
		draw_circle(at, 8.0 if i == _now else 6.0, Color("6fb84a") if i < _now else Color("f39a3e") if i == _now else Color("e0d4bc"))
