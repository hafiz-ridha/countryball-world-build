extends Node
## Run in a window: godot --path . res://tests/previews.tscn -- ID
## Pictures of a country and its landmark for the globe, into user://previews;
## tools/collect_previews.py takes them into assets/previews.

const VIEWS = {
	"ID": [[Vector3(-17, 7.5, 25), Vector3(6, 2.5, -8)], [Vector3(17, 5.5, 20), Vector3(32, 11.8, -12)], Vector3(32, 0, -12)],
	"MY": [[Vector3(-17, 9, 26), Vector3(4, 3.5, -8)], [Vector3(-37, 9.0, 24), Vector3(-19, 17.0, -18)], Vector3(-20, 0, -18)],
	"SA": [[Vector3(-13, 8, 25), Vector3(6, 3, -8)], [Vector3(10.5, 9.5, 46), Vector3(-0.5, 3.2, 59)], Vector3.ZERO],
}
## Mountains are looked at, not built.
const SIGHTS = ["JP", "ZA", "CH"]


func _ready():
	OS.vsync_enabled = false
	SaveManager.root = "LookSaves"
	var world = TestCountry.create()
	add_child(world)
	while get_tree().paused:
		yield(get_tree(), "idle_frame")
	world.hud.visible = false
	var life = world.life
	life.clock.set_time(1, 15.5 if TestCountry.id() == "SA" else 9.5)
	life.clock.running = false
	life.weather.automatic = false
	life.weather.set_kind("sunny", true)
	var id = TestCountry.id()
	var views = VIEWS.get(id, [])
	if views.empty():
		views = [[], [], null]
	if not world.landmarks.is_fixed():
		if views[2] != null:
			world.objects.edit(0, WorldObjects.make_state(world.landmarks.id(), views[2], 0, 0))
		else:
			views[2] = free_spot(world)
			if views[2] == null:
				print("no room for the landmark of ", id)
				get_tree().quit(1)
				return
	if views[1].empty():
		views[1] = _view_of(world, id, views[2])
	var eye = Camera.new()
	eye.fov = 52.0
	eye.far = 600.0
	add_child(eye)
	eye.make_current()
	for i in 2:
		if i == 1 and not world.landmarks.is_fixed() and world.landmarks.uid == 0:
			world.objects.edit(0, WorldObjects.make_state(world.landmarks.id(), views[2], 0, 0))
		if views[i].empty():
			views[i] = _town_view(world)
		eye.look_at_from_position(views[i][0], views[i][1], Vector3.UP)
		for f in 40:
			yield(get_tree(), "idle_frame")
		yield(VisualServer, "frame_post_draw")
		var picture = U.snap(get_viewport())
		picture.resize(576, 324, Image.INTERPOLATE_LANCZOS)
		U.make_dir("user://previews")
		picture.save_png("user://previews/%s_%s.png" % [id.to_lower(), ["world", "landmark"][i]])
	print("previews of ", id)
	get_tree().quit()


## The place nearest to the middle where the landmark may stand. Trees and
## small things in the way are taken out when there is none.
static func free_spot(world):
	var places = []
	for x in range(-72, 73, 4):
		for z in range(-70, 25, 2):
			places.append([Vector2(x, z + 12).length(), Vector3(x, 0, z)])
	places.sort_custom(load("res://tests/previews.gd"), "_nearer")
	for pass_now in 2:
		for place in places:
			if world.objects.problem_with(WorldObjects.make_state(world.landmarks.id(), place[1], 0, 0)) == "":
				return place[1]
		var gone = []
		for object in world.objects.objects.values():
			if world.objects.catalog.items[object.state["item"]]["layer"] == "prop":
				gone.append([object.uid, {}])
		world.objects.edit_many(gone)
	return null


func _view_of(world, id: String, spot):
	if id in SIGHTS:
		var hill = world.config["terrain"]["hills"][0]
		return [Vector3(hill["x"] * 0.6 - 6, 23, -60), Vector3(hill["x"], hill["h"] * 0.42, hill["z"])]
	var record = JsonData.load_dict(world.config["landmark"])
	var part = record["parts"][0] if world.landmarks.is_fixed() else record["item"]
	var box = ModelLibrary.get_model(part["model"], Color.white).mesh.get_aabb()
	var at = JsonData.to_vec3(part["position"]) if part.has("position") else spot
	if id == "BR":
		return [Vector3(-84, 27, -36), Vector3(-112, 26, -47)]
	if id == "CN":
		return [Vector3(-84, 17, -8), Vector3(-111, 14, -78)]
	var tall = box.size.y
	var wide = max(box.size.x, box.size.z)
	var away = max(tall * 1.15, wide * 0.95) + 7.0
	return _clearest(world, at + Vector3.UP * tall * 0.46, away, tall * 0.32 + 3.0, tall, wide)


## Of sixteen places around it, the one from which most of it is seen.
func _clearest(world, middle, away: float, up: float, tall: float, wide: float):
	var space = world.get_world().direct_space_state
	var best = []
	var most = -INF
	for step in 16:
		var from = Vector3(sin(step * TAU / 16), 0, cos(step * TAU / 16))
		var eye = Vector3(middle.x, 0, middle.z) + from * away + Vector3.UP * up
		var side = Vector3(from.z, 0, -from.x) * wide * 0.4
		var score = from.z * 0.8
		for target in [middle, middle + Vector3.UP * tall * 0.4, middle - Vector3.UP * tall * 0.3, middle + side, middle - side]:
			var hit = space.intersect_ray(eye, target)
			if hit.empty():
				score += 1.0
			else:
				score += clamp(1.0 - hit["position"].distance_to(target) / away, 0.0, 1.0)
				if hit["position"].distance_to(eye) < 9.0:
					score -= 2.0
		if score > most:
			most = score
			best = [eye, middle]
	return best


## Over the square, from a side where no roof stands before the camera.
func _town_view(world):
	var space = world.get_world().direct_space_state
	var best = [Vector3(-19, 11, 24), Vector3(6, 3, -9)]
	var most = -INF
	for x in range(-24, 25, 4):
		var eye = Vector3(x, 14.0, 27)
		var target = Vector3(x * -0.2, 1.5, -14)
		var score = -abs(x + 14) * 0.02
		for side in [-14, -7, 0, 7, 14]:
			for low in [0, 5]:
				var hit = space.intersect_ray(eye, target + Vector3(side, low, 0))
				score += 1.0 if hit.empty() else min(hit["position"].distance_to(eye) / 36.0, 1.0)
		if score > most:
			most = score
			best = [eye, target]
	return best


static func _nearer(a, b):
	return a[0] < b[0]
