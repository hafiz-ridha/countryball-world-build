class_name PlayerController
extends Node
## Turns input into intent for one CountryballCharacter.

## A press shorter than this switches rolling on or off; a longer one rolls
## until the button is let go.
const TAP_SECONDS = 0.3

const EMOTES = ["greet", "dance", "sleep", "happy", "sad"]

var character
## "_2" for the second player.
var suffix = ""
## The animal within reach.
var beast
var pastimes
var hands
var camera_rig
var npcs
var animals
var quiet = false
## Rolling stays on after a tap.
var rolling = false
var _asks = false
var _held: float = -1.0
var enabled = true setget _set_enabled


func _set_enabled(value):
	enabled = value
	if not value and character != null:
		character.move_intent = Vector3.ZERO
		character.wants_roll = false
		_held = -1.0


func _physics_process(delta: float):
	if not enabled:
		return
	if pastimes != null and pastimes.holds() or character.simplified:
		character.move_intent = Vector3.ZERO
		character.wants_roll = false
		_held = -1.0
		return
	var stick = GameInput.move_vector(suffix)
	var wish = camera_rig.to_world_direction(stick) if typeof(stick) == TYPE_VECTOR2 else null
	if typeof(wish) != TYPE_VECTOR3:
		Guard.trace("stik", stick)
		Guard.trace("arah dari stik", wish)
		Guard.trace("putaran kamera", camera_rig.yaw)
		wish = Vector3.ZERO
	character.wants_roll = _read_roll(delta)
	# The button alone sets off forwards, so it always does something.
	if wish == Vector3.ZERO and _held >= (TAP_SECONDS if rolling else 0.0) and character.can_roll:
		var yaw = character.visual.rotation.y
		wish = Vector3(-sin(yaw), 0.0, -cos(yaw))
	character.move_intent = wish
	if character.move_intent != Vector3.ZERO:
		character.facing = CountryballCharacter.NO_TURN


func _read_roll(delta: float):
	# At a table this button asks a friend to come; then nobody rolls off.
	if _asks or Input.is_action_just_pressed("roll" + suffix) and get_parent().company.table_of(character) != 0:
		_asks = Input.is_action_pressed("roll" + suffix)
		return false
	if Input.is_action_pressed("roll" + suffix):
		if _held < 0.0:
			_held = 0.0
			if not character.can_roll:
				_say("Countryball ini hanya melompat, tidak menggelinding")
		else:
			_held += delta
		return true
	if _held >= 0.0 and character.can_roll:
		var on = _held < TAP_SECONDS and not rolling
		if on != rolling or on:
			_say("Menggelinding" if on else "Berjalan biasa")
		rolling = on
	_held = -1.0
	return rolling


## What the interact button would do now: "pastime", "resident", "animal" or "".
func target():
	if character.simplified and (pastimes == null or pastimes.kind == ""):
		return ""  # a passenger
	if pastimes != null and pastimes.kind != "":
		return "pastime"
	if suffix == "" and get_parent().shared != null and get_parent().shared.can_wave():
		return "friend"
	var resident = npcs.resident_near(character)
	var gap = resident.character.global_translation.distance_to(character.global_translation) if resident != null else INF
	var something = pastimes != null and pastimes.prompt() != ""
	if hands != null:
		var place = hands.place_near()
		# A friend who stands nearer than the table is offered the dish.
		if place != null and (resident == null or place["gap"] < gap - 1.0):
			return "place"
	if hands != null and not something and hands.guest() != null:
		return "share"
	if resident != null and not (something and gap > 1.7):
		return "resident"
	beast = animals.near_to(character)
	if beast != null:
		return "animal"
	if something:
		return "pastime"
	if hands != null and hands.prompt() != "":
		return "hand"
	if npcs.companion_near(character) != null:
		return "resident"
	return "landmark" if suffix == "" and get_parent().near_landmark(character.global_translation) and LandmarkStory.can_tell(get_parent()) else ""


## The quick slots. True when the event was for them.
func _read_slots(event):
	if suffix == "":
		for i in Inventory.SLOTS:
			if event.is_action_pressed("slot_%d" % (i + 1)):
				hands.inventory.choose(i)
				return true
	for step in [["hotbar_prev", -1], ["hotbar_next", 1]]:
		if event.is_action_pressed(step[0] + suffix):
			hands.inventory.step(step[1])
			return true
	if event.is_action_pressed("bag" + suffix):
		get_parent().hud.open_bag(hands)
		return true
	return false


## What the button does with this animal: first stroke it, then more.
func animal_words():
	var name_now = U.t(beast.type["name"])
	if beast.state != "petted":
		return U.t("Elus %s") % name_now
	return U.t("Naik %s") % name_now if Saddle.carries(beast) else U.t("Beri makan %s") % name_now


func _meet(animal):
	character.face_towards(animal.global_translation)
	if animal.state != "petted":
		animal.pet(character)
	elif Saddle.carries(animal) and pastimes != null:
		pastimes.mount(animal)
	else:
		animal.feed()
		_say(U.t("Nyam! %s senang sekali.") % U.t(animal.type["name"]))
		get_parent().note_activity("feed")


func _say(text: String):
	var world = get_parent()
	if world.hud != null:
		world.hud.toast(text, false)


## The same button twice is more of it: happy becomes a laugh, sad a start.
static func emote_after(now: String, pressed: String):
	return "laugh" if pressed == "happy" and now == "happy" else "surprised" if pressed == "sad" and now == "sad" else pressed


func _unhandled_input(event):
	if not enabled or event.is_echo():
		return
	if suffix != "" and GameInput.second < 0:
		return
	if hands != null and _read_slots(event):
		return
	if event.is_action_pressed("jump" + suffix):
		if pastimes != null and (pastimes.holds() or pastimes.kind == "kite"):
			pastimes.press()
		elif not character.simplified:
			character.jump()
		return
	if event.is_action_pressed("interact" + suffix):
		match target():
			"pastime":
				pastimes.interact()
			"friend":
				get_parent().shared.wave()
			"resident":
				npcs.greet_nearby(character)
			"animal":
				_meet(beast)
			"share":
				hands.share()
			"place":
				hands.use_place()
			"landmark":
				get_parent().hud.tell_story()
			_:
				# Also stops a meal, which has no words of its own.
				if hands != null and not character.simplified:
					hands.use()
		return
	if event.is_action_pressed("roll" + suffix) and get_parent().company.invite(character):
		return
	if pastimes != null and pastimes.holds():
		if event.is_action_pressed("roll" + suffix) and pastimes.toggle_inside():
			return
		if pastimes.ride != null and event.is_action_pressed("roll" + suffix):
			pastimes.ride.rescue()
		return
	if quiet:
		return
	for emote in EMOTES:
		if event.is_action_pressed("emote_" + emote + suffix):
			character.visual.play_emote(emote_after(character.visual.emote, emote))
