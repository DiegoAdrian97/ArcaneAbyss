"""Kit aldea (Rescoldo) → assets/models/env/aldea/*.glb

    python tools/arte/aldea.py [piezas...]            exporta (todas si no se dice)
    python tools/arte/aldea.py --hoja out.png piezas  hoja de contacto al atardecer
    python tools/arte/aldea.py --ver out.png pieza    render grande de una pieza
    python tools/arte/aldea.py --plaza out.png        plaza armada

Ejes Blender: frente = +Y (Godot -Z), Z arriba, pivote centro de la base.
"""
import math
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import casa as C  # noqa: E402
import cripta as K  # noqa: E402
import kit  # noqa: E402
from kit import R, T, Matrix, Pieza, Vector  # noqa: E402

PI = math.pi
PIEZAS = {}


def pieza(fn):
    PIEZAS[fn.__name__] = fn
    return fn


def base_casa(p, w, d, zp, H, huecos_por_lado, t=0.3, roto=0.1, paso=1.5, grosor=0.42):
    """Zócalo de piedra + 4 muros de entramado. huecos_por_lado[k] = lista para muro_entramado."""
    for k in range(4):
        M, L = C.lado(w, d, k, t)
        abre = huecos_por_lado[k]
        puertas = [(o[0], o[2] + .36, o[1] + o[3]) for o in abre if o[4] != "vent"]
        C.zocalo(p, L + (.12 if k % 2 == 0 else -.6), zp, M, grosor=grosor, huecos=puertas)
        C.muro_entramado(p, L - (0 if k % 2 == 0 else .1), zp, H, M, abre=abre, t=t, roto=roto, paso=paso)
        for o in abre:
            x, z0, a, h, tipo = o
            if tipo == "vent":
                C.ventana(p, x, z0, a, h, M, t=t)


def col_casa(p, w, d, H, alto):
    p.col_caja((0, 0, H / 2), (w, d, H))
    p.col_convexa([(sx * (w / 2 + .3), sy, z) for sx in (-1, 1) for sy, z in ((-d / 2, H), (d / 2, H), (0, H + alto))])


# ------------------------------------------------------------------ casas
@pieza
def casa_b():
    p = Pieza("casa_b", 2)
    w, d, zp, H, alto = 8.6, 6.4, .85, 3.25, 3.7
    frente = [(-2.6, .22, 1.15, 2.15, "puerta"), (-.55, 1.45, .75, .95, "vent"), (-4.0 + .3, 1.5, .5, .8, "vent")]
    der = [(-1.0, 1.4, .9, 1.0, "vent")]
    atras = [(-2.0, 1.45, .9, .95, "vent"), (1.8, 1.45, .9, .95, "vent")]
    izq = [(1.1, 1.45, .7, .9, "vent")]
    base_casa(p, w, d, zp, H, [frente, der, atras, izq])
    C.puerta_fija(p, -2.6, .22, 1.15, 2.15, C.lado(w, d, 0)[0])
    for k, sx in ((1, 1), (3, -1)):
        C.hastial(p, d, H, alto, C.lado(w, d, k)[0], vent=k == 1)
    C.techo(p, w, d, H, alto, vuelo=.45, alero=.55, comba=.22, panza=.12, canalon=False, asim=.15)
    # cuerpo saliente con frontón propio
    bw, bd, bx, bH, ba = 3.3, 1.0, 2.25, 3.55, 2.05
    y = d / 2 + bd
    Mf = T(bx, y - .15, 0)
    huecos = [(0, 1.3, 1.5, 1.2, "vent")]
    C.zocalo(p, bw + .1, zp, Mf)
    C.muro_entramado(p, bw, zp, bH, Mf, abre=huecos, roto=0)
    C.ventana(p, 0, 1.3, 1.5, 1.2, Mf)
    C.hastial(p, bw, bH, ba, Mf)
    for s in (-1, 1):
        Ml = T(bx + s * (bw / 2 - .15), d / 2 + bd / 2 - .15, 0) @ R(-s * PI / 2)
        C.zocalo(p, bd - .2, zp, Ml)
        C.muro_entramado(p, bd, zp, bH, Ml, abre=[], riostras=False, roto=0)
    largo = d / 2 + bd
    C.techo(p, largo, bw, bH, ba, M=T(bx, largo / 2 - .05, 0) @ R(PI / 2), vuelo=.2, alero=.3, comba=.06,
            panza=.06, canalon=False)
    C.chimenea(p, -w / 2 - .12, -.9, 0, 7.6, lado_=.95, inclina=.22)
    C.cartel_colgante(p, T(.55, d / 2 + .05, 2.75), "disco", largo=.8)
    # leña apilada bajo el alero
    for i in range(20):
        fila, col = divmod(i, 7)
        x, z = -1.25 + col * .2 + fila * .1, .09 + fila * .17
        p.torno([(.085, 0), (.095, .55)], seg=6, mat="madera_viga",
                M=T(x + 1.2, d / 2 + .72, z) @ R(PI / 2, "X"))
    C.torcer(p, inclina=(.3, -.1), alto=7.0, ruido=.05)
    col_casa(p, w, d, H, alto)
    p.col_caja((bx, d / 2 + bd / 2, bH / 2), (bw, bd, bH))
    p.marca("luz_puerta", (-2.6, d / 2 + .6, 2.3))
    p.marca("spot_puerta", (-2.6, d / 2 + 1.2, 0))
    return p, {}


# ------------------------------------------------------------------ props
def poste(p, x, y, z0, z1, a=.16, incl=(0, 0), mat="madera_viga"):
    C.torcida(p, (x, y, z0), (x + incl[0], y + incl[1], z1), a, a, comba=.03, n=3, mat=mat)


@pieza
def farol():
    p = Pieza("farol", 5)
    # base de piedra
    for i in range(5):
        a = i * PI * 2 / 5
        p.roca((.24 * math.cos(a), .24 * math.sin(a), .08), .17, escala=(1.2, 1, .8), sub=1)
    p.torno([(.25, 0), (.22, .18), (.15, .3)], seg=7, mat="piedra_tallada")
    pts = [(0, 0, .2), (.035, 0, 1.0), (-.02, .01, 1.9), (.015, 0, 2.65), (.05, 0, 3.05)]
    p.tubo(pts, [.12, .1, .09, .085, .07], seg=7, mat="madera_viga")
    for z in (.42, 1.55, 2.62):  # zunchos
        p.torno([(.118, z), (.128, z + .02), (.118, z + .09)], seg=7, mat="hierro", tapas=False)
    # brazo forjado con voluta
    C.tabla(p, (-.12, 0, 2.86), (.82, 0, 2.93), .085, .095)
    p.tubo([(.02, 0, 2.25), (.24, 0, 2.42), (.45, 0, 2.68), (.55, 0, 2.86)], .024, seg=5)
    p.tubo([(.78 + .1 * (1 - i / 14) * math.cos(i * .55) - .02, 0, 3.02 + .1 * (1 - i / 14) * math.sin(i * .55))
            for i in range(13)], .017, seg=4)
    x = .66
    p.cadena((x, 0, 2.88), (x, 0, 2.62), eslabon=.085, grosor=.012)
    zt = 2.6  # farol colgante hexagonal
    p.torno([(.02, zt + .02), (.05, zt - .02), (.09, zt - .05), (.24, zt - .17), (.25, zt - .19), (.17, zt - .2)],
            seg=6, mat="hierro", jit=0, M=T(x, 0, 0))
    z0, z1 = zt - .63, zt - .2
    for i in range(6):
        a = i * PI / 3
        C.tabla(p, (.172 * math.cos(a), .172 * math.sin(a), z1), (.128 * math.cos(a), .128 * math.sin(a), z0),
                .024, .024, mat="hierro", M=T(x, 0, 0), bisel=0, jit=0)
    p.torno([(.118, z0 + .02), (.155, z1 - .01)], seg=6, mat="vidrio_luz", M=T(x, 0, 0), jit=0, tapas=False)
    p.torno([(.01, z0 - .13), (.05, z0 - .08), (.15, z0 - .02), (.14, z0 + .025)], seg=6, mat="hierro",
            M=T(x, 0, 0), jit=0)
    p.col_caja((0, 0, 1.5), (.3, .3, 3.0))
    p.marca("luz_farol", (x, 0, zt - .4))
    return p, {}


@pieza
def casa_a():
    p = Pieza("casa_a", 3)
    w, d, zp, H, alto = 6.6, 5.4, .7, 2.75, 3.3
    frente = [(1.3, .2, 1.15, 2.1, "puerta"), (-1.4, 1.25, 1.2, .9, "vent")]
    base_casa(p, w, d, zp, H, [frente, [(.8, 1.2, .7, .85, "vent")], [(-1.2, 1.25, .8, .85, "vent")], []], roto=.2)
    C.puerta_fija(p, 1.3, .2, 1.15, 2.1, C.lado(w, d, 0)[0])
    for k in (1, 3):
        C.hastial(p, d, H, alto, C.lado(w, d, k)[0])
    C.techo(p, w, d, H, alto, tipo="paja", vuelo=.45, alero=.75, comba=.3, panza=-.12)
    C.chimenea(p, w / 2 - .7, -1.2, 3.2, 6.7, lado_=.7, inclina=.18)
    # cobertizo lateral con leña
    for y in (-1.6, 1.4):
        poste(p, -w / 2 - 1.25, y, 0, 1.95)
        C.tabla(p, (-w / 2 - 1.4, y, 1.9), (-w / 2 + .1, y, 2.45), .1, .12)
    S = lambda u, v: Vector((-2.0 + 4.0 * u, 1.65 * (1 - v), 1.9 + .65 * v - .07 * math.sin(PI * u)))
    C.paja(p, S, 4.0, T(-w / 2, -.1, 0) @ R(PI / 2))
    for i in range(22):
        f, c = divmod(i, 8)
        p.torno([(.1, 0), (.11, .7)], seg=6, mat="madera_viga",
                M=T(-w / 2 - .95, -1.3 + c * .23 + f * .11, .1 + f * .19) @ R(PI / 2, "Y"))
    C.torcer(p, inclina=(-.14, .08), alto=6.0, ruido=.05)
    col_casa(p, w, d, H, alto)
    p.marca("luz_puerta", (1.3, d / 2 + .5, 2.3))
    p.marca("spot_puerta", (1.3, d / 2 + 1.2, 0))
    return p, {}


@pieza
def casa_c():
    p = Pieza("casa_c", 4)
    w, d, H1, H2, alto = 5.2, 5.2, 2.7, 5.35, 3.6
    w2, d2 = 5.9, 5.9
    for k in range(4):
        M, L = C.lado(w, d, k, .42)
        hue = [(.8, 1.35, 2.25)] if k == 0 else []
        C.zocalo(p, L if k % 2 == 0 else L - .7, H1, M, huecos=hue, hilada=.44)
    M0 = C.lado(w, d, 0, .42)[0]
    C.puerta_fija(p, .8, .18, 1.15, 2.1, M0, t=.42)
    C.ventana(p, -1.3, 1.25, .7, .8, M0 @ T(0, .1, 0), postigos=False)
    for k in (0, 2):  # ménsulas y vigas del voladizo
        M = C.lado(w, d, k, .42)[0]
        for x in (-2.3, -.75, .75, 2.3):
            C.tabla(p, (x, -.1, H1 + .06), (x, .72, H1 + .06), .16, .18, M=M)
            C.tabla(p, (x, .2, H1 - .65), (x, .6, H1 - .02), .12, .12, M=M)
    for k in range(4):
        M, L = C.lado(w2, d2, k, .28)
        abre = [(-1.3, 3.65, .85, 1.0, "vent"), (1.2, 3.65, .85, 1.0, "vent")] if k == 0 else \
            [(.4 if k == 1 else -.5, 3.65, .85, 1.0, "vent")]
        L -= 0 if k % 2 == 0 else .1
        C.muro_entramado(p, L, H1 + .1, H2, M, abre=abre, t=.28, paso=1.25)
        for x, z0, a, h, _ in abre:
            C.ventana(p, x, z0, a, h, M, t=.28)
    for k in (1, 3):
        C.hastial(p, d2, H2, alto, C.lado(w2, d2, k, .28)[0], vent=k == 1)
    C.techo(p, w2, d2, H2, alto, vuelo=.35, alero=.35, comba=.14, panza=.16, asim=.2)
    C.chimenea(p, -1.2, -d2 / 2 - .2, 0, 8.6, lado_=.8, inclina=.2)
    C.torcer(p, inclina=(.3, .1), alto=8.5, ruido=.04)
    p.col_caja((0, 0, H1 / 2), (w, d, H1))
    p.col_caja((0, 0, (H1 + H2) / 2), (w2, d2, H2 - H1))
    p.col_convexa([(x, y, z) for x in (-3.2, 3.2) for y, z in ((-3, H2), (3, H2), (0, H2 + alto))])
    p.marca("luz_puerta", (.8, d / 2 + .5, 2.3))
    p.marca("spot_puerta", (.8, d / 2 + 1.3, 0))
    return p, {}


