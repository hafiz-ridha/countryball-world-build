class_name QuestionMaker
extends Reference
## Makes the rounds of a lesson: from its own bank of questions, or out of what
## the game knows about countries, food, words and numbers.
##   {"ask", "show", "answers": [[text, picture]], "right": index, "why"}

const ROUNDS = 5


## A handful of rounds for this level, all different.
static func rounds(lesson: Dictionary, level: int):
	var out = []
	var used = {}
	if lesson.has("bank"):
		var fitting = []
		for q in lesson["bank"]:
			if q["level"] == level:
				fitting.append(q)
		var others = []
		for q in lesson["bank"]:
			if q["level"] < level or level == 1 and q["level"] == 2:
				others.append(q)
		fitting.shuffle()
		others.shuffle()
		for q in U.slice(fitting + others, 0, ROUNDS):
			out.append(_from_bank(q))
		return out
	for i in 200:
		if out.size() >= ROUNDS:
			break
		var q = _make(lesson["make"], level)
		var key = q["ask"] + q["show"] + str(q["answers"][q["right"]])
		if not used.has(key):
			used[key] = true
			out.append(q)
	return out


static func _from_bank(q: Dictionary):
	var answers = []
	for a in q["answers"]:
		answers.append([Academy.said(a), a[2] if a.size() > 2 else ""])
	return question(Academy.said(q["ask"]), q["show"], answers, Academy.said(q["why"]))


## The right answer comes first here and is then mixed among the others.
static func question(ask: String, show: String, answers: Array, why = ""):
	var right = answers[0]
	var mixed = answers.duplicate()
	mixed.shuffle()
	return {"ask": ask, "show": show, "answers": mixed, "right": mixed.find(right), "why": why}


static func _t(a: String, b: String):
	return b if Lang.now() == "en" else a


static func _name(country: Dictionary):
	return U.t(country["name"])


## Different countries, the first one from `from` when that is given.
static func _countries(count: int, from = []):
	var all = Countries.all().duplicate()
	all.shuffle()
	if not from.empty():
		var first = Countries.find(U.pick(from))
		all.erase(first)
		all.push_front(first)
	return U.slice(all, 0, count)


static func _flag_answers(countries: Array, words = true):
	var out = []
	for c in countries:
		out.append([_name(c) if words else "", "flag:" + c["id"]])
	return out


static func _numbers(right: int, spread: int, count = 3, least = 0):
	var out = [right]
	for i in 100:
		if out.size() >= count:
			break
		var other = right + U.randi_range(-spread, spread)
		if other >= least and not (other in out):
			out.append(other)
	var answers = []
	for n in out:
		answers.append([str(n), ""])
	return answers


