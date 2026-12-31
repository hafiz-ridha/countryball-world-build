class_name CountryWorld
extends Spatial
## Shared root script of every country scene. The scene supplies the terrain and
## `config_path`; everything else comes from data.

const AUTOSAVE_SECONDS = 60.0

export var config_path = ""

var config = {}
var slot: int = 1
var building = false
var life = LivingWorld.new()
var landmarks = LandmarkManager.new()
## Quay, terminal and cruise ship, or null.
var harbour

## What the player looks like; see AvatarLibrary.
var outfit = AvatarLibrary.PLAIN.duplicate(true)
var pastimes = Pastimes.new()
var guide = CountryGuide.new()
var world_name = ""
## The second player on the same screen, or null.
var player2
var meadow = Meadow.new()
var look2 = AvatarLibrary.PLAIN.duplicate(true)
var pastimes2 = Pastimes.new()
## What the players carry, each with their own quick slots.
var hands = FoodHands.new()
var hands2
var foods
var controller2

## The screen as it was when the menu opened, for the list of worlds.
var picture

## The quarters the player gave a name.
var zones = Zones.new()
## The second player holds the building tools.
var second_builds = false

var _created_at = ""
var _played: float = 0.0
var _middle = Position3D.new()

var _dirty = false
var _built = false
var _free_in: int = 0
var _save_locked = false
var _autosave_left = 30.0 if GameInput.is_console() else AUTOSAVE_SECONDS

onready var terrain = $Terrain
onready var daylight = $Daylight
onready var objects = $Objects
onready var player = $Player
onready var camera_rig = $CameraRig
onready var npcs = $Npcs
onready var traffic = $Traffic
onready var controller = $PlayerController
onready var builder = $BuildController
onready var hud = $Hud


func _enter_tree():
	# Children read this in their own _ready, which runs before ours.
	config = JsonData.load_dict(config_path)
	St.road_network_keeps_right = config.get("drives_on", "left") == "right"
	var area: Array = config["build_area"]
	var store = $Objects
	store.catalog = BuildCatalog.new(config["catalog"])
	landmarks.configure(config, store)
	store.build_area = Rect2(area[0], area[1], area[2], area[3])
	store.max_objects = int(config["max_objects"])
	($CameraRig).pan_bounds = store.build_area
	var build = $BuildController
	build.world = store
	build.camera_rig = $CameraRig
	($Hud).world = self


func _ready():
	get_tree().set_auto_accept_quit(false)
	# Nothing is drawn until its own step shows it.
	if Guard.staged:
		for node in [terrain, daylight, objects, player, npcs, traffic]:
			node.visible = false
		life.visible = false
	var steps = [["bangun tanah", "_open_terrain", []], ["bangun langit", "_open_daylight", []], ["siapkan pemain", "_open_player", []],
			["siapkan warga", "_open_npcs", []], ["siapkan kendaraan", "_open_traffic", []], ["siapkan kehidupan", "_open_life", []],
			["susun objek", "_open_saved", []]]
	if Guard.staged:
		steps += [["tampilkan tanah", "_show", [terrain]], ["tampilkan cahaya", "_show", [daylight]], ["langit", "_show_part", ["langit"]],
				["laut", "_show_part", ["laut"]], ["sungai", "_show_river", []], ["pelabuhan", "_show_harbour", []], ["awan", "_show_part", ["awan"]],
				["tampilkan objek", "_show", [objects]], ["bayangan", "_show_shadows", []],
				["tampilkan pemain", "_show", [player]], ["tampilkan warga", "_show", [npcs]], ["tampilkan kendaraan", "_show", [traffic]],
				["tampilkan hewan", "_show", [life]], ["lampu", "_show_life", ["lampu"]], ["pemandangan", "_show_life", ["pemandangan"]],
				["burung", "_show_life", ["burung"]], ["hujan", "_show_rain", []],
				["suara", "_start_sounds", []], ["suara tempat", "_start_voices", []]]
	steps.append(["mulai", "_open_done", []])
	var opening = WorldOpening.new()
	add_child(opening)
	opening.start(self, steps)


