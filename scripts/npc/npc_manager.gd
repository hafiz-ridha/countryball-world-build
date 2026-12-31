class_name NpcManager
extends Spatial
## Residents of one country world: spawning, choosing activities, talking to
## each other and to the player, simulation detail and save data.

const TALK_RANGE = 3.0
const NAME_RANGE = 7.0
const EMOTE_RANGE = 8.0
const DETAIL_RANGE = 45.0
const CHAT_LINE_SECONDS = 2.4
## Activities that may follow themselves and draw a crowd to one place.
const SHARED = ["sleep", "shelter", "market", "festival", "parade"]
## Outdoor pastimes that a shower or a public event may cut short.
const CASUAL = ["", "sport", "wander", "rest", "nap", "admire", "photo", "visit", "play", "wait", "shop", "feed", "chat"]
const PARADE_PACE = 0.62
const HORN = ["Eh, ada yang lewat!", "Halo, hati-hati ya!", "Tin tin juga!", "Silakan lewat!", "Wah, keren!"]
const CHEESE = ["Senyum!", "Satu, dua, tiga!", "Foto dulu di sini!", "Bagus sekali!"]

const BODY = preload("res://scenes/characters/countryball.tscn")

var nav
## The TrafficManager, for the gates at level crossings.
var traffic
## What there is to eat in this country.
var foods
var objects
var brains: Array = []
## Resident the player could talk to right now, or null.
var nearby
## The second player, when there is one.
var visitors = []
var _offers = {}
var _data = {}
var _player
var _camera_rig
var _nav_dirty = true
var _detail_range = 28.0 if GameInput.is_console() else DETAIL_RANGE
var _greeting = false
var _life
var _schedule = {}
var _flash
var _flash_left: float = 0.0


func setup(config: Dictionary, world_objects, player, camera_rig):
	objects = world_objects
	_player = player
	_camera_rig = camera_rig
	nav = NavGrid.new(objects.build_area)
	_data = JsonData.load_dict(config["npcs"])
	var flag = load(config["flag"])
	# A quiet town has half of its residents out of doors.
	var people = _data["npcs"]
	if SaveManager.load_settings().get("density", "normal") == "low":
		people = U.slice(people, 0, U.maxi(int(people.size() / 2), 3))
	for profile in people:
		var body = BODY.instance()
		body.name = profile["id"]
		add_child(body)
		body.visual.set_flag(flag)
		body.can_roll = config.get("rolls", true)
		body.water_level = config["water_level"]
		var brain = NpcBrain.new()
		add_child(brain)
		brain.setup(profile, body, self)
		brains.append(brain)
	objects.connect("changed", self, "_fn_npc_manager0")
	player.visual.connect("emote_started", self, "_on_player_emote")


## Ties residents to time, weather, animals and events.
func join_life(life, schedule: Dictionary):
	_life = life
	_schedule = schedule
	life.clock.connect("period_changed", self, "_fn_npc_manager1")
	life.weather.connect("changed", self, "_fn_npc_manager2", [life])
	life.events.connect("started", self, "_fn_npc_manager3")
	life.events.connect("ended", self, "_fn_npc_manager4")


## Something extra to wear: a parasol in the rain, a pennant in the parade.
func dress(brain):
	if _life == null:
		return
	if _life.weather.is_raining():
		brain.dress([{"type": "payung", "color": ["#d8473b", "#3f7fbf", "#e2a93b", "#4f9a63", "#a45fb0"][brains.find(brain) % 5]}])
	else:
		brain.dress([{"type": "umbul", "color": _data["pennant"]}] if brain.activity == "parade" else [])


