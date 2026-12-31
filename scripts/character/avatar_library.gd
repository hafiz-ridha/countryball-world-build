class_name AvatarLibrary
extends Reference
## Looks of a Countryball as plain data:
## {"eyes", "brows", "cheeks", "accessories": [{"type", "color"}]}.
## The flag is never part of a look, so it can not be hidden or changed.

const PLAIN = {"eyes": "round", "brows": "none", "cheeks": "none", "accessories": []}
const MAX_OWN = 24
## The pictures of ready looks: one sheet per country, tests/avatar_icons.tscn.
const FOLDER = "res://assets/icons/avatars/"
const COLUMNS = 6
const CELL = 104
const NAMES = ["Gaya Pasar", "Gaya Sore", "Gaya Juara", "Gaya Hujan", "Gaya Liburan", "Gaya Festival", "Gaya Santai", "Gaya Petualang",
		"Gaya Kota", "Gaya Kampung", "Gaya Bintang", "Gaya Kakak", "Gaya Adik", "Gaya Ayah", "Gaya Ibu", "Gaya Teman"]


static func presets(country_id: String):
	if St.avatar_library__presets == null:
		St.avatar_library__presets = JsonData.load_dict("res://data/characters/avatars.json")
	return St.avatar_library__presets.get(country_id, []) + St.avatar_library__presets.get("all", [])


## The picture of a ready look, or null.
static func picture(country_id: String, preset_id: String):
	var key = country_id + " " + preset_id
	if not St.avatar_pictures.has(key):
		var picture = null
		if not St.avatar_places.has(country_id):
			var list = FOLDER + country_id + ".json"
			St.avatar_places[country_id] = JsonData.load_dict(list).get("looks", []) if File.new().file_exists(list) else []
		var place = St.avatar_places[country_id].find(preset_id)
		if place >= 0:
			picture = AtlasTexture.new()
			picture.atlas = load(FOLDER + country_id + ".png")
			picture.region = Rect2(Vector2(place % COLUMNS, place / COLUMNS) * CELL, Vector2.ONE * CELL)
		St.avatar_pictures[key] = picture
	return St.avatar_pictures[key]


## Keeps what is known and fills in the rest. Reads any version of a save.
static func sanitize(look):
	var result = PLAIN.duplicate(true)
	if typeof(look) != TYPE_DICTIONARY:
		return result
	for part in [["eyes", FaceLibrary.EYES], ["brows", FaceLibrary.BROWS], ["cheeks", FaceLibrary.CHEEKS]]:
		if FaceLibrary.has(part[1], look.get(part[0])):
			result[part[0]] = look[part[0]]
	result["accessories"] = AccessoryLibrary.sanitize(look.get("accessories"))
	return result


## Some flags carry writing on the back, which stays visible: nothing hangs there.
static func fitting(look: Dictionary, can_roll: bool):
	var result = sanitize(look)
	if not can_roll:
		var kept = []
		for entry in result["accessories"]:
			if AccessoryLibrary.slot_of(entry["type"]) != "back":
				kept.append(entry)
		result["accessories"] = kept
	return result


static func apply(visual, look: Dictionary):
	visual.set_face(look["eyes"], look["brows"], look["cheeks"])
	visual.set_accessories(look["accessories"])


static func random():
	var result = PLAIN.duplicate(true)
	result["eyes"] = U.pick(FaceLibrary.EYES)[0]
	result["brows"] = U.pick(FaceLibrary.BROWS)[0]
	result["cheeks"] = U.pick(FaceLibrary.CHEEKS)[0]
	for slot in AccessoryLibrary.SLOTS:
		if randf() < {"head": 0.75, "hair": 0.3, "eyewear": 0.3, "neck": 0.45, "outfit": 0.4, "back": 0.25, "side": 0.2, "special": 0.2}[slot[0]]:
			var choices = []
			for entry in AccessoryLibrary.choices():
				if entry[3] == slot[0]:
					choices.append(entry)
			var choice = U.pick(choices)
			result["accessories"].append({"type": choice[0], "color": choice[2] if randf() < 0.5 else U.pick(AccessoryLibrary.COLORS)})
	return result


## Looks that the player kept, shared by every world of this device.
static func own():
	var result = []
	var saved = SaveManager.load_settings().get("avatars")
	if typeof(saved) == TYPE_ARRAY:
		for entry in saved:
			if typeof(entry) == TYPE_DICTIONARY and result.size() < MAX_OWN:
				var look = sanitize(entry)
				look["name"] = str(entry.get("name", NAMES[0])).left(24)
				result.append(look)
	return result


static func keep(list: Array):
	SaveManager.set_setting("avatars", list)


static func free_name(list: Array, after = ""):
	var used = []
	for entry in list:
		used.append(entry["name"])
	var from = NAMES.find(after) + 1
	for i in NAMES.size():
		var name_now = NAMES[(from + i) % NAMES.size()]
		if not (name_now in used):
			return name_now
	return U.t("Gaya %d") % (list.size() + 1)
