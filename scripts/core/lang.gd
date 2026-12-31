class_name Lang
extends Reference
## The language of the game. All texts are written in Indonesian; the other
## languages are lists of the same sentences in data/lang. What a list does
## not hold is shown in Indonesian.

const ALL = [["id", "Indonesia"], ["en", "English"]]


static func now():
	var saved = SaveManager.load_settings().get("language", "id")
	for entry in ALL:
		if entry[0] == saved:
			return saved
	return "id"


## Makes the saved choice hold. Texts that were already looked up are read anew.
static func use():
	var id = now()
	if id != "id" and not (id in St.lang__loaded):
		St.lang__loaded.append(id)
		var list = Translation.new()
		list.locale = id
		var words = JsonData.load_dict("res://data/lang/%s.json" % id)
		for text in words:
			list.add_message(text, words[text])
		TranslationServer.add_translation(list)
	TranslationServer.set_locale(id)
	St.countries__all = []
