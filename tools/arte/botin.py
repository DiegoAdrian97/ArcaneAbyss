"""Botín en el suelo → assets/models/env/botin/*.glb

    python tools/arte/botin.py [piezas...]            exporta (todas si no se dice)
    python tools/arte/botin.py --hoja out.png [piezas]

Ejes Blender: apoyado en z=0, centrado. Un poco más grande que lo real: se tiene que reconocer a 6 m.
Materiales: los del mundo; "ropa" lo cambia el juego por cuero/hierro/tela y "liquido"/"vidrio" son de los frascos.
"""
import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import kit  # noqa: E402
from kit import R, T, Pieza  # noqa: E402

kit.UV_M = 0.7  # piezas chicas: la textura más apretada para que se vea el grano
SALIDA = os.path.join(kit.RAIZ, "assets/models/env/botin")
PI = math.pi
PIEZAS = {}


def pieza(fn):
    PIEZAS[fn.__name__] = fn
    return fn


def fin(p, **kw):
    return p, dict(suelo=0.0, ao_dist=.25, musgo=0, **kw)


def moneda(p, M):
    p.torno([(.036, 0), (.040, .003), (.040, .008), (.036, .011), (.030, .011), (.029, .008)], seg=14, mat="oro", jit=.0006, M=M)


@pieza
def monedas():
    p = Pieza("monedas", 3)
    r = p.rng
    for i in range(16):
        a, d = i * 2.4, .028 * math.sqrt(i)
        z = max(0.0, .036 - d * .32)
        moneda(p, T(d * math.cos(a), d * math.sin(a), z) @ R(r.uniform(-.5, .5) if z > .004 else r.uniform(-.1, .1), "X") @ R(r.uniform(-.4, .4) if z > .004 else 0, "Y"))
    return fin(p)


def _bolsa(p, M=None, mat="cuero", s=1.0):
    perfil = [(.02, 0), (.09, .006), (.125, .05), (.12, .1), (.085, .15), (.045, .175), (.04, .19), (.07, .225), (.062, .235)]
    p.torno([(a * s, z * s) for a, z in perfil], seg=14, mat=mat, jit=.006, M=M, tapas=False)
    aro = [(.047 * s * math.cos(t * PI / 6), .047 * s * math.sin(t * PI / 6), .183 * s) for t in range(12)]
    p.tubo(aro, .008 * s, seg=5, mat="corteza", cerrado=True, M=M)


@pieza
def bolsa_oro():
    p = Pieza("bolsa_oro", 5)
    _bolsa(p, T(0, 0, 0) @ R(.18, "X"))
    for i, (x, y) in enumerate(((.15, .04), (.17, -.05), (.1, -.13), (-.02, -.16), (.19, .1), (.13, -.02))):
        moneda(p, T(x, y, .002 + (.01 if i == 5 else 0)) @ R(.35 if i == 5 else .05, "X"))
    return fin(p)


@pieza
def bolsa():
    p = Pieza("bolsa", 7)
    _bolsa(p, R(.12, "Y"))
    return fin(p)


@pieza
def troncos():
    p = Pieza("troncos", 11)
    for i, (y, z, g) in enumerate(((-.075, .068, .04), (.075, .068, -.03), (0, .19, .02))):
        r = .068 + .006 * (i % 2)
        M = T(0, y, z) @ R(g) @ R(PI / 2, "Y")
        p.torno([(r * .97, -.26), (r, -.23), (r * 1.02, 0), (r * .98, .23), (r * .95, .25)], seg=11, mat="corteza", jit=.005, M=M, tapas=False)
        for s in (-1, 1):
            z0 = -.262 if s < 0 else .252
            p.torno([(r * .96, z0), (r * .55, z0 + s * .004), (r * .5, z0 + s * .001), (.004, z0 + s * .003)], seg=11, mat="madera_viga", jit=.001, M=M, tapas=False)
    for x in (-.13, .13):
        pts = [(x + .004 * math.sin(t * 5), .158 * math.cos(t) * (1 if math.sin(t) < .3 else .72), .128 + .142 * math.sin(t)) for t in [k * math.tau / 16 for k in range(16)]]
        p.tubo(pts, .011, seg=5, mat="paja", cerrado=True)
    return fin(p)


