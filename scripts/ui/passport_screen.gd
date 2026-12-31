class_name PassportScreen
extends ScreenPanel
## A stamp for every country that was visited, and what was found there. It
## counts nothing against anybody: a country that waits simply waits.

const COLUMNS = 5


func _init():
	_title = "Paspor"


func fill():
	var visited = 0
	var grid = GridContainer.new()
	grid.columns = COLUMNS
	grid.add_constant_override("hseparation", 8)
	grid.add_constant_override("vseparation", 6)
	for country in Countries.all():
		var note = CountryGuide.summary(country["id"])
		visited += int(note["visited"])
		grid.add_child(_page(country, note))
	column.add_child(UiTheme.label(U.t("Negara dikunjungi: %d dari %d") % [visited, Countries.all().size()], 16))
	column.add_child(grid)


func _page(country: Dictionary, note: Dictionary):
	var config = JsonData.load_dict(country["config"])
	var page = PanelContainer.new()
	page.add_stylebox_override("panel", UiTheme.box(Color("fbe9c4") if note["visited"] else Color("eee6d8"), 10, 7))
	page.rect_min_size = Vector2(218, 88)
	var row = HBoxContainer.new()
	row.add_constant_override("separation", 8)
	page.add_child(row)
	var flag = TextureRect.new()
	flag.texture = load(config.get("flag_icon", config["flag"]))
	flag.expand = true
	flag.rect_min_size = Vector2(54, 36)
	flag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	flag.modulate = Color.white if note["visited"] else Color(1, 1, 1, 0.45)
	row.add_child(flag)
	var words = VBoxContainer.new()
	words.add_constant_override("separation", 0)
	row.add_child(words)
	var name_now = UiTheme.label(country["name"], 16)
	name_now.clip_text = true
	name_now.rect_min_size.x = 140
	words.add_child(name_now)
	if note["visited"]:
		words.add_child(UiTheme.label(U.t("Fakta %d   Kegiatan %d") % [note["facts"], note["done"]], 13, Color("7a6656")))
		words.add_child(UiTheme.label(U.t("Foto %d") % note["photos"] + ("   " + U.t("Landmark dilihat") if note["landmark"] else ""), 13, Color("2f7d4f") if note["landmark"] else Color("7a6656")))
	else:
		words.add_child(UiTheme.label("Belum dikunjungi", 13, Color("a08f7c")))
	return page
