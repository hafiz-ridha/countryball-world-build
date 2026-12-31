class_name CountryGuide
extends Reference
## What the player found out and tried in a country. Nothing here is needed to
## play, nothing runs out, and there are no points.

const ACTIVITIES = [["drive", "Mengemudi"], ["swing", "Naik ayunan"], ["slide", "Main perosotan"], ["seesaw", "Main jungkat-jungkit"], ["ball", "Main bola"],
		["score", "Memasukkan bola"], ["swim", "Berenang"], ["fish", "Memancing"], ["catch", "Mendapat ikan"], ["picnic", "Piknik"], ["sit", "Duduk santai"],
		["treat", "Memilih makanan"], ["eat", "Makan dan minum"], ["cook", "Memasak"], ["share", "Berbagi makanan"], ["drum", "Menabuh"], ["stage", "Tampil di panggung"], ["look", "Melihat pemandangan"], ["board", "Membaca papan"]]

var facts = []
## Country id -> {"facts": [index], "done": [activity]}
var _id = ""
var _known = []
var _done = []


func setup(id: String, name_of_file: String):
	_id = id
	facts = JsonData.load_dict("res://data/guide/%s.json" % name_of_file).get("facts", [])
	var saved = SaveManager.load_settings().get("guide_" + id)
	if typeof(saved) == TYPE_DICTIONARY:
		for i in saved.get("facts", []):
			if (typeof(i) == TYPE_REAL or typeof(i) == TYPE_INT) and int(i) < facts.size() and not (int(i) in _known):
				_known.append(int(i))
		for entry in saved.get("done", []):
			if typeof(entry) == TYPE_STRING and not (entry in _done):
				_done.append(entry)


## A fact that was not shown before, as long as there are any.
func next_fact():
	if facts.empty():
		return ""
	var fresh = []
	for i in facts.size():
		if not (i in _known):
			fresh.append(i)
	var index = U.pick(fresh) if not fresh.empty() else randi() % facts.size()
	if not (index in _known):
		_known.append(index)
		_keep()
	return facts[index]["text"]


## What the passport says about a country, without loading its world.
static func summary(id: String):
	var saved = SaveManager.load_settings().get("guide_" + id)
	saved = saved if typeof(saved) == TYPE_DICTIONARY else {}
	var done = saved.get("done", []) if typeof(saved.get("done")) == TYPE_ARRAY else []
	var found = saved.get("facts", []) if typeof(saved.get("facts")) == TYPE_ARRAY else []
	var photos = 0
	var album = SaveManager.load_settings().get("album", {})
	if typeof(album) == TYPE_DICTIONARY:
		for entry in album.values():
			photos += int(typeof(entry) == TYPE_DICTIONARY and entry.get("country") == id)
	var extra = int("visited" in done) + int("landmark" in done)
	return {"visited": not done.empty() or not found.empty(), "facts": found.size(), "done": done.size() - extra, "landmark": "landmark" in done, "photos": photos}


func note(activity: String):
	if activity in _done:
		return
	_done.append(activity)
	_keep()


func knows(index: int):
	return index in _known


func has_done(activity: String):
	return activity in _done


func known():
	return _known.size()


func _keep():
	SaveManager.set_setting("guide_" + _id, {"facts": _known, "done": _done})
