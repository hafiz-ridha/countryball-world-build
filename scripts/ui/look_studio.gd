class_name LookStudio
extends Node
## A little studio beside the scene that takes pictures of Countryballs: every
## ready look for the sheets, and looks of the player while the game runs.

signal taken(key, picture)

const SIZE = 104
## Frames between dressing the ball and the picture of it.
const WAIT = 3
const MAX_KEPT = 40

var _view
var _camera
var _ball
var _jobs = []
var _left = 0


func _init():
	_view = Viewport.new()
	_view.size = Vector2(SIZE, SIZE) * 2.0
	_view.own_world = true
	_view.transparent_bg = true
	_view.msaa = Viewport.MSAA_4X
	_view.render_target_update_mode = Viewport.UPDATE_DISABLED
	add_child(_view)
	_camera = Camera.new()
	_camera.projection = Camera.PROJECTION_ORTHOGONAL
	_camera.far = 60.0
	var environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0, 0, 0, 0)
	environment.ambient_light_sky_contribution = 0.0
	environment.ambient_light_color = Color.white
	environment.ambient_light_energy = 0.75
	_camera.environment = environment
	_view.add_child(_camera)
	var light = DirectionalLight.new()
	light.rotation_degrees = Vector3(-45, 205, 0)
	light.light_energy = 0.5
	_view.add_child(light)
	_ball = CountryballVisual.new()
	_view.add_child(_ball)


func _ready():
	_camera.current = true


## One picture after the other; `taken` tells when each is there.
func ask(key, flag, look: Dictionary, turn = 0.45, size = 2.35):
	_jobs.append([key, flag, look, turn, size])
	if _jobs.size() == 1:
		_dress()


func is_busy():
	return not _jobs.empty()


func _dress():
	var job = _jobs[0]
	_ball.set_flag(job[1])
	AvatarLibrary.apply(_ball, job[2])
	_ball.rotation.y = job[3]
	var middle = Vector3(0, 0.62 if job[4] < 2.0 else 0.95, 0)
	_camera.size = job[4]
	_camera.translation = middle + Vector3(0, 1.2, -8)
	_camera.look_at_from_position(middle + Vector3(0, 1.2, -8), middle, Vector3.UP)
	_view.render_target_update_mode = Viewport.UPDATE_ALWAYS
	_left = WAIT


func _process(_delta: float):
	if _jobs.empty():
		return
	_left -= 1
	if _left > 0:
		return
	var job = _jobs.pop_front()
	var image = _view.get_texture().get_data()
	_view.render_target_update_mode = Viewport.UPDATE_DISABLED
	if image != null and not image.is_empty() and not image.is_invisible():
		image.flip_y()
		image.resize(SIZE, SIZE, Image.INTERPOLATE_LANCZOS)
		emit_signal("taken", job[0], image)
	if not _jobs.empty():
		_dress()
