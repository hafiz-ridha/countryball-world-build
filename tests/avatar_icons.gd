extends Node
## Run in a window: godot --path . res://tests/avatar_icons.tscn [-- ID JP items]
## Makes assets/icons/avatars: one sheet per country with every ready look on
## its flag, and every accessory and face part on a plain ball.

var _studio
var _sheets = {}
var _made = 0


func _ready():
	OS.vsync_enabled = false
	U.make_dir("res://assets/icons/avatars")
	_studio = LookStudio.new()
	add_child(_studio)
	_studio.connect("taken", self, "_on_taken")
	var names = []
	for a in OS.get_cmdline_args():
		if a.length() == 2 or a == "items":
			names.append(a)
	for country in Countries.all():
		if not names.empty() and not (country["id"] in names):
			continue
		var config = JsonData.load_dict(country["config"])
		var presets = AvatarLibrary.presets(country["id"])
		var ids = []
		for preset in presets:
			ids.append(preset["id"])
		var sheet = Image.new()
		var rows = int(ceil(ids.size() / float(AvatarLibrary.COLUMNS)))
		sheet.create(LookStudio.SIZE * AvatarLibrary.COLUMNS, LookStudio.SIZE * rows, false, Image.FORMAT_RGBA8)
		_sheets[country["id"]] = [sheet, ids]
		var flag = load(config["flag"])
		for i in presets.size():
			_studio.ask([country["id"], i], flag, AvatarLibrary.fitting(presets[i], config.get("rolls", true)))
	if names.empty() or "items" in names:
		var plain = ImageTexture.new()
		var cream = Image.new()
		cream.create(4, 4, false, Image.FORMAT_RGB8)
		cream.fill(Color("f0e4cf"))
		plain.create_from_image(cream)
		for choice in AccessoryLibrary.choices():
			var look = AvatarLibrary.PLAIN.duplicate(true)
			look["accessories"] = [{"type": choice[0], "color": choice[2]}]
			_studio.ask("item_" + choice[0], plain, look, 2.5 if choice[3] == "back" else 0.45)
		for part in [["eyes", FaceLibrary.EYES], ["brows", FaceLibrary.BROWS], ["cheeks", FaceLibrary.CHEEKS]]:
			for option in part[1]:
				var look = AvatarLibrary.PLAIN.duplicate(true)
				look[part[0]] = option[0]
				_studio.ask("%s_%s" % [part[0], option[0]], plain, look, 0.12, 1.45)


func _on_taken(key, image):
	_made += 1
	if typeof(key) == TYPE_STRING:
		image.save_png("res://assets/icons/avatars/%s.png" % key)
		return
	var cell = LookStudio.SIZE
	image.convert(Image.FORMAT_RGBA8)
	_sheets[key[0]][0].blit_rect(image, Rect2(0, 0, cell, cell), Vector2(key[1] % AvatarLibrary.COLUMNS, key[1] / AvatarLibrary.COLUMNS) * cell)


func _process(_delta: float):
	if _studio.is_busy():
		return
	for id in _sheets:
		_sheets[id][0].save_png("res://assets/icons/avatars/%s.png" % id)
		var file = File.new()
		file.open("res://assets/icons/avatars/%s.json" % id, File.WRITE)
		file.store_string(JSON.print({"looks": _sheets[id][1]}))
		file.close()
	print("%d avatar pictures" % _made)
	get_tree().quit()
