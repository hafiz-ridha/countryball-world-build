class_name RobotGame
extends VBoxContainer
## Coding with blocks: put commands in a row, then let the Countryball follow
## them. Every block can be repeated, and so can the whole row.

signal finished(slips)
signal sound(name)

const WAYS = [Vector2(1, 0), Vector2(0, 1), Vector2(-1, 0), Vector2(0, -1)]
const SIGNS = {"go": "right", "left": "left", "right": "right"}
const MOST = 12
const STEP = 0.36

var boards = []
var now: int = 0
var slips: int = 0
var program = []
var loops: int = 1
var running = false
var add_buttons = {}
var run_button
var next_button

var _count
var _board
var _row
var _note
var _loop_button
var _place = Vector2.ZERO
var _way: int = 0
var _from = Vector2.ZERO
var _turn: float = 0.0
var _got = []
var _queue = []
var _wait: float = 0.0
var _at_block: int = -1
var _flag
var _solved = false


func setup(_lesson: Dictionary, level: int):
	for one in Academy.book()["robot"]:
		if int(one["level"]) == level:
			boards.append(one["rows"])


func _ready():
	add_constant_override("separation", 8)
	alignment = ALIGN_CENTER
	_flag = LearnPicture._country(Countries.current()["id"])["flag"]
	_count = Steps.new()
	add_child(_count)
	_board = Control.new()
	_board.rect_min_size = Vector2(1080, 262)
	_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_board.connect("draw", self, "_paint_board")
	add_child(_board)
	_note = UiTheme.label("", 20)
	_note.align = Label.ALIGN_CENTER
	add_child(_note)
	var paper = PanelContainer.new()
	paper.add_stylebox_override("panel", UiTheme.box(Color("efe4cc"), 14, 6))
	paper.rect_min_size = Vector2(1080, 84)
	add_child(paper)
	_row = HBoxContainer.new()
	_row.add_constant_override("separation", 6)
	paper.add_child(_row)
	var tools = HBoxContainer.new()
	tools.alignment = BoxContainer.ALIGN_CENTER
	tools.add_constant_override("separation", 8)
	add_child(tools)
	for one in [["go", "Maju", "8fc7e0"], ["left", "Belok kiri", "c9b8f0"], ["right", "Belok kanan", "c9b8f0"]]:
		add_buttons[one[0]] = _tool(tools, one[1], "add", [one[0]], one[2])
	add_buttons["again"] = _tool(tools, "Ulangi blok", "again", [], "ffd98a")
	_loop_button = _tool(tools, "Ulangi semua: 1x", "loop", [], "ffd98a")
	add_buttons["undo"] = _tool(tools, "Hapus", "undo", [], "f4c0b0")
	run_button = _tool(tools, "Jalankan", "run", [], "8fd070")
	next_button = _tool(tools, "Lanjut", "_next", [], "8fd070")
	_open()


func _tool(row, words: String, method: String, binds: Array, color: String):
	var button = UiTheme.button(words, Cb.new(self, method, binds))
	button.rect_min_size.y = 56
	for state in [["normal", 0.0], ["hover", 0.15]]:
		button.add_stylebox_override(state[0], UiTheme.box(Color(color).lightened(state[1]), 12, 9))
	row.add_child(button)
	return button


func focus_first():
	(next_button if next_button.visible else add_buttons["go"]).grab_focus()


func _open():
	program = []
	loops = 1
	_solved = false
	next_button.visible = false
	_count.show_step(now, boards.size())
	_note.text = U.t("Buat program supaya Countryball sampai ke rumah!") if not _stars_there() else U.t("Ambil bintangnya dulu, lalu pulang ke rumah!")
	_reset()
	_show_program()


func _stars_there():
	for line in boards[now]:
		if "*" in line:
			return true
	return false


func _reset():
	running = false
	_queue = []
	_got = []
	_at_block = -1
	_way = 0
	_turn = 0.0
	for y in boards[now].size():
		var x = boards[now][y].find("S")
		if x >= 0:
			_place = Vector2(x, y)
	_from = _place
	_board.update()


func add(what: String):
	if running or _solved:
		return
	_reset()
	if program.size() >= MOST:
		_note.text = U.t("Sudah penuh. Coba pakai ulangi!")
		return
	program.append([what, 1])
	emit_signal("sound", "pop")
	_show_program()


