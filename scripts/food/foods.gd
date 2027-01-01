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


## How much a thing makes a dish what it is: [it is on the list, it is in but
## not on the list, it is on the list but not in].
const WEIGHTS = {"base": [6.0, -8.0, -1.5], "main": [6.0, -5.0, -1.5], "greens": [2.0, -1.0, -0.2], "fruit": [3.0, -2.0, -0.6], "taste": [1.0, -0.3, -0.2], "drink": [6.0, -4.0, -1.5]}
## Noodles are noodles, whatever they are cooked in.
const WET = ["pot", "blender"]
const NEXT_TOOLS = {"pot": ["pan"], "pan": ["pot", "grill"], "grill": ["pan", "pot", "oven"], "oven": ["grill", "pan"], "bowl": [], "blender": []}


static func _shelf_of(need: String):
	if need in ["noodle", "rice", "bread"]:
		return "base"
	if need in ["milk", "water", "ice", "sugar"]:
		return "taste"
	var shelves = book()["cook"]["shelves"]
	for shelf in shelves:
		if need in shelves[shelf]:
			return shelf
	return "taste"


## What must be in before it may be called by this name.
static func key_of(dish: String):
	return book()["cook"]["key"].get(dish, [book()["foods"][dish]["needs"][0]])


## What comes out when these things meet in this tool: the dish that is closest
## to what is in. A dish of the country itself wins from one that fits as well.
## `wish` is the recipe that was opened: some dishes are made of the same things.
static func cook(tool_id: String, inside: Array, country_name: String = "", wish: String = ""):
	if wish != "" and _is_complete(wish.substr(5), inside):
		return wish
	var data = book()["cook"]
	var own = book()["menus"].get(country_name, [])
	var mix = book()["foods"][data["any"][tool_id]]["needs"]
	var all_in = inside.size() == mix.size()
	for one in mix:
		all_in = all_in and one in inside
	if all_in:
		return "food:" + data["any"][tool_id]
	# Who has put in all of a recipe gets that dish, also from another tool.
	var whole = _complete(tool_id, inside, own)
	if whole != "":
		return "food:" + whole
	var best = ""
	var most = -1000.0
	for dish in data["home"] + data["also"].keys():
		var its_tool = tool_of("food:" + dish)
		var drink = book()["foods"][dish]["drink"]
		var score = 0.0
		if its_tool != tool_id:
			# From another tool only drinks, and what is really about its meat, rice or noodles.
			if drink and tool_id in WET and its_tool in WET:
				score = -1.2
			elif not drink and its_tool in NEXT_TOOLS[tool_id] and _shelf_of(key_of(dish)[0]) in ["base", "main"]:
				score = -30.0
			else:
				continue
		if dish == data["any"][its_tool] and its_tool != "blender":
			continue
		var fits = true
		for one in key_of(dish):
			fits = fits and one in inside
		if not fits:
			continue
		var needs = book()["foods"][dish]["needs"]
		var missing = 0
		for one in inside:
			score += WEIGHTS[_shelf_of(one)][0 if one in needs else 1]
			missing += int(not one in needs)
		for one in needs:
			if not one in inside:
				score += WEIGHTS[_shelf_of(one)][2]
				missing += 1
		var near = dish in own or dish in data["home"]
		score += (3.0 if missing == 0 and near else 0.0) + (0.9 if dish in own else (0.5 if near or dish in data["common"] else 0.0))
		if score > most:
			most = score
			best = dish
	if best != "":
		return "food:" + best
	var counts = {"greens": 0, "fruit": 0}
	for one in inside:
		if counts.has(_shelf_of(one)):
			counts[_shelf_of(one)] += 1
	var most_of = "greens" if counts["greens"] >= counts["fruit"] else "fruit"
	return "food:" + (data["mostly"][tool_id].get(most_of, data["any"][tool_id]) if counts[most_of] > 0 else data["any"][tool_id])


static func _is_complete(dish: String, inside: Array):
	var needs = book()["foods"][dish]["needs"]
	if needs.empty() or needs.size() != inside.size():
		return false
	for one in needs:
		if not one in inside:
			return false
	return true


static func _complete(tool_id: String, inside: Array, own: Array):
	var data = book()["cook"]
	var best = ""
	var most = 0
	# Those that the book and the bag of this country tell about.
	for dish in own + data["home"]:
		if not _is_complete(dish, inside):
			continue
		var same = tool_of("food:" + dish) == tool_id
		# A single thing says too little about what it should become elsewhere.
		if not same and inside.size() < 2:
			continue
		var rank = 1 + int(same) * 8 + int(dish in own) * 4
		if rank > most:
			most = rank
			best = dish
	return best


## The recipes of this tool: what this country is known for, then home cooking.
func recipes(tool_id: String):
	var result = []
	for id in ids() + home_ids():
		if tool_of(id) == tool_id and not id in result:
			result.append(id)
	return result


static func need_name(need: String):
	return book()["needs"][need]
