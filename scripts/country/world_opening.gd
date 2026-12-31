class_name WorldOpening
extends CanvasLayer
## Opens a country one part per turn behind the picture of the journey. The rest of the
## game is paused meanwhile. Without `Guard.staged` all is done at once.

const TURN_FRAMES = 2
## Each group gets this many frames alone before the next one starts to move.
const MOTION_FRAMES = 12
const WATCH_SECONDS = 6.0

var _world
var _steps: Array
var _at: int = 0
var _wait: int = 2
var _cover
var _watch: float = -1.0
var _motions: Array = []


func start(world, steps: Array):
	_world = world
	_steps = steps
	if not Guard.staged:
		for step in steps:
			world.callv(step[1], step[2])
		queue_free()
		return
	layer = 90
	pause_mode = Node.PAUSE_MODE_PROCESS
	get_tree().paused = true
	_cover = TravelPicture.new()
	_cover.theme = UiTheme.create()
	_cover.setup(Countries.find(world.config["id"]))
	_cover.progress = 0.46
	St.travel_shown = max(St.travel_shown, 0.3)
	add_child(_cover)


func _process(delta: float):
	if _steps.empty():
		return
	if not _motions.empty():
		_wait -= 1
		if _wait <= 0:
			_wait = MOTION_FRAMES
			var motion = _motions.pop_front()
			Guard.step(motion[0])
			if not motion[0] in Guard.PARTS or Guard.allows(motion[0]):
				for node in motion[1]:
					if is_instance_valid(node):
						node.set_physics_process(true)
			if _motions.empty():
				Guard.step("berjalan")
				_cover.queue_free()
				_watch = 0.0
		return
	if _watch >= 0.0:
		# The first seconds of play still count as opening.
		_watch += delta
		if _watch > WATCH_SECONDS:
			Guard.finish()
			if Guard.note != "":
				_world.hud.toast(Guard.note, true)
				Guard.note = ""
			Guard.forgive()
			queue_free()
		return
	_wait -= 1
	if _wait > 0:
		return
	_wait = TURN_FRAMES
	if _at < _steps.size():
		var step = _steps[_at]
		Guard.step(step[0])
		_world.callv(step[1], step[2])
		_at += 1
		_cover.progress = 0.46 + 0.54 * _at / _steps.size()
		return
	Guard.stopped_at = ""
	_motions = _world.motions()
	for motion in _motions:
		for node in motion[1]:
			node.set_physics_process(false)
	Guard.step("waktu jalan")
	get_tree().paused = false
	_wait = MOTION_FRAMES


## Whoever leaves in the first seconds leaves a world that did open.
func _exit_tree():
	if _watch >= 0.0 and _watch <= WATCH_SECONDS:
		Guard.finish()
	Guard.staged = Guard.always_staged
