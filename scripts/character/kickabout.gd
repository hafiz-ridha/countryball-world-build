class_name Kickabout
extends Reference
## Residents who come and join a game of ball. There is always somebody to play
## against, on every court: the player and a friend against two others, or one
## against one over a net. The first with three points wins. Nobody
## loses anything: after the third goal everybody cheers and it starts again.

const GOALS = 3
## So often the ball may bounce on a side before it counts: the player has time.
const BOUNCES = {1: 3, -1: 2}
## What nobody is called away from.
const LEAVE = ["pray", "talk", "pose", "table"]

var world
var ball
var court
var actor
var is_match = false
## "goal", "hoop", "ring", "spot" or "net"; see PlayBall.RULES.
var way = ""
## The side of the net where the player stands.
var mine: float = -1.0
## Goals of the player's team and of the others.
var score = [0, 0]
## {"brain", "side": 1 plays with the actor, -1 against}
var team = []

var _half = Vector2.ONE
var _pause: float = 3.0
var _arrow
var _arrow_at: float = 3.2
var _board
var _tick: int = 0
## How long the ball lies in one place, and how long the others then give way.
var _still: float = 0.0
var _yield: float = 0.0
var _waits: int = 0
var _lies = Vector3.ZERO
var _bounces: int = 0
var _bounced: float = 0.0
## The other one lets this ball go.
var _misses = false


func setup(new_world, new_ball, object, who):
	world = new_world
	ball = new_ball
	court = object
	actor = who
	way = ball.rules["way"]
	is_match = way != ""
	_half = world.objects.catalog.footprint(object.state["item"]) * 0.5
	if way == "net":
		mine = 1.0 if object.global_transform.affine_inverse().xform(actor.global_translation).x > 0.0 else -1.0
		ball.serve = mine
		ball.reset()
		ball.connect("landed", self, "_on_landed")
		ball.connect("crossed", self, "_on_crossed")
	var near = []
	for brain in world.npcs.brains:
		if brain.activity in LEAVE or brain.activity == "match":
			continue
		var gap = brain.character.global_translation.distance_to(object.global_translation)
		# Who has nothing else to do comes first, but somebody always comes.
		if world.npcs.companions.has(brain):
			gap -= 100.0
		elif not (brain.is_available() or brain.activity in NpcManager.CASUAL + ["market", "copy"]) or brain.partner != null:
			gap += 1000.0
		near.append([gap, brain])
	near.sort_custom(self, "_nearer")
	for i in U.mini(near.size(), ball.rules.get("players", 2)):
		var brain = near[i][1]
		# A companion plays along, the first other is an opponent.
		var side = -1
		if is_match and (i == 1 or world.npcs.companions.has(brain) and _count(1) == 0) and _count(1) == 0:
			side = 1
		team.append({"brain": brain, "side": side})
		var place = _home(team.size() - 1)
		if side < 0:
			ball.foes.append(brain.character)
		if brain.partner != null:
			brain.interrupt()
		team[-1]["from"] = brain.character.global_translation
		team[-1]["far"] = not world.npcs.call_over(brain, place, team.size() - 1, court.state["item"] == "rink_hoki")
		if team[-1]["far"]:
			# No way leads here on foot, as to the empty land off the coast.
			brain.start("match", [{"act": "", "seconds": 100000.0}])
		else:
			brain.start("match", [{"walk": world.npcs.nav.nearest_free(place, 6), "roll": brain.character.global_translation.distance_to(place) > 20.0, "pace": 1.25}, {"act": "", "seconds": 100000.0}])
		if i < 2:
			brain.say(U.pick(["Aku ikut main!", "Ayo main bola!", "Tunggu aku!", "Main bareng, yuk!"]))
	if is_match:
		_sign_goals()


## The names of those on the other side.
func rivals():
	var names = PoolStringArray()
	for one in team:
		if one["side"] == -1:
			names.append(U.t(one["brain"].profile["name"]))
	return names.join(" & ")


func _count(side: int):
	var count = 0
	for one in team:
		count += int(one["side"] == side)
	return count


func _nearer(a, b):
	return a[0] < b[0]


## The goal to shoot at, and the score above the pitch.
func _sign_goals():
	_arrow = _label(64, Color("e4572e"))
	_arrow.text = "v"
	var at = Vector3(_half.x - 0.6, 3.2, 0)
	match way:
		"hoop":
			at = Vector3(ball.rules["at"].x, 3.9, 0)
		"ring":
			at = ball.rules["at"] + Vector3.UP * 1.6
		"spot":
			at = ball.rules["at"] + Vector3.UP * 1.5
		"net":
			at = Vector3(-mine * _half.x * 0.5, 2.4, 0)
	_arrow.global_translation = court.global_transform.xform(at)
	_arrow_at = _arrow.translation.y
	_board = _label(44, UiTheme.INK)
	_board.global_translation = court.global_transform.xform(Vector3(0, 3.6, -_half.y))
	_show_score()


func _label(size: int, paint: Color):
	var label = Label3D.new()
	label.font = U.font(size, 6)
	label.modulate = paint
	label.outline_modulate = UiTheme.CREAM
	label.pixel_size = 0.012
	label.billboard = SpatialMaterial.BILLBOARD_ENABLED
	world.add_child(label)
	return label


