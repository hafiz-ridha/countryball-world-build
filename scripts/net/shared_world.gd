class_name SharedWorld
extends Node
## Two consoles in one world. The host owns it: every change goes through the
## host, who checks it and keeps it in its own save. Both see the ball of the
## other, what it rides and what it builds. Residents, traffic and animals
## live on each console by themselves; hour, weather and beds are the host's.

const RATE = 0.066
const SKY_RATE = 2.0
## What the guest builds has numbers of its own, so that both can build at once.
const GUEST_UIDS = 1000000

var world
var is_host = false
## The ball of the other one, or null while nobody is here.
var friend
## Someone knocks and waits for the answer of the host.
var knocking = false
## How the other one is called; checked, as it comes from outside.
var friend_name = ""
var _tag
## The guest was let in and is opening this world.
var _coming = false

var _goal = {}
var _things = []
var _things_are = ""
var _busy = 0
var _beast
var _busy_was = 0
var _tell_in: float = 0.0
var _sky_in: float = 0.0
## Guest: changes on their way to the host, by uid.
var _pending = {}
var _look_sent = ""
var _friend_look = {}
var _wave_in: float = 0.0


func setup(new_world, host: bool):
	world = new_world
	is_host = host
	pause_mode = Node.PAUSE_MODE_PROCESS
	world.objects.connect("took", self, "_on_took")
	Link.connect("lost", self, "_on_lost")
	if not host:
		_welcome(St.visiting.get("host_look", {}))
		Link.both_open = true
		Link.tell("here", _look())
	else:
		Link.card = {"id": str(OS.get_ticks_usec()) + str(randi()), "host": ProfileScreen.own(), "name": world.world_name, "country": world.config["id"], "version": Link.version()}


func _exit_tree():
	Link.tell("bye")
	Link.close()


## All the guest needs to open the same world.
func snapshot():
	var objects = []
	for uid in world.objects.objects:
		if uid != world.landmarks.uid:
			objects.append([uid, world.objects.objects[uid].state])
	var at = world.player.global_translation
	return {"country": world.config["id"], "name": world.world_name, "objects": objects, "landmark": world.landmarks.to_save(), "landmark_uid": world.landmarks.uid,
			"zones": world.zones.list, "gardens": world.gardens, "tables": world.tables.tables, "npcs": world.npcs.to_save(), "life": world.life.to_save(), "host_look": _look(),
			"at": [at.x, at.y, at.z]}


## What came with "world" from the host, or {} when it makes no sense.
static func sane(data):
	if typeof(data) != TYPE_DICTIONARY or typeof(data.get("objects")) != TYPE_ARRAY or typeof(data.get("country")) != TYPE_STRING:
		return {}
	for country in Countries.all():
		if country["id"] == data["country"]:
			return data
	return {}


func let_in(yes: bool):
	if not knocking:
		return
	knocking = false
	if yes:
		_coming = true
		Link.tell("world", snapshot())
		Link.opening = true
	else:
		Link.tell("no")
		Link.drop()


func uses(uid: int):
	return _busy != 0 and _busy == uid


func _process(delta: float):
	for message in Link.take():
		_hear(message[0], message[1])
		if not is_inside_tree():
			return
	_show_friend(delta)
	if friend == null or not Link.connected:
		return
	_wave_in -= delta
	_tell_in -= delta
	if _tell_in <= 0.0:
		_tell_in = RATE
		Link.tell("me", _me())
		var look = _look()
		var words = JSON.print(look)
		if words != _look_sent:
			_look_sent = words
			Link.tell("look", look)
	if is_host:
		_sky_in -= delta
		if _sky_in <= 0.0:
			_sky_in = SKY_RATE
			var clock = world.life.clock
			Link.tell("sky", [clock.day, clock.hour, clock.running, world.life.weather.kind])


