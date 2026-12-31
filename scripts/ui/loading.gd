extends Control
## First scene of the game, and the stop between two countries. Showing it for
## a moment lets the old world be freed before the next one is built.

var _scene = ""
var _parts
var _kept: Array = []
var _frames: int = 0


func _ready():
	var country = Countries.current()
	theme = UiTheme.create()
	var label = $Label
	var flag = TextureRect.new()
	var config = JsonData.load_dict(country["config"])
	flag.texture = load(config.get("flag_icon", config["flag"]))
	flag.expand = true
	flag.set_anchors_and_margins_preset(Control.PRESET_CENTER)
	flag.margin_left = -48
	flag.margin_right = 48
	flag.margin_top = -104
	flag.margin_bottom = -40
	add_child(flag)
	label.text = U.t("Menuju %s...") % U.t(country["name"])
	label.add_font_override("font", U.font(30))
	_scene = country["scene"]
	Guard.begin(country["id"])
	Guard.step("layar muat")


func _process(_delta: float):
	_frames += 1
	if _frames < 4:
		return
	if _parts == null:
		_parts = Array(ResourceLoader.get_dependencies(_scene)) if Guard.staged else []
	if not _parts.empty():
		# One file per frame, so that the diary can name the one that fails.
		var path = str(_parts.pop_front())
		path = path.substr(path.find("res://")).split("::")[0]
		Guard.step("muat " + path.get_file())
		_kept.append(load(path))
		return
	set_process(false)
	Guard.step("buka adegan")
	get_tree().change_scene(_scene)
