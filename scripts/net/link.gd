extends Node
## The line between two consoles (or computers) that play in one world. One is
## the host, who owns the world; the other is the guest. This file only finds,
## connects and carries messages; what they mean is up to SharedWorld.
##
## Sockets of the engine on one and the same network: a router, or the hotspot
## of a phone without internet. Local wireless without any network needs the
## service "ldn" of the console, which this build of the engine does not hold;
## it would only have to give both an address before host() and join().

signal found
signal lost(reason)

## Variables only so that several tests can run side by side.
var port = 47311
var seek_port = 47312
const CALL = "CBWB?"
const ANSWER = "CBWB!"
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

var _server
var _udp
var _peer
var _waiting = false
var _out = PoolByteArray()
var _in = PoolByteArray()
var _silence: float = 0.0
var _beat: float = 0.0
var _call_in: float = 0.0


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
	card = new_card
	role = "host"
	return true


## Starts to look for hosts; they come in `hosts`.
func seek():
	close()
	_udp = PacketPeerUDP.new()
	if _udp.listen(0, "0.0.0.0") != OK:
		_udp = null
		return false
	_udp.set_broadcast_enabled(true)
	seeking = true
	_call_in = 0.0
	return true


func join(address: String):
	_stop_seeking()
	_peer = StreamPeerTCP.new()
	if _peer.connect_to_host(address, port) != OK:
		_peer = null
		return false
	role = "guest"
	_waiting = true
	_silence = 0.0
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
		_peer.disconnect_from_host()
	_peer = null
	connected = false
	both_open = false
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
	var status = _peer.get_status()
	if _waiting:
		_silence += delta
		if status == StreamPeerTCP.STATUS_CONNECTED:
			_waiting = false
			_greet()
		elif status == StreamPeerTCP.STATUS_ERROR or status == StreamPeerTCP.STATUS_NONE or _silence > 8.0:
			_gone("Tidak bisa tersambung.")
		return
	if status != StreamPeerTCP.STATUS_CONNECTED:
		_gone("Sambungan terputus.")
		return
	_beat -= delta
	if _beat <= 0.0:
		_beat = 1.0
		tell("beat")
	_silence += delta
	_read()
	_flush()
	if _silence > (PATIENCE if both_open else PATIENCE_OPENING):
		_gone("Sambungan terputus.")


func _greet():
	_peer.set_no_delay(true)
	connected = true
	both_open = false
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
		var words = _udp.get_packet()
		if words.size() > 200 or words.get_string_from_utf8() != CALL or _peer != null:
			continue
		if _udp.set_dest_address(_udp.get_packet_ip(), _udp.get_packet_port()) == OK:
			_udp.put_packet((ANSWER + JSON.print(card)).to_utf8())


func _ask(delta: float):
	_call_in -= delta
	if _call_in <= 0.0:
		_call_in = 0.8
		for address in ["255.255.255.255", "127.0.0.1"]:
			if address == "127.0.0.1" and GameInput.is_console():
				continue
			_udp.set_dest_address(address, seek_port)
			_udp.put_packet(CALL.to_utf8())
	var news = false
	while _udp.get_available_packet_count() > 0:
		var packet = _udp.get_packet()
		if packet.size() > 1000:
			continue
		var words = packet.get_string_from_utf8()
		if not words.begins_with(ANSWER):
			continue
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
	if _out.empty() or _peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
		return
	var sent = _peer.put_partial_data(_out)
	if sent[0] != OK:
		return
	if sent[1] >= _out.size():
		_out = PoolByteArray()
	elif sent[1] > 0:
		_out = _out.subarray(sent[1], _out.size() - 1)


func _read():
	var there = _peer.get_available_bytes()
	if there <= 0:
		return
	var got = _peer.get_partial_data(there)
	if got[0] != OK or got[1].empty():
		return
	_silence = 0.0
	_in.append_array(got[1])
	var at = 0
	while _in.size() - at >= 4:
		var size = _in[at] | (_in[at + 1] << 8) | (_in[at + 2] << 16) | (_in[at + 3] << 24)
		if size <= 0 or size > LARGEST:
			_gone("Sambungan terputus.")
			return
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
