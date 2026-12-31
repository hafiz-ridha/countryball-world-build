class_name SaveStorage
extends Reference
## Save-data adapter: files under user://, which is on the memory card of a
## console.


func _init():
	# The console port of the engine does not make this folder itself.
	Directory.new().make_dir_recursive(OS.get_user_data_dir())


func read(path: String):
	var file = File.new()
	if not file.file_exists("user://" + path) or file.open("user://" + path, File.READ) != OK:
		return ""
	var text = file.get_as_text()
	file.close()
	return text


func remove(path: String):
	var folder = Directory.new()
	if folder.file_exists("user://" + path):
		folder.remove("user://" + path)


## Without a second copy, for what is a copy itself.
func write_plain(path: String, text: String):
	var file = File.new()
	Directory.new().make_dir_recursive(("user://" + path).get_base_dir())
	if file.open("user://" + path, File.WRITE) != OK:
		return false
	file.store_string(text)
	file.close()
	return true


## Keeps the previous version as ".bak" so an interrupted write loses nothing.
func write(path: String, text: String):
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