## What this resident feels like doing now: kind -> weight.
func _wishes(brain):
	var wishes: Dictionary = (brain.profile["likes"]).duplicate()
	if objects.landmarks != null and objects.landmarks.uid != 0:
		wishes["photo"] = 1.1
	if _life == null:
		return wishes
	var changes: Dictionary = _schedule.get(_life.clock.period(), {})
	for kind in changes:
		if typeof(changes[kind]) == TYPE_DICTIONARY:
			wishes[kind] = float(wishes.get(kind, 0.0)) + float(changes[kind]["add"])
		else:
			wishes[kind] = float(wishes.get(kind, 0.0)) * float(changes[kind])
	var event = _life.events.current
	if _life.weather.is_raining():
		for kind in wishes:
			if kind != "sleep":
				wishes[kind] = float(wishes[kind]) * 0.08
		wishes["shelter"] = 5.0
	elif not event.empty():
		for kind in wishes:
			wishes[kind] = float(wishes[kind]) * 0.1 if kind != "sleep" else 0.0
		wishes[event["activity"]] = 9.0
	return wishes


## Words that describe this moment, for lines with a condition.
func _moments():
	if _life == null:
		return ["sunny", "day"]
	var result = [_life.weather.kind, _life.clock.period()]
	if not _life.events.current.empty():
		result.append(_life.events.current["id"])
	return result


## Puts residents where the save left them, or at their usual spots.
func load_from(entries):
	_refresh_nav()
	var saved = {}
	if typeof(entries) == TYPE_ARRAY:
		for entry in entries:
			if typeof(entry) == TYPE_DICTIONARY:
				saved[(entry).get("id")] = (entry).get("position")
	for brain in brains:
		brain.interrupt()
		var home = JsonData.to_vec3(brain.profile["spawn"])
		var at = nav.nearest_free(JsonData.to_vec3(saved.get(brain.profile["id"]), home), 12)
		brain.character.respawn_point = home
		brain.character.teleport((at if U.fin(at) else home) + Vector3.UP * 0.1, randf() * TAU)


func to_save():
	var result = []
	for brain in brains:
		result.append({"id": brain.profile["id"], "position": JsonData.from_vec3(brain.character.global_translation)})
	return result


## Draws a wish first and plans only that one: planning all of them would make
## a handheld stumble each time a resident is done with something.
func choose_activity(brain):
	var likes = _wishes(brain)
	var last = brain.get_meta("last_activity", "")
	while not likes.empty():
		var total: float = 0.0
		for kind in likes:
			total += max(float(likes[kind]), 0.0)
		if total <= 0.0:
			return
		var roll = randf() * total
		var wish = ""
		for kind in likes:
			roll -= max(float(likes[kind]), 0.0)
			if roll <= 0.0 and float(likes[kind]) > 0.0:
				wish = kind
				break
		if wish == "":
			return
		var plan = {}
		if wish != last or wish in SHARED:
			plan = _plan(wish, brain)
		if plan.empty():
			likes.erase(wish)
			continue
		brain.set_meta("last_activity", wish)
		brain.start(wish, U.copy(plan["steps"]))
		if brain.activity == "":
			return  # no route after all
		brain.claimed_uid = plan.get("uid", 0)
		if plan.has("partner"):
			_pair(brain, plan["partner"])
		return


## The visitor has reached the partner: alternate the lines of one exchange.
func begin_chat(visitor, host):
	if host.partner != visitor:
		visitor.interrupt()
		return
	var now = _moments()
	var exchange: Array = U.pick(U.filter((_data["chat"]), Cb.new(self, "_fn_npc_manager5", [now])))
	var pause = CHAT_LINE_SECONDS
	var a = visitor.character.global_translation
	var b = host.character.global_translation
	visitor._steps = U.copy([
		{"act": "greet", "seconds": pause, "face": b, "say": exchange[0]},
		{"act": "", "seconds": pause, "face": b},
		{"act": "happy", "seconds": 1.2, "face": b},
	])
	host._steps = U.copy([
		{"act": "", "seconds": pause, "face": a},
		{"act": "greet", "seconds": pause, "face": a, "say": exchange[1]},
		{"act": "happy", "seconds": 1.2, "face": a},
	])
	host._next_step()
	visitor._next_step()


