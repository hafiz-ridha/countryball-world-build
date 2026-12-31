extends Node
## Values shared by all users of a class; GDScript 3.5 has no static variables.

var animal_library__cache = {}
## Models read from data/models, and the way of building of the country at work.
var drawn_models = {}
var town_style = {}
var town_styles = {}
var mesh_kit__material
## Materials and quality of the picture; see Finish.
var finish__ground
var finish__seas = []
var finish__level = -1
var finish__bed = []
var finish__meadow
var item_icons = {}
var rooms = {}
var academy = {}
var bag_group = ""
var bag_click = ""
var icon_places = {}
var avatar_pictures = {}
var avatar_places = {}
var look_pictures = {}
var food__catalogs = {}
var model_library__cache = {}
var accessory_library__cache = {}
var accessory_library__choices = []
var lang__loaded = []
## Text of a button -> its picture.
var small_flags = {}
var menu_icons = {"Countryball Academy": "res://assets/icons/menu/academy.svg", "Mulai misi": "res://assets/icons/menu/star.svg", "Main lagi": "res://assets/icons/menu/again.svg", "Belajar yang lain": "res://assets/icons/menu/academy.svg", "Pajang gambarnya": "res://assets/icons/menu/yes.svg", "Masak!": "res://assets/icons/menu/pot.svg", "Masak bebas": "res://assets/icons/menu/pot.svg", "Masak lagi": "res://assets/icons/menu/pot.svg", "Kejutan": "res://assets/icons/menu/dice.svg", "Balik": "res://assets/icons/menu/rotate.svg", "Kisah landmark": "res://assets/icons/menu/book.svg", "Lanjut": "res://assets/icons/menu/next.svg", "Dunia baru": "res://assets/icons/menu/plus.svg", "Ganti dunia baru": "res://assets/icons/menu/again.svg", "Kembali ke kota": "res://assets/icons/menu/town.svg", "Peta": "res://assets/icons/menu/world.svg", "Kecilkan peta": "res://assets/icons/menu/fold.svg", "Nama pemain": "res://assets/icons/menu/pencil.svg", "Nama acak": "res://assets/icons/menu/dice.svg", "Tulis alamat Switch teman": "res://assets/icons/menu/pencil.svg", "Ajak Switch lain": "res://assets/icons/menu/two.svg", "Kunjungi teman": "res://assets/icons/menu/two.svg", "Penghapus": "res://assets/icons/menu/eraser.svg", "Kecilkan panel": "res://assets/icons/menu/fold.svg", "Buka panel": "res://assets/icons/menu/unfold.svg", "Belajar bermain": "res://assets/icons/menu/star.svg", "Hentikan pelajaran": "res://assets/icons/menu/star.svg", "Atur tombol": "res://assets/icons/menu/hand.svg", "Tas": "res://assets/icons/menu/bag.svg", "Ambil": "res://assets/icons/menu/hand.svg", "Pakai": "res://assets/icons/menu/hand.svg", "Masak sendiri": "res://assets/icons/menu/pot.svg", "Aduk": "res://assets/icons/menu/spoon.svg", "Ke hotbar": "res://assets/icons/menu/slots.svg", "Saring": "res://assets/icons/menu/search.svg", "Pilih Negara": "res://assets/icons/menu/globe.svg", "Dunia Saya": "res://assets/icons/menu/world.svg", "Dunia lain": "res://assets/icons/menu/world.svg", "Penampilan": "res://assets/icons/menu/ball.svg", "Paspor": "res://assets/icons/menu/pass.svg", "Album Foto": "res://assets/icons/menu/photo.svg", "Album": "res://assets/icons/menu/photo.svg", "Pengaturan": "res://assets/icons/menu/gear.svg", "Kontrol": "res://assets/icons/menu/pad.svg", "Tentang": "res://assets/icons/menu/info.svg", "Keluar": "res://assets/icons/menu/exit.svg", "Kembali": "res://assets/icons/menu/back.svg", "Lanjutkan": "res://assets/icons/menu/play.svg", "Mulai": "res://assets/icons/menu/play.svg", "Simpan sekarang": "res://assets/icons/menu/save.svg", "Kembali ke Globe": "res://assets/icons/menu/globe.svg", "Mode Foto": "res://assets/icons/menu/cam.svg", "Panduan": "res://assets/icons/menu/book.svg", "Main berdua": "res://assets/icons/menu/two.svg", "Penampilan pemain 2": "res://assets/icons/menu/ball.svg", "Hapus": "res://assets/icons/menu/trash.svg", "Hapus dunia ini": "res://assets/icons/menu/trash.svg", "Hapus foto": "res://assets/icons/menu/trash.svg", "Hapus dari Milikku": "res://assets/icons/menu/trash.svg", "Ya, hapus": "res://assets/icons/menu/trash.svg", "Batal": "res://assets/icons/menu/no.svg", "Ya, pulihkan": "res://assets/icons/menu/yes.svg", "Selesai": "res://assets/icons/menu/yes.svg", "Ganti nama": "res://assets/icons/menu/pencil.svg", "Beri judul": "res://assets/icons/menu/pencil.svg", "Favorit": "res://assets/icons/menu/heart.svg", "Sebelumnya": "res://assets/icons/menu/prev.svg", "Berikutnya": "res://assets/icons/menu/next.svg", "<": "res://assets/icons/menu/prev.svg", ">": "res://assets/icons/menu/next.svg", "Kelola dunia": "res://assets/icons/menu/worlds.svg", "Menu utama": "res://assets/icons/menu/home.svg", "Simpan cadangan": "res://assets/icons/menu/backup.svg", "Pulihkan cadangan": "res://assets/icons/menu/restore.svg", "Salin": "res://assets/icons/menu/copy.svg", "Duplikat": "res://assets/icons/menu/copy.svg", "Mulai ulang": "res://assets/icons/menu/again.svg", "Kembalikan yang dihapus": "res://assets/icons/menu/undo.svg", "Buka": "res://assets/icons/menu/play.svg", "Bangun": "res://assets/icons/menu/build.svg", "Menu": "res://assets/icons/menu/menu.svg", "Putar": "res://assets/icons/menu/rotate.svg", "Warna": "res://assets/icons/menu/paint.svg", "Pindah": "res://assets/icons/menu/move.svg", "Urungkan": "res://assets/icons/menu/undo.svg", "Ulangi": "res://assets/icons/menu/redo.svg", "Grid": "res://assets/icons/menu/grid.svg", "Area": "res://assets/icons/menu/area.svg", "Pagi": "res://assets/icons/menu/morning.svg", "Siang": "res://assets/icons/menu/day.svg", "Sore": "res://assets/icons/menu/afternoon.svg", "Malam": "res://assets/icons/menu/night.svg", "Jeda": "res://assets/icons/menu/pause.svg", "Acak": "res://assets/icons/menu/dice.svg", "Cerah": "res://assets/icons/menu/day.svg", "Berawan": "res://assets/icons/menu/cloudy.svg", "Mendung": "res://assets/icons/menu/cloudy.svg", "Hujan": "res://assets/icons/menu/rain.svg", "Badai kecil": "res://assets/icons/menu/storm.svg", "Tertawa": "res://assets/icons/menu/laugh.svg", "Kaget": "res://assets/icons/menu/wow.svg", "Foto bersama": "res://assets/icons/menu/people.svg", "Latar landmark": "res://assets/icons/menu/star.svg", "Kabut": "res://assets/icons/menu/fog.svg", "Kabut pagi": "res://assets/icons/menu/fog.svg", "Debu": "res://assets/icons/menu/dust.svg", "Berdebu": "res://assets/icons/menu/dust.svg", "Salju": "res://assets/icons/menu/snow.svg", "Bersalju": "res://assets/icons/menu/snow.svg", "Mati": "res://assets/icons/menu/no.svg", "Nyala": "res://assets/icons/menu/yes.svg", "Pelan": "res://assets/icons/menu/quiet.svg", "Sedang": "res://assets/icons/menu/mid.svg", "Penuh": "res://assets/icons/menu/loud.svg", "Suara": "res://assets/icons/menu/mid.svg", "Kamera & Tombol": "res://assets/icons/menu/camera.svg", "Gambar": "res://assets/icons/menu/screen.svg", "Bacaan": "res://assets/icons/menu/letters.svg", "Lambat": "res://assets/icons/menu/slow.svg", "Cepat": "res://assets/icons/menu/fast.svg", "Sapa": "res://assets/icons/menu/wave.svg", "Menari": "res://assets/icons/menu/dance.svg", "Tidur": "res://assets/icons/menu/sleep.svg", "Senang": "res://assets/icons/menu/happy.svg", "Sedih": "res://assets/icons/menu/sad.svg", "Hadap kamera": "res://assets/icons/menu/face.svg", "Ambil foto": "res://assets/icons/menu/cam.svg", "Kota lengkap": "res://assets/icons/menu/city.svg", "Desa kecil": "res://assets/icons/menu/village.svg", "Lahan kosong": "res://assets/icons/menu/land.svg", "Pindah negara": "res://assets/icons/menu/plane.svg"}
var text_scale: float = 1.0
var contrast = false
var face_library__cache = {}
var avatar_library__presets
var countryball_visual__ball
var platform_files_folder = "user://exports"
## Set while tests/bake.tscn writes files; see Baked.
var baking = false
## Materials of water, which take the light of the hour from Daylight.
var waters = []
## Mesh -> its vertices, normals and colours; see ObjectChunks.
var object_chunks__arrays = {}
var countries__all = []
var fountain_water__mesh
var night_lights__pool
## How the next new world begins: "town", "village" or "empty".
var new_world_layout = "town"
var globe__title_seen = false
## "plane" or "ship" when the next world opens at its airport or harbour.
var arrive_by = ""
## The world of a friend that opens next; see SharedWorld.
var visiting = {}
## Why a visit ended, for the globe to say.
var visit_note = ""
var road_network_keeps_right = false setget _set_keeps_right
var road_network__curves = {}
var vehicle_library__meshes = {}
var vehicle_library__rider_eyes
var vehicle_library__lamp
var vehicle_library__lamp_materials = {}
## Font size -> DynamicFont, for UiTheme and labels in the world.
var fonts = {}


func _set_keeps_right(value):
	if value != road_network_keeps_right:
		road_network__curves.clear()
	road_network_keeps_right = value

## The country that is being opened, until it is there.
var travelling_to = ""
## Where the journey began, its clock and how much of it was shown; see
## TravelPicture.
var travel_from = ""
var country_open = ""
var travel_clock: float = 0.0
var travel_shown: float = 0.0
