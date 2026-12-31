class_name Outings
extends Reference
## Longer things to do: a camp, a kite, a race, a garden, a clean beach, the
## festival ground and a quiet moment in the mosque. Pastimes starts and stops
## them. Nobody can lose, and one press always ends it.

const WORDS = {"camp": "Berkemah", "festival": "Ikut festival", "bounce": "Main trampolin", "kite": "Main layang-layang", "race": "Balap sepeda",
		"garden": "Berkebun", "clean": "Bersih-bersih bersama", "fireworks": "Nyalakan kembang api", "dress": "Pilih pakaian", "pray": "Sholat berjamaah", "inside": "Lihat ke dalam"}
## The ball still walks about by itself during these.
const FREE = ["kite", "clean"]
const LOUD = ["festival", "fireworks"]
const STORIES = ["Apinya hangat. Enak sekali duduk di sini.", "Coba lihat ke atas, langitnya luas!", "Jagungnya hampir matang.", "Ada suara jangkrik. Dengar?", "Siapa mau bercerita dulu?", "Besok kita jalan-jalan lagi, ya!"]
const LITTER = 8
const GROW_SECONDS = 9.0
const STAGES = ["Tanahnya siap. Tanam benih, yuk!", "Benihnya sudah ditanam. Siram dulu!", "Tumbuh! Siram sekali lagi.", "Sudah matang! Ayo dipanen."]

var world
var pastimes
var actor
var kind = ""

## The inside of the mosque, while there is a prayer; two players share it.
var hall
var _opened_hall = false
## The room one looks round in; two players share it as well.
var room
var _opened_room = false
var _seat: int = 0
var _own: Array = []

var _object
var _time: float = 0.0
var _phase: float = 0.0
var _things: Array = []
var _friends: Array = []
var _count: int = 0
var _route: Array = []
var _far: Array = []
var _next: int = 0
var _programs: Array = []
var _program: int = 0
var _done = false
var _pull: float = 0.0
## How the camera stood before the fireworks.
var _view: Array = []
## Where in the jump on the trampoline, 0..1.
var _hop: float = 0.0


func setup(new_pastimes):
	pastimes = new_pastimes
	world = pastimes.world
	actor = pastimes.actor


## A stand-in for a placed vehicle, for the bicycle of the race.
class Mount:
	var uid = -7
	var rotation = Vector3.ZERO
	var translation = Vector3.ZERO
	var model


func start(object, what: String):
	_object = object
	kind = what
	_time = 0.0
	_hop = 0.0
	_phase = 0.0
	_count = 0
	_done = false
	_pull = 0.0
	match kind:
		"camp":
			_invite(3, 2.9, Vector3(0, 0, 1.2))
			_say("Selamat datang di perkemahan!")
		"bounce":
			_say("Hop! Tekan lompat untuk melambung lebih tinggi.")
		"kite":
			_thing("kite_model", Color("e2574a"))
			var line = MeshInstance.new()
			line.mesh = _string_mesh()
			line.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
			world.add_child(line)
			_things.append(line)
			_say("Lari supaya layang-layangnya naik!")
		"clean":
			_scatter()
		"garden":
			_say(STAGES[_bed()[0]])
		"fireworks":
			_say("Mundur sedikit... siap!")
			# The first ones go up by themselves; the button sends up more.
			_next = 3
			_phase = 0.8
			if not pastimes.second:
				var rig = world.camera_rig
				_view = [rig.pitch, rig.distance]
				rig.pitch = rig.MAX_PITCH
				rig.distance = 13.0
				rig.lift = 3.6
				rig.yaw = _object.rotation.y
		"pray":
			_go_in()
		"inside":
			return _enter_room()
		"festival":
			_programs = JsonData.load_dict("res://data/living/programs.json").get(world.config["id"], [])
			_program = 0
			_open_program()
		"race":
			return _open_race()
	return true


