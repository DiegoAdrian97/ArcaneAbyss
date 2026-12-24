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


# ------------------------------------------------------------------ muros, arco, columnas
def mordida(rng, base, amp, paso=1.0):
    """Borde superior roto: hueco(x, z) por encima de una línea dentada."""
    alt = [base + rng.uniform(-amp, amp) for _ in range(40)]
    return lambda x, z: z > alt[int((x + 20) / paso) % 40]


def ruina(p, x0, x1, z0, z1, esp, hueco, M=None, prof=.04, **kw):
    """muro_bloques con vanos o borde roto: el alma se retira un bloque del borde para que no asome."""
    p.muro_bloques(x0, x1, z0, z1, esp, hueco=hueco, M=M, prof=prof, nucleo=False, **kw)
    cerca = lambda x, z: any(hueco(x + dx, z + dz) for dx, dz in ((0, 0), (-.55, 0), (.55, 0), (0, .55), (0, -.3)))
    p.nucleo(x0 + .05, x1 - .05, z0, z1, esp - 2 * (prof + .06), cerca, M=M, paso=.3)


def muro_roto(p, nombre_alto, amp, hueco=None, x0=-2.0, x1=2.0):
    corte = mordida(p.rng, nombre_alto, amp, .8)
    h = (lambda x, z: corte(x, z) or hueco(x, z)) if hueco else corte
    ruina(p, x0, x1, 0, nombre_alto + amp, .6, h, hilada=.44, largo=(.55, 1.1), prof=.05, rajas=.12, astillas=.6)


@pieza
def muro_a():
    p = Pieza("muro_a", 41)
    muro_roto(p, 2.9, .45)
    p.caja((0, 0, .2), (4.0, .76, .4), bisel=.06, astillas=.8)
    K.cascotes(p, .6, .7, 1.2, .3, 9)
    p.col_caja((0, 0, 1.35), (4, .6, 2.7))
    return p, dict(musgo=1.2)


@pieza
def muro_b():
    p = Pieza("muro_b", 43)
    vano = lambda x, z: abs(x - .5) < .55 and .9 < z < .9 + kit.arco_apuntado(x - .5, .55, 1.2)
    corte = lambda x, z: z > 1.0 + 2.2 * max(0.0, min(1.0, (1.4 - x) / 2.6)) + .2 * math.sin(x * 7)
    ruina(p, -2, 2, 0, 3.3, .6, lambda x, z: vano(x, z) or corte(x, z), hilada=.44, largo=(.5, 1.0),
          prof=.05, rajas=.15, astillas=.6)
    p.caja((.5, 0, .84), (1.35, .78, .14), bisel=.03, mat="losa")
    p.col_caja((-1.15, 0, 1.45), (1.7, .6, 2.9))
    p.col_caja((.85, 0, .5), (2.3, .6, 1.0))
    K.cascotes(p, 1.3, .7, .9, .45, 14, alto=.2)
    return p, dict(musgo=1.2)


@pieza
def arco():
    p = Pieza("arco", 45)
    semi, z_arr, flecha = 1.5, 3.0, 1.9
    for s in (-1, 1):
        cx = s * 1.95
        p.muro_bloques(cx - .45, cx + .45, 0, z_arr, .8, hilada=.5, largo=(.9, 1.0), prof=.02, astillas=.6)
        p.caja((cx, 0, .2), (1.15, 1.05, .4), bisel=.07, astillas=.8)
        p.caja((cx, 0, z_arr - .08), (1.08, 1.0, .22), bisel=.05)
        p.col_caja((cx, 0, z_arr / 2), (.9, .8, z_arr))
    p.dovelas(0, z_arr, semi, flecha, .55, .75, n=13, salto=(11,))
    corte = mordida(p.rng, 5.3, .5, .7)
    fuera = lambda x, z: (abs(x) < semi + .55 and z - z_arr < kit.arco_apuntado(x, semi + .55, flecha + .63)) \
        or corte(x, z) or x > 1.4 + (5.6 - z) * .5
    ruina(p, -2.4, 2.4, z_arr, 5.8, .6, fuera, hilada=.45, largo=(.5, 1.0))
    p.col_caja((-1.9, 0, 4.0), (1.0, .7, 2.0))
    K.cascotes(p, 2.2, .7, .8, .5, 10)
    return p, dict(musgo=1.1)


