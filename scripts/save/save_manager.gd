extends Node
## Independent, versioned world saves: WorldSaves/<country>/slot_<n>.json

## 2 adds a name, the day it began, the time played, a face and a guide. Worlds of
## version 1 are read as they are and written as version 2.
const VERSION = 2
const SLOT_COUNT = 6
const BACKUPS = 3
const BACKUP_FORMAT = "countryball-world-backup"

var storage = preload("res://scripts/save/save_storage.gd").new()
## Tests point this elsewhere so they never touch real saves.
var root = "WorldSaves"
## Names a player can pick without a keyboard.
const NAMES = ["Dunia Kita", "Kota Ceria", "Kampung Damai", "Negeri Pelangi", "Kota Impian", "Desa Bahagia", "Pulau Bintang", "Kota Taman",
		"Lembah Hijau", "Kota Matahari", "Dunia Kakak", "Dunia Adik", "Dunia Keluarga", "Kota Sahabat"]

var _settings = {}
var _settings_of = ""


## `objects` may be given as text, which spares writing all of it anew.
func save_world(country_id: String, slot: int, data: Dictionary, objects = ""):
	return storage.write(_path(country_id, slot), _world_text(country_id, slot, data, objects))


## The same over several frames; `done` hears whether it worked.
func save_world_gently(country_id: String, slot: int, data: Dictionary, objects: String, done):
	storage.begin(_path(country_id, slot), _world_text(country_id, slot, data, objects), done)
	set_process(true)


func _ready():
	pause_mode = PAUSE_MODE_PROCESS
	set_process(false)


func _process(_delta: float):
	storage.step()
	if not storage.is_busy():
		set_process(false)


## Nothing is left half written when the game goes away.
func _notification(what: int):
	if what in [NOTIFICATION_WM_QUIT_REQUEST, NOTIFICATION_WM_FOCUS_OUT, NOTIFICATION_EXIT_TREE]:
		storage.finish()


func _world_text(country_id: String, slot: int, data: Dictionary, objects: String):
	var record = data.duplicate()
	record["version"] = VERSION
	record["country_id"] = country_id
	record["saved_at"] = Time.get_datetime_string_from_system(false, true)
	if not record.has("name"):
		record["name"] = U.t("Dunia %d") % slot
	if not record.has("created_at"):
		record["created_at"] = record["saved_at"]
	if objects == "":
		return JSON.print(record)
	record.erase("objects")
	var text = JSON.print(record)
	return text.left(text.length() - 1) + ",\"objects\":" + objects + "}"


## Returns an empty dictionary when the slot has no usable save.
func load_world(country_id: String, slot: int):
	var path = _path(country_id, slot)
	for candidate in [path, path + ".bak"]:
		var data = _parse(storage.read(candidate), country_id)
		if not data.empty():
			return data
	return {}


## True when a file exists that this version cannot read. It must not be overwritten.
func is_unreadable(country_id: String, slot: int):
	return storage.read(_path(country_id, slot)) != "" and load_world(country_id, slot).empty()


## Settings of this device, shared by every world.
func load_settings():
	# Kept in memory: a memory card is slow and this is asked for often.
	if _settings_of != root:
		_settings_of = root
		_settings = _dictionary(storage.read(root + "/settings.json"))
		if _settings.empty():
			_settings = _dictionary(storage.read(root + "/settings.json.bak"))
	return _settings


func set_setting(key: String, value):
	var settings = load_settings()
	settings[key] = value
	storage.write(root + "/settings.json", JSON.print(settings))


func last_slot(country_id: String):
	return U.clampi(storage.read("%s/%s/last_slot" % [root, country_id]).to_int(), 1, SLOT_COUNT)


func set_last_slot(country_id: String, slot: int):
	storage.write("%s/%s/last_slot" % [root, country_id], str(slot))


## When a world was saved, in words; a console without a date gives only that.
func when(data: Dictionary):
	var text = str(data.get("saved_at", ""))
	return "Tersimpan" if text.begins_with("0000") else text


## What the globe shows about a slot: {"state": "empty", "unreadable" or "ok"}.
func summary(country_id: String, slot: int):
	if is_unreadable(country_id, slot):
		return {"state": "unreadable"}
	var data = load_world(country_id, slot)
	if data.empty():
		return {"state": "empty"}
	var landmark = data.get("landmark")
	return {
		"state": "ok",
		"saved_at": when(data),
		"name": data["name"],
		"minutes": int(data["played"] / 60.0),
		"objects": (data["objects"]).size(),
		"landmark": typeof(landmark) == TYPE_DICTIONARY and typeof((landmark).get("placed")) == TYPE_BOOL and landmark["placed"],
	}


