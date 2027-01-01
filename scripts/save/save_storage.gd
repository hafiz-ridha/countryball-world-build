class_name SaveStorage
extends Reference
## Save-data adapter: files under user://, which is on the memory card of a
## console.

## Bytes written in one frame while a file is written little by little.
const PIECE = 16384

## A file on its way, or null: {"full", "bytes", "at", "file", "stage", "done"}.
## Whoever reads or writes anything else lets it finish first.
var _job = null


func _init():
	# The console port of the engine does not make this folder itself.
	Directory.new().make_dir_recursive(OS.get_user_data_dir())


func read(path: String):
	finish()
	var file = File.new()
	if not file.file_exists("user://" + path) or file.open("user://" + path, File.READ) != OK:
		return ""
	var text = file.get_as_text()
	file.close()
	return text


func remove(path: String):
	finish()
	var folder = Directory.new()
	if folder.file_exists("user://" + path):
		folder.remove("user://" + path)


## Without a second copy, for what is a copy itself.
func write_plain(path: String, text: String):
	finish()
	var file = File.new()
	Directory.new().make_dir_recursive(("user://" + path).get_base_dir())
	if file.open("user://" + path, File.WRITE) != OK:
		return false
	file.store_string(text)
	file.close()
	return true


## Keeps the previous version as ".bak" so an interrupted write loses nothing.
func write(path: String, text: String):
	finish()
	var full = "user://" + path
	var folder = Directory.new()
	folder.make_dir_recursive(full.get_base_dir())
	var file = File.new()
	if file.open(full + ".tmp", File.WRITE) != OK:
		return false
	file.store_string(text)
	var ok = file.get_error() == OK
	file.close()
	if not ok:
		return false
	# The card's file system does not rename over an existing file.
	if folder.file_exists(full):
		if folder.file_exists(full + ".bak"):
			folder.remove(full + ".bak")
		folder.rename(full, full + ".bak")
	return folder.rename(full + ".tmp", full) == OK


## The same as `write`, a piece in every frame, so that nothing stutters. The
## old file stays whole until the new one is complete. `done` hears true or false.
func begin(path: String, text: String, done):
	finish()
	_job = {"full": "user://" + path, "bytes": text.to_utf8(), "at": 0, "file": null, "stage": "open", "done": done}


func is_busy():
	return _job != null


func finish():
	while _job != null:
		step()


func step():
	var job = _job
	if job == null:
		return
	var folder = Directory.new()
	match job["stage"]:
		"open":
			folder.make_dir_recursive(job["full"].get_base_dir())
			job["file"] = File.new()
			if job["file"].open(job["full"] + ".tmp", File.WRITE) != OK:
				_end(false)
				return
			job["stage"] = "write"
		"write":
			var to = U.mini(job["at"] + PIECE, job["bytes"].size())
			if to > job["at"]:
				job["file"].store_buffer(job["bytes"].subarray(job["at"], to - 1))
			job["at"] = to
			if job["file"].get_error() != OK:
				job["file"].close()
				_end(false)
			elif to >= job["bytes"].size():
				job["stage"] = "close"
		"close":
			job["file"].close()
			job["stage"] = "tidy"
		"tidy":
			# The card's file system does not rename over an existing file.
			if folder.file_exists(job["full"]) and folder.file_exists(job["full"] + ".bak"):
				folder.remove(job["full"] + ".bak")
			job["stage"] = "rename"
		"rename":
			if folder.file_exists(job["full"]):
				folder.rename(job["full"], job["full"] + ".bak")
			_end(folder.rename(job["full"] + ".tmp", job["full"]) == OK)


func _end(ok: bool):
	var done = _job["done"]
	_job = null
	if done != null and is_instance_valid(done.object):
		done.run([ok])
