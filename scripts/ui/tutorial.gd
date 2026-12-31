class_name Tutorial
extends Node
## A short lesson that watches what the player does: each step waits, without a
## clock, until it has been tried. It can be left at any time from the menu.

## Id, words with a controller, words with keys, words with a touch screen.
const STEPS = [
	["move", "Ayo jalan! Gerakkan {LS}.", "Ayo jalan! Tekan W, A, S, D.", "Ayo jalan! Geser lingkaran di kiri."],
	["look", "Lihat sekeliling dengan {RS}.", "Lihat sekeliling: seret mouse sambil menekan tombol.", "Lihat sekeliling: geser layar."],
	["jump", "Lompat dengan {Jump}!", "Lompat dengan {Jump}!", "Lompat! Tekan tombol panah ke atas."],
	["slot", "Pilih kotak hotbar dengan {Prev}{Next}.", "Pilih kotak hotbar dengan angka 1 sampai 9.", "Sentuh satu kotak di bawah."],
	["bag", "Buka tas dengan {Bag}, lalu pilih makanan.", "Buka tas dengan {Bag}, lalu pilih makanan.", "Sentuh Tas, lalu pilih makanan."],
	["eat", "Makan dengan {Use}!", "Makan dengan {Use}!", "Makan! Tekan tombol tangan."],
	["build", "Sekarang membangun: tekan {Build}.", "Sekarang membangun: tekan {Build}.", "Sekarang membangun: sentuh Bangun."],
	["place", "Pilih barang, lalu taruh dengan {A}.", "Klik gambar barang, lalu klik tanah.", "Sentuh gambar barang, lalu sentuh tanah."],
	["back", "Bagus! Tekan {Build} lagi kalau sudah selesai.", "Bagus! Tekan {Build} lagi kalau sudah selesai.", "Bagus! Sentuh Selesai kalau sudah."],
]

var hud
var step: int = -1

var _last_at = Vector3.ZERO
var _last_yaw: float = 0.0
var _amount: float = 0.0
var _count: int = 0


func running():
	return step >= 0


func start():
	step = 0
	_reset()


func stop():
	step = -1
	SaveManager.set_setting("lesson_done", true)


func words():
	var entry = STEPS[step]
	var which = 3 if GameInput.touching else (1 if GameInput.using_gamepad else 2)
	return "%d/%d   %s" % [step + 1, STEPS.size(), GameInput.hint(entry[which])]


func _reset():
	var world = hud.world
	_amount = 0.0
	_last_at = world.player.global_translation
	_last_yaw = world.camera_rig.yaw
	_count = world.objects.objects.size()


func watch():
	if not running():
		return
	if _is_done():
		hud.world.life.sounds.play_at("ding", hud.world.player.global_translation, 0.4)
		step += 1
		if step >= STEPS.size():
			stop()
			hud.world.player.visual.play_emote("happy")
			hud.toast("Hebat! Kamu sudah bisa semuanya.", false)
		else:
			_reset()


func _is_done():
	var world = hud.world
	match STEPS[step][0]:
		"move":
			var at = world.player.global_translation
			_amount += min(Vector2(at.x - _last_at.x, at.z - _last_at.z).length(), 1.0)
			_last_at = at
			return _amount > 4.0
		"look":
			_amount += min(abs(world.camera_rig.yaw - _last_yaw), 0.5)
			_last_yaw = world.camera_rig.yaw
			return _amount > 0.7
		"jump":
			return world.player.velocity.y > 2.5
		"slot":
			return world.hands.inventory.index >= 0
		"bag":
			return world.hands.dish != "" and hud.overlay == null
		"eat":
			return world.hands._bites > 0 or world.hands._eating
		"build":
			return world.building
		"place":
			return world.objects.objects.size() > _count
	return not world.building