func stop():
	for thing in _things:
		if is_instance_valid(thing):
			thing.queue_free()
	_things = []
	for friend in _friends:
		if is_instance_valid(friend):
			friend.queue_free()
	_friends = []
	if kind == "kite" and not pastimes.second:
		world.camera_rig.lift = 0.0
	if not _view.empty():
		world.camera_rig.pitch = _view[0]
		world.camera_rig.distance = _view[1]
		world.camera_rig.lift = 0.0
		_view = []
	if kind == "festival":
		world.life.events.release()
	if kind == "race" and pastimes.ride != null:
		_leave_bicycle()
	if hall != null:
		var was = hall
		hall = null
		if _opened_hall:
			was.close()
		_opened_hall = false
		# Whoever came along goes out as well.
		if _other().outings.hall == was:
			_other().stop()
	if room != null:
		var left = room
		room = null
		if _opened_room:
			left.close()
		_opened_room = false
		if _other().outings.room == left:
			_other().stop()
	kind = ""


func help():
	var a = GameInput.hint("{Jump}") if GameInput.using_gamepad else "Spasi"
	var b = GameInput.hint("{Use}") if GameInput.using_gamepad else GameInput.key_of("interact")
	match kind:
		"camp": return U.t("%s cerita   %s selesai") % [a, b]
		"bounce": return U.t("%s lompat lebih tinggi   %s turun") % [a, b]
		"kite": return U.t("Lari: layang-layang naik   %s putar   %s gulung") % [a, b]
		"clean": return U.t("Sampah terkumpul: %d dari %d   %s selesai") % [_count, _count + _litter_left(), b]
		"garden": return U.t("%s %s   %s selesai") % [a, U.t(["tanam", "siram", "siram", "panen"][_bed()[0]]), b]
		"fireworks": return U.t("%s luncurkan   %s selesai") % [a, b]
		"inside": return room.help(pastimes) if room != null else ""
		"pray": return U.t("%s   %s selesai") % [U.t(hall.words()), b] if hall != null else U.t("%s selesai") % b
		"race":
			var rides = GameInput.hint("{RT} gas   {LS} setir") if GameInput.using_gamepad else "W: gas   A/D: setir"
			return U.t("Bendera %d dari %d   %s   %s selesai") % [min(_next, _far.size()), _far.size(), rides, b]
		"festival":
			var how = _how()
			var act = {"hop": "lompat", "dance": "acara lain", "parade": "acara lain", "beat": "tabuh", "serve": "hidangkan"}[how]
			return U.t("%s: %s %s   %s selesai") % [U.t(_programs[_program]["name"]), a, U.t(act), b]
	return ""


## The jump button.
func press():
	match kind:
		"camp":
			_say(U.pick(STORIES))
			actor.visual.play_emote("happy")
		"bounce":
			_pull = min(_pull + 0.3, 1.0)
		"kite":
			_phase = TAU
			world.life.sounds.play_at("kick", actor.global_translation, 0.2)
		"garden":
			_work()
		"fireworks":
			_next = 0
			if _phase <= 0.25:
				_light_rocket()
		"festival":
			_press_program()
		"inside":
			if room != null:
				room.press(pastimes)


## The button that ends things. True when there was something to put away first.
func let_go():
	return room != null and room.shut_card(pastimes)


func step(delta: float):
	_time += delta
	match kind:
		"camp":
			_sit(Vector3(0, 0.45, 3.5), 0.0, delta)
		"bounce":
			_bounce(delta)
		"kite":
			_fly_kite(delta)
		"clean":
			_look_for_litter()
		"garden":
			_sit(Vector3(-0.62 if not pastimes.second else 0.62, 0, 2.6), 0.0, delta)
		"fireworks":
			_phase -= delta
			if _next > 0 and _phase <= 0.0:
				_next -= 1
				_light_rocket()
			_sit(Vector3(-0.7 if not pastimes.second else 0.7, 0, 3.4), 0.0, delta)
		"pray":
			_pray(delta)
		"inside":
			if _opened_room and room != null:
				room.step(delta)
		"race":
			_race(delta)
		"festival":
			_run_program(delta)