## The player greets the nearby resident. False when nobody is close.
func greet_nearby(who = null):
	who = who if who != null else _player
	nearby = resident_near(who)
	if nearby == null:
		return false
	var face = who.global_translation
	var about_now = []
	for moment in _moments():
		about_now.append_array(_data["moments"].get(moment, []))
	nearby.start("talk", [{"act": "greet", "seconds": 3.2, "face": face, "say": nearby.next_line(about_now)}])
	who.face_towards(nearby.character.global_translation)
	_greeting = true
	who.visual.play_emote("greet")
	_greeting = false
	return true


## Whoever stands near a horn looks up, and those in front hop aside.
func hear_horn(at: Vector3):
	var said = 0
	for brain in brains:
		var here = brain.character.global_translation
		if here.distance_to(at) > 11.0 or brain.activity in ["sleep", "chat", "parade", "festival", "look"]:
			continue
		var steps = [{"act": "greet", "seconds": 1.6, "face": at, "say": U.pick(HORN) if said < 2 else ""}]
		said += 1
		if here.distance_to(at) < 5.0:
			var away = here - at
			away.y = 0.0
			var aside = nav.nearest_free(here + away.normalized() * 2.5, 4, true)
			if U.fin(aside):
				steps.push_front({"walk": aside})
		brain.start("look", steps)


## Traffic is waiting for this character. Residents step aside; the player and
## anyone already walking are left alone: a walk that is started again every
## frame never gets anywhere.
func clear_the_road(character, vehicle):
	for brain in brains:
		if brain.character == character and not brain.is_walking():
			# Away from the vehicle, which may well be blocking the nearest kerb.
			var away = character.global_translation - vehicle.global_translation
			away.y = 0.0
			var aside = nav.nearest_free(character.global_translation + away.normalized() * rand_range(0.0, 3.0), 6, true)
			if U.fin(aside):
				brain.start("wander", [{"walk": aside}])


## A closed gate between here and there.
func gate_ahead(from: Vector3, to: Vector3):
	return traffic != null and traffic.gate_between(from, to)


## Sideways push that lets characters pass each other.
func avoidance(brain, direction: Vector3):
	var push = Vector3.ZERO
	var here = brain.character.global_translation
	var others: Array = [_player] + visitors
	for other in brains:
		if other != brain:
			others.append(other.character)
	for other in others:
		var offset = here - other.global_translation
		offset.y = 0.0
		var distance = offset.length()
		if distance < 2.0 and distance > 0.01 and direction.dot(offset) < 0.0:
			var strength = 1.0 - distance / 2.0
			push += (offset / distance + direction.cross(Vector3.UP) * 1.4) * strength
	if _life != null:
		for animal in _life.animals.animals:
			var offset = here - animal.global_translation
			offset.y = 0.0
			var distance = offset.length()
			var room = animal.radius() + 1.5
			if distance < room and distance > 0.01 and direction.dot(offset) < 0.0:
				push += (offset / distance + direction.cross(Vector3.UP) * 1.4) * (1.0 - distance / room) * 1.3
	return push


func _physics_process(_delta: float):
	if _nav_dirty:
		_refresh_nav()
		for brain in brains:
			brain.on_world_changed()
			_free_resident(brain)
	_find_nearby()
	var eye = _camera_rig.global_translation
	for brain in brains:
		var body = brain.character
		var far = body.global_translation.distance_to(eye) > _detail_range
		body.simplified = far
		brain.show_name(body.global_translation.distance_to(_player.global_translation) < NAME_RANGE)


func refresh_nav_if_needed():
	if _nav_dirty:
		nav.rebuild(objects)


## Activity -> uids of what offers it.
func _list_offers():
	_offers = {"": []}
	for uid in objects.objects:
		var kind = objects.catalog.items[objects.objects[uid].state["item"]].get("activity", "")
		if kind != "":
			if not _offers.has(kind):
				_offers[kind] = []
			_offers[kind].append(uid)