func _open_terrain():
	if terrain.has_method("prepare"):
		terrain.prepare(config)
	terrain.build()
	if Harbour.has(config):
		harbour = Harbour.new()
		harbour.visible = not Guard.staged
		add_child(harbour)
		harbour.setup(config)
	objects.ground = Cb.new(terrain, "height_at")
	if Guard.staged and terrain.river_node != null:
		terrain.river_node.visible = false


func _open_daylight():
	daylight.shadows = not Guard.staged and SaveManager.load_settings().get("shadows", true) == true
	daylight.build(config["water_level"], config.get("sea", true))
	if Guard.staged:
		for part in daylight.parts.values():
			part.visible = false


func _open_player():
	objects.characters = [player]
	player.visual.set_flag(load(config["flag"]))
	player.can_roll = config.get("rolls", true)
	player.pushes_others = true
	player.water_level = config["water_level"]
	player.respawn_point = JsonData.to_vec3(config["spawn"])
	controller.character = player
	controller.camera_rig = camera_rig
	controller.npcs = npcs
	controller.pastimes = pastimes
	add_child(pastimes)
	pastimes.setup(self, player)
	add_child(pastimes2)
	add_child(_middle)
	foods = Foods.new(config_path.get_file().get_basename())
	hands.setup(self, player)
	add_child(hands)
	controller.hands = hands
	npcs.foods = foods
	guide.setup(config["id"], config_path.get_file().get_basename())
	camera_rig.target = player
	add_child(landmarks)
	add_child(zones)
	zones.visible = false


func _open_npcs():
	npcs.setup(config, objects, player, camera_rig)


func _open_traffic():
	traffic.setup(config, objects, player, npcs)
	npcs.traffic = traffic


func _open_life():
	life.sounds.silent = Guard.staged
	life.sounds.no_voices = Guard.staged
	add_child(life)
	life.setup(self)
	traffic.sounds = life.sounds
	life.sounds.levels_of = SaveManager.load_settings().get("levels", {})
	if typeof(life.sounds.levels_of) != TYPE_DICTIONARY:
		life.sounds.levels_of = {}
	if Guard.staged:
		for part in life.parts.values():
			part.visible = false
	controller.animals = life.animals
	life.clock.connect("period_changed", self, "_fn_country_world0")
	Soundscape.set_master(volume())
	use_settings()
	builder.connect("message", hud, "toast")
	GameInput.connect("second_joined", self, "_on_second_joined")
	GameInput.connect("second_left", self, "_on_second_left")
	GameInput.connect("first_left", self, "_on_first_left")
	objects.connect("changed", self, "_fn_country_world1")
	add_child(meadow)
	meadow.setup(self)
	meadow.use_level(Finish.level())


func _open_saved():
	open_slot(SaveManager.last_slot(config["id"]))


func _show(node):
	node.visible = true


func _show_part(part: String):
	if daylight.parts.has(part):
		daylight.parts[part].visible = Guard.allows(part)


func _show_life(part: String):
	life.parts[part].visible = Guard.allows(part)


func _show_river():
	if terrain.river_node != null:
		terrain.river_node.visible = Guard.allows("sungai")


func _show_harbour():
	if harbour != null:
		harbour.visible = true


func _show_shadows():
	daylight.shadows = Guard.allows("bayangan") and SaveManager.load_settings().get("shadows", true) == true


## Draws a few drops at once, so that the first shower brings nothing new.
func _show_rain():
	_show_part("hujan")
	daylight.try_rain()


func _start_sounds():
	life.sounds.silent = not Guard.allows("suara")


func _start_voices():
	life.sounds.no_voices = not Guard.allows("suara tempat")
	life.sounds.play_at("cat", player.global_translation, 0.02)


## What moves in the physics step, in the order in which it starts.
func motions():
	var residents = [npcs]
	for brain in npcs.brains:
		residents += [brain, brain.character]
	return [["gerak dunia", [self]], ["gerak pemain", [player]], ["kendali pemain", [controller]], ["gerak warga", residents],
			["gerak hewan", [life.animals]], ["gerak kendaraan", [traffic]], ["gerak kapal", [life.scenery]]]


func _open_done():
	_built = true
	hud.offer_lesson()


## Available before our own _ready, for children that build themselves from it.
func objects_catalog():
	return ($Objects).catalog