# --- Small helpers ---------------------------------------------------------------

func _say(text: String):
	pastimes._say(text)


## Puts the player at a place of the object.
func _sit(at: Vector3, face: float, delta: float):
	actor.global_translation = _object.global_transform.xform(at)
	# Two players at one place sit side by side.
	if pastimes.second and world.pastimes.kind == kind and actor.global_translation.distance_to(world.player.global_translation) < 1.0:
		actor.global_translation = _object.global_transform.xform(at + Vector3(1.35, 0, 0))
	actor.visual.rotation.y = _object.rotation.y + face
	actor.visual.animate(max(delta, 0.0001), 0.0, false, true)


func _thing(model: String, tint = Color.white):
	var node = MeshInstance.new()
	node.mesh = ModelLibrary.get_model(model, tint).mesh
	world.add_child(node)
	_things.append(node)
	return node


## Another Countryball of this country, only to look at.
func _friend(number: int):
	var ball = CountryballVisual.new()
	world.add_child(ball)
	ball.set_flag(load(world.config["flag"]))
	ball.upright = not actor.can_roll
	if not world.npcs.brains.empty():
		var profile = world.npcs.brains[number % world.npcs.brains.size()].profile
		ball.set_face(profile.get("eyes", "round"), profile.get("brows", "none"), profile.get("cheeks", "none"))
		ball.set_accessories(profile["accessories"])
	_friends.append(ball)
	return ball


func _nearest(count: int, reach: float):
	var found = []
	for brain in world.npcs.brains:
		var away = brain.character.global_translation.distance_to(_object.global_translation)
		if away < reach and brain.is_available():
			found.append([away, brain])
	found.sort_custom(self, "_is_nearer")
	var result = []
	for i in min(count, found.size()):
		result.append(found[i][1])
	return result


func _is_nearer(a, b):
	return a[0] < b[0]


## Residents come and gather round.
func _invite(count: int, radius: float, middle: Vector3):
	var guests = _nearest(count, 45.0)
	for i in guests.size():
		var a = PI * (0.15 + 0.7 * i / max(guests.size() - 1, 1)) - PI * 0.5
		var spot = _object.global_transform.xform(middle + Vector3(sin(a), 0, cos(a)) * (radius + 1.6))
		spot = world.npcs.nav.nearest_free(spot, 3, true)
		if U.fin(spot):
			guests[i].start("rest", [{"walk": spot}, {"act": "greet", "seconds": 2.0, "face": _object.global_transform.xform(middle), "say": "Aku ikut, ya!"},
					{"act": "", "seconds": 24.0, "face": _object.global_transform.xform(middle)}])
	return guests


func _cheer(reach: float):
	var said = 0
	for brain in world.npcs.brains:
		if brain.is_available() and brain.character.global_translation.distance_to(actor.global_translation) < reach:
			brain.start("look", [{"act": "happy", "seconds": 2.2, "face": actor.global_translation, "say": U.pick(["Hore!", "Hebat!", "Wah!"]) if said < 2 else ""}])
			said += 1


func _light_rocket():
	_phase = 0.7
	world.life.events.launch_from(_object.global_translation)
	Link.tell("burst", _object.global_translation)
	_cheer(12.0)


# --- Trampoline, kite, litter ----------------------------------------------------

func _bounce(delta: float):
	var high = 1.1 + 2.4 * _phase
	var speed = 1.0 / sqrt(high)
	_hop += delta * speed * 1.35
	if _hop >= 1.0:
		_hop = fmod(_hop, 1.0)
		# On the mat: what was pressed on the way counts now.
		_phase = clamp(_phase - 0.12 + _pull, 0.0, 1.0)
		_pull = 0.0
		actor.visual._squash_speed = -4.0
		world.life.sounds.play_at("bump", actor.global_translation, 0.25)
	var t = _hop
	var side = 0.0 if not pastimes.second else 0.5
	_sit(Vector3(side, 0.64 + high * 4.0 * t * (1.0 - t), 0), _time * 0.5, delta)


