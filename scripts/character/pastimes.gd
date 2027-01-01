class_name Pastimes
extends Node
## Small things to do in the world: sit, swing, slide, fish, drive and so on.
## One node for each player. Nothing here can be failed, and one press ends it.

const FISH = ["ikan mas", "ikan nila", "ikan koi oranye", "ikan lele berkumis", "udang kecil", "ikan mujair", "daun teratai", "sepatu bot tua"]
const WORDS = {"sit": "Duduk", "picnic": "Piknik", "swing": "Main ayunan", "slide": "Main perosotan", "seesaw": "Main jungkat-jungkit", "swim": "Berenang",
		"fish": "Memancing", "look": "Lihat pemandangan", "board": "Baca papan", "drum": "Tabuh", "eat": "Pilih makanan", "cook": "Masak", "stage": "Tampil di panggung", "ball": "Main bola"}
## Noise and shows stay away from holy ground.
const LOUD = ["drum", "stage", "ball"]
const SEATS = {"bench": [0, 0.48, 0.08], "wakaf": [0, 0.55, 0.9], "majlis": [0, 0.31, -1.4], "picnic_garden": [0.2, 0.07, 2.4], "picnic_table": [0, 0.45, 0.85], "parasol_table": [0.95, 0, 0.2], "dining_set": [0, 0.1, 1.02]}

var world
var actor
var second = false
## What is being done now; empty when nothing.
var kind = ""
var near
var ride
## Trains, boats, the plane and the cruise ship.
var transit = Transit.new()
## Camp, kite, race, garden, festival and the like.
var outings = Outings.new()
## The helicopter and the plane.
var flight = Flight.new()
## A camel or a horse.
var saddle = Saddle.new()

var _object
var _time: float = 0.0
var _phase: float = 0.0
var _place = Vector3.ZERO
var _bite: float = 0.0
var _parts = []
var _ball
var _game
var _started_at = Vector3.ZERO
var _look_in: int = 0
var _view = []
var _engine: float = 0.0


func setup(new_world, who, is_second = false):
	world = new_world
	actor = who
	second = is_second
	transit.setup(self)
	outings.setup(self)
	flight.setup(self)
	saddle.setup(self)
	world.objects.connect("changed", self, "_on_changed")


## Words for the prompt, empty when there is nothing near.
func prompt():
	if kind != "":
		return ""
	if near == null or not is_instance_valid(near):
		return transit.prompt()
	var item = world.objects.catalog.items[near.state["item"]]
	if item.has("drive"):
		return U.t("Kemudikan %s") % U.t(item["name"])
	return WORDS.get(item["fun"], Outings.WORDS.get(item["fun"], Flight.WORDS.get(item["fun"], "Pakai")))


## Short help while something is going on.
func help():
	if kind == "":
		return ""
	var a = GameInput.hint("{Jump}") if GameInput.using_gamepad else "Spasi"
	var b = GameInput.hint("{Use}") if GameInput.using_gamepad else GameInput.key_of("interact")
	match kind:
		"drive":
			return GameInput.hint("{RT} gas   {LT} rem dan mundur   {LS} setir   {Jump} klakson   {Roll} kembali ke jalan   {Use} turun") if GameInput.using_gamepad \
					else "W/S: gas dan rem   A/D: setir   Spasi: klakson   Shift: kembali ke jalan   F: turun"
		"swing", "seesaw":
			return U.t("%s ayun lebih tinggi   %s turun") % [a, b]
		"fish":
			return U.t("%s tarik kail!   %s selesai") % [a, b] if _bite < 0.0 else U.t("Tunggu sampai ada yang menggigit...   %s selesai") % b
		"drum":
			return U.t("%s tabuh   %s selesai") % [a, b]
		"swim":
			return U.t("Gerak: berenang   %s cipratan   %s naik") % [a, b]
		"sit", "picnic":
			var full = (world.hands2 if second else world.hands).dish != ""
			var words = U.t("%s makan   %s selesai" if full else "%s ambil makanan   %s selesai") % [a, b]
			return words + "   " + U.t("%s ajak teman") % (GameInput.hint("{Roll}") if GameInput.using_gamepad else GameInput.key_of("roll")) if world.company.can_invite(actor) else words
		"ball":
			return U.t("Dorong bolanya!   %s selesai") % b
		"slide", "":
			return ""
	if kind in Transit.KINDS:
		return transit.help()
	if Outings.WORDS.has(kind):
		return outings.help()
	if Flight.WORDS.has(kind):
		return flight.help()
	if kind == "saddle":
		return saddle.help()
	return U.t("%s selesai") % b