func volume():
	return saved_volume()


static func saved_volume():
	var value = SaveManager.load_settings().get("volume", 0.7)
	return clamp(value, 0.0, 1.0) if typeof(value) == TYPE_REAL else 0.7


## Takes over what the player changed in the settings.
func use_settings():
	Soundscape.set_master(volume())
	camera_rig.read_settings()
	if not Guard.staged:
		daylight.shadows = SaveManager.load_settings().get("shadows", true) == true
	var graphics = str(SaveManager.load_settings().get("graphics", "normal"))
	Finish.set_level(graphics)
	meadow.use_level(Finish.level())
	daylight.apply(life.clock.hour, life.weather)
	var step = {"low": 0.62, "high": 1.5}.get(graphics, 1.0)
	objects.chunks.small_range = (48.0 if GameInput.is_console() else 75.0) * step
	daylight.set_shadow_reach((40.0 if GameInput.is_console() else Daylight.SHADOW_DISTANCE) * step)
	hud.use_settings()


func set_volume(value: float):
	SaveManager.set_setting("volume", value)
	Soundscape.set_master(value)


## Saves this world and goes to another country.
func travel(id: String):
	stop_pastimes()
	if id == config["id"] or (can_save() and not save(true)):
		return
	Countries.travel(id, get_tree())


## Saves this world and shows the globe.
func leave_to_globe():
	stop_pastimes()
	if not can_save() or save(true):
		Countries.go_to_globe(get_tree())


## The slots of whoever is building.
func builder_hands():
	return hands2 if second_builds and hands2 != null else hands


func can_save():
	return not _save_locked


## Dresses the player, or the second one. See AvatarLibrary for what a look is.
func wear(look: Dictionary, second = false):
	look = AvatarLibrary.fitting(look, player.can_roll)
	if second:
		look2 = look
		if player2 != null:
			AvatarLibrary.apply(player2.visual, look)
		SaveManager.set_setting("player2", look)
		return
	outfit = look
	AvatarLibrary.apply(player.visual, look)
	_dirty = true


func look_of(second = false):
	return look2 if second else outfit


func set_building(on: bool):
	if on == building:
		return
	if on:
		pastimes.stop()
	building = on
	zones.visible = on
	controller.enabled = not on
	camera_rig.set_free_mode(on)
	builder.set_active(on)
	if not on:
		if second_builds:
			_swap_hands()
		_free_player()
	hud.refresh()


## The second player builds: both controllers change places, so that the tools
## listen to theirs and the first player walks on meanwhile.
func build_second():
	if player2 == null or building or hud.overlay != null:
		return
	stop_pastimes()
	_swap_hands()
	set_building(true)
	hud.toast("Pemain kedua sedang membangun", false)


func _swap_hands():
	second_builds = not second_builds
	GameInput.swap()
	if controller2 == null:
		controller.character = player
		controller.pastimes = pastimes
		controller.hands = hands
		return
	for key in ["character", "pastimes", "hands", "rolling"]:
		var kept = controller.get(key)
		controller.set(key, controller2.get(key))
		controller2.set(key, kept)


