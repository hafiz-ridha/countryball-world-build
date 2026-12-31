extends Node
## The Countryball Academy: every lesson at every level is played to its end
## with the buttons alone, in both languages; the missions count in the world.
##   ... res://tests/academy.tscn -- ID [en]    "a", "b" and "c" are thirds ("pictures" in a window)

var world
var checks = 0
var failures = 0
var id = TestCountry.id()
var pictures = "pictures" in OS.get_cmdline_args()


func check(fine, words):
	checks += 1
	failures += int(not fine)
	if not fine:
		print("FAIL  %s" % words)


func _wait(frames: int):
	for i in frames:
		yield(get_tree(), "physics_frame")
	yield(get_tree(), "idle_frame")


func _press(action: String):
	for on in [true, false]:
		var event = InputEventAction.new()
		event.action = action
		event.pressed = on
		Input.parse_input_event(event)
		Input.flush_buffered_events()


func _shot(name: String):
	if pictures:
		yield(_wait(8), "completed")
		yield(VisualServer, "frame_post_draw")
		U.snap(get_viewport()).save_png("res://tests/output/ac_%s.png" % name)
	else:
		yield(get_tree(), "idle_frame")


## Nothing sticks out of the screen, nothing is wider than its own tile.
func _fits(what: String):
	var screen = Rect2(Vector2.ZERO, get_viewport().get_visible_rect().size).grow(1)
	var out = []
	for one in _shown(world.hud.overlay, []):
		if not screen.encloses(one.get_global_rect()):
			out.append("%s %s %s" % [one.get_class(), one.text if "text" in one else "", one.get_global_rect()])
		var parent = one.get_parent()
		while parent != null and not (parent is Button):
			parent = parent.get_parent() if parent is Control else null
		if one is Label and parent is Button and not parent.get_global_rect().grow(2).encloses(one.get_global_rect()):
			out.append("in its tile: %s %s %s" % [one.text, one.get_global_rect(), parent.get_global_rect()])
		if one is LearnPicture and one.spec != "" and one._texture == null and (not one.spec.begins_with("draw:") or one.spec in ["draw:equator"] or one.spec.begins_with("draw:map")):
			out.append("no picture for " + one.spec)
	check(out.empty(), "%s: %s" % [what, str(out).left(400)])


func _shown(node, result: Array):
	for child in node.get_children():
		if child is Control and child.visible and child.modulate.a > 0.1:
			if child is Button or child is Label or child is LearnPicture:
				result.append(child)
			_shown(child, result)
	return result


## Goes to a button with the D-pad only, as far as that is possible.
func _reach(button):
	for i in 24:
		var now = world.hud.overlay.get_focus_owner()
		if now == button:
			return true
		if now == null:
			return false
		var way = button.rect_global_position + button.rect_size * 0.5 - now.rect_global_position - now.rect_size * 0.5
		_press(("ui_right" if way.x > 0 else "ui_left") if abs(way.x) > abs(way.y) and abs(way.x) > 20 or abs(way.y) < 20 else ("ui_down" if way.y > 0 else "ui_up"))
	return world.hud.overlay.get_focus_owner() == button


func _tap(button, what: String):
	check(button != null and _reach(button), "%s: the pad reaches it" % what)
	button.grab_focus()
	_press("ui_accept")