## True when the ball of the player is held and may not walk.
func holds():
	return kind != "" and kind != "ball" and not kind in Outings.FREE


## Where the player stands in the land, also while inside a mosque.
func outside():
	return _started_at if kind == "pray" and outings.hall != null or kind == "inside" else actor.global_translation


## The button to use something. False when there is nothing to use.
func interact():
	if kind != "":
		if kind == "saddle":
			saddle.let_off()
		elif kind == "inside" and outings.let_go():
			pass
		elif flight.let_off() if Flight.WORDS.has(kind) else transit.let_off():
			stop()
		return true
	_find()
	if near == null:
		if transit.offer.empty() or world.building:
			return false
		transit.start()
		return true
	if world.objects.catalog.items[near.state["item"]].get("fun", "") == "eat":
		world.hud.open_food(world.hands2 if second else world.hands, near)
		return true
	if world.objects.catalog.items[near.state["item"]].get("fun", "") == "cook":
		world.hud.open_cooking(world.hands2 if second else world.hands, {"cook_grill": "grill", "cook_oven": "oven"}.get(near.state["item"], "pot"))
		return true
	if world.objects.catalog.items[near.state["item"]].get("fun", "") == "dress":
		world.hud.open_overlay(Wardrobe.new(world, second))
		return true
	start(near)
	return true


## Into the cabin and out again. False when this ride has none.
func toggle_inside():
	if Flight.WORDS.has(kind):
		flight.look_inside(not flight.inside)
		return true
	return transit.toggle_inside()


## Onto the back of this animal.
func mount(animal):
	stop()
	if world.building or animal.rider != null:
		return
	actor.visual.stop_emote()
	kind = "saddle"
	_time = 0.0
	_started_at = actor.global_translation
	_hold(true)
	saddle.start(animal)
	world.note_activity("saddle")


func start(object):
	stop()
	var item = world.objects.catalog.items[object.state["item"]]
	var what = "drive" if item.has("drive") else item.get("fun", "")
	if what == "" or world.building:
		return
	if world.life.quiet and (what in LOUD or what in Outings.LOUD):
		_say("Di tempat ini kita menjaga ketenangan.")
		return
	_object = object
	kind = what
	_time = 0.0
	_phase = 0.0
	_started_at = actor.global_translation
	if kind == "drive":
		_start_drive(item)
	elif Flight.WORDS.has(kind):
		actor.visual.stop_emote()
		_hold(true)
		flight.start(object, kind)
	elif Outings.WORDS.has(kind):
		actor.visual.stop_emote()
		if holds():
			_hold(true)
		if not outings.start(object, kind):
			stop()
			return
	elif kind == "ball":
		_ball = PlayBall.new()
		world.add_child(_ball)
		_ball.setup(world, object, item)
		_ball.connect("scored", self, "_on_scored")
		_game = Kickabout.new()
		_game.setup(world, _ball, object, actor)
		var how = {"goal": "Lawanmu %s! Dorong bolanya ke gawang yang bertanda panah.", "hoop": "Lawanmu %s! Dorong bolanya ke ring yang bertanda panah.",
				"ring": "Lawanmu %s! Bergantian dorong bolanya ke ring.", "spot": "Lawanmu %s! Dorong bolanya ke bola kecil yang bertanda panah.",
				"net": "Lawanmu %s! Sentuh bolanya supaya terbang melewati jaring."}.get(_game.way, "")
		_say(U.t(how) % _game.rivals() if how != "" and _game.rivals() != "" else "Bolanya siap, ayo main!")
	else:
		_hold(true)
		actor.visual.stop_emote()
		match kind:
			"swing":
				_split(["swing_frame", "swing_seat"])
			"seesaw":
				_split(["see_saw_base", "see_saw_board"])
			"fish":
				_bite = rand_range(2.5, 6.0)
			"swim":
				_place = Vector3(-1.5 if second else 0.0, 0, 1.6)
				world.life.sounds.play_at("splash", actor.global_translation, 0.6)
			"look":
				if not second:
					var rig = world.camera_rig
					_view = [rig.pitch, rig.distance]
					rig.pitch = deg2rad(-24.0)
					rig.distance = 22.0
				_say(world.guide.next_fact())
			"board":
				_say(world.guide.next_fact())
		_animate(0.0)
	world.note_activity(kind)


