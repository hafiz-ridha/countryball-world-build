class_name Weather
extends Node
## Current weather and its smooth blend. `automatic` lets it change by itself.

signal changed(kind)
signal thunder

const NAMES = {"sunny": "Cerah", "cloudy": "Mendung", "rain": "Hujan", "storm": "Badai kecil", "fog": "Kabut", "dust": "Debu", "snow": "Salju"}
## Cloud cover, rain, fog, wind, dust, snow.
const LOOKS = {
	"sunny": [0.0, 0.0, 0.0, 0.6, 0.0, 0.0], "cloudy": [0.8, 0.0, 0.1, 1.1, 0.0, 0.0],
	"rain": [1.0, 1.0, 0.3, 1.7, 0.0, 0.0], "storm": [1.0, 1.0, 0.42, 2.6, 0.0, 0.0], "fog": [0.45, 0.0, 1.0, 0.25, 0.0, 0.0],
	"dust": [0.0, 0.0, 0.75, 2.2, 1.0, 0.0], "snow": [0.55, 0.0, 0.25, 0.4, 0.0, 1.0],
}
const BLEND_SECONDS = 7.0

var kind = "sunny"
var automatic = true
var cover: float = 0.0
var rain: float = 0.0
var fog: float = 0.0
var wind: float = 0.6
var dust: float = 0.0
## How thick the snow lies; it falls while this is above nothing.
var snow: float = 0.0

## Light of far lightning, one soft swell at a time.
var flash: float = 0.0

var _odds = {}
var _strike: float = 6.0
var _rumble: float = -1.0
var _left: float = 100.0


func setup(odds: Dictionary):
	_odds = odds.duplicate()
	# Where it often rains there is a storm now and then.
	if float(odds.get("rain", 0.0)) >= 1.0 and not odds.has("storm"):
		_odds["storm"] = float(odds["rain"]) * 0.22


## The kinds of weather this country knows.
func kinds():
	return _odds.keys()


func is_raining():
	return kind in ["rain", "storm"]


func set_kind(new_kind: String, instantly = false):
	if not LOOKS.has(new_kind):
		new_kind = "sunny"
	var is_new = new_kind != kind
	kind = new_kind
	_left = rand_range(70.0, 150.0)
	if instantly:
		_blend(1.0)
	if is_new:
		emit_signal("changed", kind)


func _process(delta: float):
	_blend(delta / BLEND_SECONDS)
	_thunder(delta)
	if automatic:
		_left -= delta
		if _left <= 0.0:
			set_kind(_next())


## Far away: the light first, the sound a little later.
func _thunder(delta: float):
	flash = move_toward(flash, 0.0, delta * 1.6)
	if _rumble >= 0.0:
		_rumble -= delta
		if _rumble < 0.0:
			emit_signal("thunder")
	if kind != "storm" or rain < 0.8:
		return
	_strike -= delta
	if _strike <= 0.0:
		_strike = rand_range(9.0, 20.0)
		_rumble = rand_range(0.9, 2.4)
		flash = 1.0


func _next():
	var total: float = 0.0
	for option in _odds:
		total += float(_odds[option]) if option != kind else 0.0
	var roll = randf() * total
	for option in _odds:
		if option != kind:
			roll -= float(_odds[option])
			if roll <= 0.0:
				return option
	return "sunny"


func _blend(step: float):
	var look: Array = LOOKS[kind]
	cover = move_toward(cover, look[0], step)
	rain = move_toward(rain, look[1], step)
	fog = move_toward(fog, look[2], step)
	wind = move_toward(wind, look[3], step)
	dust = move_toward(dust, look[4], step)
	snow = move_toward(snow, look[5], step)
