class_name RoomVisit
extends Reference
## Inside a school, a hospital, a museum: one walks about, goes to the things
## that glow and hears what they are for. Nobody can do it wrong.

const FILE = "res://data/living/rooms.json"
const DEPTH = -200.0
## Half the floor one can walk on.
const HALF = Vector2(6.5, 4.0)
const SPEED = 4.2
const NEAR = 1.35

var world
var hall
var info
var id = ""

## One per player: [pastimes, place, near, card].
var people: Array = []
var seen = {}

var _shows: Array = []
var _host
var _host_at = Vector3(3.3, 0, 1.9)
var _eye
var _shade
var _rain
var _time: float = 0.0
var _layer
var _cards: Array = []


## Can one go into this building, and is there something to learn?
static func rooms():
	if St.rooms.empty():
		St.rooms = JsonData.load_dict(FILE)
	return St.rooms


static func known():
	var kept = SaveManager.load_settings().get("rooms")
	return kept if typeof(kept) == TYPE_ARRAY else []


func open(new_world, object, new_id: String):
	world = new_world
	id = new_id
	info = rooms()[id]
	hall = Spatial.new()
	world.add_child(hall)
	hall.global_translation = Vector3(object.global_translation.x, DEPTH, object.global_translation.z)
	_part("room_" + id, hall)
	# Dark all round, so that the sky does not look in past the walls.
	var kit = MeshKit.new()
	for wall in [[Vector3(-40, -9, 14), Vector3(-40, -9, -16), Vector3(-40, 22, -16), Vector3(-40, 22, 14)], [Vector3(40, -9, 14), Vector3(40, -9, -16), Vector3(40, 22, -16), Vector3(40, 22, 14)],
			[Vector3(-40, -9, -16), Vector3(40, -9, -16), Vector3(40, 22, -16), Vector3(-40, 22, -16)], [Vector3(-40, -9, 14), Vector3(40, -9, 14), Vector3(40, -9, -16), Vector3(-40, -9, -16)],
			[Vector3(-40, 22, 14), Vector3(40, 22, 14), Vector3(40, 22, -16), Vector3(-40, 22, -16)]]:
		var middle = (wall[0] + wall[2]) * 0.5
		kit.face(wall, middle + (middle - Vector3(0, 6, 0)), Color("3b3a4a"))
	var dark = MeshInstance.new()
	dark.mesh = kit.commit()
	_paint(dark)
	hall.add_child(dark)
	for show in info["shows"]:
		_add_show(show)
	if info.has("desk"):
		# The Academy desk; its ring is blue and it is not one of the six.
		_add_show({"model": "show_desk", "name": "Meja Belajar", "text": "", "sound": "pop", "radius": 0.95, "at": info["desk"], "learn": true})
	if id == "school":
		var art = PaintGame.picture_of(PaintGame.kept())
		if art != null:
			var sheet = Sprite3D.new()
			sheet.texture = art
			sheet.pixel_size = 1.5 / art.get_width()
			sheet.translation = Vector3(0, 3.3, -4.2)
			sheet.shaded = false
			hall.add_child(sheet)
	var lamp = OmniLight.new()
	lamp.translation = Vector3(0, 5.4, 2.0)
	lamp.omni_range = 18.0
	lamp.light_energy = 0.55
	lamp.light_color = Color("fff3dc")
	hall.add_child(lamp)
	_host = CountryballVisual.new()
	hall.add_child(_host)
	_host.set_flag(load(world.config["flag"]))
	_host.upright = not world.player.can_roll
	_host.set_accessories([{"type": info["hat"][0], "color": info["hat"][1]}, {"type": info["more"][0], "color": info["more"][1]}])
	_host.translation = _host_at
	_eye = Spatial.new()
	_eye.translation = Vector3(0, 5.3, 9.2)
	_eye.rotation.x = -0.42
	hall.add_child(_eye)
	world.camera_rig.look_out_of(_eye)
	_rain = world.daylight.parts.get("hujan")
	if _rain != null and _rain.visible:
		_rain.visible = false
	else:
		_rain = null
	_shade = CanvasLayer.new()
	_shade.layer = 3
	var cover = ColorRect.new()
	cover.color = Color(0.06, 0.05, 0.04)
	cover.set_anchors_preset(Control.PRESET_WIDE)
	cover.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_shade.add_child(cover)
	world.add_child(_shade)
	_layer = CanvasLayer.new()
	_layer.layer = 2
	world.add_child(_layer)


func _paint(node):
	var paint = ShaderMaterial.new()
	paint.shader = preload("res://scripts/architecture/indoors.shader")
	node.material_override = paint
	node.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF


func _part(model: String, parent, tint = Color.white):
	var node = MeshInstance.new()
	node.mesh = ModelLibrary.get_model(model, tint).mesh
	_paint(node)
	parent.add_child(node)
	return node


