class_name Globe
extends Spatial
## First screen of the game: turn the Earth, choose a country and a slot, and
## enter its world. Only pictures of the countries are loaded here.

const RADIUS = 2.0
const NEAR = 4.1
const FAR = 8.6
const PIN_SCALE = 0.1
const REGIONS = ["Asia", "Afrika", "Eropa", "Amerika", "Oseania"]
const CHIP_COLUMNS = 4
const CLICK_SLACK = 6.0
## Seconds that the Earth stands still in front of a chosen country before it
## turns on behind the main menu.
const LINGER = 7.0
## A stick that hangs a little must not hold up the way to a country.
const DRIFT = 0.35

## The main menu opens the game; coming back from a world leads to the globe.

var chosen = {}
var slot: int = 1
var zoom: float = 6.4

var _longitude: float = 100.0
var _latitude: float = 8.0
var _turning = false
var _linger: float = 0.0
var _drag: float = 0.0
var _dragging = false
var _spin = Vector2.ZERO
var _idle: float = 0.0

var _camera
var _earth
var _material
var _marks
var _edges
var _pins = {}

var _root
var _title
var _chips = {}
var _tabs = {}
var _chip_grid
var _region = ""
var _order = []
var _slots: Array = []
var _flag
var _name
var _about
var _world_picture
var _landmark_picture
var _landmark
var _slot_note
var _enter
var _remove
var _new
## The question what a new world begins with.
var _box
var _to_delete = false
var _note
var _confirm
var _confirm_text
var _confirm_yes
var _confirm_no
var _pending: Array = []
var _worlds
## The cover picture, only when the game has just been opened.
var _cover


func _ready():
	get_tree().set_auto_accept_quit(true)
	Soundscape.set_master(CountryWorld.saved_volume())
	_build_sky()
	_build_earth()
	_build_interface()
	choose(Countries.current(), false)
	_title = TitleMenu.new(self)
	_root.get_parent().add_child(_title)
	var opened = not St.globe__title_seen
	show_title(opened)
	if opened and Guard.stopped_at == "":
		_cover = StartScreen.new()
		_root.get_parent().add_child(_cover)
		_cover.connect("started", self, "_on_started")
	if Guard.stopped_at != "":
		_show_report()
	if St.visit_note != "":
		show_title(false)
		_say(St.visit_note)
		St.visit_note = ""


## What the last run wrote before it closed by itself; any press puts it away.
func _show_report():
	add_child(ReportNote.new())


## Selects a country and turns the Earth towards it.
func choose(country: Dictionary, turn = true):
	chosen = country
	slot = SaveManager.last_slot(country["id"])
	_linger = LINGER
	if turn:
		_turning = true
	else:
		_longitude = country["longitude"]
		_latitude = country["latitude"]
	_spin = Vector2.ZERO
	var place = U.find_custom(Countries.all(), Cb.new(self, "_fn_globe0", [country]))
	_material.set_shader_param("chosen", float(place + 1))
	for id in _pins:
		if id == country["id"]:
			(_pins[id]).play_emote("happy")
	_show_region(country.get("region", "Asia"))
	_refresh()
	if _title != null and _title.visible:
		_title.show_country()


## The next country in this direction: continent by continent, west to east.
func step(by: int):
	var order = _ordered()
	choose(order[posmod(U.find_custom(order, Cb.new(self, "_fn_globe0", [chosen])) + by, order.size())])


## The first country of the next continent.
func step_region(by: int):
	var region = REGIONS[posmod(REGIONS.find(chosen.get("region", "Asia")) + by, REGIONS.size())]
	for country in _ordered():
		if country.get("region", "Asia") == region:
			choose(country)
			return


func _ordered():
	if _order.empty():
		_order = Countries.all().duplicate()
		_order.sort_custom(load("res://scripts/globe/globe.gd"), "_is_before")
	return _order


static func _is_before(a, b):
	var x = REGIONS.find(a.get("region", "Asia"))
	var y = REGIONS.find(b.get("region", "Asia"))
	return x < y if x != y else a["longitude"] < b["longitude"]