static func _string_mesh():
	var k = MeshKit.new()
	k.box(Vector3.ZERO, Vector3(0.03, 1.0, 0.03), Color("f4f1ea"))
	return k.commit()


func _fly_kite(delta: float):
	var run = Vector2(actor.velocity.x, actor.velocity.z).length()
	_pull = clamp(_pull + (run / 5.0 - 0.32 + world.life.weather.wind * 0.18) * delta * 0.4, 0.0, 1.0)
	_phase = max(_phase - delta * 5.0, 0.0)
	var back = actor.visual.global_transform.basis.z.normalized()
	var hand = actor.global_translation + Vector3.UP * 0.9
	var goal = hand + back * (2.0 + 5.0 * _pull) + Vector3(sin(_time * 1.1) * 0.8, 0.8 + 8.5 * _pull + sin(_time * 1.7) * 0.4, cos(_time * 0.8) * 0.5)
	goal += Vector3(cos(_phase) - 1.0, sin(_phase), 0) * 1.2
	if not pastimes.second and world.player2 == null:
		world.camera_rig.lift = 2.6 * _pull
	var kite = _things[0]
	if _time < 0.1:
		kite.global_translation = goal
	kite.global_translation = kite.global_translation.linear_interpolate(goal, 1.0 - exp(-3.0 * delta))
	var way = kite.global_translation - hand
	kite.rotation = Vector3(-0.35, atan2(way.x, way.z), sin(_time * 2.3) * 0.18 + _phase)
	var line = _things[1]
	var up = way.normalized()
	var side = up.cross(Vector3(0.31, 0.11, 0.94)).normalized()
	line.global_transform = Transform(Basis(side, up * max(way.length(), 0.1), side.cross(up)), hand)


func _litter_left():
	return _things.size()


## Things lie about where one can walk, more of them towards the water.
func _scatter():
	var tones = [Color("5aa9e6"), Color("d9722e"), Color("f4f1ea"), Color("7fb069")]
	for i in LITTER * 3:
		if _things.size() >= LITTER:
			break
		var a = TAU * i / 7.3
		var spot = _object.global_translation + Vector3(cos(a), 0, sin(a)) * rand_range(4.0, 11.0)
		spot = world.npcs.nav.nearest_free(spot, 3, true)
		if U.fin(spot):
			var node = _thing("litter", tones[i % tones.size()])
			spot.y = world.terrain.height_at(spot.x, spot.z) + 0.02
			node.global_translation = spot
			node.rotation.y = a * 3.0
	_say("Ayo kumpulkan sampahnya, lalu tempat ini bersih lagi!")
	for brain in _nearest(2, 40.0):
		var steps = []
		for i in 3:
			if not _things.empty():
				steps.append({"walk": U.pick(_things).global_translation})
				steps.append({"act": "happy", "seconds": 1.2, "say": "Dapat satu!" if i == 0 else ""})
		brain.start("clean", steps)


func _look_for_litter():
	var who = [actor.global_translation]
	for brain in world.npcs.brains:
		if brain.activity == "clean":
			who.append(brain.character.global_translation)
	for thing in _things.duplicate():
		for at in who:
			if Vector2(at.x - thing.global_translation.x, at.z - thing.global_translation.z).length() < 1.05:
				_things.erase(thing)
				thing.queue_free()
				_count += 1
				world.life.sounds.play_at("ding", at, 0.35)
				break
	if _things.empty() and not _done:
		_done = true
		_say("Bersih! Terima kasih sudah menjaga alam.")
		actor.visual.play_emote("happy")
		_cheer(16.0)
		world.note_activity("clean_done")
		pastimes.stop()
	elif actor.global_translation.distance_to(_object.global_translation) > 32.0:
		pastimes.stop()


# --- Garden ----------------------------------------------------------------------

## What grows in this bed: [stage, seconds it still needs]. World keeps it.
func _bed():
	return world.garden_at(_object)