func _show_score():
	_board.text = "%d - %d" % score


## Where a player waits, in the world.
func _home(i: int):
	var side = team[i]["side"]
	match way:
		"net":
			return court.global_transform.xform(Vector3(-mine * _half.x * 0.55, 0.1, 0))
		"ring":
			return court.global_transform.xform(Vector3(1.9, 0.1, 3.4))
		"spot":
			return court.global_transform.xform(Vector3(-1.3, 0.1, 1.9))
	var row = 0.0 if i == 0 else (-0.45 if i == 1 else 0.45)
	# The own goal of the player's team is at -x.
	return court.global_transform.xform(Vector3(_half.x * 0.45 * -side, 0.1, _half.y * row))


## `at_x` is the side of the pitch where the ball went in: 1 or -1.
func goal(at_x: float):
	if not is_match:
		return
	_pause = 2.4
	var ours = at_x > 0.0
	score[0 if ours else 1] += 1
	_show_score()
	for one in team:
		var glad = (one["side"] == 1) == ours
		one["brain"].character.visual.play_emote("happy" if glad else "greet")
	if ours:
		actor.visual.play_emote("happy")
	if max(score[0], score[1]) >= GOALS:
		_pause = 5.0
		for one in team:
			one["brain"].character.visual.play_emote("dance")
			one["brain"].say(U.pick(["Seru sekali!", "Main lagi, yuk!", "Kerja sama yang bagus!"]))
		world.life.sounds.play_at("firework", court.global_translation, 0.4)
		world.hud.toast(U.t("Pertandingan selesai %d - %d. Semua hebat! Main lagi?") % score, false)
		score = [0, 0]
		world.note_activity("match")
	else:
		world.hud.toast(U.t(("Gol! %d - %d" if ours else "Gol untuk lawan. %d - %d, ayo!") if way == "goal" else "Poin untukmu! %d - %d" if ours else "Poin untuk lawan. %d - %d, ayo!") % score, false)


func _on_crossed(foe: bool):
	_bounces = 0
	_misses = not foe and _pause <= 0.0 and randf() < 0.35


func _on_landed(side: float):
	if _pause > 0.0 or ball.last == null:
		return
	_bounces = _bounces + 1 if side == _bounced else 1
	_bounced = side
	if _bounces >= BOUNCES[1 if side == mine else -1]:
		_over_net(side)


## The ball stayed on this side of the net: a point for the other one, and the
## next ball begins where it stayed.
func _over_net(side: float):
	_bounces = 0
	_bounced = 0.0
	_misses = false
	ball.serve = side
	ball.emit_signal("scored", -1.0 if side == mine else 1.0)
	ball.reset()