static func _make(kind: String, level: int):
	var book = Academy.book()
	var many = 3 if level < 3 else 4
	match kind:
		"flag":
			var some = _countries(many)
			if level == 1:
				return question(_t("Mana bendera %s?", "Which flag is %s?") % _name(some[0]), "", _flag_answers(some, false))
			var names = []
			for c in some:
				names.append([_name(c), ""])
			return question(_t("Bendera negara mana ini?", "Whose flag is this?"), "flag:" + some[0]["id"], names)
		"capital":
			var some = []
			for c in _countries(25, book["capitals"].keys()):
				if book["capitals"].has(c["id"]) and some.size() < many:
					some.append(c)
			var names = []
			for c in some:
				names.append([Academy.said(book["capitals"][c["id"]]), ""])
			return question(_t("Apa ibu kota %s?", "What is the capital of %s?") % _name(some[0]), "flag:" + some[0]["id"], names)
		"landmark":
			var some = _countries(many)
			return question(_t("Landmark ini ada di negara mana?", "Which country is this landmark in?"), "mark:" + some[0]["id"], _flag_answers(some))
		"map":
			var some = _countries(many)
			return question(_t("Negara mana yang ditunjuk pin merah?", "Which country does the red pin show?"), "draw:map:%s:%s" % [some[0]["longitude"], some[0]["latitude"]], _flag_answers(some))
		"count":
			if level == 3:
				var each = U.pick([2, 5])
				var groups = U.randi_range(2, 4)
				return question(_t("Ada berapa bola semuanya?", "How many balls in all?"), "draw:groups:%d:%d" % [groups, each], _numbers(groups * each, 4, 4, 1))
			var n = U.randi_range(3, 10) if level == 1 else U.randi_range(8, 20)
			return question(_t("Ada berapa bola?", "How many balls?"), "draw:dots:%d" % n, _numbers(n, 2 if level == 1 else 3, 3, 1))
		"plusminus":
			var top = [0, 10, 50, 100][level]
			var plus = randf() < 0.5
			var a = U.randi_range(1, top - 1)
			var b = U.randi_range(1, top - a) if plus else U.randi_range(1, a)
			var result = a + b if plus else a - b
			var show = "draw:sum:%d:%s:%d" % [a, "+" if plus else "-", b] if level == 1 else ""
			return question("%d %s %d = ?" % [a, "+" if plus else "-", b], show, _numbers(result, 3 if level == 1 else 10, many))
		"times":
			var a = U.randi_range(2, [0, 4, 5, 9][level])
			var b = U.randi_range(1 if level == 1 else 2, [0, 4, 10, 10][level])
			return question("%d × %d = ?" % [a, b], "draw:groups:%d:%d" % [a, b] if a <= 4 and b <= 5 else "", _numbers(a * b, 4 if level < 3 else 9, many, 1),
					_t("%d kelompok, masing-masing %d.", "%d groups of %d.") % [a, b])
		"shapes":
			return _shapes(level)
		"measure":
			return _measure(level)
		"clock":
			var hour = U.randi_range(1, 12)
			var minutes = [[0], [0, 30], [15, 30, 45, 10, 20]][level - 1]
			var minute = U.pick(minutes)
			var times = [_time(hour, minute)]
			for i in 60:
				if times.size() >= many:
					break
				var other = _time(U.randi_range(1, 12), U.pick(minutes))
				if not (other in times):
					times.append(other)
			var answers = []
			for t in times:
				answers.append([t, ""])
			return question(_t("Pukul berapa ini?", "What time is it?"), "draw:clock:%d:%d" % [hour, minute], answers)
		"market":
			return _market(level)
		"words":
			return _word(level, many)
		"missing":
			var entry = _entry(level)
			var word = entry[2 if Lang.now() == "en" else 1]
			var i = U.randi_range(0, word.length() - 1)
			var letters = [word[i]]
			for k in 100:
				if letters.size() >= many:
					break
				var other = "aiueobdgklmnprst"[randi() % 16]
				# Two letters may both make a word; similar vowels are left to level 3.
				if not (other in letters) and (level == 3 or (other in "aiueo") == (word[i] in "aiueo")):
					letters.append(other)
			var answers = []
			for l in letters:
				answers.append([l.to_upper(), ""])
			return question((word.substr(0, i) + "_" + word.substr(i + 1)).to_upper(), entry[0], answers, word.to_upper())
		"pattern":
			return _pattern(level)
		"history":
			var stories = JsonData.load_dict("res://data/history/stories.json")
			var id = U.pick(stories.keys())
			var answers = []
			for a in stories[id]["answers"]:
				answers.append([LandmarkStory.said(a), ""])
			return question(LandmarkStory.said(stories[id]["question"]), "mark:" + id, answers)
		"dishes":
			return _dish(many)
		"houses":
			var house = U.pick(book["houses"])
			var i = randi() % house[1].size()
			return question(_t("%s ini dari negara mana?", "Which country is this from: %s?") % U.t(house[2][i]), "learn:house_%s_%s" % [house[0], house[1][i]], _flag_answers(_countries(many, [house[0]])))
		"colours":
			var mixes = [["e8372a", "ffd21f", "f58a1f", "jingga", "orange"], ["2f6fd0", "ffd21f", "4fae4f", "hijau", "green"], ["e8372a", "2f6fd0", "8a4fae", "ungu", "purple"],
					["e8372a", "ffffff", "f79ab0", "merah muda", "pink"], ["000000", "ffffff", "8f8f8f", "abu-abu", "grey"], ["2f6fd0", "ffffff", "8fbcf0", "biru muda", "light blue"]]
			mixes.shuffle()
			var answers = []
			for m in U.slice(mixes, 0, many):
				answers.append([_t(m[3], m[4]), "draw:colour:" + m[2]])
			return question(_t("Dua warna ini dicampur jadi apa?", "What do these two colours make?"), "draw:mix:%s:%s" % [mixes[0][0], mixes[0][1]], answers)
	return question("1 + 1 = ?", "", _numbers(2, 2))


static func _time(hour: int, minute: int):
	return ("%d:%02d" if Lang.now() == "en" else "%d.%02d") % [hour, minute]


