class_name TableCompany
extends Spatial
## Residents who are asked to come and eat along. They sit down on the free
## seats of the table, each with a dish, and go on with their day when the
## player gets up.

## Seats that are left beside that of the player (Pastimes.SEATS), and how high
## the plates stand.
const SEATS = {
	"dining_set": [0.78, [1.02, 0.1, 0], [-1.02, 0.1, 0], [0, 0.1, -1.02]],
	"picnic_table": [0.8, [0.55, 0.45, -0.85], [-0.55, 0.45, -0.85]],
	"parasol_table": [0.79, [-0.95, 0, 0.2], [0, 0, -1.05]],
	"picnic_garden": [0.08, [-1.5, 0.07, 1.5], [1.5, 0.07, 1.2], [-0.95, 0.07, 2.55]],
}
## Standing round a table without chairs, as far from its edge.
const STANDS = 0.62
const MOST = 3
const TOO_LONG = 14.0
## Standing at a table one may walk about a little.
const LEAVES = 3.6
const WORDS = ["Terima kasih sudah mengajak!", "Enak sekali!", "Makan bersama itu seru!", "Mmm, lezat!", "Besok makan bareng lagi, ya!"]

var world
## {"brain", "uid", "seat" in the table's own measures, "owner", "plate", "sits", "time", "from", "far", "next"}
var guests: Array = []
var _said: int = -1


func setup(new_world):
	world = new_world


## The table where this player eats now, or 0.
func table_of(actor):
	var second = actor == world.player2
	var pastimes = world.pastimes2 if second else world.pastimes
	if pastimes.kind == "picnic" and is_instance_valid(pastimes._object) and SEATS.has(pastimes._object.state["item"]):
		return pastimes._object.uid
	var hands = world.hands2 if second else world.hands
	if pastimes.kind != "" or hands == null or world.building:
		return 0
	for guest in guests:
		if guest["owner"] == actor and _stands_at(actor, guest["uid"], LEAVES):
			# As long as somebody keeps one company, also between two bites.
			return guest["uid"]
	if not hands._eating:
		return 0
	for uid in world.tables._spots:
		if _stands_at(actor, uid, 2.6):
			return uid
	return 0


func _stands_at(actor, uid: int, reach: float):
	var object = world.objects.objects.get(uid)
	return object != null and object.translation.distance_to(actor.global_translation) < reach


func can_invite(actor):
	var uid = table_of(actor)
	return uid != 0 and not _free_seats(uid, actor).empty() and _next_guest(uid) != null


func _free_seats(uid: int, actor):
	var object = world.objects.objects[uid]
	var taken = []
	for guest in guests:
		if guest["uid"] == uid:
			taken.append(guest["seat"])
	if taken.size() >= MOST:
		return []
	var inside = object.transform.affine_inverse()
	for who in [world.player, world.player2]:
		if who != null:
			taken.append(inside.xform(who.global_translation))
	var all = []
	if SEATS.has(object.state["item"]):
		for i in range(1, SEATS[object.state["item"]].size()):
			all.append(JsonData.to_vec3(SEATS[object.state["item"]][i]))
	else:
		var half = world.objects.catalog.footprint(object.state["item"]) * 0.5
		var z = half.y + STANDS
		var x = half.x + STANDS
		all = [Vector3(0, 0, -z), Vector3(0, 0, z), Vector3(x, 0, 0), Vector3(-x, 0, 0)]
		if half.x > 1.2:
			all = [Vector3(-0.75, 0, -z), Vector3(0.75, 0, -z), Vector3(x, 0, 0), Vector3(-x, 0, 0), Vector3(-0.75, 0, z), Vector3(0.75, 0, z)]
	var free = []
	for seat in all:
		var good = true
		for other in taken:
			good = good and Vector2(other.x - seat.x, other.z - seat.z).length() > 0.95
		if good:
			free.append(seat)
	return free


func _next_guest(uid: int):
	var at = world.objects.objects[uid].translation
	var best = null
	var least = INF
	for brain in world.npcs.brains:
		if brain.seated or brain.activity in ["pray", "talk", "pose", "match", "table"]:
			continue
		var gap = brain.character.global_translation.distance_to(at)
		if world.npcs.companions.has(brain):
			gap -= 100.0
		elif brain.partner != null or brain.activity in ["sleep", "parade"]:
			gap += 1000.0
		if gap < least:
			least = gap
			best = brain
	return best


## One friend for every press.
func invite(actor):
	if not can_invite(actor):
		return false
	var uid = table_of(actor)
	var object = world.objects.objects[uid]
	var seat = _free_seats(uid, actor)[0]
	var brain = _next_guest(uid)
	if brain.partner != null:
		brain.interrupt()
	var from = brain.character.global_translation
	var place = object.transform.xform(seat * Vector3(1.35, 0, 1.35))
	var walks = world.npcs.call_over(brain, place, guests.size())
	var steps = [{"act": "", "seconds": 100000.0}]
	if walks:
		steps.push_front({"walk": world.npcs.nav.nearest_free(place, 4), "pace": 1.25, "roll": brain.character.global_translation.distance_to(place) > 14.0})
	brain.start("table", steps)
	brain.say(U.pick(["Aku datang!", "Asyik, makan bersama!", "Tunggu aku!"]))
	guests.append({"brain": brain, "uid": uid, "seat": seat, "owner": actor, "plate": null, "sits": false, "time": 0.0, "from": from, "far": not walks, "next": rand_range(3.0, 6.0)})
	world.life.sounds.play_at("ding", actor.global_translation, 0.4)
	world.note_activity("share")
	return true