@pieza
def mineral():
    p = Pieza("mineral", 13)
    for x, y, r in ((0, 0, .105), (.13, .05, .07), (-.1, .08, .06), (.03, -.12, .055)):
        p.roca((x, y, r * .62), r, escala=(1, .9, .78), ruido=.2, sub=2, mat="roca")
        for k in range(7 if r > .1 else 3):
            a, b = k * 2.4, .35 + .5 * (k % 3) / 2
            p.roca((x + math.cos(a) * r * .8 * math.cos(b), y + math.sin(a) * r * .72 * math.cos(b), r * .62 + r * .7 * math.sin(b)), r * .24, ruido=.3, mat="bronce")
    return fin(p)


@pieza
def esencia():
    p = Pieza("esencia", 17)
    for i in range(7):
        a = i * 2.4
        h, w = (.26, .042) if i == 0 else (p.rng.uniform(.1, .19), p.rng.uniform(.022, .032))
        d = 0 if i == 0 else .05
        M = T(d * math.cos(a), d * math.sin(a), 0) @ R(a) @ R(0 if i == 0 else .45, "Y")
        p.torno([(w * .7, 0), (w, h * .25), (w * .9, h * .7), (.001, h)], seg=6, mat="cristal_arcano", jit=.002, M=M, tapas=False)
    p.roca((0, 0, .015), .075, escala=(1, 1, .4), mat="roca")
    return fin(p)


@pieza
def fragmento_runa():
    p = Pieza("fragmento_runa", 19)
    M = T(0, 0, .035) @ R(.22, "X")
    p.prisma([(-.13, -.15), (.09, -.16), (.14, -.03), (.06, .04), (.1, .15), (-.1, .17), (-.15, .02)], -.03, .03, eje="z", bisel=.012, mat="piedra_tallada", jit=.004, M=M)
    for a, b in (((-.03, -.1, .034), (-.03, .11, .034)), ((-.03, .11, .034), (.05, .05, .034)), ((.05, .05, .034), (-.03, 0, .034)), ((-.03, -.02, .034), (.05, -.09, .034))):
        p.tubo([a, b], .009, seg=5, mat="runa", M=M)
    return fin(p)


def _frasco(p, alto, ancho, M=None):
    c, k = ancho, alto
    p.torno([(c * .55, 0), (c * .95, k * .04), (c, k * .2), (c * .82, k * .42), (c * .34, k * .58), (c * .3, k * .8), (c * .42, k * .82), (c * .42, k * .87), (c * .3, k * .88)], seg=16, mat="vidrio", jit=0, M=M, tapas=False)
    p.torno([(.001, k * .03), (c * .86, k * .05), (c * .9, k * .2), (c * .78, k * .36), (.001, k * .37)], seg=14, mat="liquido", jit=0, M=M, tapas=False)
    p.torno([(c * .26, k * .8), (c * .29, k * .96), (c * .2, k)], seg=10, mat="corteza", jit=.002, M=M)
    aro = [(c * .36 * math.cos(t * PI / 6), c * .36 * math.sin(t * PI / 6), k * .62) for t in range(12)]
    p.tubo(aro, .007, seg=5, mat="cuero", cerrado=True, M=M)


@pieza
def frasco():
    p = Pieza("frasco", 23)
    _frasco(p, .3, .095)
    return fin(p)


@pieza
def cabeza():
    p = Pieza("cabeza", 29)
    p.torno([(.125, 0), (.132, .02), (.135, .09), (.122, .16), (.085, .215), (.03, .238), (.001, .24)], seg=18, mat="ropa", jit=.001, tapas=False)
    p.torno([(.12, .005), (.128, .09), (.112, .155), (.07, .2), (.001, .22)], seg=18, mat="obsidiana", jit=0, tapas=False)
    p.torno([(.142, .012), (.146, .022), (.146, .04), (.139, .05)], seg=18, mat="hierro", jit=.001, tapas=False)
    p.prisma([(-.016, .02), (.016, .02), (.02, .13), (-.02, .13)], -.15, -.125, bisel=.006, mat="hierro")
    p.prisma([(-.012, .13), (.012, .13), (.008, .235), (-.008, .235)], -.13, .13, bisel=.004, mat="hierro")
    return fin(p)