func _work():
	var bed = _bed()
	if bed[1] > 0.0:
		_say("Sabar, sedang tumbuh...")
		return
	actor.visual._squash_speed = -2.5
	match bed[0]:
		0:
			world.grow(_object, 1, 0.0)
			world.life.sounds.play_at("kick", actor.global_translation, 0.3)
			_say(STAGES[1])
		1, 2:
			world.grow(_object, bed[0] + 1, GROW_SECONDS)
			world.life.sounds.play_at("splash", actor.global_translation, 0.4)
			_say("Segar! Tunggu sebentar, ya.")
		3:
			world.grow(_object, 0, 0.0)
			world.life.sounds.play_at("ding", actor.global_translation, 0.5)
			actor.visual.play_emote("happy")
			var hands = world.hands2 if pastimes.second else world.hands
			var dish = U.pick(world.foods.ids())
			hands.take(dish)
			_say(U.t("Panen! Sayurnya jadi %s. Boleh dimakan atau dibagi.") % U.t(world.foods.of(dish)["name"]))
			world.note_activity("harvest")


# --- Mosque ----------------------------------------------------------------------

## The direction of Mecca from this country; north is -Z.
static func qibla(longitude: float, latitude: float):
	var there = deg2rad(39.83 - longitude)
	var a = deg2rad(latitude)
	var b = deg2rad(21.42)
	return -atan2(sin(there), cos(a) * tan(b) - sin(a) * cos(there))


func _other():
	return world.pastimes if pastimes.second else world.pastimes2


## Into the mosque, to a place in the last row. With two players on one screen
## both go, as they share the picture; when the other is busy, the prayer is
## held in front of the door.
func _go_in():
	_seat = 1 if pastimes.second or world.visiting else 0
	var other = _other()
	if world.player2 != null and other.outings.hall != null:
		hall = other.outings.hall
		other.outings._own.append({"visual": actor.visual, "pose": Vector3.ZERO})
		return
	if world.player2 != null and (other.kind != "" or other.actor.simplified):
		_say("Mari beribadah dengan tenang.")
		return
	hall = Congregation.new()
	_opened_hall = true
	_own = [{"visual": actor.visual, "pose": Vector3.ZERO}]
	hall.open(world, _object, [0, 1] if world.player2 != null else [_seat])
	_say("Mari sholat berjamaah. Rapatkan saf dan ikuti imam.")
	if world.player2 != null:
		other.start(_object)


## Into a school or a museum; with two players on one screen both go.
func _enter_room():
	var other = _other()
	if world.player2 != null and other.outings.room != null:
		room = other.outings.room
		room.enter(pastimes)
		return true
	if world.player2 != null and (other.kind != "" or other.actor.simplified):
		_say("Tunggu temanmu selesai dulu, lalu masuk bersama.")
		return false
	room = RoomVisit.new()
	_opened_room = true
	room.open(world, _object, _object.state["item"])
	room.enter(pastimes)
	_say(U.t("Selamat datang di %s!") % U.t(room.info["name"]))
	if world.player2 != null:
		other.start(_object)
	return true


func _pray(delta: float):
	if hall == null:
		_bow(delta)
		return
	actor.global_translation = hall.seat(_seat)
	if not _opened_hall:
		return
	if world.shared != null and world.shared.friend != null:
		hall.leave_free(1 - _seat, world.shared.friend.global_translation.y < Congregation.DEPTH * 0.5)
	hall.step(delta, _own)
	if hall.finished:
		_say("Sholat berjamaah selesai.")
		pastimes.stop()