def basa(p, x=0.0, y=0.0):
    p.caja((x, y, .17), (1.35, 1.35, .34), bisel=.06, astillas=.8, desorden=.01)
    p.torno([(.66, .34), (.7, .46), (.58, .54), (.52, .64)], seg=16, M=T(x, y, 0))


def tambor(p, z0, z1, r, M=None):
    p.torno([(r - .04, z0 + .012), (r, z0 + .05), (r * .985, z1 - .05), (r - .05, z1 - .012)], seg=20,
            estrias=10, prof=.04, M=M, jit=.006)


@pieza
def columna_a():
    p = Pieza("columna_a", 47)
    basa(p)
    z = .64
    for i in range(4):
        tambor(p, z, z + .86, .5 - .015 * i, T(p.rng.uniform(-.02, .02), p.rng.uniform(-.02, .02), 0)
               @ R(p.rng.random()))
        z += .86
    p.torno([(.45, z), (.5, z + .08), (.68, z + .3)], seg=8, M=R(PI / 8))
    p.caja((0, 0, z + .45), (1.4, 1.4, .3), bisel=.06, astillas=.9)
    p.col_caja((0, 0, 2.4), (.95, .95, 4.8))
    return p, {}


@pieza
def columna_b():
    p = Pieza("columna_b", 49)
    basa(p)
    tambor(p, .64, 1.5, .5)
    tambor(p, 1.5, 2.2, .485, R(.6))
    for i in range(7):  # quiebre dentado
        a = i * .9
        x, y = .26 * math.cos(a), .26 * math.sin(a)
        p.torno([(.2, 2.16), (.16, 2.3), (.02, 2.35 + p.rng.random() * .5 * (i < 4))], seg=5, M=T(x, y, 0))
    K.cascotes(p, .5, .6, .8, .6, 9)
    p.col_caja((0, 0, 1.2), (.95, .95, 2.4))
    return p, dict(musgo=1.2)


@pieza
def columna_caida():
    p = Pieza("columna_caida", 51)
    x = -2.6
    for i, (largo, giro, dy) in enumerate(((1.2, .03, 0), (1.0, -.1, .08), (.9, .22, -.1), (.8, -.35, .35))):
        M = T(x, dy, .43 - .05 * (i == 3)) @ R(giro) @ R(PI / 2, "Y")
        tambor(p, 0, largo, .48, M)
        p.col_caja((x + largo / 2, dy, .42), (largo, .9, .84))
        x += largo + .12 + .12 * i
    basa(p, -3.55, .05)
    p.col_caja((-3.55, .05, .3), (1.3, 1.3, .6))
    p.caja((x + .2, .5, .2), (1.3, 1.3, .3), bisel=.06, astillas=.9, M=R(.05, "Y"))
    K.cascotes(p, .5, .3, 2.6, .9, 16)
    return p, dict(musgo=1.3)