## The D-pad chooses without any focus to look for: sideways the country, up
## and down its worlds.
func _steer(delta: float):
	for entry in [["menu_prev", -1], ["menu_next", 1]]:
		if GameInput.repeats(entry[0], delta):
			step_region(entry[1])
	for entry in [["ui_left", -1], ["ui_right", 1]]:
		if GameInput.repeats(entry[0], delta) and (not _title.visible or _title.is_on_country()):
			step(entry[1])
	if _title.visible:
		return
	for entry in [["ui_up", -1], ["ui_down", 1]]:
		if GameInput.repeats(entry[0], delta):
			_use_slot(posmod(slot - 1 + entry[1], SaveManager.SLOT_COUNT) + 1)


func _on_started():
	_cover = null
	_title.open()


func _is_busy():
	return _cover != null or _worlds != null or _box != null or _title._screen != null or _confirm.visible


func show_title(on: bool):
	St.globe__title_seen = true
	_title.visible = on
	_root.visible = not on
	if on:
		_title.open()
	else:
		choose(chosen)
		_let_go()
		GameInput.hold_off(["ui_left", "ui_right", "ui_up", "ui_down"])


## The way in from the card. A first visit starts at once with the whole town;
## another empty place asks what the new world should begin with.
func go_in():
	if SaveManager.summary(chosen["id"], slot)["state"] == "empty" and _has_worlds():
		_ask_layout()
	else:
		enter()


func _has_worlds():
	for n in range(1, SaveManager.SLOT_COUNT + 1):
		if SaveManager.summary(chosen["id"], n)["state"] != "empty":
			return true
	return false


## The first empty place of this country, ready to be filled.
func new_world():
	if _is_busy():
		return
	var free = slot if SaveManager.summary(chosen["id"], slot)["state"] == "empty" else SaveManager.first_empty(chosen["id"])
	if free == 0:
		_say("Semua slot terisi. Pilih satu dunia, lalu tekan Hapus.")
		return
	_use_slot(free)
	_ask_layout()


func _ask_layout():
	_box = ChoiceBox.new(U.t("Dunia baru di slot %d. Mau mulai dari mana?") % slot, WorldManager.layouts_and_no())
	_box.connect("picked", self, "_on_layout")
	_root.get_parent().add_child(_box)


func _on_layout(layout: String):
	_box = null
	_let_go()
	GameInput.hold_off(["ui_left", "ui_right", "ui_up", "ui_down"])
	if layout != "":
		St.new_world_layout = layout
		enter()


func enter():
	SaveManager.set_last_slot(chosen["id"], slot)
	Countries.travel(chosen["id"], get_tree())


## Country at a point of the screen, or an empty dictionary.
func country_at(point: Vector2):
	# Seen from the side, pins stand close together: take the nearest.
	var pin = ""
	var reach = 18.0
	for id in _pins:
		var ball = (_pins[id]).get_parent()
		var away = min(_camera.unproject_position(ball.global_translation).distance_to(point), _camera.unproject_position(ball.global_translation + Vector3.UP * PIN_SCALE * 0.6).distance_to(point) + 2.0)
		if ball.visible and away < reach:
			reach = away
			pin = id
	var from = _camera.project_ray_origin(point)
	var hits = Geometry.segment_intersects_sphere(from, from + _camera.project_ray_normal(point) * 40.0, Vector3.ZERO, RADIUS)
	if hits.empty():
		return _country(pin)
	var at = (_earth.global_transform.affine_inverse().xform(hits[0])).normalized()
	var x = int((atan2(at.x, at.z) / TAU + 0.5) * _marks.get_width())
	var y = int((0.5 - asin(clamp(at.y, -1.0, 1.0)) / PI) * _marks.get_height())
	# On the land of a country it is that country, a pin close by or not.
	var exact = U.roundi(_marks.get_pixel(posmod(x, _marks.get_width()), U.clampi(y, 0, _marks.get_height() - 1)).r8 / 9.0)
	if exact > 0 and reach > 10.0 and _edges.get_pixel(posmod(x, _marks.get_width()), U.clampi(y, 0, _marks.get_height() - 1)).r > 0.6:
		return Countries.all()[exact - 1]
	if pin != "":
		return _country(pin)
	# Small islands are hard to hit exactly.
	var best = {}
	var nearest = INF
	for dx in range(-CLICK_SLACK, CLICK_SLACK + 1):
		for dy in range(-CLICK_SLACK, CLICK_SLACK + 1):
			var mark = _marks.get_pixel(posmod(x + dx, _marks.get_width()), U.clampi(y + dy, 0, _marks.get_height() - 1))
			var away = Vector2(dx, dy).length()
			var place = U.roundi(mark.r8 / 9.0)
			if place > 0 and away < nearest and _edges.get_pixel(posmod(x + dx, _marks.get_width()), U.clampi(y + dy, 0, _marks.get_height() - 1)).r > 0.4:
				nearest = away
				best = Countries.all()[place - 1]
	return best


