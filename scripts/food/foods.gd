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


## Fruit and vegetables are written "food:need_<name>" and look like the
## ingredient that they are.
static func mesh(id: String):
	return ModelLibrary.get_model(id.substr(5) if id.begins_with("food:need_") else "food_" + id.substr(5), Color.white).mesh


## Home cooking, which is the same in every country.
static func home_ids():
	return _as_ids(book()["cook"]["home"])


static func fresh_ids():
	return _as_ids(book()["cook"]["fresh"])


static func _as_ids(names: Array):
	var result = []
	for one in names:
		result.append("food:" + one)
	return result


## The tool that a dish is made with.
static func tool_of(id: String):
	var dish = id.substr(5)
	return book()["foods"][dish].get("tool", book()["cook"]["also"].get(dish, "pot"))


## What comes out when these things meet in this tool. There is always a dish:
## the one that fits best, or a bit of everything.
static func cook(tool_id: String, inside: Array):
	var data = book()["cook"]
	var best = data["any"][tool_id]
	var most = -1
	for dish in data["home"] + data["also"].keys():
		if tool_of("food:" + dish) != tool_id:
			continue
		var needs = book()["foods"][dish]["needs"]
		if not (needs[0] in inside):
			continue
		var score = 0
		for one in inside:
			score += 4 if one in needs else -4
		score -= needs.size()
		if score > most:
			most = score
			best = dish
	return "food:" + best


static func need_name(need: String):
	return book()["needs"][need]