## The last block once more: x2, x3, x4, x5, and back to one.
func again():
	if running or _solved or program.empty():
		return
	_reset()
	program[-1][1] = program[-1][1] % 5 + 1
	emit_signal("sound", "pop")
	_show_program()


func loop():
	if running or _solved:
		return
	_reset()
	loops = loops % 5 + 1
	_show_program()


func undo():
	if running or _solved or program.empty():
		return
	_reset()
	program.pop_back()
	_show_program()


func _show_program():
	_loop_button.text = U.t("Ulangi semua: %dx") % loops
	for old in _row.get_children():
		_row.remove_child(old)
		old.queue_free()
	for i in program.size():
		var card = PanelContainer.new()
		var tone = Color("8fc7e0") if program[i][0] == "go" else Color("c9b8f0")
		card.add_stylebox_override("panel", UiTheme.box(Color("ffc23c") if i == _at_block else tone, 10, 4))
		card.rect_min_size = Vector2(80, 70)
		var sign_now = Control.new()
		sign_now.rect_min_size = Vector2(70, 60)
		sign_now.connect("draw", self, "_paint_sign", [sign_now, program[i]])
		card.add_child(sign_now)
		_row.add_child(card)
	if program.empty():
		var empty = UiTheme.label(U.t("Pilih blok di bawah. Programnya muncul di sini."), 19, Color("9a8a6a"))
		empty.valign = Label.VALIGN_CENTER
		empty.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_row.add_child(empty)


func _paint_sign(on, block):
	var c = on.rect_size * 0.5 - Vector2(0, 6 if block[1] > 1 else 0)
	_arrow_on(on, c, 20.0, block[0])
	if block[1] > 1:
		var font = U.font(17)
		on.draw_string(font, Vector2(on.rect_size.x * 0.5 - 10, on.rect_size.y - 2), "x%d" % block[1], LearnPicture.INK)


func _arrow_on(on, c: Vector2, r: float, what: String):
	if what == "go":
		on.draw_line(c - Vector2(r, 0), c + Vector2(r * 0.4, 0), LearnPicture.INK, 6.0, true)
		on.draw_colored_polygon(PoolVector2Array([c + Vector2(r * 0.2, -r * 0.6), c + Vector2(r, 0), c + Vector2(r * 0.2, r * 0.6)]), LearnPicture.INK)
		return
	var side = -1.0 if what == "left" else 1.0
	var from = -PI * 0.5 - side * PI * 0.55
	on.draw_arc(c + Vector2(0, 4), r * 0.7, min(from, from + side * PI * 1.1), max(from, from + side * PI * 1.1), 18, LearnPicture.INK, 6.0, true)
	var tip = c + Vector2(0, 4) + Vector2(cos(from + side * PI * 1.1), sin(from + side * PI * 1.1)) * r * 0.7
	on.draw_colored_polygon(PoolVector2Array([tip + Vector2(-r * 0.5, -r * 0.1), tip + Vector2(r * 0.5, -r * 0.1), tip + Vector2(0, r * 0.6)]), LearnPicture.INK)


func run():
	if running or _solved:
		return
	if program.empty():
		_note.text = U.t("Pilih dulu beberapa blok.")
		return
	_reset()
	for turn in loops:
		for i in program.size():
			for k in program[i][1]:
				_queue.append([program[i][0], i])
	running = true
	_wait = 0.0


func _cell(at: Vector2):
	var rows = boards[now]
	if at.y < 0 or at.y >= rows.size() or at.x < 0 or at.x >= rows[int(at.y)].length():
		return "#"
	return rows[int(at.y)][int(at.x)]


func _process(delta: float):
	if not running:
		return
	_wait -= delta
	_board.update()
	if _wait > 0.0:
		return
	_from = _place
	_turn = 0.0
	if _cell(_place) == "*" and not (_place in _got):
		_got.append(_place)
		emit_signal("sound", "ding")
	if _cell(_place) == "G" and _all_got():
		_win()
		return
	if _queue.empty():
		_miss("Belum sampai rumah. Tambah blok atau ubah programnya, ya!" if _cell(_place) != "G" else "Bintangnya masih tertinggal!")
		return
	var step = _queue.pop_front()
	if step[1] != _at_block:
		_at_block = step[1]
		_show_program()
	_wait = STEP
	match step[0]:
		"left":
			_way = posmod(_way - 1, 4)
			_turn = PI * 0.5
		"right":
			_way = (_way + 1) % 4
			_turn = -PI * 0.5
		"go":
			var to = _place + WAYS[_way]
			if _cell(to) == "#":
				_miss("Ada air di depan! Cari bug di programmu, lalu coba lagi.")
				return
			_place = to