func rename_world(country_id: String, slot: int, name_now: String):
	return _change(country_id, slot, "name", name_now)


## The next name of the list that no other world of this country has.
func next_name(country_id: String, slot: int):
	var used = []
	for other in range(1, SLOT_COUNT + 1):
		if other != slot:
			used.append(load_world(country_id, other).get("name", ""))
	var from = NAMES.find(load_world(country_id, slot).get("name", "")) + 1
	for i in NAMES.size():
		var name_now = NAMES[(from + i) % NAMES.size()]
		if not (name_now in used):
			return name_now
	return U.t("Dunia %d") % slot


## The first slot without a world, 0 when all are taken.
func first_empty(country_id: String, except = 0):
	for slot in range(1, SLOT_COUNT + 1):
		if slot != except and storage.read(_path(country_id, slot)) == "" and load_world(country_id, slot).empty():
			return slot
	return 0


## Copies a world to the first empty slot. Returns that slot, 0 when none is free.
func duplicate_world(country_id: String, slot: int):
	var data = load_world(country_id, slot)
	if data.empty():
		return 0
	for other in range(1, SLOT_COUNT + 1):
		if storage.read(_path(country_id, other)) == "" and load_world(country_id, other).empty():
			data = data.duplicate()
			data["name"] = str(data["name"]).left(18) + " (salinan)"
			storage.write(_path(country_id, other), JSON.print(data))
			return other
	return 0


## Takes a world away. The last one that was taken away can be brought back.
func delete_world(country_id: String, slot: int):
	var text = storage.read(_path(country_id, slot))
	if text == "":
		text = storage.read(_path(country_id, slot) + ".bak")
	if text != "" and not storage.write("%s/%s/deleted.json" % [root, country_id], JSON.print({"slot": slot, "text": text})):
		return false
	storage.remove(_path(country_id, slot))
	storage.remove(_path(country_id, slot) + ".bak")
	return true


## Keeps the world as it was when it was opened: the last three visits.
func keep_backup(country_id: String, slot: int):
	var text = storage.read(_path(country_id, slot))
	if _parse(text, country_id).empty() or text == storage.read(_backup(country_id, slot, 1)):
		return
	for i in range(BACKUPS - 1, 0, -1):
		var older = storage.read(_backup(country_id, slot, i))
		if older != "":
			storage.write_plain(_backup(country_id, slot, i + 1), older)
	storage.write_plain(_backup(country_id, slot, 1), text)


## [{"index", "saved_at", "objects"}], newest first.
func backups(country_id: String, slot: int):
	var result = []
	for i in range(1, BACKUPS + 1):
		var data = _parse(storage.read(_backup(country_id, slot, i)), country_id)
		if not data.empty():
			result.append({"index": i, "saved_at": when(data), "objects": data["objects"].size()})
	return result


## Puts a kept world back; the present one takes its place among the kept.
func use_backup(country_id: String, slot: int, index: int):
	var text = storage.read(_backup(country_id, slot, index))
	if _parse(text, country_id).empty():
		return false
	var now = storage.read(_path(country_id, slot))
	if not storage.write(_path(country_id, slot), text):
		return false
	if now != "":
		storage.write_plain(_backup(country_id, slot, index), now)
	return true


func _backup(country_id: String, slot: int, index: int):
	return "%s/%s/kept_%d_%d.json" % [root, country_id, slot, index]


func can_bring_back(country_id: String):
	return not _dictionary(storage.read("%s/%s/deleted.json" % [root, country_id])).empty()


## Returns the slot, 0 when there was no room or nothing to bring back.
func bring_back(country_id: String):
	var kept = _dictionary(storage.read("%s/%s/deleted.json" % [root, country_id]))
	if _parse(str(kept.get("text", "")), country_id).empty():
		return 0
	var order = [int(kept.get("slot", 1))] + range(1, SLOT_COUNT + 1)
	for slot in order:
		if slot >= 1 and slot <= SLOT_COUNT and storage.read(_path(country_id, slot)) == "" and load_world(country_id, slot).empty():
			if storage.write(_path(country_id, slot), kept["text"]):
				storage.remove("%s/%s/deleted.json" % [root, country_id])
				storage.remove("%s/%s/deleted.json.bak" % [root, country_id])
				return slot
	return 0


func _change(country_id: String, slot: int, key: String, value):
	var data = load_world(country_id, slot)
	if data.empty() or is_unreadable(country_id, slot):
		return false
	data = data.duplicate()
	data[key] = value
	return storage.write(_path(country_id, slot), JSON.print(data))


## Where the small picture of a world is, under user://.
func picture_of(country_id: String, slot: int):
	return "%s/%s/slot_%d.png" % [root, country_id, slot]