func _hear(kind: String, data):
	match kind:
		"hello":
			if is_host and friend == null:
				if typeof(data) != TYPE_ARRAY or data.size() != 2 or typeof(data[0]) != TYPE_STRING or data[0] != Link.version():
					Link.tell("old")
					Link.drop()
				else:
					friend_name = _named(data[1])
					knocking = true
					world.hud.show_knock()
		"here":
			if is_host and _coming and friend == null:
				_coming = false
				Link.both_open = true
				_welcome(data)
				world.hud.toast(U.t("%s datang berkunjung. Selamat bermain bersama!") % friend_name, false)
		"me":
			_take_me(data)
		"look":
			_dress(data)
		"edit":
			if is_host and friend != null:
				_check(data)
			elif not is_host:
				_follow(data, false)
		"truth":
			if not is_host:
				_follow(data, true)
		"sky":
			if not is_host and typeof(data) == TYPE_ARRAY and data.size() == 4 and _number(data[0]) and _number(data[1]):
				_sky(data)
		"table":
			world.tables.hear(data)
		"litter":
			world.tables.hear_litter(data)
		"garden":
			if typeof(data) == TYPE_ARRAY and data.size() == 3 and typeof(data[0]) == TYPE_STRING and _number(data[1]) and _number(data[2]):
				world.gardens[data[0]] = [U.clampi(int(data[1]), 0, 3), clamp(data[2], 0.0, 60.0)]
				world._beds_in = 0.0
		"zones":
			world.zones.load_from(data)
		"burst":
			if typeof(data) == TYPE_VECTOR3 and not world.life.quiet:
				world.life.events.launch_from(data)
		"wave":
			if friend != null:
				friend.visual.play_emote("greet")
				world.hud.toast(U.t("%s menyapa!") % friend_name, false)
				world.life.sounds.play_at("ding", friend.global_translation, 0.5)
		"push":
			if friend != null and typeof(data) == TYPE_VECTOR3 and U.fin(data) and not world.pastimes.holds():
				world.player.be_bumped(Vector3(data.x, 0, data.z).normalized(), 1.0, friend)
				world.life.sounds.play_at("bump", world.player.global_translation, 0.5)
		"no":
			Link.close()
			_leave("Belum boleh berkunjung sekarang.")
		"bye":
			_on_lost(U.t("%s sudah pulang.") % friend_name if is_host else "Tuan rumah menutup dunianya.")


# --- The other ball --------------------------------------------------------------

func _look():
	var look = world.look_of().duplicate(true)
	look["profile"] = ProfileScreen.own()
	return look


func _welcome(look):
	friend = preload("res://scenes/characters/countryball.tscn").instance()
	friend.name = "Friend"
	world.add_child(friend)
	friend.visual.set_flag(load(world.config["flag"]))
	friend.can_roll = world.player.can_roll
	_tag = Label3D.new()
	_tag.font = U.font(30, 3)
	_tag.pixel_size = 0.0075
	_tag.modulate = UiTheme.CREAM
	_tag.outline_modulate = UiTheme.INK
	_tag.billboard = SpatialMaterial.BILLBOARD_ENABLED
	_tag.translation.y = 2.0
	friend.add_child(_tag)
	# It goes where the other console says.
	friend.simplified = true
	friend.teleport(world.player.global_translation + Vector3(1.6, 0, 0.6))
	_goal = {"at": friend.global_translation, "yaw": 0.0, "speed": 0.0, "rolls": false, "grounded": true, "emote": "", "count": 0, "size": 1.0, "seen": true, "things": []}
	_dress(look)
	world.gather()


func _dress(look):
	if friend == null or typeof(look) != TYPE_DICTIONARY:
		return
	friend_name = _named(look.get("profile"))
	_tag.text = friend_name
	_friend_look = AvatarLibrary.fitting(AvatarLibrary.sanitize(look), world.player.can_roll)
	AvatarLibrary.apply(friend.visual, _friend_look)


