class_name TogetherScreen
extends ScreenPanel
## Playing on two consoles. In a world: open the door and let the friend in.
## In the main menu: look for a friend whose door stands open.

var _world
var _list
var _words
var _asked = false
var _state
var _state_in: float = 0.0
var _dialled = ""


func _init(world = null):
	_world = world
	_title = "Ajak Switch lain" if world != null else "Kunjungi teman"


func fill():
	_words = UiTheme.label("", 18)
	_words.autowrap = true
	_words.rect_min_size = Vector2(620, 54)
	column.add_child(_words)
	_list = VBoxContainer.new()
	_list.add_constant_override("separation", 8)
	column.add_child(_list)
	_state = UiTheme.label("", 15)
	_state.autowrap = true
	_state.rect_min_size = Vector2(620, 0)
	column.add_child(_state)
	if _world == null:
		Link.connect("found", self, "_show")
		Link.connect("lost", self, "_on_lost")
		if not Link.seek():
			_words.text = "Jaringan tidak tersedia. Sambungkan Switch ke Wi-Fi dulu."
			return
	_show()


func _exit_tree():
	if _world == null and not _asked:
		Link.close()


func _button(text: String, action: String, more = []):
	var button = UiTheme.button(text, Cb.new(self, action, more))
	button.rect_min_size = Vector2(620, 48)
	_list.add_child(button)
	return button


func _show():
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	if _world != null:
		_show_host()
	else:
		_show_guest()
	focus_first()


func _show_host():
	var shared = _world.shared
	if shared == null:
		_words.text = "Teman dengan Switch lain bisa datang ke dunia ini dan membangun bersama. Kedua Switch harus tersambung ke Wi-Fi atau hotspot yang sama."
		_button("Buka dunia ini untuk teman", "_open_door")
		_name_button()
	elif shared.knocking:
		_words.text = U.t("%s ingin berkunjung. Boleh masuk?") % shared.friend_name
		_button("Boleh, silakan masuk", "_answer", [true])
		_button("Jangan dulu", "_answer", [false])
	elif shared.friend != null:
		_words.text = U.t("%s ada di dunia ini. Semua yang dibangun bersama tersimpan di Switch ini.") % shared.friend_name
		_button("Lanjutkan", "close")
		_button("Akhiri kunjungan", "_shut_door")
	else:
		_words.text = U.t("Pintu terbuka: \"%s\". Di Switch lain pilih Kunjungi teman di menu utama.") % _world.world_name
		_button("Sambil menunggu, main dulu", "close")
		_button("Tutup pintu", "_shut_door")


func _show_guest():
	if Link.hosts.empty():
		_words.text = "Mencari teman... Di Switch temanmu, buka negaranya, lalu pilih Ajak Switch lain di menu."
		_button("Tulis alamat Switch teman", "_type_address")
		_name_button()
		return
	_words.text = "Mau berkunjung ke mana?"
	for address in Link.hosts:
		var entry = Link.hosts[address]
		var place = entry["country"]
		for country in Countries.all():
			if country["id"] == entry["country"]:
				place = U.t(country["name"])
		_button("%s - %s: %s" % [entry["host"] if entry["host"] != "" else U.t("Teman"), place, entry["name"]], "_visit", [address, entry["version"]])
	_name_button()


func _type_address():
	var screen = AddressScreen.new()
	screen.connect("closed", self, "_on_address", [screen])
	add_child(screen)


func _on_address(screen):
	var address = screen.address
	screen.queue_free()
	if address == "":
		_show()
		return
	SaveManager.set_setting("friend_address", address)
	_visit(address, Link.version())


## What happens on the line, so that a grown-up can see where it stops.
func _tell_state():
	if _world != null and (_world.shared == null or _world.shared.friend != null or _world.shared.knocking):
		_state.text = ""
	elif _world == null and not Link.seeking:
		_state.text = ""
	else:
		var words = U.t("Alamat Switch ini: %s") % (Link.own if Link.own != "" else U.t("lihat Pengaturan Sistem > Internet > Status Koneksi"))
		if Link.calls_failed > 2 and Link.calls_sent == 0:
			words += "\n" + U.t("Switch ini belum tersambung ke Wi-Fi.")
		else:
			words += "\n" + U.t("Panggilan terkirim: %d, terdengar: %d") % [Link.calls_sent, Link.calls_heard]
		_state.text = words


func _name_button():
	_button(U.t("Namaku: %s") % ProfileScreen.own(), "_change_name")


func _change_name():
	var screen = ProfileScreen.new()
	screen.connect("closed", self, "_on_named", [screen])
	add_child(screen)


func _on_named(screen):
	screen.queue_free()
	_show()


func refresh():
	_show()


func _open_door():
	if _world.player2 != null or GameInput.waiting:
		say("Pemain kedua di layar ini keluar dulu, ya.")
	elif not _world.can_save():
		say("Dunia ini tidak bisa disimpan, jadi belum bisa dibuka untuk teman.")
	elif not _world.open_door():
		say("Jaringan tidak tersedia. Sambungkan Switch ke Wi-Fi dulu.")
	else:
		_show()


func _shut_door():
	_world.shut_door()
	_show()


func _answer(yes: bool):
	if _world.shared != null:
		_world.shared.let_in(yes)
	close()


func _visit(address: String, version: String):
	if version != Link.version():
		say("Versi permainannya berbeda. Pasang versi yang sama di kedua Switch.")
		return
	if not Link.join(address):
		_on_lost("Tidak bisa tersambung.")
		return
	for child in _list.get_children():
		_list.remove_child(child)
		child.queue_free()
	_dialled = address
	_words.text = U.t("Menghubungi %s...") % address
	set_meta("knocked", false)


func _process(delta: float):
	_state_in -= delta
	if _state_in <= 0.0:
		_state_in = 0.5
		_tell_state()
	if _world != null or Link.role != "guest" or not Link.connected:
		return
	if has_meta("knocked") and not get_meta("knocked"):
		set_meta("knocked", true)
		SaveManager.set_setting("friend_address", _dialled)
		_words.text = "Mengetuk pintu... tunggu temanmu mengizinkan."
		Link.tell("hello", [Link.version(), ProfileScreen.own()])
	var news = Link.take()
	while not news.empty():
		var message = news.pop_front()
		match message[0]:
			"world":
				# What the host builds meanwhile waits for the opened world.
				Link.inbox = news
				var data = SharedWorld.sane(message[1])
				if data.empty():
					_on_lost("Tidak bisa tersambung.")
					return
				Link.opening = true
				_asked = true
				St.visiting = data
				Countries.travel(data["country"], get_tree(), true)
				set_process(false)
				return
			"no":
				_on_lost("Belum boleh berkunjung sekarang.")
				return
			"old":
				_on_lost("Versi permainannya berbeda. Pasang versi yang sama di kedua Switch.")
				return


func _on_lost(reason: String):
	Link.seek()
	_show()
	say(reason)
