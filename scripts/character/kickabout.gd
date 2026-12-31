class_name Kickabout
extends Reference
## Residents who come and join a game of ball. On a football pitch there are two
## teams: the player and a friend against two others, to three goals. Nobody
## loses anything: after the third goal everybody cheers and it starts again.

const GOALS = 3
const PLAYERS = 3
const FAR = 130.0

var world
var ball
var court
var actor
var is_match = false
## Goals of the player's team and of the others.
var score = [0, 0]
## {"brain", "side": 1 plays with the actor, -1 against}
var team = []

var _half = Vector2.ONE
var _pause: float = 3.0
var _arrow
var _board
var _tick: int = 0
## How long the ball lies in one place, and how long the others then give way.
var _still: float = 0.0
var _yield: float = 0.0
var _waits: int = 0
var _lies = Vector3.ZERO


func setup(new_world, new_ball, object, who):
	world = new_world
	ball = new_ball
	court = object
	actor = who
	is_match = object.state["item"] == "football_pitch"
	_half = world.objects.catalog.footprint(object.state["item"]) * 0.5
	var near = []
	for brain in world.npcs.brains:
		if (brain.is_available() or brain.activity in NpcManager.CASUAL + ["pose", "market", "copy"] or world.npcs.companions.has(brain)) and brain.partner == null and brain.activity != "talk":
			var gap = brain.character.global_translation.distance_to(object.global_translation)
			if gap < FAR:
				near.append([gap - (100.0 if world.npcs.companions.has(brain) else 0.0), brain])
	near.sort_custom(self, "_nearer")
	for i in U.mini(near.size(), PLAYERS if is_match else 2):
		var brain = near[i][1]
		# A companion plays along, the first other is an opponent.
		var side = -1
		if is_match and (i == 1 or world.npcs.companions.has(brain) and _count(1) == 0) and _count(1) == 0:
			side = 1
		team.append({"brain": brain, "side": side})
		var place = _home(team.size() - 1)
		brain.start("match", [{"walk": world.npcs.nav.nearest_free(place, 6), "roll": near[i][0] > 25.0, "pace": 1.25}, {"act": "", "seconds": 100000.0}])
		if i < 2:
			brain.say(U.pick(["Aku ikut main!", "Ayo main bola!", "Tunggu aku!", "Main bareng, yuk!"]))
	if is_match:
		_sign_goals()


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
	_arrow.global_translation = court.global_transform.xform(Vector3(_half.x - 0.6, 3.2, 0))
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
		world.hud.toast((U.t("Gol! %d - %d") if ours else U.t("Gol untuk lawan. %d - %d, ayo!")) % score, false)


func step(delta: float):
	_pause -= delta
	_tick += 1
	if _arrow != null:
		_arrow.translation.y = court.global_translation.y + 3.2 + sin(_tick * 0.08) * 0.25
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
		if not is_match:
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
			if brain.activity in ["", "copy", "look", "wander"] and _tick % 60 == i:
				brain.start("match", [{"act": "", "seconds": 100000.0}])
			continue
		if brain.is_walking():
			continue
		var body = brain.character
		var here = body.global_translation
		var goal_at = court.global_transform.xform(Vector3(_half.x * one["side"], 0, 0))
		if not is_match:
			# A pass, now to the player and now to the others.
			var turn = (_tick / 240) % (team.size() + 1)
			goal_at = actor.global_translation if turn == team.size() or turn == i else team[turn]["brain"].character.global_translation
			var in_court = court.global_transform.xform_inv(goal_at)
			goal_at = court.global_transform.xform(Vector3(clamp(in_court.x, -_half.x * 0.7, _half.x * 0.7), 0, clamp(in_court.z, -_half.y * 0.7, _half.y * 0.7)))
		var target = _home(i)
		var pace = 0.55
		if _yield > 0.0 and is_match and one["side"] == -1:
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
		var way = target - here
		way.y = 0.0
		body.speed_scale = 1.0
		body.wants_roll = false
		if way.length() > 0.45:
			body.move_intent = way.normalized() * pace
		else:
			body.move_intent = Vector3.ZERO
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
	team = []
	for label in [_arrow, _board]:
		if label != null:
			label.queue_free()
	_arrow = null
	_board = null
