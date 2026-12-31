extends Control
## First scene of the game, and the stop between two countries. Showing it for
## a moment lets the old world be freed before the next one is built.

var _scene = ""
var _parts
var _kept: Array = []
var _frames: int = 0
var _failed = false
var _picture
var _count: int = 0


func _ready():
	var country = Countries.current()
	Countries.hide_cover(get_tree())
	theme = UiTheme.create()
	_picture = TravelPicture.new()
	_picture.setup(country)
	add_child(_picture)
	$Label.visible = false
	_scene = country["scene"]
	Guard.staged = true
	Guard.begin(country["id"])
	Guard.step("layar muat")


func _process(_delta: float):
	_frames += 1
	if _frames < 4:
		return
	if _parts == null:
		_parts = Array(ResourceLoader.get_dependencies(_scene)) if Guard.staged else []
		_count = _parts.size()
	_picture.progress = 0.04 + 0.4 * (1.0 - _parts.size() / float(U.maxi(_count, 1)))
	if not _parts.empty():
		# One file per frame, so that the diary can name the one that fails.
		var path = str(_parts.pop_front())
		path = path.substr(path.find("res://")).split("::")[0]
		Guard.step("muat " + path.get_file())
		_kept.append(load(path))
		return
	set_process(false)
	Guard.step("buka adegan")
	if get_tree().change_scene(_scene) != OK:
		_give_up()


## Never a screen that stands still: say so, and lead back to the globe.
func _give_up():
	Guard.finish()
	Guard.staged = Guard.always_staged
	St.travelling_to = ""
	if not St.visiting.empty():
		St.visiting = {}
		Link.close()
	_picture.stopped = true
	_picture.words = U.t("%s belum bisa dibuka. Tekan tombol apa saja untuk kembali ke Globe.") % U.t(Countries.current()["name"])
	_failed = true


func _input(event):
	if _failed and event.is_pressed() and not event.is_echo():
		_failed = false
		Countries.go_to_globe(get_tree())