func _refresh_nav():
	_nav_dirty = false
	_offers = {}
	nav.rebuild(objects)


## Something was built on top of this resident: hop to the nearest open spot.
func _free_resident(brain):
	var here = brain.character.global_translation
	if here.y > 1.5 or nav.is_free(here) or not objects.build_area.has_point(Vector2(here.x, here.z)):
		return
	var at = nav.nearest_free(here, 12)
	if U.fin(at) and at.distance_to(here) > 0.8:
		brain.character.teleport(at + Vector3.UP * 0.1, brain.character.visual.rotation.y)
		brain.interrupt()


func resident_near(who):
	var found = null
	var best = TALK_RANGE
	for brain in brains:
		var distance = brain.character.global_translation.distance_to(who.global_translation)
		if distance < best:
			best = distance
			found = brain
	return found


func _find_nearby():
	nearby = resident_near(_player)


func _on_player_emote(emote: String):
	if _greeting:
		return
	var at = _player.global_translation
	for brain in brains:
		if brain.character.global_translation.distance_to(at) > EMOTE_RANGE:
			continue
		match emote:
			"sad":
				var side = (brain.character.global_translation - at).normalized() * 1.7
				brain.start("comfort", [
					{"walk": at + side},
					{"act": "happy", "seconds": 2.5, "face": at, "say": U.pick((_data["comfort"]))},
				])
			"sleep":
				brain.start("hush", [{"act": "", "seconds": 2.5, "face": at, "say": U.pick((_data["hush"]))}])
			_:
				brain.start("copy", [{"act": emote, "seconds": 4.0 if emote == "dance" else 2.0, "face": at}])


func _pair(visitor, host):
	host.start("chat", [{"act": "", "seconds": 25.0, "face": visitor.character.global_translation}])
	host.partner = visitor
	visitor.partner = host


## Steps for an activity, or an empty dictionary when it is not possible now.
func _plan(kind: String, brain):
	var here = brain.character.global_translation
	match kind:
		"wander":
			var goal = _random_point(here, 14.0)
			return {"steps": [{"walk": goal}, {"act": "", "seconds": rand_range(1.0, 3.0)}]} if U.fin(goal) else {}
		"play":
			var steps = []
			var from = here
			for i in 3:
				from = _random_point(from, 9.0)
				if not U.fin(from):
					return {}
				steps.append({"walk": from, "roll": true})
			steps.append({"act": "happy", "seconds": 2.0})
			return {"steps": steps}
		"chat":
			var hosts: Array = []
			for other in brains:
				if other != brain and other.is_available() and not nav.is_road(other.character.global_translation) and other.character.global_translation.distance_to(here) < 30.0:
					hosts.append(other)
			if hosts.empty():
				return {}
			var host = U.pick(hosts)
			var there = host.character.global_translation
			var beside = nav.nearest_free(there + there.direction_to(here) * 2.0, 2, true)
			return {"steps": [{"walk": beside}, {"chat": host}], "partner": host} if U.fin(beside) else {}
		"feed":
			var animal = _hungry_animal(here)
			if animal == null:
				return {}
			var at = animal.global_translation
			var beside = nav.nearest_free(at + at.direction_to(here) * (animal.radius() + 1.2), 2, true)
			return {"steps": [{"walk": beside}, {"act": "happy", "seconds": 3.0, "face": at, "say": animal.type["call"]}]} \
					if U.fin(beside) else {}
		"photo":
			return _plan_photo(brain)
		"parade":
			return _plan_parade(brain)
		"festival":
			return _plan_festival(brain)
		"sleep", "shelter", "market":
			return _plan_shared(kind, brain)
		_:
			return _plan_visit(kind, brain)


## A dish to carry, or nothing.
func _some_dish():
	return U.pick(foods.ids()) if foods != null and not foods.ids().empty() else ""


