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
