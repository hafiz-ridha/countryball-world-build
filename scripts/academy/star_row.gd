class_name StarRow
extends Control
## Three stars, of which some are won.

var _won: int = 0


func _init(won: int = 0, size: int = 24):
	_won = won
	rect_min_size = Vector2(size * 3.4, size)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _draw():
	var r = rect_size.y * 0.5
	for i in 3:
		var c = Vector2(rect_size.x * 0.5 + (i - 1) * r * 2.25, r)
		var points = PoolVector2Array()
		for k in 10:
			var a = -PI * 0.5 + PI * k / 5.0
			points.append(c + Vector2(cos(a), sin(a)) * r * (0.96 if k % 2 == 0 else 0.44))
		draw_colored_polygon(points, Color("ffc23c") if i < _won else Color("e4dac6"))
		points.append(points[0])
		draw_polyline(points, Color("8a5a1a") if i < _won else Color("b8a888"), max(r * 0.09, 1.5), true)
