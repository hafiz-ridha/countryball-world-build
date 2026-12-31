class_name GuideScreen
extends ScreenPanel
## What was found out about a country and what can be done there.

const PER_PAGE = 7

var _guide
var _page = 0
var _list
var _pages


func _init(guide, country_name: String):
	_guide = guide
	_title = U.t("Panduan %s") % U.t(country_name)


func fill():
	var done = 0
	for entry in CountryGuide.ACTIVITIES:
		done += int(_guide.has_done(entry[0]))
	column.add_child(UiTheme.label(U.t("Fakta ditemukan: %d dari %d      Kegiatan dicoba: %d dari %d") % [_guide.known(), _guide.facts.size(), done, CountryGuide.ACTIVITIES.size()], 16))
	column.add_child(UiTheme.label("Baca papan informasi, peta, atau menara pandang untuk menemukan fakta baru.", 14, Color("7a6656")))
	_list = VBoxContainer.new()
	_list.rect_min_size = Vector2(960, 330)
	column.add_child(_list)
	var row = HBoxContainer.new()
	column.add_child(row)
	row.add_child(UiTheme.button("Sebelumnya", Cb.new(self, "_turn", [-1])))
	_pages = UiTheme.label("", 16)
	_pages.align = Label.ALIGN_CENTER
	_pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_pages)
	row.add_child(UiTheme.button("Berikutnya", Cb.new(self, "_turn", [1])))
	var grid = GridContainer.new()
	grid.columns = 4
	grid.add_constant_override("hseparation", 26)
	grid.add_constant_override("vseparation", 2)
	column.add_child(grid)
	for entry in CountryGuide.ACTIVITIES:
		var on = _guide.has_done(entry[0])
		grid.add_child(UiTheme.label(U.t("Sudah: " if on else "Belum: ") + U.t(entry[1]), 14, Color("2f7d4f") if on else Color("a08f7c")))
	_turn(0)


func _turn(step: int):
	var count = U.maxi(U.ceili(_guide.facts.size() / float(PER_PAGE)), 1)
	_page = posmod(_page + step, count)
	for old in _list.get_children():
		_list.remove_child(old)
		old.queue_free()
	for i in range(_page * PER_PAGE, U.mini((_page + 1) * PER_PAGE, _guide.facts.size())):
		var fact = _guide.facts[i]
		var known = _guide.knows(i)
		var line = UiTheme.label("%s:  %s" % [U.t(fact["topic"]), U.t(fact["text"] if known else "belum ditemukan")], 17, UiTheme.INK if known else Color("a89d8c"))
		line.autowrap = true
		line.rect_min_size = Vector2(960, 42)
		_list.add_child(line)
	_pages.text = U.t("Halaman %d dari %d") % [_page + 1, count]