def interior_base(p, w, d, zp, H, huecos, t=.3, paso=1.6):
    """Muros de casa habitable: zócalo y vidrios a dos caras. huecos[k] como en base_casa."""
    for k in range(4):
        M, L = C.lado(w, d, k, t)
        abre = huecos[k]
        puertas = [(o[0], o[2] + .36, o[1] + o[3]) for o in abre if o[4] != "vent"]
        C.zocalo(p, L if k % 2 == 0 else L - 2 * t, zp, M, grosor=t + .1, huecos=puertas, doble=True)
        C.muro_entramado(p, L if k % 2 == 0 else L - 2 * t, zp, H, M, abre=abre, t=t, roto=0, paso=paso)
        for x, z0, a, h, tipo in abre:
            if tipo == "vent":
                C.ventana(p, x, z0, a, h, M, t=t, doble=True)


@pieza
def casa_jugador():
    p = Pieza("casa_jugador", 5)
    w, d, zp, H, alto, t = 9.4, 7.4, .9, 3.3, 3.6, .3
    px = 1.4
    frente = [(px, .12, 1.35, 2.3, "puerta"), (-2.3, 1.25, 1.2, 1.0, "vent"), (3.45, 1.35, .7, .9, "vent")]
    interior_base(p, w, d, zp, H, [frente, [(.3, 1.3, 1.0, 1.0, "vent")], [(2.2, 1.3, 1.0, 1.0, "vent")],
                                   [(1.6, 1.3, .9, 1.0, "vent")]])
    M0 = C.lado(w, d, 0, t)[0]
    C.marco_puerta(p, px, .12, 1.35, 2.3, M0, t)
    hoja = C.hoja_suelta(p, 1.33, 2.27, M0 @ T(px - .665, .03, .13))
    for k in (1, 3):
        C.hastial(p, d, H, alto, C.lado(w, d, k, t)[0], vent=k == 3)
    C.techo(p, w, d, H, alto, vuelo=.4, alero=.6, comba=.2, panza=.08, faltan=.01)
    # porche
    for x in (px - 1.15, px + 1.15):
        poste(p, x, d / 2 + 1.15, 0, 2.62, a=.17)
        C.tabla(p, (x, d / 2, 2.95), (x, d / 2 + 1.35, 2.6), .1, .12)
    S = lambda u, v: Vector((-1.45 + 2.9 * u, 1.5 * (1 - v), 2.66 + .45 * v - .05 * math.sin(PI * u)))
    C.faldon(p, S, 2.9, T(px, d / 2, 0))
    C.piso_tablas(p, w - .5, d - .5, .12)
    C.vigas_techo(p, w - .3, d - .3, H - .02)
    C.hogar(p, T(-2.6, -d / 2 + t - .02, .1), alto=3.3)
    C.chimenea(p, -2.6, -d / 2 - .1, 0, 7.9, lado_=.95, inclina=.1)
    # tabique bajo que separa el rincón de la cama
    for i in range(3):
        poste(p, 2.2, -d / 2 + .5 + i * .95, .12, 1.25, a=.11)
    C.tabla(p, (2.2, -d / 2 + .3, 1.25), (2.2, -d / 2 + 2.45, 1.25), .14, .1)
    for i in range(12):
        p.caja((2.2, -d / 2 + .45 + i * .17, .68), (.05, .15, 1.05), bisel=0, mat="madera_tabla")
    C.torcer(p, inclina=(.07, -.04), alto=7.0, ruido=.025)
    C.col_muros(p, w, d, H, .36, px, 1.4)
    p.col_caja((2.2, -d / 2 + 1.4, .7), (.14, 2.2, 1.2))
    p.col_convexa([(px + sx * .8, y, z) for sx in (-1, 1) for y, z in ((d / 2, 0), (d / 2 + .6, 0), (d / 2, .12))])
    for n, pos in (("mueble_cama", (3.6, -2.3, .12)), ("mueble_baul", (3.6, -.7, .12)),
                   ("mueble_mesa", (-1.2, .3, .12)), ("mueble_silla", (-1.2, 1.2, .12)),
                   ("mueble_estanteria", (-4.1, -.6, .12)), ("mueble_alquimia", (-4.0, 1.9, .12)),
                   ("mueble_encantamiento", (3.7, 1.9, .12)), ("mueble_hechizos", (0, -3.0, .12)),
                   ("luz_techo", (0, 0, 2.7)), ("luz_puerta", (px, d / 2 + .8, 2.4)),
                   ("spot_entrada", (px, d / 2 - 1.2, .12)), ("spot_hogar", (-2.6, -1.8, .12))):
        p.marca(n, pos)
    return p, {}, [hoja]


def lucarna(p, x, y, z, ancho=1.3, alto=.95, fondo=1.6):
    """Buhardilla: frente con ventana y techo propio; frente hacia +y."""
    M = T(x, y, z)
    for s in (-1, 1):
        C.tabla(p, (s * ancho / 2, 0, -.15), (s * ancho / 2, 0, alto), .16, .14, M=M)
        p.prisma([(-fondo, alto), (0, alto), (0, -.15)], s * ancho / 2 - .05, s * ancho / 2 + .05, bisel=0,
                 mat="revoque", M=M, eje="x")
    C.ventana(p, 0, .05, ancho - .26, alto - .2, M, t=.14, postigos=False)
    p.prisma([(-ancho / 2, -.15), (ancho / 2, -.15), (ancho / 2, .02), (-ancho / 2, .02)], -.08, .03, bisel=0,
             mat="revoque", M=M)
    p.prisma([(-ancho / 2, alto - .1), (ancho / 2, alto - .1), (0, alto + .62)], -.08, .03, bisel=0,
             mat="revoque", M=M)
    C.techo(p, fondo, ancho, alto, .65, M=T(x, y - fondo / 2 + .05, z) @ R(PI / 2), vuelo=.15, alero=.22,
            comba=.03, panza=.02, canalon=False, deck=True)


@pieza
def taberna():
    p = Pieza("taberna", 6)
    w, d, zp, H, alto, t = 13.2, 9.2, 1.25, 3.55, 4.6, .34
    px = -1.2
    frente = [(px, .14, 1.6, 2.45, "puerta"), (-4.9, 1.45, 1.3, 1.15, "vent"), (-3.1, 1.45, .8, 1.15, "vent"),
              (1.6, 1.45, 1.3, 1.15, "vent"), (4.4, 1.45, 1.3, 1.15, "vent")]
    interior_base(p, w, d, zp, H, [frente, [(-2.0, 1.45, 1.1, 1.1, "vent"), (2.0, 1.45, 1.1, 1.1, "vent")],
                                   [(-3.5, 1.5, 1.0, 1.0, "vent")], [(0, 1.45, 1.1, 1.1, "vent")]],
                  t=t, paso=1.9)
    M0 = C.lado(w, d, 0, t)[0]
    C.marco_puerta(p, px, .14, 1.6, 2.45, M0, t)
    hoja = C.hoja_suelta(p, 1.57, 2.42, M0 @ T(px - .785, .04, .15))
    for k in (1, 3):
        C.hastial(p, d, H, alto, C.lado(w, d, k, t)[0], vent=True)
    C.techo(p, w, d, H, alto, vuelo=.45, alero=.55, comba=.28, panza=.14, ancho=.62, expo=.46, faltan=.008)
    for x, z in ((-3.9, 4.25), (3.0, 4.15)):
        lucarna(p, x, 3.75, z, ancho=1.7, alto=1.2, fondo=2.2)
    C.piso_tablas(p, w - .6, d - .6, .14, ancho=.5)
    C.vigas_techo(p, w - .4, d - .4, H - .05, n=5)
    for x in (-2.6, 2.6):
        poste(p, x, 0, .14, H, a=.24)
        for s in (-1, 1):
            C.tabla(p, (x, 0, H - .8), (x + s * .65, 0, H - .1), .1, .12)
        p.col_caja((x, 0, 1.8), (.26, .26, 3.4))
    C.hogar(p, T(-w / 2 + t - .02, -.6, .12) @ R(-PI / 2), ancho=2.6, alto=3.4)
    C.chimenea(p, -w / 2 - .15, -.6, 0, 9.4, lado_=1.15, inclina=.14)
    # barra
    for i in range(14):
        p.caja((2.0 + i * .26, -2.55, .68), (.245, .1, 1.08), bisel=0, mat="madera_viga", uv_dir=(0, 0, 1))
    p.bloque((3.69, -2.5, 1.27), (3.75, .62, .11), bisel=.025, mat="madera_tabla")
    p.col_caja((3.69, -2.5, .68), (3.75, .6, 1.3))
    for z in (1.5, 2.15):
        C.tabla(p, (2.0, -d / 2 + t + .15, z), (5.6, -d / 2 + t + .15, z), .28, .06, mat="madera_tabla")
        for i in range(9):
            p.torno([(.07, 0), (.1, .08), (.035, .2), (.04, .27)], seg=7, mat="bronce" if i % 3 else "madera_tabla",
                    M=T(2.3 + i * .38, -d / 2 + t + .15, z + .03))
    C.cartel_colgante(p, T(px + 1.45, d / 2, 2.95), "jarra", largo=1.2)
    C.escalones(p, px, d / 2 + .05, 1, 2.2, .55, .14)
    C.torcer(p, inclina=(-.1, .05), alto=8.5, ruido=.025)
    C.col_muros(p, w, d, H, .42, px, 1.65, 2.6)
    p.col_convexa([(x, y, z) for x in (-w / 2, w / 2) for y, z in ((-d / 2, H), (d / 2, H), (0, H + alto))])
    for n, pos in (("luz_techo_a", (-3, .8, 2.8)), ("luz_techo_b", (3, .8, 2.8)), ("luz_puerta", (px, d / 2 + .7, 2.6)),
                   ("spot_tabernera", (3.7, -3.4, .14)), ("spot_cliente_a", (-3.6, -.6, .14)),
                   ("spot_cliente_b", (0, 1.6, .14)), ("spot_entrada", (px, d / 2 - 1.3, .14)),
                   ("mueble_mesa_a", (-3.6, 1.8, .14)), ("mueble_mesa_b", (.2, .6, .14)),
                   ("mueble_mesa_c", (4.2, 1.8, .14)), ("mueble_banco_a", (-3.6, 2.7, .14))):
        p.marca(n, pos)
    return p, {}, [hoja]


@pieza
def herreria():
    p = Pieza("herreria", 7)
    w, d, H, alto, t = 8.4, 6.2, 3.0, 2.7, .45
    M2 = C.lado(w, d, 2, t)[0]
    C.zocalo(p, w, 2.7, M2, hilada=.42, doble=True)
    C.tabla(p, (-w / 2, 0, 2.82), (w / 2, 0, 2.82), t + .05, .2, M=M2)
    M1 = C.lado(w, d, 3, t)[0]
    C.zocalo(p, d - .9, 1.15, M1, hilada=.38, doble=True)
    C.muro_entramado(p, d - .9, 1.15, H, M1, abre=[(.4, 1.5, 1.2, .9, "hueco")], t=.28, roto=.2)
    for x in (-w / 2 + .2, -1.1, 1.5, w / 2 - .2):
        for y in ([d / 2 - .2] if abs(x) < 3 else [d / 2 - .2, -.1]):
            p.bloque((x, y, .16), (.42, .42, .32), bisel=.05, astillas=.8)
            poste(p, x, y, .3, H, a=.23)
            for s in (-1, 1):
                if abs(x + s * .7) < w / 2:
                    C.tabla(p, (x, y, H - .75), (x + s * .7, y, H - .08), .11, .13)
    C.torcida(p, (-w / 2, d / 2 - .2, H), (w / 2, d / 2 - .2, H), .24, .24, comba=.06, n=4, eje=(0, 0, 1))
    C.torcida(p, (w / 2 - .2, -d / 2, H), (w / 2 - .2, d / 2, H), .22, .22, comba=.05, eje=(0, 0, 1))
    for x in (-w / 2 + .2, -1.1, 1.5, w / 2 - .2):
        C.tabla(p, (x, -d / 2, H + .05), (x, d / 2, H + .05), .18, .2)
    for k in (1, 3):
        C.hastial(p, d, H + .05, alto, C.lado(w, d, k, .3)[0])
    C.techo(p, w, d, H, alto, vuelo=.4, alero=.65, comba=.3, panza=.1, faltan=.05, canalon=False)
    # fragua de piedra con campana y chimenea
    fx, fy = -2.3, -d / 2 + 1.0
    for k in range(3):
        C.hiladas(p, 2.0, k * .3, (k + 1) * .3, .3, T(fx, fy + .55, 0), hilada=.3)
        for s in (-1, 1):
            C.sillar(p, (0, 0, k * .3 + .15), (1.1, .3, .29), T(fx + s * .86, fy, 0) @ R(-s * PI / 2))
    p.caja((fx, fy, .82), (1.55, 1.0, .12), bisel=0, mat=kit.MORTERO)
    for i in range(34):
        r, a = p.rng.random() ** .5 * .45, p.rng.random() * 6.3
        p.roca((fx + r * math.cos(a), fy + r * .7 * math.sin(a), .92), .08,
               mat="emisivo_fuego" if r < .2 else kit.MORTERO)
    p.prisma([(fx - 1.05, 1.95), (fx + 1.05, 1.95), (fx + .45, 2.9), (fx - .45, 2.9)], fy - .7, fy + .55,
             bisel=.05, mat="piedra_rustica")
    for s in (-1, 1):
        C.tabla(p, (fx + s * .98, fy + .5, .9), (fx + s * .98, fy + .5, 1.98), .09, .09, mat="hierro")
    C.chimenea(p, fx, fy - .2, 2.85, 6.9, lado_=.9, inclina=.12)
    # perchero de herramientas
    C.tabla(p, (-.3, -d / 2 + t + .06, 2.0), (2.9, -d / 2 + t + .06, 2.0), .08, .14)
    for i in range(8):
        x = -.1 + i * .4
        L = p.rng.uniform(.45, .8)
        C.tabla(p, (x, -d / 2 + t + .14, 1.98), (x + p.rng.uniform(-.06, .06), -d / 2 + t + .14, 1.98 - L), .03, .03,
                mat="hierro")
        p.caja((x, -d / 2 + t + .14, 1.95 - L), (.18 if i % 2 else .09, .07, .1), bisel=.012, mat="hierro")
    C.cartel_colgante(p, T(w / 2 - .2, d / 2 - .1, 2.75), "yunque", largo=1.0)
    C.torcer(p, inclina=(.12, -.05), alto=6.0, ruido=.03)
    p.col_caja((0, -d / 2 + t / 2, 1.45), (w, t, 2.9))
    p.col_caja((-w / 2 + t / 2, -.45, 1.0), (t, d - .9, 2.0))
    p.col_caja((fx, fy, .45), (2.0, 1.45, .9))
    for x in (-w / 2 + .2, -1.1, 1.5, w / 2 - .2):
        p.col_caja((x, d / 2 - .2, 1.5), (.26, .26, 3.0))
    p.col_caja((w / 2 - .2, -.1, 1.5), (.26, .26, 3.0))
    for n, pos in (("luz_fragua", (fx, fy + .3, 1.3)), ("luz_techo", (1.2, 0, 2.7)), ("spot_herrero", (-.6, -.6, 0)),
                   ("spot_cliente", (1.0, d / 2 + .6, 0)), ("mueble_yunque", (-.9, -.3, 0)),
                   ("mueble_forja", (fx, fy, 0)), ("mueble_mesa", (2.6, -1.9, 0)), ("mueble_barril", (.3, -2.3, 0))):
        p.marca(n, pos)
    return p, {}