@pieza
def torso():
    p = Pieza("torso", 31)
    M = T(0, .02, .075) @ R(-PI / 2 + .12, "X")
    pecho = [(-.13, -.2), (.13, -.2), (.16, -.02), (.19, .1), (.15, .2), (.07, .16), (-.07, .16), (-.15, .2), (-.19, .1), (-.16, -.02)]
    p.prisma(pecho, -.075, .06, bisel=.03, mat="ropa", M=M)
    p.prisma([(-.15, -.21), (.15, -.21), (.15, -.16), (-.15, -.16)], -.085, .068, bisel=.008, mat="cuero", M=M)
    p.caja((0, -.088, -.185), (.05, .012, .045), bisel=.006, mat="bronce", M=M)
    for s in (-1, 1):
        p.torno([(.085, 0), (.08, .03), (.055, .06), (.001, .07)], seg=12, mat="ropa", M=M @ T(s * .165, 0, .15) @ R(s * .7, "Y"), tapas=False)
        p.tubo([(s * .05, -.08, .15), (s * .06, -.082, 0), (s * .1, -.082, -.16)], .012, seg=5, mat="cuero", M=M)
    return fin(p)


def _guante(p, M):
    p.torno([(.062, 0), (.055, .05), (.04, .12), (.043, .15)], seg=12, mat="ropa", M=M, tapas=False)
    p.caja((0, 0, .19), (.085, .045, .09), bisel=.014, mat="ropa", M=M)
    for i in range(4):
        x = -.031 + i * .0207
        p.tubo([(x, 0, .23), (x, .008, .27), (x, .028, .3)], .0115, seg=6, mat="ropa", M=M)
    p.tubo([(.045, 0, .17), (.07, .01, .2), (.075, .018, .23)], .013, seg=6, mat="ropa", M=M)
    aro = [(.062 * math.cos(t * PI / 6), .062 * math.sin(t * PI / 6), .012) for t in range(12)]
    p.tubo(aro, .008, seg=5, mat="cuero", cerrado=True, M=M)


@pieza
def manos():
    p = Pieza("manos", 37)
    for s in (-1, 1):
        _guante(p, T(s * .08, .13, .045 if s < 0 else .055) @ R(s * .22) @ R(PI / 2, "X") @ R(PI if s > 0 else 0))
    return fin(p)


@pieza
def piernas():
    p = Pieza("piernas", 41)
    for s in (-1, 1):
        M = T(s * .085, .2, .07) @ R(s * .1) @ R(PI / 2, "X")
        p.torno([(.075, 0), (.08, .08), (.066, .17), (.056, .2), (.064, .24), (.06, .33), (.045, .42)], seg=12, mat="ropa", M=M, tapas=False)
        p.torno([(.05, 0), (.058, .012), (.05, .03), (.001, .036)], seg=10, mat="hierro", M=M @ T(0, .062, .2) @ R(-PI / 2, "X"), tapas=False)
        for z in (.1, .32):
            aro = [(.079 * math.cos(t * PI / 6), .079 * math.sin(t * PI / 6), z) for t in range(12)] if z < .2 else [(.064 * math.cos(t * PI / 6), .064 * math.sin(t * PI / 6), z) for t in range(12)]
            p.tubo(aro, .008, seg=5, mat="cuero", cerrado=True, M=M)
    return fin(p)


@pieza
def botas():
    p = Pieza("botas", 43)
    for s in (-1, 1):
        M = T(s * .085, 0 if s < 0 else .03, 0) @ R(s * .18)
        p.torno([(.05, .05), (.052, .1), (.06, .2), (.07, .24), (.066, .25)], seg=12, mat="ropa", M=M @ T(0, .04, 0), tapas=False)
        p.prisma([(-.09, .012), (.09, .012), (.095, .06), (.06, .1), (0, .085), (-.075, .06)], -.045, .045, eje="x", bisel=.02, mat="ropa", M=M @ R(PI))
        p.prisma([(-.05, -.1), (.05, -.1), (.05, .1), (-.05, .1)], 0, .018, eje="z", bisel=.006, mat="cuero", M=M)
        aro = [(.057 * math.cos(t * PI / 6), .04 + .057 * math.sin(t * PI / 6), .15) for t in range(12)]
        p.tubo(aro, .008, seg=5, mat="cuero", cerrado=True, M=M)
    return fin(p)