## Loads a slot, or starts a new world in it when it is empty.
func open_slot(new_slot: int):
	set_building(false)
	stop_pastimes()
	slot = new_slot
	picture = null
	var id: String = config["id"]
	SaveManager.set_last_slot(id, slot)
	_save_locked = SaveManager.is_unreadable(id, slot)
	_note("baca simpanan")
	var data = SaveManager.load_world(id, slot)
	var is_new = data.empty()
	if is_new:
		data = _new_world(St.new_world_layout)
	else:
		SaveManager.keep_backup(id, slot)
	world_name = data["name"]
	_created_at = data.get("created_at", "")
	_played = float(data.get("played", 0.0))
	_note("pasang objek")
	var skipped = objects.load_from(data["objects"])
	_note("landmark")
	var landmark_note = landmarks.restore(data.get("landmark"))
	var at: Dictionary = data["player"] if typeof(data.get("player")) == TYPE_DICTIONARY else {}
	var yaw = at.get("yaw", 0.0)
	_note("letak pemain")
	player.teleport(JsonData.to_vec3(at.get("position"), player.respawn_point), yaw if typeof(yaw) == TYPE_REAL else 0.0)
	wear(AvatarLibrary.sanitize(at))
	_put_on_waiting_look()
	zones.load_from(data.get("zones"))
	_note("letak warga")
	npcs.load_from(data.get("npcs"))
	_note("jalan dan rel")
	traffic.reset()
	_note("waktu dan cuaca")
	life.load_from(data)
	objects.chunks.flush()
	_note("kamera")
	builder.snap_enabled = data.get("snap", true) == true
	camera_rig.yaw = 0.0
	_arrive()
	camera_rig.snap_to_target()
	_free_player()
	guide.note("visited")
	_dirty = false
	_autosave_left = 30.0 if GameInput.is_console() else AUTOSAVE_SECONDS
	_note("segarkan layar")
	hud.refresh()
	if _save_locked:
		hud.toast(U.t("Slot %d tidak terbaca dan tidak akan ditimpa. Pilih slot lain.") % slot, true)
	elif skipped > 0:
		# Saving now would drop those objects for good, so leave the file alone.
		_save_locked = true
		hud.toast(U.t("%d objek tidak dikenali. Penyimpanan slot ini dikunci.") % skipped, true)
	elif landmark_note != "":
		hud.toast(landmark_note, true)
	else:
		hud.toast(U.t("Dunia baru di slot %d") % slot if is_new else U.t("Slot %d dimuat") % slot, false)


## Those who come by plane or ship begin at the airport or at the harbour.
func _arrive():
	var by: String = St.arrive_by
	St.arrive_by = ""
	var at = null
	if by == "ship" and harbour != null:
		at = harbour.door()
		camera_rig.yaw = harbour.rotation.y
	elif by == "plane":
		for object in objects.objects.values():
			if objects.catalog.items[object.state["item"]].get("airport", false):
				at = object.global_transform.xform(Vector3(0, 0, objects.catalog.footprint(object.state["item"]).y * 0.5 + 1.6))
				camera_rig.yaw = object.rotation.y + PI
				break
	if at != null:
		at.y = max(terrain.height_at(at.x, at.z), at.y) + 0.1
		player.teleport(at, camera_rig.yaw)


## What was chosen in the main menu goes on in the first world that opens.
func _put_on_waiting_look():
	var waiting = SaveManager.load_settings().get("next_looks")
	if typeof(waiting) == TYPE_DICTIONARY and waiting.has(config["id"]):
		wear(AvatarLibrary.sanitize(waiting[config["id"]]))
		waiting = waiting.duplicate()
		waiting.erase(config["id"])
		SaveManager.set_setting("next_looks", waiting)


## A world that begins: the whole town, the small village of old, or open land.
func _new_world(layout: String):
	St.new_world_layout = "town"
	var data = {"objects": []}
	if layout == "village":
		data = JsonData.load_dict(config["starter"].replace("_starter", "_village"))
	elif layout != "empty":
		data = JsonData.load_dict(config["starter"])
	data["name"] = SaveManager.next_name(config["id"], slot)
	return data


func _note(what: String):
	if not _built:
		Guard.step("susun: " + what)


func save(automatic = false):
	if _save_locked:
		if not automatic:
			hud.toast(U.t("Slot %d dikunci agar data lamanya aman") % slot, true)
		return false
	var data = {
		"world_id": config["world_id"],
		"name": world_name,
		"played": _played,
		"objects": [],
		"player": {"position": JsonData.from_vec3(player.global_translation), "yaw": player.visual.rotation.y,
				"accessories": outfit["accessories"], "eyes": outfit["eyes"], "brows": outfit["brows"], "cheeks": outfit["cheeks"]},
		"npcs": npcs.to_save(),
		"landmark": landmarks.to_save(),
		"snap": builder.snap_enabled,
		"zones": zones.list,
	}
	if _created_at != "":
		data["created_at"] = _created_at
	data.merge(life.to_save())
	var ok = SaveManager.save_world(config["id"], slot, data, objects.to_text())
	if ok:
		_dirty = false
		if picture != null:
			SaveManager.keep_picture(config["id"], slot, picture)
			picture = null
		if _created_at == "":
			_created_at = Time.get_datetime_string_from_system(false, true)
	hud.toast(("Tersimpan otomatis" if automatic else U.t("Tersimpan di slot %d") % slot) if ok else "Gagal menyimpan!", not ok)
	return ok