## Someone hands this resident something to eat.
func treat(brain, dish: String, from: Vector3):
	var name_now = U.t(foods.of(dish)["name"])
	brain.start("talk", [{"act": "happy", "seconds": 1.8, "face": from, "food": dish, "say": U.t(U.pick(["Terima kasih! %s, kesukaanku!", "Wah, %s! Terima kasih!", "%s! Enak sekali!"])) % name_now},
			{"act": "eat", "seconds": 5.0, "face": from, "food": dish}, {"act": "happy", "seconds": 1.5, "face": from}])


## Takes something from a stall to a seat nearby, or eats it on the spot.
func _meal_steps(brain, spot: Vector3, face: Vector3):
	var dish = _some_dish()
	if dish == "":
		return []
	var steps = []
	var best = 20.0
	var seat = null
	for uid in _offers.get("rest", []):
		if objects.objects.has(uid):
			var gap = objects.objects[uid].global_translation.distance_to(spot)
			if gap < best:
				best = gap
				seat = objects.objects[uid]
	if seat != null:
		var out = seat.global_transform.basis.z
		var there = nav.nearest_free(seat.global_translation + out * (objects.catalog.footprint(seat.state["item"]).y * 0.5 + 0.9), 2, true)
		if U.fin(there):
			steps.append({"walk": there, "food": dish, "pace": 0.8})
			face = there + out * 5.0
	steps.append({"act": "eat", "seconds": rand_range(5.0, 8.0), "face": face, "food": dish, "say": U.pick(["Selamat makan!", "Nyam nyam!", "Enak!", ""])})
	return steps


func _hungry_animal(here: Vector3):
	if _life == null:
		return null
	for animal in _life.animals.animals:
		if animal.state in ["idle", "eat", "walk"] and animal.global_translation.distance_to(here) < 30.0 \
				and not nav.is_road(animal.global_translation):
			return animal
	return null


## Everyone walks the same ring around the venue, evenly spaced, in step.
func _plan_parade(brain):
	var venue = _life.events.venue if _life != null else null
	if venue == null:
		return {}
	var CORNERS: int = 10
	var middle = venue.global_translation
	var radius = objects.catalog.footprint(venue.state["item"]).length() * 0.5 + 2.2
	var ring: Array = []
	for i in CORNERS:
		var a = TAU * i / CORNERS
		var at = nav.nearest_free(middle + Vector3(cos(a), 0, sin(a)) * radius, 2, true)
		if U.fin(at):
			ring.append(at)
	if ring.size() < 6:
		return {}
	var first = brains.find(brain) * 2
	var steps = [{"walk": ring[first % ring.size()]}, {"act": "", "seconds": 1.0, "face": middle}]
	for i in range(1, ring.size() + 1):
		steps.append({"walk": ring[(first + i) % ring.size()], "pace": PARADE_PACE})
	steps.append({"act": "dance", "seconds": 4.0, "say": U.pick((_data["cheers"]))})
	return {"steps": steps}


## A picture with the landmark, taken from a few steps in front of it.
func _plan_photo(brain):
	var mark = objects.objects.get(objects.landmarks.uid)
	if mark == null:
		return {}
	var size = objects.catalog.footprint(mark.state["item"])
	var spot = nav.nearest_free(mark.global_transform.xform(Vector3(rand_range(-0.4, 0.4) * size.x, 0, size.y * 0.5 + rand_range(1.6, 4.0))), 4, true)
	if not U.fin(spot):
		return {}
	var out = spot + mark.global_transform.basis.z * 6.0
	return {"steps": [{"walk": spot}, {"act": "happy", "seconds": 2.0, "face": mark.global_translation, "say": U.pick(CHEESE) if randf() < 0.6 else ""},
			{"act": "greet", "seconds": 2.6, "face": out, "flash": true}]}


