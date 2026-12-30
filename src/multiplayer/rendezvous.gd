extends Node
## Punto de encuentro: buzones públicos MQTT por WebSocket seguro. No hay servidor propio ni cuentas. Se usan varios a la vez, así
## que si uno se cae la sala sigue. Solo ven paquetes cifrados (Invite). Para usar un servidor propio: ARCANE_COOP=wss://…

signal received(box: int, data: PackedByteArray)

const BROKERS: Array[String] = ["wss://broker.emqx.io:8084/mqtt", "wss://broker.hivemq.com:8884/mqtt", "wss://test.mosquitto.org:8081/mqtt"]
const PING := 25.0
const RETRY := 6.0
const MAX_PACKET := 131072

class Box:
	var url: String
	var ws: WebSocketPeer
	var ready := false
	var hello := false
	var buffer := PackedByteArray()
	var wait := 0.0
	var ping := 0.0
	var deaf := 0.0

var boxes: Array[Box] = []
var _topic := ""


func open(topic: String) -> void:
	close()
	_topic = topic
	var own := OS.get_environment("ARCANE_COOP")
	for url in (PackedStringArray([own]) if own != "" else PackedStringArray(BROKERS)):
		var b := Box.new()
		b.url = url
		boxes.append(b)
		_dial(b)

func close() -> void:
	for b in boxes:
		if b.ws:
			b.ws.close()
	boxes.clear()

func ready_count() -> int:
	return boxes.filter(func(b: Box) -> bool: return b.ready).size()

func _exit_tree() -> void:
	close()

func _dial(b: Box) -> void:
	b.ready = false
	b.hello = false
	b.buffer.clear()
	b.wait = 0.0
	b.deaf = 0.0
	b.ws = WebSocketPeer.new()
	b.ws.supported_protocols = PackedStringArray(["mqtt"])
	b.ws.inbound_buffer_size = MAX_PACKET * 2
	b.ws.outbound_buffer_size = MAX_PACKET * 2
	b.ws.connect_to_url(b.url)

## `best` manda por un solo buzón (el tráfico del juego); si no, por todos (los avisos).
func send(topic: String, data: PackedByteArray, best := -1) -> void:
	var packet := _packet(0x30, _text(topic) + data)
	for i in boxes.size():
		var b := boxes[i]
		if b.ready and (best < 0 or best == i) and b.ws.get_current_outbound_buffered_amount() < MAX_PACKET:
			b.ws.send(packet)

func _process(delta: float) -> void:
	for i in boxes.size():
		if i >= boxes.size():
			return # alguien cerró la sala al recibir un aviso
		var b := boxes[i]
		b.ws.poll()
		match b.ws.get_ready_state():
			WebSocketPeer.STATE_OPEN:
				if not b.hello:
					b.hello = true
					var id := "aa" + Crypto.new().generate_random_bytes(8).hex_encode()
					b.ws.send(_packet(0x10, _text("MQTT") + PackedByteArray([4, 2, 0, 60]) + _text(id)))
				b.ping += delta
				b.deaf += delta
				if b.deaf > PING * 2.0 + 5.0: # la PC durmió o cambió de red: la conexión ya no está
					_dial(b)
					continue
				if b.ping > PING:
					b.ping = 0.0
					b.ws.send(PackedByteArray([0xC0, 0]))
				while b.ws.get_available_packet_count() > 0:
					b.deaf = 0.0
					b.buffer.append_array(b.ws.get_packet())
					if b.buffer.size() > MAX_PACKET * 2:
						b.ws.close()
						break
				_read(b, i)
			WebSocketPeer.STATE_CLOSED:
				b.ready = false
				b.wait += delta
				if b.wait > RETRY:
					_dial(b)
			_:
				b.wait += delta
				if b.wait > RETRY * 2.0:
					_dial(b)

func _read(b: Box, index: int) -> void:
	while b.buffer.size() >= 2:
		var size := 0
		var head := 1
		var shift := 0
		while true:
			if head >= b.buffer.size():
				return
			var n := b.buffer[head]
			size |= (n & 127) << shift
			head += 1
			shift += 7
			if n < 128:
				break
			if shift > 21:
				b.ws.close()
				return
		if size > MAX_PACKET:
			b.ws.close()
			return
		if b.buffer.size() < head + size:
			return
		var kind := b.buffer[0] >> 4
		var body := b.buffer.slice(head, head + size)
		b.buffer = b.buffer.slice(head + size)
		match kind:
			2: # aceptado: pedir lo de esta sala
				if body.size() == 2 and body[1] == 0:
					b.ws.send(_packet(0x82, PackedByteArray([0, 1]) + _text(_topic) + PackedByteArray([0])))
				else:
					b.ws.close()
			9:
				b.ready = true
				b.wait = 0.0
			3:
				if body.size() > 2:
					var n := (body[0] << 8) | body[1]
					if body.size() >= 2 + n:
						received.emit(index, body.slice(2 + n))
						if not b in boxes:
							return

static func _text(s: String) -> PackedByteArray:
	var raw := s.to_utf8_buffer()
	return PackedByteArray([raw.size() >> 8, raw.size() & 255]) + raw

static func _packet(kind: int, body: PackedByteArray) -> PackedByteArray:
	var out := PackedByteArray([kind])
	var n := body.size()
	while true:
		out.append((n & 127) | (128 if n > 127 else 0))
		n >>= 7
		if n == 0:
			break
	return out + body