func _process(delta: float):
	if Engine.get_idle_frames() % 6 == 0:
		objects.update_for_camera(camera_rig.camera.global_translation)
	_played += delta
	if Engine.get_idle_frames() % 90 == 0 and landmarks.is_placed():
		var to_mark = JsonData.to_vec3(landmarks.record["position"]) - player.global_translation
		if Vector2(to_mark.x, to_mark.z).length() < 34.0:
			guide.note("landmark")
	_keep_quiet(landmarks.is_quiet_at(player.global_translation) or player2 != null and landmarks.is_quiet_at(player2.global_translation))
	_follow_both()
	_autosave_left -= delta
	if _autosave_left <= 0.0:
		_autosave_left = 30.0 if GameInput.is_console() else AUTOSAVE_SECONDS
		if _dirty:
			save(true)


## On the ground of a holy place there are no emotes, music or fireworks.
func _keep_quiet(on: bool):
	if on == life.quiet:
		return
	life.quiet = on
	controller.quiet = on
	if controller2 != null:
		controller2.quiet = on
	if on:
		for one in [pastimes, pastimes2]:
			if one.kind in Pastimes.LOUD:
				one.stop()
		player.visual.stop_emote()
		if player2 != null:
			player2.visual.stop_emote()
		hud.toast(landmarks.definition["quiet_text"], false)
	hud.refresh()


func _unhandled_input(event):
	if event.is_echo() or hud.overlay != null:
		return
	if player2 != null and event.is_action_pressed("build_toggle_2"):
		if building and not second_builds:
			hud.toast("Pemain pertama sedang membangun. Bergantian, ya!", false)
		else:
			build_second()
	elif event.is_action_pressed("bag") and building and not GameInput.using_gamepad:
		hud.open_bag(builder_hands())
	elif event.is_action_pressed("build_toggle"):
		set_building(not building)
	elif event.is_action_pressed("pause"):
		if not (building and builder.escape()):
			hud.open_menu()


func _notification(what: int):
	if what == NOTIFICATION_WM_QUIT_REQUEST:
		if _built:
			save(true)
		get_tree().quit()
	elif what == NOTIFICATION_WM_FOCUS_OUT and _built and _dirty:
		# Browsers give no reliable close event, so save when the tab loses focus.
		save(true)


## Moves the player to the nearest open spot if an edit left them inside something.
func _free_player():
	# The physics server knows about an edit one step later.
	_free_in = 2


func _physics_process(_delta: float):
	if _free_in > 0:
		_free_in -= 1
		if _free_in == 0:
			_free_player_now()


func _free_player_now():
	free_from_walls(player)
	if player2 != null:
		free_from_walls(player2)


func free_from_walls(who):
	if who.simplified:
		return
	var origin = who.global_translation
	for ring in 24:
		for i in U.maxi(ring * 6, 1):
			var angle = TAU * i / max(ring * 6.0, 1.0)
			var at = origin + Vector3(cos(angle), 0, sin(angle)) * ring
			if ring > 0:
				at.y = terrain.height_at(at.x, at.z) + 0.1
			if not _is_blocked(at):
				if ring > 0:
					who.teleport(at, who.visual.rotation.y)
				return
	who.teleport(who.respawn_point)


# --- Things to do ----------------------------------------------------------------

func stop_pastimes():
	pastimes.stop()
	pastimes2.stop()


## True while a player has this object to themselves.
func pastime_uses(uid: int):
	return pastimes.uses(uid) or pastimes2.uses(uid)


func note_activity(kind: String):
	guide.note(kind)


# --- Playing together ------------------------------------------------------------

## Waits for a button on another controller, or lets the second player go.
func toggle_together():
	if player2 != null:
		GameInput.set_second(-1)
		_on_second_left()
	else:
		GameInput.waiting = not GameInput.waiting
		hud.toast("Tekan tombol apa saja di controller kedua" if GameInput.waiting else "Batal menunggu pemain kedua", false)