func _plan_festival(brain):
	var venue = _life.events.venue if _life != null else null
	if venue == null:
		return {}
	var reach = objects.catalog.footprint(venue.state["item"]).y * 0.5
	var row = brains.find(brain)
	var offset = Vector3((row % 3 - 1) * 2.0 + rand_range(-0.5, 0.5), 0, reach + 1.8 + (row / 3) * 2.0)
	var spot = nav.nearest_free(venue.global_transform.xform(offset), 2, true)
	if not U.fin(spot):
		return {}
	var act: String = U.pick(["dance", "dance", "happy", "greet"])
	return {"steps": [{"walk": spot}, {"act": act, "seconds": 4.2 if act == "dance" else 2.6, "face": venue.global_translation,
			"say": U.pick((_data["cheers"])) if randf() < 0.35 else ""},
			{"act": "", "seconds": rand_range(0.5, 2.0), "face": venue.global_translation}]}


## Several residents may use the same object, side by side.
func _plan_shared(kind: String, brain):
	var here = brain.character.global_translation
	var order = brains.find(brain)
	var choices = []
	for object in objects.objects.values():
		var item: Dictionary = objects.catalog.items[object.state["item"]]
		var fits = false
		match kind:
			"sleep": fits = item.get("activity", "") in ["visit", "nap"]
			"shelter": fits = item.get("shelter", false)
			"market": fits = item.get("activity", "") == "market"
		if fits:
			choices.append([object.global_translation.distance_to(here) + (randf() * 25.0 if kind == "market" else 0.0), object])
	if choices.empty():
		return {}
	choices.sort_custom(self, "_fn_npc_manager6")
	var target = choices[0][1]
	var front = target.global_transform.basis.z
	var size = objects.catalog.footprint(target.state["item"])
	var slot = (order - (brains.size() - 1) * 0.5) * min(1.5, max(size.x, 4.0) / brains.size())
	var spot = nav.nearest_free(target.global_translation + front * (size.y * 0.5 + 0.9) + target.global_transform.basis.x * slot, 2, true)
	if not U.fin(spot):
		return {}
	var act = {"act": "", "seconds": rand_range(4.0, 7.0), "face": target.global_translation}
	match kind:
		"sleep":
			act["act"] = "sleep"
			act["seconds"] = rand_range(25.0, 40.0)
			act["face"] = spot + front * 5.0
		"shelter":
			act["seconds"] = rand_range(9.0, 15.0)
			act["face"] = spot + front * 5.0
			act["say"] = U.pick((_data["shelter"])) if randf() < 0.6 else ""
		"market":
			act["say"] = U.pick((_data["market"]))
	return {"steps": [{"walk": spot}, act]}


## Go to a placed object whose catalog entry offers this activity.
func _plan_visit(kind: String, brain):
	var taken = {}
	for other in brains:
		if other != brain:
			taken[other.claimed_uid] = true
	var choices = []
	if _offers.empty():
		_list_offers()
	for uid in _offers.get(kind, []):
		if objects.objects.has(uid) and not taken.has(uid):
			choices.append(objects.objects[uid])
	if choices.empty():
		return {}
	# Of three places that come to mind the closest: life stays in the quarter.
	var target = U.pick(choices)
	var here = brain.character.global_translation
	for i in 2:
		var other = U.pick(choices)
		if other.global_translation.distance_squared_to(here) < target.global_translation.distance_squared_to(here):
			target = other
	var front = target.global_transform.basis.z
	var reach = objects.catalog.footprint(target.state["item"]).y * 0.5 + 0.9
	var offset = front * reach
	var item: Dictionary = objects.catalog.items[target.state["item"]]
	if item.has("spot"):
		offset = target.global_transform.basis.xform(Vector3(item["spot"][0], 0, item["spot"][1]))
	var spot = nav.nearest_free(target.global_translation + offset, 2, true)
	if not U.fin(spot):
		return {}
	var act = {"act": "", "seconds": rand_range(4.0, 8.0), "face": target.global_translation}
	match kind:
		"rest":
			act["face"] = spot + front * 5.0
		"nap":
			act["act"] = "sleep"
			act["seconds"] = rand_range(9.0, 16.0)
			act["face"] = spot + front * 5.0
		"shop":
			act["say"] = U.pick((_data["shop"]))
		"visit":
			act["act"] = "greet"
			act["say"] = _data["knock"]
			act["seconds"] = 3.5
		"wait":
			act["face"] = spot + front * 5.0
			act["seconds"] = rand_range(6.0, 12.0)
			act["say"] = U.pick((_data["wait_train" if item.has("station") else "wait_bus"]))
		"admire":
			act["act"] = "happy"
		"sport":
			return _plan_sport(target)
	var steps = [{"walk": spot}, act]
	if item.get("fun", "") == "eat" and kind == "shop" and randf() < 0.7:
		steps += _meal_steps(brain, spot, spot + front * 5.0)
	elif item.get("fun", "") in ["picnic", "sit"] and randf() < 0.45 and _some_dish() != "":
		act["act"] = "eat"
		act["food"] = _some_dish()
	return {"steps": steps, "uid": target.uid}


