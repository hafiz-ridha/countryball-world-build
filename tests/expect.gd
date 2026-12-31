class_name Expect
extends Reference
## What the main test may expect of a country, read from its own data.


static func _config(id: String):
	for country in Countries.all():
		if country["id"] == id:
			return JsonData.load_dict(country["config"])
	return {}


static func of(id: String):
	var config = _config(id)
	var catalog = BuildCatalog.new(config["catalog"])
	var result = {"big": "", "house": "", "stage": "", "landmark": config["landmark_id"], "vehicles": [], "trains": []}
	for item_id in catalog.items:
		var item = catalog.items[item_id]
		if item.get("layer") != "structure" or item.get("placement") != "grid" or not (item["category"] in ["homes", "shops", "hotels", "offices", "services"]):
			continue
		var size = item["footprint"]
		if result["house"] == "" and size[0] == 10 and size[1] == 8:
			result["house"] = item_id
		elif result["big"] == "" and size[0] in [12, 14] and size[1] in [10, 12]:
			result["big"] = item_id
	var starter = JsonData.load_dict(config["starter"])["objects"]
	for object in starter:
		if catalog.items.has(object["item"]) and catalog.items[object["item"]].get("venue", "") == "stage":
			result["stage"] = object["item"]
	var transport = JsonData.load_dict(config["transportation"])
	for type in transport["road"]:
		result["vehicles"].append(type["id"])
	for type in transport["rail"]:
		result["trains"].append(type["id"])
	for season in JsonData.load_dict(config["living"])["seasons"]:
		if "festival" in season["daily"] and not result.has("season"):
			result["season"] = [season["from"], season["name"]]
	return result


## Whether one of its seasons runs over the new year.
static func new_year(id: String):
	for season in JsonData.load_dict(_config(id)["living"])["seasons"]:
		if season["name"] == "Tahun Baru":
			return true
	return false
