extends Node
## The line between two consoles (or computers) that play in one world. One is
## the host, who owns the world; the other is the guest. This file only finds,
## connects and carries messages; what they mean is up to SharedWorld.
##
## Sockets of the engine on one and the same network: a router, or the hotspot
## of a phone without internet. Local wireless without any network needs the
## service "ldn" of the console, which this build of the engine does not hold;
## it would only have to give both an address before host() and join().
##
## No single way to find each other is sure to work on every network, so there
## are several at once: the guest calls out to all, the host calls out to all,
## the guest asks every address of the network one by one, and an address can
## be typed. The console cannot be asked for its own address; each learns it
## from its own call, which comes back to it.

signal found
signal lost(reason)

## Variables only so that several tests can run side by side.
var port = 47311
var seek_port = 47312
const CALL = "CBWB?"
const ANSWER = "CBWB!"
const ECHO = "CBWB="
## Networks of common routers and phones, for when the own one is not known.
const COMMON = ["192.168.1.", "192.168.0.", "192.168.100.", "192.168.18.", "192.168.43.", "192.168.8.", "172.20.10.", "192.168.2.", "192.168.10.", "192.168.50.", "192.168.31.", "192.168.68.", "192.168.137.", "192.168.3.", "192.168.4.", "192.168.86.", "192.168.88.", "10.0.0.", "10.0.1.", "10.42.0."]
## Addresses asked per second, one by one.
const SWEEP = 90.0
const READ_AT_ONCE = 16384
const LARGEST = 6000000
## Seconds of silence after which the other is gone.
const PATIENCE = 12.0
const PATIENCE_OPENING = 60.0

## "", "host" or "guest".
var role = ""
## Hosts that answered: address -> {"name", "country", "version", "seen"}.
var hosts = {}
## What a host tells about its world.
var card = {}
## The other one is there and may be written to.
var connected = false
## The other world stands open: from then on silence means it is gone.
var both_open = false
var inbox = []
var seeking = false
## The own address, once known.
var own = ""
## For the line on the screen that tells what happens.
var calls_sent = 0
var calls_failed = 0
var calls_heard = 0
## The guest got the world and opens it: that takes long and is silent.
var opening = false
## Tests switch these off one by one.
var ways = {"call": true, "shout": true, "sweep": true, "last": true}

var _server
var _udp
var _peer
var _waiting = false
var _out = PoolByteArray()
var _in = PoolByteArray()
var _silence: float = 0.0
var _beat: float = 0.0
var _call_in: float = 0.0
var _shout_in: float = 0.0
var _sweep: float = 0.0
var _swept = 0
var _tries = 0
var _address = ""
var _token = ""


func _ready():
	pause_mode = Node.PAUSE_MODE_PROCESS


static func version():
	return str(ProjectSettings.get_setting("application/config/version")) + "/1"


## Opens the door of this world. False when the network does not allow it.
func host(new_card: Dictionary):
	close()
	_server = TCP_Server.new()
	_udp = PacketPeerUDP.new()
	if _server.listen(port, "0.0.0.0") != OK:
		close()
		return false
	# Without the answering part nobody would find this world.
	if _udp.listen(seek_port, "0.0.0.0") != OK:
		close()
		return false
	_udp.set_broadcast_enabled(true)
	card = new_card
	role = "host"
	_begin()
	return true


## Starts to look for hosts; they come in `hosts`.
func seek():
	close()
	_udp = PacketPeerUDP.new()
	# On a known port the calls of hosts are heard too; without it the rest goes on.
	if _udp.listen(seek_port + 1, "0.0.0.0") != OK and _udp.listen(0, "0.0.0.0") != OK:
		_udp = null
		return false
	_udp.set_broadcast_enabled(true)
	seeking = true
	_begin()
	return true


func _begin():
	_call_in = 0.0
	_shout_in = 0.0
	_sweep = 0.0
	_swept = 0
	calls_sent = 0
	calls_failed = 0
	calls_heard = 0
	own = ""
	_token = str(OS.get_ticks_usec()) + str(OS.get_unix_time()) + OS.get_unique_id().md5_text().substr(0, 8)
	# A computer can be asked; a console gives nothing here.
	for address in IP.get_local_addresses():
		if _is_private(address) and own == "":
			own = address


## An address of a home network, written as four numbers.
static func is_address(text: String):
	var parts = text.split(".")
	if parts.size() != 4:
		return false
	for part in parts:
		if not part.is_valid_integer() or part.length() > 3 or int(part) < 0 or int(part) > 255:
			return false
	return true