func _all_got():
	for y in boards[now].size():
		for x in boards[now][y].length():
			if boards[now][y][x] == "*" and not (Vector2(x, y) in _got):
				return false
	return true


func _miss(words: String):
	running = false
	slips += 1
	_from = _place
	_note.text = U.t(words)
	emit_signal("sound", "bump")


func _win():
	running = false
	_solved = true
	_at_block = -1
	_show_program()
	_note.text = U.t("Berhasil! Programmu jalan dengan %d blok.") % program.size()
	emit_signal("sound", "ding")
	next_button.visible = true
	next_button.grab_focus()


func _next():
	now += 1
	if now >= boards.size():
		now = boards.size() - 1
		emit_signal("finished", slips / 2)
	else:
		_open()
		focus_first()


func _paint_board():
	var rows = boards[now]
	var wide = rows[0].length()
	var size = min(_board.rect_size.y / rows.size(), 72.0)
	var from = (_board.rect_size - Vector2(wide, rows.size()) * size) * 0.5
	for y in rows.size():
		for x in wide:
			var box = Rect2(from + Vector2(x, y) * size, Vector2.ONE * size)
			var cell = rows[y][x]
			_board.draw_rect(box, Color("6fb7e6") if cell == "#" else Color("a8d98a") if (x + y) % 2 else Color("b7e39a"))
			var c = box.position + box.size * 0.5
			if cell == "#":
				for k in [-0.18, 0.14]:
					_board.draw_arc(c + Vector2(k, k) * size, size * 0.13, PI * 1.15, PI * 1.85, 8, Color("d4eefa"), 3.0, true)
			elif cell == "G":
				_board.draw_rect(Rect2(c + Vector2(-0.26, -0.05) * size, Vector2(0.52, 0.38) * size), Color("fff3d8"))
				_board.draw_colored_polygon(PoolVector2Array([c + Vector2(-0.38, -0.05) * size, c + Vector2(0, -0.38) * size, c + Vector2(0.38, -0.05) * size]), Color("d8503a"))
				_board.draw_rect(Rect2(c + Vector2(-0.08, 0.08) * size, Vector2(0.16, 0.25) * size), Color("8a6240"))
			elif cell == "*" and not (Vector2(x, y) in _got):
				var points = PoolVector2Array()
				for i in 10:
					var a = -PI * 0.5 + PI * i / 5.0
					points.append(c + Vector2(cos(a), sin(a)) * size * (0.34 if i % 2 == 0 else 0.15))
				_board.draw_colored_polygon(points, Color("ffc23c"))
	_board.draw_rect(Rect2(from, Vector2(wide, rows.size()) * size), LearnPicture.INK, false, 3.0)
	# The Countryball, seen from above, with its eyes to the front.
	var t = clamp(1.0 - _wait / STEP, 0.0, 1.0) if running else 1.0
	var at = from + (_from.linear_interpolate(_place, t) + Vector2.ONE * 0.5) * size
	var angle = WAYS[_way].angle() + _turn * (1.0 - t)
	var picture = load(_flag)
	var r = size * 0.36
	var ring = PoolVector2Array()
	var places = PoolVector2Array()
	for i in 24:
		var a = TAU * i / 24.0
		ring.append(at + Vector2(cos(a), sin(a)) * r)
		places.append(Vector2(0.5, 0.5) + Vector2(cos(a) * 0.34, sin(a) * 0.5))
	_board.draw_colored_polygon(ring, Color.white, places, picture)
	_board.draw_arc(at, r, 0, TAU, 28, LearnPicture.INK, 3.0, true)
	for side in [-1, 1]:
		var eye = at + Vector2(r * 0.6, side * r * 0.42).rotated(angle)
		_board.draw_circle(eye, r * 0.28, Color.white)
		_board.draw_arc(eye, r * 0.28, 0, TAU, 16, LearnPicture.INK, 2.0, true)
		_board.draw_circle(eye + Vector2(r * 0.09, 0).rotated(angle), r * 0.12, LearnPicture.INK)
	# A small arrow in front makes left and right plain.
	var tip = at + Vector2(r * 1.36, 0).rotated(angle)
	_board.draw_colored_polygon(PoolVector2Array([tip, tip + Vector2(-9, -7).rotated(angle), tip + Vector2(-9, 7).rotated(angle)]), Color("d8372a"))