## Where I am and what I ride.
func _me():
	var who = world.player
	var visual = who.visual
	var p = world.pastimes
	var things = []
	var busy = 0
	var size = 1.0
	if p.kind == "drive" and p.ride != null and is_instance_valid(p._object):
		busy = p.ride.uid
		size = Ride.SCALE
		things.append(["item", p._object.state["item"], int(p._object.state["color"]), p.ride.global_transform])
	elif Flight.WORDS.has(p.kind) and p.flight.node != null and is_instance_valid(p._object):
		busy = p._object.uid
		size = Ride.SCALE
		var tint = int(p._object.state["color"])
		if p.kind == "fly":
			things.append(["helicopter_body", "helipad", tint, p.flight.node.global_transform])
			things.append(["helicopter_rotor", "helipad", tint, p.flight._rotor.global_transform])
			things.append(["helipad_ground", "helipad", tint, p._object.global_transform])
		else:
			things.append(["plane", "", 0, p.flight.node.global_transform * Transform(U.scale_basis(Vector3.ONE * Flight.PLANE_SIZE), Vector3.ZERO)])
	elif p.kind == "boat" and p.transit._is_there():
		size = Ride.SCALE
		things.append(["boat", "", world.life.scenery.boats.find(p.transit._vehicle), p.transit._vehicle["body"].global_transform])
	elif p.kind == "saddle" and is_instance_valid(p.saddle.beast):
		size = Ride.SCALE
		things.append(["beast", "", world.life.animals.animals.find(p.saddle.beast), Transform(Basis(Vector3.UP, p.saddle.beast.rotation.y), p.saddle.beast.global_translation)])
	elif p.kind == "train" and p.transit._is_there():
		size = Ride.SCALE
		things.append(["train", "", 0, p.transit._vehicle._cars[0].global_transform])
	elif p.kind != "" and is_instance_valid(p._object) and p.uses(p._object.uid):
		busy = p._object.uid
	var flat = Vector2(who.velocity.x, who.velocity.z).length()
	return [who.global_translation, visual.rotation.y, flat, who.wants_roll and who.can_roll, who.simplified or who._air_time < 0.12, visual.emote, _emotes, size, visual.visible or p.flight.inside and p.kind == "fly", busy, things]


var _emotes = 0
var _emote_was = ""


func _take_me(data):
	if friend == null or typeof(data) != TYPE_ARRAY or data.size() != 11 or typeof(data[0]) != TYPE_VECTOR3 or not U.fin(data[0]) or data[0].length() > 2000.0 \
			or not _number(data[1]) or not _number(data[2]) or typeof(data[5]) != TYPE_STRING or not _number(data[6]) or not _number(data[7]) or not _number(data[9]) or typeof(data[10]) != TYPE_ARRAY:
		return
	if data[5] != "" and (data[6] != _goal["count"] or data[5] != _goal["emote"]):
		if data[5] == "eat":
			friend.visual.chew()
		else:
			friend.visual.play_emote(data[5])
	elif data[5] == "" and _goal["emote"] != "":
		friend.visual.stop_emote()
	_goal = {"at": data[0], "yaw": float(data[1]), "speed": clamp(data[2], 0.0, 20.0), "rolls": data[3] == true, "grounded": data[4] == true, "emote": data[5], "count": data[6],
			"size": clamp(data[7], 0.3, 1.0), "seen": data[8] == true, "things": data[10]}
	_busy = int(data[9])
	if _busy != _busy_was:
		for pair in [[_busy_was, false], [_busy, true]]:
			var object = world.objects.objects.get(pair[0])
			if object != null and (not pair[1] or not _goal["things"].empty()):
				world.objects.lift(pair[0], pair[1])
		_busy_was = _busy
	_show_things()