@pieza
def anillo():
    p = Pieza("anillo", 47)
    M = T(0, 0, .072) @ R(PI / 2 - .25, "X")
    p.tubo([(.062 * math.cos(t * math.tau / 24), .062 * math.sin(t * math.tau / 24), 0) for t in range(24)], .012, seg=8, mat="oro", cerrado=True, M=M)
    p.torno([(.016, 0), (.026, .012), (.022, .022)], seg=8, mat="oro", M=M @ T(0, .066, 0) @ R(-PI / 2, "X"))
    p.torno([(.02, .02), (.022, .032), (.012, .046), (.001, .05)], seg=6, mat="cristal_arcano", jit=0, M=M @ T(0, .066, 0) @ R(-PI / 2, "X"), tapas=False)
    return fin(p)


@pieza
def amuleto():
    p = Pieza("amuleto", 53)
    pts = [(.13 * math.sin(t) * (1 - .25 * math.cos(t)), .02 + .14 * math.cos(t), .008 + .006 * math.sin(t * 3)) for t in [k * math.tau / 26 for k in range(26)]]
    p.tubo(pts, .0065, seg=5, mat="bronce", cerrado=True)
    M = T(0, -.16, .006)
    p.torno([(.06, 0), (.066, .006), (.066, .016), (.056, .022), (.04, .02)], seg=16, mat="oro", jit=.0005, M=M)
    p.torno([(.036, .016), (.034, .03), (.018, .042), (.001, .045)], seg=8, mat="cristal_arcano", jit=0, M=M, tapas=False)
    return fin(p)


@pieza
def colmillo():
    p = Pieza("colmillo", 59)
    for s, k in ((1, 1.0), (-1, .8)):
        pts = [(s * (.03 + .06 * u * u) * 1.2, (-.13 + .26 * u) * k, .028 * k + .05 * math.sin(u * PI) * k) for u in [i / 8 for i in range(9)]]
        p.tubo(pts, [k * (.03 * (1 - u) ** .7 + .002) for u in [i / 8 for i in range(9)]], seg=9, mat="hueso")
    return fin(p)


@pieza
def rollo():
    p = Pieza("rollo", 61)
    M = T(0, 0, .075) @ R(PI / 2, "Y")
    for r, w in ((.075, .2), (.055, .204), (.034, .208)):
        p.torno([(r, -w), (r + .004, -w * .5), (r, 0), (r + .004, w * .5), (r, w)], seg=16, mat="ropa", jit=.004, M=M, tapas=False)
        for s in (-1, 1):
            p.torno([(r, s * w), (r - .018, s * w * .995)], seg=16, mat="ropa", jit=.002, M=M, tapas=False)
    for x in (-.1, .1):
        p.tubo([(x, .082 * math.cos(t * PI / 8), .075 + .082 * math.sin(t * PI / 8)) for t in range(16)], .009, seg=5, mat="cuero", cerrado=True)
    p.prisma([(-.19, 0), (.19, 0), (.18, .012), (-.18, .012)], -.16, -.03, bisel=.004, mat="ropa")
    return fin(p)


@pieza
def engranaje():
    p = Pieza("engranaje", 67)
    M = T(0, 0, .03) @ R(.16, "X")
    pts = []
    for i in range(10):
        a = i * math.tau / 10
        for da, r in ((-.17, .1), (-.11, .135), (.11, .135), (.17, .1)):
            pts.append((r * math.cos(a + da), r * math.sin(a + da)))
    p.prisma(pts, -.018, .018, eje="z", bisel=.004, mat="bronce", M=M)
    p.torno([(.05, -.026), (.052, .026), (.03, .03), (.028, -.028)], seg=14, mat="hierro", M=M)
    return fin(p)


@pieza
def sello():
    p = Pieza("sello", 71)
    M = T(0, 0, .02) @ R(.14, "X")
    borde = [(.13 * math.cos(t), .13 * math.sin(t)) for t in [-.4 + k * (math.tau - 1.1) / 15 for k in range(16)]] + [(.03, .02), (.06, -.01)]
    p.prisma(borde, -.014, .014, eje="z", bisel=.006, mat="oro", M=M)
    for a in range(5):
        t = .5 + a * .9
        p.tubo([(.03 * math.cos(t), .03 * math.sin(t), .016), (.1 * math.cos(t), .1 * math.sin(t), .016)], .007, seg=5, mat="runa", M=M)
    return fin(p)


