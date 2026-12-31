class_name PlatformFiles
extends Reference
## Adapter for files the player keeps outside the game: photos and backups.
## They live in the user folder: on a console that is on the memory card.


## Returns a sentence that tells the player where the file is, or "".
static func save(file_name: String, bytes: PoolByteArray, _mime: String):
	Directory.new().make_dir_recursive(St.platform_files_folder)
	var file = File.new()
	if file.open(St.platform_files_folder.plus_file(file_name), File.WRITE) != OK:
		return ""
	file.store_buffer(bytes)
	file.close()
	return "Tersimpan: " + ProjectSettings.globalize_path(St.platform_files_folder.plus_file(file_name))


## Reads the newest backup in the folder and calls `done(text)`. False when
## there is none.
static func pick_text(done):
	var newest = ""
	var folder = Directory.new()
	if folder.open(St.platform_files_folder) == OK:
		folder.list_dir_begin(true, true)
		var entry = folder.get_next()
		while entry != "":
			if entry.ends_with(".json") and entry > newest:
				newest = entry
			entry = folder.get_next()
		folder.list_dir_end()
	if newest == "":
		return false
	var file = File.new()
	if file.open(St.platform_files_folder.plus_file(newest), File.READ) != OK:
		return false
	var text = file.get_as_text()
	file.close()
	done.run([text])
	return true


## A different name each time, later ones sorting last.
static func stamp():
	var now = Time.get_datetime_string_from_system()
	if now.begins_with("0000"):
		# The console does not tell the date, so files are counted.
		var number = int(SaveManager.load_settings().get("stamp", 0)) + 1
		SaveManager.set_setting("stamp", number)
		return "%05d" % number
	return now.replace(":", "").replace("T", "-")