@pieza
def capilla():
    p = Pieza("capilla", 8)
    w, d, H, alto, t = 7.4, 11.4, 4.2, 4.3, .5
    px = 0.0
    for k in range(4):
        M, L = C.lado(w, d, k, t)
        if k % 2:
            L -= 2 * t
        vanos = []
        if k == 0:
            vanos = [(0, 1.7, 2.75, 0)]
        elif k % 2:
            vanos = [(x, .9, 3.2, 1.3) for x in (-3.1, 0, 3.1)]
        else:
            vanos = [(0, 1.5, 3.65, 1.4)]
        C.hiladas(p, L, 0, H, t, M, hilada=.42, largo=(.6, 1.2), hueco=vanos, doble=True, prof=.04)
        for x, a, z1, z0 in vanos:
            flecha = a * .62
            C.arco_vano(p, x, z1 - flecha, a / 2, flecha, M, t)
            if k == 0:
                continue
            y = -.02
            pts = [(x + px_, y, z1 - flecha + pz) for px_, pz in kit.puntos_arco(a / 2, flecha, 8)]
            vs = [(x - a / 2, y, z0), (x + a / 2, y, z0)] + pts[::-1]
            for dy, rev in ((0, False), (-.05, True)):
                v2 = [(q[0], q[1] + dy, q[2]) for q in vs]
                idx = list(range(len(v2)))
                C.poliedro(p, v2, [idx if rev else idx[::-1]], "vidrio_luz", M)
            for yy in (.04, -.11):
                C.tabla(p, (x, yy, z0), (x, yy, z1), .06, .05, mat="hierro", M=M, bisel=0)
                for zz in (z0 + .55, z1 - flecha):
                    C.tabla(p, (x - a / 2, yy, zz), (x + a / 2, yy, zz), .05, .045, mat="hierro", M=M, bisel=0)
            p.bloque((x, t / 2 + .02, z0 - .08), (a + .35, .3, .14), bisel=.03, M=M)
        C.tabla(p, (-L / 2, .02, H + .08), (L / 2, .02, H + .08), t + .06, .18, M=M)
    # contrafuertes
    for sx in (-1, 1):
        for y in (-d / 2 + .5, -1.55, 1.55, d / 2 - .5):
            M = T(sx * (w / 2 - .05), y, 0) @ R(-sx * PI / 2)
            for i, (zz, h, f) in enumerate(((.3, .6, .95), (.9, .6, .8), (1.5, .6, .75), (2.1, .6, .55), (2.7, .6, .5))):
                C.sillar(p, (0, f / 2, zz), (.66 - .03 * i, f, h - .015), M)
            p.prisma([(0, 3.0), (.55, 3.0), (0, 3.6)], -.3, .3, bisel=.035, M=M, eje="x")
            p.col_caja((sx * (w / 2 + .3), y, 1.5), (.6, .65, 3.0))
    # hastiales de piedra escalonados
    for k in (0, 2):
        M = C.lado(w, d, k, t)[0]
        n = 9
        for i in range(n):
            z = H + .18 + alto * i / n
            semi = w / 2 * (1 - (i + .55) / n)
            if semi > .2:
                C.hiladas(p, 2 * semi, z, z + alto / n, t - .06, M, hilada=alto / n, largo=(.55, 1.0), doble=True)
    C.techo(p, d - .1, w, H + .15, alto, M=R(PI / 2), vuelo=.3, alero=.45, comba=.2, panza=.12, ancho=.62, expo=.46,
            canalon=False, faltan=.01)
    # espadaña con campana sobre el frente
    yf, zc = d / 2 - t / 2, H + alto - .35
    for s in (-1, 1):
        for i in range(4):
            C.sillar(p, (s * .62, .3, zc + .17 + i * .34), (.42, .6, .33), T(0, yf - .3, 0), doble=True)
    p.bloque((0, yf, zc + .02), (1.85, .72, .22), bisel=.05)
    p.dovelas(0, zc + 1.36, .4, .42, .24, .6, n=5, y=yf)
    p.prisma([(-.95, zc + 1.92), (.95, zc + 1.92), (0, zc + 3.0)], yf - .34, yf + .34, bisel=.05)
    p.torno([(.33, 0), (.29, .08), (.2, .3), (.13, .46), (.02, .5)], seg=10, mat="bronce", M=T(0, yf, zc + .72))
    C.tabla(p, (-.45, yf, zc + 1.25), (.45, yf, zc + 1.25), .1, .1)
    p.tubo([(0, yf, zc + 2.95), (0, yf, zc + 3.75)], .035, seg=5)
    p.tubo([(.22 * math.cos(i * PI / 6), yf, zc + 3.55 + .22 * math.sin(i * PI / 6)) for i in range(12)], .025,
           seg=4, cerrado=True)
    # rosetón
    zr = H + 1.45
    for s in (1, -1):
        yy = yf + s * (t / 2 + .02)
        p.tubo([(.62 * math.cos(i * PI / 8), yy, zr + .62 * math.sin(i * PI / 8)) for i in range(16)], .11, seg=5,
               mat="piedra_tallada", cerrado=True)
        C.poliedro(p, [(.6 * math.cos(i * PI / 8), yf + s * (t / 2 + .01), zr + .6 * math.sin(i * PI / 8))
                       for i in range(16)], [list(range(16))[::-s]], "vidrio_luz")
        for i in range(8):
            a = i * PI / 4
            C.tabla(p, (0, yy + s * .03, zr), (.6 * math.cos(a), yy + s * .03, zr + .6 * math.sin(a)), .05, .05,
                    mat="hierro", bisel=0)
    hojas = []
    M0 = C.lado(w, d, 0, t)[0]
    hojas.append(C.hoja_suelta(p, 1.62, 1.7, M0 @ T(-.81, .05, .13), punta=.98))
    C.escalones(p, 0, d / 2 - .02, 1, 2.8, .7, .13)
    C.piso_losas(p, w - .8, d - .8, .13)
    # cerchas
    for y in (-3.4, -.6, 2.2):
        C.torcida(p, (-w / 2 + .1, y, H), (w / 2 - .1, y, H), .24, .26, comba=.05, eje=(0, 0, 1))
        C.tabla(p, (0, y, H), (0, y, H + alto - .25), .18, .18)
        for s in (-1, 1):
            C.tabla(p, (s * (w / 2 - .15), y, H + .05), (0, y, H + alto - .15), .18, .2)
            C.tabla(p, (s * (w / 2 - .4), y, H - .9), (s * (w / 2 - 1.3), y, H - .05), .14, .14)
    for i in range(2):
        p.bloque((0, -4.4, .13 + .09 + i * .18), (3.0 - i * .7, 1.7 - i * .45, .18), bisel=.04, mat="losa")
    C.torcer(p, inclina=(.06, .05), alto=11.0, ruido=.02)
    C.col_muros(p, w, d, H, t + .05, 0, 1.7, 2.75)
    p.col_caja((0, -4.4, .31), (3.0, 1.7, .36))
    for n, pos in (("luz_altar", (0, -4.0, 2.0)), ("luz_nave", (0, .5, 3.4)), ("luz_puerta", (0, d / 2 + .6, 2.9)),
                   ("spot_sacerdote", (0, -3.2, .13)), ("spot_fiel", (-1.4, .5, .13)),
                   ("mueble_altar", (0, -4.4, .49)), ("mueble_banco_a", (-1.7, -1.2, .13)),
                   ("mueble_banco_b", (1.7, -1.2, .13)), ("mueble_banco_c", (-1.7, .9, .13)),
                   ("mueble_banco_d", (1.7, .9, .13))):
        p.marca(n, pos)
    return p, dict(ao_dist=.8), hojas


@pieza
def torre_vigia():
    p = Pieza("torre_vigia", 9)
    for k in range(4):
        M, L = C.lado(3.8, 3.8, k, .45)
        C.zocalo(p, L if k % 2 == 0 else L - .8, 2.2, M, hilada=.42)
    esq = [(sx, sy) for sx in (-1, 1) for sy in (-1, 1)]
    for sx, sy in esq:
        C.torcida(p, (sx * 1.65, sy * 1.65, 2.0), (sx * 1.25, sy * 1.25, 6.6), .28, .28, comba=.05, n=3)
        poste(p, sx * 1.55, sy * 1.55, 6.5, 8.55, a=.17, incl=(-sx * .12, -sy * .12))
    for k in range(4):
        M = R(k * PI / 2)
        for z0, z1 in ((2.3, 4.3), (4.45, 6.3)):
            a0, a1 = 1.65 - .4 * (z0 - 2) / 4.6, 1.65 - .4 * (z1 - 2) / 4.6
            C.tabla(p, (-a0, a0, z0), (a1, a1, z1), .1, .14, M=M)
            C.tabla(p, (a0, a0 - .09, z0), (-a1, a1 - .09, z1), .1, .14, M=M)
            C.tabla(p, (-a1 - .12, a1, z1 + .08), (a1 + .12, a1, z1 + .08), .2, .18, M=M)
        C.tabla(p, (-1.9, 1.9, 7.5), (1.9, 1.9, 7.52), .12, .1, M=M)
        for i in range(7):
            x = -1.8 + i * .6
            C.tabla(p, (x, 1.88, 6.55), (x + p.rng.uniform(-.04, .04), 1.9, 7.55), .09, .09, M=M)
        for i in range(11):
            p.caja((-1.73 + i * .345, 1.94, 6.95), (.32, .05, p.rng.uniform(.75, .9)), bisel=0, mat="madera_tabla",
                   M=M, uv_dir=(0, 0, 1))
    for i in range(12):
        C.tabla(p, (-1.95 + i * .355, -1.95, 6.55), (-1.95 + i * .355, 1.95, 6.55), .33, .08, mat="madera_tabla")
    # techo piramidal de tejas
    for k in range(4):
        S = lambda u, v: Vector(((-2.15 + 4.3 * u) * (1 - v * .96), 2.15 * (1 - v * .96),
                                 8.35 + 2.3 * v - .28 * math.sin(PI * v) * .6))
        C.faldon(p, S, 4.3, R(k * PI / 2), ancho=.42, expo=.36)
    p.tubo([(0, 0, 10.5), (0, 0, 11.5)], .04, seg=5)
    p.tela((.42, 0, 11.45), .8, .55, pliegues=2, fondo=.05)
    # escalera de mano
    y0, y1, z1 = 3.6, 1.95, 6.6
    for s in (-.36, .36):
        C.tabla(p, (s, y0, 0), (s, y1 - .05, z1 + .9), .1, .12)
    for i in range(1, 21):
        t = i / 21
        C.tabla(p, (-.4, y0 + (y1 - y0) * t, z1 * t), (.4, y0 + (y1 - y0) * t, z1 * t), .07, .05)
    # brasero
    p.torno([(.12, 6.6), (.09, 7.0), (.34, 7.25), (.36, 7.4)], seg=8, mat="hierro", M=T(-.8, -.8, 0))
    for i in range(9):
        p.roca((-.8 + p.rng.uniform(-.2, .2), -.8 + p.rng.uniform(-.2, .2), 7.42), .09, mat="emisivo_fuego")
    C.torcer(p, inclina=(.18, -.1), alto=10.0, ruido=.03)
    p.col_caja((0, 0, 1.1), (3.8, 3.8, 2.2))
    for sx, sy in esq:
        p.col_caja((sx * 1.45, sy * 1.45, 4.4), (.35, .35, 4.4))
    p.col_caja((0, 0, 6.5), (3.9, 3.9, .2))
    p.col_convexa([(x, y, z) for x in (-.45, .45) for y, z in ((y0 + .1, 0), (y1, z1), (y1, z1 - .3), (y0 - .3, 0))])
    for k in range(1, 4):
        p.col_caja(tuple(R(k * PI / 2) @ Vector((0, 1.9, 7.05))), (.14, 3.9, 1.0) if k % 2 else (3.9, .14, 1.0))
    for x in (-1.2, 1.2):
        p.col_caja((x, 1.9, 7.05), (1.5, .14, 1.0))
    p.marca("luz_brasero", (-.8, -.8, 7.8))
    p.marca("spot_vigia", (.4, .4, 6.6))
    return p, {}