## Standing, bowing and kneeling, calmly and without a sound. The ball that may
## never tip over stays upright and only bends a little.
func _bow(delta: float):
	var here = {}
	for country in Countries.all():
		if country["id"] == world.config["id"]:
			here = country
	var size = world.objects.catalog.footprint(_object.state["item"])
	_sit(Vector3(0.0 if not pastimes.second else 1.5, 0, size.y * 0.5 + 1.2), 0.0, delta)
	if world.config["id"] != "SA":
		actor.visual.rotation.y = qibla(float(here["longitude"]), float(here["latitude"]))
	var t = fmod(_time, 15.0)
	var down = smoothstep(3.0, 4.2, t) * (1.0 - smoothstep(6.0, 7.0, t)) * 0.35 + smoothstep(8.0, 9.4, t) * (1.0 - smoothstep(12.0, 13.4, t)) * 0.6
	var visual = actor.visual
	visual.stop_emote()
	if not visual.upright:
		visual._spin.rotation.x = -down
		visual._head.rotation.x = -down
	visual.scale = Vector3(1.0 + down * 0.1, 1.0 - down * 0.22, 1.0 + down * 0.1)


# --- Bicycle race ----------------------------------------------------------------

func _open_race():
	var middle = _object.global_translation
	for radius in [24.0, 18.0, 12.0]:
		_route = []
		_far = []
		var from = _front()
		var good = true
		for i in 7:
			var a = _object.rotation.y + PI * 0.5 - TAU * i / 6.0
			var spot = _front() if i == 6 else world.npcs.nav.nearest_free(middle + _object.global_transform.basis.z * radius + Vector3(cos(a), 0, -sin(a)) * radius, 8, true)
			if i == 0:
				continue
			if not U.fin(spot):
				continue
			var way = world.npcs.nav.path(from, spot)
			if way.empty():
				continue
			for point in way:
				_route.append(point)
			_far.append(_route.size() - 1)
			from = spot
		good = _far.size() >= 3 and from.distance_to(_front()) < 1.0
		if good:
			break
		_far = []
	if _far.empty():
		_say("Tempatnya terlalu sempit untuk balapan. Coba pindahkan gerbangnya.")
		return false
	for index in _far:
		var flag = _thing("race_flag", Color("e2574a"))
		flag.global_translation = _on_ground(_route[index])
	var bike = "drive_bicycle" if world.objects.catalog.items.has("drive_bicycle") else ""
	var item = world.objects.catalog.items[bike]
	var mount = Mount.new()
	mount.model = world.objects.catalog.model(bike, 0)
	mount.translation = _front()
	mount.rotation.y = atan2(-(_route[1].x - _route[0].x), -(_route[1].z - _route[0].z)) if _route.size() > 1 else _object.rotation.y
	pastimes.ride = Ride.new()
	world.add_child(pastimes.ride)
	pastimes.ride.setup(world, mount, item, actor)
	for mark in pastimes.ride.marks:
		world.traffic.characters.append(mark)
	world.traffic.characters.erase(actor)
	if not pastimes.second:
		world.camera_rig.driving = true
	for i in 3:
		var friend = _friend(i)
		var wheel = MeshInstance.new()
		wheel.mesh = mount.model.mesh
		world.add_child(wheel)
		_things.append(wheel)
		friend.set_meta("wheel", wheel)
		friend.set_meta("at", 0.0)
		friend.set_meta("speed", 4.6 + i * 0.7)
		friend.set_meta("in", false)
	_next = 0
	_count = 0
	_say("Siap... ayo! Ikuti benderanya.")
	return true


func _front():
	return _on_ground(_object.global_transform.xform(Vector3(0, 0, 1.6)))


func _on_ground(at: Vector3):
	at.y = max(world.terrain.height_at(at.x, at.z), 0.0)
	return at


