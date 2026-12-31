class_name CountryPicker
extends ScreenPanel
## Every country on one page, to travel from the menu, by plane or by ship.

signal chosen(id)

var _here = ""
var _region = ""


func _init(here: String, title: String):
	_here = here
	_title = title


func fill():
	var grid = GridContainer.new()
	grid.columns = 5
	grid.add_constant_override("hseparation", 8)
	grid.add_constant_override("vseparation", 8)
	column.add_child(grid)
	for country in Countries.all():
		var button = UiTheme.button(country["name"], Cb.new(self, "_pick", [country["id"]]))
		button.icon = UiTheme.small_flag(JsonData.load_dict(country["config"]), Vector2(54, 36))
		button.add_font_override("font", U.font(17))
		button.align = Button.ALIGN_LEFT
		button.clip_text = true
		button.rect_min_size = Vector2(214, 62)
		button.disabled = country["id"] == _here
		grid.add_child(button)
	column.add_child(UiTheme.label("Dunia yang sedang dibuka disimpan lebih dulu.", 15))


func _pick(id: String):
	emit_signal("chosen", id)
