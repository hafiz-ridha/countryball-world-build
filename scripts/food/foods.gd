class_name Foods
extends Reference
## What there is to eat and drink. All dishes are kept in data/food/menus.json;
## each country has its own list. An id is written "food:<dish>".

## Where a Countryball holds its food.
const PLACE = Vector3(0, 0.34, -0.92)

var country = ""
var _menu = []


static func book():
	if St.food__catalogs.empty():
		St.food__catalogs = JsonData.load_dict("res://data/food/menus.json")
	return St.food__catalogs


func _init(country_name: String):
	country = country_name
	_menu = book()["menus"].get(country_name, [])


## The dishes of this country, food first and drinks after.
func ids():
	var eat = []
	var drink = []
	for dish in _menu:
		(drink if book()["foods"][dish]["drink"] else eat).append("food:" + dish)
	return eat + drink


## Known anywhere: a dish that was carried along stays what it is.
func has(id: String):
	return id.begins_with("food:") and book()["foods"].has(id.substr(5))


func of(id: String):
	return book()["foods"][id.substr(5)]


static func is_drink(id: String):
	return book()["foods"][id.substr(5)]["drink"]


static func mesh(id: String):
	return ModelLibrary.get_model("food_" + id.substr(5), Color.white).mesh


static func need_name(need: String):
	return book()["needs"][need]