func stop():
	if kind == "":
		return
	var was = kind
	kind = ""
	if was in Transit.KINDS:
		transit.stop()
		return
	if was == "saddle":
		_hold(false)
		saddle.stop()
		world.free_from_walls(actor)
		return
	for part in _parts:
		part.queue_free()
	if not _parts.empty() and is_instance_valid(_object):
		world.objects.lift(_object.uid, false)
	_parts = []
	if _game != null:
		_game.stop()
		_game = null
	if _ball != null:
		_ball.queue_free()
		_ball = null
	if was == "drive":
		_stop_drive()
	elif Flight.WORDS.has(was):
		flight.stop()
	elif was in Outings.FREE:
		outings.stop()
	elif was != "ball":
		if Outings.WORDS.has(was):
			outings.stop()
		_hold(false)
		actor.visual.stop_emote()
		if was == "look" and not _view.empty():
			world.camera_rig.pitch = _view[0]
			world.camera_rig.distance = _view[1]
			_view = []
		var out = _started_at
		if is_instance_valid(_object) and _object.is_inside_tree():
			var size = world.objects.catalog.footprint(_object.state["item"])
			var front = _object.global_transform.xform(Vector3(0, 0, size.y * 0.5 + 0.9))
			if was in ["slide", "swim", "stage", "bounce", "race", "festival"]:
				out = front
		out.y = max(out.y, world.terrain.height_at(out.x, out.z)) + 0.1
		actor.teleport(out, actor.visual.rotation.y)
		world.free_from_walls(actor)
	_object = null


## `pressed` is the jump button: ring, push, pull or beat.
func press():
	if Outings.WORDS.has(kind):
		outings.press()
		return
	if Flight.WORDS.has(kind):
		flight.press()
		return
	if kind == "saddle":
		saddle.press()
		return
	match kind:
		"sit", "picnic":
			var hands = world.hands2 if second else world.hands
			if hands.dish != "":
				hands.use()
			else:
				world.hud.open_food(hands, null)
		"train", "boat":
			transit.whistle()
		"drive":
			world.life.sounds.play_at(ride.horn(), ride.global_translation, 0.7)
			world.npcs.hear_horn(ride.global_translation)
		"swing", "seesaw":
			_phase = min(_phase + 0.25, 1.0)
		"fish":
			if _bite < 0.0:
				_say(U.t("Dapat %s! Lalu dilepas lagi.") % U.pick(FISH))
				actor.visual.play_emote("happy")
				world.life.sounds.play_at("splash", actor.global_translation, 0.5)
				world.note_activity("catch")
				_bite = rand_range(4.0, 9.0)
			else:
				_say("Belum ada yang menggigit, santai saja.")
		"drum":
			world.life.sounds.play_at("gong" if _object.state["item"] == "gong" else "drum", _object.global_translation, 1.0)
			actor.visual._squash_speed = -4.0
		"swim":
			world.life.sounds.play_at("splash", actor.global_translation, 0.5)
			actor.visual._squash_speed = 3.0