func _race(delta: float):
	pastimes._drive(delta)
	var here = pastimes.ride.translation
	for i in _far.size():
		_things[i].visible = i >= _next
		_things[i].scale = Vector3.ONE * (1.5 + 0.12 * sin(_time * 5.0) if i == _next else 1.0)
	if _next < _far.size() and Vector2(here.x - _route[_far[_next]].x, here.z - _route[_far[_next]].z).length() < 3.6:
		_next += 1
		world.life.sounds.play_at("ding", here, 0.5)
		if _next == _far.size():
			_say(["Juara pertama! Hebat!", "Juara kedua! Keren!", "Juara ketiga! Bagus!", "Sampai di garis akhir! Seru, ya!"][_count])
			world.note_activity("race_done")
			_cheer(18.0)
			_done = true
			_phase = 2.5
	if _done:
		_phase -= delta
		if _phase <= 0.0:
			pastimes.stop()
			return
	for i in _friends.size():
		var friend = _friends[i]
		var at = float(friend.get_meta("at"))
		# They look round for the player, so that it stays a race of friends.
		var ahead = at / max(_route.size(), 1) - float(_next) / max(_far.size(), 1)
		var pace = float(friend.get_meta("speed")) * clamp(1.0 - ahead * 0.9, 0.55, 1.25)
		at = min(at + pace * delta, float(_route.size() - 1))
		friend.set_meta("at", at)
		if at >= _route.size() - 1.05 and not friend.get_meta("in"):
			friend.set_meta("in", true)
			if not _done:
				_count += 1
		var a = _route[int(at)]
		var b = _route[min(int(at) + 1, _route.size() - 1)]
		var place = _on_ground(a.linear_interpolate(b, at - int(at)))
		var wheel = friend.get_meta("wheel")
		if a.distance_to(b) > 0.05:
			wheel.rotation.y = lerp_angle(wheel.rotation.y, atan2(a.x - b.x, a.z - b.z), 1.0 - exp(-8.0 * delta))
		wheel.global_translation = place + wheel.global_transform.basis.x * (i - 1) * 0.7
		friend.global_translation = wheel.global_transform.xform(JsonData.to_vec3(pastimes.ride.info["seat"]))
		friend.rotation.y = wheel.rotation.y
		friend.animate(delta, 0.0, false, true)
		friend.scale *= Ride.SCALE


func _leave_bicycle():
	var ride = pastimes.ride
	for mark in ride.marks:
		world.traffic.characters.erase(mark)
	world.traffic.characters.append(actor)
	pastimes.ride = null
	ride.queue_free()
	if not pastimes.second:
		world.camera_rig.driving = false


# --- Festival ground -------------------------------------------------------------

func _how():
	return _programs[_program]["how"] if _program < _programs.size() else "dance"


func _open_program():
	for friend in _friends:
		friend.queue_free()
	_friends = []
	for thing in _things:
		thing.queue_free()
	_things = []
	_time = 0.0
	_phase = 0.0
	_count = 0
	_done = false
	_pull = 0.0
	var how = _how()
	world.life.events.hold(_object, _programs[_program]["name"], "parade" if how == "parade" else "festival")
	if how == "hop":
		for i in 3:
			_friend(i).set_meta("at", 0.0)
	elif how == "beat":
		_thing("beat_ring", Color("ffd24a"))
	elif how == "serve":
		_call_guests()
	actor.visual.stop_emote()
	_say(U.t("%s dimulai!") % U.t(_programs[_program]["name"]))


func _press_program():
	match _how():
		"dance", "parade":
			_program = (_program + 1) % _programs.size()
			_open_program()
		"hop":
			if _done:
				_program = (_program + 1) % _programs.size()
				_open_program()
			elif _pull <= 0.0:
				_pull = 1.0
				world.life.sounds.play_at("bump", actor.global_translation, 0.2)
		"beat":
			var off = abs(fmod(_time + 0.45, 0.9) - 0.45)
			world.life.sounds.play_at("drum", actor.global_translation, 1.0)
			actor.visual._squash_speed = -4.0
			if off < 0.16:
				_count += 1
				_phase = 1.0
			if _count >= 12:
				_say("Irama yang kompak! Hore!")
				_cheer(18.0)
				_program = (_program + 1) % _programs.size()
				_open_program()
		"serve":
			_serve()