## A few runs across the court with a cheer in between.
func _plan_sport(court):
	var half = objects.catalog.footprint(court.state["item"]) * 0.5
	var steps = []
	for i in 4:
		var spot = nav.nearest_free(court.global_transform.xform(Vector3(rand_range(-half.x, half.x) * 0.7, 0, rand_range(-half.y, half.y) * 0.7)), 3, true)
		if U.fin(spot):
			steps.append({"walk": spot, "roll": i % 2 == 1})
			steps.append({"act": "happy" if i % 2 else "", "seconds": 1.2, "face": court.global_translation})
	return {"steps": steps, "uid": court.uid} if steps.size() >= 4 else {}


func _random_point(near: Vector3, radius: float):
	for attempt in 8:
		var point = near + Vector3(rand_range(-radius, radius), 0.0, rand_range(-radius, radius))
		if nav.is_free(point) and not nav.is_road(point) and point.distance_to(near) > 3.0:
			return point
	return Vector3.INF


func _fn_npc_manager0():
	_nav_dirty = true


func _fn_npc_manager1(period):
	for brain in brains:
		if (brain.activity == "sleep") != (period == "night") and brain.activity in CASUAL + (["sleep"] ):
			brain.interrupt()


func _fn_npc_manager2(_kind, life):
	for brain in brains:
		if life.weather.is_raining() and brain.activity in CASUAL + SHARED and brain.activity != "sleep" \
				or brain.activity == "shelter":
			brain.interrupt()
		dress(brain)


func _fn_npc_manager3(_event):
	for brain in brains:
		if brain.activity in CASUAL + (["sleep"] ):
			brain.interrupt()


func _fn_npc_manager4(event):
	for brain in brains:
		if brain.activity == event["activity"]:
			brain.interrupt()


func _fn_npc_manager5(lines, now):
	return lines.size() < 3 or lines[2] in now


func _fn_npc_manager6(a, b):
	return a[0] < b[0]


## The light of a small camera.
func flash(body):
	if _flash == null:
		_flash = MeshInstance.new()
		_flash.mesh = QuadMesh.new()
		_flash.mesh.size = Vector2(0.9, 0.9)
		var material = SpatialMaterial.new()
		material.flags_unshaded = true
		material.params_billboard_mode = SpatialMaterial.BILLBOARD_ENABLED
		material.albedo_color = Color(1.0, 1.0, 0.92)
		_flash.material_override = material
		_flash.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		add_child(_flash)
	_flash.visible = true
	_flash_left = 0.12
	var yaw = body.visual.rotation.y
	_flash.global_translation = body.global_translation + Vector3(-sin(yaw) * 1.6, 1.3, -cos(yaw) * 1.6)
	if _life != null:
		_life.sounds.play_at("shutter", _flash.global_translation, 0.5)


func _process(delta: float):
	if _flash != null and _flash.visible:
		_flash_left -= delta
		_flash.scale = Vector3.ONE * max(_flash_left / 0.12, 0.05)
		_flash.visible = _flash_left > 0.0
