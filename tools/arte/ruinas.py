"""Kit ruinas → assets/models/env/ruinas/*.glb

    python tools/arte/ruinas.py [piezas...]            exporta (todas si no se dice)
    python tools/arte/ruinas.py --hoja out.png piezas  hoja de contacto al atardecer
    python tools/arte/ruinas.py --ver out.png pieza [vx vy vz]

Ejes Blender: frente = +Y (Godot -Z), Z arriba, pivote centro de la base.
"""
import math
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import casa as C  # noqa: E402
import cripta as K  # noqa: E402
import kit  # noqa: E402
from kit import R, T, Matrix, Pieza, Vector  # noqa: E402

PI = math.pi
PIEZAS = {}


def pieza(fn):
    PIEZAS[fn.__name__] = fn
    return fn


def injertar(p, q, M):
    """Suma la geometría de q (transformada) a p."""
    base = len(p.v)
    p.v.extend(M @ v for v in q.v)
    p.f.extend([base + i for i in f] for f in q.f)
    mapa = []
    for m in q.mats:
        if m not in p.mats:
            p.mats.append(m)
        mapa.append(p.mats.index(m))
    p.fm.extend(mapa[i] for i in q.fm)
    p.uv.extend(q.uv)
    p.desg.extend(q.desg)
    p.ao_f.extend(q.ao_f)


def llama(p, pos, alto, ancho, mat="emisivo_arcano", n=5):
    """Lenguas retorcidas que se afinan."""
    x, y, z = pos
    for i in range(n):
        a = i * 2.4 + p.rng.random()
        r = ancho * (.0 if i == 0 else .55)
        h = alto * (1.0 if i == 0 else p.rng.uniform(.4, .7))
        pts = [(x + r * math.cos(a) * (1 - t * .5) + ancho * .28 * math.sin(t * 5 + a) * t,
                y + r * math.sin(a) * (1 - t * .5) + ancho * .28 * math.cos(t * 4 + a) * t,
                z + h * t) for t in (0, .18, .4, .65, .85, 1.0)]
        w = ancho * (1.0 if i == 0 else .6)
        p.tubo(pts, [w * k for k in (.35, .5, .36, .2, .09, .006)], seg=6, mat=mat)


def losas_radiales(p, r0, r1, z0, z1, n, mat="losa", giro=0.0, faltan=0.0):
    for i in range(n):
        if p.rng.random() < faltan:
            continue
        a, b = giro + i * math.tau / n, giro + (i + 1) * math.tau / n
        g = .012 / r1
        ms = [a + g + (b - a - 2 * g) * k / 3 for k in range(4)]
        poli = [(r0 * math.cos(t), r0 * math.sin(t)) for t in ms]
        poli += [(r1 * math.cos(t), r1 * math.sin(t)) for t in ms[::-1]]
        p.prisma(poli, z0, z1 - p.rng.random() * .015, eje="z", bisel=.022, mat=mat, jit=.008)


def corona_runas(p, r0, r1, z, n, giro=0.0):
    am = PI / n - .008
    rm = (r0 + r1) / 2
    for i in range(n):
        a = i * math.tau / n + giro
        cont = [(math.sin(t) * r, math.cos(t) * r - rm) for r, ts in
                ((r0, (-am, 0, am)), (r1, (am, 0, -am))) for t in ts]
        alto = (r1 - r0) * .62
        p.grabar(0, 0, K.runas(1, -alto * .5, alto * .5, alto, p.rng), R(a) @ T(0, rm, z), grosor=.14,
                 ancho_t=.04, mat="losa", mat_fondo="cristal_arcano", contorno=cont, prof=.02)


