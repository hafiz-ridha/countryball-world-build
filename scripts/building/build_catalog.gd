class_name BuildCatalog
extends Reference
## Placeable items of one country, loaded from data/architecture.

## Shops where one can get something to eat or drink.
const FOOD_PLACES = ["restaurant", "cafe", "bakery", "market_stall", "supermarket", "minimarket", "food_cart", "ice_cream", "vending", "warung", "rumah_makan",
		"pizzeria", "kedai_ramen", "mamak", "hawker", "hawker_sg", "taqueria", "mercado", "souk_rempah", "toko_dairy", "parrilla", "gerobak_alfajor", "lanchonete", "pondok_maple",
		"rumah_teh", "bistro", "gerobak_es_potong", "hanok_kafe", "pasar_pocha", "fonduestube", "pasar_apung", "pub", "ruang_teh", "diner", "shophouse"]

var categories: Array = []
var items = {}


func _init(path: String):
	# The blocks are the same everywhere.
	for file in [path, "res://data/architecture/blocks.json"]:
		var data = JsonData.load_dict(file)
		categories += data.get("categories", [])
		for item in data.get("items", []):
			items[item["id"]] = item
			if item["id"] in FOOD_PLACES or item.get("fun", "") == "treat":
				item["fun"] = "eat"
			elif RoomVisit.rooms().has(item["id"]) and item.get("fun", "look") == "look":
				item["fun"] = "inside"


func in_category(category_id: String):
	var result: Array = []
	for item in items.values():
		if item["category"] == category_id:
			result.append(item)
	return result


## Blocks may stand on each other.
func is_stack(item_id: String):
	return items[item_id].get("stack", false)


func is_grid(item_id: String):
	return items[item_id]["placement"] == "grid"


func footprint(item_id: String):
	var size: Array = items[item_id]["footprint"]
	return Vector2(size[0], size[1])


func color_count(item_id: String):
	return (items[item_id]["colors"]).size()


func model(item_id: String, color_index: int, variant = ""):
	var colors: Array = items[item_id]["colors"]
	return ModelLibrary.get_model(items[item_id]["model"], Color(colors[posmod(color_index, colors.size())]), variant)