func _play(screen, lesson: Dictionary, level: int):
	if "trace" in OS.get_cmdline_args():
		printerr("> ", lesson["id"], " ", level)
	var what = "%s %d" % [lesson["id"], level]
	var game = screen.game
	if game == null:
		check(false, what + ": opens")
		return
	yield(get_tree(), "idle_frame")
	if "trace" in OS.get_cmdline_args():
		printerr("  open")
	if lesson["kind"] in ["quiz", "order"]:
		check(game.rounds.size() >= (3 if lesson["kind"] == "order" else 5), "%s: %d rounds" % [what, game.rounds.size()])
	yield(_shot(what.replace(" ", "_")), "completed")
	var turns = 0
	while is_instance_valid(game) and screen.game == game and turns < 60:
		turns += 1
		_fits(what)
		match lesson["kind"]:
			"quiz":
				var q = game.rounds[game.now]
				var said = {}
				for a in q["answers"]:
					said[str(a)] = true
				check(said.size() == q["answers"].size() and said.size() >= 2, "%s: different answers %s" % [what, q["answers"]])
				if turns == 1:
					var wrong = (q["right"] + 1) % q["answers"].size()
					_tap(game.tiles[wrong], what + " wrong")
					check(game.slips == 1 and game.tiles[wrong].disabled and game.next_button.disabled, what + ": a wrong answer goes grey and one tries again")
				_tap(game.right_tile(), what + " right")
				yield(get_tree(), "idle_frame")
				_fits(what + " answered")
				if turns == 1:
					yield(_shot(what.replace(" ", "_") + "_right"), "completed")
				check(not game.next_button.disabled and screen.get_focus_owner() == game.next_button, what + ": next is chosen")
				_press("ui_accept")
			"order":
				for k in game.rounds[game.now]["parts"].size():
					for i in game.tiles.size():
						if game.fits(i):
							game.tiles[i].grab_focus()
							_press("ui_accept")
							break
				yield(get_tree(), "idle_frame")
				_fits(what + " answered")
				check(not game.next_button.disabled, what + ": put in order")
				_press("ui_accept")
			"sort":
				_tap(game.baskets[game.items[game.now][2]], what)
			"robot":
				yield(_solve(game, what), "completed")
			"paint":
				for step in ["ui_accept", "ui_right", "ui_accept", "ui_down", "menu_next", "ui_accept"]:
					_press(step)
				check(game.cells.count("0") == 24 * 16 - 3 or game.cells.count("0") < 24 * 16 - 2, what + ": paints")
				game.guide("Rumahku")
				yield(_shot("paint_guide"), "completed")
				for i in 30:
					_press("ui_right")
				check(screen.get_focus_owner() != game.sheet, what + ": out of the sheet at its side")
				_tap(game.done_button, what)
			"tune":
				while is_instance_valid(game) and game._playing >= 0:
					game._process(0.2)
				if is_instance_valid(game) and screen.game == game:
					game.bars[game.song[game._at]].grab_focus()
					game.bars[game.song[game._at]].emit_signal("button_down")
		yield(get_tree(), "idle_frame")
	check(screen.view == "stars" and Academy.stars_of(lesson["id"]) >= 1, "%s: ends with stars (%s)" % [what, screen.view])