# ------------------------------------------------------------------ santuario
@pieza
def santuario():
    p = Pieza("santuario", 11)
    # estrado circular con anillo de runas
    losas_radiales(p, .0 + .01, 1.15, 0, .34, 6, giro=.2)
    losas_radiales(p, 1.15, 1.6, 0, .34, 14)
    losas_radiales(p, 1.6, 1.68, 0, .16, 18)
    corona_runas(p, 1.68, 2.2, .17, 12, giro=PI / 12)
    losas_radiales(p, 1.68, 2.2, -.05, .06, 12)
    for i in range(32):  # filete arcano en el canto del estrado
        a, b = i * math.tau / 32, (i + .8) * math.tau / 32
        C.tabla(p, (1.615 * math.cos(a), 1.615 * math.sin(a), .25), (1.615 * math.cos(b), 1.615 * math.sin(b), .25),
                .025, .03, mat="cristal_arcano", bisel=0, jit=0)
    z = .34
    cap, el, U = kit.sd_capsula, kit.sd_elipsoide, kit.sd_union
    # figura arrodillada, encapuchada, cabeza inclinada sobre el cuenco
    piernas = []
    for k in (-1, 1):
        piernas += [cap((k * .24, -.12, z + .34), (k * .3, .46, z + .2), .2, .17),   # muslo
                    cap((k * .3, .46, z + .15), (k * .24, -.42, z + .1), .15, .1),   # pantorrilla
                    el((k * .24, -.55, z + .12), (.11, .2, .1))]
    falda = K.pliegues(U(cap((0, -.1, z + .02), (0, -.05, z + .75), .52, .26), el((0, .12, z + .2), (.5, .5, .24)),
                         k=.14), 13, .03, z, z + .9)
    torso = U(cap((0, -.1, z + .65), (0, .0, z + 1.22), .25, .29), el((0, .03, z + 1.25), (.36, .25, .26)), k=.1)
    brazos = []
    for k in (-1, 1):
        brazos += [el((k * .4, -.02, z + 1.38), (.19, .2, .16)),
                   cap((k * .42, -.02, z + 1.33), (k * .52, .2, z + .93), .13, .12),
                   cap((k * .52, .2, z + .93), (k * .3, .62, z + .95), .12, .075),
                   el((k * .27, .68, z + .94), (.085, .12, .06))]
    mangas = U(*[cap((k * .5, .26, z + .9), (k * .46, .24, z + .5), .09, .04) for k in (-1, 1)])
    capucha = U(el((0, .1, z + 1.68), (.27, .29, .28)), cap((0, .03, z + 1.82), (0, -.1, z + 1.98), .13, .02),
                cap((0, .0, z + 1.6), (0, -.08, z + 1.34), .22, .36), k=.1)
    capucha = kit.sd_resta(capucha, el((0, .37, z + 1.6), (.17, .2, .22)), k=.025)
    cara = U(el((0, .16, z + 1.62), (.12, .13, .15)), cap((0, .26, z + 1.66), (0, .29, z + 1.58), .03, .02), k=.03)
    capa = U(cap((0, -.2, z + 1.35), (0, -.45, z + .55), .26, .42), el((0, -.62, z + .1), (.72, .66, .2)), k=.22)
    capa = K.pliegues(capa, 17, .045, z, z + 1.5, 1.0)
    f = U(U(falda, capa, k=.06), U(*piernas, k=.06), torso, U(*brazos, mangas, k=.05), capucha, cara, k=.03)
    f = kit.sd_corte(f, kit.sd_caja((0, 0, z + 1.5), (1.3, 1.5, 1.5)))
    p.sdf(f, (-.95, -1.35, z), (.95, .9, z + 2.1), .026, 6500)
    # cuenco rajado sostenido entre las manos
    cz, cy = z + .9, .82
    perfil = [(.07, -.06), (.2, -.02), (.34, .1), (.42, .25), (.45, .28), (.4, .29), (.36, .24), (.27, .12),
              (.12, .05), (.01, .045)]
    perfil = [(r, cz + h) for r, h in perfil]
    p.torno(perfil, seg=18, mat="bronce", M=T(0, cy, 0) @ R(PI / 2 + .42), arco=math.tau - .34, tapas=False, jit=.004)
    p.torno(perfil, seg=2, mat="bronce", M=T(.012, cy + .03, -.035) @ R(PI / 2 + .14), arco=.22, tapas=False)
    raja = [(.405 * math.cos(1.92 + d), cy + .405 * math.sin(1.92 + d), cz + h) for d, h in
            ((.02, .26), (-.03, .19), (.04, .12), (-.01, .05))]
    p.tubo(raja, [.022, .016, .011, .004], seg=4, mat="cristal_arcano")
    llama(p, (0, cy, cz + .08), .68, .2, n=6)
    for i in range(3):  # chispas sólidas que suben
        p.torno([(.001, 0), (.03, .05), (.001, .12)], seg=4, mat="cristal_arcano",
                M=T(p.rng.uniform(-.2, .2), cy + p.rng.uniform(-.15, .15), cz + .8 + .17 * i))
    # aureola de piedra rota detrás
    hy, hz, r0, r1 = -1.12, 2.05, 1.38, 1.72
    n = 17
    for i in range(n):
        a = -.52 + i * (PI + 1.04) / n
        b = a + (PI + 1.04) / n - .02
        if i in (5, 6):
            continue
        rr = r1 - (.14 if i in (4, 7) else 0)
        poli = [(r0 * math.cos(t), hz + r0 * math.sin(t)) for t in (a, (a + b) / 2, b)]
        poli += [(rr * math.cos(t), hz + rr * math.sin(t)) for t in (b, (a + b) / 2, a)]
        p.prisma(poli, hy - .16, hy + .16, bisel=.04, jit=.012)
        m = (a + b) / 2
        for s in (1, -1):
            giro = T(((r0 + r1) / 2 - .02) * math.cos(m), hy + s * .165, hz + ((r0 + r1) / 2 - .02) * math.sin(m)) \
                @ R(PI / 2 - m, "Y")
            for linea in K.runas(1, -.08, .08, .17, p.rng):
                for u, v in zip(linea, linea[1:]):
                    C.tabla(p, (u[0], 0, u[1]), (v[0], 0, v[1]), .014, .022, mat="cristal_arcano", M=giro,
                            bisel=0, jit=0)
        if i % 2 == 0 and 1 < i < n - 2:  # puntas
            p.torno([(.1, 0), (.07, .1), (.003, .42 if i in (8,) else .28)], seg=4,
                    M=T(r1 * math.cos(m), hy, hz + r1 * math.sin(m)) @ R(PI / 2 - m, "Y"))
    for a, d, s in ((-.52 + 5.6 * (PI + 1.04) / n, .12, .17), (-.52 + 6.4 * (PI + 1.04) / n, .42, .11)):
        p.roca(((1.55 + d) * math.cos(a), hy + .05, hz + (1.55 + d) * math.sin(a)), s, escala=(1.2, .8, 1), ruido=.25)
    for sx in (-1, 1):  # pilares que sostienen el aro
        x = sx * 1.34
        p.caja((x, hy, .26), (.62, .62, .52), bisel=.06, desorden=.02, astillas=.8)
        p.caja((x, hy, .84), (.46, .5, .6), bisel=.045, desorden=.015)
        p.caja((x, hy, 1.22), (.58, .58, .16), bisel=.04)
        p.col_caja((x, hy, .7), (.6, .6, 1.4))
    for i in range(7):  # velas de los peregrinos
        a = .5 + i * .36 + (1.0 if i > 3 else 0)
        x, y = 1.38 * math.cos(a), 1.38 * math.sin(a)
        for j in range(p.rng.randint(2, 3)):
            K.vela(p, x + j * .08, y + (j % 2) * .06, z - .005, p.rng.uniform(.08, .2), .028)
    K.cascotes(p, 1.8, -1.0, .5, .5, 6, r=(.06, .14))
    p.col_convexa([(2.2 * math.cos(i * PI / 6), 2.2 * math.sin(i * PI / 6), 0) for i in range(12)] +
                  [(1.6 * math.cos(i * PI / 6), 1.6 * math.sin(i * PI / 6), .34) for i in range(12)])
    p.col_caja((0, -.15, 1.3), (1.1, 1.3, 1.9))
    p.marca("luz_llama", (0, cy, cz + .5))
    p.marca("spot_reaparicion", (0, 2.9, 0))
    return p, dict(musgo=.55, liso=65)


