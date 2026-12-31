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
## The same outside a journey: a journey is always in steps, so that its
## picture can move.
var always_staged = staged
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
	if not staged:
		return
	read_diary()


## Closing the game while a country opens, with the HOME button say, looks the
## same as a failure. So once is only told; a part is left out when the game
## stopped at that very place twice in a row, and only until a country opened.
func read_diary():
	off = []
	note = ""
	stopped_at = ""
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
	var kept = SaveManager.load_settings().get("guard_stop")
	var again = typeof(kept) == TYPE_DICTIONARY and kept.get("version") == version() and kept.get("stage") == last
	if again and PARTS.has(last):
		off = [last]
		note = U.t("Bagian %s dilewati sekali ini.") % U.t(PARTS[last])
	elif again:
		# Not one part, so a plainer picture. What moves and lives stays.
		for part in PARTS:
			if not part.begins_with("gerak"):
				off.append(part)
		note = "Negara dibuka dengan tampilan sederhana sekali ini."
	_write(DONE + " dengan tertutup sendiri; dilewati: " + PoolStringArray(off).join(", "))
	SaveManager.set_setting("guard_stop", {"version": version(), "stage": last})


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


## A country stands open: every part gets another chance in the next one.
func forgive():
	off = []
	if SaveManager.load_settings().get("guard_stop") != null:
		SaveManager.set_setting("guard_stop", null)


## The last lines, for a photo of the screen.
func report():
	var from = U.maxi(_lines.size() - 7, 0)
	return U.t("Versi %s. Game tadi tertutup pada tahap:\n%s\n\nFoto layar ini kalau sering terjadi, lalu tekan tombol apa saja.") % [version(), PoolStringArray(_lines.slice(from, _lines.size() - 2)).join("\n")]


func _write(line: String):
	if _silent:
		return
	_lines.append(line)
	var file = File.new()
	if file.open(DIARY, File.WRITE) == OK:
		file.store_string(PoolStringArray(_lines).join("\n") + "\n")
		file.close()
