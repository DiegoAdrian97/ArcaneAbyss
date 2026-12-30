extends RefCounted
## Código de invitación: de él salen el tema por el que se encuentran los equipos y las claves con que se cifra todo lo que pasa
## por un servidor ajeno. 60 bits al azar: sin el código no se puede encontrar la sala ni leer lo que se dice.

const LETTERS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789" # sin I, O, 0 ni 1: se dictan por teléfono
const SIZE := 12
const ROUNDS := 4000

var code := ""
var topic := ""
var _key: PackedByteArray
var _sign: PackedByteArray


static func fresh() -> String:
	var out := ""
	for b in Crypto.new().generate_random_bytes(SIZE):
		out += LETTERS[b & 31]
	return out

## Lo que se escribió, limpio; "" si no es un código.
static func clean(text: String) -> String:
	var out := ""
	for c in text.to_upper():
		if LETTERS.contains(c):
			out += c
		elif not c in "- \t\r\n":
			return ""
	return out if out.length() == SIZE else ""

static func pretty(raw: String) -> String:
	return "%s-%s-%s" % [raw.substr(0, 4), raw.substr(4, 4), raw.substr(8, 4)]

static func of(raw: String) -> RefCounted:
	var i := new()
	i.code = raw
	var seed_ := ("arcane-abyss|" + raw).to_utf8_buffer()
	for n in ROUNDS: # probar códigos de a millones sale caro
		seed_ = _sha(seed_)
	i.topic = _sha(seed_ + "tema".to_utf8_buffer()).hex_encode().left(32)
	i._key = _sha(seed_ + "clave".to_utf8_buffer())
	i._sign = _sha(seed_ + "firma".to_utf8_buffer())
	return i

static func _sha(data: PackedByteArray) -> PackedByteArray:
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA256)
	h.update(data)
	return h.finish()

static func mac(key: PackedByteArray, data: PackedByteArray) -> PackedByteArray:
	return Crypto.new().hmac_digest(HashingContext.HASH_SHA256, key, data)

## Prueba de que se conocen el código y la contraseña, sin mandarlos.
static func proof(secret: String, nonce: PackedByteArray, side: String) -> PackedByteArray:
	if not _slow.has(secret):
		if _slow.size() > 8:
			_slow.clear()
		var key := secret.to_utf8_buffer()
		for n in ROUNDS: # adivinar la contraseña con una prueba en la mano sale caro
			key = _sha(key)
		_slow[secret] = key
	return mac(_slow[secret], nonce + side.to_utf8_buffer())

static var _slow := {}

## Prueba de que un lugar guardado es de uno.
static func seat(token: String, nonce: PackedByteArray) -> PackedByteArray:
	return mac(token.to_utf8_buffer(), nonce) if token != "" else PackedByteArray()

static func same(a: PackedByteArray, b: PackedByteArray) -> bool:
	return a.size() == b.size() and Crypto.new().constant_time_compare(a, b)


func seal(plain: PackedByteArray) -> PackedByteArray:
	var iv := Crypto.new().generate_random_bytes(16)
	var data := plain.duplicate()
	var pad := 16 - data.size() % 16
	for n in pad:
		data.append(pad)
	var aes := AESContext.new()
	aes.start(AESContext.MODE_CBC_ENCRYPT, _key, iv)
	var out := iv + aes.update(data)
	aes.finish()
	return out + mac(_sign, out).slice(0, 16)

## Vacío si no es de esta sala o alguien lo tocó.
func open(sealed: PackedByteArray) -> PackedByteArray:
	if sealed.size() < 48 or sealed.size() % 16 != 0:
		return PackedByteArray()
	var body := sealed.slice(0, sealed.size() - 16)
	if not same(mac(_sign, body).slice(0, 16), sealed.slice(sealed.size() - 16)):
		return PackedByteArray()
	var aes := AESContext.new()
	aes.start(AESContext.MODE_CBC_DECRYPT, _key, body.slice(0, 16))
	var out := aes.update(body.slice(16))
	aes.finish()
	var pad := out[-1]
	return out.slice(0, out.size() - pad) if pad >= 1 and pad <= 16 else PackedByteArray()
