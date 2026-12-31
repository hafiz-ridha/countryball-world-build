extends Node
## Every screen with nothing but the pad: the D-pad has to reach each button,
## never lose its place, and B goes back.
##   ... res://tests/pad.tscn -- ID

const WAYS = ["ui_up", "ui_down", "ui_left", "ui_right"]

var world
var checks = 0
var failures = 0
var id = TestCountry.id()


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


func _name(control):
	var words = control.text if control is Button else ""
	if words == "" and control.has_node("Words"):
		words = control.get_node("Words").text
	if words == "":
		words = control.hint_tooltip
	return "%s '%s' at %s" % [control.get_class(), words, control.get_global_rect().position.round()]


func _targets(root, result: Array):
	for child in root.get_children():
		if child is Control and child.is_visible_in_tree():
			if (child is BaseButton and not child.disabled or child is LineEdit or child is Slider):
				result.append(child)
			_targets(child, result)
	return result


## Walks from button to button in all four directions.
func _walk(what: String, root):
	yield(get_tree(), "idle_frame")
	var start = root.get_focus_owner()
	check(start != null and start.is_visible_in_tree(), "%s: something is chosen at the start" % what)
	if start == null:
		return
	var seen = {start: true}
	var open = [start]
	var lost = false
	var jumps = {}
	while not open.empty():
		var from = open.pop_back()
		for way in WAYS:
			if not is_instance_valid(from) or not from.is_visible_in_tree():
				continue
			from.grab_focus()
			_press(way)
			yield(get_tree(), "idle_frame")
			var now = root.get_focus_owner()
			if is_instance_valid(from) and now != null and way in ["ui_left", "ui_right"] and from.get_parent() is GridContainer and now.get_parent() == from.get_parent() \
					and abs(from.rect_position.y - now.rect_position.y) > 4.0:
				jumps[_name(from)] = way
			if now == null or not now.is_visible_in_tree():
				lost = true
			elif not seen.has(now):
				seen[now] = true
				open.append(now)
	check(jumps.empty(), "%s: left and right stay in the row %s" % [what, str(jumps).left(300)])
	check(not lost, "%s: the choice never gets lost" % what)
	var silent = []
	for one in _targets(root, []):
		if one.focus_mode == Control.FOCUS_NONE:
			silent.append(_name(one))
		elif not seen.has(one):
			# What stands beside the list of worlds changes with every row.
			check("worlds" in what and "_actions" in root and one.get_parent() == root._actions, "%s: cannot be reached: %s" % [what, _name(one)])
	print("      %s: %d reached; without focus: %s" % [what, seen.size(), silent.slice(0, 13)])
	if is_instance_valid(start):
		start.grab_focus()