def relieve(p, x, y, z, k=1.0):
    """Guardián encapuchado en relieve (~5·k m) apoyado en un plano XZ que mira +Y."""
    q = Pieza("relieve", 4)
    cap, el, U = kit.sd_capsula, kit.sd_elipsoide, kit.sd_union
    falda = K.pliegues(cap((0, 0, .2), (0, 0, 2.6), .82, .46), 11, .07, 0, 2.7)
    torso = U(el((0, 0, 3.05), (.72, .46, .7)), el((0, 0, 2.5), (.5, .4, .45)), k=.2)
    hombros = [el((s * .76, .02, 3.45), (.42, .4, .28)) for s in (-1, 1)]
    brazos = []
    for s in (-1, 1):
        brazos += [cap((s * .84, .05, 3.3), (s * .82, .25, 2.55), .22, .18),
                   cap((s * .82, .25, 2.55), (s * .1, .62, 2.62), .18, .14)]
    capucha = U(el((0, .05, 4.28), (.44, .46, .52)), cap((0, -.02, 4.55), (0, -.1, 4.98), .26, .03),
                cap((0, 0, 3.95), (0, 0, 3.6), .36, .6), k=.14)
    capucha = kit.sd_resta(capucha, el((0, .46, 4.2), (.25, .28, .34)), k=.04)
    f = U(falda, torso, *hombros, *brazos, capucha, k=.06)
    f = kit.sd_corte(f, kit.sd_caja((0, .5, 2.6), (1.4, .72, 2.6)))
    q.sdf(f, (-1.3, -.25, 0), (1.3, 1.0, 5.1), .055, 3200)
    q.prisma([(0, .15), (.16, .55), (.13, 2.45), (-.13, 2.45), (-.16, .55)], .72, .86, bisel=.03)  # mandoble
    q.prisma([(-.55, 2.4), (.55, 2.4), (.5, 2.58), (-.5, 2.58)], .68, .92, bisel=.03)
    q.torno([(.07, 2.58), (.07, 3.0), (.14, 3.08), (.03, 3.2)], seg=6, M=T(0, .8, 0))
    for s in (-1, 1):  # ojos apenas encendidos
        q.caja((s * .09, .2, 4.24), (.09, .05, .03), bisel=0, mat="cristal_arcano")
    injertar(p, q, T(x, y, z) @ kit.Matrix.Scale(k, 4))