static func _is_private(text: String):
	if not is_address(text):
		return false
	var parts = text.split(".")
	return parts[0] == "192" and parts[1] == "168" or parts[0] == "10" or parts[0] == "172" and int(parts[1]) >= 16 and int(parts[1]) <= 31


func join(address: String):
	_stop_seeking()
	_address = address
	_tries = 3
	if not _dial():
		return false
	role = "guest"
	return true


func _dial():
	_tries -= 1
	_peer = StreamPeerTCP.new()
	_waiting = true
	_silence = 0.0
	if _peer.connect_to_host(_address, port) != OK:
		_peer = null
		_waiting = false
		return false
	return true


## Sends one message. Nothing is lost and the order stays.
func tell(kind: String, data = null):
	if not connected:
		return
	var body = var2bytes([kind, data])
	var size = body.size()
	_out.append_array(PoolByteArray([size & 255, (size >> 8) & 255, (size >> 16) & 255, (size >> 24) & 255]))
	_out.append_array(body)


## The messages that came since the last time.
func take():
	var result = inbox
	inbox = []
	return result


## Shows the guest out, but keeps the door open.
func drop():
	if _peer != null:
		_flush()
		if _peer != null:
			_peer.disconnect_from_host()
	_peer = null
	connected = false
	both_open = false
	opening = false
	_waiting = false
	_out = PoolByteArray()
	_in = PoolByteArray()
	inbox = []


func close():
	drop()
	_stop_seeking()
	if _server != null:
		_server.stop()
		_server = null
	role = ""


func _stop_seeking():
	seeking = false
	hosts = {}
	if _udp != null:
		_udp.close()
		_udp = null


func _process(delta: float):
	# A frame that took long, while a country opens, says nothing of the other.
	delta = min(delta, 0.2)
	if _udp != null:
		if role == "host":
			_answer()
			_shout(delta)
		elif seeking:
			_ask(delta)
	if role == "host" and _server != null and _server.is_connection_available():
		var who = _server.take_connection()
		if _peer == null:
			_peer = who
			_greet()
		else:
			who.disconnect_from_host()
	if _peer == null:
		return
	if _waiting:
		var status = _peer.get_status()
		_silence += delta
		if status == StreamPeerTCP.STATUS_CONNECTED:
			_waiting = false
			_greet()
		elif status == StreamPeerTCP.STATUS_ERROR or status == StreamPeerTCP.STATUS_NONE or _silence > 5.0:
			_peer.disconnect_from_host()
			if _tries <= 0 or not _dial():
				_gone("Tidak bisa tersambung.")
		return
	_beat -= delta
	if _beat <= 0.0:
		_beat = 1.0
		tell("beat")
	_silence += delta
	# Reading and writing tell by themselves when the line is cut. The engine's
	# get_status() counts waiting bytes for that, which not every console allows.
	if not _read() or not _flush():
		_gone("Sambungan terputus.")
		return
	if _silence > (PATIENCE_OPENING if opening and not both_open else PATIENCE):
		_gone("Sambungan terputus.")


func _greet():
	_peer.set_no_delay(true)
	connected = true
	both_open = false
	opening = false
	_silence = 0.0
	_beat = 0.0


func _gone(reason: String):
	var was_host = role == "host"
	drop()
	if not was_host:
		role = ""
	emit_signal("lost", reason)


func _answer():
	while _udp.get_available_packet_count() > 0:
		var packet = _udp.get_packet()
		if packet.size() > 200:
			continue
		var words = packet.get_string_from_utf8()
		if _is_echo(words):
			continue
		if words != CALL:
			continue
		calls_heard += 1
		if _peer != null:
			continue
		if _udp.set_dest_address(_udp.get_packet_ip(), _udp.get_packet_port()) == OK:
			_udp.put_packet((ANSWER + JSON.print(card)).to_utf8())


## The host calls out as well: some networks carry calls one way only.
func _shout(delta: float):
	_shout_in -= delta
	if _shout_in > 0.0:
		return
	_shout_in = 1.0
	_to_all(ECHO + _token, seek_port)
	if _peer == null and ways["shout"]:
		_to_all(ANSWER + JSON.print(card), seek_port + 1)


## The own call, come back, tells the own address.
func _is_echo(words: String):
	if not words.begins_with(ECHO):
		return false
	if words == ECHO + _token and own == "":
		own = _udp.get_packet_ip()
	return true


