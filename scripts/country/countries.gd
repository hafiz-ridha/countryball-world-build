class_name Countries
extends Reference
## The countries a player can visit, from data/countries/index.json. Only one
## country world is loaded at a time.

const INDEX = "res://data/countries/index.json"
const LOADER = "res://scenes/main_menu/loading.tscn"
const GLOBE = "res://scenes/globe/globe.tscn"




static func all():
	if St.countries__all.empty():
		St.countries__all = JsonData.load_dict(INDEX)["countries"]
	return St.countries__all


## The country visited last, or the first one.
static func current():
	var id = SaveManager.load_settings().get("country")
	for country in all():
		if country["id"] == id:
			return country
	return all()[0]


static func go_to_globe(tree):
	tree.paused = false
	tree.change_scene(GLOBE)


## Leaves the running scene; the loading screen then opens the country.
static func travel(id: String, tree):
	SaveManager.set_setting("country", id)
	tree.paused = false
	tree.change_scene(LOADER)
