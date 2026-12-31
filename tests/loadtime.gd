extends Node
## Where the time goes when a country opens.
var _from = 0
func _tick(label):
	print("%-10s %5d ms" % [label, (OS.get_ticks_usec() - _from) / 1000]); _from = OS.get_ticks_usec()
func _ready():
	SaveManager.root = "PerfSaves"
	var config = Expect._config(TestCountry.id())
	_from = OS.get_ticks_usec()
	var catalog = BuildCatalog.new(config["catalog"])
	var slow = []
	for id in catalog.items:
		var t = OS.get_ticks_usec()
		catalog.model(id, 0)
		slow.append([(OS.get_ticks_usec() - t) / 1000, id])
	slow.sort_custom(self, "_more")
	print(slow.slice(0, 6))
	_tick("models")
	var world = TestCountry.create()
	_tick("scene")
	var terrain = world.get_node("Terrain")
	if terrain.has_method("prepare"):
		terrain.prepare(config)
	terrain.build()
	_tick("terrain")
	get_tree().quit()
func _more(a, b):
	return a[0] > b[0]