func _back(what: String):
	_press("build_cancel")
	yield(_wait(4), "completed")
	check(world.hud.overlay == null and world.controller.enabled, "%s: B goes back to the game" % what)
	if world.hud.overlay != null:
		world.hud.close_overlay()
		yield(_wait(3), "completed")


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "TestPad%s" % (str(OS.get_process_id()) + "_" + str(OS.get_unix_time()))
	GameInput.set_layout(GameInput.Layout.SWITCH)
	world = TestCountry.create()
	add_child(world)
	while not TestCountry.opened(world):
		yield(get_tree(), "idle_frame")
	if world.hud.lesson != null:
		world.hud.lesson.stop()
	GameInput.using_gamepad = true
	yield(_wait(20), "completed")
	var hud = world.hud
	hud.open_menu()
	yield(_wait(3), "completed")
	yield(_walk("menu", hud._menu), "completed")
	_press("build_cancel")
	yield(_wait(3), "completed")
	check(not hud._menu.visible, "menu: B closes it")
	hud.close_menu()
	hud.open_bag(world.hands)
	yield(_wait(3), "completed")
	for tab in hud.overlay._tabs.get_children():
		hud.overlay._show_group(tab.get_meta("group"))
		yield(_wait(2), "completed")
		if tab.get_meta("group") != "favourite":
			yield(_walk("bag " + tab.get_meta("group"), hud.overlay), "completed")
	yield(_back("bag"), "completed")
	# Holding a way walks on by itself, and stops with the button.
	hud.open_bag(world.hands)
	yield(_wait(3), "completed")
	hud.overlay._show_group("home")
	yield(_wait(2), "completed")
	var first = hud.overlay.get_focus_owner()
	var hold = InputEventAction.new()
	hold.action = "ui_right"
	hold.pressed = true
	Input.parse_input_event(hold)
	yield(_wait(75), "completed")
	Input.action_release("ui_right")
	var at = hud.overlay.get_focus_owner().get_index()
	yield(_wait(30), "completed")
	check(at - first.get_index() >= 4 and hud.overlay.get_focus_owner().get_index() == at, "holding the D-pad walks on (%d) and stops" % at)
	hud.overlay._pick("food:ayam_goreng")
	Input.action_press("menu_cook")
	yield(_wait(3), "completed")
	Input.action_release("menu_cook")
	check(hud.overlay._kitchen is Kitchen and hud.overlay._kitchen._dish == "food:ayam_goreng", "ZR cooks what is chosen")
	_press("build_cancel")
	yield(_wait(3), "completed")
	yield(_back("bag again"), "completed")
	hud.open_cooking(world.hands, "pot")
	yield(_wait(3), "completed")
	yield(_walk("larder, empty", hud.overlay), "completed")
	hud.overlay._kitchen.toggle("apple")
	hud.overlay._kitchen.toggle("banana")
	yield(_walk("larder", hud.overlay), "completed")
	Input.action_press("menu_filter")
	yield(_wait(1), "completed")
	Input.action_release("menu_filter")
	yield(_wait(3), "completed")
	check(hud.overlay._kitchen is RecipeBook, "ZL opens the recipe book")
	yield(_walk("recipe book", hud.overlay), "completed")
	_press("menu_next")
	yield(_wait(3), "completed")
	check(hud.overlay._kitchen.tool_now == "pan", "R turns to the next tool")
	_press("build_cancel")
	yield(_wait(3), "completed")
	check(hud.overlay != null and hud.overlay._kitchen is Larder and hud.overlay._kitchen.inside == ["apple", "banana"], "B closes only the book")
	_press("menu_delete")
	yield(_wait(3), "completed")
	yield(_walk("kitchen", hud.overlay), "completed")
	_press("build_cancel")
	yield(_wait(3), "completed")
	check(hud.overlay != null and hud.overlay._kitchen is Larder, "kitchen: B goes back to the shelf only")
	yield(_back("larder"), "completed")
	for kind in ["guide", "album", "settings", "worlds", "together"]:
		hud._open_screen(kind)
		yield(_wait(4), "completed")
		if hud.overlay == null:
			print("      no screen ", kind)
			continue
		if kind == "worlds":
			# An empty place: A goes to what can be done with it, B back.
			hud.overlay._press(2)
			yield(_wait(3), "completed")
			var box = hud.overlay._box
			check(box != null and box.get_focus_owner() != null and box.is_a_parent_of(box.get_focus_owner()), "worlds: an empty place asks what to begin with")
			if box != null:
				yield(_walk("worlds, question", box), "completed")
			_press("build_cancel")
			yield(_wait(3), "completed")
			check(hud.overlay != null and hud.overlay._box == null, "worlds: B only closes the question")
			hud.overlay._select(2)
			yield(_wait(2), "completed")
			hud.overlay._rows[1].grab_focus()
			_press("ui_right")
			check(hud.overlay.get_focus_owner().get_parent() == hud.overlay._actions, "worlds: right leads to what can be done")
			hud.overlay._select(1)
			yield(_wait(2), "completed")
		yield(_walk(kind, hud.overlay), "completed")
		if kind == "settings":
			var sheet = U.buttons(hud.overlay)
			print("      settings buttons ", sheet.size())
		yield(_back(kind), "completed")
	if hud.has_method("choose_country"):
		hud.choose_country("plane")
		yield(_wait(4), "completed")
		if hud.overlay != null:
			yield(_walk("country picker", hud.overlay), "completed")
			yield(_back("country picker"), "completed")
	hud.open_overlay(Wardrobe.new(world))
	yield(_wait(4), "completed")
	yield(_walk("wardrobe", hud.overlay), "completed")
	yield(_back("wardrobe"), "completed")
	hud.close_menu()
	if LandmarkStory.can_tell(world):
		hud.tell_story()
		yield(_wait(4), "completed")
		yield(_walk("story", hud.overlay), "completed")
		yield(_back("story"), "completed")
	world.queue_free()
	yield(_wait(3), "completed")
	yield(_title(), "completed")
	print("%s pad: %d checks, %d failed" % [id, checks, failures])
	get_tree().quit(int(failures > 0))


## The main menu, page by page.
func _title():
	St.globe__title_seen = true
	var globe = load("res://scenes/globe/globe.tscn").instance()
	add_child(globe)
	yield(_wait(5), "completed")
	globe.show_title(true)
	yield(_wait(5), "completed")
	var title = globe._title
	for page in title._pages:
		title._show(page)
		yield(_wait(3), "completed")
		yield(_walk("title page %d" % title._pages.find(page), title), "completed")
	title._show(title._buttons)
	for kind in ["avatar", "passport", "worlds"]:
		title._open(kind)
		yield(_wait(4), "completed")
		yield(_walk("title " + kind, title._screen), "completed")
		title._screen.emit_signal("closed")
		yield(_wait(3), "completed")
	globe.queue_free()