# ------------------------------------------------------------------ torre
@pieza
def torre():
    """6×6 m, ~14 m. Puerta al frente; 7 tramos de escalera adentro hasta el mirador (z = 11.2)."""
    p = Pieza("torre", 53)
    sube, piso = 1.6, 11.2
    for k in range(4):
        M = R(-k * PI / 2) @ T(0, 2.7, 0)
        ancho = 3.0 if k % 2 == 0 else 2.4
        corte = mordida(p.rng, (13.2, 12.5, 13.6, 12.4)[k], .7, .75)

        def hueco(x, z, corte=corte):
            vent = any(abs(x - vx) < .3 and vz < z < vz + 1.1 for vx, vz in ((.6, 3.4), (-.7, 7.3)))
            almena = z > piso + 1.0 and abs(abs(x) - 1.0) < .35 and z < piso + 2.2
            return vent or almena or corte(x, z)
        # el vano de la puerta se arma por tramos para que quede limpio
        tramos = ((-3, -2.4, 0), (-2.4, -1.1, 2.45), (-1.1, 3, 0)) if k == 0 else ((-ancho, ancho, 0),)
        for x0, x1, z0 in tramos:
            ruina(p, x0, x1, z0, 14.2, .6, hueco, hilada=.58, largo=(.7, 1.4), M=M, rajas=.06)
        # colisión del muro (maciza salvo el vano de la puerta)
        if k == 0:
            p.col_caja((.95, 0, 6.1), (4.1, .6, 12.2), M=M)
            p.col_caja((-2.7, 0, 6.1), (.6, .6, 12.2), M=M)
            p.col_caja((-1.75, 0, 7.35), (1.3, .6, 9.7), M=M)
            p.caja((-1.75, 0, 2.55), (1.7, .75, .3), bisel=.04, M=M)
        else:
            p.col_caja((0, 0, 6.1), (ancho * 2, .6, 12.2), M=M)
    for sx in (-1, 1):  # contrafuertes
        for sy in (-1, 1):
            for z0, z1, a in ((0, 3.5, 1.1), (3.5, 7.0, .85)):
                p.caja((sx * 2.95, sy * 2.95, (z0 + z1) / 2), (a, a, z1 - z0), bisel=.12, astillas=.6)
    for s in range(7):
        M = R(-s * PI / 2)
        z0, n = sube * s, 8
        for i in range(n):
            x = -1.2 + 2.4 * (i + .5) / n
            z = z0 + sube * (i + 1) / n
            p.bloque((x, 1.8, z - .14), (2.4 / n + .02, 1.16, .28), bisel=.025, mat="losa", M=M)
        p.bloque((1.8, 1.8, z0 + sube - .14), (1.19, 1.19, .28), bisel=.03, mat="losa", M=M)
        p.col_caja((1.8, 1.8, z0 + sube - .12), (1.2, 1.2, .24), M=M)
        # rampa de colisión bajo los peldaños
        p.col_convexa([M @ Vector((x, y, z)) for y in (1.2, 2.4) for x, z in
                       ((-1.2, z0), (1.2, z0 + sube), (-1.2, z0 - .25), (1.2, z0 + sube - .25))])
    for x0, x1, y0, y1 in ((-2.4, 1.2, -1.2, 2.4), (-2.4, -1.2, -2.4, -1.2)):  # mirador
        for i in range(round((x1 - x0) / .4)):
            p.caja((x0 + .4 * (i + .5), (y0 + y1) / 2, piso - .06), (.385, y1 - y0, .11), bisel=.012,
                   mat="madera_tabla", uv_dir=(0, 1, 0))
        p.col_caja(((x0 + x1) / 2, (y0 + y1) / 2, piso - .1), (x1 - x0, y1 - y0, .2))
    for y in (-1.0, .4, 1.8):
        C.tabla(p, (-2.6, y, piso - .24), (1.2, y, piso - .24), .18, .22)
    K.cascotes(p, 3.6, 1.5, 1.0, 2.0, 18, r=(.12, .4))
    K.cascotes(p, -.3, -.3, .7, .7, 8)
    p.marca("spot_mirador", (-.5, 0, piso))
    p.marca("luz_entrada", (-.5, .5, 2.2))
    return p, dict(musgo=.9)


# ------------------------------------------------------------------ escalinata, altar, piso, tumbas
@pieza
def escalinata():
    """6 m de ancho, sube 1.6 m hacia -Y (atrás)."""
    p = Pieza("escalinata", 55)
    n, h, huella = 8, .2, .4
    C.escalones(p, 0, -1.6, n, 5.0, huella, h)
    for s in (-1, 1):
        for i in range(4):
            y, z = -1.6 + .8 * i + .4, 2.0 - .4 * i
            p.bloque((s * 2.85, y, z / 2), (.66, .78, z), bisel=.06, astillas=.7)
            p.bloque((s * 2.85, y, z + .07), (.8, .84, .14), bisel=.04)
        p.col_convexa([(s * 2.85 + dx, y, z) for dx in (-.4, .4) for y, z in
                       ((-1.6, 0), (1.6, 0), (-1.6, 2.1), (1.6, .9))])
    return p, {}


