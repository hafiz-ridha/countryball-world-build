class_name PhotoMode
extends Control
## Free camera, poses, filters and a picture without the interface.

const FILTERS = ["Asli", "Hangat", "Sejuk", "Klasik", "Hitam-putih"]
const POSES = [["greet", "Sapa"], ["dance", "Menari"], ["sleep", "Tidur"], ["happy", "Senang"], ["sad", "Sedih"], ["laugh", "Tertawa"], ["surprised", "Kaget"]]

var _world
var _bar
var _note
var _filter
var _filter_buttons: Array = []
var _view = []
var _take_in: int = 0


func _init(world):
	_world = world


func _ready():
	var rig = _world.camera_rig
	_view = [rig.yaw, rig.pitch, rig.distance]
	rig.set_photo_mode(true)
	_filter = ColorRect.new()
	_filter.set_anchors_preset(Control.PRESET_WIDE)
	_filter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_filter.visible = false
	var material = ShaderMaterial.new()
	material.shader = preload("res://scripts/ui/photo_filter.shader")
	_filter.material = material
	add_child(_filter)

	_bar = PanelContainer.new()
	_bar.set_anchors_and_margins_preset(Control.PRESET_CENTER_BOTTOM)
	_bar.margin_bottom = -16
	_bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(_bar)
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 8)
	_bar.add_child(column)
	_note = UiTheme.label("WASD: geser kamera   Spasi/Shift: naik/turun   Seret mouse: putar   Roda: zoom   G/C: miring", 14)
	if GameInput.using_gamepad:
		_note.text = GameInput.hint("{LS} geser kamera   {Jump} naik   {Roll} turun   {RS} putar   {LT}{RT} zoom   {L3}{R3} miring   {RB} warna   {Back} hadap kamera   {B} selesai")
	_note.align = Label.ALIGN_CENTER
	column.add_child(_note)
	var filters = HBoxContainer.new()
	filters.alignment = BoxContainer.ALIGN_CENTER
	column.add_child(filters)
	for i in FILTERS.size():
		var button = _button(FILTERS[i], Cb.new(self, "set_filter", [i]))
		button.toggle_mode = true
		_filter_buttons.append(button)
		filters.add_child(button)
	if not _world.life.quiet:
		filters.add_child(_button("Foto bersama", Cb.new(self, "gather")))
	if _landmark() != null:
		filters.add_child(_button("Latar landmark", Cb.new(self, "show_landmark")))
	var actions = HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGN_CENTER
	column.add_child(actions)
	# At a holy place there are no poses.
	if not _world.life.quiet:
		for pose in POSES:
			actions.add_child(_button(pose[1], Cb.new(self, "_fn_photo_mode0", [pose])))
	actions.add_child(_button("Hadap kamera", Cb.new(self, "_fn_photo_mode1", [])))
	actions.add_child(_button(U.t("Ambil foto") + "  " + (GameInput.sign_of("Y") if GameInput.using_gamepad else "[Enter]"), Cb.new(self, "take")))
	actions.add_child(_button("Selesai", Cb.new(self, "close")))
	set_filter(0)


## Residents nearby, and the second player, stand beside the player.
func gather():
	var player = _world.player
	var eye = _world.camera_rig.camera.global_translation
	player.face_towards(eye)
	var came = _world.npcs.gather_for_photo(player, eye)
	if _world.player2 != null and _world.pastimes2.kind == "" and not player.simplified:
		var across = player.global_translation.direction_to(eye).cross(Vector3.UP).normalized()
		_world.player2.teleport(player.global_translation - across * 1.4 + Vector3.UP * 0.2)
		_world.player2.face_towards(eye)
		came += 1
	_note.text = U.t("%d teman datang untuk foto bersama. Tunggu sebentar, lalu ambil fotonya!") % came if came > 0 else U.t("Belum ada warga di dekat sini.")


func _landmark():
	var uid = _world.landmarks.uid
	return _world.objects.objects[uid] if uid != 0 and _world.objects.objects.has(uid) else null


## Turns the camera so that the landmark stands behind the player.
func show_landmark():
	var there = _landmark().global_translation
	var here = _world.player.global_translation
	var rig = _world.camera_rig
	var gap = Vector2(there.x - here.x, there.z - here.z).length()
	rig.yaw = atan2(here.x - there.x, here.z - there.z)
	rig.pitch = deg2rad(4.0 if gap < 60.0 else -4.0)
	rig.distance = 5.5
	rig.snap_to_target()
	_world.player.face_towards(here * 2.0 - there)
	_note.text = "Latarnya landmark negara ini. Geser kamera kalau tertutup bangunan."


func set_filter(kind: int):
	(_filter.material).set_shader_param("kind", kind)
	_filter.visible = kind > 0
	for i in _filter_buttons.size():
		_filter_buttons[i].set_pressed_no_signal(i == kind)


func take():
	if not _bar.visible:
		return
	_bar.visible = false
	_take_in = 2


func _process(_delta: float):
	if _take_in > 0:
		_take_in -= 1
		if _take_in == 0:
			_keep_picture()


## The picture of the frame before this one, which had no bar.
func _keep_picture():
	var picture = get_viewport().get_texture().get_data()
	if picture != null:
		picture.flip_y()
	_bar.visible = true
	var file = "countryball-%s.png" % PlatformFiles.stamp()
	var where = PlatformFiles.save(file, picture.save_png_to_buffer(), "image/png") if picture != null else ""
	if where != "":
		AlbumScreen.remember(file, _world)
		_world.note_activity("photo")
	_note.text = where if where != "" else "Foto gagal disimpan"


func close():
	var rig = _world.camera_rig
	rig.set_photo_mode(false)
	rig.tilt = 0.0
	rig.yaw = _view[0]
	rig.pitch = _view[1]
	rig.distance = _view[2]
	_world.hud.close_overlay()


func _input(event):
	if event.is_echo():
		return
	if event.is_action_pressed("pause"):
		close()
	elif event.is_action_pressed("build_toggle") and GameInput.using_gamepad or event is InputEventKey and event.is_action_pressed("build_confirm"):
		take()
	elif event.is_action_pressed("build_grid") or event.is_action_pressed("build_color"):
		var rig = _world.camera_rig
		rig.tilt = clamp(rig.tilt + (5.0 if event.is_action_pressed("build_grid") else -5.0), -30.0, 30.0)
	elif event.is_action_pressed("photo_filter"):
		set_filter((U.find_custom(_filter_buttons, Cb.new(self, "_fn_photo_mode2", [])) + 1) % FILTERS.size())
	elif event.is_action_pressed("photo_face"):
		_fn_photo_mode1()
	elif event.is_action_pressed("interact") and GameInput.using_gamepad:
		close()
	else:
		for pose in POSES:
			if InputMap.has_action("emote_" + pose[0]) and event.is_action_pressed("emote_" + pose[0]) and not _world.life.quiet:
				_world.player.visual.play_emote(PlayerController.emote_after(_world.player.visual.emote, pose[0]))
		return
	get_viewport().set_input_as_handled()


## Buttons here take no focus, so that Space and Enter stay with the camera.
func _button(text: String, action):
	var button = UiTheme.button(text, action)
	button.focus_mode = Control.FOCUS_NONE
	return button


func _fn_photo_mode0(pose):
	_world.player.visual.play_emote(pose[0])


func _fn_photo_mode1():
	_world.player.face_towards(_world.camera_rig.camera.global_translation)


func _fn_photo_mode2(button):
	return button.pressed
