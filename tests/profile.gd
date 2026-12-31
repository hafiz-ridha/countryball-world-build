extends Node
## Typing a name with a controller and with keys:
##   godot --path . res://tests/profile.tscn [-- shots]

var failures = 0


func check(fine, what):
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", what])


func _act(action):
	for down in [true, false]:
		var event = InputEventAction.new()
		event.action = action
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		yield(get_tree(), "idle_frame")


func _ready():
	SaveManager.root = "TestProfile"
	SaveManager.set_setting("profile_name", "")
	check(ProfileScreen.own() == U.t("Pemain"), "a plain word without a name")
	check(ProfileScreen.clean("  <b>Ani\n\u200b[x]  Si  Kecil Sekali Lho") == "bAnix Si Kec", "strange signs are left out (%s)" % ProfileScreen.clean("  <b>Ani\n\u200b[x]  Si  Kecil Sekali Lho"))
	check(ProfileScreen.clean(5) == "" and ProfileScreen.clean(null) == "", "and so is what is no name")
	var globe = load(Countries.GLOBE).instance()
	add_child(globe)
	yield(get_tree().create_timer(0.3), "timeout")
	if "shots" in OS.get_cmdline_args():
		U.snap(get_viewport()).save_png("res://tests/output/title.png")
	globe._title._open("name")
	var screen = globe._title._screen
	yield(get_tree().create_timer(0.3), "timeout")
	check(screen.get_focus_owner() != null and screen.get_focus_owner().text == "A", "the first key is ready")
	yield(_act("ui_accept"), "completed")
	yield(_act("ui_down"), "completed")
	yield(_act("ui_right"), "completed")
	yield(_act("ui_accept"), "completed")
	check(screen._name == "Ak", "the d-pad writes (%s)" % screen._name)
	for i in 14:
		screen._type("I")
	check(screen._name.length() == ProfileScreen.LONGEST, "it ends at %d letters" % ProfileScreen.LONGEST)
	for i in 9:
		screen._rub_out()
	if "shots" in OS.get_cmdline_args():
		yield(get_tree(), "idle_frame")
		yield(get_tree(), "idle_frame")
		U.snap(get_viewport()).save_png("res://tests/output/profile.png")
	screen._done()
	yield(get_tree(), "idle_frame")
	check(ProfileScreen.own() == "Aki" and globe._title.visible, "the name is kept (%s)" % ProfileScreen.own())
	print("profile: %d failed" % failures)
	get_tree().quit(failures)