func step(delta: float):
	_pause -= delta
	_tick += 1
	if _arrow != null:
		_arrow.translation.y = _arrow_at + sin(_tick * 0.08) * 0.25
		_arrow.visible = actor.global_translation.distance_to(_arrow.global_translation) > 3.0
	var at = ball.global_translation
	# Two who push against each other get nowhere: the others step back a while.
	_yield -= delta
	_still += delta
	if at.distance_to(_lies) > 1.2 or _pause > 0.0:
		_lies = at
		_still = 0.0
		_waits = 0
	elif _still > 3.0:
		_still = 0.0
		_yield = 1.8
		_waits += 1
		if way == "net" and ball.last == null:
			pass  # it waits for whoever has to serve
		elif way == "net":
			_over_net(1.0 if court.global_transform.affine_inverse().xform(at).x > 0.0 else -1.0)
		elif way != "goal" or _waits >= 3:
			_fetch()
	# Only the nearest of each side goes for the ball.
	var first = {1: null, -1: null}
	var best = {1: 1000.0, -1: 1000.0}
	for one in team:
		var gap = one["brain"].character.global_translation.distance_to(at)
		if gap < best[one["side"]]:
			best[one["side"]] = gap
			first[one["side"]] = one
	for i in team.size():
		var one = team[i]
		var brain = one["brain"]
		if brain.activity != "match":
			# Called away by rain, a horn or an emote: back when there is time.
			if not brain.activity in LEAVE and _tick % 60 == i:
				brain.start("match", [{"act": "", "seconds": 100000.0}])
			continue
		if brain.is_walking():
			# Held up on the way, by a gate or a crowd: then straight to the place.
			one["late"] = one.get("late", 0.0) + delta
			if one["late"] > 9.0:
				one["late"] = 0.0
				if brain.character.global_translation.distance_to(court.global_translation) > _half.length() + 2.0:
					brain.character.teleport(_home(i) + Vector3.UP * 0.2)
				brain.start("match", [{"act": "", "seconds": 100000.0}])
			continue
		var body = brain.character
		var here = body.global_translation
		var goal_at = court.global_transform.xform(Vector3(_half.x * one["side"], 0, 0))
		if way == "net":
			_guard(body, one, at)
			continue
		if way in ["ring", "spot"]:
			goal_at = court.global_transform.xform(ball.rules["at"] * Vector3(1, 0, 1))
		elif court.state["item"] == "rink_hoki":
			goal_at = court.global_transform.xform(Vector3(ball.rules["x"] * one["side"], 0, 0))
		elif way == "hoop":
			goal_at = court.global_transform.xform(Vector3(ball.rules["at"].x * one["side"], 0, 0))
		if not is_match:
			# A pass, now to the player and now to the others.
			var turn = (_tick / 240) % (team.size() + 1)
			goal_at = actor.global_translation if turn == team.size() or turn == i else team[turn]["brain"].character.global_translation
			var in_court = court.global_transform.xform_inv(goal_at)
			goal_at = court.global_transform.xform(Vector3(clamp(in_court.x, -_half.x * 0.7, _half.x * 0.7), 0, clamp(in_court.z, -_half.y * 0.7, _half.y * 0.7)))
		var target = _home(i)
		var pace = 0.55
		# At a single basket they take turns with the player.
		if _yield > 0.0 and is_match and one["side"] == (1 if score[0] > score[1] else -1) or way in ["ring", "spot"] and (_tick / 300) % 2 == 0:
			pass
		elif _pause <= 0.0 and first[one["side"]] == one:
			var shoot = (goal_at - at)
			shoot.y = 0.0
			shoot = shoot.normalized() if shoot.length() > 0.5 else Vector3.FORWARD
			var behind = at - shoot * 1.3
			var off = Vector2(here.x - behind.x, here.z - behind.z).length()
			var in_line = (at - here)
			in_line.y = 0.0
			if off < 0.7 or in_line.normalized().dot(shoot) > 0.86 and in_line.length() < 2.2:
				target = at + shoot * 1.0
				pace = 0.78
			else:
				# Round the ball, not through it to the own goal.
				var round_it = shoot.cross(Vector3.UP) * (1.0 if shoot.cross(Vector3.UP).dot(here - at) > 0.0 else -1.0)
				target = behind + round_it * (0.9 if in_line.dot(shoot) < 0.0 else 0.0)
				pace = 0.7
		elif _pause <= 0.0:
			# The other one stays free, half way to the goal.
			target = at.linear_interpolate(goal_at, 0.4) + court.global_transform.basis.z * (2.2 if i % 2 else -2.2)
		if is_match:
			# Who is behind tries harder, so that it stays exciting to the end.
			pace *= 1.0 + clamp((score[0] - score[1]) * -0.14 * one["side"], -0.3, 0.3)
			# The friend helps, but the goals are for the player to make.
			if one["side"] == 1 and score[0] >= score[1]:
				pace *= 0.82
		var go = target - here
		go.y = 0.0
		body.speed_scale = 1.0
		body.wants_roll = false
		if go.length() > 0.45:
			body.move_intent = go.normalized() * pace
		else:
			body.move_intent = Vector3.ZERO
			body.face_towards(at)


## On the other side of the net: to the ball when it is there, else back to the
## middle. Now and then one is missed.
func _guard(body, one, at: Vector3):
	var inside = court.global_transform.affine_inverse()
	var spot = inside.xform(at)
	var target = inside.xform(_home(team.find(one)))
	if _pause <= 0.0 and sign(spot.x) == -mine:
		# One that is missed was expected in the other corner.
		target = Vector3(spot.x, 0, spot.z) if not _misses else Vector3(-mine * _half.x * 0.6, 0, -_half.y * 0.6 * (1.0 if spot.z > 0.0 else -1.0))
	target.x = -mine * clamp(-mine * target.x, 0.9, _half.x - 0.4)
	var way_to = court.global_transform.xform(target) - body.global_translation
	way_to.y = 0.0
	body.speed_scale = 1.0
	body.wants_roll = false
	body.move_intent = way_to.normalized() * min(way_to.length(), 0.95) if way_to.length() > 0.3 else Vector3.ZERO
	if way_to.length() <= 0.3:
		body.face_towards(at)


## The ball lies where nobody gets at it, as on the other side of a net: one
## walks round; when that does not help either, it comes back to the middle.
func _fetch():
	if _waits >= 3:
		_waits = 0
		ball.reset()
		return
	var at = ball.global_translation
	var one = null
	for other in team:
		if other["brain"].activity == "match" and not other["brain"].is_walking() and (one == null or other["brain"].character.global_translation.distance_to(at) < one.character.global_translation.distance_to(at)):
			one = other["brain"]
	var spot = world.npcs.nav.nearest_free(at, 2)
	if one != null and U.fin(spot) and not world.npcs.nav.path(one.character.global_translation, spot).empty():
		one.start("match", [{"walk": spot}, {"act": "", "seconds": 100000.0}])


func stop():
	for one in team:
		if is_instance_valid(one["brain"]) and one["brain"].activity == "match":
			one["brain"].interrupt()
			if one["far"]:
				one["brain"].start("bye", [{"act": "greet", "seconds": 2.5, "face": actor.global_translation, "say": "Sampai jumpa!"}, {"home": one["from"]}, {"act": "", "seconds": 1.0}])
	team = []
	for label in [_arrow, _board]:
		if label != null:
			label.queue_free()
	_arrow = null
	_board = null