func _show_friend(delta: float):
	if world.player.visual.emote != _emote_was:
		_emote_was = world.player.visual.emote
		_emotes += 1
	if friend == null:
		return
	var at = friend.global_translation
	var to = _goal["at"]
	var step = 1.0 - exp(-14.0 * delta)
	friend.global_translation = to if at.distance_to(to) > 6.0 else at.linear_interpolate(to, step)
	friend.visual.rotation.y = lerp_angle(friend.visual.rotation.y, _goal["yaw"], step)
	var emote = friend.visual.emote
	friend.visual.animate(max(delta, 0.0001), _goal["speed"], _goal["rolls"], _goal["grounded"])
	friend.visual.scale *= _goal["size"]
	friend.visual.visible = _goal["seen"]
	for i in _things.size():
		if i < _goal["things"].size():
			var goal = _goal["things"][i][3]
			var now = _things[i].global_transform
			if _beast != null and i == 0:
				var was = _beast.global_translation
				_beast.global_transform = goal if was.distance_to(goal.origin) > 8.0 else _beast.global_transform.interpolate_with(goal, step)
				_beast.carry(delta, was.distance_to(_beast.global_translation) / max(delta, 0.001), false)
			_things[i].global_transform = goal if now.origin.distance_to(goal.origin) > 8.0 else now.interpolate_with(goal, step)


## The car, the helicopter or the plane around the ball of the other.
func _show_things():
	var words = ""
	var wanted = []
	for thing in _goal["things"].slice(0, 3) if not _goal["things"].empty() else []:
		if typeof(thing) != TYPE_ARRAY or thing.size() != 4 or typeof(thing[0]) != TYPE_STRING or typeof(thing[1]) != TYPE_STRING or not _number(thing[2]) or typeof(thing[3]) != TYPE_TRANSFORM or not U.fin(thing[3].origin):
			_goal["things"] = []
			wanted = []
			words = ""
			break
		wanted.append(thing)
		words += "%s %s %s;" % [thing[0], thing[1], thing[2]]
	if words == _things_are:
		return
	_things_are = words
	_free_beast()
	for node in _things:
		node.queue_free()
	_things = []
	var catalog = world.objects.catalog
	for thing in wanted:
		var node = MeshInstance.new()
		if thing[0] == "plane":
			node.mesh = VehicleLibrary._mesh("plane", Color("#f7f7f4"))
		elif thing[0] == "boat":
			var boats = world.life.scenery.boats
			if thing[2] >= 0 and thing[2] < boats.size():
				node.mesh = boats[int(thing[2])]["body"].get_child(0).mesh
		elif thing[0] == "beast":
			# The same animal carries the friend here too.
			var animals = world.life.animals.animals
			if thing[2] >= 0 and thing[2] < animals.size() and animals[int(thing[2])].rider == null:
				_beast = animals[int(thing[2])]
				_beast.rider = friend
		elif thing[0] == "train":
			if not world.traffic.trains.empty():
				node.mesh = world.traffic.trains[0]._cars[0].get_child(0).mesh
		elif catalog.items.has(thing[1]):
			var color = posmod(int(thing[2]), catalog.color_count(thing[1]))
			if thing[0] == "item":
				node.mesh = catalog.model(thing[1], color).mesh
			elif thing[0] in ["helicopter_body", "helicopter_rotor", "helipad_ground"]:
				node.mesh = ModelLibrary.get_model(thing[0], Color(catalog.items[thing[1]]["colors"][color])).mesh
		world.add_child(node)
		node.global_transform = thing[3]
		_things.append(node)


func _free_beast():
	if _beast != null and is_instance_valid(_beast):
		_beast.let_go()
	_beast = null


## Close to each other, the button for greeting greets the friend.
func wave():
	if friend == null or _wave_in > 0.0 or friend.global_translation.distance_to(world.player.global_translation) > 2.6:
		return false
	_wave_in = 1.5
	world.player.face_towards(friend.global_translation)
	world.player.visual.play_emote("greet")
	Link.tell("wave")
	return true


## My ball rolled into the other: over there it is sent on its way.
func push(way: Vector3):
	Link.tell("push", way)


func can_wave():
	return friend != null and friend.global_translation.distance_to(world.player.global_translation) < 2.6


# --- Building together -------------------------------------------------------------

func _on_took(ops: Array):
	# From the moment the world was sent, also while the guest still opens it.
	if friend == null and not _coming:
		return
	if not is_host:
		for op in ops:
			_pending[op[0]] = _pending.get(op[0], 0) + 1
	Link.tell("edit", ops)


