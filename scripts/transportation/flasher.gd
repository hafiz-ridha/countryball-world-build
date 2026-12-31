class_name Flasher
extends Spatial
## The two blue or red lamps on the roof of a police car, an ambulance or a
## fire engine. They blink slowly and in turn; nobody is ever in trouble.

const BEAT = 0.55

var _lamps = []
var _time: float = 0.0
var on = true


## `places` are the lamps, `colors` their colours.
func setup(places: Array, colors: Array):
	for i in places.size():
		var lamp = MeshInstance.new()
		lamp.mesh = VehicleLibrary.lamp_mesh()
		lamp.material_override = VehicleLibrary.flash_material(colors[i % colors.size()])
		lamp.translation = JsonData.to_vec3(places[i])
		lamp.scale = Vector3(1.5, 1.25, 1.5)
		lamp.cast_shadow = GeometryInstance.SHADOW_CASTING_SETTING_OFF
		lamp.visible = false
		add_child(lamp)
		_lamps.append(lamp)
	return self


func shine(yes: bool):
	on = yes
	if not yes:
		for lamp in _lamps:
			lamp.visible = false


func _process(delta: float):
	if not on:
		return
	_time += delta
	var now = int(_time / BEAT) % _lamps.size()
	for i in _lamps.size():
		_lamps[i].visible = i == now
