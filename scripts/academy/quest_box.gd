class_name QuestBox
extends PanelContainer
## The mission of the Academy that is being done in the world: a small sign
## that counts along. It goes with the player from country to country.

const NO_PLANTS = ["rock", "clean_kit", "canal"]

var world
var id = ""

var _need = {}
var _carried: int = 0
var _kinds = {}
var _new: int = 0
var _before = {}
var _picture
var _label
var _tied = false
var _look_in: float = 0.0


func setup(new_world):
	world = new_world
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_stylebox_override("panel", UiTheme.box(Color("fffaf0"), 14, 8))
	var row = HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(row)
	_picture = LearnPicture.new("menu:star", Vector2(46, 36))
	row.add_child(_picture)
	_label = UiTheme.label("", 18)
	row.add_child(_label)
	visible = false


func _process(delta: float):
	if world == null or not world._built:
		return
	if not _tied:
		_tied = true
		world.objects.connect("changed", self, "_recount")
		_pick_up()
	if visible:
		# Tips come up in the same corner; the sign makes room for them.
		var tip = world.hud._tip
		rect_position.y = tip.rect_position.y + tip.rect_size.y + 6 if tip.visible else 88.0
	if _need.has("near"):
		_look_in -= delta
		if _look_in <= 0.0:
			_look_in = 0.5
			if world.near_landmark(world.player.global_translation):
				_carried = 1
				_check()


## What was going on when the last world was left.
func _pick_up():
	var was = Academy.kept().get("quest")
	if typeof(was) != TYPE_DICTIONARY or typeof(was.get("id")) != TYPE_STRING or Academy.lesson(was["id"]) == null:
		return
	_open(was["id"])
	_carried = int(was["have"]) if typeof(was.get("have")) in [TYPE_INT, TYPE_REAL] else 0
	if typeof(was.get("kinds")) == TYPE_ARRAY:
		for one in was["kinds"]:
			_kinds[int(one)] = true
	_show()


func _open(new_id: String):
	id = new_id
	_need = Academy.lesson(id).get("need", {})
	_carried = 0
	_new = 0
	_kinds = {}
	_before = {}
	for uid in world.objects.objects:
		_before[uid] = true
	_picture.show_this(Academy.lesson(id)["icon"])


func begin(new_id: String):
	_open(new_id)
	_keep()
	_show()
	world.hud.toast(U.t("Misi dimulai!"), false)


func end():
	id = ""
	_need = {}
	visible = false
	_keep()


func _keep():
	var now = Academy.kept()
	if id == "":
		now.erase("quest")
	else:
		now["quest"] = {"id": id, "have": min(done(), _need["count"] - 1) if not _need.has("kinds") else 0, "kinds": _kinds.keys()}
	SaveManager.set_setting("academy", now)


func done():
	return _kinds.size() if _need.has("kinds") else _carried + _new


func words():
	return "%s   %d / %d" % [Academy.said(Academy.lesson(id)["name"]), done(), _need["count"]]


func _show():
	visible = id != ""
	if visible:
		_label.text = words()
		rect_size = Vector2.ZERO


func note(kind: String):
	if _need.get("note", "") == kind:
		_carried += 1
		_check()


func _recount():
	if id == "" or not (_need.has("items") or _need.has("category") or _need.has("kinds")):
		return
	var was = done()
	_new = 0
	for uid in world.objects.objects:
		if _before.has(uid):
			continue
		var item = world.objects.objects[uid].state["item"]
		if _need.has("kinds"):
			for i in _need["kinds"].size():
				if _category(item) in _need["kinds"][i] and not (item in NO_PLANTS):
					_kinds[i] = true
		elif _need.has("items") and item in _need["items"] or _need.has("category") and _category(item) == _need["category"] and not (item in NO_PLANTS):
			if _need.get("category", "") != "blocks" or world.objects.catalog.is_stack(item):
				_new += 1
	if done() != was:
		_check()


func _category(item: String):
	return world.objects.catalog.items[item].get("category", "") if world.objects.catalog.items.has(item) else ""


func _check():
	_show()
	if done() < int(_need["count"]):
		_keep()
		world.hud.toast(U.t("Misi: %d dari %d!") % [done(), _need["count"]], false)
		return
	var lesson = Academy.lesson(id)
	var badge = Academy.give(id, 3)
	end()
	world.hud.toast(U.t("Misi selesai! 3 bintang untukmu.") if not badge else U.t("Lencana baru: %s!") % Academy.said(Academy.subject(Academy.subject_of(lesson["id"]))["name"]), false)
	world.life.sounds.play_at("ding", world.player.global_translation, 0.9)
	world.player.visual.play_emote("happy")