@pieza
def establo():
    p = Pieza("establo", 10)
    w, d, H, alto = 8.0, 5.6, 2.5, 2.5
    for k in (1, 2, 3):
        M, L = C.lado(w, d, k, .24)
        for i in range(int(L / .32)):
            h = p.rng.uniform(1.55, 1.75) if k == 2 else 1.6
            p.caja((-L / 2 + .16 + i * .32, p.rng.uniform(-.02, .02), h / 2), (.29, .07, h), bisel=0,
                   mat="madera_tabla", M=M, uv_dir=(0, 0, 1))
        for z in (.45, 1.35):
            C.tabla(p, (-L / 2, .07, z), (L / 2, .07, z), .1, .15, M=M)
    for x in (-w / 2 + .15, -1.35, 1.35, w / 2 - .15):
        for y in (-d / 2 + .15, d / 2 - .15):
            poste(p, x, y, 0, H, a=.22)
        C.tabla(p, (x, -d / 2, H), (x, d / 2, H), .18, .2)
    for y in (-d / 2 + .15, d / 2 - .15):
        C.torcida(p, (-w / 2 - .1, y, H + .1), (w / 2 + .1, y, H + .1), .22, .22, comba=.07, n=4, eje=(0, 0, 1))
    for k in (1, 3):
        C.hastial(p, d, H + .1, alto, C.lado(w, d, k, .26)[0])
    C.techo(p, w, d, H + .1, alto, tipo="paja", vuelo=.45, alero=.7, comba=.3, panza=-.1)
    for x in (-1.35, 1.35):
        for z in (.55, 1.05):
            C.tabla(p, (x, -d / 2, z), (x, .5, z), .08, .16, mat="madera_tabla")
    # comedero y paja suelta
    for y, z0, z1 in ((-1.75, .45, .8), (-2.2, .45, .9)):
        C.tabla(p, (-3.6, y, (z0 + z1) / 2), (-1.6, y, (z0 + z1) / 2), .06, z1 - z0, mat="madera_tabla")
    p.caja((-2.6, -1.98, .5), (2.0, .45, .08), bisel=0, mat="madera_tabla")
    for i in range(70):
        x, y = p.rng.uniform(1.6, 3.6), p.rng.uniform(-2.5, -.6)
        z = .1 + max(0, 1 - ((x - 2.7) ** 2 + (y + 1.8) ** 2)) * .5
        a = p.rng.random() * 6.3
        C.tabla(p, (x, y, z), (x + .45 * math.cos(a), y + .45 * math.sin(a), z + p.rng.uniform(-.1, .1)), .09, .06,
                mat="paja", bisel=0)
    C.torcer(p, inclina=(-.1, .08), alto=5.0, ruido=.04)
    p.col_caja((0, -d / 2 + .12, .85), (w, .2, 1.7))
    for s in (-1, 1):
        p.col_caja((s * (w / 2 - .12), 0, .85), (.2, d, 1.7))
    for x in (-w / 2 + .15, -1.35, 1.35, w / 2 - .15):
        p.col_caja((x, d / 2 - .15, 1.25), (.25, .25, 2.5))
    for n, pos in (("spot_establo", (0, 0, 0)), ("luz_establo", (0, d / 2 - .4, 2.2)), ("mueble_heno", (2.6, -1.7, 0))):
        p.marca(n, pos)
    return p, {}


def duelas(p, x, y, z0, h, r, n=12, panza=.14, aros=(.1, .3, .7, .9)):
    """Barril: duelas sueltas con panza y zunchos de hierro."""
    radio = lambda t: r * (1 + panza * math.sin(PI * t))
    ts = (0, .28, .72, 1)
    for i in range(n):
        a, b = i * PI * 2 / n + .012, (i + 1) * PI * 2 / n - .012
        alto = h * p.rng.uniform(.98, 1.02)
        vs = [(x + rr * math.cos(q), y + rr * math.sin(q), z0 + alto * t) for t in ts
              for rr in (radio(t), radio(t) - .035) for q in (a, b)]
        caras = [(0, 2, 3, 1), (12, 13, 15, 14)]
        for k in range(3):
            o = k * 4
            caras += [(o, o + 1, o + 5, o + 4), (o + 2, o + 6, o + 7, o + 3), (o, o + 4, o + 6, o + 2),
                      (o + 1, o + 3, o + 7, o + 5)]
        C.poliedro(p, vs, caras, "madera_tabla", uv_dir=(0, 0, 1))
    for t in aros:
        rr = radio(t) + .006
        p.torno([(rr, z0 + h * t - .025), (rr + .008, z0 + h * t), (rr, z0 + h * t + .025)], seg=n, mat="hierro",
                M=T(x, y, 0), tapas=False, jit=.002)


def tonel(p, x=0, y=0, z=0, h=.95, r=.34):
    duelas(p, x, y, z, h, r)
    p.torno([(.01, z + h - .07), (r - .02, z + h - .07)], seg=12, mat="madera_viga", M=T(x, y, 0), tapas=False)
    p.torno([(r - .02, z + .06), (.01, z + .06)], seg=12, mat="madera_viga", M=T(x, y, 0), tapas=False)


def cajon(p, x, y, z, s=.7, giro=0.0):
    M = T(x, y, z) @ R(giro)
    h = s / 2
    for k in range(4):
        m = M @ R(k * PI / 2)
        for i in range(3):
            p.caja((-h + s / 3 * (i + .5), h - .04, h), (s / 3 - .012, .04, s - .06), bisel=.006, mat="madera_tabla",
                   M=m, uv_dir=(0, 0, 1))
        C.tabla(p, (-h + .04, h, .05), (h - .04, h, .05), .05, .1, M=m)
        C.tabla(p, (-h + .04, h, s - .05), (h - .04, h, s - .05), .05, .1, M=m)
        C.tabla(p, (-h + .07, h - .006, .1), (h - .07, h - .006, s - .1), .035, .08, M=m)
        C.tabla(p, (-h + .03, h - .01, 0), (-h + .03, h - .01, s), .08, .08, M=m)
    for i in range(3):
        p.caja((-h + s / 3 * (i + .5), 0, s - .03), (s / 3 - .012, s - .04, .04), bisel=.006, mat="madera_tabla",
               M=M)


def saco(p, x, y, z=0, r=.24, h=.62, giro=0.0, inclina=0.0):
    M = T(x, y, z) @ R(giro) @ R(inclina, "Y")
    p.torno([(.02, 0), (r, .04), (r * 1.14, h * .28), (r * .95, h * .6), (r * .5, h * .78), (r * .22, h * .84),
             (r * .34, h * .93), (r * .26, h), (.01, h * .93)], seg=11, mat="tela", M=M, jit=.02)
    p.torno([(r * .25, h * .82), (r * .28, h * .85), (r * .25, h * .88)], seg=10, mat="paja", M=M, tapas=False)


def rueda_(p, M, r=.5, rayos=10):
    """Rueda en el plano XZ local, eje Y."""
    n = 18
    for i in range(n):
        a, b = i * PI * 2 / n, (i + 1) * PI * 2 / n
        poli = [(rr * math.cos(t), rr * math.sin(t)) for rr, t in ((r, a), (r, b), (r - .085, b), (r - .085, a))]
        p.prisma(poli, -.045, .045, bisel=.008, mat="madera_viga", M=M)
        C.tabla(p, ((r + .01) * math.cos(a), 0, (r + .01) * math.sin(a)),
                ((r + .01) * math.cos(b), 0, (r + .01) * math.sin(b)), .1, .022, mat="hierro", M=M, bisel=0)
    for i in range(rayos):
        a = i * PI * 2 / rayos
        C.tabla(p, (.07 * math.cos(a), 0, .07 * math.sin(a)),
                ((r - .06) * math.cos(a), 0, (r - .06) * math.sin(a)), .045, .055, M=M)
    p.torno([(.05, -.12), (.11, -.08), (.11, .08), (.05, .12)], seg=8, mat="madera_tabla", M=M @ R(PI / 2, "X"))


@pieza
def pozo():
    p = Pieza("pozo", 21)
    for k in range(4):  # brocal de sillares
        n = 11
        for i in range(n):
            a = (i + .5 * (k % 2)) * PI * 2 / n
            r = 1.05 if k < 3 else 1.1
            C.sillar(p, (0, r - .15, k * .24 + .12 + (.02 if k == 3 else 0)),
                     (PI * 2 * r / n - .02, .34 if k < 3 else .46, .22 if k < 3 else .18), R(a), bisel=.035,
                     doble=True)
    p.torno([(.01, .12), (.8, .12)], seg=16, mat="obsidiana", tapas=False)
    for i in range(22):
        a = p.rng.random() * 6.3
        p.roca((1.28 * math.cos(a), 1.28 * math.sin(a), .04), p.rng.uniform(.05, .12), escala=(1.3, 1, .5))
    for s in (-1, 1):
        C.torcida(p, (s * 1.05, 0, .5), (s * .98, 0, 2.55), .18, .18, comba=.04)
        C.tabla(p, (s * 1.05, 0, 1.5), (s * .45, 0, 2.3), .09, .1)
    C.tabla(p, (-1.3, 0, 1.75), (1.22, 0, 1.75), .13, .13)
    p.torno([(.13, -.45), (.14, -.4), (.14, .4), (.13, .45)], seg=9, mat="madera_tabla",
            M=T(0, 0, 1.75) @ R(PI / 2, "Y"))
    for i in range(8):
        x = -.35 + i * .1
        p.tubo([(x, .155 * math.cos(j * PI / 4), 1.75 + .155 * math.sin(j * PI / 4)) for j in range(8)], .016, seg=3,
               mat="paja", cerrado=True)
    p.tubo([(1.22, 0, 1.75), (1.36, 0, 1.75), (1.36, 0, 1.45), (1.55, 0, 1.45)], .022, seg=5)
    p.tubo([(.25, .16, 1.75), (.27, .17, 1.2)], .016, seg=4, mat="paja")
    duelas(p, .27, .17, .92, .28, .14, n=9, panza=.08, aros=(.15, .85))
    C.techo(p, 2.4, 1.3, 2.55, .85, vuelo=.2, alero=.3, comba=.05, panza=.04, canalon=False, ancho=.3, expo=.26)
    for k in (1, 3):
        C.tabla(p, (-.8, 0, 2.62), (.8, 0, 2.62), .1, .12, M=T((1 if k == 1 else -1) * 1.0, 0, 0) @ R(PI / 2))
    C.torcer(p, inclina=(.07, .03), alto=3.6, ruido=.025)
    p.col_convexa([(1.22 * math.cos(i * PI / 4), 1.22 * math.sin(i * PI / 4), z) for i in range(8) for z in (0, .95)])
    for s in (-1, 1):
        p.col_caja((s * 1.02, 0, 1.75), (.2, .2, 1.6))
    p.marca("spot_pozo", (0, 1.8, 0))
    return p, {}


def tramo_cerca(p, x0, x1):
    for z in (.45, .85):
        C.torcida(p, (x0, 0, z + p.rng.uniform(-.06, .06)), (x1, 0, z + p.rng.uniform(-.06, .06)), .06, .11,
                  comba=.05, n=3, eje=(0, 0, 1))
    n = int((x1 - x0) / .22)
    for i in range(n):
        x = x0 + (i + .5) * (x1 - x0) / n
        h, inc = p.rng.uniform(.85, 1.12), p.rng.uniform(-.05, .05)
        p.prisma([(x - .06, .02), (x + .06, .02), (x + .06 + inc, h), (x + inc, h + .11), (x - .06 + inc, h)],
                 .035, .075, bisel=.008, mat="madera_tabla", uv_dir=(0, 0, 1))