static func on_sphere(longitude: float, latitude: float):
	var a = deg2rad(longitude)
	var b = deg2rad(latitude)
	return Vector3(cos(b) * sin(a), sin(b), cos(b) * cos(a))


func _process(delta: float):
	if not _is_busy() and (not _title.visible or _title.is_home()):
		_steer(delta)
	var look = GameInput.look_vector()
	if _title.visible:
		look = Vector2.ZERO
		if not _turning:
			_linger -= delta
			if _linger <= 0.0:
				_turn(Vector2(5.0 * delta, 0.0))
	if look != Vector2.ZERO and (not _turning or look.length() > DRIFT):
		_turn(look * delta * 60.0 * (zoom / FAR))
	if not _title.visible:
		_zoom(1.0 + (Input.get_action_strength("zoom_out") - Input.get_action_strength("zoom_in")) * delta * 1.2)
	# On a long way the camera steps back a little, and comes in on arrival.
	var back = 0.0
	if _turning:
		var weight = 1.0 - exp(-4.5 * delta)
		back = min(way_left() / 90.0, 1.0) * 1.3
		_longitude = rad2deg(lerp_angle(deg2rad(_longitude), deg2rad(chosen["longitude"]), weight))
		_latitude = lerp(_latitude, chosen["latitude"], weight)
		_turning = way_left() > 0.05
	elif not _dragging and _spin.length() > 0.2:
		_turn(_spin * delta)
		_spin *= exp(-2.5 * delta)
	_earth.transform.basis = Basis(Vector3.RIGHT, deg2rad(_latitude)) * Basis(Vector3.UP, -deg2rad(_longitude))
	# The card covers the right of the screen, so the Earth moves to the left.
	var view = get_viewport().get_visible_rect().size
	var shift = clamp(440.0 / view.x, 0.0, 0.5)
	_camera.translation.z = lerp(_camera.translation.z, zoom + back, 1.0 - exp(-10.0 * delta))
	_camera.h_offset = tan(deg2rad(_camera.fov * 0.5)) * _camera.translation.z * view.x / view.y * shift
	_camera.v_offset = lerp(_camera.v_offset, 0.0 if _title.visible else -0.3, 1.0 - exp(-4.0 * delta))
	for id in _pins:
		var country = _country(id)
		var ball = (_pins[id]).get_parent()
		var at = _earth.transform.basis.xform(on_sphere(country["longitude"], country["latitude"]))
		ball.translation = at * RADIUS * 1.005
		ball.visible = at.z > 0.12
		ball.scale = Vector3.ONE * PIN_SCALE * (2.0 if id == chosen["id"] else 1.0)
		(_pins[id]).animate(delta, 0.0, false, true)
	_idle += delta
	if _idle > 5.0:
		_idle = 0.0
		(_pins[chosen["id"]]).play_emote("greet")


## Degrees between the middle of the picture and the chosen country.
func way_left():
	return abs(wrapf(_longitude - float(chosen["longitude"]), -180.0, 180.0)) + abs(_latitude - float(chosen["latitude"]))


func _turn(degrees: Vector2):
	_turning = false
	_longitude = wrapf(_longitude + degrees.x, -180.0, 180.0)
	_latitude = clamp(_latitude - degrees.y, -80.0, 80.0)


func _zoom(factor: float):
	zoom = clamp(zoom * factor, NEAR, FAR)


func _unhandled_input(event):
	if _worlds != null or _box != null or _title._screen != null or _confirm.visible or _title.visible:
		return
	if event is InputEventMouseButton:
		var button = event
		match button.button_index:
			BUTTON_WHEEL_UP:
				_zoom(0.92)
			BUTTON_WHEEL_DOWN:
				_zoom(1.08)
			BUTTON_LEFT:
				if button.pressed:
					_dragging = true
					_drag = 0.0
					_spin = Vector2.ZERO
				elif _dragging:
					_dragging = false
					if _drag < 6.0:
						var country = country_at(button.position)
						if not country.empty():
							choose(country)
	elif event is InputEventMouseMotion and _dragging:
		var motion = event
		_drag += motion.relative.length()
		var degrees = -motion.relative * 0.14 * (zoom / FAR)
		_turn(degrees)
		_spin = degrees * 14.0