## A small picture of the screen, without the words round its edge.
func keep_picture(country_id: String, slot: int, image):
	if image == null or image.get_width() < 64:
		return
	var size = image.get_size()
	var part = image.get_rect(Rect2((size * 0.16).floor(), (size * 0.68).floor()))
	part.resize(320, 180, Image.INTERPOLATE_BILINEAR)
	var file = File.new()
	if file.open("user://" + picture_of(country_id, slot), File.WRITE) == OK:
		file.store_buffer(part.save_png_to_buffer())
		file.close()


## Texture of a PNG file, `width` wide (0 for its own size), or null.
func read_picture(path: String, width: int):
	var file = File.new()
	if not file.file_exists(path) or file.open(path, File.READ) != OK:
		return null
	var bytes = file.get_buffer(file.get_len())
	file.close()
	# An interrupted write leaves something that is no picture.
	if bytes.size() < 32 or bytes[1] != 0x50 or bytes[2] != 0x4E:
		return null
	var image = Image.new()
	if image.load_png_from_buffer(bytes) != OK or image.get_width() < 1:
		return null
	if width > 0:
		image.resize(width, U.maxi(int(image.get_height() * float(width) / image.get_width()), 1), Image.INTERPOLATE_BILINEAR)
	var texture = ImageTexture.new()
	texture.create_from_image(image, Texture.FLAG_FILTER)
	return texture


## Every readable world of every country as one text.
func export_backup():
	var worlds = {}
	for country in Countries.all():
		var slots = {}
		for slot in range(1, SLOT_COUNT + 1):
			var data = load_world(country["id"], slot)
			if not data.empty():
				slots[str(slot)] = data
		worlds[country["id"]] = slots
	return JSON.print({"format": BACKUP_FORMAT, "version": VERSION, "worlds": worlds,
			"made_at": Time.get_datetime_string_from_system(false, true)}, "\t")


## Reads a backup without writing anything. {"worlds": [[country, slot, data]]}
## or {"error": sentence}.
func read_backup(text: String):
	var backup = _dictionary(text)
	if typeof(backup.get("format")) != TYPE_STRING or backup["format"] != BACKUP_FORMAT or typeof(backup.get("worlds")) != TYPE_DICTIONARY:
		return {"error": "Berkas itu bukan cadangan Countryball World."}
	var found = []
	var refused: int = 0
	for country in Countries.all():
		var slots = backup["worlds"].get(country["id"])
		if not typeof(slots) == TYPE_DICTIONARY:
			continue
		for slot in range(1, SLOT_COUNT + 1):
			if not (slots).has(str(slot)):
				continue
			var entry = slots[str(slot)]
			var data = _check(entry, country["id"]) if typeof(entry) == TYPE_DICTIONARY else {}
			if data.empty():
				refused += 1
			else:
				found.append([country["id"], slot, data])
	if found.empty():
		return {"error": "Tidak ada dunia yang bisa dibaca di cadangan itu."}
	return {"worlds": found, "refused": refused}


## Writes the worlds from read_backup. Slots that the backup does not mention
## stay as they are. Returns how many were written.
func restore_backup(worlds: Array):
	var written: int = 0
	for entry in worlds:
		written += int(storage.write(_path(entry[0], entry[1]), JSON.print(entry[2], "\t")))
	return written


func _parse(text: String, country_id: String):
	return _check(_dictionary(text), country_id)


## Contents of a JSON text, empty when it is not a dictionary.
func _dictionary(text: String):
	if text.empty():
		return {}
	var parsed = JSON.parse(text)
	return parsed.result if parsed.error == OK and typeof(parsed.result) == TYPE_DICTIONARY else {}


## The data itself when it is a save this version understands, otherwise {}.
func _check(data: Dictionary, country_id: String):
	if data.get("country_id") != country_id or not typeof(data.get("objects")) == TYPE_ARRAY:
		return {}
	var version = data.get("version")
	if not (typeof(version) == TYPE_REAL or typeof(version) == TYPE_INT) or int(version) > VERSION or int(version) < 1:
		return {}
	# What version 1 did not know yet.
	if typeof(data.get("name")) != TYPE_STRING or data["name"] == "":
		data["name"] = "Dunia Lama"
	data["name"] = data["name"].left(32)
	if typeof(data.get("created_at")) != TYPE_STRING:
		data["created_at"] = str(data.get("saved_at", ""))
	if typeof(data.get("played")) != TYPE_REAL and typeof(data.get("played")) != TYPE_INT:
		data["played"] = 0.0
	return data


func _path(country_id: String, slot: int):
	return "%s/%s/slot_%d.json" % [root, country_id, slot]