func _on_second_joined():
	if player2 != null:
		return
	player2 = preload("res://scenes/characters/countryball.tscn").instance()
	player2.name = "Player2"
	add_child(player2)
	player2.visual.set_flag(load(config["flag"]))
	player2.can_roll = player.can_roll
	player2.pushes_others = true
	player2.water_level = player.water_level
	player2.respawn_point = player.respawn_point
	look2 = AvatarLibrary.fitting(AvatarLibrary.sanitize(SaveManager.load_settings().get("player2")), player.can_roll)
	if U.same(look2, AvatarLibrary.PLAIN):
		look2 = AvatarLibrary.fitting(AvatarLibrary.presets("all")[1], player.can_roll)
	AvatarLibrary.apply(player2.visual, look2)
	pastimes2.setup(self, player2, true)
	controller2 = PlayerController.new()
	controller2.suffix = "_2"
	controller2.character = player2
	controller2.camera_rig = camera_rig
	controller2.npcs = npcs
	controller2.animals = life.animals
	controller2.pastimes = pastimes2
	hands2 = FoodHands.new()
	hands2.setup(self, player2, true)
	add_child(hands2)
	controller2.hands = hands2
	controller2.quiet = life.quiet
	add_child(controller2)
	npcs.visitors = [player2]
	traffic.characters.append(player2)
	objects.characters = [player, player2]
	_bring_second()
	_middle.global_translation = player.global_translation
	if camera_rig.target == player:
		camera_rig.target = _middle
	hud.toast("Pemain kedua bergabung. Selamat bermain bersama!", false)
	hud.refresh()


## The second player goes; nothing of the world is lost.
func _on_second_left():
	GameInput.waiting = false
	if player2 == null:
		return
	if building:
		set_building(false)
	pastimes2.stop()
	if pastimes.transit.partner == player2:
		pastimes.transit.partner = null
	if pastimes.ride != null and pastimes.ride.passenger == player2:
		pastimes.ride.passenger = null
	camera_rig.least_distance = 0.0
	npcs.visitors = []
	traffic.characters.erase(player2)
	objects.characters = [player]
	if camera_rig.target == _middle or camera_rig.target == player2:
		camera_rig.target = player
	controller2.queue_free()
	controller2 = null
	hands2.queue_free()
	hands2 = null
	pastimes2.queue_free()
	pastimes2 = Pastimes.new()
	add_child(pastimes2)
	player2.queue_free()
	player2 = null
	hud.toast("Pemain kedua keluar. Dunia ini tetap aman.", false)
	hud.refresh()


func _on_first_left():
	if hud.overlay == null and not get_tree().paused:
		hud.open_menu()
		hud.toast("Controller terputus. Sambungkan lagi untuk melanjutkan.", true)


func _bring_second():
	pastimes2.stop()
	var beside = player.global_translation + Vector3(1.6, 0.4, 0.4)
	beside.y = max(beside.y, terrain.height_at(beside.x, beside.z) + 0.1)
	player2.teleport(beside, player.visual.rotation.y)
	free_from_walls(player2)


## One picture for both: the camera looks at the middle and steps back.
func _follow_both():
	if player2 == null:
		return
	var a = player.global_translation
	var b = player2.global_translation
	var apart = a.distance_to(b)
	if apart > 24.0 and not player2.simplified and not building:
		_bring_second()
		hud.toast("Pemain kedua menyusul", false)
	_middle.global_translation = (a + b) * 0.5
	camera_rig.least_distance = clamp(6.0 + apart * 0.85, 8.0, 24.0) if hud.overlay == null and not building else 0.0


func _is_blocked(at: Vector3):
	var ball = SphereShape.new()
	ball.radius = CountryballVisual.RADIUS * 0.8
	var query = PhysicsShapeQueryParameters.new()
	query.set_shape(ball)
	query.transform = Transform(Basis(), at + Vector3.UP * (CountryballVisual.RADIUS + 0.05))
	query.collision_mask = 2
	return not get_world().direct_space_state.intersect_shape(query, 1).empty()


func _fn_country_world0(_period):
	_dirty = true


func _fn_country_world1():
	_dirty = true
	meadow.touch()