func _physics_process(delta: float):
	if world == null or actor == null:
		return
	_look_in -= 1
	if kind == "":
		if _look_in <= 0:
			_look_in = 10
			_find()
		return
	_time += delta
	if kind in Transit.KINDS:
		transit.step(delta)
	elif kind == "saddle":
		saddle.step(delta)
	elif kind != "drive" and not is_instance_valid(_object):
		stop()
	elif kind == "drive":
		_drive(delta)
	elif Outings.WORDS.has(kind):
		outings.step(delta)
	elif Flight.WORDS.has(kind):
		flight.step(delta)
	elif kind == "ball":
		if actor.global_translation.distance_to(_object.global_translation) > 15.0:
			_say("Bolanya disimpan lagi.")
			stop()
		else:
			_game.step(delta)
	else:
		_animate(delta)


func _find():
	near = null
	transit.offer = {}
	if world.building or world.objects.catalog == null:
		return
	var at = actor.global_translation
	var best = 1.5
	for uid in world.objects.near(at, 1.6):
		var object = world.objects.objects[uid]
		var item = world.objects.catalog.items[object.state["item"]]
		if not (item.has("fun") or item.has("drive")) or world.pastime_uses(uid):
			continue
		var here = object.global_transform.affine_inverse().xform(at)
		var half = world.objects.catalog.footprint(object.state["item"]) * 0.5
		var gap = Vector2(max(abs(here.x) - half.x, 0.0), max(abs(here.z) - half.y, 0.0)).length()
		# Within something large everything is equally near; prefer the small.
		var score = gap + min(half.length(), 10.0) * 0.01
		if abs(here.y) < 2.5 and score < best:
			best = score
			near = object
	if actor.simplified:
		return
	transit.look(at)
	# Right on the platform the train comes first, elsewhere whatever is nearer.
	if transit.at_door(at):
		near = null
	elif near != null:
		transit.offer = {}


func uses(uid: int):
	return kind == "drive" and ride != null and ride.uid == uid or kind != "" and is_instance_valid(_object) and _object.uid == uid and not (kind in ["ball", "swim", "sit", "picnic", "stage", "look", "camp", "festival", "kite", "clean", "pray", "fireworks", "race", "inside"])