def brasero(p, x, y, marca):
    """Cuenco gigante sobre pie de piedra, con fuego."""
    for z, a, h in ((.18, 1.5, .36), (.55, 1.1, .38)):
        p.bloque((x, y, z), (a, a, h), bisel=.07, astillas=.8)
    p.torno([(.42, .74), (.3, 1.0), (.34, 1.35), (.6, 1.5)], seg=8, M=T(x, y, 0))
    p.torno([(.3, 1.42), (.85, 1.62), (1.12, 1.98), (1.2, 2.18), (1.02, 2.2), (.92, 2.0), (.5, 1.8), (.02, 1.75)],
            seg=14, mat="bronce", M=T(x, y, 0), tapas=False, jit=.008)
    for i in range(16):
        r, a = p.rng.random() ** .5 * .8, p.rng.random() * 6.3
        p.roca((x + r * math.cos(a), y + r * math.sin(a), 1.93), .14, mat="emisivo_fuego")
    llama(p, (x, y, 1.95), 1.7, .5, mat="emisivo_fuego", n=7)
    p.col_caja((x, y, 1.1), (1.8, 1.8, 2.2))
    p.marca(marca, (x, y, 2.8))


# ------------------------------------------------------------------ puerta de la cripta
@pieza
def puerta_cripta():
    """Portal escalonado 12×10 en la roca. Pivote en el plano del frente; el túnel va hacia -Y (5 m)."""
    p = Pieza("puerta_cripta", 21)
    z_arr, k = 4.0, .7
    # tres órdenes escalonados: cuanto más afuera, más adelante
    for i, (semi, flecha, y) in enumerate(((2.2, 2.6, -.85), (2.75, 3.05, -.25), (3.3, 3.5, .35))):
        for s in (-1, 1):
            x0, x1 = sorted((s * semi, s * (semi + .55)))
            p.muro_bloques(x0, x1, 0, z_arr, .8, hilada=.65, largo=(.55, .6), y=y, prof=.02, nucleo=False)
            p.caja((s * (semi + .26), y + .04, z_arr - .12), (.72, .92, .24), bisel=.05)
            p.caja((s * (semi + .27), y + .05, .25), (.74, .94, .5), bisel=.07, astillas=.8)
        p.dovelas(0, z_arr, semi, flecha, .55, .8, n=13 + 2 * i, y=y, k=k)
        filete = kit.puntos_arco(semi + .27, flecha + .31, 30, k)
        if i == 1:
            for s in (-1, 1):
                p.tubo([(s * (semi + .27), y + .42, .55), (s * (semi + .27), y + .42, z_arr - .3)], .035, seg=4,
                       mat="cristal_arcano")
            p.tubo([(a, y + .42, z_arr + b) for a, b in filete], .035, seg=4, mat="cristal_arcano")
    # paño de sillería entre el arco y el dintel
    fuera = lambda x, z: abs(x) < 3.8 and (z < z_arr or (z - z_arr) < kit.arco_apuntado(x, 3.82, 4.1, k))
    p.muro_bloques(-4.0, 4.0, 0, 8.6, .9, hilada=.62, largo=(.7, 1.3), y=-.55, hueco=fuera, prof=.04)
    # pilones con los guardianes
    for s in (-1, 1):
        cx = s * 4.95
        p.muro_bloques(cx - 1.05, cx + 1.05, 0, 8.6, 1.5, hilada=.72, largo=(.9, 1.4), y=-.25, prof=.03)
        p.caja((cx, .2, .45), (2.35, 2.0, .9), bisel=.1, astillas=.8)
        relieve(p, cx, .5, 2.55, 1.04)
        p.caja((cx, .75, 2.4), (2.0, .8, .3), bisel=.07)
        p.caja((cx, .6, 8.05), (2.3, 1.0, .36), bisel=.07)  # guardapolvo
        for j, (a, h, z) in enumerate(((2.3, .35, 8.75), (1.6, .55, 9.2), (.9, .5, 9.72))):
            p.bloque((cx, -.3, z), (a, 1.6 - j * .2, h), bisel=.07, astillas=.8)
        p.col_caja((cx, .1, 4.3), (2.2, 1.9, 8.6))
        brasero(p, s * 4.2, 2.35, "luz_brasero_%s" % ("a" if s < 0 else "b"))
    # dintel rúnico y remate
    p.caja((0, -.25, 8.82), (8.1, 1.3, .24), bisel=.06)
    for i in range(6):
        cx = -3.375 + i * 1.35
        p.grabar(1.33, .75, K.runas(2, -.55, .55, .48, p.rng), K.cara(cx, .3, 9.32), grosor=.5, ancho_t=.06,
                 mat_fondo="cristal_arcano", prof=.035)
    p.caja((0, -.2, 9.8), (8.5, 1.45, .24), bisel=.07, astillas=.8)
    p.prisma([(-1.5, 9.9), (1.5, 9.9), (.8, 10.6), (0, 11.0), (-.8, 10.6)], -.5, .45, bisel=.08)
    # ojo de la fractura sobre la clave
    cz = 8.0
    p.torno([(.62, -.12), (.66, .12), (.45, .2), (.4, .06)], seg=12, mat="piedra_tallada",
            M=T(0, .12, cz) @ R(-PI / 2, "X"), tapas=False)
    p.prisma([(0, cz - .5), (.16, cz), (0, cz + .5), (-.16, cz)], -.1, .22, bisel=.03, mat="cristal_arcano")
    # túnel negro
    for s in (-1, 1):
        p.muro_bloques(-5.0, -1.2, 0, 6.8, .6, hilada=.7, largo=(.9, 1.4), y=0, M=T(s * 2.55, 0, 0) @ R(PI / 2),
                       prof=.04, mat="ladrillo_oscuro", nucleo=False)
        p.col_caja((s * 2.55, -2.6, 3.4), (.6, 5.0, 6.8))
        p.col_caja((s * 3.2, -.25, 2.0), (1.6, 1.7, 4.0))
    p.caja((0, -3.1, 6.95), (5.7, 3.9, .3), bisel=0, mat="obsidiana", ao=.2)
    p.caja((0, -5.15, 3.5), (5.7, .3, 7.0), bisel=0, mat="obsidiana", ao=.12)
    p.col_caja((0, -5.15, 3.5), (5.7, .3, 7.0))
    piso_z = .03
    for j in range(7):
        for i in range(4):
            p.caja((-1.65 + i * 1.1, .7 - j * .85, piso_z - .06), (1.07, .82, .12), bisel=.015, mat="losa",
                   ao=max(.15, 1 - j * .16))
    for i, z in enumerate((1.9, 3.3, 4.6)):  # sello interior: runas que flotan en la sombra
        for l in K.runas(3 - i % 2, -.9, .9, .42, p.rng):
            for u, v in zip(l, l[1:]):
                C.tabla(p, (u[0], -4.98, z + u[1]), (v[0], -4.98, z + v[1]), .03, .04, mat="cristal_arcano",
                        bisel=0, jit=0)
    # peñasco que abraza el portal
    for s in (-1, 1):
        for x, y, z, r, e in ((7.3, -1.6, 1.4, 1.9, (1, 1.1, 1.3)), (7.6, -2.2, 4.6, 1.8, (1, 1, 1.4)),
                              (6.9, -2.6, 7.6, 1.8, (1.1, 1, 1.2)), (8.6, -.6, .5, 1.3, (1.2, 1.1, .9)),
                              (4.6, -3.1, 9.3, 2.0, (1.3, 1, .9))):
            p.roca((s * x, y, z), r, escala=e, ruido=.32, sub=2, mat="roca")
        p.col_caja((s * 7.4, -1.8, 4.0), (2.8, 3.0, 8.0))
    p.roca((0, -3.6, 9.7), 2.3, escala=(1.7, 1, .7), ruido=.3, sub=2, mat="roca")
    K.cascotes(p, -6.6, 1.4, 1.2, .9, 9, r=(.12, .4))
    K.cascotes(p, 6.6, 1.3, 1.2, .9, 9, r=(.12, .4))
    p.marca("luz_portal", (0, -2.0, 3.2))
    p.marca("spot_umbral", (0, 1.6, 0))
    return p, dict(musgo=.5, ao_dist=1.6)


