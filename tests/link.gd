extends Node
## The line between two consoles, both ends in one program. As on a console
## without the short way 127.0.0.1:
##   AS_CONSOLE=1 godot --no-window --path . res://tests/link.tscn
## Each way of finding each other must do on its own.

const Line = preload("res://scripts/net/link.gd")

var failures = 0
var checks = 0
var _lost = ""


func check(fine, words):
	checks += 1
	failures += int(not fine)
	print("%s  %s" % ["ok  " if fine else "FAIL", words])


func _on_lost(reason):
	_lost = reason


func line(ways):
	var one = Line.new()
	one.port = 47911
	one.seek_port = 47912
	for way in one.ways:
		one.ways[way] = way in ways
	add_child(one)
	one.connect("lost", self, "_on_lost")
	return one


func until(object, method, args, seconds):
	var till = OS.get_ticks_msec() + seconds * 1000
	while not object.callv(method, args) and OS.get_ticks_msec() < till:
		yield(get_tree(), "idle_frame")
	yield(get_tree(), "idle_frame")
	return object.callv(method, args)


func found(guest): return not guest.hosts.empty()
func joined(a, b): return a.connected and b.connected
func got(one): return not one.inbox.empty()
func knows(one): return one.own != ""
func is_lost(): return _lost != ""


func _ready():
	SaveManager.root = "LinkSaves"
	check(GameInput.is_console(), "runs like a console")
	var home = ""
	for address in IP.get_local_addresses():
		if Line._is_private(address) and home == "":
			home = address
	check(Line.is_address("192.168.1.23") and not Line.is_address("192.168.1") and not Line.is_address("1.2.3.256") and not Line.is_address("a.b.c.d") and not Line.is_address(""), "addresses are checked")
	for way in ["call", "shout", "sweep", "last"]:
		SaveManager.set_setting("friend_address", home if way == "last" else "")
		var host = line([way])
		var guest = line([way])
		check(host.host({"id": "7", "host": "Budi", "name": "Kota", "country": "ID", "version": Line.version()}), "%s: the door opens" % way)
		check(guest.seek(), "%s: the search begins" % way)
		if way == "call":
			host.own = ""
			guest.own = ""
			check(yield(until(self, "knows", [host], 4), "completed") and yield(until(self, "knows", [guest], 4), "completed"), "each learns its address from its own call (%s, %s)" % [int(host.own != ""), int(guest.own != "")])
			check(Line._is_private(host.own), "and it is one of this network")
		var start = OS.get_ticks_msec()
		check(yield(until(self, "found", [guest], 12), "completed"), "%s: finds the host by this way alone (%d ms)" % [way, OS.get_ticks_msec() - start])
		if not guest.hosts.empty():
			check(guest.join(guest.hosts.keys()[0]), "%s: joins" % way)
			check(yield(until(self, "joined", [host, guest], 6), "completed"), "%s: both are connected" % way)
			var big = []
			for i in 40000:
				big.append([i, "bangku"])
			host.tell("world", big)
			check(yield(until(self, "got", [guest], 15), "completed") and guest.take()[0][1].size() == 40000, "%s: a big world arrives whole" % way)
			guest.tell("hello", "Siti")
			check(yield(until(self, "got", [host], 5), "completed") and host.take()[0] == ["hello", "Siti"], "%s: and the answer" % way)
			_lost = ""
			guest.close()
			check(yield(until(self, "is_lost", [], 4), "completed") and not host.connected and host.role == "host", "%s: the host sees at once that the guest is gone, the door stays open" % way)
		host.close()
		host.free()
		guest.close()
		guest.free()
	# Nobody at that address.
	_lost = ""
	var alone = line([])
	alone.join("127.0.0.1")
	check(yield(until(self, "is_lost", [], 18), "completed") and alone.role == "", "nobody there: it says so (%s)" % _lost)
	alone.free()
	print("link: %d checks, %d failed" % [checks, failures])
	get_tree().quit(failures)