func _add_show(show: Dictionary):
	var holder = Spatial.new()
	holder.translation = Vector3(show["at"][0], 0, show["at"][1])
	holder.rotation.y = deg2rad(show["at"][2])
	hall.add_child(holder)
	var tint = Color("e0402f") if show["model"] == "drive_fire_truck" else Color.white
	_part(show["model"], holder, tint)
	var text = U.t(show["text"]) if show["text"] != "" else ""
	var country = U.t(world.config["name"])
	if show["text"] == "*flag":
		text = U.t("Ini bendera %s.") % country
		_hang(holder, LearnPicture._flat_flag(world.config))
	elif show["text"] == "*landmark":
		text = U.t("Ini %s, %s.") % [U.t(world.landmarks.definition["name"]), country]
		_hang(holder, ItemIcons.of(world.config["id"], world.landmarks.id()))
	var ring = _part("beat_ring", hall, Color("5fb8f0") if show.has("learn") else Color("ffd24a"))
	ring.translation = holder.translation + Vector3(0, 0.03, 0)
	_shows.append({"node": holder, "ring": ring, "name": show["name"], "text": text, "sound": show["sound"], "radius": float(show["radius"]), "jump": 9.0, "learn": show.has("learn"), "food": show.get("food", false)})


## A flag or a picture on the frame of a show.
func _hang(holder, texture):
	if texture == null:
		return
	var picture = Sprite3D.new()
	picture.texture = texture
	picture.pixel_size = min(2.1 / texture.get_width(), 1.4 / texture.get_height())
	picture.translation = Vector3(0, 1.85, 0.09)
	picture.shaded = false
	holder.add_child(picture)


func enter(pastimes):
	people.append({"who": pastimes, "at": Vector3(1.1 if people.size() == 1 else -0.4 if world.visiting else 0.0, 0, 3.0), "near": -1, "card": -1})
	pastimes.actor.visual.rotation.y = 0.0
	var card = PanelContainer.new()
	card.add_stylebox_override("panel", UiTheme.box(Color("fffaf0"), 22, 20))
	card.anchor_left = 0.5
	card.anchor_right = 0.5
	card.margin_top = 96
	card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.visible = false
	var column = VBoxContainer.new()
	column.add_constant_override("separation", 8)
	card.add_child(column)
	var title = UiTheme.label("", 27, Color("d8572a"))
	title.align = Label.ALIGN_CENTER
	column.add_child(title)
	var text = UiTheme.label("", 23)
	text.align = Label.ALIGN_CENTER
	text.autowrap = true
	text.rect_min_size = Vector2(700, 0)
	column.add_child(text)
	var count = UiTheme.label("", 18, Color("5f8f4a"))
	count.align = Label.ALIGN_CENTER
	column.add_child(count)
	card.theme = world.hud.theme if "theme" in world.hud else null
	_layer.add_child(card)
	_cards.append([card, title, text, count])


func of(pastimes):
	for person in people:
		if person["who"] == pastimes:
			return person
	return null


func help(pastimes):
	var me = of(pastimes)
	var a = GameInput.hint("{Jump}") if GameInput.using_gamepad else "Spasi"
	var b = GameInput.hint("{Use}") if GameInput.using_gamepad else GameInput.key_of("interact")
	if me == null:
		return ""
	if me["card"] >= 0:
		return U.t("%s pilih makanan   %s tutup" if _shows[me["card"]]["food"] else "%s lagi   %s tutup") % [a, b]
	if me["near"] >= 0 and _shows[me["near"]]["learn"]:
		return U.t("%s belajar dan bermain   %s keluar") % [a, b]
	return U.t("%s lihat   %s keluar") % [a, b] if me["near"] >= 0 else U.t("Jalan ke benda yang berkilau   %s keluar") % b


## Look at what one stands at.
func press(pastimes):
	var me = of(pastimes)
	if me == null or me["near"] < 0:
		return
	var number = me["near"]
	var show = _shows[number]
	show["jump"] = 0.0
	if show["learn"]:
		me["card"] = -1
		world.life.sounds.play_at(show["sound"], show["node"].global_translation, 0.6)
		world.hud.open_academy(_hands(pastimes), Academy.book()["places"].get(id, []))
		return
	if show["food"] and me["card"] == number:
		# Once more at the stall: what is there to eat?
		me["card"] = -1
		world.hud.open_food(_hands(pastimes), null)
		return
	me["card"] = number
	for person in people:
		if person != me:
			person["card"] = -1
	seen[number] = true
	show["ring"].visible = false
	world.life.sounds.play_at(show["sound"], show["node"].global_translation, 0.6)
	_host.play_emote("happy")
	var card = _cards[people.find(me)]
	card[1].text = U.t(show["name"])
	card[2].text = show["text"]
	card[3].text = U.t("Sudah dilihat: %d dari %d") % [seen.size(), info["shows"].size()]
	if seen.size() == info["shows"].size() and not (id in known()):
		var kept = known().duplicate()
		kept.append(id)
		SaveManager.set_setting("rooms", kept)
		card[3].text = U.t("Hebat! Kamu sudah mengenal semua yang ada di sini.") + "\n" + U.t("Ruangan yang sudah kamu kenal: %d dari %d") % [kept.size(), rooms().size()]
		pastimes.actor.visual.play_emote("happy")
		world.life.sounds.play_at("ding", hall.global_translation, 0.8)
		world.note_activity("room_" + id)


