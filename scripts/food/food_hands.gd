class_name FoodHands
extends Spatial
## What a Countryball carries in front of itself: a dish, or a small model of
## what it is about to build. Eating is only for fun: there is no hunger, one
## can stop at any moment and there is always more.

const BESIDE = Vector3(0.88, 0.46, -0.3)
const BITES = 4
const BITE_SECONDS = 0.62
## So long a dish of one's own is held up for everyone to see.
const MARVEL_SECONDS = 3.2
const ABOVE = Vector3(0, 1.5, 0)
## The button held this long throws away what is in hand.
const THROW_SECONDS = 0.7
const PRAISE = ["Enak sekali!", "Mmm, lezat!", "Nyam nyam!", "Wah, sedap!"]

var world
var actor
var second = false
var inventory
## The dish in hand, or empty.
var dish = ""

var _thing
var _shown = ""
var _bites: int = 0
var _eating = false
var _time: float = 0.0
var _again_in: float = 0.0
var _size = Vector3.ONE
var _marvel: float = 0.0
## How long the button has been held since it began a meal, or -1.
var _held: float = -1.0


func setup(new_world, who, is_second = false):
	world = new_world
	actor = who
	second = is_second
	inventory = Inventory.new(world.config["id"], world.objects_catalog(), world.foods, second)
	inventory.connect("changed", self, "_on_changed")
	_thing = MeshInstance.new()
	_thing.visible = false
	actor.visual.add_child(_thing)


func free_thing():
	if is_instance_valid(_thing):
		_thing.queue_free()


## Takes a dish that does not have to be in a slot.
func take(id: String):
	inventory.index = -1
	inventory.emit_signal("changed")
	dish = id
	_bites = 0
	_show(id)
	world.note_activity("treat")


## Fresh from the pot: high up in the air, with eyes wide open.
func marvel():
	if dish == "":
		return
	_marvel = MARVEL_SECONDS
	actor.visual.play_emote("surprised")
	world.hud.toast(U.t("Wah! %s!") % U.t(world.foods.of(dish)["name"]), false)


## Puts down whatever it is.
func empty():
	inventory.index = -1
	inventory.emit_signal("changed")


func has_dish():
	return dish != "" and _again_in <= 0.0


## Words for the button when nothing else is near.
func prompt():
	if dish != "":
		if _eating and world.company.can_invite(actor):
			return U.t("berhenti makan   %s ajak teman") % (GameInput.hint("{Roll}") if GameInput.using_gamepad else GameInput.key_of("roll"))
		if _eating or _again_in > 0.0:
			return ""
		return U.t("Minum %s   (tahan: buang)" if Foods.is_drink(dish) else "Makan %s   (tahan: buang)") % U.t(world.foods.of(dish)["name"])
	var slot = inventory.held()
	if slot == null:
		return ""
	if Inventory.TOOLS.has(slot["id"]):
		return U.t("Pakai %s") % U.t(inventory.name_of(slot["id"]))
	return U.t("Bangun %s") % U.t(inventory.name_of(slot["id"]))


## The button, when nothing else is near. False when the hand is empty.
func use():
	if dish != "":
		_marvel = 0.0
		if _again_in <= 0.0:
			_eating = not _eating
			_time = 0.0
			_held = 0.0
			if not _eating:
				_stop_face()
		return true
	var slot = inventory.held()
	if slot == null:
		return false
	match slot["id"]:
		"tool:hand":
			empty()
		"tool:photo":
			world.hud.open_overlay(PhotoMode.new(world))
		"tool:cook":
			world.hud.open_cooking(self, "pot")
		"tool:guide":
			world.hud._open_screen("guide")
		"tool:build":
			_build()
		"tool:area":
			_build()
			if world.building:
				world.builder.toggle_area()
		_:
			_build()
			if world.building:
				world.builder.choose_item(slot["id"])
				world.builder.use_color(slot["color"])
	return true


func _build():
	if second:
		world.build_second()
	else:
		world.set_building(true)


## Someone who is close enough to be given the dish: the other player or a
## resident.
func guest():
	if not has_dish() or _eating:
		return null
	var other = world.player2 if not second else world.player
	if other != null and other.global_translation.distance_to(actor.global_translation) < 2.1:
		return other
	return world.npcs.resident_near(actor)


func share_words():
	var who = guest()
	if who == null:
		return ""
	var what = U.t(world.foods.of(dish)["name"])
	return U.t("Beri %s ke %s") % [what, U.t(who.profile["name"]) if not (who is CountryballCharacter) else U.t("temanmu")]


func share():
	var who = guest()
	if who == null:
		return
	if not (who is CountryballCharacter):
		actor.face_towards(who.character.global_translation)
		world.npcs.treat(who, dish, actor.global_translation)
	else:
		actor.face_towards(who.global_translation)
		(world.hands if second else world.hands2).take(dish)
		who.visual.play_emote("happy")
	world.life.sounds.play_at("ding", actor.global_translation, 0.4)
	world.note_activity("share")
	_again_in = 1.6
	_thing.visible = false


## A table or a bin within reach that fits what is in hand: {"gap", "kind"} with
## the uid of the object, or null.
func place_near():
	if world.building or actor.simplified or _eating:
		return null
	var kind = "put" if has_dish() else "pick" if inventory.index < 0 and dish == "" else ""
	if kind == "":
		return null
	var table = world.tables.table_near(actor, kind == "pick")
	if table != null:
		table["kind"] = kind
		return table
	if kind == "put":
		var bin = world.tables.bin_near(actor)
		if bin != 0:
			return {"uid": bin, "gap": 0.0, "kind": "bin"}
	return null


