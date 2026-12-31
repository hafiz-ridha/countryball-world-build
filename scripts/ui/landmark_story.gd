class_name LandmarkStory
extends Control
## The history of the landmark for children: the camera flies round it while a
## card tells a little on each page. At the end one question; nobody can fail.

const FILE = "res://data/history/stories.json"

var page: int = 0
var buttons: Array = []

var _world
var _story
var _eye
var _middle = Vector3.ZERO
var _radius: float = 20.0
var _high: float = 10.0
var _from: float = 0.0
var _swing: float = 1.0
var _angle: float = 0.0
var _height: float = 0.0
var _time: float = 0.0
var _filter
var _when
var _count
var _text
var _row
var _answers = []
var _done = false


## Is there anything to tell in this country, now?
static func can_tell(world):
	return world.landmarks.is_placed() and JsonData.load_dict(FILE).has(world.config["id"])


static func read_so_far():
	var kept = SaveManager.load_settings().get("stories")
	return kept if typeof(kept) == TYPE_ARRAY else []


func _init(world):
	_world = world
	_story = JsonData.load_dict(FILE)[world.config["id"]]


## Texts are kept in both languages, [Indonesian, English].
static func said(both):
	return both[1] if Lang.now() == "en" else both[0]


func _ready():
	_find_view()
	_eye = Spatial.new()
	_world.add_child(_eye)
	_angle = _from
	_height = _high
	_place_eye()
	_world.camera_rig.look_out_of(_eye)
	_world.camera_rig.camera.near = 0.15
	_filter = ColorRect.new()
	_filter.set_anchors_preset(Control.PRESET_WIDE)
	_filter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var paint = ShaderMaterial.new()
	paint.shader = preload("res://scripts/ui/photo_filter.shader")
	paint.set_shader_param("kind", 3)
	_filter.material = paint
	add_child(_filter)
	var card = PanelContainer.new()
	card.set_anchors_and_margins_preset(Control.PRESET_CENTER_BOTTOM)
	card.margin_bottom = -18
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(card)
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 8)
	card.add_child(column)
	var top = HBoxContainer.new()
	column.add_child(top)
	_when = UiTheme.label("", 26, UiTheme.ACCENT)
	_when.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(_when)
	_count = UiTheme.label("", 16)
	top.add_child(_count)
	_text = UiTheme.label("", 23)
	_text.autowrap = true
	_text.rect_min_size = Vector2(860, 96)
	column.add_child(_text)
	_row = HBoxContainer.new()
	_row.alignment = BoxContainer.ALIGN_CENTER
	_row.add_constant_override("separation", 12)
	column.add_child(_row)
	for i in 3:
		_answers.append(i)
	_answers.shuffle()
	_show()


## Where the camera flies: all round what stands in town, and only in front of
## a mountain, which lies in the north.
func _find_view():
	var marks = _world.landmarks
	var at = JsonData.to_vec3(marks.record["position"])
	var box = AABB(at, Vector3.ZERO)
	if marks.is_fixed():
		for part in marks.definition["parts"]:
			if part["model"] == marks.definition["item"]["model"] or marks.definition["parts"].size() == 1:
				var turn = Transform(Basis(Vector3.UP, deg2rad(part["rotation"])), JsonData.to_vec3(part["position"]))
				box = box.merge(turn.xform(ModelLibrary.get_model(part["model"], Color.white).mesh.get_aabb()))
	elif _world.objects.objects.has(marks.uid):
		var object = _world.objects.objects[marks.uid]
		box = box.merge(object.global_transform.xform(object.model.mesh.get_aabb()))
	_middle = box.get_center()
	_radius = clamp(max(box.size.y * 1.15, max(box.size.x, box.size.z) * 1.05), 15.0, 70.0)
	_high = _middle.y + max(box.size.y * 0.25, 4.0)
	var player = _world.player.global_translation
	_from = atan2(player.x - _middle.x, player.z - _middle.z)
	if marks.definition["id"] in ["mount_fuji", "matterhorn", "table_mountain"]:
		# The first hill of the terrain is that mountain.
		var hill = _world.config["terrain"]["hills"][0]
		_middle = Vector3(hill["x"], hill["h"] * 0.3, hill["z"])
		_radius = 96.0
		_from = 0.0
		_swing = 0.16
		_high = 21.0
	elif marks.is_fixed():
		# From the side of the town; behind it the land ends.
		_from = atan2(-_middle.x, -_middle.z)
		_swing = 0.55
	if _radius < 90.0:
		# A little above the card.
		_middle.y -= box.size.y * 0.12