## The shortest way over a board, stars included, as a program.
func _solve(game, what: String):
	var rows = game.boards[game.now]
	var stars = []
	var start
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == "*":
				stars.append(Vector2(x, y))
			if rows[y][x] == "S":
				start = Vector2(x, y)
	var open = [[start, 0, 0, []]]
	var seen = {}
	var found = null
	while not open.empty() and found == null:
		var one = open.pop_front()
		var key = str(one[0], one[1], one[2])
		if seen.has(key):
			continue
		seen[key] = true
		var got = one[2]
		if one[0] in stars:
			got |= 1 << stars.find(one[0])
		if game._cell(one[0]) == "G" and got == (1 << stars.size()) - 1:
			found = one[3]
			break
		open.append([one[0], posmod(one[1] - 1, 4), got, one[3] + ["left"]])
		open.append([one[0], (one[1] + 1) % 4, got, one[3] + ["right"]])
		var to = one[0] + game.WAYS[one[1]]
		if game._cell(to) != "#":
			open.append([to, one[1], got, one[3] + ["go"]])
	check(found != null, "%s: board %d can be solved" % [what, game.now])
	if found == null:
		return
	# Blocks that follow each other become one with a number.
	var blocks = []
	for step in found:
		if not blocks.empty() and blocks[-1][0] == step and blocks[-1][1] < 5:
			blocks[-1][1] += 1
		else:
			blocks.append([step, 1])
	# Or a short row that is repeated.
	var loops = 1
	if blocks.size() > game.MOST:
		for size in range(2, 9):
			for times in range(2, 6):
				var long = []
				for i in times:
					long += found.slice(0, size - 1)
				if loops == 1 and long.slice(0, found.size() - 1) == found:
					loops = times
					blocks = []
					for step in found.slice(0, size - 1):
						blocks.append([step, 1])
	check(blocks.size() <= game.MOST, "%s: board %d fits in the row (%d blocks)" % [what, game.now, blocks.size()])
	game.add("go")
	game.undo()
	for block in blocks:
		_tap(game.add_buttons[block[0]], what)
		for i in block[1] - 1:
			_tap(game.add_buttons["again"], what)
	for i in loops - 1:
		game.loop()
	yield(_shot("robot_%d_%d" % [rows.size(), game.now]), "completed")
	_fits(what + " program")
	_tap(game.run_button, what)
	var guard = 0
	while game.running and guard < 400:
		game._process(0.4)
		guard += 1
	check(game.next_button.visible, "%s: board %d is won (%s)" % [what, game.now, game._note.text])
	_press("ui_accept")


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestAcademy%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	if "en" in OS.get_cmdline_args():
		SaveManager.set_setting("language", "en")
		Lang.use()
	GameInput.set_layout(GameInput.Layout.SWITCH)
	GameInput.using_gamepad = true
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	yield(_wait(10), "completed")
	GameInput.using_gamepad = true
	var hud = world.hud
	hud.open_menu()
	yield(_shot("menu"), "completed")
	hud.close_menu()
	hud._fn_hud_academy()
	yield(_wait(3), "completed")
	var screen = hud.overlay
	check(screen is AcademyScreen and screen.view == "subjects", "the menu opens the Academy")
	_fits("subjects")
	yield(_shot("subjects"), "completed")
	var tiles = []
	for button in U.buttons(screen.body):
		tiles.append(button)
	check(tiles.size() == 9, "nine subjects")
	for tile in tiles:
		check(_reach(tile), "the pad reaches " + tile.get_meta("id"))
	_press("menu_next")
	check(Academy.level() == 2, "R chooses the next age")
	_press("menu_prev")
	check(Academy.level() == 1, "and L the one before")
	var part = -1
	for one in OS.get_cmdline_args():
		if one in ["a", "b", "c"]:
			part = "abc".find(one)
	var number = -1
	for subject in Academy.book()["subjects"]:
		number += 1
		if part >= 0 and number % 3 != part:
			continue
		screen.show_lessons(subject["id"])
		yield(get_tree(), "idle_frame")
		_fits("lessons " + subject["id"])
		yield(_shot("lessons_" + subject["id"]), "completed")
		for tile in U.buttons(screen.body):
			check(_reach(tile), "the pad reaches " + tile.get_meta("id"))
		for lesson in subject["lessons"]:
			if lesson["kind"] == "mission":
				screen.open_lesson(lesson["id"])
				yield(get_tree(), "idle_frame")
				_fits(lesson["id"])
				check(screen.view == "mission", lesson["id"] + ": explains itself")
				screen.close()
				yield(get_tree(), "idle_frame")
				check(screen.view == "lessons" and screen.get_focus_owner().get_meta("id") == lesson["id"], lesson["id"] + ": B goes back to it")
				continue
			for level in [1, 2, 3]:
				if pictures and level == 2 or lesson["kind"] == "paint" and level > 1:
					continue
				screen.use_level(level)
				screen.open_lesson(lesson["id"])
				yield(_play(screen, lesson, level), "completed")
				_fits(lesson["id"] + " stars")
				if lesson["id"] == "flags":
					yield(_shot("stars"), "completed")
				screen.close()
				yield(get_tree(), "idle_frame")
	_press("build_cancel")
	yield(_wait(2), "completed")
	check(screen.view == "subjects", "B goes back one step")
	check(Academy.total() > (100 if part < 0 else 25), "stars are kept (%d)" % Academy.total())
	yield(_shot("subjects_after"), "completed")
	_press("build_cancel")
	yield(_wait(2), "completed")
	check(hud.overlay == null and world.controller.enabled, "and then to the game")
	if part <= 0:
		yield(_missions(), "completed")
	print("%s academy: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))


func _missions():
	var quest = world.hud.quest
	quest.begin("m_landmark")
	yield(_wait(50), "completed")
	check(quest.id == "m_landmark", "not done from the start")
	if not world.landmarks.is_placed():
		for uid in world.objects.objects.keys():
			if world.objects.objects[uid].translation.length() < 32.0:
				world.objects.edit(uid, {})
		var key = world.landmarks.id()
		world.objects.edit(0, WorldObjects.make_state(key, world.objects.snap(key, Vector3(0, 0, -8), 0.0, true), 0.0, 0))
	check(world.landmarks.is_placed(), "the landmark stands")
	world.player.teleport(JsonData.to_vec3(world.landmarks.record["position"]) + Vector3(0, 1, 0))
	yield(_wait(50), "completed")
	check(quest.id == "" and Academy.stars_of("m_landmark") == 3, "going to the landmark is enough")
	for lesson_id in ["m_ten", "m_trees", "m_energy", "m_safe", "m_house", "m_city"]:
		world.objects.load_from([])
		yield(_wait(2), "completed")
		world.hud._fn_hud_academy()
		yield(_wait(1), "completed")
		world.hud.overlay.show_lessons(Academy.subject_of(lesson_id))
		world.hud.overlay.open_lesson(lesson_id)
		yield(get_tree(), "idle_frame")
		world.hud.overlay.focus_first()
		_press("ui_accept")
		yield(_wait(2), "completed")
		check(world.hud.overlay == null and quest.id == lesson_id and quest.visible, lesson_id + ": begins")
		var need = Academy.lesson(lesson_id)["need"]
		var picks = []
		var catalog = world.objects.catalog
		if need.has("items"):
			for one in need["items"]:
				if catalog.items.has(one):
					picks.append(one)
		else:
			for kinds in (need["kinds"] if need.has("kinds") else [[need["category"]]]):
				for item in catalog.items:
					if catalog.items[item].get("category", "") in kinds and not (item in QuestBox.NO_PLANTS) and (kinds[0] != "blocks" or catalog.is_stack(item)):
						picks.append(item)
						break
		check(not picks.empty(), lesson_id + ": can be done here")
		for i in int(need["count"]):
			if i == 1:
				yield(_shot("quest_" + lesson_id), "completed")
				check(quest.done() == 1, "%s: counts along (%d)" % [lesson_id, quest.done()])
			world.objects.edit(0, WorldObjects.make_state(picks[i % picks.size()], Vector3(-30 + i * 8, 0, 0), 0.0, 0))
		yield(_wait(2), "completed")
		check(quest.id == "" and not quest.visible and Academy.stars_of(lesson_id) == 3, lesson_id + ": done")
	for pair in [["m_cook", "cook"], ["m_share", "share"], ["m_clean", "clean_done"]]:
		quest.begin(pair[0])
		for i in int(Academy.lesson(pair[0])["need"]["count"]):
			world.note_activity(pair[1])
		check(Academy.stars_of(pair[0]) == 3 and quest.id == "", pair[0] + ": done")
	# The mission is still there after going away and coming back.
	quest.begin("m_share")
	world.note_activity("share")
	quest.id = ""
	quest._pick_up()
	check(quest.id == "m_share" and quest.done() == 1, "a mission waits until one comes back")
	quest.end()
