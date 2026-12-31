extends Node
## Keeps a diary while a country opens. A console closes a program that fails
## without a word, so the last line written tells where it stopped. A part that
## can be missed is left out the next time.

const DIARY = "user://catatan_negara.txt"
const DONE = "selesai"
## Parts a world can do without, and how the player knows them.
const PARTS = {
	"langit": "langit", "laut": "laut", "sungai": "sungai", "bayangan": "bayangan", "lampu": "cahaya lampu",
	"awan": "awan", "hujan": "hujan", "burung": "burung", "pemandangan": "kapal dan pesawat", "suara": "suara latar", "suara tempat": "suara hewan",
	"gerak warga": "gerak warga", "gerak hewan": "gerak hewan", "gerak kendaraan": "gerak kendaraan", "gerak kapal": "gerak kapal dan pesawat",
}

## Countries open step by step on a console, or when a test asks for it.
var staged = GameInput.is_console() or OS.has_environment("STAGED")
var off: Array = []
## What to tell the player about the last run, or "".
var note = ""

## The step at which the last run ended by itself, or "". The globe shows it.
var stopped_at = ""

var _lines: Array = []
var _traced = {}


## Tests that run side by side would read each other's diary.
var _silent = OS.has_environment("NO_DIARY")


func _ready():
	if _silent:
		return
	var kept = SaveManager.load_settings().get("guard")
	if typeof(kept) == TYPE_DICTIONARY and kept.get("version") == version() and typeof(kept.get("off")) == TYPE_ARRAY:
		off = kept["off"]
	if not staged:
		return
	var file = File.new()
	if file.file_exists(DIARY) and file.open(DIARY, File.READ) == OK:
		_lines = Array(file.get_as_text().split("\n", false))
		file.close()
	var at = _lines.size() - 1
	while at > 0 and _lines[at].begins_with("- !"):
		at -= 1
	if at < 0 or _lines[at].begins_with(DONE):
		return
	# What closed an older version says nothing about this one.
	var ran = ""
	for line in _lines:
		if line.begins_with("masuk "):
			ran = line.get_slice("versi ", 1)
	if ran != version():
		_write(DONE + " dengan tertutup sendiri, versi lama")
		return
	var last = _lines[at].trim_prefix("- ")
	stopped_at = last
	if PARTS.has(last) and not last in off:
		off.append(last)
		note = "Tadi game tertutup saat membuka bagian %s. Bagian itu sekarang dilewati." % PARTS[last]
	else:
		# Not one part, so try the plainest world.
		off = PARTS.keys()
		note = "Tadi game tertutup pada tahap \"%s\". Negara dibuka dengan tampilan sederhana." % last
	_write(DONE + " dengan tertutup sendiri; dilewati: " + PoolStringArray(off).join(", "))
	SaveManager.set_setting("guard", {"version": version(), "off": off})


static func version():
	return str(ProjectSettings.get_setting("application/config/version"))


func begin(country: String):
	if staged:
		while _lines.size() > 120:
			_lines.pop_front()
		_write("masuk %s, versi %s" % [country, version()])


func step(title: String):
	if staged:
		_write("- " + title)


## A value of the wrong kind, written down once.
func trace(what: String, value):
	if not _traced.has(what):
		_traced[what] = true
		if staged:
			_write("- ! %s: jenis %d, nilai %s" % [what, typeof(value), str(value)])


func finish():
	if staged:
		_write("%s, %d fps, memori %d MB" % [DONE, Engine.get_frames_per_second(), OS.get_static_memory_usage() / 1048576])


func allows(part: String):
	return not part in off


## Gives every part another chance.
func forgive():
	off = []
	SaveManager.set_setting("guard", {"version": version(), "off": off})


## The last lines, for a photo of the screen.
func report():
	var from = U.maxi(_lines.size() - 7, 0)
	return "Versi %s. Game tadi tertutup pada tahap:\n%s\n\nTolong foto layar ini." % [version(), PoolStringArray(_lines.slice(from, _lines.size() - 2)).join("\n")]


func _write(line: String):
	if _silent:
		return
	_lines.append(line)
	var file = File.new()
	if file.open(DIARY, File.WRITE) == OK:
		file.store_string(PoolStringArray(_lines).join("\n") + "\n")
		file.close()