@pieza
def cerca():
    p = Pieza("cerca", 22)
    for x in (-1.5, 0, 1.5):
        C.torcida(p, (x, 0, 0), (x + p.rng.uniform(-.08, .08), 0, 1.2), .15, .15, comba=.02, n=2)
    tramo_cerca(p, -1.5, 1.5)
    p.col_caja((0, 0, .6), (3.0, .18, 1.2))
    return p, {}


@pieza
def cerca_puerta():
    p = Pieza("cerca_puerta", 23)
    for x in (-.78, .78):
        C.torcida(p, (x, 0, 0), (x, 0, 1.45), .2, .2, comba=.02, n=2)
        p.roca((x, 0, 1.52), .12, sub=1)
    hoja = Pieza("puerta", 24)
    for z in (.3, .95):
        C.tabla(hoja, (0, 0, z), (1.34, 0, z), .06, .12)
    C.tabla(hoja, (0, -.02, .3), (1.34, -.02, .95), .05, .1)
    for i in range(6):
        x = .11 + i * .225
        h = 1.0 + .2 * math.sin(PI * i / 5)
        hoja.prisma([(x - .07, .08), (x + .07, .08), (x + .07, h), (x, h + .1), (x - .07, h)], .03, .07,
                    bisel=.008, mat="madera_tabla", uv_dir=(0, 0, 1))
    for z in (.3, .95):
        C.tabla(hoja, (0, .08, z), (.5, .08, z), .02, .06, mat="hierro")
    hoja.col_caja((.67, 0, .65), (1.34, .1, 1.1))
    for x in (-.78, .78):
        p.col_caja((x, 0, .7), (.2, .2, 1.4))
    return p, {}, [(hoja, T(-.67, 0, 0))]


@pieza
def carro():
    p = Pieza("carro", 25)
    z = .72
    for i in range(6):
        C.tabla(p, (-1.05, -.55 + i * .22, z), (1.05, -.55 + i * .22 + p.rng.uniform(-.01, .01), z), .2, .06,
                mat="madera_tabla")
    for y in (-.68, .68):
        for k, dz in enumerate((.18, .42)):
            C.tabla(p, (-1.1, y, z + dz), (1.1, y, z + dz + p.rng.uniform(-.04, .04)), .06, .19, mat="madera_tabla")
        for x in (-1.0, 0, 1.0):
            C.tabla(p, (x, y, z - .05), (x, y * 1.05, z + .62), .09, .09)
        C.torcida(p, (.9, y * .75, z - .08), (2.4, y * .55, .42), .09, .11, comba=.05, eje=(0, 0, 1))
        rueda_(p, T(-.15, y * 1.2, .56), r=.56)
    for x in (-1.08, 1.08):
        C.tabla(p, (x, -.68, z + .22), (x, .68, z + .22), .06, .28, mat="madera_tabla")
    C.tabla(p, (-.15, -.9, .56), (-.15, .9, .56), .11, .11)
    C.tabla(p, (2.3, -.42, .45), (2.3, .42, .45), .08, .08)
    C.tabla(p, (1.0, 0, z - .1), (1.05, 0, 0), .09, .09)
    saco(p, -.6, .2, z + .03, giro=.4)
    saco(p, -.55, -.3, z + .03, r=.2, h=.55, inclina=.3)
    tonel(p, .35, .1, z + .03, h=.6, r=.24)
    p.col_caja((0, 0, .8), (2.3, 1.75, 1.0))
    p.col_caja((1.75, 0, .6), (1.3, 1.0, .3))
    return p, {}


@pieza
def barril():
    p = Pieza("barril", 26)
    tonel(p)
    p.col_caja((0, 0, .48), (.7, .7, .96))
    return p, {}


@pieza
def caja():
    p = Pieza("caja", 27)
    cajon(p, 0, 0, 0, .75)
    p.col_caja((0, 0, .375), (.77, .77, .75))
    return p, {}


@pieza
def cartel():
    p = Pieza("cartel", 28)
    C.torcida(p, (0, 0, 0), (.06, 0, 2.4), .15, .15, comba=.03)
    for i in range(6):
        a = i * 1.05
        p.roca((.17 * math.cos(a), .17 * math.sin(a), .06), .12, escala=(1.2, 1, .7))
    for z, giro, s in ((2.15, .15, 1), (1.82, 2.6, 1), (1.5, -1.3, 1)):
        m = T(.05, 0, z) @ R(giro) @ R(p.rng.uniform(-.06, .06), "Y")
        p.prisma([(-.1, -.12), (.72, -.13), (.92, 0), (.72, .14), (-.1, .12)], .06, .11, bisel=.012,
                 mat="madera_tabla", M=m, uv_dir=(1, 0, 0))
        for i in range(7):  # letras gastadas
            x = .08 + i * .09
            C.tabla(p, (x, .114, -.05), (x + p.rng.uniform(-.04, .04), .114, p.rng.uniform(.02, .07)), .006, .022,
                    mat="ladrillo_oscuro", M=m, bisel=0)
    p.torno([(.1, 2.38), (.12, 2.44), (.02, 2.6)], seg=4, mat="madera_tabla", M=T(.06, 0, 0))
    p.col_caja((0, 0, 1.2), (.18, .18, 2.4))
    return p, {}


@pieza
def yunque():
    p = Pieza("yunque", 29)
    p.torno([(.33, 0), (.3, .12), (.26, .48), (.28, .52)], seg=10, mat="corteza", jit=.015)
    p.torno([(.01, .522), (.27, .521)], seg=10, mat="madera_tabla", tapas=False)
    p.torno([(.29, .12), (.3, .14), (.29, .17)], seg=10, mat="hierro", tapas=False)
    p.prisma([(-.2, .52), (.2, .52), (.17, .57), (.09, .61), (.08, .7), (.17, .76), (.18, .86), (-.26, .86),
              (-.26, .78), (-.1, .7), (-.09, .61), (-.17, .57)], -.11, .11, bisel=.016, mat="hierro")
    p.torno([(.1, 0), (.075, .14), (.01, .36)], seg=8, mat="hierro", M=T(.17, 0, .8) @ R(PI / 2, "Y"))
    C.tabla(p, (-.22, -.05, .89), (.14, .07, .89), .045, .035, mat="madera_viga")
    p.caja((.16, .08, .91), (.09, .16, .08), bisel=.012, mat="hierro")
    p.col_caja((0, 0, .44), (.66, .5, .88))
    return p, {}


@pieza
def forja():
    p = Pieza("forja", 30)
    for k in range(3):
        C.hiladas(p, 1.5, k * .27, (k + 1) * .27, .28, T(0, .42, 0), hilada=.27, largo=(.3, .55), doble=True)
        C.hiladas(p, 1.5, k * .27, (k + 1) * .27, .28, T(0, -.42, 0), hilada=.27, largo=(.3, .55))
        for s in (-1, 1):
            C.sillar(p, (0, 0, k * .27 + .13), (.56, .28, .26), T(s * .61, 0, 0) @ R(-s * PI / 2))
    p.caja((0, 0, .74), (1.1, .7, .1), bisel=0, mat=kit.MORTERO)
    for s in (-1, 1):
        p.caja((0, s * .42, .85), (1.62, .2, .09), bisel=.02, mat="losa")
    for i in range(40):
        r, a = p.rng.random() ** .6, p.rng.random() * 6.3
        p.roca((.5 * r * math.cos(a), .3 * r * math.sin(a), .8 + .07 * (1 - r)), .06,
               mat="emisivo_fuego" if r < .5 and i % 2 else kit.MORTERO)
    m = T(-1.05, 0, .55)  # fuelle
    p.prisma([(-.35, -.06), (.3, -.3), (.3, .3), (-.35, .06)], -.03, .03, eje="z", mat="madera_tabla", M=m @ T(0, 0, .2))
    p.prisma([(-.35, -.06), (.3, -.3), (.3, .3), (-.35, .06)], -.03, .03, eje="z", mat="madera_tabla", M=m)
    p.prisma([(-.3, -.05), (.27, -.26), (.27, .26), (-.3, .05)], .02, .18, eje="z", mat="cuero", M=m)
    p.torno([(.05, 0), (.025, .4)], seg=6, mat="hierro", M=m @ T(.28, 0, .1) @ R(PI / 2, "Y"))
    C.tabla(p, (-1.2, 0, 0), (-1.2, 0, .55), .1, .1)
    p.col_caja((0, 0, .45), (1.65, 1.15, .9))
    p.marca("luz_fragua", (0, 0, 1.2))
    return p, {}


def patas(p, w, d, h, a=.09, travesano=True):
    for sx in (-1, 1):
        for sy in (-1, 1):
            C.torcida(p, (sx * (w / 2 - a), sy * (d / 2 - a), 0), (sx * (w / 2 - a * 1.2), sy * (d / 2 - a * 1.2), h),
                      a, a, comba=.012, n=2)
    if travesano:
        for sx in (-1, 1):
            C.tabla(p, (sx * (w / 2 - a), -d / 2 + a, h * .25), (sx * (w / 2 - a), d / 2 - a, h * .25), a * .6, a * .7)
        C.tabla(p, (-w / 2 + a, 0, h * .25), (w / 2 - a, 0, h * .25), a * .6, a * .8)


def tablero(p, w, d, z, n=4, g=.07, mat="madera_tabla"):
    for i in range(n):
        y = -d / 2 + d / n * (i + .5)
        C.tabla(p, (-w / 2 + p.rng.uniform(-.03, .03), y, z - g / 2), (w / 2 + p.rng.uniform(-.03, .03), y, z - g / 2),
                d / n - .008, g, mat=mat)


def botella(p, x, y, z, k=0):
    if k % 3 == 0:
        p.torno([(.05, 0), (.075, .05), (.05, .12), (.02, .14), (.022, .2), (.03, .21)], seg=8, mat="cristal",
                M=T(x, y, z))
    elif k % 3 == 1:
        p.torno([(.045, 0), (.05, .14), (.018, .18), (.022, .23)], seg=8, mat="cuero", M=T(x, y, z))
    else:
        p.torno([(.04, 0), (.085, .07), (.075, .12), (.04, .13), (.05, .16)], seg=8, mat="bronce", M=T(x, y, z))


@pieza
def mesa():
    p = Pieza("mesa", 31)
    tablero(p, 1.8, .95, .82)
    patas(p, 1.7, .88, .76)
    for x, y, k in ((-.5, .1, 2), (.45, -.2, 0), (.62, .15, 1)):
        botella(p, x, y, .82, k)
    p.torno([(.1, .822), (.15, .845), (.14, .85), (.09, .835)], seg=10, mat="madera_viga", M=T(0, .05, 0))
    p.col_caja((0, 0, .41), (1.8, .95, .82))
    return p, {}


@pieza
def silla():
    p = Pieza("silla", 32)
    patas(p, .52, .52, .45, a=.065)
    tablero(p, .52, .52, .5, n=3, g=.06)
    for s in (-1, 1):
        C.torcida(p, (s * .21, -.21, .45), (s * .22, -.3, 1.15), .065, .065, comba=.02, eje=(0, 1, 0))
    for z, a in ((.78, .08), (1.04, .14)):
        C.tabla(p, (-.25, -.27 - .03 * (z > 1), z), (.25, -.27 - .03 * (z > 1), z), .04, a, mat="madera_tabla")
    p.col_caja((0, 0, .25), (.52, .52, .5))
    p.col_caja((0, -.26, .85), (.52, .08, .7))
    return p, {}


@pieza
def cama():
    p = Pieza("cama", 33)
    for y, h in ((-1.02, 1.15), (1.02, .75)):
        for x in (-.62, .62):
            C.torcida(p, (x, y, 0), (x, y, h), .13, .13, comba=.015, n=2)
            p.torno([(.05, h), (.09, h + .06), (.01, h + .16)], seg=6, mat="madera_viga", M=T(x, y, 0))
        for i in range(5):
            C.tabla(p, (-.55, y, .38 + i * (h - .5) / 5), (.55, y, .38 + i * (h - .5) / 5), .06, (h - .5) / 5 - .015,
                    mat="madera_tabla")
    for x in (-.62, .62):
        C.tabla(p, (x, -1.0, .36), (x, 1.0, .36), .09, .18)
    p.caja((0, 0, .47), (1.12, 1.96, .14), bisel=.06, mat="paja")
    p.torno([(.01, -.45), (.14, -.4), (.16, 0), (.14, .4), (.01, .45)], seg=10, mat="tela",
            M=T(0, -.72, .6) @ R(PI / 2, "Y"), jit=.012)
    nx, ny = 16, 18  # manta con caída y arrugas
    vs = []
    for j in range(ny + 1):
        y = -.4 + 1.38 * j / ny
        for i in range(nx + 1):
            x = -.72 + 1.44 * i / nx
            caida = max(0, abs(x) - .56)
            vs.append((max(-.66, min(.66, x)) + .015 * math.sin(y * 9), y,
                       .575 - caida * 1.7 + .022 * math.sin(x * 11 + y * 6) * math.sin(y * 9)))
    caras = [(j * (nx + 1) + i, j * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i + 1, (j + 1) * (nx + 1) + i)
             for j in range(ny) for i in range(nx)]
    C.poliedro(p, vs, caras, "tela")
    p.col_caja((0, 0, .32), (1.38, 2.18, .62))
    p.marca("spot_dormir", (0, 0, .62))
    return p, {}


