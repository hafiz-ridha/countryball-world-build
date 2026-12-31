class_name Inventory
extends Reference
## The nine quick slots of one player in one country. Everything in the game is
## free, so a slot only remembers what it is and in which colour. A slot is
## {"id", "color"}; food is written "food:<id>" and a tool "tool:<id>".

signal changed

const SLOTS = 9
const FILTERS = [["Semua", "", ""], ["Kecil", "size", "kecil"], ["Sedang", "size", "sedang"], ["Besar", "size", "besar"], ["Tradisional", "style", "tradisional"], ["Modern", "style", "modern"]]
const TOOLS = {"tool:hand": ["Tangan", "wave"], "tool:build": ["Palu", "build"], "tool:area": ["Penanda Area", "area"], "tool:cook": ["Masak Bebas", "pot"], "tool:photo": ["Kamera", "cam"], "tool:guide": ["Buku Panduan", "book"]}
## What the shelves of the catalogue are called in the bag.
const GROUPS = [["blocks", "Balok", "grid"], ["buildings", "Bangunan", "city"], ["roads", "Jalan & Fasilitas", "land"], ["decor", "Perabot & Hiasan", "ribbon"], ["nature", "Alam", "village"],
		["vehicles", "Kendaraan", "train"], ["food", "Makanan & Minuman", "food"], ["home", "Dapur", "pot"], ["fresh", "Buah & Sayur", "apple"], ["tools", "Alat", "gear"], ["special", "Istimewa", "star"]]
const OF_SHELF = {"blocks": "blocks", "transport": "roads", "utility": "roads", "road": "roads", "nature": "nature", "decor": "decor", "landmark": "special"}

var slots = []
## -1 is an empty hand.
var index: int = -1
var second = false

var _country = ""
var _catalog
var _foods


func _init(country: String, catalog, foods, is_second = false):
	_country = country
	_catalog = catalog
	_foods = foods
	second = is_second
	var saved = SaveManager.load_settings().get(_key())
	for i in SLOTS:
		var slot = saved[i] if typeof(saved) == TYPE_ARRAY and i < saved.size() else null
		slots.append(_checked(slot))
	if typeof(saved) != TYPE_ARRAY:
		_fill()


func _key():
	return ("hotbar2_" if second else "hotbar_") + _country


## A thing this version does not know leaves its slot empty.
func _checked(slot):
	if typeof(slot) != TYPE_DICTIONARY or typeof(slot.get("id")) != TYPE_STRING or not knows(slot["id"]):
		return null
	var color = slot.get("color", 0)
	return {"id": slot["id"], "color": int(color) if typeof(color) in [TYPE_REAL, TYPE_INT] else 0}


## Something of everything for a new player.
func _fill():
	var wanted = []
	for shelf in ["homes", "road", "nature", "decor"]:
		var list = _catalog.in_category(shelf)
		if not list.empty():
			wanted.append(list[0]["id"])
	wanted += ["block_brick", "block_wood"]
	var foods = _foods.ids()
	wanted += [foods[0], foods[-1]] if foods.size() > 1 else []
	wanted.append("tool:photo")
	if second:
		wanted = foods.slice(0, SLOTS - 1)
	for i in min(SLOTS, wanted.size()):
		slots[i] = {"id": wanted[i], "color": 0} if knows(wanted[i]) else null


func save():
	SaveManager.set_setting(_key(), slots)


func knows(id: String):
	return TOOLS.has(id) or _foods.has(id) or _catalog.items.has(id)


func held():
	return slots[index] if index >= 0 else null


func choose(i: int):
	index = -1 if i == index else i
	emit_signal("changed")


## The next slot with something in it; past the ends the hand is empty.
func step(by: int):
	for _i in SLOTS + 1:
		index = posmod(index + 1 + by, SLOTS + 1) - 1
		if index < 0 or slots[index] != null:
			break
	emit_signal("changed")


func put(i: int, id, color = 0):
	slots[i] = {"id": id, "color": color} if id != null else null
	save()
	emit_signal("changed")


func swap(a: int, b: int):
	var kept = slots[a]
	slots[a] = slots[b]
	slots[b] = kept
	save()
	emit_signal("changed")


func name_of(id: String):
	if TOOLS.has(id):
		return TOOLS[id][0]
	if _foods.has(id):
		return _foods.of(id)["name"]
	return _catalog.items[id]["name"]


func picture_of(id: String):
	if TOOLS.has(id):
		return load("res://assets/icons/menu/%s.svg" % TOOLS[id][1])
	if _foods.has(id):
		return ItemIcons.of("food", id.substr(5))
	return ItemIcons.of(_country, id)


## The ids that a filter leaves. Where nothing fits it leaves them all: a shelf
## that holds something never looks empty.
static func filtered(catalog, ids: Array, which: int):
	var filter = FILTERS[which]
	if filter[1] == "":
		return ids
	var result = []
	for id in ids:
		if catalog.items.has(id) and catalog.items[id].get(filter[1]) == filter[2]:
			result.append(id)
	return result if not result.empty() else ids


## Everything of one group, in the order of the catalogue.
func group(name: String):
	match name:
		"tools":
			return TOOLS.keys()
		"food":
			return _foods.ids()
		"home":
			return ["tool:cook"] + Foods.home_ids()
		"fresh":
			return Foods.fresh_ids()
	var result = []
	for item in _catalog.items.values():
		if group_of(item) == name:
			result.append(item["id"])
	return result


static func group_of(item: Dictionary):
	if item.has("drive"):
		return "vehicles"
	return OF_SHELF.get(item["category"], "buildings")


## One line about a thing, for the bottom of the bag.
func about(id: String):
	if TOOLS.has(id):
		return {"tool:hand": "Tangan kosong untuk menyapa dan bermain.", "tool:build": "Membuka mode bangun.", "tool:area": "Menandai area untuk memindah atau menyalin banyak benda.",
				"tool:cook": "Pilih alat dan bahan sendiri. Apa pun yang dicampur, hasilnya selalu enak!", "tool:photo": "Membuka mode foto.", "tool:guide": "Membuka panduan negara ini."}[id]
	if _foods.has(id):
		return _foods.of(id).get("about", "")
	var item = _catalog.items[id]
	var size = _catalog.footprint(id)
	return U.t("Tapak %d x %d meter, %d pilihan warna.") % [int(size.x), int(size.y), _catalog.color_count(id)]