## Host: may the guest do this? Says afterwards how it really is.
func _check(ops):
	if typeof(ops) != TYPE_ARRAY or ops.size() > 3000:
		return
	var objects = world.objects
	var leaving = {}
	var clean = []
	var uids = []
	for op in ops:
		if typeof(op) != TYPE_ARRAY or op.size() != 2 or not typeof(op[0]) == TYPE_INT or typeof(op[1]) != TYPE_DICTIONARY:
			return
		var uid: int = op[0]
		uids.append(uid)
		if not objects.objects.has(uid) and uid <= GUEST_UIDS and (uid < 1 or uid >= objects._next_uid) or objects.objects.has(uid) and world.pastimes.uses(uid):
			continue
		var state = objects._sanitize(op[1]) if not op[1].empty() else {}
		if state.empty() != op[1].empty() or state.empty() and uid == world.landmarks.uid:
			continue
		leaving[uid] = true
		clean.append([uid, state])
	var fine = []
	for op in clean:
		if op[1].empty() or not objects.objects.has(op[0]) and not objects.has_room([op[1]]):
			if op[1].empty():
				fine.append(op)
			continue
		if objects.problem_with(op[1], op[0], leaving) == "":
			fine.append(op)
	objects.take_from_afar(fine)
	var truth = []
	for uid in uids:
		truth.append([uid, objects.objects[uid].state if objects.objects.has(uid) else {}])
	Link.tell("truth", truth)


## Guest: the world of the host is always right.
func _follow(ops, own: bool):
	if typeof(ops) != TYPE_ARRAY:
		return
	var objects = world.objects
	var changes = []
	for op in ops:
		if typeof(op) != TYPE_ARRAY or op.size() != 2 or not typeof(op[0]) == TYPE_INT or typeof(op[1]) != TYPE_DICTIONARY:
			return
		if own:
			_pending[op[0]] = _pending.get(op[0], 1) - 1
			if _pending[op[0]] <= 0:
				_pending.erase(op[0])
		# Something newer of mine is still on its way; its answer comes later.
		if _pending.has(op[0]):
			continue
		var now = objects.objects[op[0]].state if objects.objects.has(op[0]) else {}
		var state = objects._sanitize(op[1]) if not op[1].empty() else {}
		if JSON.print(now) != JSON.print(state):
			changes.append([op[0], state])
	if not changes.empty():
		objects.take_from_afar(changes)
		if own:
			world.hud.toast("Di sana sudah ada yang dibangun temanmu.", false)


func _sky(data: Array):
	var life = world.life
	life.clock.running = data[2] == true
	if int(data[0]) != life.clock.day or abs(life.clock.hour - float(data[1])) > 0.06:
		life.clock.set_time(int(data[0]), float(data[1]))
	life.weather.automatic = false
	if str(data[3]) != life.weather.kind and str(data[3]) in life.weather.kinds():
		life.weather.set_kind(str(data[3]))


# --- Goodbye -----------------------------------------------------------------------

func _on_lost(reason: String):
	knocking = false
	_coming = false
	if not is_host:
		_leave(reason)
		return
	if Link.connected:
		Link.drop()
	var was = friend != null
	_send_home()
	if was:
		world.hud.toast(reason, false)
	world.hud.show_knock(false)


func _send_home():
	if friend == null:
		return
	if _busy_was != 0:
		world.objects.lift(_busy_was, false)
	_busy = 0
	_busy_was = 0
	_free_beast()
	for node in _things:
		node.queue_free()
	_things = []
	_things_are = ""
	var who = friend
	friend = null
	world.gather()
	who.queue_free()


func _leave(reason: String):
	St.visit_note = reason
	set_process(false)
	world.stop_pastimes()
	Countries.go_to_globe(get_tree())


func _named(value):
	var name_now = ProfileScreen.clean(value)
	return name_now if name_now != "" else U.t("Teman")


func _number(value):
	return typeof(value) == TYPE_INT or typeof(value) == TYPE_REAL and value > -100000000.0 and value < 100000000.0