def libros(p, x0, x1, y, z, alto=.3):
    x = x0
    while x < x1 - .05:
        w = p.rng.uniform(.035, .075)
        h = p.rng.uniform(.65, 1.0) * alto
        inc = .25 if p.rng.random() < .08 else 0
        p.caja((0, 0, h / 2), (w - .006, .2, h), bisel=.008, mat=p.rng.choice(("cuero", "tela", "madera_viga", "hueso")),
               M=T(x + w / 2 + inc * .1, y, z) @ R(inc, "Y"))
        x += w + inc * .25 + (p.rng.random() < .1) * .1


@pieza
def estanteria():
    p = Pieza("estanteria", 34)
    for x in (-.75, .75):
        C.torcida(p, (x, 0, 0), (x, 0, 2.1), .42, .08, comba=.02, n=2)
    C.tabla(p, (-.86, 0, 2.12), (.86, 0, 2.14), .48, .08)
    for k, z in enumerate((.12, .62, 1.12, 1.62)):
        C.torcida(p, (-.75, 0, z), (.75, 0, z), .4, .055, comba=.02, n=2, eje=(0, 0, 1), mat="madera_tabla")
        if k % 2:
            libros(p, -.68, .2, 0, z + .03)
            for i in range(3):
                botella(p, .34 + i * .14, .02, z + .025, i + k)
        else:
            libros(p, -.05, .68, 0, z + .03, .34)
            botella(p, -.5, 0, z + .025, 2)
            saco(p, -.28, 0, z + .025, r=.09, h=.22)
    p.caja((0, -.2, 1.1), (1.5, .03, 2.0), bisel=0, mat="madera_viga", uv_dir=(0, 0, 1))
    p.col_caja((0, 0, 1.08), (1.6, .45, 2.16))
    return p, {}


@pieza
def baul():
    p = Pieza("baul", 35)
    p.caja((0, 0, .06), (1.05, .62, .08), bisel=.012, mat="madera_viga")
    for i in range(4):
        x = -.39 + i * .26
        for y in (-.28, .28):
            p.caja((x, y, .31), (.25, .05, .44), bisel=.01, mat="madera_tabla", uv_dir=(0, 0, 1))
    for x in (-.5, .5):
        p.caja((x, 0, .31), (.05, .58, .44), bisel=.01, mat="madera_tabla")
    arco = [(.31 * math.cos(PI * i / 8), .52 + .2 * math.sin(PI * i / 8)) for i in range(9)]
    p.prisma(arco, -.51, .51, bisel=.02, eje="x", mat="madera_tabla")
    for x in (-.4, 0, .4):
        p.tubo([(x, .318 * math.cos(PI * i / 8), .52 + .21 * math.sin(PI * i / 8)) for i in range(9)], .022, seg=4)
        for y in (-.31, .31):
            p.caja((x, y, .31), (.06, .018, .46), bisel=.005, mat="hierro")
    p.caja((0, .32, .5), (.14, .03, .16), bisel=.012, mat="bronce")
    p.col_caja((0, 0, .36), (1.08, .66, .72))
    return p, {}


@pieza
def mesa_alquimia():
    p = Pieza("mesa_alquimia", 36)
    tablero(p, 1.7, .85, .9, n=3, g=.09)
    patas(p, 1.62, .8, .82, a=.11)
    libros(p, -.6, .2, -.1, .25, .24)
    for i, (x, y) in enumerate(((-.68, .2), (-.52, .25), (-.6, -.12), (.62, .22), (.7, -.1), (.46, .28))):
        botella(p, x, y, .9, i)
    p.torno([(.1, 0), (.19, .1), (.18, .2), (.12, .24), (.14, .26)], seg=12, mat="bronce", M=T(-.12, 0, 1.04))
    for i in range(3):
        a = i * 2.1
        p.tubo([(-.12 + .2 * math.cos(a), .2 * math.sin(a), .9), (-.12 + .12 * math.cos(a), .12 * math.sin(a), 1.08)],
               .014, seg=4)
    llama(p, -.12, 0, .9, .1)
    p.tubo([(-.12, 0, 1.3), (-.05, 0, 1.45), (.15, 0, 1.42), (.3, 0, 1.2), (.33, 0, 1.08)], .025, seg=6, mat="bronce")
    p.torno([(.06, .9), (.11, .98), (.08, 1.06), (.035, 1.1), (.04, 1.14)], seg=9, mat="cristal_arcano",
            M=T(.33, 0, 0))
    p.torno([(.09, 0), (.12, .1), (.13, .11)], seg=9, mat="piedra_tallada", M=T(.2, .24, .9))
    C.tabla(p, (.18, .22, .96), (.3, .34, 1.14), .035, .035, mat="hueso")
    for x in (-.8, .8):
        C.tabla(p, (x, -.36, .9), (x, -.38, 1.85), .08, .08)
    C.tabla(p, (-.85, -.37, 1.8), (.85, -.37, 1.82), .08, .08)
    for i in range(7):
        x = -.65 + i * .21
        p.tubo([(x, -.37, 1.78), (x, -.37, 1.66)], .006, seg=3, mat="paja")
        p.torno([(.005, 1.66), (.05, 1.56), (.035, 1.45), (.002, 1.4)], seg=6, mat="musgo", M=T(x, -.37, 0), jit=.012)
    p.col_caja((0, 0, .46), (1.72, .88, .92))
    p.marca("luz_alquimia", (.3, 0, 1.3))
    return p, {}


def llama(p, x, y, z, h):
    p.torno([(.001, z), (h * .35, z + h * .25), (h * .15, z + h * .65), (.001, z + h)], seg=6, mat="emisivo_fuego",
            M=T(x, y, 0))


def aro_runas(p, x, y, z, r, n=14):
    p.tubo([(x + r * math.cos(i * PI * 2 / 28), y + r * math.sin(i * PI * 2 / 28), z) for i in range(28)], .012,
           seg=3, mat="cristal_arcano", cerrado=True)
    for i in range(n):
        a = i * PI * 2 / n
        for linea in K.runas(1, -.04, .04, .1, p.rng):
            for u, v in zip(linea, linea[1:]):
                C.tabla(p, (u[0], u[1], 0), (v[0], v[1], 0), .012, .006, mat="cristal_arcano", bisel=0, jit=0,
                        M=T(x + (r - .1) * math.cos(a), y + (r - .1) * math.sin(a), z) @ R(a - PI / 2))


@pieza
def mesa_encantamiento():
    p = Pieza("mesa_encantamiento", 37)
    p.torno([(.62, 0), (.6, .1), (.42, .16), (.3, .3), (.26, .62), (.34, .72), (.6, .8), (.66, .86), (.66, .94),
             (.6, .96)], seg=8, M=R(PI / 8))
    for k in range(4):
        m = R(k * PI / 2 + PI / 4)
        p.prisma([(.24, .12), (.6, .12), (.48, .26), (.36, .66), (.28, .72)], -.07, .07, bisel=.02, eje="y", M=m)
    aro_runas(p, 0, 0, .966, .55)
    p.torno([(.14, .96), (.17, 1.0), (.1, 1.02)], seg=8, mat="obsidiana")
    for i, (a, rr, h) in enumerate(((0, .0, .34), (1.3, .08, .2), (3.4, .09, .16), (4.9, .07, .22))):
        p.torno([(.001, 0), (.055 if i else .09, h * .4), (.001, h)], seg=5, mat="cristal_arcano",
                M=T(rr * math.cos(a), rr * math.sin(a), 1.12 if not i else 1.01) @ R(rr * 2, "Y"))
    for s in (-1, 1):
        K.vela(p, s * .42, .2, .96, .18, .035)
    p.col_caja((0, 0, .5), (1.24, 1.24, 1.0))
    p.marca("luz_runas", (0, 0, 1.45))
    return p, {}


@pieza
def banco_hechizos():
    p = Pieza("banco_hechizos", 38)
    tablero(p, 1.5, .7, .86, n=3, g=.09)
    patas(p, 1.42, .66, .78, a=.1)
    for x in (-.72, .72):
        C.torcida(p, (x, -.3, .86), (x * .9, -.34, 1.9), .09, .09, comba=.03)
    p.tubo([(.66 * math.cos(PI * i / 12), -.34, 1.86 + .34 * math.sin(PI * i / 12)) for i in range(13)], .05, seg=6,
           mat="madera_viga")
    p.torno([(.001, 2.18), (.07, 2.28), (.001, 2.45)], seg=5, mat="cristal_arcano", M=T(0, -.34, 0))
    m = T(0, .05, .9) @ R(.3, "X")  # grimorio abierto en atril
    p.caja((0, 0, 0), (.66, .46, .04), bisel=.008, mat="cuero", M=m)
    for s in (-1, 1):
        p.prisma([(s * .01, .02), (s * .3, .02), (s * .3, .045), (s * .16, .075), (s * .01, .045)][::s], -.2, .2,
                 bisel=.006, mat="hueso", M=m)
        for i in range(7):
            C.tabla(p, (s * .06, .14 - i * .045, .079), (s * .25, .14 - i * .045, .062), .008, .004,
                    mat="ladrillo_oscuro", M=m, bisel=0, jit=0)
    for i in range(5):
        p.torno([(.035, 0), (.035, .34), (.045, .36)], seg=7, mat="hueso" if i % 2 else "tela",
                M=T(-.55 + i * .02, -.22 + i * .09, .9) @ R(PI / 2, "Y") @ R(.1 * i, "X"))
    botella(p, .55, -.15, .86, 0)
    K.vela(p, .58, .15, .86, .22, .035)
    libros(p, -.5, .4, -.08, .24, .26)
    p.col_caja((0, -.02, .46), (1.52, .74, .92))
    p.marca("luz_grimorio", (0, .1, 1.3))
    return p, {}


@pieza
def tablon_misiones():
    p = Pieza("tablon_misiones", 39)
    for x in (-.95, .95):
        C.torcida(p, (x, 0, 0), (x, 0, 2.35), .17, .17, comba=.03)
        p.roca((x, 0, .08), .2, escala=(1.2, 1, .6))
    for i in range(6):
        C.tabla(p, (-.95, 0, .9 + i * .2), (.95, 0, .9 + i * .2 + p.rng.uniform(-.02, .02)), .07, .185,
                mat="madera_tabla")
    C.techo(p, 2.0, .4, 2.25, .3, vuelo=.18, alero=.18, comba=.05, panza=0, canalon=False, ancho=.24, expo=.18)
    for x, z, w, h in ((-.6, 1.55, .36, .46), (-.12, 1.7, .3, .36), (.35, 1.45, .42, .5), (-.3, 1.12, .34, .3),
                       (.7, 1.82, .26, .3)):
        g = p.rng.uniform(-.1, .1)
        m = T(x, .045 + p.rng.random() * .008, z) @ R(g, "Y")
        p.prisma([(-w / 2, -h / 2), (w / 2, -h / 2 + .03), (w / 2 - .02, h / 2), (-w / 2, h / 2 - .02)], 0, .008,
                 bisel=0, mat="hueso", M=m, jit=.012)
        for i in range(int(h / .08) - 1):
            C.tabla(p, (-w * .36, .011, h * .28 - i * .065), (w * p.rng.uniform(.05, .38), .011, h * .28 - i * .065),
                    .004, .012, mat="ladrillo_oscuro", M=m, bisel=0, jit=0)
        p.roca((x, .06, z + h * .42), .022, mat="hierro")
    p.col_caja((0, 0, 1.3), (2.1, .25, 2.6))
    p.marca("spot_lector", (0, 1.0, 0))
    return p, {}


def troncos(p, filas, largo, r=.09, giro=0.0, centro=(0, 0, 0)):
    M = T(*centro) @ R(giro)
    for f, n in enumerate(filas):
        for c in range(n):
            x = (c - (n - 1) / 2) * r * 2.02 + p.rng.uniform(-.01, .01)
            z = r + f * r * 1.72
            rr, dy = r * p.rng.uniform(.85, 1.05), p.rng.uniform(-.05, .05)
            m = M @ T(x, dy - largo / 2, z) @ R(-PI / 2, "X")
            p.torno([(rr, 0), (rr * 1.02, largo)], seg=7, mat="corteza", M=m, tapas=False, jit=.008)
            for zz, esp in ((0, True), (largo, False)):
                p.torno([(.001, zz), (rr * .99, zz)] if esp else [(rr, zz), (.001, zz)], seg=7, mat="madera_tabla",
                        M=m, tapas=False, jit=.004)