## Everything but driving and the ball: where the player is at this moment.
func _animate(delta: float):
	var at = Vector3.ZERO
	var face = 0.0
	var item = _object.state["item"]
	var side = 0.62 if second else (-0.62 if world.player2 != null and world.pastimes2.kind == kind else 0.0)
	match kind:
		"sit", "picnic":
			at = JsonData.to_vec3(SEATS.get(item, [0, 0, 1.0])) + Vector3(side, 0, 0)
			face = PI
		"stage":
			at = Vector3(side * 2.0, 0.5 if item == "arena" else 0.68, 0.3)
			face = PI
			if actor.visual.emote == "":
				actor.visual.play_emote("dance")
		"look":
			at = _object.global_transform.affine_inverse().xform(_started_at)
			face = _facing(at)
		"board", "drum":
			var half = world.objects.catalog.footprint(item) * 0.5
			at = Vector3(side, 0, half.y + 0.75)
		"swing":
			_phase = max(_phase - delta * 0.035, 0.25)
			var a = sin(_time * 2.4) * (0.25 + _phase * 0.55)
			at = Vector3(0, 2.4, 0) + Vector3(0, -1.8, 0).rotated(Vector3.RIGHT, a)
			face = PI
			_parts[1].rotation.x = a
		"seesaw":
			_phase = max(_phase - delta * 0.035, 0.25)
			var a = sin(_time * 2.1) * (0.1 + _phase * 0.14)
			_parts[1].rotation.z = a
			at = Vector3(0, 0.54, 0) + Vector3(1.25, 0.12, 0).rotated(Vector3.BACK, a)
			face = PI * 0.5
		"slide":
			var path = [Vector3(-3.7, 0.1, -1.2), Vector3(-2.2, 1.52, -1.2), Vector3(-2.2, 1.7, -0.5), Vector3(-2.2, 0.35, 1.9), Vector3(-2.2, 0.1, 2.8)] if item == "playground" \
					else [Vector3(0, 0, -1.9), Vector3(0, 1.72, -1.0), Vector3(0, 1.9, -0.7), Vector3(0, 0.4, 1.2), Vector3(0, 0, 2.0)]
			var times = [0.0, 0.8, 1.2, 2.0, 2.4]
			if _time >= 2.9:
				_say("Wusss! Lagi?")
				actor.visual.play_emote("happy")
				stop()
				return
			at = path[-1]
			for i in 4:
				if _time < times[i + 1]:
					var t = (_time - times[i]) / (times[i + 1] - times[i])
					at = path[i].linear_interpolate(path[i + 1], t * t if i == 2 else t)
					if i == 0:
						at.y += sin(t * PI) * 0.5
					break
			face = PI
		"swim":
			var stick = world.camera_rig.to_world_direction(GameInput.move_vector("_2" if second else ""))
			var wish = _object.global_transform.basis.xform_inv(stick)
			_place += wish * delta * 2.2
			if stick.length() > 0.1:
				_phase = atan2(-wish.x, -wish.z)
			_place.x = clamp(_place.x, -4.3, 2.7)
			_place.z = clamp(_place.z, -1.4, 2.2)
			at = Vector3(_place.x, -0.12 + sin(_time * 2.6) * 0.05, _place.z)
			face = _phase
		"fish":
			at = Vector3(side, 0.17, 1.7)
			var before = _bite
			_bite -= delta
			if before >= 0.0 and _bite < 0.0:
				_say("Kailnya bergerak! Tarik!")
				world.life.sounds.play_at("splash", _object.global_translation, 0.3)
			elif _bite < -5.0:
				_bite = rand_range(3.0, 6.0)
				_say("Lepas... tidak apa-apa, coba lagi.")
	actor.global_translation = _object.global_transform.xform(at)
	actor.visual.rotation.y = _object.rotation.y + face
	actor.visual.animate(max(delta, 0.0001), 0.0, false, true)


func _facing(at: Vector3):
	return atan2(at.x, at.z) if at.length() > 0.1 else 0.0


## Swings and boards move, so the joined model steps aside for its parts.
func _split(models: Array):
	world.objects.lift(_object.uid, true)
	var tint = world.objects.catalog.items[_object.state["item"]]["colors"][int(_object.state["color"])]
	for id in models:
		var part = MeshInstance.new()
		part.mesh = ModelLibrary.get_model(id, Color(tint)).mesh
		world.add_child(part)
		part.global_transform = _object.global_transform
		_parts.append(part)
	_parts[1].translation.y += 2.4 if kind == "swing" else 0.54


func _hold(on: bool):
	_hold_one(actor, on)


func _hold_one(who, on: bool):
	who.simplified = on
	who.get_node("Shape").disabled = on
	who.velocity = Vector3.ZERO
	who.facing = CountryballCharacter.NO_TURN


# --- Driving -------------------------------------------------------------------

func _start_drive(item: Dictionary):
	ride = Ride.new()
	world.add_child(ride)
	ride.setup(world, _object, item, actor)
	world.objects.lift(_object.uid, true)
	_set_solid(_object, false)
	_hold(true)
	for mark in ride.marks:
		world.traffic.characters.append(mark)
	world.traffic.characters.erase(actor)
	# The other player comes along when close.
	if not second and world.player2 != null and world.pastimes2.kind == "" and world.player2.global_translation.distance_to(actor.global_translation) < 9.0:
		ride.passenger = world.player2
		world.traffic.characters.erase(world.player2)
		world.pastimes2._hold(true)
	if not second:
		world.camera_rig.driving = true
	_say("Selamat jalan!")
	_drive(0.0)