func _send(address: String, to: int, words: String):
	_udp.set_dest_address(address, to)
	return _udp.put_packet(words.to_utf8()) == OK


func _to_all(words: String, to: int):
	var fine = _send("255.255.255.255", to, words)
	if own != "":
		# Some networks carry only the call to their own numbers.
		fine = _send(_net_of(own) + "255", to, words) or fine
	calls_sent += int(fine)
	calls_failed += int(not fine)


static func _net_of(address: String):
	return address.substr(0, address.find_last(".") + 1)


## Asks one address after the other, for networks that carry no calls to all.
func _ask_each(delta: float):
	_sweep = min(_sweep + delta * SWEEP, 10.0)
	var nets = [_net_of(own)] if own != "" else COMMON
	while _sweep >= 1.0:
		_sweep -= 1.0
		var at = _swept % (254 * nets.size())
		_swept += 1
		_send(nets[at / 254] + str(at % 254 + 1), seek_port, CALL)


func _ask(delta: float):
	_call_in -= delta
	if _call_in <= 0.0:
		_call_in = 0.8
		_to_all(ECHO + _token, seek_port + 1)
		if ways["call"]:
			_to_all(CALL, seek_port)
			if not GameInput.is_console():
				_send("127.0.0.1", seek_port, CALL)
		var last = str(SaveManager.load_settings().get("friend_address", ""))
		if ways["last"] and is_address(last):
			_send(last, seek_port, CALL)
	if ways["sweep"] and hosts.empty():
		_ask_each(delta)
	var news = false
	while _udp.get_available_packet_count() > 0:
		var packet = _udp.get_packet()
		if packet.size() > 1000:
			continue
		var words = packet.get_string_from_utf8()
		if _is_echo(words) or not words.begins_with(ANSWER):
			continue
		calls_heard += 1
		var read = JSON.parse(words.substr(ANSWER.length()))
		if read.error != OK or typeof(read.result) != TYPE_DICTIONARY:
			continue
		var entry = {"host": ProfileScreen.clean(read.result.get("host")), "name": str(read.result.get("name", "")).substr(0, 40), "country": str(read.result.get("country", "")), "version": str(read.result.get("version", "")), "seen": 5.0}
		# The own computer answers twice, on its address and on 127.0.0.1.
		var known = false
		for address in hosts:
			known = known or str(read.result.get("id")) == str(hosts[address].get("id")) and address != _udp.get_packet_ip()
		entry["id"] = str(read.result.get("id"))
		if known:
			continue
		news = news or not hosts.has(_udp.get_packet_ip())
		hosts[_udp.get_packet_ip()] = entry
	for address in hosts.keys():
		hosts[address]["seen"] -= delta
		if hosts[address]["seen"] < 0.0:
			hosts.erase(address)
			news = true
	if news:
		emit_signal("found")


func _flush():
	if _peer == null or _waiting or _out.empty():
		return true
	var sent = _peer.put_partial_data(_out)
	if sent[0] != OK:
		return false
	if sent[1] >= _out.size():
		_out = PoolByteArray()
	elif sent[1] > 0:
		_out = _out.subarray(sent[1], _out.size() - 1)
	return true


## False when the line is cut. Takes what is there without asking how much.
func _read():
	var came = false
	var cut = false
	for _i in 16:
		var got = _peer.get_partial_data(READ_AT_ONCE)
		if got[0] != OK:
			cut = true
			break
		if got[1].empty():
			break
		came = true
		_in.append_array(got[1])
	if not came:
		return not cut
	_silence = 0.0
	var at = 0
	while _in.size() - at >= 4:
		var size = _in[at] | (_in[at + 1] << 8) | (_in[at + 2] << 16) | (_in[at + 3] << 24)
		if size <= 0 or size > LARGEST:
			return false
		if _in.size() - at < 4 + size:
			break
		# Never objects or scripts, only plain values.
		var message = bytes2var(_in.subarray(at + 4, at + 3 + size), false)
		at += 4 + size
		if typeof(message) == TYPE_ARRAY and message.size() == 2 and typeof(message[0]) == TYPE_STRING and message[0] != "beat" and inbox.size() < 5000:
			inbox.append(message)
	if at >= _in.size():
		_in = PoolByteArray()
	elif at > 0:
		_in = _in.subarray(at, _in.size() - 1)
	return not cut