@pieza
def lena():
    p = Pieza("lena", 40)
    troncos(p, (7, 6, 5, 3), .7)
    for x in (-.72, .72):
        C.torcida(p, (x, 0, 0), (x * 1.04, 0, .8), .09, .09, comba=.02, n=2)
    p.col_caja((0, 0, .34), (1.45, .72, .68))
    return p, {}


@pieza
def tienda():
    p = Pieza("tienda", 41)
    L, w, h = 2.6, 1.35, 1.75
    for y in (-L / 2, L / 2):
        for s in (-1, 1):
            C.tabla(p, (s * w * 1.05, y, 0), (-s * .14, y, h + .24), .08, .08)
    C.torcida(p, (0, -L / 2 - .2, h), (0, L / 2 + .2, h), .09, .09, comba=.04, eje=(0, 0, 1))
    nu, nv = 10, 6
    for s in (-1, 1):
        vs = []
        for k in range(nv + 1):
            t = k / nv
            for i in range(nu + 1):
                u = i / nu
                comba = math.sin(PI * u) * math.sin(PI * t) * .14 + math.sin(u * 17) * .015 * (1 - t)
                vs.append((s * ((w * .98) * (1 - t) - comba * .7), -L / 2 + L * u,
                           .06 + (h - .03) * t - comba * .6))
        caras = [(k * (nu + 1) + i, k * (nu + 1) + i + 1, (k + 1) * (nu + 1) + i + 1, (k + 1) * (nu + 1) + i)
                 for k in range(nv) for i in range(nu)]
        C.poliedro(p, vs, caras, "tela")
        C.poliedro(p, [(v[0] - s * .012, v[1], v[2] - .008) for v in vs], [c[::-1] for c in caras], "tela", ao=.5)
        for y in (-L / 2, 0, L / 2):
            p.tubo([(s * w * .98, y, .08), (s * (w + .5), y * 1.15, .03)], .008, seg=3, mat="paja")
            C.tabla(p, (s * (w + .48), y * 1.15, 0), (s * (w + .56), y * 1.15, .18), .04, .04)
    for y, sg in ((-L / 2 + .03, 1), (L / 2 - .04, -1)):
        vs = [(-w * .96, y, .06), (w * .96, y, .06), (0, y, h - .02)]
        if sg > 0:
            C.poliedro(p, vs, [(0, 1, 2)], "tela")
            C.poliedro(p, vs, [(2, 1, 0)], "tela", ao=.4)
        else:  # solapas abiertas al frente
            for s in (-1, 1):
                v2 = [(s * w * .96, y, .06), (s * w * .55, y + .25, .08), (0, y, h - .02)]
                C.poliedro(p, v2, [(0, 1, 2)], "tela")
                C.poliedro(p, v2, [(2, 1, 0)], "tela")
    p.caja((0, 0, .04), (1.5, 2.2, .05), bisel=.02, mat="cuero")
    p.torno([(.01, -.5), (.13, -.45), (.13, .45), (.01, .5)], seg=9, mat="tela", M=T(.4, -.3, .2) @ R(PI / 2, "X"))
    for s in (-1, 1):
        p.col_convexa([(s * w, y, 0) for y in (-L / 2, L / 2)] + [(s * .9 * w, y, 0) for y in (-L / 2, L / 2)] +
                      [(0, y, h) for y in (-L / 2, L / 2)])
    p.marca("spot_dormir", (0, -.2, .1))
    return p, {}


@pieza
def fogata():
    p = Pieza("fogata", 42)
    for i in range(11):
        a = i * PI * 2 / 11
        p.roca((.6 * math.cos(a), .6 * math.sin(a), .09), .15, escala=(1.2, 1, .8))
    p.torno([(.55, .01), (.3, .045), (.01, .05)], seg=12, mat="ladrillo_oscuro", jit=.02, tapas=False)
    for i in range(5):
        a = i * PI * 2 / 5 + .3
        p.tubo([(.5 * math.cos(a), .5 * math.sin(a), .07), (.02 * math.cos(a), .02 * math.sin(a), .42)],
               [.07, .055], seg=6, mat="corteza")
    for i in range(16):
        r, a = p.rng.random() * .32, p.rng.random() * 6.3
        p.roca((r * math.cos(a), r * math.sin(a), .07), .045, mat="emisivo_fuego")
    for k, (x, y, h) in enumerate(((0, 0, .62), (.14, .08, .34), (-.12, .1, .4), (0, -.15, .3))):
        p.tubo([(x, y, .12), (x + .05, y, .12 + h * .35), (x - .03, y + .02, .12 + h * .7), (x + .02, y, .12 + h)],
               [.1, .085, .045, .004], seg=6, mat="emisivo_fuego")
    for s in (-1, 1):  # espetón
        C.tabla(p, (s * .85, 0, 0), (s * .8, 0, .95), .06, .06)
        for q in (-1, 1):
            C.tabla(p, (s * .8, 0, .9), (s * .8 + q * .09, 0, 1.06), .035, .035)
    p.tubo([(-.95, 0, .97), (.95, 0, .97)], .016, seg=5)
    p.col_convexa([(.7 * math.cos(i * PI / 4), .7 * math.sin(i * PI / 4), z) for i in range(8) for z in (0, .25)])
    p.marca("luz_fuego", (0, 0, .7))
    return p, {}


@pieza
def puente_madera():
    p = Pieza("puente_madera", 43)
    L, w = 10.0, 2.8
    alto = lambda y: .75 * math.cos(PI * y / L) ** 1.0
    n = 34
    for i in range(n):
        y = -L / 2 + L * (i + .5) / n
        d = math.atan((alto(y + .1) - alto(y - .1)) / .2)
        if i == 21:
            continue
        p.caja((p.rng.uniform(-.06, .06), 0, -.05), (w - .2 + p.rng.uniform(-.08, .12), L / n - .025, .09),
               bisel=.015, mat="madera_viga", M=T(0, y, alto(y)) @ R(d, "X"), uv_dir=(1, 0, 0))
    ys = [-L / 2 + L * i / 6 for i in range(7)]
    for s in (-1, 1):
        for a, b in zip(ys, ys[1:]):
            C.tabla(p, (s * 1.1, a, alto(a) - .22), (s * 1.1, b, alto(b) - .22), .22, .26)
            C.tabla(p, (s * 1.33, a, alto(a) + .98), (s * 1.33, b, alto(b) + .98), .11, .12)
            C.tabla(p, (s * 1.33, a, alto(a) + .12), (s * 1.33, b, alto(b) + .9), .07, .09)
        for y in ys:
            C.torcida(p, (s * 1.35, y, alto(y) - .35), (s * 1.34, y, alto(y) + 1.1), .15, .15, comba=.025, n=2)
        for y in (-L / 4, L / 4):
            C.torcida(p, (s * 1.25, y, -1.8), (s * 1.05, y, alto(y) - .2), .24, .24, comba=.06)
        for y in (-L / 2 + .2, L / 2 - .2):
            p.bloque((s * 1.2, y, -.45), (.7, .8, .8), bisel=.07, astillas=.8, desorden=.04)
    for y in (-L / 4, L / 4):
        C.tabla(p, (-1.3, y, -.55), (1.3, y, -.45), .16, .18)
    ys = [-L / 2 + L * i / 8 for i in range(9)]
    for a, b in zip(ys, ys[1:]):
        p.col_convexa([(x, y, alto(y) + z) for x in (-w / 2, w / 2) for y in (a, b) for z in (0, -.2)])
        for s in (-1, 1):
            p.col_convexa([(s * 1.33 + x, y, alto(y) + z) for x in (-.07, .07) for y in (a, b) for z in (0, 1.05)])
    return p, dict(suelo=None)


@pieza
def puesto_mercado():
    p = Pieza("puesto_mercado", 44)
    for x in (-1.25, 1.25):
        C.torcida(p, (x, -.75, 0), (x, -.78, 2.55), .12, .12, comba=.03)
        C.torcida(p, (x, .75, 0), (x, .72, 2.05), .12, .12, comba=.03)
        C.tabla(p, (x, -.9, 2.55), (x, 1.1, 1.92), .08, .1)
    for y, z in ((-.77, 2.53), (.73, 2.03)):
        C.torcida(p, (-1.38, y, z), (1.38, y, z), .09, .09, comba=.05, eje=(0, 0, 1))
    n, m = 8, 5  # toldo a rayas con festón
    for i in range(n):
        x0, x1 = -1.45 + 2.9 * i / n, -1.45 + 2.9 * (i + 1) / n
        vs = []
        for k in range(m + 1):
            t = k / m
            y = -.92 + 2.07 * t
            z = 2.66 - .66 * t - .09 * math.sin(PI * t)
            vs += [(x0, y, z - .01), ((x0 + x1) / 2, y, z - .06 * math.sin(PI * t) + .005), (x1, y, z - .01)]
        vs += [(x0, 1.19, 1.82), ((x0 + x1) / 2, 1.2, 1.68), (x1, 1.19, 1.82)]
        caras = [(k * 3 + j, k * 3 + j + 1, k * 3 + j + 4, k * 3 + j + 3) for k in range(m + 1) for j in range(2)]
        mat = "tela" if i % 2 else "cuero"
        C.poliedro(p, vs, [c[::-1] for c in caras], mat)
        C.poliedro(p, [(v[0], v[1], v[2] - .012) for v in vs], caras, mat, ao=.55)
    for i in range(10):
        p.caja((-1.12 + i * .25, .62, .48), (.235, .08, .86), bisel=.01, mat="madera_tabla", uv_dir=(0, 0, 1))
    tablero(p, 2.6, .85, .98, n=3, g=.08)
    for x in (-1.15, 1.15):
        C.tabla(p, (x, -.3, 0), (x, -.3, .9), .09, .09)
    for i in range(3):
        cx = -.78 + i * .5
        duelas(p, cx, .1, .98, .14, .19, n=9, panza=.06, aros=(.5,))
        for j in range(9):
            p.roca((cx + p.rng.uniform(-.1, .1), .1 + p.rng.uniform(-.1, .1), 1.1 + p.rng.uniform(0, .05)), .055,
                   ruido=.12, mat=("cuero", "musgo", "hueso")[i])
    for i in range(3):
        botella(p, .72 + i * .17, -.05 + .1 * (i % 2), .98, i)
    for i in range(5):
        x = -.9 + i * .42
        p.tubo([(x, -.7, 2.45), (x, -.7, 2.2)], .006, seg=3, mat="paja")
        p.torno([(.01, 2.2), (.07, 2.1), (.045, 1.93), (.002, 1.9)], seg=6, mat="cuero" if i % 2 else "musgo",
                M=T(x, -.7, 0), jit=.012)
    saco(p, 1.55, .5, 0, giro=.6)
    cajon(p, -1.62, .35, 0, .5, .3)
    p.col_caja((0, .25, .5), (2.65, 1.0, 1.0))
    for x in (-1.25, 1.25):
        p.col_caja((x, -.76, 1.3), (.13, .13, 2.6))
    p.marca("spot_mercader", (0, -.55, 0))
    p.marca("spot_cliente", (0, 1.5, 0))
    p.marca("luz_puesto", (-1.1, .7, 1.85))
    return p, {}


@pieza
def costal():
    p = Pieza("costal", 45)
    saco(p, -.18, 0, 0, r=.26, h=.72)
    saco(p, .28, .08, 0, r=.21, h=.56, inclina=.22)
    saco(p, .05, .36, .17, r=.17, h=.5, giro=.9, inclina=1.45)
    p.col_caja((0, .08, .35), (.95, .7, .7))
    return p, {}


@pieza
def heno():
    p = Pieza("heno", 46)
    for x, y, z, giro in ((-.42, 0, 0, .06), (.5, .04, 0, -.12), (.02, 0, .52, .3)):
        M = T(x, y, z) @ R(giro)
        p.caja((0, 0, .26), (.88, .56, .5), bisel=.09, mat="paja", M=M, desorden=.04)
        for s in (-.22, .22):
            p.tubo([(s, .29, .02), (s, .29, .5), (s, 0, .525), (s, -.29, .5), (s, -.29, .02)], .012, seg=3,
                   mat="cuero", M=M)
        for i in range(45):
            a = Vector((p.rng.uniform(-.45, .45), p.rng.uniform(-.29, .29), p.rng.uniform(.03, .52)))
            if abs(a.x) < .4 and abs(a.y) < .26:
                a.z = .51
            C.tabla(p, a, a + Vector((p.rng.uniform(-.14, .14), p.rng.uniform(-.14, .14), p.rng.uniform(-.04, .1))),
                    .012, .008, mat="paja", M=M, bisel=0)
    p.col_caja((0, 0, .5), (1.9, .65, 1.0))
    return p, {}


@pieza
def rueda():
    p = Pieza("rueda", 47)
    rueda_(p, T(0, 0, .56) @ R(.12, "X"), r=.56)
    p.col_caja((0, 0, .56), (1.14, .2, 1.14))
    return p, {}


