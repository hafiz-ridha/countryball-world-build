class_name Academy
extends Reference
## The Countryball Academy: what can be learned, how far one is, and the task
## that is being done in the world. Nothing can be failed and nothing runs out.

const FILE = "res://data/academy/academy.json"
const LEVELS = [["6-7 tahun", "6-7 years"], ["7-8 tahun", "7-8 years"], ["8-9 tahun", "8-9 years"]]


static func book():
	if St.academy.empty():
		St.academy = JsonData.load_dict(FILE)
	return St.academy


## Texts are kept in both languages, [Indonesian, English].
static func said(both):
	return both[1] if Lang.now() == "en" else both[0]


## {"stars": {lesson: 1..3}, "level": 1..3, "mission": {...}}
static func kept():
	var saved = SaveManager.load_settings().get("academy")
	saved = saved.duplicate(true) if typeof(saved) == TYPE_DICTIONARY else {}
	if typeof(saved.get("stars")) != TYPE_DICTIONARY:
		saved["stars"] = {}
	return saved


static func level():
	var value = kept().get("level", 1)
	return U.clampi(int(value), 1, 3) if typeof(value) in [TYPE_INT, TYPE_REAL] else 1


static func set_level(value: int):
	var now = kept()
	now["level"] = value
	SaveManager.set_setting("academy", now)


static func stars_of(lesson_id: String):
	var value = kept()["stars"].get(lesson_id, 0)
	return U.clampi(int(value), 0, 3) if typeof(value) in [TYPE_INT, TYPE_REAL] else 0


## Keeps the best result. True when a subject was completed by it.
static func give(lesson_id: String, stars: int):
	var before = has_badge(subject_of(lesson_id))
	var now = kept()
	now["stars"][lesson_id] = max(stars_of(lesson_id), stars)
	SaveManager.set_setting("academy", now)
	return not before and has_badge(subject_of(lesson_id))


static func total():
	var sum = 0
	for subject in book()["subjects"]:
		for lesson in subject["lessons"]:
			sum += stars_of(lesson["id"])
	return sum


static func most():
	var sum = 0
	for subject in book()["subjects"]:
		sum += subject["lessons"].size() * 3
	return sum


static func subject(id: String):
	for one in book()["subjects"]:
		if one["id"] == id:
			return one
	return null


static func subject_of(lesson_id: String):
	for one in book()["subjects"]:
		for lesson in one["lessons"]:
			if lesson["id"] == lesson_id:
				return one["id"]
	return ""


static func lesson(id: String):
	for one in book()["subjects"]:
		for entry in one["lessons"]:
			if entry["id"] == id:
				return entry
	return null


## Every lesson of the subject was done at least once.
static func has_badge(subject_id: String):
	var one = subject(subject_id)
	if one == null:
		return false
	for entry in one["lessons"]:
		if stars_of(entry["id"]) == 0:
			return false
	return true


## Three stars for hardly a slip, and never fewer than one.
static func stars_for(slips: int):
	return 3 if slips <= 1 else 2 if slips <= 3 else 1
