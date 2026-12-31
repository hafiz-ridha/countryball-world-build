class_name AlbumScreen
extends ScreenPanel
## The photos the player took, newest first: by country, with a few words and
## a mark for the best ones. What is known about a photo is in the settings.

const PER_PAGE = 8
const WORDS = ["", "Hari yang cerah", "Kota buatanku", "Jalan-jalan seru", "Bersama sahabat", "Landmark kebanggaan", "Malam berbintang", "Hujan turun",
		"Gaya baruku", "Pesta kota", "Tempat favorit", "Pemandangan indah", "Hari bersama keluarga"]

var _all = []
var _files = []
var _page = 0
var _grid
var _pages
var _big
var _shown = ""
var _delete
var _best
var _name
var _asked = false
var _waiting = []
var _filters = []
var _filter = 0
var _filter_button


func _init():
	_title = "Album Foto"


## Notes what is on a picture that was just taken.
static func remember(file: String, world):
	var album = SaveManager.load_settings().get("album", {})
	album = album.duplicate() if typeof(album) == TYPE_DICTIONARY else {}
	album[file] = {"country": world.config["id"], "world": world.world_name, "date": Time.get_datetime_string_from_system(false, true).left(16)}
	SaveManager.set_setting("album", album)


static func about(file: String):
	var album = SaveManager.load_settings().get("album", {})
	var entry = album.get(file) if typeof(album) == TYPE_DICTIONARY else null
	return entry if typeof(entry) == TYPE_DICTIONARY else {}


static func _note_down(file: String, key: String, value):
	var album = SaveManager.load_settings().get("album", {})
	album = album.duplicate() if typeof(album) == TYPE_DICTIONARY else {}
	var entry = about(file).duplicate()
	entry[key] = value
	album[file] = entry
	SaveManager.set_setting("album", album)


func fill():
	for file in U.files_at(St.platform_files_folder):
		if file.ends_with(".png"):
			_all.append(file)
	_all.sort()
	_all.invert()
	_filters = [["", "Semua"], ["best", "Favorit"]]
	for country in Countries.all():
		for file in _all:
			if about(file).get("country") == country["id"]:
				_filters.append([country["id"], country["name"]])
				break
	var top = HBoxContainer.new()
	column.add_child(top)
	_filter_button = UiTheme.button("", Cb.new(self, "_next_filter"))
	_filter_button.rect_min_size.x = 260
	top.add_child(_filter_button)
	_grid = GridContainer.new()
	_grid.columns = 4
	_grid.rect_min_size = Vector2(960, 330)
	column.add_child(_grid)
	_big = TextureRect.new()
	_big.expand = true
	_big.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_big.rect_min_size = Vector2(832, 440)
	_big.visible = false
	column.add_child(_big)
	var row = HBoxContainer.new()
	column.add_child(row)
	row.add_child(UiTheme.button("Sebelumnya", Cb.new(self, "_turn", [-1])))
	_pages = UiTheme.label("", 16)
	_pages.align = Label.ALIGN_CENTER
	_pages.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(_pages)
	_name = UiTheme.button("Beri judul", Cb.new(self, "_rename"))
	row.add_child(_name)
	_best = UiTheme.button("Favorit", Cb.new(self, "_mark"), true)
	row.add_child(_best)
	_delete = UiTheme.button("Hapus foto", Cb.new(self, "_remove"))
	row.add_child(_delete)
	row.add_child(UiTheme.button("Berikutnya", Cb.new(self, "_turn", [1])))
	_sift()


func _next_filter():
	_filter = (_filter + 1) % _filters.size()
	_page = 0
	_sift()


func _sift():
	var kind = _filters[_filter][0]
	_files = []
	for file in _all:
		var entry = about(file)
		if kind == "" or kind == "best" and entry.get("best", false) == true or entry.get("country") == kind:
			_files.append(file)
	_filter_button.text = "%s: %s" % [U.t("Tampilkan"), U.t(_filters[_filter][1])]
	_turn(0)


func _turn(step: int):
	_asked = false
	if _shown != "":
		if not _files.empty() and step != 0:
			_open(_files[posmod(_files.find(_shown) + step, _files.size())])
		return
	for button in [_delete, _best, _name]:
		button.visible = false
	var count = U.maxi(U.ceili(_files.size() / float(PER_PAGE)), 1)
	_page = posmod(_page + step, count)
	for old in _grid.get_children():
		_grid.remove_child(old)
		old.queue_free()
	_waiting = []
	for i in range(_page * PER_PAGE, U.mini((_page + 1) * PER_PAGE, _files.size())):
		var tile = UiTheme.tile(_words_for(_files[i]), "", Vector2(234, 160), Cb.new(self, "_open", [_files[i]]))
		tile.toggle_mode = false
		_grid.add_child(tile)
		_waiting.append([_files[i], tile.get_node("Picture")])
	_pages.text = U.t("Halaman %d dari %d") % [_page + 1, count] if not _files.empty() else U.t("Belum ada foto di sini. Ambil lewat Mode Foto di menu.")


## Title, country and day, as far as they are known.
func _words_for(file: String):
	var entry = about(file)
	var parts = PoolStringArray()
	if entry.get("best", false) == true:
		parts.append("*")
	if str(entry.get("title", "")) != "":
		parts.append(U.t(str(entry["title"])))
	for country in Countries.all():
		if country["id"] == entry.get("country"):
			parts.append(U.t(country["name"]))
	var date = str(entry.get("date", ""))
	if date != "" and not date.begins_with("0000"):
		parts.append(date.left(10))
	return "  ".join(parts) if parts.size() > 0 else file.get_basename().replace("countryball-", U.t("Foto") + " ")


## One picture a frame, as reading them takes the console a moment.
func _process(_delta: float):
	if not _waiting.empty():
		var next = _waiting.pop_front()
		if is_instance_valid(next[1]):
			next[1].texture = _picture(next[0], 320)


func _open(file: String):
	_shown = file
	_asked = false
	_grid.visible = false
	_filter_button.visible = false
	_big.visible = true
	_big.texture = _picture(file, 0)
	for button in [_delete, _best, _name]:
		button.visible = true
	_delete.text = "Hapus foto"
	_best.set_pressed_no_signal(about(file).get("best", false) == true)
	_describe()
	_best.grab_focus()


func _describe():
	var text = _words_for(_shown)
	var world = str(about(_shown).get("world", ""))
	_pages.text = text + ("  (%s)" % world if world != "" else "")


func _rename():
	var at = WORDS.find(str(about(_shown).get("title", "")))
	_note_down(_shown, "title", WORDS[(at + 1) % WORDS.size()])
	_describe()


func _mark():
	_note_down(_shown, "best", not about(_shown).get("best", false) == true)
	_describe()


func _remove():
	if not _asked:
		_asked = true
		_delete.text = "Tekan lagi untuk menghapus"
		return
	U.remove(St.platform_files_folder.plus_file(_shown))
	var album = SaveManager.load_settings().get("album", {})
	if typeof(album) == TYPE_DICTIONARY and album.has(_shown):
		album = album.duplicate()
		album.erase(_shown)
		SaveManager.set_setting("album", album)
	_files.erase(_shown)
	_all.erase(_shown)
	close()


func close():
	if _shown == "":
		.close()
		return
	_shown = ""
	_big.visible = false
	_big.texture = null
	_grid.visible = true
	_filter_button.visible = true
	_sift()
	focus_first()


static func _picture(file: String, width: int):
	return SaveManager.read_picture(St.platform_files_folder.plus_file(file), width)
