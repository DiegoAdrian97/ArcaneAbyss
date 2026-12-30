extends "res://tests/test_case.gd"
## Lo que llega de afuera: códigos, mensajes cifrados y respuestas STUN.

const Invite := preload("res://src/multiplayer/invite.gd")
const Link := preload("res://src/multiplayer/link.gd")

func test_codigo() -> void:
	var c := Invite.fresh()
	eq(Invite.clean(" " + Invite.pretty(c).to_lower() + "\n"), c, "se puede escribir con guiones y en minúsculas")
	eq(Invite.clean("192.168.0.10"), "", "una IP no es un código")
	eq(Invite.clean(c + "A"), "", "ni uno más largo")

func test_sobre() -> void:
	var a := Invite.of("ABCDEFGHJKLM")
	var data := "hola".to_utf8_buffer()
	var sealed: PackedByteArray = a.seal(data)
	eq(a.open(sealed), data, "lo abre quien tiene el código")
	ok(Invite.of("ABCDEFGHJKLN").open(sealed).is_empty(), "no lo abre otra sala")
	sealed[20] ^= 1
	ok(a.open(sealed).is_empty(), "ni si lo tocaron")
	ok(a.open(PackedByteArray([1, 2, 3])).is_empty(), "ni basura")

func test_prueba() -> void:
	var nonce := "1234".to_utf8_buffer()
	ok(Invite.same(Invite.proof("c|x", nonce, "g"), Invite.proof("c|x", nonce, "g")), "misma contraseña")
	ok(not Invite.same(Invite.proof("c|x", nonce, "g"), Invite.proof("c|y", nonce, "g")), "otra contraseña")
	ok(not Invite.same(Invite.proof("c|x", nonce, "g"), Invite.proof("c|x", nonce, "h")), "no sirve para el otro lado")

func test_stun() -> void:
	var id := "abcdefghijkl".to_utf8_buffer()
	var p := PackedByteArray([1, 1, 0, 12, 0x21, 0x12, 0xA4, 0x42]) + id + PackedByteArray([0, 0x20, 0, 8, 0, 1])
	p += PackedByteArray([(5000 >> 8) ^ 0x21, (5000 & 255) ^ 0x12, 8 ^ 0x21, 8 ^ 0x12, 4 ^ 0xA4, 4 ^ 0x42])
	eq(Link.parse_stun(p, id), ["8.8.4.4", 5000], "dirección pública")
	ok(Link.parse_stun(p.slice(0, 26), id).is_empty(), "respuesta cortada")
	ok(Link.parse_stun(p, "otrootrootro".to_utf8_buffer()).is_empty(), "respuesta ajena")