@pieza
def altar_antiguo():
    p = Pieza("altar_antiguo", 57)
    losas_radiales(p, .01, 1.0, 0, .18, 6)
    losas_radiales(p, 1.0, 1.7, 0, .12, 14, faltan=.1)
    for s in (-1, 1):
        p.bloque((s * .75, 0, .55), (.45, .85, .78), bisel=.06, astillas=.6)
    p.bloque((0, 0, 1.05), (2.3, 1.15, .26), bisel=.07, astillas=.7, mat="piedra_tallada")
    p.grabar(1.9, .24, K.runas(8, -.85, .85, .15, p.rng), K.cara(0, .6, 1.05), grosor=.05, ancho_t=.022,
             mat_fondo="cristal_arcano")
    p.torno([(.1, 1.18), (.22, 1.22), (.34, 1.38), (.29, 1.38), (.18, 1.28), (.01, 1.27)], seg=14, mat="bronce",
            tapas=False)
    for x, y in ((-.8, .2), (-.65, -.3), (.82, -.15)):
        K.vela(p, x, y, 1.18, p.rng.uniform(.1, .22), .035)
    p.col_caja((0, 0, .6), (2.3, 1.15, 1.2))
    p.col_convexa([(1.7 * math.cos(i * PI / 6), 1.7 * math.sin(i * PI / 6), z) for i in range(12) for z in (0, .12)])
    p.marca("luz_altar", (0, 0, 1.7))
    return p, dict(musgo=.8)


@pieza
def piso_circular():
    p = Pieza("piso_circular", 59)
    losas_radiales(p, .01, 1.0, -.1, .08, 7)
    corona_runas(p, 1.0, 1.55, .08, 10)
    losas_radiales(p, 1.0, 1.55, -.1, .03, 10)
    losas_radiales(p, 1.55, 2.6, -.1, .08, 18, faltan=.04)
    losas_radiales(p, 2.6, 3.7, -.1, .075, 24, giro=.13, faltan=.08)
    losas_radiales(p, 3.7, 4.0, -.1, .14, 30, mat="piedra_tallada", faltan=.15)
    losas_radiales(p, 4.0, 4.9, -.1, .05, 26, giro=.07, faltan=.35)
    p.col_convexa([(4.9 * math.cos(i * PI / 8), 4.9 * math.sin(i * PI / 8), z) for i in range(16) for z in (-.1, .07)])
    return p, dict(musgo=1.3)


@pieza
def tumba_a():
    p = Pieza("tumba_a", 61)
    M = T(0, -.8, 0) @ R(-.09, "X") @ R(.06, "Y")
    cont = [(-.42, -.6), (.42, -.6), (.42, .35), (.24, .6), (0, .72), (-.24, .6), (-.42, .35)]
    runa = [[(0, -.05), (0, .5)], [(-.18, .34), (.18, .34)]] + K.runas(4, -.3, .3, .14, p.rng)
    runa[2:] = [[(x, y - .22) for x, y in l] for l in runa[2:]]
    p.grabar(1, 1, runa, M @ T(0, .09, .6) @ R(PI) @ R(PI / 2, "X"), grosor=.18, ancho_t=.028,
             contorno=cont, mat="piedra_tallada")
    p.caja((0, -.82, .07), (1.1, .42, .16), bisel=.05, astillas=.9)
    for i in range(4):
        p.bloque((p.rng.uniform(-.05, .05), -.3 + i * .42, .05), (.8 - .03 * i, .4, .12), bisel=.035,
                 desorden=.04, astillas=.8, mat="losa")
    for s in (-1, 1):
        for i in range(6):
            p.roca((s * .5, -.5 + i * .34, .05), p.rng.uniform(.08, .15), escala=(1, 1.3, .7))
    p.col_caja((0, -.8, .65), (.9, .25, 1.3))
    return p, dict(musgo=1.4)