static func _shapes(level: int):
	var names = {"circle": ["Lingkaran", "Circle"], "square": ["Persegi", "Square"], "triangle": ["Segitiga", "Triangle"], "rectangle": ["Persegi panjang", "Rectangle"], "star": ["Bintang", "Star"],
			"pentagon": ["Segi lima", "Pentagon"], "hexagon": ["Segi enam", "Hexagon"], "oval": ["Oval", "Oval"], "cube": ["Kubus", "Cube"]}
	if level == 1:
		var some = ["circle", "square", "triangle", "rectangle", "star", "oval"]
		some.shuffle()
		var answers = []
		for id in U.slice(some, 0, 3):
			answers.append(["", "draw:shape:" + id])
		return question(_t("Mana yang bernama %s?", "Which one is the %s?") % Academy.said(names[some[0]]).to_lower(), "", answers)
	if level == 2:
		var id = U.pick(["triangle", "square", "rectangle", "pentagon", "hexagon"])
		if randf() < 0.5:
			return question(_t("Ada berapa sisi bentuk ini?", "How many sides does this shape have?"), "draw:shape:" + id, _numbers({"triangle": 3, "square": 4, "rectangle": 4, "pentagon": 5, "hexagon": 6}[id], 2, 3, 2))
		var some = ["triangle", "square", "rectangle", "pentagon", "hexagon", "circle"]
		some.erase(id)
		some.shuffle()
		return question(_t("Apa nama bentuk ini?", "What is this shape called?"), "draw:shape:" + id, [[Academy.said(names[id]), ""], [Academy.said(names[some[0]]), ""], [Academy.said(names[some[1]]), ""]])
	match randi() % 3:
		0:
			var side = U.randi_range(2, 10)
			return question(_t("Sisi persegi ini %d cm. Berapa kelilingnya?", "Each side of this square is %d cm. How far is it all the way round?") % side, "draw:shape:square", _units(side * 4, 8, 4), "%d + %d + %d + %d" % [side, side, side, side])
		1:
			var a = U.randi_range(3, 9)
			var b = U.randi_range(2, a - 1)
			return question(_t("Taman ini panjangnya %d petak dan lebarnya %d petak. Ada berapa petak?", "This garden is %d squares long and %d squares wide. How many squares is that?") % [a, b], "draw:shape:rectangle", _numbers(a * b, 8, 4, 1), "%d × %d" % [a, b])
	return question(_t("Kubus punya berapa sisi datar?", "How many flat faces does a cube have?"), "draw:shape:cube", _numbers(6, 3, 4, 2), _t("Seperti dadu: 1 sampai 6!", "Like a dice: 1 to 6!"))


static func _units(right: int, spread: int, count: int):
	var out = _numbers(right, spread, count, 1)
	for a in out:
		a[0] += " cm"
	return out


static func _measure(level: int):
	if level == 1:
		if randf() < 0.5:
			var lengths = [3, 5, 7, 9]
			lengths.shuffle()
			lengths = U.slice(lengths, 0, 3)
			var tones = [_t("Merah", "Red"), _t("Biru", "Blue"), _t("Hijau", "Green")]
			var most = lengths.find(lengths.max())
			var answers = [[tones[most], ""]]
			for i in 3:
				if i != most:
					answers.append([tones[i], ""])
			return question(_t("Mana yang paling panjang?", "Which one is the longest?"), "draw:bars:%d,%d,%d" % lengths, answers)
		var side = U.pick([-1, 1])
		return question(_t("Mana yang lebih berat?", "Which one is heavier?"), "draw:weigh:%d" % side, [[_t("Bola merah", "Red ball") if side < 0 else _t("Kotak biru", "Blue box"), ""], [_t("Kotak biru", "Blue box") if side < 0 else _t("Bola merah", "Red ball"), ""]],
				_t("Yang berat turun ke bawah.", "The heavy side goes down."))
	if level == 2 or randf() < 0.4:
		var n = U.randi_range(3, 12)
		return question(_t("Berapa panjang pensil ini?", "How long is this pencil?"), "draw:ruler:%d" % n, _units(n, 3, 3 if level == 2 else 4))
	var facts = [["1 meter = ... cm", "1 metre = ... cm", "100", "10", "1000", "50"], ["1 kilogram = ... gram", "1 kilogram = ... grams", "1000", "100", "10", "500"], ["1 jam = ... menit", "1 hour = ... minutes", "60", "24", "100", "30"],
			["1 hari = ... jam", "1 day = ... hours", "24", "12", "60", "7"], ["1 minggu = ... hari", "1 week = ... days", "7", "5", "10", "12"], ["1 kilometer = ... meter", "1 kilometre = ... metres", "1000", "100", "10", "60"]]
	var one = U.pick(facts)
	return question(_t(one[0], one[1]), "", [[one[2], ""], [one[3], ""], [one[4], ""], [one[5], ""]])