# ------------------------------------------------------------------ menhir
@pieza
def menhir():
    p = Pieza("menhir", 31)
    cont = [(-.5, -.25), (.46, -.25), (.4, 1.2), (.34, 2.55), (.06, 3.15), (-.3, 2.8), (-.42, 1.5)]
    trazo = [[(0, .5), (0, 2.45)]]
    for i, z in enumerate((.75, 1.3, 1.85)):
        s = 1 if i % 2 else -1
        trazo += [[(0, z), (s * .18, z + .16), (s * .18, z + .34)]]
    for frente in (1, -1):
        M = (R(0) if frente > 0 else R(PI)) @ T(0, .22, 0) @ R(PI, "Z") @ R(PI / 2, "X")
        p.grabar(1, 1, trazo +
                 [[(x, y + 2.68) for x, y in l] for l in K.runas(1, -.15, .15, .26, p.rng)],
                 M, grosor=.23, ancho_t=.028, prof=.022, contorno=cont, mat="roca", mat_fondo="cristal_arcano")
    for i in range(7):
        a = i * .9 + p.rng.random() * .4
        p.roca((.55 * math.cos(a), .4 * math.sin(a), .06), p.rng.uniform(.12, .26), escala=(1.2, 1, .7), mat="roca")
    p.col_caja((0, 0, 1.4), (.85, .45, 2.8))
    p.marca("luz_runa", (0, .5, 1.6))
    return p, dict(musgo=1.0)


def ver(png, nombre, vista=(.55, 1.0, .35)):
    kit.reset()
    o = C.traer("ruinas", nombre)
    kit.persona((o.dimensions.x / 2 + .4, o.dimensions.y / 2, 0))
    C.atardecer(png, objs=[o], res=(1000, 800), muestras=40, vista=vista, lente=55,
                luces=[((0, .9, 2.3), "ff3fc0", 60)] if nombre == "santuario" else ())


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--ver"]:
        ver(a[1], a[2], tuple(float(v) for v in a[3:6]) if len(a) > 5 else (.55, 1.0, .35))
    else:
        C.correr(PIEZAS, a, "ruinas")