@pieza
def tablas():
    p = Pieza("tablas", 73)
    for i, (y, z, g) in enumerate(((-.09, .016, .02), (.02, .016, -.03), (.11, .016, .05), (-.03, .048, .25), (.06, .048, .2))):
        c, s = math.cos(g) * .24, math.sin(g) * .24
        p.viga((-c, y - s, z), (c, y + s, z), .085, .028, bisel=.006, mat="madera_tabla")
    return fin(p)


@pieza
def sillar():
    p = Pieza("sillar", 79)
    p.bloque((0, 0, .1), (.32, .22, .2), bisel=.018, desorden=.008, astillas=1, mat="piedra_sillar")
    return fin(p)


@pieza
def libro():
    p = Pieza("libro", 83)
    p.caja((0, 0, .008), (.22, .3, .014), bisel=.004, mat="cuero")
    p.caja((0, 0, .066), (.22, .3, .014), bisel=.004, mat="cuero")
    p.caja((.106, 0, .037), (.014, .3, .062), bisel=.005, mat="cuero")
    p.caja((-.004, 0, .037), (.2, .28, .046), bisel=0, mat="hueso")
    for sx in (-1, 1):
        for sy in (-1, 1):
            p.caja((sx * .09, sy * .13, .074), (.036, .036, .006), bisel=.002, mat="bronce")
    p.torno([(.03, .072), (.034, .078), (.02, .084), (.001, .085)], seg=10, mat="cristal_arcano", jit=0, tapas=False)
    return fin(p)


@pieza
def caja_herramientas():
    """La caja de Bram: abierta arriba, con mango, martillo, tenazas y cincel asomando."""
    p = Pieza("caja_herramientas", 89)
    L, A, H = .84, .42, .26
    p.caja((0, 0, .02), (L, A, .035), bisel=.006, mat="madera_tabla")
    for s in (-1, 1):
        for z in (.09, .2):
            p.viga((-L / 2, s * (A / 2 - .015), z), (L / 2, s * (A / 2 - .015), z), .03, .105, bisel=.008, mat="madera_tabla")
        p.prisma([(-A / 2, .02), (A / 2, .02), (A / 2, H), (.07, .47), (-.07, .47), (-A / 2, H)], s * L / 2 - .018, s * L / 2 + .018, eje="x", bisel=.01, mat="madera_viga")
        for y in (-A / 2, A / 2):
            p.caja((s * (L / 2 - .02), y, .13), (.075, .02, .26), bisel=.006, mat="hierro")
    p.tubo([(-L / 2 - .02, 0, .42), (L / 2 + .02, 0, .42)], .021, seg=10, mat="madera_viga")
    # martillo
    M = T(-.12, .07, .2) @ R(.25) @ R(-.75, "Y")
    p.tubo([(0, 0, -.2), (0, 0, .24)], .017, seg=8, mat="madera_viga", M=M)
    p.caja((0, 0, .26), (.19, .068, .068), bisel=.012, mat="hierro", M=M)
    # tenazas
    M = T(.17, -.05, .17) @ R(-.3) @ R(.6, "Y")
    for s in (-1, 1):
        p.tubo([(s * .055, 0, -.18), (s * .03, 0, 0), (0, s * .008, .12), (-s * .032, 0, .19), (-s * .006, 0, .26)], .0115, seg=6, mat="hierro", M=M)
    p.torno([(.02, -.016), (.02, .016)], seg=8, mat="bronce", M=M @ T(0, 0, .12) @ R(PI / 2, "X"))
    # cincel y sierra
    p.tubo([(.02, -.1, .05), (.06, -.13, .36)], [.012, .016], seg=6, mat="hierro")
    p.prisma([(-.3, .1), (-.06, .1), (-.02, .36), (-.24, .33)], .118, .124, bisel=0, mat="hierro")
    p.caja((-.12, .121, .37), (.15, .03, .07), bisel=.012, mat="madera_viga", M=R(.1, "Y"))
    return fin(p)


def construir(nombre):
    kit.reset()
    p, kw = PIEZAS[nombre]()
    kit.exportar(p.listo(**kw), SALIDA)
    print(f"TRIS {nombre} {p.tris()}", flush=True)
    return p.tris()


if __name__ == "__main__":
    a = sys.argv[1:]
    tabla = {n: construir(n) for n in (a or PIEZAS)}
    print("TOTAL", len(tabla), "piezas,", sum(tabla.values()), "tris")
