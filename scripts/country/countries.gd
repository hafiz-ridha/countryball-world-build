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
	# On the way the wish counts, also when the settings could not be written.
	if St.travelling_to != "":
		id = St.travelling_to
	for country in all():
		if country["id"] == id:
			return country
	return all()[0]


static func find(id: String):
	for country in all():
		if country["id"] == id:
			return country
	return all()[0]


static func go_to_globe(tree):
	hide_cover(tree)
	St.country_open = ""
	tree.paused = false
	tree.change_scene(GLOBE)


## Leaves the running scene; the loading screen then opens the country.
static func travel(id: String, tree, as_guest = false):
	if not as_guest:
		SaveManager.set_setting("country", id)
		St.visiting = {}
	St.travelling_to = id
	St.travel_from = St.country_open
	St.travel_shown = 0.0
	tree.paused = false
	show_cover(id, tree)
	tree.change_scene(LOADER)


## A picture that is there at once: leaving a world or the globe takes a moment,
## and a press that shows nothing looks like a press that did nothing.
static func show_cover(id: String, tree):
	var layer = CanvasLayer.new()
	layer.name = "TravelCover"
	layer.layer = 99
	for country in all():
		if country["id"] == id:
			var cover = load("res://scripts/ui/travel_picture.gd").new()
			cover.setup(country)
			layer.add_child(cover)
	tree.root.add_child(layer)


static func hide_cover(tree):
	var cover = tree.root.get_node_or_null("TravelCover")
	if cover != null:
		cover.queue_free()