func _drive(delta: float):
	if ride == null or not is_instance_valid(ride):
		return
	var suffix = "_2" if second else ""
	var free = not get_tree().paused and world.hud.overlay == null
	var stick = GameInput.move_vector(suffix) if free else Vector2.ZERO
	ride.steer = stick.x
	ride.gas = max(Input.get_action_strength("zoom_in" + suffix), max(-stick.y, 0.0) if abs(stick.y) > 0.35 else 0.0) if free else 0.0
	ride.brake = max(Input.get_action_strength("zoom_out" + suffix), max(stick.y, 0.0) if abs(stick.y) > 0.6 else 0.0) if free else 0.0
	for pair in [[actor, false], [ride.passenger, true]]:
		if pair[0] != null and is_instance_valid(pair[0]):
			pair[0].global_translation = ride.seat(pair[1])
			pair[0].visual.rotation.y = ride.yaw()
			pair[0].visual.animate(max(delta, 0.0001), 0.0, false, true)
			pair[0].visual.scale *= Ride.SCALE
	if not second and world.player2 == null or not second and ride.passenger != null:
		var rig = world.camera_rig
		if GameInput.look_vector() == Vector2.ZERO and abs(ride.speed) > 1.0:
			rig.yaw = lerp_angle(rig.yaw, ride.yaw(), 1.0 - exp(-2.2 * delta))
	_engine -= delta
	if _engine <= 0.0 and abs(ride.speed) > 0.4:
		_engine = 0.42
		world.life.sounds.play_at("engine", ride.global_translation, 0.16 + 0.03 * abs(ride.speed))


func _stop_drive():
	var home = _object
	var at = ride.translation
	var turn = rad2deg(ride.yaw())
	for mark in ride.marks:
		world.traffic.characters.erase(mark)
	var side = ride.global_transform.basis.x * (float(ride.info["width"]) * 0.5 + 0.8)
	var riders = [actor] + ([ride.passenger] if ride.passenger != null and is_instance_valid(ride.passenger) else [])
	ride.queue_free()
	ride = null
	if not second:
		world.camera_rig.driving = false
	if is_instance_valid(home):
		world.objects.lift(home.uid, false)
		_set_solid(home, true)
		var state = WorldObjects.make_state(home.state["item"], Vector3(at.x, world.terrain.height_at(at.x, at.z), at.z), turn, int(home.state["color"]))
		if world.objects.problem_with(state, home.uid) == "":
			world.objects.move_quietly(home.uid, state)
		else:
			_say(U.t("%s kembali ke tempatnya sendiri.") % U.t(world.objects.catalog.items[state["item"]]["name"]))
	for i in riders.size():
		riders[i].simplified = false
		riders[i].get_node("Shape").disabled = false
		world.traffic.characters.append(riders[i])
		var out = at + side * (1.0 if i == 0 else -1.0)
		out.y = world.terrain.height_at(out.x, out.z) + 0.15
		riders[i].teleport(out, riders[i].visual.rotation.y)
		world.free_from_walls(riders[i])


func _set_solid(object, on: bool):
	for child in object.get_children():
		if child is StaticBody:
			child.collision_layer = 2 if on else 0


func _on_scored(side: float):
	if _game != null and _game.is_match:
		_game.goal(side)
		if side < 0.0:
			return
	else:
		_say("Masuk! Hore!")
		actor.visual.play_emote("happy")
	world.life.sounds.play_at("ding", actor.global_translation, 0.8)
	world.note_activity("score")


func _on_changed():
	if kind != "" and not kind in ["drive", "saddle"] and not kind in Transit.KINDS and not (is_instance_valid(_object) and _object.is_inside_tree()):
		stop()


func _say(text: String):
	world.hud.toast(text, false)