func _input(event):
	if _worlds != null or _box != null or _title._screen != null:
		return
	if _confirm.visible and (event.is_action_pressed("pause") or event.is_action_pressed("build_cancel")):
		_close_confirm()
		get_viewport().set_input_as_handled()
	elif not _title.visible and (event.is_action_pressed("pause") or event.is_action_pressed("build_cancel")):
		show_title(true)
		get_viewport().set_input_as_handled()
	elif not _title.visible and not _confirm.visible:
		if event.is_action_pressed("ui_accept"):
			get_viewport().set_input_as_handled()
			go_in()
		elif event.is_action_pressed("menu_delete"):
			get_viewport().set_input_as_handled()
			_ask_delete()
		elif event.is_action_pressed("menu_more"):
			get_viewport().set_input_as_handled()
			_manage()


func _notification(what: int):
	if what == NOTIFICATION_WM_FOCUS_OUT:
		_dragging = false


func _country(id: String):
	for country in Countries.all():
		if country["id"] == id:
			return country
	return {}


# --- Scene -------------------------------------------------------------------

func _build_sky():
	_camera = Camera.new()
	_camera.fov = 45.0
	_camera.translation.z = zoom + 3.0
	var environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color("17314f")
	environment.ambient_light_sky_contribution = 0.0
	environment.ambient_light_color = Color("cfe0f2")
	environment.ambient_light_energy = 0.75
	_camera.environment = environment
	add_child(_camera)
	var sun = DirectionalLight.new()
	sun.rotation_degrees = Vector3(-28, -32, 0)
	sun.light_energy = 0.42
	add_child(sun)
	var star = QuadMesh.new()
	star.size = Vector2(0.14, 0.14)
	var glow = SpatialMaterial.new()
	glow.flags_unshaded = true
	glow.vertex_color_use_as_albedo = true
	star.material = glow
	var rng = RandomNumberGenerator.new()
	rng.seed = 8
	var places = []
	var tints = []
	for i in 160:
		var size = rng.randf_range(0.4, 1.4)
		places.append(Transform(Basis(Vector3.BACK, PI * 0.25).scaled(Vector3.ONE * size), Vector3(rng.randf_range(-34, 46), rng.randf_range(-17, 17), -22)))
		tints.append(Color("fff4d8").linear_interpolate(Color("5f86ad"), rng.randf()))
	var node = MeshInstance.new()
	node.mesh = U.merged(star, places, tints)
	add_child(node)


func _build_earth():
	var COLUMNS: int = 72
	var ROWS: int = 36
	var tool_now = SurfaceTool.new()
	tool_now.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in ROWS + 1:
		for column in COLUMNS + 1:
			var at = on_sphere(-180.0 + 360.0 * column / COLUMNS, 90.0 - 180.0 * row / ROWS)
			tool_now.add_uv(Vector2(float(column) / COLUMNS, float(row) / ROWS))
			tool_now.add_normal(at)
			tool_now.add_vertex(at * RADIUS)
	for row in ROWS:
		for column in COLUMNS:
			var a = row * (COLUMNS + 1) + column
			var b = a + COLUMNS + 1
			for index in [a, a + 1, b, a + 1, b + 1, b]:
				index = int(index)
				tool_now.add_index(index)
	_material = ShaderMaterial.new()
	_material.shader = preload("res://scripts/globe/globe.shader")
	_material.set_shader_param("map", preload("res://assets/globe/earth.webp"))
	var marks = preload("res://assets/globe/country_ids.png")
	var edges = preload("res://assets/globe/country_edges.png")
	_material.set_shader_param("ids", marks)
	_material.set_shader_param("edges", edges)
	_marks = marks.get_data()
	_edges = edges.get_data()
	for image in [_marks, _edges]:
		if image.is_compressed():
			image.decompress()
		image.lock()
	_earth = MeshInstance.new()
	_earth.mesh = tool_now.commit()
	_earth.material_override = _material
	add_child(_earth)
	for country in Countries.all():
		var holder = Spatial.new()
		var ball = CountryballVisual.new()
		var config = JsonData.load_dict(country["config"])
		ball.set_flag(load(config["flag"]))
		ball.upright = not config.get("rolls", true)
		ball.rotation.y = PI
		holder.add_child(ball)
		add_child(holder)
		_pins[country["id"]] = ball