static func _market(level: int):
	var goods = [["need_apple", "Apel", "Apple"], ["need_banana", "Pisang", "Banana"], ["need_carrot", "Wortel", "Carrot"], ["need_bread", "Roti", "Bread"], ["need_egg", "Telur", "Egg"], ["need_fish", "Ikan", "Fish"], ["need_milk", "Susu", "Milk"]]
	goods.shuffle()
	var one = goods[0]
	var two = goods[1]
	if level == 1:
		var price = U.randi_range(2, 9)
		var answers = []
		for n in _numbers(price, 3, 3, 1):
			answers.append(["", "draw:coins:" + n[0]])
		return question(_t("%s harganya %d koin. Mana uang yang pas?", "%s: %d coins. Which is the right money?") % [_t(one[1], one[2]), price], "food:" + one[0], answers)
	if level == 2:
		var a = U.randi_range(2, 12)
		var b = U.randi_range(2, 8)
		return question(_t("%s %d koin, %s %d koin. Berapa semuanya?", "%s %d coins, %s %d coins. How much together?") % [_t(one[1], one[2]), a, _t(two[1], two[2]).to_lower(), b], "food:" + one[0], _numbers(a + b, 4, 3, 1), "%d + %d = %d" % [a, b, a + b])
	var each = U.randi_range(2, 6)
	var count = U.randi_range(2, 3)
	return question(_t("Kamu beli %d %s, satu harganya %d koin. Uangmu 20 koin. Berapa kembaliannya?", "You buy %d of these (%s) at %d coins each. You have 20 coins. How much is left?") % [count, _t(one[1], one[2]).to_lower(), each], "food:" + one[0], _numbers(20 - count * each, 5, 4),
			"20 - %d = %d" % [count * each, 20 - count * each])


static func _entry(level: int):
	var fitting = []
	for w in Academy.book()["words"]:
		if int(w[3]) == level:
			fitting.append(w)
	return U.pick(fitting)


static func _word(level: int, many: int):
	var one = _entry(level)
	# Everybody learns the words of the other language.
	var here = 2 if Lang.now() == "en" else 1
	var there = 3 - here
	var answers = [[one[there], ""]]
	for i in 100:
		if answers.size() >= many:
			break
		var other = [_entry(level)[there], ""]
		if not (other in answers):
			answers.append(other)
	return question(_t("Apa bahasa Inggrisnya \"%s\"?", "What is \"%s\" in Indonesian?") % one[here], one[0], answers)


static func _pattern(level: int):
	if level == 3 and randf() < 0.6:
		var by = U.pick([2, 3, 4, 5, 10])
		var from = U.randi_range(1, 10)
		var parts = []
		for i in 4:
			parts.append(str(from + by * i))
		return question(_t("Angka berapa berikutnya?", "Which number comes next?"), "draw:seq:%s,?" % PoolStringArray(parts).join(","), _numbers(from + by * 4, 5, 4, 1), "+%d" % by)
	var bits = []
	for i in 100:
		if bits.size() >= 4:
			break
		var bit = "cstx"[randi() % 4] + "rbyg"[randi() % 4]
		if not (bit in bits):
			bits.append(bit)
	var plan = U.pick([[[0, 1]], [[0, 1, 2], [0, 0, 1], [0, 1, 1]], [[0, 1, 1, 0], [0, 1, 2, 1], [0, 0, 1, 2]]][level - 1])
	var length = [5, 6, 7][level - 1]
	var parts = []
	for i in length:
		parts.append(bits[plan[i % plan.size()]])
	var right = bits[plan[length % plan.size()]]
	var answers = [["", "draw:seq:" + right]]
	for bit in bits:
		if bit != right and answers.size() < 3:
			answers.append(["", "draw:seq:" + bit])
	return question(_t("Apa berikutnya?", "What comes next?"), "draw:seq:%s,?" % PoolStringArray(parts).join(","), answers)


## A dish that only one country has, so that there is one answer.
static func _dish(many: int):
	var menus = Foods.book()["menus"]
	var by_key = {}
	for c in Countries.all():
		by_key[c["config"].get_file().get_basename()] = c["id"]
	for i in 200:
		var key = U.pick(menus.keys())
		# The first dishes of a menu are the best known ones.
		var dish = U.pick(U.slice(menus[key], 0, 9))
		var homes = 0
		for other in menus:
			homes += int(dish in menus[other])
		if homes == 1 and by_key.has(key) and not (dish in ["pancakes", "fried_chicken", "falafel", "hummus"]):
			return question(_t("%s adalah makanan khas negara mana?", "Which country is known for %s?") % U.t(Foods.book()["foods"][dish]["name"]), "food:" + dish, _flag_answers(_countries(many, [by_key[key]])))
	return question("1 + 1 = ?", "", _numbers(2, 2))
