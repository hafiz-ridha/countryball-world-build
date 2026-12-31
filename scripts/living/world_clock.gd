class_name WorldClock
extends Node
## In-game time. A day lasts about eleven minutes; the small hours pass quicker.

signal period_changed(period)

const HOUR_SECONDS = 30.0
const PERIODS = {"morning": 5.0, "day": 10.0, "afternoon": 15.0, "night": 18.5}
const NAMES = {"morning": "Pagi", "day": "Siang", "afternoon": "Sore", "night": "Malam"}

var day: int = 1
var hour: float = 8.0
var running = true

var _period = ""


func period():
	if hour < PERIODS["morning"] or hour >= PERIODS["night"]:
		return "night"
	if hour < PERIODS["day"]:
		return "morning"
	return "day" if hour < PERIODS["afternoon"] else "afternoon"


func set_time(new_day: int, new_hour: float):
	day = U.maxi(new_day, 1)
	hour = clamp(new_hour, 0.0, 23.99)
	_announce()


## Moves forward to the start of a period, into the next day when it has passed.
func skip_to(name_of_period: String):
	# A little into the period, so that its light is already there.
	var target: float = PERIODS[name_of_period] + 1.0
	set_time(day + 1 if target <= hour else day, target)


func text():
	return "%02d.%02d" % [int(hour), int(fmod(hour, 1.0) * 6.0) * 10]


func _process(delta: float):
	if not running:
		return
	hour += delta / HOUR_SECONDS * (2.0 if hour > 21.0 or hour < 4.5 else 1.0)
	if hour >= 24.0:
		hour -= 24.0
		day += 1
	_announce()


func _announce():
	if period() != _period:
		_period = period()
		emit_signal("period_changed", _period)