func place_words():
	var place = place_near()
	if place == null:
		return ""
	match place["kind"]:
		"put":
			return U.t("Taruh %s di meja") % U.t(world.foods.of(dish)["name"])
		"bin":
			return U.t("Buang %s ke tempat sampah") % U.t(world.foods.of(dish)["name"])
	return U.t("Ambil %s") % U.t(world.foods.of(world.tables.on_table(place["uid"]))["name"])


func use_place():
	var place = place_near()
	if place == null:
		return
	actor.face_towards(world.objects.objects[place["uid"]].translation)
	match place["kind"]:
		"put":
			if world.tables.put(place["uid"], dish):
				world.life.sounds.play_at("pop", actor.global_translation, 0.5)
				empty()
		"bin":
			throw_away(place["uid"])
		"pick":
			var found = world.tables.pick(place["uid"])
			if found != "":
				take(found)
				world.life.sounds.play_at("pop", actor.global_translation, 0.5)


## Whatever is left of it flies off; on the ground it is gone after a moment.
func throw_away(bin: int = 0):
	if dish == "":
		return
	var gone = dish
	_held = -1.0
	_stop_face()
	world.tables.throw_away(gone, actor.visual.to_global(BESIDE), actor.visual.rotation.y, bin)
	empty()
	world.hud.toast("Bersih! Terima kasih sudah membuang sampah di tempatnya." if bin != 0 else "Dibuang. Sebentar lagi hilang sendiri.", false)
	if bin != 0:
		actor.visual.play_emote("happy")


func _on_changed():
	var slot = inventory.held()
	_eating = false
	_marvel = 0.0
	_bites = 0
	_again_in = 0.0
	dish = slot["id"] if slot != null and world.foods.has(slot["id"]) else ""
	_show(slot["id"] if slot != null and not Inventory.TOOLS.has(slot["id"]) else "")


func _show(id: String):
	_shown = id
	_thing.visible = id != ""
	if id == "":
		return
	if world.foods.has(id):
		_thing.mesh = Foods.mesh(id)
		_size = Vector3.ONE * 0.95
		return
	var slot = inventory.held()
	_thing.mesh = world.objects_catalog().model(id, slot["color"] if slot != null else 0).mesh
	var bulk = _thing.mesh.get_aabb()
	var most = max(bulk.size.x, max(bulk.size.y, bulk.size.z))
	_size = Vector3.ONE * (0.62 / max(most, 0.1))


func _physics_process(delta: float):
	if _held >= 0.0:
		_held = _held + delta if dish != "" and Input.is_action_pressed("interact_2" if second else "interact") else -1.0
		if _held >= THROW_SECONDS:
			throw_away()
			return
	if _shown == "" or world == null or not is_instance_valid(actor):
		return
	if _again_in > 0.0:
		_again_in -= delta
		if _again_in <= 0.0:
			_bites = 0
	var pastimes = world.pastimes2 if second else world.pastimes
	var busy = pastimes.kind != "" and not (pastimes.kind in ["sit", "picnic", "look", "train", "boat", "cruise", "plane"])
	_thing.visible = _again_in <= 0.0 and not world.building and not busy
	# Beside the ball, where the camera behind it can see it; in front to eat.
	var at = BESIDE
	var tilt = 0.0
	if _eating:
		_time += delta
		var t = clamp(_time / BITE_SECONDS, 0.0, 1.0)
		var near = sin(t * PI)
		at = BESIDE.linear_interpolate(Foods.PLACE + Vector3(0, 0.12, 0.2), near)
		if Foods.is_drink(dish):
			tilt = near * 0.75
		if actor.visual.emote == "" and actor.velocity.length() < 1.0:
			actor.visual.chew()
		if t >= 1.0:
			_time = 0.0
			_bites += 1
			actor.visual._squash_speed = -1.6
			world.life.sounds.play_at("slurp" if Foods.is_drink(dish) else "munch", actor.global_translation, 0.35)
			if _bites >= BITES:
				_finish()
	var spin = 0.0
	var bigger = 1.0
	if _marvel > 0.0:
		_marvel = max(_marvel - delta, 0.0)
		# Up at once, down again slowly.
		var up = min(min((MARVEL_SECONDS - _marvel) * 4.0, 1.0), _marvel * 2.0)
		at = BESIDE.linear_interpolate(ABOVE, up)
		bigger = 1.0 + 0.7 * up
		spin = _marvel * 2.0 * up
	var left = 1.0 - 0.19 * _bites
	# A glass keeps its size; it is only lifted higher each time.
	if dish != "" and Foods.is_drink(dish):
		left = 1.0
	_thing.translation = at + Vector3(0, abs(sin(Time.get_ticks_msec() * 0.002)) * 0.02, 0)
	_thing.rotation = Vector3(tilt, spin, 0)
	_thing.scale = _size * left * bigger


func _finish():
	_eating = false
	_stop_face()
	_again_in = 1.4
	_thing.visible = false
	actor.visual.play_emote("happy")
	world.hud.toast(U.t(U.pick(PRAISE)), false)
	world.note_activity("eat")


func _stop_face():
	if actor.visual.emote == "eat":
		actor.visual.stop_emote()