func _run_program(delta: float):
	match _how():
		"dance":
			if actor.visual.emote == "":
				actor.visual.play_emote("dance")
			_sit(Vector3(0.0 if not pastimes.second else 1.6, 0.05, 0.6), PI, delta)
		"parade":
			var a = _time * 0.42 + (0.5 if pastimes.second else 0.0)
			actor.global_translation = _object.global_transform.xform(Vector3(cos(a) * 3.3, 0.05, 2.2 + sin(a) * 2.6))
			actor.visual.rotation.y = _object.rotation.y + atan2(sin(a) * 3.3, -cos(a) * 2.6)
			actor.visual.animate(max(delta, 0.0001), 1.6, false, true)
		"beat":
			_phase = max(_phase - delta * 3.0, 0.0)
			var beat = fmod(_time, 0.9) / 0.9
			_things[0].global_translation = _object.global_transform.xform(Vector3(0, 0.08, 1.0))
			_things[0].scale = Vector3.ONE * lerp(2.4, 1.0, beat) * (1.0 + _phase * 0.3)
			_sit(Vector3(0.0 if not pastimes.second else 1.6, 0.05, 1.0), PI, delta)
		"serve":
			_sit(Vector3(0, 0.05, 0.4), PI, delta)
		"hop":
			_hop_along(delta)


## From one flag pole to the other, everyone in a lane of their own.
func _hop_along(delta: float):
	var goal = 12.0
	if _pull > 0.0:
		_pull -= delta * 2.6
		if not _done:
			_phase = min(_phase + delta * 2.6 * 1.25, goal)
	var lift = sin(clamp(_pull, 0.0, 1.0) * PI) * 0.7
	actor.global_translation = _object.global_transform.xform(Vector3(-6.0 + _phase, 0.05 + lift, 4.8 if not pastimes.second else 3.6))
	actor.visual.rotation.y = _object.rotation.y - PI * 0.5
	actor.visual.animate(max(delta, 0.0001), 0.0, false, lift < 0.05)
	for i in _friends.size():
		var friend = _friends[i]
		var at = min(float(friend.get_meta("at")) + delta * (1.05 + 0.13 * i) * clamp(1.0 + (_phase - float(friend.get_meta("at"))) * 0.12, 0.6, 1.4), goal)
		var arrived = at >= goal and float(friend.get_meta("at")) < goal
		friend.set_meta("at", at)
		if arrived and not _done:
			_count += 1
		var hop = abs(sin(_time * 3.4 + i)) * 0.55 if at < goal else 0.0
		friend.global_translation = _object.global_transform.xform(Vector3(-6.0 + at, 0.05 + hop, 2.6 - i * 1.15))
		friend.rotation.y = _object.rotation.y - PI * 0.5
		friend.animate(delta, 0.0, false, true)
	if _phase >= goal and not _done:
		_done = true
		_say(["Juara pertama! Hebat!", "Juara kedua! Keren!", "Juara ketiga! Bagus!", "Sampai di garis akhir! Seru, ya!"][_count])
		actor.visual.play_emote("happy")
		_cheer(18.0)
		world.note_activity("race_done")


func _call_guests():
	_count = 0
	var guests = _nearest(4, 60.0)
	_far = guests
	for i in guests.size():
		var spot = _object.global_transform.xform(Vector3((i - (guests.size() - 1) * 0.5) * 1.7, 0, 3.4))
		guests[i].start("guest", [{"walk": world.npcs.nav.nearest_free(spot, 3, true)}, {"act": "", "seconds": 40.0, "face": _object.global_transform.xform(Vector3(0, 0, 0.4))}])


func _serve():
	while not _far.empty():
		var brain = _far.pop_front()
		if brain.activity == "guest" and brain.character.global_translation.distance_to(_object.global_translation) < 12.0:
			world.npcs.treat(brain, U.pick(world.foods.ids()), actor.global_translation)
			world.life.sounds.play_at("ding", actor.global_translation, 0.4)
			_count += 1
			if _count >= 3:
				_say("Semua tamu senang. Terima kasih!")
			return
	if _time < 3.0:
		_say("Tamunya sedang datang.")
		return
	_program = (_program + 1) % _programs.size()
	_open_program()
