extends Node
## Run: godot --no-window --path . res://tests/bake.tscn
## Writes assets/baked: every model in every colour and shape, and the terrains.
## Run it again after changing a model or a terrain. With "-- tools" it only adds
## the pots and pans and leaves every other file as it is.


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "BakeSaves"
	U.make_dir(Baked.FOLDER)
	if "tools" in OS.get_cmdline_args():
		St.baking = true
		_bake_tools()
		print("%d files" % U.files_at(Baked.FOLDER).size())
		get_tree().quit()
		return
	for file in U.files_at(Baked.FOLDER):
		if file.ends_with(".res"):
			U.remove(Baked.FOLDER + file)
	St.baking = true
	for country in Countries.all():
		var world = TestCountry.create(country["id"])
		add_child(world)
		yield(get_tree(), "idle_frame")
		var catalog = world.objects_catalog()
		# The first colour of everything and the colours the towns begin with;
		# the rest is built when the player picks it.
		var worn = {}
		for file in [world.config["starter"], world.config["starter"].replace("_starter", "_village")]:
			if ResourceLoader.exists(file) or File.new().file_exists(file):
				for state in JsonData.load_dict(file)["objects"]:
					worn[str(state["item"], " ", int(state.get("color", 0)))] = true
		for id in catalog.items:
			for color in catalog.color_count(id):
				if color > 0 and not worn.has("%s %d" % [id, color]):
					continue
				catalog.model(id, color)
				if catalog.items[id].get("tile", "") != "":
					for mask in 16:
						catalog.model(id, color, str(mask))
		_bake_moving(world.config)
		remove_child(world)
		world.free()
	for name in JsonData.load_dict("res://data/models/food.json"):
		ModelLibrary.get_model(name, Color.white)
	ModelLibrary.get_model("prayer_hall", Color.white)
	_bake_tools()
	print("%d files" % U.files_at(Baked.FOLDER).size())
	get_tree().quit()


func _bake_tools():
	for name in JsonData.load_dict("res://data/models/blocks.json"):
		if name.begins_with("tool_"):
			ModelLibrary.get_model(name, Color.white)
	for name in JsonData.load_dict("res://data/models/food.json"):
		ModelLibrary.get_model(name, Color.white)
	for name in JsonData.load_dict("res://data/models/rooms.json"):
		ModelLibrary.get_model(name, Color.white)


## Everything that drives, sails, flies and walks.
func _bake_moving(config: Dictionary):
	var data = JsonData.load_dict(config["transportation"])
	for kind in ["road", "rail", "water", "air"]:
		for type in data[kind]:
			for part in ["model", "car_model"]:
				if type.has(part):
					VehicleLibrary._mesh(type[part], Color(type.get("color", "#ffffff")))
	for type in JsonData.load_dict(config["animals"])["animals"]:
		AnimalLibrary.parts(type["model"])