@pieza
def tumba_b():
    p = Pieza("tumba_b", 63)
    p.caja((0, 0, .1), (1.45, 2.5, .2), bisel=.05, astillas=.8)
    for s in (-1, 1):
        p.bloque((s * .48, 0, .52), (.18, 2.1, .66), bisel=.035, astillas=.5)
        p.bloque((0, s * .99, .52), (.8, .16, .66), bisel=.03, astillas=.5)
        for y in (-.55, .55):
            p.caja((s * .6, y, .52), (.07, .22, .62), bisel=.02)
    p.caja((0, 0, .26), (.8, 1.8, .1), bisel=0, mat=kit.MORTERO, ao=.3)
    M = T(.2, .08, .93) @ R(.13) @ R(.05, "Y")
    p.prisma([(-.66, -.09), (.66, -.09), (.66, .03), (.4, .12), (-.4, .12), (-.66, .03)], -1.18, 1.18, bisel=.035, M=M)
    p.grabar(.5, 1.5, [[(0, -.65), (0, .65)], [(-.18, .3), (.18, .3)]], M @ T(0, 0, .15), grosor=.04,
             ancho_t=.035)
    p.col_caja((0, 0, .55), (1.3, 2.35, 1.1))
    K.cascotes(p, -.9, .8, .4, .7, 6)
    return p, dict(musgo=1.0)


# ------------------------------------------------------------------ marco de la fractura
@pieza
def fractura_marco():
    """Aro de piedra desgarrado, ~6.5 m; se atraviesa por el medio."""
    p = Pieza("fractura_marco", 65)
    hz, n = 2.7, 18
    for i in range(n):
        a = -PI / 2 + i * math.tau / n
        b = a + math.tau / n - .03
        if i in (6, 13):
            continue
        r0 = 2.35 + p.rng.uniform(-.2, .15)
        r1 = 3.15 + p.rng.uniform(-.2, .3)
        d = p.rng.uniform(-.25, .25) * (i > 1 and i < n - 1)
        poli = [(r * math.cos(t), hz + r * math.sin(t)) for r, t in
                ((r0, a), (r0 - .12, (a + b) / 2), (r0, b), (r1, b), (r1 + .12, (a * 2 + b) / 3), (r1, a))]
        p.prisma(poli, d - .34, d + .34, bisel=.07, jit=.05)
        m = (a + b) / 2
        # filo encendido del desgarro
        p.tubo([((r0 - .1) * math.cos(t), d + p.rng.uniform(-.1, .1), hz + (r0 - .1) * math.sin(t))
                for t in (a + .02, m, b - .02)], [.02, .05, .015], seg=4, mat="cristal_arcano")
        if i % 3 == 1:
            p.torno([(.16, 0), (.09, .3), (.005, .8)], seg=4, mat="cristal_arcano" if i % 2 else "obsidiana",
                    M=T((r0 - .05) * math.cos(m), d, hz + (r0 - .05) * math.sin(m)) @ R(-PI / 2 - m, "Y"))
        z = hz + (r0 + .4) * math.sin(m)
        if z > 0:
            p.col_caja(((r0 + .4) * math.cos(m), d, z), (.9, .65, .9))
    for i in (6, 13, 4, 9):  # esquirlas arrancadas que flotan
        a = -PI / 2 + (i + .5) * math.tau / n
        for j in range(3):
            r = 3.0 + j * .55 + p.rng.random() * .3
            p.roca((r * math.cos(a + j * .1), p.rng.uniform(-.5, .5), hz + r * math.sin(a + j * .1)),
                   .3 - j * .07, escala=(1, .7, 1.2), ruido=.45)
    pts = [(p.rng.uniform(-.28, .28) * math.sin(PI * i / 8), p.rng.uniform(-.06, .06), hz - 1.9 + i * .47)
           for i in range(9)]
    p.tubo(pts, [.01, .05, .09, .16, .12, .17, .08, .05, .008], seg=5, mat="emisivo_arcano")
    for i in (2, 4, 5):
        x, y, z = pts[i]
        p.tubo([(x, y, z), (x + (-1) ** i * .5, y, z + .25), (x + (-1) ** i * .95, y, z + .2)],
               [.035, .02, .004], seg=4, mat="emisivo_arcano")
    K.cascotes(p, 0, 0, 3.4, 1.1, 18, r=(.1, .3))
    p.marca("luz_fractura", (0, 0, hz))
    return p, dict(musgo=.4)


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