# --- Interface ---------------------------------------------------------------

func _build_interface():
	var layer = CanvasLayer.new()
	add_child(layer)
	_root = Control.new()
	_root.theme = UiTheme.create()
	_root.set_anchors_preset(Control.PRESET_WIDE)
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_root)

	var head = VBoxContainer.new()
	head.rect_position = Vector2(30, 22)
	head.mouse_filter = Control.MOUSE_FILTER_IGNORE
	head.add_child(UiTheme.logo(Vector2(250, 90)))
	_root.add_child(head)

	_build_card()
	_build_bottom()
	_build_confirm()


func _build_card():
	var card = PanelContainer.new()
	card.set_anchors_and_margins_preset(Control.PRESET_CENTER_RIGHT)
	card.margin_right = -24
	card.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	card.grow_vertical = Control.GROW_DIRECTION_BOTH
	_root.add_child(card)
	var column = VBoxContainer.new()
	column.rect_min_size.x = 384
	column.add_constant_override("separation", 9)
	card.add_child(column)

	var title = HBoxContainer.new()
	title.add_constant_override("separation", 12)
	var frame = PanelContainer.new()
	frame.add_stylebox_override("panel", UiTheme.box(Color("c9b596"), 3, 2))
	frame.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_flag = _picture(Vector2(60, 40))
	frame.add_child(_flag)
	title.add_child(frame)
	_name = UiTheme.label("", 30)
	title.add_child(_name)
	column.add_child(title)

	_world_picture = _picture(Vector2(384, 178))
	column.add_child(_world_picture)
	_about = _text(384, 15)
	column.add_child(_about)

	var landmark = HBoxContainer.new()
	landmark.add_constant_override("separation", 12)
	_landmark_picture = _picture(Vector2(168, 104))
	landmark.add_child(_landmark_picture)
	_landmark = _text(200, 14)
	_landmark.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	landmark.add_child(_landmark)
	column.add_child(landmark)

	var slots = HBoxContainer.new()
	column.add_child(slots)
	for i in SaveManager.SLOT_COUNT:
		var button = UiTheme.button("%d" % (i + 1), Cb.new(self, "_use_slot", [i + 1]), true)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.focus_mode = Control.FOCUS_NONE
		_slots.append(button)
		slots.add_child(button)
	_slot_note = _text(384, 14)
	column.add_child(_slot_note)
	_enter = UiTheme.button("", Cb.new(self, "go_in"))
	_enter.add_font_override("font", U.font(22))
	for state in ["normal", "hover"]:
		_enter.add_stylebox_override(state, UiTheme.box(UiTheme.ACCENT if state == "normal" else UiTheme.ACCENT.lightened(0.15), 14, 11))
	for state in ["font_color", "font_color_hover", "font_color_focus"]:
		_enter.add_color_override(state, UiTheme.CREAM)
	_enter.focus_mode = Control.FOCUS_NONE
	column.add_child(_enter)
	var deeds = HBoxContainer.new()
	column.add_child(deeds)
	_new = UiTheme.button("Dunia baru", Cb.new(self, "new_world"))
	_remove = UiTheme.button("Hapus", Cb.new(self, "_ask_delete"))
	for button in [_new, _remove]:
		button.focus_mode = Control.FOCUS_NONE
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		deeds.add_child(button)