@pieza
def olla():
    p = Pieza("olla", 48)
    p.torno([(.02, .2), (.24, .23), (.34, .36), (.35, .5), (.29, .62), (.31, .66), (.27, .66), (.26, .6), (.3, .5),
             (.02, .46)], seg=16, mat="hierro", tapas=False)
    p.torno([(.01, .57), (.27, .57)], seg=14, mat="cuero", tapas=False, jit=.012)
    for i in range(3):
        a = i * PI * 2 / 3
        p.tubo([(.55 * math.cos(a), .55 * math.sin(a), 0), (.02 * math.cos(a), .02 * math.sin(a), 1.35)], .022, seg=5)
    p.cadena((0, 0, 1.32), (0, 0, .86), eslabon=.09)
    p.tubo([(.31 * math.cos(PI * i / 10), 0, .63 + .24 * math.sin(PI * i / 10)) for i in range(11)], .012, seg=4)
    for i in range(6):
        a = i * 1.05
        p.tubo([(.33 * math.cos(a), .33 * math.sin(a), .04), (.02, 0, .1)], .035, seg=5, mat="corteza")
    for i in range(10):
        p.roca((p.rng.uniform(-.2, .2), p.rng.uniform(-.2, .2), .04), .045, mat="emisivo_fuego")
    p.col_convexa([(.45 * math.cos(i * PI / 3), .45 * math.sin(i * PI / 3), z) for i in range(6) for z in (0, .7)])
    p.marca("luz_fuego", (0, 0, .2))
    p.marca("humo", (0, 0, .75))
    return p, {}


@pieza
def herramientas():
    p = Pieza("herramientas", 49)
    for x in (-.75, .75):
        C.torcida(p, (x, 0, 0), (x, 0, 1.3), .1, .1, comba=.02, n=2)
        C.tabla(p, (x, -.3, .05), (x, .3, .05), .1, .09)
    for z in (.5, 1.18):
        C.tabla(p, (-.85, 0, z), (.85, 0, z), .08, .1)
    for i, x in enumerate((-.55, -.25, .05, .35, .6)):
        base, punta = Vector((x + p.rng.uniform(-.05, .05), .34, .02)), Vector((x, .06, 1.42))
        C.tabla(p, base, punta, .045, .045, mat="madera_tabla")
        d = (punta - base).normalized()
        q = punta + d * .03
        if i == 0:  # pico
            p.tubo([q + Vector((-.3, 0, -.07)), q + Vector((-.14, 0, .02)), q, q + Vector((.14, 0, .02)),
                    q + Vector((.3, 0, -.07))], [.006, .025, .035, .025, .006], seg=5)
        elif i == 1:  # pala
            p.prisma([(-.11, -.02), (.11, -.02), (.1, .2), (0, .29), (-.1, .2)], -.012, .012, mat="hierro",
                     M=T(*q), bisel=.006)
        elif i == 2:  # hacha
            p.prisma([(-.02, -.08), (.2, -.14), (.24, .02), (.18, .1), (-.02, .04)], -.02, .02, mat="hierro",
                     M=T(*q), bisel=.008)
        elif i == 3:  # horquilla
            p.tubo([q + Vector((-.12, 0, .25)), q + Vector((-.1, 0, 0)), q + Vector((.1, 0, 0)),
                    q + Vector((.12, 0, .25))], .012, seg=4)
            p.tubo([q, q + Vector((0, 0, .27))], .012, seg=4)
        else:  # maza
            p.caja(tuple(q), (.3, .16, .16), bisel=.025, mat="madera_viga")
    p.col_caja((0, .1, .7), (1.75, .65, 1.45))
    return p, {}


@pieza
def escalera_mano():
    p = Pieza("escalera_mano", 50)
    h, y0 = 3.2, .9
    for s in (-.3, .3):
        C.torcida(p, (s * 1.08, y0, 0), (s * .92, 0, h), .075, .09, comba=.025)
    for i in range(1, 11):
        t = i / 11.3
        C.tabla(p, (-.36, y0 * (1 - t), h * t + p.rng.uniform(-.02, .02)), (.36, y0 * (1 - t), h * t), .05, .05)
    p.col_convexa([(x, y, z) for x in (-.36, .36) for y, z in ((y0 + .05, 0), (0, h), (-.1, h), (y0 - .15, 0))])
    return p, {}


# ------------------------------------------------------------------ previews
def poner(p, fn, M, marcas=False):
    """Mete otra pieza del kit (con sus colisiones) dentro de p."""
    q = fn()[0]
    base, mapa = len(p.v), []
    p.v.extend(M @ v for v in q.v)
    p.f.extend([base + i for i in f] for f in q.f)
    for m in q.mats:
        if m not in p.mats:
            p.mats.append(m)
        mapa.append(p.mats.index(m))
    p.fm.extend(mapa[i] for i in q.fm)
    p.uv.extend(q.uv)
    p.desg.extend(q.desg)
    p.ao_f.extend(q.ao_f)
    p.cols.extend([M @ v for v in c] for c in q.cols)


def manojo(p, x, y, z, k=0):
    """Ramo de hierbas colgado boca abajo desde (x, y, z)."""
    p.tubo([(x, y, z), (x, y, z - .14)], .006, seg=3, mat="paja")
    for i in range(7):
        a, r = i * 2.4, p.rng.uniform(.03, .1)
        p.torno([(.008, 0), (p.rng.uniform(.03, .055), -.16), (.006, -p.rng.uniform(.24, .34))], seg=4,
                mat=("paja", "cuero", "tela")[(k + (i == 0)) % 3 if i < 2 else (k % 2) * (i % 2)],
                M=T(x + r * .5 * math.cos(a), y + r * .5 * math.sin(a), z - .12) @ R(r * 3 * math.cos(a), "Y")
                @ R(r * 3 * math.sin(a), "X"))


@pieza
def casa_ysra():
    """Herboristería habitable. El mundo la escala 0.9: vano de 1.45×2.5 → 1.3×2.25."""
    p = Pieza("casa_ysra", 9)
    w, d, zp, H, alto, t = 7.0, 6.0, .75, 3.05, 3.1, .3
    px, z0 = 1.1, .08
    frente = [(px, z0, 1.45, 2.5, "puerta"), (-1.7, 1.2, 1.3, 1.0, "vent")]
    interior_base(p, w, d, zp, H, [frente, [(.4, 1.25, 1.0, .95, "vent")], [(1.7, 1.3, .8, .9, "vent")],
                                   [(-.9, 1.25, .9, .95, "vent")]])
    M0 = C.lado(w, d, 0, t)[0]
    C.marco_puerta(p, px, z0, 1.45, 2.5, M0, t, escalon=False)
    hoja = C.hoja_suelta(p, 1.43, 2.47, M0 @ T(px - .715, .03, z0 + .01))
    for k in (1, 3):
        C.hastial(p, d, H, alto, C.lado(w, d, k, t)[0], vent=k == 1)
    C.techo(p, w, d, H, alto, tipo="paja", vuelo=.45, alero=.65, comba=.24, panza=-.1)
    C.piso_tablas(p, w - .5, d - .5, z0)
    C.vigas_techo(p, w - .3, d - .3, H - .02)
    C.hogar(p, T(-1.7, -d / 2 + t - .02, z0 - .02), ancho=1.8, alto=2.9)
    C.chimenea(p, -1.7, -d / 2 - .1, 0, 6.9, lado_=.85, inclina=.12)
    poner(p, cama, T(2.55, -1.55, z0))
    poner(p, mesa, T(-1.45, .55, z0) @ R(PI / 2))
    poner(p, silla, T(-.65, .55, z0) @ R(PI / 2))
    poner(p, estanteria, T(-w / 2 + t + .25, 1.5, z0) @ R(-PI / 2))
    # hierbas colgadas de una vara sobre la mesa y junto al hogar
    for y, z, x0, x1, n in ((.95, 2.7, -3.1, -.2, 9), (-1.6, 2.72, -.6, 1.6, 6)):
        C.tabla(p, (x0, y, z), (x1, y, z), .05, .05)
        for i in range(n):
            manojo(p, x0 + (x1 - x0) * (i + .5) / n, y, z - .02, i)
    olla_x = -1.7
    p.torno([(.05, 0), (.2, .05), (.24, .18), (.17, .3), (.2, .33)], seg=10, mat="hierro",
            M=T(olla_x + .3, -d / 2 + t + .75, z0 + .13))
    for i, (x, y) in enumerate(((3.0, .55), (2.95, 1.05), (2.55, .8))):
        duelas(p, x, y, z0, .22, .5 + .06 * i, n=8, panza=.04, aros=(.15, .85))
        p.col_caja((x, y, z0 + .3), (.46, .46, .6))
    p.bloque((px, d / 2 + .35, .02), (2.0, .8, .08), bisel=.02, mat="losa")
    for i, x in enumerate((-2.75, -2.15, -1.55, -.95)):  # cantero de hierbas
        p.caja((x, d / 2 + .3, .14), (.55, .4, .28), bisel=.03, mat="madera_tabla")
        for _ in range(9):
            p.torno([(.012, 0), (.05, .1), (.004, p.rng.uniform(.18, .32))], seg=4, mat="paja",
                    M=T(x + p.rng.uniform(-.22, .22), d / 2 + .3 + p.rng.uniform(-.13, .13), .25))
    C.torcer(p, inclina=(.07, -.05), alto=6.5, ruido=.022)
    C.col_muros(p, w, d, H, .34, px, 1.45, 2.58)
    for n, pos in (("mueble_cama", (2.55, -1.55, z0)), ("mueble_mesa", (-1.45, .55, z0)),
                   ("mueble_silla", (-.65, .55, z0)), ("mueble_estanteria", (-2.95, 1.5, z0)),
                   ("luz_techo", (0, 0, 2.6)), ("luz_puerta", (px, d / 2 + .7, 2.4)),
                   ("spot_entrada", (px, d / 2 - 1.1, z0)), ("spot_hogar", (-1.6, -1.2, z0)),
                   ("spot_cama", (1.3, -1.5, z0)), ("spot_puerta", (px, d / 2 + 1.2, 0))):
        p.marca(n, pos)
    return p, {}, [hoja]


@pieza
def galpon():
    """Cobertizo abierto al frente, 4×3.4 m, techo a un agua."""
    p = Pieza("galpon", 12)
    w, d = 4.0, 3.4
    for x in (-w / 2, 0, w / 2):
        for y, h in ((d / 2 - .15, 2.45), (-d / 2 + .15, 1.95)):
            p.bloque((x, y, .08), (.34, .34, .18), bisel=.04, astillas=.8)
            poste(p, x, y, .12, h, a=.18)
        C.tabla(p, (x, -d / 2 - .25, 1.9), (x, d / 2 + .25, 2.52), .11, .14)
    for y, z in ((d / 2 - .15, 2.42), (-d / 2 + .15, 1.92)):
        C.torcida(p, (-w / 2 - .2, y, z), (w / 2 + .2, y, z), .15, .15, comba=.04, eje=(0, 0, 1))
    S = lambda u, v: Vector((-w / 2 - .35 + (w + .7) * u, (d + .7) * (.5 - v),
                             2.62 - .66 * v - .06 * math.sin(PI * u)))
    T_ = lambda u, v: S(1 - u, 1 - v)
    C.faldon(p, T_, w + .7, Matrix(), mat="teja", faltan=.05)
    n = 17
    for i in range(n):  # tablas verticales al fondo y a un costado
        x = -w / 2 + w * (i + .5) / n
        p.caja((x, -d / 2 + .1, .95 + p.rng.uniform(-.05, .02)), (w / n - .02, .05, 1.8), bisel=0,
               mat="madera_tabla", uv_dir=(0, 0, 1))
    for i in range(12):
        y = -d / 2 + .2 + i * .2
        p.caja((-w / 2, y, .75 + p.rng.uniform(-.06, .06)), (.05, .185, 1.4), bisel=0, mat="madera_tabla",
               uv_dir=(0, 0, 1))
    for i in range(24):  # leña
        f, c = divmod(i, 8)
        p.torno([(.09, 0), (.1, .65)], seg=6, mat="madera_viga",
                M=T(.25 + c * .2 + f * .09, -d / 2 + .15, .1 + f * .17) @ R(-PI / 2, "X"))
    C.torcer(p, inclina=(.09, .03), alto=3.0, ruido=.02)
    p.col_caja((0, -d / 2 + .12, .95), (w, .12, 1.9))
    p.col_caja((-w / 2, 0, .75), (.12, d, 1.5))
    for x in (-w / 2, 0, w / 2):
        p.col_caja((x, d / 2 - .15, 1.2), (.2, .2, 2.4))
    p.col_caja((1.1, -d / 2 + .5, .3), (1.8, .7, .6))
    p.marca("spot_galpon", (0, 0, 0))
    return p, {}


def ver(png, nombre):
    kit.reset()
    o = C.traer("aldea", nombre)
    kit.persona((o.dimensions.x / 2 + .5, o.dimensions.y / 2 + .2, 0))
    C.atardecer(png, objs=[o], res=(1000, 760), muestras=40, vista=(.62, 1.0, .28), lente=50)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--ver"]:
        ver(a[1], a[2])
    else:
        C.correr(PIEZAS, a, "aldea")
