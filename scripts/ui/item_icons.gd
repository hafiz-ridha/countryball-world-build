class_name ItemIcons
extends Reference
## The little pictures of things to build and to eat: one sheet per country,
## and one for all food. tests/icons.tscn draws them.

const FOLDER = "res://assets/icons/sheets/"
const SIZE = Vector2(96, 72)
const COLUMNS = 16
## The pictures of the Academy are shown large.
const LARGE = {"learn": Vector2(144, 108)}


static func of(sheet: String, id: String):
	var key = sheet + " " + id
	if St.item_icons.has(key):
		return St.item_icons[key]
	if not St.icon_places.has(sheet):
		St.icon_places[sheet] = JsonData.load_dict(FOLDER + sheet + ".json") if File.new().file_exists(FOLDER + sheet + ".json") else {}
	var place = St.icon_places[sheet].get(id)
	if place == null:
		return null
	var atlas = load(FOLDER + sheet + ".png")
	if atlas == null:
		return null  # not kept, so that the next look tries again
	var picture = AtlasTexture.new()
	picture.atlas = atlas
	var size = LARGE.get(sheet, SIZE)
	picture.region = Rect2(Vector2(int(place) % COLUMNS, int(place) / COLUMNS) * size, size)
	St.item_icons[key] = picture
	return picture