func _physics_process(delta: float):
	for guest in guests.duplicate():
		_step(guest, delta)


func _step(guest: Dictionary, delta: float):
	var brain = guest["brain"]
	if not is_instance_valid(brain):
		guests.erase(guest)
		return
	var object = world.objects.objects.get(guest["uid"])
	if not guest["sits"] and brain.activity != "table" and not brain.activity in ["pray", "talk"]:
		# Held up on the way: it goes on from there.
		brain.start("table", [{"act": "", "seconds": 100000.0}])
	if object == null or brain.activity != "table" or not _is_wanted(guest):
		_let_go(guest)
		return
	guest["time"] += delta
	var body = brain.character
	var place = object.transform.xform(guest["seat"])
	if not guest["sits"]:
		var near = Vector2(body.global_translation.x - place.x, body.global_translation.z - place.z).length()
		if near < 1.0 or not brain.is_walking() and guest["time"] > 0.6 or guest["time"] > TOO_LONG:
			_sit(guest, object)
		return
	body.global_translation = place
	var look = object.transform.basis.xform(-guest["seat"])
	body.visual.rotation.y = lerp_angle(body.visual.rotation.y, atan2(-look.x, -look.z), 1.0 - exp(-10.0 * delta))
	guest["next"] -= delta
	if guest["next"] <= 0.0:
		guest["next"] = rand_range(6.0, 11.0)
		body.visual.play_emote("happy")
		_say_one(brain)
	elif body.visual.emote == "":
		body.visual.chew()
	body.visual.animate(delta, 0.0, false, true)


## As long as the player sits there, or has not walked away from a table where
## one stands.
func _is_wanted(guest: Dictionary):
	var actor = guest["owner"]
	if not is_instance_valid(actor) or world.building:
		return false
	var pastimes = world.pastimes2 if actor == world.player2 else world.pastimes
	if SEATS.has(world.objects.objects[guest["uid"]].state["item"]):
		return pastimes.kind == "picnic" and is_instance_valid(pastimes._object) and pastimes._object.uid == guest["uid"]
	return pastimes.kind == "" and _stands_at(actor, guest["uid"], LEAVES)


func _sit(guest: Dictionary, object):
	var brain = guest["brain"]
	guest["sits"] = true
	brain.seated = true
	brain.start("table", [{"act": "", "seconds": 100000.0}])
	brain.character.simplified = true
	# From the table when something stands there, else from home.
	var dish = world.tables.pick(guest["uid"])
	if dish == "":
		dish = world.npcs._some_dish()
	if dish == "":
		dish = world.foods.ids()[0]
	var plate = MeshInstance.new()
	plate.mesh = Foods.mesh(dish)
	plate.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
	plate.scale = Vector3.ONE * 0.75
	add_child(plate)
	var kind = object.state["item"]
	var high = SEATS[kind][0] if SEATS.has(kind) else world.tables._places(guest["uid"])[0][1]
	var middle = Vector3(0, 0, 1.4) if kind == "picnic_garden" else Vector3.ZERO
	var half = world.objects.catalog.footprint(kind) * 0.5
	var at = guest["seat"].linear_interpolate(middle, 0.55)
	if not SEATS.has(kind):
		at = Vector3(clamp(guest["seat"].x, -half.x + 0.25, half.x - 0.25), 0, clamp(guest["seat"].z, -half.y + 0.25, half.y - 0.25))
	at.y = high
	plate.global_transform = object.transform * Transform(Basis().scaled(Vector3.ONE * 0.75), at)
	guest["plate"] = plate
	_say_one(brain)


## One after the other, and not the same words twice in a row.
func _say_one(brain):
	for guest in guests:
		if guest["brain"]._speech_left > 0.0:
			return
	_said = (_said + 1) % WORDS.size()
	brain.say(WORDS[_said])


func _let_go(guest: Dictionary):
	guests.erase(guest)
	if guest["plate"] != null:
		guest["plate"].queue_free()
	var brain = guest["brain"]
	var sat = guest["sits"]
	brain.seated = false
	var body = brain.character
	if sat:
		# Up from the seat, to where one can stand.
		var out = body.global_translation
		var object = world.objects.objects.get(guest["uid"])
		if object != null:
			out = object.transform.xform(guest["seat"] * Vector3(1.7, 0, 1.7))
		var spot = world.npcs.nav.nearest_free(out, 5) if world.npcs.nav.covers(out) else out
		if U.fin(spot):
			out = spot
		out.y = max(world.terrain.height_at(out.x, out.z), 0.0) + 0.15
		body.simplified = false
		body.teleport(out, body.visual.rotation.y)
		body.visual.stop_emote()
	if brain.activity == "table":
		brain.interrupt()
		if guest["far"]:
			brain.start("bye", [{"act": "greet", "seconds": 2.5, "say": "Sampai jumpa!"}, {"home": guest["from"]}, {"act": "", "seconds": 1.0}])
		elif sat:
			brain.start("bye", [{"act": "greet", "seconds": 1.8, "say": "Terima kasih, sampai jumpa!"}])