func _build_bottom():
	var column = VBoxContainer.new()
	column.set_anchors_and_margins_preset(Control.PRESET_BOTTOM_LEFT)
	column.margin_left = 30
	column.margin_bottom = -20
	column.grow_vertical = Control.GROW_DIRECTION_BEGIN
	column.add_constant_override("separation", 10)
	column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(column)
	var regions = HBoxContainer.new()
	column.add_child(regions)
	for region in REGIONS:
		var tab = UiTheme.button(region, Cb.new(self, "_show_region", [region]), true)
		tab.add_font_override("font", U.font(17))
		tab.focus_mode = Control.FOCUS_NONE
		_tabs[region] = tab
		regions.add_child(tab)
	_chip_grid = GridContainer.new()
	_chip_grid.columns = CHIP_COLUMNS
	column.add_child(_chip_grid)
	for country in Countries.all():
		var config = JsonData.load_dict(country["config"])
		var chip = UiTheme.button(country["name"], Cb.new(self, "_fn_globe1", [country]), true)
		chip.icon = UiTheme.small_flag(config)
		chip.add_font_override("font", U.font(15))
		chip.clip_text = true
		chip.align = Button.ALIGN_LEFT
		chip.rect_min_size = Vector2(186, 38)
		chip.focus_mode = Control.FOCUS_NONE
		_chips[country["id"]] = chip
		_chip_grid.add_child(chip)
	var tools = HBoxContainer.new()
	column.add_child(tools)
	tools.add_child(UiTheme.button("Menu utama", Cb.new(self, "show_title", [true])))
	tools.add_child(UiTheme.button("Kelola dunia", Cb.new(self, "_manage")))
	tools.add_child(UiTheme.button("Simpan cadangan", Cb.new(self, "_export")))
	tools.add_child(UiTheme.button("Pulihkan cadangan", Cb.new(self, "_import")))
	for button in tools.get_children():
		button.focus_mode = Control.FOCUS_NONE
	_note = UiTheme.label("", 14, Color("b9d2ea"))
	_outline(_note)
	column.add_child(_note)
	_say("")
	GameInput.connect("device_changed", self, "_on_device_changed")


## The countries of one part of the Earth.
func _show_region(region: String):
	_region = region
	for name in _tabs:
		_tabs[name].set_pressed_no_signal(name == region)
	for country in Countries.all():
		_chips[country["id"]].visible = country.get("region", "Asia") == region


func _build_confirm():
	var shade = ColorRect.new()
	shade.color = Color(0.05, 0.1, 0.16, 0.65)
	shade.set_anchors_preset(Control.PRESET_WIDE)
	shade.visible = false
	_confirm = shade
	_root.add_child(shade)
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_WIDE)
	shade.add_child(center)
	var panel = PanelContainer.new()
	center.add_child(panel)
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 14)
	panel.add_child(column)
	_confirm_text = _text(460, 17)
	column.add_child(_confirm_text)
	var row = HBoxContainer.new()
	row.alignment = BoxContainer.ALIGN_END
	column.add_child(row)
	row.add_child(UiTheme.button("Batal", Cb.new(self, "_close_confirm")))
	_confirm_no = row.get_child(0)
	_confirm_yes = UiTheme.button("Ya, pulihkan", Cb.new(self, "_restore"))
	row.add_child(_confirm_yes)


func _refresh():
	var config = JsonData.load_dict(chosen["config"])
	var landmark = JsonData.load_dict(config["landmark"])
	_flag.texture = load(config.get("flag_icon", config["flag"]))
	_name.text = chosen["name"]
	_about.text = chosen["about"]
	_world_picture.texture = load(chosen["preview"])
	_landmark_picture.texture = load(chosen["landmark_preview"])
	_enter.text = U.t("Masuki %s") % U.t(chosen["name"])
	for id in _chips:
		(_chips[id]).set_pressed_no_signal(id == chosen["id"])
	for i in _slots.size():
		_slots[i].set_pressed_no_signal(i + 1 == slot)
		_slots[i].icon = preload("res://assets/icons/menu/plus.svg") if SaveManager.summary(chosen["id"], i + 1)["state"] == "empty" else preload("res://assets/icons/menu/world.svg")
	var saved = SaveManager.summary(chosen["id"], slot)
	_remove.disabled = saved["state"] == "empty"
	_landmark.text = "%s\n%s\n%s" % [landmark["title"], landmark["place"], landmark["about"]]
	match saved["state"]:
		"empty":
			_slot_note.text = "Slot kosong. Dunia baru akan dimulai."
			if _has_worlds():
				_enter.text = U.t("Dunia baru di slot %d") % slot
		"unreadable":
			_slot_note.text = "Slot ini tidak terbaca oleh versi ini. Isinya tidak akan ditimpa."
		_:
			_slot_note.text = U.t("%s: %s, %d objek, %s") % [U.t(saved["name"]), saved["saved_at"], saved["objects"],
					"landmark berdiri" if saved["landmark"] or landmark.get("fixed", false) else "landmark belum ditempatkan"]


func _use_slot(n: int):
	slot = n
	SaveManager.set_last_slot(chosen["id"], n)
	_refresh()