func _place_eye():
	var at = _middle + Vector3(sin(_angle), 0, cos(_angle)) * _radius
	at.y = max(_height, _world.terrain.height_at(at.x, at.z) + 2.5)
	_eye.look_at_from_position(at, _middle, Vector3.UP)


func _process(delta: float):
	_time += delta
	# Another side and another height for every page, and always a slow drift.
	var goal = _from + (page * 0.95 + sin(_time * 0.12) * 0.35) * _swing
	var high = _high + [0.0, 5.0, -2.0, 8.0, 3.0][page % 5]
	_angle = lerp(_angle, goal, 1.0 - exp(-1.3 * delta))
	_height = lerp(_height, max(high, 2.5), 1.0 - exp(-1.3 * delta))
	_place_eye()


func _show():
	for button in buttons:
		_row.remove_child(button)
		button.queue_free()
	buttons = []
	var pages = _story["pages"]
	var asks = page >= pages.size()
	_count.text = "%d / %d" % [page + 1, pages.size() + 1]
	if asks:
		_when.text = "Pertanyaan"
		_text.text = said(_story["question"])
		_filter.visible = false
		for i in _answers:
			_button(said(_story["answers"][i]), Cb.new(self, "_answer", [i]))
	else:
		_when.text = "%s  -  %s" % [U.t(_world.landmarks.definition["name"]), said(pages[page]["when"])]
		_text.text = said(pages[page]["text"])
		_filter.visible = pages[page]["old"]
		if page > 0:
			_button("Kembali", Cb.new(self, "turn", [-1]))
		_button("Lanjut", Cb.new(self, "turn", [1]))
	_button("Selesai", Cb.new(self, "close"))
	_join_buttons()
	buttons[-2].grab_focus()


## The focus goes round within the card.
func _join_buttons():
	for i in buttons.size():
		var before = buttons[i].get_path_to(buttons[posmod(i - 1, buttons.size())])
		var after = buttons[i].get_path_to(buttons[(i + 1) % buttons.size()])
		buttons[i].focus_neighbour_left = before
		buttons[i].focus_neighbour_right = after
		buttons[i].focus_neighbour_top = NodePath(".")
		buttons[i].focus_neighbour_bottom = NodePath(".")
		buttons[i].focus_previous = before
		buttons[i].focus_next = after


func _button(text: String, action):
	var button = UiTheme.button(text, action)
	button.add_font_override("font", U.font(20))
	button.rect_min_size = Vector2(170, 52)
	_row.add_child(button)
	buttons.append(button)


func turn(way: int):
	page = U.clampi(page + way, 0, _story["pages"].size())
	_show()


func _answer(i: int):
	if _done:
		return
	if i != 0:
		_when.text = "Hampir! Coba jawaban lain."
		return
	_done = true
	var read = read_so_far().duplicate()
	if not _world.config["id"] in read:
		read.append(_world.config["id"])
		SaveManager.set_setting("stories", read)
	_when.text = "Betul! Hebat sekali."
	_text.text = said(_story["answers"][0]) + "\n" + U.t("Kisah landmark yang sudah kamu baca: %d dari 25") % read.size()
	if not _world.life.quiet:
		_world.life.sounds.play_at("ding", _world.player.global_translation, 0.5)
	_world.note_activity("history")
	for button in buttons.duplicate():
		if button != buttons[-1]:
			_row.remove_child(button)
			button.queue_free()
	buttons = [buttons[-1]]
	_join_buttons()
	buttons[0].grab_focus()


func close():
	if is_queued_for_deletion():
		return
	_world.hud.close_overlay()


func _exit_tree():
	if is_instance_valid(_world) and is_instance_valid(_world.camera_rig):
		_world.camera_rig.look_out_of(null)
	if is_instance_valid(_eye):
		_eye.queue_free()


func _input(event):
	if event.is_echo() or is_queued_for_deletion():
		return
	if event.is_action_pressed("pause") or event.is_action_pressed("build_cancel"):
		get_viewport().set_input_as_handled()
		close()
	elif event.is_action_pressed("menu_prev") and not _done:
		get_viewport().set_input_as_handled()
		turn(-1)
	elif event.is_action_pressed("menu_next") and not _done:
		get_viewport().set_input_as_handled()
		turn(1)