func _hands(pastimes):
	return world.hands2 if pastimes.second else world.hands


## The button that leaves first puts the card away. True when it did.
func shut_card(pastimes):
	var me = of(pastimes)
	if me == null or me["card"] < 0:
		return false
	me["card"] = -1
	return true


func step(delta: float):
	_time += delta
	if _shade != null:
		var dark = 1.0 - _time * 1.6
		_shade.get_child(0).color.a = clamp(dark, 0.0, 1.0)
		if dark <= 0.0:
			_shade.queue_free()
			_shade = null
	var middle = Vector3.ZERO
	for i in people.size():
		_walk(people[i], delta)
		middle += people[i]["at"] / people.size()
		_cards[i][0].visible = people[i]["card"] >= 0 and world.hud.overlay == null
		if _cards[i][0].visible:
			_cards[i][0].rect_size = Vector2(0, 0)
	_eye.translation = _eye.translation.linear_interpolate(Vector3(middle.x * 0.3, 5.3, 9.2), 1.0 - exp(-3.0 * delta))
	for i in _shows.size():
		var show = _shows[i]
		show["jump"] += delta
		var t = show["jump"]
		show["node"].scale = Vector3.ONE * (1.0 + (sin(t * 14.0) * 0.09 * (1.0 - t / 0.9) if t < 0.9 else 0.0))
		var wide = show["radius"] * 0.95 * (1.0 + 0.06 * sin(_time * 4.0 + i))
		show["ring"].scale = Vector3(wide, 1, wide)
	_host.rotation.y = lerp_angle(_host.rotation.y, atan2(-(middle.x - _host_at.x), -(middle.z - _host_at.z)), 1.0 - exp(-5.0 * delta))
	_host.animate(max(delta, 0.0001), 0.0, false, true)


func _walk(me: Dictionary, delta: float):
	var actor = me["who"].actor
	var stick = world.camera_rig.to_world_direction(GameInput.move_vector("_2" if me["who"].second else ""))
	if world.hud.overlay != null:
		stick = Vector3.ZERO
	var at = me["at"] + stick * SPEED * delta
	var speed = stick.length() * SPEED
	# Round the things and round the others.
	for show in _shows:
		at = _keep_off(at, show["node"].translation, show["radius"] * 0.8 + 0.45)
	for prop in info["props"]:
		at = _keep_off(at, Vector3(prop[0], 0, prop[1]), float(prop[2]) + 0.45)
	at = _keep_off(at, _host_at, 1.05)
	for other in people:
		if other != me:
			at = _keep_off(at, other["at"], 1.0)
	at.x = clamp(at.x, -HALF.x, HALF.x)
	at.z = clamp(at.z, -HALF.y, HALF.y)
	at.y = 0.0
	me["at"] = at
	var best = 99.0
	me["near"] = -1
	for i in _shows.size():
		var gap = _shows[i]["node"].translation.distance_to(at) - _shows[i]["radius"]
		if gap < NEAR and gap < best:
			best = gap
			me["near"] = i
	if me["card"] >= 0 and me["card"] != me["near"]:
		me["card"] = -1
	actor.global_translation = hall.global_transform.xform(at)
	if stick.length() > 0.1:
		actor.visual.rotation.y = lerp_angle(actor.visual.rotation.y, atan2(-stick.x, -stick.z), 1.0 - exp(-12.0 * delta))
	actor.visual.animate(max(delta, 0.0001), speed, false, true)


func _keep_off(at: Vector3, from: Vector3, reach: float):
	var away = Vector3(at.x - from.x, 0, at.z - from.z)
	if away.length() >= reach:
		return at
	if away.length() < 0.01:
		away = Vector3(0, 0, 1)
	return from + away.normalized() * reach


func close():
	if is_instance_valid(world.camera_rig):
		world.camera_rig.look_out_of(null)
	for node in [_shade, _layer, hall]:
		if node != null and is_instance_valid(node):
			node.queue_free()
	_shade = null
	_layer = null
	if _rain != null and is_instance_valid(_rain):
		_rain.visible = true
	_rain = null
	people = []
	_shows = []
	_cards = []