func _manage():
	_worlds = WorldManager.new(chosen, slot)
	_worlds.connect("closed", self, "_close_manager")
	_worlds.connect("chosen", self, "_on_world_chosen")
	_worlds.connect("country_changed", self, "choose")
	_root.get_parent().add_child(_worlds)


func _close_manager():
	_worlds.queue_free()
	_worlds = null
	_refresh()
	_let_go()


func _on_world_chosen(new_slot: int):
	slot = new_slot
	enter()


func _export():
	var where = PlatformFiles.save("countryball-world-%s.json" % PlatformFiles.stamp(), SaveManager.export_backup().to_utf8(), "application/json")
	_say(where if where != "" else "Cadangan gagal disimpan")


func _import():
	if not PlatformFiles.pick_text(Cb.new(self, "offer_backup")):
		_say("Belum ada cadangan di " + ProjectSettings.globalize_path(St.platform_files_folder))


## Shows what a backup holds; nothing is written before the player agrees.
func offer_backup(text: String):
	var backup = SaveManager.read_backup(text)
	if backup.has("error"):
		_say(backup["error"])
		return
	_pending = backup["worlds"]
	var lines = []
	for entry in _pending:
		var here = SaveManager.summary(entry[0], entry[1])
		lines.append(U.t("- %s, slot %d: %s%s") % [U.t(_country(entry[0])["name"]), entry[1], SaveManager.when(entry[2]),
				"" if here["state"] == "empty" else "  (menggantikan isi slot itu)"])
	if int(backup["refused"]) > 0:
		lines.append(U.t("%d dunia di berkas itu tidak terbaca dan dilewati.") % backup["refused"])
	_confirm_text.text = "Pulihkan dunia ini dari cadangan?\n\n" + "\n".join(lines)
	_confirm_yes.text = "Ya, pulihkan"
	_confirm.visible = true
	_confirm_yes.grab_focus()


## Deleting asks first, and "no" is the button in hand.
func _ask_delete():
	var saved = SaveManager.summary(chosen["id"], slot)
	if saved["state"] == "empty":
		_say("Slot ini kosong, tidak ada yang dihapus.")
		return
	_to_delete = true
	var name_now = saved["name"] if saved["state"] != "unreadable" else U.t("Slot %d") % slot
	_confirm_text.text = U.t("Hapus dunia \"%s\" di %s?\n\nDunia yang terakhir dihapus masih bisa dikembalikan lewat Kelola dunia.") % [name_now, U.t(chosen["name"])]
	_confirm_yes.text = "Ya, hapus"
	_confirm.visible = true
	_confirm_no.grab_focus()


func _restore():
	if _to_delete:
		_say("Dunia dihapus." if SaveManager.delete_world(chosen["id"], slot) else "Gagal menghapus")
		_close_confirm()
		_refresh()
		return
	var count = SaveManager.restore_backup(_pending)
	_say(U.t("%d dari %d dunia dipulihkan") % [count, _pending.size()])
	_close_confirm()
	_refresh()


func _close_confirm():
	_pending = []
	_to_delete = false
	_confirm.visible = false
	_let_go()
	GameInput.hold_off(["ui_left", "ui_right", "ui_up", "ui_down"])


## Nothing keeps the focus here, so that the D-pad always means the globe.
func _let_go():
	var owner_now = _root.get_focus_owner()
	if owner_now != null:
		owner_now.release_focus()


func _on_device_changed(_gamepad: bool):
	_say("")


func _say(text: String):
	if text == "":
		text = GameInput.hint("{Left}{Right} negara   {LB}{RB} benua   {Up}{Down} dunia   {A} masuk   {X} hapus   {Y} kelola   {B} menu   {RS} putar") if GameInput.using_gamepad \
				else "Panah kiri/kanan: negara   Panah atas/bawah: dunia   Enter: masuk   Del: hapus   M: kelola   Seret: putar globe"
	_note.text = text


## Keeps text readable where the Earth is behind it.
func _outline(label):
	label.add_font_override("font", U.font(14, 2))
	label.add_color_override("font_outline_modulate", Color("17314f"))


func _picture(size: Vector2):
	var picture = TextureRect.new()
	picture.expand = true
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	picture.rect_min_size = size
	return picture


func _text(width: float, size: int):
	var label = UiTheme.label("", size)
	label.autowrap = true
	label.rect_min_size.x = width
	return label


func _fn_globe0(other, country):
	return other["id"] == country["id"]


func _fn_globe1(country):
	choose(country)
