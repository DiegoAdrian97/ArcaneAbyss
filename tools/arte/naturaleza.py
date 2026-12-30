"""Naturaleza → assets/models/nat/<nombre>.glb (mallas <nombre>_lod0/_lod1/_lod2 + colisiones).

    python tools/arte/naturaleza.py --atlas [sets]       pinta assets/textures/nat
    python tools/arte/naturaleza.py [nombres...]         exporta (todos si no se dice)
    python tools/arte/naturaleza.py --hoja out.png n...  hoja de contacto desde los GLB
    python tools/arte/naturaleza.py --vineta out.png     viñeta de bosque (Cycles)
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import kit  # noqa: E402
import nat  # noqa: E402
from kit import bpy, bmesh, np, Vector, Matrix, noise  # noqa: E402
from nat import Malla, UP, TAU  # noqa: E402

PI = math.pi
PIEZAS = {}


def pieza(nombre, fn=None, *a, **kw):
    PIEZAS[nombre] = lambda rng: fn(nombre, rng, *a, **kw)


def cuad(q):
    """Cuadrante q (0 arriba-izq) → (u0, v0, u1, v1), base de la carta abajo."""
    u, v = (q % 2) * .5, .5 - (q // 2) * .5
    return (u, v, u + .5, v + .5)


def tira(q):
    """Tira colgante del atlas enredadera (anclaje arriba)."""
    return (q * .25, 1.0, (q + 1) * .25, 0.0)


def rvec(rng, z=1.0):
    return Vector((rng.uniform(-1, 1), rng.uniform(-1, 1), rng.uniform(-1, 1) * z))


# ====================================================================== árboles


def crecer(rng, p, d, largo, r0, r1, n, torcido, tropismo, quiebre=0.0):
    p, d = Vector(p), Vector(d).normalized()
    pts, radios = [p], [r0]
    for i in range(n):
        d = (d + rvec(rng) * torcido + UP * tropismo).normalized()
        if quiebre and rng.random() < quiebre:
            d = (d + rvec(rng, .5) * .9).normalized()
        p = p + d * (largo / n)
        pts.append(p)
        radios.append(r0 + (r1 - r0) * ((i + 1) / n) ** .8)
    return pts, radios


def punto(rama, t):
    pts, radios = rama
    x = min(t, .999) * (len(pts) - 1)
    i = int(x)
    f = x - i
    return pts[i].lerp(pts[i + 1], f), radios[i] + (radios[i + 1] - radios[i]) * f, (pts[i + 1] - pts[i]).normalized()


def raices(rng, ramas, r, n=6, largo=(1.0, 1.7), alto=0.55):
    for i in range(n):
        a = TAU * i / n + rng.uniform(-.35, .35)
        d = Vector((math.cos(a), math.sin(a), 0))
        lat = UP.cross(d) * rng.uniform(-.3, .3)
        l = rng.uniform(*largo) * (r / .45)
        pts = [Vector((0, 0, alto * r / .45 + .15)), d * r * .9 + UP * alto * .55,
               d * l * .5 + lat * l * .5 + UP * rng.uniform(.06, .16), d * l * .8 + lat * l * .2 + UP * .02,
               d * l - UP * .18]
        ramas.append((pts, [r * .5, r * .48, r * .28, r * .17, r * .09]))


def piel(M, ramas, voxel, tris, semilla, corteza="corteza", relieve=0.045, musgo=1.0, estrias=0.17):
    """Funde las ramas gruesas en una sola piel con raíces, corteza desplazada, UV por rama y colores."""
    rmin = voxel * .95
    solidos, finas = [], []
    for k, (pts, radios) in enumerate(ramas):
        corte = next((i for i, r in enumerate(radios) if r < rmin), None)
        if corte is None:
            g = (pts, radios)
        else:
            g = (pts[:corte + 1], radios[:corte] + [rmin]) if corte else None
            finas.append((pts[max(0, corte - 1):], [min(r, rmin * 1.05) for r in radios[max(0, corte - 1):]]))
        if g and len(g[0]) > 1:
            fase = k * 1.7
            ruido = (lambda a, t, f=fase: 1 + estrias * math.sin(a * 5 + t * 7 + f) * max(0, 1 - t * .8)) \
                if estrias else None
            solidos.append((g, nat.tubo_cerrado(g[0], g[1], 14 if g[1][0] > .2 else 8, ruido)))
    me = nat.remallar([s for _, s in solidos], voxel)
    nor = nat.normales(me)
    off = Vector((semilla, semilla * .37, 0))
    for v, n in zip(me.vertices, nor):
        p = v.co
        q = Vector((p.x * 7, p.y * 7, p.z * 1.5)) + off
        surco = abs(noise.noise(q + Vector((noise.noise(p * 2.2) * 1.6, 0, 0))))
        v.co = p + n * (min(surco, .5) * relieve * 2.4 - relieve * .7 + noise.noise(p * 2.0 + off) * relieve * .6)
    for objetivo in tris:
        d = nat.decimar(me, objetivo)
        verts, caras = nat.arrays(d)
        uvs = nat.uv_por_ramas(verts, caras, [s for s, _ in solidos])
        yield verts, caras, uvs, nat.normales(d), finas


def poner_piel(M, datos, corteza, musgo, alto, finas_seg=4, con_finas=True):
    verts, caras, uvs, nor, finas = datos
    base = len(M.v)
    M.volcar(verts, caras, uvs, corteza, [(1, 0, 0, max(0, v.z / alto - .45) * .25) for v in verts])
    ids = range(base, len(M.v))
    M.musgo_arriba(ids, [n.z for n in nor], musgo, bajo=1.3)
    if con_finas:
        for pts, radios in finas:
            paso = 1 if finas_seg > 3 else 2
            p = pts[::paso] + ([pts[-1]] if (len(pts) - 1) % paso else [])
            r = radios[::paso] + ([radios[-1]] if (len(pts) - 1) % paso else [])
            if len(p) > 1:
                M.tubo(p, r, finas_seg, corteza, viento=(.05, .35), liso=True)
    return ids


def sombra_copa(ids_centro, radio, p):
    d = p - ids_centro
    x = math.sqrt((d.x / radio[0]) ** 2 + (d.y / radio[0]) ** 2 + (d.z / radio[1]) ** 2)
    arriba = max(0.0, min(1.0, .5 + d.z / radio[1] * .6))
    return .28 + .72 * max(0.0, min(1.0, (x - .25) / .75)) * (.55 + .45 * arriba) + .15 * arriba


def racimos(M, rng, puntos, n_cartas, tam, mat, centro, radio, nieve=0.0):
    """Cartas de hojas en volumen alrededor de cada punto de rama."""
    for i in range(n_cartas):
        p, dr = puntos[i % len(puntos)]
        afuera = (p - centro)
        afuera.z *= .6
        eje = (afuera.normalized() * .6 + dr * .3 + rvec(rng, .7) * .9 - UP * .15).normalized()
        nor = (UP * 1.1 + afuera.normalized() * .6 + rvec(rng) * .7)
        s = tam * rng.uniform(.75, 1.25)
        base = p + rvec(rng) * tam * .28 - eje * s * .3
        ini = len(M.v)
        M.carta(base, eje, nor, s * .95, s, cuad(rng.randrange(4)), mat, centro, curva=.12, pliegue=.14,
                viento=(.35, rng.uniform(.75, 1.0)), musgo=nieve)
        for k in range(ini, len(M.v)):
            c = M.col[k]
            M.col[k] = (min(1.0, sombra_copa(centro, radio, M.v[k]) * rng.uniform(.95, 1.05)), c[1], c[2], c[3])


def colgajos(M, rng, ramas, n, largo, ancho, centro, desde=.25, q=(2, 3)):
    for i in range(n):
        rama = ramas[i % len(ramas)]
        p, r, _ = punto(rama, rng.uniform(desde, .97))
        l = rng.uniform(*largo)
        l = min(l, max(.3, p.z - .25))
        a = rng.random() * TAU
        nor = Vector((math.cos(a), math.sin(a), 0))
        M.carta(p - UP * r * .5, (rvec(rng, 0) * .12 - UP), nor, ancho * rng.uniform(.7, 1.2), l,
                tira(rng.choice(q)), "enredadera", centro, curva=.04, pliegue=.18, segs=2,
                viento=(.05, .75), ao=rng.uniform(.6, .95))


def montar(nombre, mallas, cols, impost=True):
    """mallas: [lod0, lod1(, lod2)] como Malla."""
    objs = [m.objeto(None) for m in mallas]
    for o, s in zip(objs, ("_lod0", "_lod1", "_lod2")):
        o.name = o.data.name = nombre + s
    if impost:
        objs.append(nat.impostor(nombre, objs[0], mallas[0]))
    for i, c in enumerate(cols):
        objs.append(c(i))
    return objs


def col_tronco(tronco, r, alto=3.0):
    p0, _, _ = punto(tronco, 0.0)
    p1, _, _ = punto(tronco, min(.9, alto / max(.1, tronco[0][-1].z)))

    def f(i):
        pts = []
        for c, rr, z in ((p0, r * 1.15, 0.0), (p1, r * .8, min(alto, tronco[0][-1].z))):
            pts += [(c.x + rr * math.cos(TAU * k / 8), c.y + rr * math.sin(TAU * k / 8), z) for k in range(8)]
        return nat.convexa(f"col{i}", pts)
    return f


def latifoliado(nombre, rng, H=5.2, r=.46, n_limbos=6, largo_limbo=3.4, inclina=.16, tam=1.05, hojas="hojas",
                corteza="corteza", cartas=(470, 105), musgos=26, pantano=False, desde=.5, subida=.25, perfil=None,
                doble=False, zancos=(9, .8, 1.9), madera=(3000, 400)):
    """Roble/árbol de pantano retorcido: copa en pisos, brazos gruesos, raíces y musgo colgante.
    desde = altura (0-1) de la primera rama; subida = cuánto trepan; perfil(0-1) = largo de rama por altura;
    doble = dos troncos; zancos = (raíces aéreas, altura mínima, máxima)."""
    tronco = crecer(rng, (0, 0, -.15), (inclina * rng.choice((-1, 1)), inclina * .4, 1), H, r, r * .5, 9, .17, .09, .12)
    pts, radios = tronco
    radios = [x * (1 + .75 * math.exp(-max(0, pts[i].z) / .42)) for i, x in enumerate(radios)]
    tronco = (pts, radios)
    ramas = [tronco]
    troncos = [tronco]
    if doble:
        lado = Vector((-tronco[0][-1].x, -tronco[0][-1].y, 0))
        lado = lado.normalized() if lado.length > .1 else Vector((1, 0, 0))
        p0, rr, _ = punto(tronco, .12)
        troncos.append(crecer(rng, p0, lado * .42 + UP, H * .86, rr * .72, r * .4, 8, .13, .07, .1))
        ramas.append(troncos[1])
    if pantano:
        for i in range(zancos[0]):
            a = TAU * i / zancos[0] + rng.uniform(-.25, .25)
            d = Vector((math.cos(a), math.sin(a), 0))
            z = rng.uniform(*zancos[1:])
            p0, rr, _ = punto(tronco, z / H)
            l = rng.uniform(1.0, 1.9) * (.6 + z / 3)
            ramas.append(([p0, p0 + d * l * .45 + UP * .15, p0 + d * l * .85 - UP * z * .45,
                           Vector((p0.x + d.x * l, p0.y + d.y * l, -.2))],
                          [rr * .34, rr * .24, rr * .2, rr * .17]))
    else:
        raices(rng, ramas, r, 6)
    limbos, ramitas = [], []
    a0 = rng.random() * TAU
    for i in range(n_limbos):
        t = desde + (1 - desde) * i / (n_limbos - 1)
        p, rr, dt = punto(troncos[i % len(troncos)], t)
        a = a0 + i * 2.4 + rng.uniform(-.3, .3)
        arriba = subida + .9 * (i / n_limbos) ** 2
        d = Vector((math.cos(a), math.sin(a), arriba))
        l = largo_limbo * (perfil(i / n_limbos) if perfil else 1.05 - .3 * i / n_limbos) * rng.uniform(.8, 1.15)
        rama = crecer(rng, p, d, l, rr * .68, .05, 7, .24, rng.uniform(-.03, .09), .18)
        limbos.append(rama)
        for j in range(3):
            tt = .3 + .25 * j + rng.uniform(-.06, .1)
            q, qr, qd = punto(rama, tt)
            lado = qd.cross(UP).normalized() * (1 if j % 2 else -1)
            sub = crecer(rng, q, lado * .9 + qd * .5 + UP * rng.uniform(-.1, .7), l * rng.uniform(.28, .45),
                         qr * .6, .022, 4, .3, .05)
            ramitas.append(sub)
    copa = crecer(rng, tronco[0][-1], (rng.uniform(-.4, .4), rng.uniform(-.4, .4), 1), largo_limbo * .7,
                  tronco[1][-1], .05, 6, .28, .05, .2)
    limbos.append(copa)
    ramas += limbos + ramitas
    puntos = []
    for g in ramitas:
        for t in (.98, .62):
            p, _, d = punto(g, t)
            puntos.append((p, d))
    for g in limbos:
        p, _, d = punto(g, .99)
        puntos += [(p, d), (p, d)]
    zs = sorted(p.z for p, _ in puntos)
    cx = sum((p for p, _ in puntos), Vector()) / len(puntos)
    centro = Vector((cx.x, cx.y, cx.z - .4))
    radio = (max((Vector((p.x - cx.x, p.y - cx.y))).length for p, _ in puntos) + .4, (zs[-1] - zs[0]) / 2 + .7)
    alto = zs[-1] + 1
    rng.shuffle(puntos)

    lods = []
    pieles = piel(None, ramas, .055, madera, rng.randrange(1000))
    for lod, datos in enumerate(pieles):
        M = Malla(nombre)
        ids = poner_piel(M, datos, corteza, .9, alto, 4 if lod == 0 else 3, True)
        M.hornear(range(len(M.v)), dist=1.4, n=12)
        racimos(M, rng, puntos, cartas[lod], tam * (1 if lod == 0 else 1.75), hojas, centro, radio)
        colgajos(M, rng, limbos, musgos if lod == 0 else musgos // 3, (.7, 2.3), .5 if lod == 0 else .8, centro)
        lods.append(M)
    return montar(nombre, lods, [col_tronco(tronco, r * 1.05)])


def conifera(nombre, rng, H=11.0, r=.36, z0=2.0, largo=3.0, hojas="agujas", cartas_por=7, nieve=0.0, caida=.32,
             musgos=16, niveles=22, bandera=0.0, bota=.8):
    """bandera = 0-1: el viento peinó las ramas hacia un lado y dobló el tronco; bota = ensanche de la base."""
    tronco = crecer(rng, (0, 0, -.15), (.05 + bandera * .3, .04, 1), H, r, .03, 11, .06, .12)
    pts, radios = tronco
    tronco = (pts, [x * (1 + bota * math.exp(-max(0, pts[i].z) / .4)) for i, x in enumerate(radios)])
    ramas = [tronco]
    raices(rng, ramas, r, 5, (.9, 1.4), .5)
    secas = []
    for i in range(7):  # muñones secos bajo la copa
        p, rr, _ = punto(tronco, rng.uniform(.08, z0 / H + .05))
        a = rng.random() * TAU
        secas.append(crecer(rng, p, (math.cos(a), math.sin(a), rng.uniform(-.2, .2)), rng.uniform(.4, 1.0),
                            rr * .22, .012, 3, .3, -.08))
    brazos = []
    for k in range(niveles):
        t = k / (niveles - 1)
        z = z0 + (H - z0 - .5) * t ** .92
        l = largo * (1 - t) ** .8 + .55
        n = cartas_por if t < .8 else cartas_por - 1
        a0 = k * 1.9 + rng.random()
        for j in range(n):
            a = a0 + TAU * j / n + rng.uniform(-.3, .3)
            brazos.append((z + rng.uniform(-.22, .22), a, l * rng.uniform(.72, 1.18) * (1 + bandera * math.cos(a)), t))
    centro_de = lambda z: punto(tronco, max(0, min(1, (z + .15) / H)))[0]
    lods = []
    pieles = piel(None, ramas, .05, (1500, 260), rng.randrange(1000), relieve=.035, estrias=.1)
    for lod, datos in enumerate(pieles):
        M = Malla(nombre)
        rl = random.Random(f"{nombre}{lod}")
        poner_piel(M, datos, "corteza", .7, H, 3, False)
        for pts_, rad in secas if lod == 0 else secas[::3]:
            M.tubo(pts_, rad, 4, "corteza", liso=True)
        M.hornear(range(len(M.v)), dist=1.0, n=10)
        sel = brazos if lod == 0 else [b for i, b in enumerate(brazos) if i % 5 in (0, 2)]
        for z, a, l, t in sel:
            c = centro_de(z)
            d = Vector((math.cos(a), math.sin(a), -caida + t * .5 + rl.uniform(-.14, .14)))
            esc = 1.0 if lod == 0 else 1.4
            sombra = .45 + .55 * min(1, t * .8 + rl.uniform(.1, .45))
            M.carta(c + d.normalized() * .08, d, UP + rvec(rl) * .25, l * .92 * esc, l * 1.02 * (1 if lod == 0 else 1.1),
                    cuad(rl.randrange(4)), hojas, c - UP * .6, curva=.17, pliegue=-.0 + .1, segs=3 if lod == 0 else 1,
                    viento=(.05, .7), ao=sombra, ao_base=.45, musgo=nieve)
            if lod == 0 and rl.random() < .5:  # segunda capa caída: da espesor visto de costado
                M.carta(c + d.normalized() * l * .25 - UP * .05, d - UP * .55, UP + d, l * .55, l * .6,
                        cuad(rl.randrange(4)), hojas, c, curva=.1, segs=1, viento=(.2, .8), ao=sombra * .8,
                        musgo=nieve)
        punta = tronco[0][-1]
        for i in range(5):
            a = TAU * i / 5
            M.carta(punta - UP * .9, (math.cos(a) * .25, math.sin(a) * .25, 1), (math.cos(a), math.sin(a), .2),
                    .65, 1.35, cuad(rl.randrange(4)), hojas, punta - UP, segs=1, viento=(.4, 1), musgo=nieve)
        if musgos:
            for i in range(musgos if lod == 0 else musgos // 3):
                z, a, l, t = brazos[rl.randrange(len(brazos) // 2)]
                c = centro_de(z)
                d = Vector((math.cos(a), math.sin(a), -caida))
                M.carta(c + d * l * rl.uniform(.35, .9) * .9, -UP + rvec(rl, 0) * .1, d, rl.uniform(.3, .5),
                        rl.uniform(.6, 1.5), tira(rl.choice((2, 3))), "enredadera", c, curva=.03, segs=1,
                        viento=(.1, .8), ao=.7)
        lods.append(M)
    return montar(nombre, lods, [col_tronco(tronco, r * 1.1)])


def muerto(nombre, rng, H=5.6, r=.42, inclina=.22, n_ramas=6):
    """Árbol seco: tronco partido y ramas en garra."""
    tronco = crecer(rng, (0, 0, -.15), (inclina, -inclina * .3, 1), H, r, r * .34, 10, .2, .11, .22)
    pts, radios = tronco
    tronco = (pts, [x * (1 + .85 * math.exp(-max(0, pts[i].z) / .45)) for i, x in enumerate(radios)])
    ramas = [tronco]
    raices(rng, ramas, r, 6, (1.2, 2.0), .6)
    a0 = rng.random() * TAU
    garras = []
    for i in range(n_ramas):
        t = .42 + .58 * i / 5
        p, rr, _ = punto(tronco, t)
        a = a0 + i * 2.5
        d = Vector((math.cos(a), math.sin(a), rng.uniform(.15, .9)))
        rama = crecer(rng, p, d, rng.uniform(1.8, 3.3) * (1.1 - .35 * t), rr * .65, .035, 7, .3, .08, .3)
        ramas.append(rama)
        for j in range(3):
            q, qr, qd = punto(rama, .35 + .24 * j)
            sub = crecer(rng, q, qd * .4 + rvec(rng) * .8 + UP * .4, rng.uniform(.6, 1.4), qr * .7, .012, 5, .3,
                         -.05, .3)
            ramas.append(sub)
            garras.append(sub)
    # dedos finales que se curvan hacia abajo
    for g in garras:
        p, rr, d = punto(g, .7)
        ramas.append(crecer(rng, p, d + rvec(rng) * .9, rng.uniform(.3, .65), .028, .006, 3, .15, -.3))
    lods = []
    pieles = piel(None, ramas, .05, (3400, 620), rng.randrange(1000), relieve=.055, estrias=.24)
    for lod, datos in enumerate(pieles):
        M = Malla(nombre)
        finas = datos[4] if lod == 0 else datos[4][::2]
        poner_piel(M, (*datos[:4], finas), "corteza_muerta", .35, H + 1.5, 4 if lod == 0 else 3, True)
        M.hornear(range(len(M.v)), dist=1.0, n=12)
        lods.append(M)
    return montar(nombre, lods, [col_tronco(tronco, r * 1.05)])


pieza("arbol_bosque_a", latifoliado)
pieza("arbol_bosque_b", conifera)
pieza("arbol_bosque_c", latifoliado, H=4.2, r=.36, n_limbos=5, largo_limbo=2.8, inclina=.34, tam=.95,
      hojas="hojas_oscuras", cartas=(440, 100), musgos=14)
pieza("arbol_otono", latifoliado, H=5.4, r=.42, n_limbos=6, largo_limbo=3.1, inclina=.12, hojas="hojas_otono", musgos=6)
pieza("arbol_dorado", latifoliado, H=7.6, r=.24, n_limbos=8, largo_limbo=1.9, inclina=.07, tam=.85, hojas="hojas_doradas", musgos=0)
pieza("sauce", latifoliado, H=4.6, r=.5, n_limbos=7, largo_limbo=3.7, inclina=.2, tam=1.15, hojas="hojas_sauce", musgos=150)
pieza("cerezo", latifoliado, H=3.6, r=.3, n_limbos=6, largo_limbo=2.7, inclina=.26, tam=.8, hojas="hojas_flor", musgos=0)
pieza("pino_a", conifera, H=15.0, r=.42, z0=4.0, largo=2.9, musgos=8)
pieza("pino_b", conifera, H=8.0, r=.26, z0=.9, largo=2.5, musgos=0)
pieza("arbol_muerto_a", muerto)
pieza("arbol_muerto_b", muerto, H=4.4, r=.5, inclina=.42)
pieza("arbol_pantano_a", latifoliado, H=5.6, r=.44, n_limbos=6, largo_limbo=3.0, hojas="hojas_pantano",
      cartas=(330, 95), musgos=70, pantano=True)
pieza("arbol_pantano_b", latifoliado, H=4.3, r=.38, n_limbos=5, largo_limbo=3.3, inclina=.32,
      hojas="hojas_pantano", cartas=(270, 85), musgos=55, pantano=True)
pieza("pino_nevado_a", conifera, H=10.0, hojas="agujas_nevadas", nieve=.8, caida=.45, musgos=0)
pieza("pino_nevado_b", conifera, H=7.0, r=.28, z0=1.2, largo=2.4, hojas="agujas_nevadas", nieve=.8, caida=.4,
      musgos=0)

# ---- bosque: que no sean siempre los mismos tres
pieza("arbol_abedul", latifoliado, H=8.4, r=.17, n_limbos=12, largo_limbo=1.8, inclina=.06, tam=.8, hojas="hojas_abedul",
      corteza="corteza_abedul", cartas=(340, 85), musgos=0, madera=(2000, 420), desde=.32, subida=.75, perfil=lambda t: 1.15 - .6 * t)
pieza("arbol_alamo", latifoliado, H=10.5, r=.25, n_limbos=15, largo_limbo=2.1, inclina=.03, tam=.8, hojas="hojas_haya",
      corteza="corteza_lisa", cartas=(380, 95), musgos=0, desde=.1, subida=2.4, perfil=lambda t: .75 + 1.1 * t * (1 - t))
pieza("arbol_haya", latifoliado, H=6.4, r=.48, n_limbos=9, largo_limbo=3.9, inclina=.05, tam=1.15, hojas="hojas_haya",
      corteza="corteza_lisa", cartas=(470, 105), musgos=0, desde=.38, subida=.35)
pieza("arbol_roble_viejo", latifoliado, H=4.6, r=.74, n_limbos=8, largo_limbo=5.0, inclina=.2, tam=1.3, hojas="hojas_oscuras",
      cartas=(520, 120), musgos=48, desde=.42, subida=.1)
pieza("arbol_fresno", latifoliado, H=6.6, r=.36, n_limbos=8, largo_limbo=2.7, inclina=.24, tam=1.0, hojas="hojas_abedul",
      corteza="corteza_lisa", cartas=(420, 100), musgos=6, desde=.45, subida=.5, doble=True)
pieza("arbol_joven", latifoliado, H=2.6, r=.09, n_limbos=6, largo_limbo=1.1, inclina=.1, tam=.62, hojas="hojas",
      cartas=(150, 45), musgos=0, desde=.35, subida=.5, madera=(700, 160))
pieza("arbol_arce", latifoliado, H=5.2, r=.34, n_limbos=8, largo_limbo=3.0, inclina=.1, tam=1.05, hojas="hojas_arce",
      corteza="corteza_lisa", cartas=(440, 100), musgos=0, desde=.4, subida=.4)
pieza("pino_tejo", conifera, H=5.6, r=.42, z0=.5, largo=3.1, caida=.12, cartas_por=8, niveles=14, musgos=6)
pieza("pino_alerce", conifera, H=12.5, r=.3, z0=3.2, largo=2.3, hojas="agujas_doradas", cartas_por=5, caida=.2, musgos=4)
pieza("arbol_muerto_c", muerto, H=2.9, r=.55, inclina=.12, n_ramas=2)
# ---- pantano
pieza("arbol_mangle", latifoliado, H=6.6, r=.3, n_limbos=7, largo_limbo=3.3, inclina=.14, hojas="hojas_pantano",
      cartas=(330, 95), musgos=30, pantano=True, zancos=(13, 1.5, 3.2), desde=.55, subida=.3)
pieza("pino_cipres", conifera, H=13.5, r=.5, z0=5.0, largo=2.7, caida=.05, cartas_por=6, musgos=70, bota=2.0)
# ---- cordillera
pieza("pino_torcido", conifera, H=6.2, r=.34, z0=1.4, largo=2.5, hojas="agujas_nevadas", nieve=.7, caida=.1,
      cartas_por=6, niveles=15, musgos=0, bandera=.75)
pieza("pino_cedro", conifera, H=9.5, r=.45, z0=1.8, largo=3.9, hojas="agujas_nevadas", nieve=.6, caida=-.02, cartas_por=8,
      niveles=11, musgos=0)


# ====================================================================== rocas


def roca_malla(nombre, rng, bloques, voxel, tris, estrato=.55, sal=.07, rugoso=.06, musgo=1.5, mat="roca",
               liso_ang=34, extra=None, cortes=(10, 15), prof=(.6, .93), vuelco=.3):
    """bloques: [(pos, dim)] → LODs de roca cincelada con estratos, musgo arriba y canto gastado.
    Muchos cortes poco hondos = canto rodado; vuelco alto = lajas caídas y agujas."""
    solidos = [nat.bloque_tallado(rng, p, d, cortes=rng.randint(*cortes), prof=prof,
                                  rot=Matrix.Rotation(rng.uniform(-.5, .5), 4, "Z") @
                                  Matrix.Rotation(rng.uniform(-vuelco, vuelco), 4, "Y")) for p, d in bloques]
    me = nat.remallar(solidos, voxel)
    nat.esculpir_roca(me, rng.randrange(100), estrato, sal, rugoso)
    lods = []
    for t in tris:
        d = nat.decimar(me, t)
        verts, caras = nat.arrays(d)
        nor = nat.normales(d)
        M = Malla(nombre)
        M.volcar(verts, caras, M.caja_uv(verts, caras, 4.0), mat, [(1, 0, 0, 0)] * len(verts), liso=True)
        M.hornear(range(len(M.v)), dist=1.2, n=16, fuerza=1.15)
        M.musgo_arriba(range(len(M.v)), [n.z for n in nor], musgo, bajo=.35)
        bm = bmesh.new()
        bm.from_mesh(d)
        bm.verts.ensure_lookup_table()
        for e in bm.edges:
            if len(e.link_faces) == 2 and e.is_convex and e.calc_face_angle(0) > .55:
                for v in e.verts:
                    c = M.col[v.index]
                    M.col[v.index] = (c[0], c[1], .7 * c[0], c[3])
        bm.free()
        lods.append(M)
    return lods


def roca(nombre, rng, bloques, voxel=None, tris=(1200, 420, 110), musgo=1.5, **kw):
    ext = max(max(abs(p[i]) + d[i] / 2 for p, d in bloques) for i in range(3))
    lods = roca_malla(nombre, rng, bloques, voxel or max(.035, ext / 32), tris, musgo=musgo, **kw)
    objs = montar(nombre, lods, [], impost=False)
    verts = [v for v in lods[-1].v]
    for o in objs:
        o.data.set_sharp_from_angle(angle=math.radians(36))
    if ext > .7:
        objs.append(nat.convexa("col0", verts))
    return objs


pieza("roca_a", roca, [((0, 0, .7), (2.4, 2.0, 1.9)), ((1.1, .3, .35), (1.3, 1.2, 1.1)),
                       ((-.9, -.5, .25), (1.1, 1.0, .8))], estrato=.45)
pieza("roca_b", roca, [((0, 0, 1.2), (1.6, 1.4, 3.0)), ((.7, -.2, .5), (1.2, 1.3, 1.5)),
                       ((-.6, .4, .3), (1.1, .9, .9))], estrato=.7)
pieza("roca_c", roca, [((0, 0, .25), (2.6, 1.9, .8)), ((-.5, .2, .65), (1.6, 1.4, .5)),
                       ((.9, -.4, .12), (1.1, 1.0, .45))], estrato=.3, sal=.09)
pieza("roca_d", roca, [((0, 0, .32), (1.2, 1.0, .85))], estrato=.35, sal=.04, tris=(800, 300, 80))
pieza("roca_e", roca, [((0, 0, .15), (.55, .45, .4)), ((.42, .2, .08), (.35, .32, .25)),
                       ((-.3, -.32, .06), (.28, .26, .2))], estrato=.18, sal=.025, rugoso=.025, tris=(420, 180, 60))
pieza("roca_f", roca, [((-.5, 0, 1.0), (1.7, 1.5, 2.3)), ((.9, .1, .75), (1.5, 1.6, 1.9)),
                       ((.15, -.05, 2.05), (2.7, 1.5, .8)), ((1.7, -.5, .2), (.9, .8, .7))], estrato=.5)


# lajas apiladas y canto rodado
pieza("roca_g", roca, [((0, 0, .3), (2.5, 2.0, .6)), ((.15, -.1, .85), (2.1, 1.7, .5)), ((-.2, .1, 1.3), (1.7, 1.5, .45)),
                       ((.1, 0, 1.72), (1.2, 1.1, .4))], estrato=.22, sal=.05, vuelco=.08)
pieza("roca_h", roca, [((0, 0, .75), (2.2, 1.9, 1.8)), ((1.2, -.4, .3), (.9, .8, .75))], cortes=(34, 40), prof=(.74, .86),
      estrato=9.0, sal=.01, rugoso=.03, musgo=2.2)
# Marjal: gastadas, oscuras, comidas por el musgo
pieza("roca_musgo_a", roca, [((0, 0, .6), (2.5, 2.0, 1.6)), ((-1.0, .5, .3), (1.2, 1.1, .8))], cortes=(26, 32), prof=(.7, .86),
      estrato=2.4, sal=.05, rugoso=.05, musgo=3.4, mat="roca_pantano")
pieza("roca_musgo_b", roca, [((0, 0, .2), (2.3, 1.8, .7)), ((.7, .5, .3), (1.0, .9, .7))], cortes=(26, 32), prof=(.7, .86),
      estrato=2.4, sal=.03, rugoso=.05, musgo=3.4, mat="roca_pantano")
pieza("roca_musgo_c", roca, [((0, 0, 1.3), (1.3, 1.2, 3.1)), ((.6, .2, .5), (1.2, 1.1, 1.3)), ((-.1, 0, 2.5), (1.8, 1.4, .9))],
      cortes=(20, 26), prof=(.68, .88), estrato=1.6, sal=.09, rugoso=.07, musgo=2.8, mat="roca_pantano")
# Cordillera: roca partida por el hielo, de punta
pieza("roca_helada_a", roca, [((0, 0, .8), (1.1, .9, 2.2)), ((.7, .2, .5), (.8, .7, 1.5)), ((-.7, -.2, .55), (.9, .7, 1.6)),
                              ((.1, -.6, .3), (1.2, .8, .8))], estrato=1.4, sal=.03, vuelco=.55, prof=(.5, .85), musgo=3.0,
      mat="roca_helada")
pieza("roca_helada_b", roca, [((0, 0, 1.5), (1.3, 1.1, 3.6)), ((.8, -.2, .9), (.9, .8, 2.3)), ((-.75, .3, .7), (.9, .9, 1.9))],
      estrato=1.8, sal=.04, vuelco=.38, prof=(.5, .85), musgo=2.6, mat="roca_helada")
pieza("roca_helada_c", roca, [((0, 0, .2), (2.2, 1.6, .55)), ((.5, .3, .5), (1.5, .9, .35))], estrato=.9, sal=.03, vuelco=.42,
      prof=(.5, .85), musgo=3.2, mat="roca_helada")


def acantilado(nombre, rng, ancho=13.0, alto=9.0, mat="roca", musgo=1.5):
    """Cara modular: ancho en X, frente +Y, pivote centro de la base; hunde 1 m para tapar el terreno."""
    bloques = []
    z = -1.0
    while z < alto - 1.0:  # estratos: losas anchas, cada piso retrocede un poco
        h = rng.uniform(1.5, 2.9)
        x = -ancho / 2
        fondo = -.6 - max(0, z) * .12 + rng.uniform(-.25, .35)
        while x < ancho / 2 - .8:
            w = min(rng.uniform(2.4, 5.5), ancho / 2 - x + .3)
            alta = h * rng.uniform(1.05, 1.45) if z + h < alto - 1.0 else h * rng.uniform(.6, 1.5)
            bloques.append(((x + w / 2, fondo + rng.uniform(-.55, .55), z + alta / 2), (w * 1.22, rng.uniform(2.3, 3.4), alta)))
            x += w * .92
        z += h
    for i in range(3):  # contrafuertes verticales que rompen la horizontalidad
        hh = alto * rng.uniform(.4, .75)
        bloques.append(((-ancho / 2 + ancho * (i + .5) / 3 + rng.uniform(-1, 1), .1, hh / 2 - 1), (rng.uniform(1.4, 2.2), 2.2, hh)))
    for _ in range(6):  # derrubio al pie
        s = rng.uniform(.8, 1.8)
        bloques.append(((rng.uniform(-ancho / 2 + 1, ancho / 2 - 1), rng.uniform(.7, 1.3), s * .2), (s, s * .9, s * .75)))
    lods = roca_malla(nombre, rng, bloques, .14, (7000, 2000, 500), estrato=1.15, sal=.16, rugoso=.13, mat=mat, musgo=musgo)
    objs = montar(nombre, lods, [], impost=False)
    for o in objs:
        o.data.set_sharp_from_angle(angle=math.radians(38))
    n = 5
    for i in range(n):
        x0, x1 = -ancho / 2 + ancho * i / n, -ancho / 2 + ancho * (i + 1) / n
        pts = [v for v in lods[0].v if x0 - .1 <= v.x <= x1 + .1]
        if len(pts) > 8:
            objs.append(nat.convexa(f"col{i}", pts))
    return objs


pieza("acantilado_a", acantilado, 14.0, 10.0)
pieza("acantilado_b", acantilado, 11.0, 13.0)
pieza("acantilado_helado", acantilado, 12.5, 11.5, "roca_helada", 2.6)


# ====================================================================== sotobosque


def helecho(nombre, rng):
    lods = []
    for lod, (n, segs) in enumerate(((13, 4), (8, 2), (5, 1))):
        M = Malla(nombre)
        rl = random.Random(7)
        for i in range(n):
            joven = i % 4 == 3
            a = i * 2.39996 + rl.uniform(-.25, .25)
            elev = rl.uniform(1.0, 1.3) if joven else rl.uniform(.42, .85)
            d = Vector((math.cos(a) * math.cos(elev), math.sin(a) * math.cos(elev), math.sin(elev)))
            l = rl.uniform(.55, .75) if joven else rl.uniform(.85, 1.2)
            ini = len(M.v)
            M.carta((d.x * .03, d.y * .03, .02), d, UP, l * .52, l, ((i % 2) * .5, 0, (i % 2) * .5 + .5, 1),
                    "helecho", (0, 0, -.5), curva=.1, pliegue=.1, segs=segs, viento=(0, 1.0),
                    ao=1.0, ao_base=.35, angosta=.0)
            for k in range(ini, len(M.v)):  # arqueo por gravedad: la punta cae
                p = M.v[k]
                t = min(1.0, math.hypot(p.x, p.y) / (l * math.cos(elev) + 1e-3))
                M.v[k] = Vector((p.x, p.y, max(.02, p.z - l * .42 * t ** 2.2)))
        lods.append(M)
    return montar(nombre, lods, [], impost=False)


pieza("helecho", helecho)


def mata_pasto(nombre, rng, n=7, alto=.5, radio=.19, curva=.55, lods=(1.0, .6, .35)):
    """Hojas de geometría real afinada (≤40 tris); COLOR.a = altura² para el viento."""
    out = []
    for lod, f in enumerate(lods):
        M = Malla(nombre)
        rl = random.Random(11)
        nb = max(3, round(n * f))
        for i in range(nb):
            a = i * 2.39996 + rl.uniform(-.3, .3)
            r = radio * math.sqrt((i + .5) / nb)
            base = Vector((math.cos(a) * r, math.sin(a) * r, 0))
            h = alto * rl.uniform(.65, 1.2) * (1 if i else 1.15)
            fuera = Vector((math.cos(a), math.sin(a), 0))
            lean = rl.uniform(.15, curva)
            ancho = rl.uniform(.036, .058) / max(.6, f) ** .5
            lado = UP.cross(fuera).normalized() * ancho / 2
            nor = (UP * 1.0 + fuera * .4).normalized()
            filas = []
            for t in (0.0, .42, .76) if lod == 0 else (0.0, .55):
                p = base + fuera * lean * h * t ** 1.8 + UP * h * (t - lean * .35 * t ** 3)
                w = 1.0 - .7 * t
                col = (.35 + .65 * t ** .6, 0, 0, t * t)
                filas.append((M.vert(p - lado * w, col, nor), M.vert(p + lado * w, col, nor), t))
            punta = M.vert(base + fuera * lean * h + UP * h * (1 - lean * .35), (1, 0, 0, 1), nor)
            for (a0, a1, t0), (b0, b1, t1) in zip(filas, filas[1:]):
                M.cara((a0, a1, b1, b0), ((0, t0), (1, t0), (1, t1), (0, t1)), "pasto")
            a0, a1, t0 = filas[-1]
            M.cara((a0, a1, punta), ((0, t0), (1, t0), (.5, 1)), "pasto")
        out.append(M)
    return montar(nombre, out, [], impost=False)


pieza("pasto_a", mata_pasto)
pieza("pasto_b", mata_pasto, n=5, alto=.78, radio=.11, curva=.75)


# ====================================================================== matas, flores, agua


def matojo(M, rng, centro, radio, n, tam, mat, quads, achata=.75):
    """Volumen redondeado de cartas con oclusión hacia el centro."""
    c = Vector(centro)
    for i in range(n):
        z = 1 - 1.55 * (i + .5) / n  # esfera sin el casquete inferior
        a = i * 2.39996
        d = Vector((math.cos(a) * math.sqrt(max(0, 1 - z * z)), math.sin(a) * math.sqrt(max(0, 1 - z * z)), z))
        k = rng.uniform(.45, 1.0)
        p = c + Vector((d.x * radio, d.y * radio, d.z * radio * achata)) * k
        eje = (d + rvec(rng) * .8 + UP * .25).normalized()
        s = tam * rng.uniform(.75, 1.25)
        base = p - eje * s * .5
        base.z = max(.01, base.z)
        M.carta(base, eje, UP + d + rvec(rng) * .5, s, s, cuad(rng.choice(quads)), mat, c - UP * .2,
                viento=(.15, .7), ao=(.4 + .6 * k) * (.75 + .25 * max(0, d.z)), ao_base=.7)


def arbusto(nombre, rng, radio=.75, alto=.65, n=170, tam=.46, mat="arbusto"):
    lods = []
    for lod, (f, e) in enumerate(((1, 1), (.35, 1.5), (.1, 2.4))):
        M = Malla(nombre)
        rl = random.Random(f"{nombre}")
        if lod == 0:
            for i in range(9):
                a = i * 2.4
                fin = Vector((math.cos(a) * radio * .6, math.sin(a) * radio * .6, alto * rl.uniform(.8, 1.4)))
                M.tubo([(0, 0, 0), fin * .5 + UP * .15, fin], [.035, .022, .007], 3, "corteza", viento=(0, .4))
        for c, r, k in (((0, 0, alto * .72), radio, .55), ((radio * .55, radio * .2, alto * .42), radio * .65, .25),
                        ((-radio * .45, -radio * .35, alto * .4), radio * .6, .2)):
            matojo(M, rl, c, r, max(3, int(n * k * f)), tam * e, mat, (0, 1, 2, 3))
        lods.append(M)
    return montar(nombre, lods, [], impost=False)


pieza("arbusto_a", arbusto)
pieza("arbusto_b", arbusto, radio=.6, alto=.95, n=150, tam=.5, mat="hojas_oscuras")

Q_PETALO = ((0, .5, .5, 1), (.5, .5, 1, 1))
Q_BASAL, Q_TALLO = (0, 0, .5, .5), (.6, .1, .9, .4)


def florecer(M, rl, base, h, cabeza, cual, detalle=True):
    b = Vector(base)
    lean = Vector((rl.uniform(-1, 1), rl.uniform(-1, 1), 0)) * h * .22
    top = b + lean + UP * h
    mid = b + lean * .3 + UP * h * .55
    cara = (UP + lean.normalized() * .7 + rvec(rl, 0) * .3).normalized()
    for a, c in ((b, mid), (mid, top)):
        d = c - a
        for n in ((1, 0, 0), (0, 1, 0))[: 2 if detalle else 1]:
            M.carta(a, d, n, .016, d.length, Q_TALLO, "flor", curva=0, pliegue=0, viento=(.2, .7))
    e = cara.orthogonal().normalized()
    M.carta(top - e * cabeza / 2, e, cara, cabeza, cabeza, Q_PETALO[cual], "flor", None, curva=.0, pliegue=-.18,
            viento=(.7, .8), ao_base=1.0)


def flores(nombre, rng, cual=0, n=9, h=.45, cabeza=.18):
    lods = []
    for lod, f in enumerate((1, .6, .35)):
        M = Malla(nombre)
        rl = random.Random(nombre)
        for i in range(max(3, int(n * f))):
            a = i * 2.39996
            r = .28 * math.sqrt((i + .5) / n)
            florecer(M, rl, (math.cos(a) * r, math.sin(a) * r, 0), h * rl.uniform(.6, 1.2),
                     cabeza * rl.uniform(.8, 1.2) / f ** .3, cual, lod == 0)
        for i in range(6 if lod == 0 else 3):
            a = i * TAU / (6 if lod == 0 else 3)
            d = Vector((math.cos(a), math.sin(a), .55))
            M.carta((0, 0, 0), d, UP, .24, .26, Q_BASAL, "flor", (0, 0, -.3), viento=(0, .4), ao_base=.5)
        lods.append(M)
    return montar(nombre, lods, [], impost=False)


pieza("flor_a", flores, 0)
pieza("flor_b", flores, 1, n=7, h=.6, cabeza=.15)


def medicinal(nombre, rng):
    """Hoja ancha en roseta + tres varas altas de flor blanca: se distingue del pasto."""
    lods = []
    for lod, f in enumerate((1, .7, .45)):
        M = Malla(nombre)
        rl = random.Random(nombre)
        for i in range(max(4, int(11 * f))):
            a = i * 2.39996
            d = Vector((math.cos(a), math.sin(a), rl.uniform(.45, 1.1)))
            M.carta((0, 0, 0), d, UP, .3 / f ** .4, rl.uniform(.3, .46), Q_BASAL, "flor", (0, 0, -.2),
                    curva=.18, segs=2 if lod == 0 else 1, viento=(0, .5), ao_base=.55)
        for i in range(5 if lod == 0 else 3):
            a = i * 2.4
            florecer(M, rl, (math.cos(a) * .06, math.sin(a) * .06, 0), rl.uniform(.5, .75), .15, 1, lod == 0)
        lods.append(M)
    return montar(nombre, lods, [], impost=False)


pieza("hierba_medicinal", medicinal)


def juncos(nombre, rng):
    lods = []
    for lod, (n, segs) in enumerate(((22, 3), (11, 1), (5, 1))):
        M = Malla(nombre)
        rl = random.Random(nombre)
        for i in range(n):
            a = i * 2.39996
            r = .55 * math.sqrt((i + .5) / n)
            q = 3 if i % 6 == 2 else rl.randrange(3)
            h = rl.uniform(1.1, 1.9)
            b = (math.cos(a) * r, math.sin(a) * r, -.05)
            d = (math.cos(a) * r * .25, math.sin(a) * r * .25, 1)
            yaw = rl.random() * PI
            M.carta(b, d, (math.cos(yaw), math.sin(yaw), 0), h * .34, h, (q * .25, 0, q * .25 + .25, 1), "junco",
                    (0, 0, -.5), curva=.06, pliegue=.06, segs=segs, viento=(0, 1.0), ao_base=.45)
        lods.append(M)
    return montar(nombre, lods, [], impost=False)


pieza("juncos", juncos)


def nenufar(nombre, rng):
    lods = []
    for lod, (n, lados) in enumerate(((7, 12), (5, 8), (3, 6))):
        M = Malla(nombre)
        rl = random.Random(nombre)
        sitios = []
        for i in range(n):
            a = i * 2.39996
            r = 0 if not i else .36 + .2 * i + rl.uniform(-.1, .1)
            s = rl.uniform(.22, .42)
            c = Vector((math.cos(a) * r * .8, math.sin(a) * r * .8, .012 + .003 * i))
            sitios.append(c)
            giro = rl.random() * TAU
            centro = M.vert(c, (1, 0, 0, .1), UP)
            aro = [M.vert(c + Vector((math.cos(TAU * k / lados + giro) * s, math.sin(TAU * k / lados + giro) * s, .012)),
                          (1, 0, 0, .1), UP) for k in range(lados)]
            for k in range(lados):
                uv = [(.25, .75)] + [(.25 + .25 * math.cos(TAU * j / lados), .75 + .25 * math.sin(TAU * j / lados))
                                     for j in (k, k + 1)]
                M.cara((centro, aro[k], aro[(k + 1) % lados]), uv, "nenufar")
        for c in sitios[:2]:
            for capa, (m, elev, l) in enumerate(((7, .45, .17), (5, 1.05, .14))):
                for k in range(m if lod < 2 else 4):
                    a = TAU * (k + capa * .5) / m
                    d = Vector((math.cos(a) * math.cos(elev), math.sin(a) * math.cos(elev), math.sin(elev)))
                    M.carta(c + UP * .02, d, UP, l * .6, l, (.5, .5, 1, 1), "nenufar", c - UP * .2, pliegue=.2,
                            viento=(.05, .15))
        lods.append(M)
    return montar(nombre, lods, [], impost=False)


pieza("nenufar", nenufar)


def campo(nombre, rng, cual, n, h, ancho, radio):
    """Mata de campo: girasoles (tallo, hojas y cabeza que mira al sur), trigo o lavanda en cartas cruzadas."""
    lods = []
    for lod, f in enumerate((1, .6, .35)):
        M = Malla(nombre)
        rl = random.Random(nombre)
        for i in range(max(2, int(n * f))):
            a = i * 2.39996
            r = radio * math.sqrt((i + .5) / n)
            b = Vector((math.cos(a) * r, math.sin(a) * r, -.04))
            alto = h * rl.uniform(.8, 1.15)
            yaw = rl.random() * PI
            if cual != "girasol":
                q = (.5, .5, 1, 1) if cual == "trigo" else (.5, 0, 1, .5)
                M.carta(b, (rl.uniform(-.12, .12), rl.uniform(-.12, .12), 1), (math.cos(yaw), math.sin(yaw), 0), ancho / f ** .5, alto, q, "campo",
                        (0, 0, -.5), curva=.05, segs=2 if lod == 0 else 1, viento=(0, .9), ao_base=.45)
                continue
            top = b + Vector((rl.uniform(-.1, .1), rl.uniform(-.1, .1), alto))
            for nn in ((1, 0, 0), (0, 1, 0))[: 2 if lod == 0 else 1]:
                M.carta(b, top - b, nn, .05, alto, (.24, .06, .26, .3), "campo", curva=0, pliegue=0, viento=(.05, .5))
            for k in range(4 if lod == 0 else 2):
                an = k * 2.1 + i
                z = alto * (.3 + .14 * k)
                M.carta(b + (top - b) * (z / alto), (math.cos(an), math.sin(an), .35), UP, .3, .42, (0, 0, .5, .5), "campo", (0, 0, 0),
                        curva=.2, viento=(.2, .7), ao_base=.7)
            cara = Vector((rl.uniform(-.25, .25), -1, rl.uniform(.15, .45))).normalized()
            e = cara.cross(Vector((1, 0, 0))).normalized()
            s = .46 * rl.uniform(.85, 1.15)
            M.carta(top - e * s / 2, e, cara, s, s, (0, .5, .5, 1), "campo", None, curva=0, pliegue=-.12, viento=(.5, .55), ao_base=1.0)
        lods.append(M)
    return montar(nombre, lods, [], impost=False)


pieza("girasol", campo, "girasol", 5, 1.75, 0, .55)
pieza("trigo", campo, "trigo", 9, 1.0, .5, .55)
pieza("lavanda", campo, "lavanda", 9, .62, .42, .45)


def enredadera(nombre, rng, ancho=2.0, alto=3.0):
    """Cortina para muros/bordes: cuelga desde z=alto, base en z=0, frente +Y."""
    lods = []
    for lod, (n, segs) in enumerate(((16, 4), (9, 2), (5, 1))):
        M = Malla(nombre)
        rl = random.Random(nombre)
        for i in range(n):
            x = -ancho / 2 + ancho * (i + .5) / n + rl.uniform(-.12, .12)
            l = alto * rl.uniform(.45, 1.0)
            M.carta((x, rl.uniform(.03, .16), alto), (rl.uniform(-.08, .08), 0, -1), (rl.uniform(-.4, .4), 1, 0),
                    rl.uniform(.4, .62) * (16 / n) ** .4, l, tira(rl.choice((0, 1))), "enredadera", (0, -1.5, alto / 2),
                    curva=.03, pliegue=.12, segs=segs, viento=(0, .6), ao=rl.uniform(.7, 1))
        lods.append(M)
    return montar(nombre, lods, [], impost=False)


pieza("enredadera", enredadera)


# ====================================================================== hongos


def sombrero(M, rl, top, eje, r, alto, seg, laminas, piel_mat="cuero", motas=0):
    """Sombrero torneado + láminas radiales luminosas por debajo."""
    q = Vector(eje).normalized().to_track_quat("Z", "Y")
    lugar = lambda x, y, z: top + q @ Vector((x, y, z))
    onda = [1 + rl.uniform(-.07, .07) for _ in range(seg)]
    cae = [rl.uniform(-.05, .05) * r for _ in range(seg)]

    def aro(k_r, z, col, borde=False):
        return [M.vert(lugar(math.cos(TAU * i / seg) * r * k_r * onda[i], math.sin(TAU * i / seg) * r * k_r * onda[i],
                             z + (cae[i] if borde else 0)), col) for i in range(seg)]

    def unir(A, B, mat, va, vb):
        for i in range(seg):
            j = (i + 1) % seg
            M.cara((A[i], A[j], B[j], B[i]), ((i / seg * 2, va), ((i + 1) / seg * 2, va), ((i + 1) / seg * 2, vb),
                                              (i / seg * 2, vb)), mat)
    cima = M.vert(lugar(0, 0, alto), (1, 0, 0, 0))
    perfil = [(.38, alto * .93), (.72, alto * .68), (.95, alto * .3), (1.0, 0)]
    aros = [aro(k, z, (1, 0, 0, 0), k == 1.0) for k, z in perfil]
    for i in range(seg):
        M.cara((cima, aros[0][i], aros[0][(i + 1) % seg]), ((0, 0), (i / seg, .2), ((i + 1) / seg, .2)), piel_mat)
    for k in range(len(aros) - 1):
        unir(aros[k], aros[k + 1], piel_mat, k * .2, (k + 1) * .2)
    labio = aro(.93, -alto * .07, (.7, 0, 0, 0), True)
    cuello = aro(.16, alto * .22, (.35, 0, 0, 0))
    unir(aros[-1], labio, piel_mat, .8, .9)
    unir(labio, cuello, "hongo", 0, 1)
    for i in range(laminas):
        a = TAU * i / laminas
        d = lambda k, z: lugar(math.cos(a) * r * k, math.sin(a) * r * k, z)
        v = [M.vert(d(.17, alto * .22), (.6, 0, 0, 0)), M.vert(d(.91, -alto * .06), (.9, 0, 0, 0)),
             M.vert(d(.55, -alto * .16), (1, 0, 0, 0))]
        M.cara(v, ((0, 0), (1, 0), (.5, 1)), "hongo", False)
        M.cara([M.vert(M.v[x], M.col[x]) for x in v[::-1]], ((.5, 1), (1, 0), (0, 0)), "hongo", False)
    for i in range(motas):  # pecas luminosas sobre la piel
        a, t = rl.random() * TAU, rl.uniform(.15, .85)
        rr = float(np.interp(t, [0, .38, .72, .95, 1], [0, .38, .72, .95, 1]))
        z = float(np.interp(t, [0, .38, .72, .95, 1], [alto, alto * .93, alto * .68, alto * .3, 0]))
        c = Vector((math.cos(a) * r * rr, math.sin(a) * r * rr, z + r * .03))
        s = r * rl.uniform(.035, .08)
        n = Vector((math.cos(a) * rr * .6, math.sin(a) * rr * .6, 1)).normalized()
        e = n.orthogonal().normalized()
        f = n.cross(e)
        v = [M.vert(lugar(*(c + (e * math.cos(TAU * k / 5) + f * math.sin(TAU * k / 5)) * s)), (1, 0, 0, 0))
             for k in range(5)]
        M.cara(v, [(0, 0)] * 5, "hongo", False)


def seta(M, rl, base, h, r, lean, seg, laminas, rt, piel_mat="cuero", motas=0, alto_k=.5):
    b = Vector(base)
    l = Vector((lean[0], lean[1], 0))
    pts = [b - UP * h * .05, b + l * .15 + UP * h * .35, b + l * .55 + UP * h * .7, b + l + UP * h]
    eje = (pts[-1] - pts[-2]).normalized()
    M.tubo(pts, [rt * 1.7, rt, rt * .82, rt * 1.05], max(5, seg // 2), "hueso", ao=(.55, .9), punta=False)
    sombrero(M, rl, pts[-1] - eje * r * alto_k * .22, eje, r, r * alto_k, seg, laminas, piel_mat, motas)


def grupo_hongos(nombre, rng, sitios, alto_k=.5, motas=0, rt_k=.2):
    lods = []
    for lod, (seg, lam, f) in enumerate(((16, 26, 1), (9, 9, .3), (6, 0, 0))):
        M = Malla(nombre)
        rl = random.Random(nombre)
        for x, y, h, r in sitios:
            d = Vector((x, y, 0))
            d = d.normalized() * h * .25 if d.length > .01 else Vector((h * .1, 0, 0))
            chico = r < .12
            muchos = len(sitios) > 8
            seta(M, rl, (x, y, 0), h, r, (d.x, d.y), max(5, seg - (6 if muchos else 4 if chico else 0)),
                 lam // (4 if muchos else 2 if chico else 1),
                 r * rt_k, motas=int(motas * f * r * 3), alto_k=alto_k)
        M.hornear(range(len(M.v)), dist=.3, n=8, fuerza=.7)
        lods.append(M)
    return montar(nombre, lods, [], impost=False)


pieza("hongo_a", grupo_hongos, [(0, 0, .55, .34), (.36, .12, .36, .22), (-.3, .2, .24, .15), (.1, -.34, .16, .1),
                                (-.2, -.25, .1, .07)], alto_k=.45, motas=14)
pieza("hongo_b", grupo_hongos, [(0, 0, 1.0, .2), (.2, .1, .72, .15), (-.17, .12, .55, .12), (.06, -.2, .4, .09),
                                (-.24, -.1, .26, .07), (.3, -.12, .2, .055)], alto_k=.95, rt_k=.2)
pieza("hongo_c", grupo_hongos, [(math.cos(i * 2.4) * .09 * math.sqrt(i), math.sin(i * 2.4) * .09 * math.sqrt(i),
                                 .24 - .012 * i, .12 - .005 * i) for i in range(13)], alto_k=.6, motas=8)


def hongo_gigante(nombre, rng):
    lods = []
    for lod, (seg, lam, sg) in enumerate(((36, 72, 16), (16, 24, 8), (10, 0, 6))):
        M = Malla(nombre)
        rl = random.Random(nombre)
        pts = [Vector(p) for p in ((0, 0, -.2), (.05, 0, .5), (.1, .05, 2.0), (.45, .1, 3.8), (.55, .05, 5.4),
                                   (.35, 0, 6.6))]
        M.tubo(pts, [1.05, .66, .46, .4, .36, .52], sg, "hueso", ao=(.45, .9), punta=False)
        for i in range(9 if lod < 2 else 4):  # raíces tabulares
            a = TAU * i / 9 + rl.uniform(-.2, .2)
            d = Vector((math.cos(a), math.sin(a), 0))
            M.tubo([(d * .35 + UP * 1.0), d * 1.0 + UP * .25, d * rl.uniform(1.6, 2.1) - UP * .1],
                   [.2, .17, .05], 6, "hueso", ao=(.55, .7))
        sombrero(M, rl, Vector((.33, 0, 6.45)), (-.12, 0, 1), 3.1, 1.6, seg, lam, motas=(46, 18, 6)[lod])
        sombrero(M, rl, Vector((-.05, .1, 3.0)), (-.1, .05, 1), 1.15, .3, seg // 2 + 3, lam // 3)  # anillo
        for i in range((26, 10, 0)[lod]):  # velos colgantes del borde
            a = TAU * i / (26 if lod == 0 else 10) + rl.uniform(-.15, .15)
            k = rl.uniform(.55, .97)
            p = Vector((.33 + math.cos(a) * 3.0 * k, math.sin(a) * 3.0 * k, 6.45))
            l = rl.uniform(.6, 2.2)
            M.tubo([p, p - UP * l * .5 + rvec(rl, 0) * .08, p - UP * l], [.022, .012, .004], 3,
                   "hongo" if i % 3 == 0 else "hueso", viento=(0, .7))
        for i in range(7 if lod < 2 else 3):
            a = i * 2.4 + .5
            d = Vector((math.cos(a), math.sin(a), 0)) * rl.uniform(1.2, 2.2)
            seta(M, rl, d, rl.uniform(.35, 1.1), rl.uniform(.16, .42), d.normalized().xy * .18, max(6, seg // 3),
                 lam // 6, .06, motas=3 if lod == 0 else 0)
        M.hornear(range(len(M.v)), dist=1.2, n=10, fuerza=.7)
        lods.append(M)
    return montar(nombre, lods, [lambda i: nat.col_prisma("col0", .15, 0, 0, 4.5, .7, .45)], impost=False)


pieza("hongo_gigante", hongo_gigante)


# ====================================================================== madera caída


def lenoso(nombre, rng, ramas_fn, tris, cols, musgo=1.2, corteza="corteza", extra=None, voxel=.04, relieve=.04):
    ramas = ramas_fn(rng)
    lods = []
    for lod, datos in enumerate(piel(None, ramas, voxel, tris, rng.randrange(1000), relieve=relieve)):
        M = Malla(nombre)
        rl = random.Random(nombre)
        ids = poner_piel(M, datos, corteza, musgo, 99, 4, lod == 0)
        M.hornear(range(len(M.v)), dist=.8, n=12)
        if extra:
            extra(M, rl, lod)
        lods.append(M)
    return montar(nombre, lods, cols, impost=False)


def astillas(M, rl, centro, eje, r, n, largo):
    eje = Vector(eje).normalized()
    e = eje.orthogonal().normalized()
    f = eje.cross(e)
    for i in range(n):
        a = TAU * i / n + rl.uniform(-.3, .3)
        k = rl.uniform(.25, .85)
        p = Vector(centro) + (e * math.cos(a) + f * math.sin(a)) * r * k
        M.tubo([p - eje * .12, p + eje * largo * rl.uniform(.35, 1.0) + rvec(rl) * .05],
               [r * rl.uniform(.2, .34), .006], 4, "madera_viga", ao=(.7, 1))


def _caido(rng):
    t = crecer(rng, (-2.6, 0, .42), (1, 0, .02), 5.2, .46, .34, 8, .07, 0)
    ramas = [t]
    for i, x in enumerate((.3, .55, .72, .85)):
        p, r, d = punto(t, x)
        a = (.9, -.5, .35, 2.2)[i]
        ramas.append(crecer(rng, p, (rng.uniform(.1, .6), math.sin(a), abs(math.cos(a))), rng.uniform(.5, 1.5),
                            r * .45, .05, 4, .2, .03))
    for i in range(5):  # raíces arrancadas
        a = TAU * i / 5
        ramas.append(crecer(rng, (-2.45, 0, .42), (-.6, math.cos(a), math.sin(a)), rng.uniform(.7, 1.3), .17, .03,
                            4, .25, -.04))
    return ramas


pieza("tronco_caido", lenoso, _caido, (2400, 800, 220),
      [lambda i: kit_col(i, [(x, y, z) for x in (-2.7, 2.7) for y in (-.4, .4) for z in (0, .78)])],
      musgo=1.7, extra=lambda M, rl, lod: astillas(M, rl, (2.55, 0, .45), (1, 0, 0), .34, (9, 5, 3)[lod], .55))


def kit_col(i, pts):
    return nat.convexa(f"col{i}", pts)


def _tocon(rng):
    t = ([Vector((0, 0, -.15)), Vector((0, 0, .2)), Vector((.02, 0, .5)), Vector((.03, 0, .78))],
         [.72, .52, .45, .44])
    ramas = [t]
    raices(rng, ramas, .46, 7, (.9, 1.5), .5)
    return ramas


def _corte(M, rl, lod):
    """Cara aserrada con anillos, cuña de hacha y astillas: se lee como recurso."""
    seg = (16, 10, 7)[lod]
    centro = M.vert((.03, 0, .83), (1, 0, 0, 0))
    aros = []
    for k, z in ((.2, .828), (.21, .815), (.3, .828), (.43, .822), (.47, .78)):
        aros.append([M.vert((.03 + math.cos(TAU * i / seg) * k, math.sin(TAU * i / seg) * k, z),
                            (.55 if k in (.21, .47) else 1, 0, 0, 0)) for i in range(seg)])
    uv = lambda i: (M.v[i].x / 2 + .5, M.v[i].y / 2 + .5)
    for i in range(seg):
        j = (i + 1) % seg
        M.cara((centro, aros[0][i], aros[0][j]), [uv(x) for x in (centro, aros[0][i], aros[0][j])], "madera_tabla", False)
        for A, B in zip(aros, aros[1:]):
            M.cara((A[i], B[i], B[j], A[j]), [uv(x) for x in (A[i], B[i], B[j], A[j])], "madera_tabla", False)
    for i in range((5, 3, 0)[lod]):
        a = 2.0 + i * .22
        M.tubo([(.03 + math.cos(a) * .4, math.sin(a) * .4, .74), (math.cos(a) * .42, math.sin(a) * .42,
                1.0 + rl.uniform(-.06, .16))], [.07, .006], 4, "madera_viga")


pieza("tocon", lenoso, _tocon, (1400, 520, 160), [lambda i: nat.col_prisma("col0", 0, 0, 0, .82, .55, .46)],
      musgo=1.0, extra=_corte, voxel=.035)


def _raiz(rng):
    ramas = []
    for i, (ang, largo, alto, r) in enumerate(((0, 4.2, 1.5, .34), (.55, 3.0, .9, .22), (-.7, 2.6, .7, .2))):
        d = Vector((math.cos(ang), math.sin(ang), 0))
        lat = UP.cross(d)
        o = d * -2.0 + lat * (i - 1) * .25
        pts = [o + d * largo * t + UP * (math.sin(t * PI) * alto * (1 + .18 * math.sin(t * 9 + i)) - .18)
               + lat * math.sin(t * 5 + i) * .25 for t in (0, .12, .28, .45, .62, .78, .9, 1)]
        ramas.append((pts, [r * 1.3, r, r * .9, r * .8, r * .72, r * .6, r * .48, r * .3]))
        for j in range(3):
            p, rr, dd = punto(ramas[-1], .2 + .27 * j)
            ramas.append(crecer(rng, p, dd * .4 + lat * rng.choice((-1, 1)) + UP * rng.uniform(-.6, .2),
                                rng.uniform(.5, 1.2), rr * .42, .02, 5, .3, -.18))
    return ramas


pieza("raiz_a", lenoso, _raiz, (2200, 700, 200),
      [lambda i: kit_col(i, [(x, y, z) for x, z in ((-1.6, 0), (1.9, 0), (-.5, 1.5), (.7, 1.5)) for y in (-.3, .3)])],
      musgo=1.3)


# ====================================================================== cristales, piedra mágica


def cristal(M, rl, base, eje, r, largo, roto=False, mat="cristal_arcano"):
    """Prisma hexagonal con facetas planas; punta en bisel o quebrada."""
    eje = Vector(eje).normalized()
    e = eje.orthogonal().normalized()
    f = eje.cross(e)
    b = Vector(base)
    g = rl.random()
    radios = [r * rl.uniform(.82, 1.18) for _ in range(6)]

    def aro(z, k, jit=0.0):
        return [b + eje * (z + rl.uniform(-jit, jit)) + (e * math.cos(TAU * i / 6 + g) + f * math.sin(TAU * i / 6 + g))
                * radios[i] * k for i in range(6)]
    a0 = aro(-r * .4, .82)
    a1 = aro(largo * (.78 if not roto else .9), 1.05, largo * (.04 if not roto else .12))

    def cara(pts, ao=1.0):
        ids = [M.vert(p, (ao, 0, 0, 0)) for p in pts]
        M.cara(ids, [((p - b).dot(e) / 2, (p - b).dot(eje) / 2) for p in pts], mat, False)
    for i in range(6):
        j = (i + 1) % 6
        cara((a0[i], a0[j], a1[j], a1[i]))
    if roto:
        c = sum(a1, Vector()) / 6 - eje * r * .45
        for i in range(6):
            cara((a1[i], a1[(i + 1) % 6], c), .7)
    else:
        punta = b + eje * largo + (e * rl.uniform(-.4, .4) + f * rl.uniform(-.4, .4)) * r
        for i in range(6):
            cara((a1[i], a1[(i + 1) % 6], punta))


def cristales(nombre, rng, n=9, r=.14, largo=1.2, base_r=.45, col=True):
    lods = []
    rocas = [((0, 0, base_r * .12), (base_r * 2.4, base_r * 2.2, base_r * .8))]
    piedra = roca_malla(nombre, random.Random(nombre + "r"), rocas, max(.03, base_r / 9), (260, 110, 50), estrato=.3,
                        sal=base_r * .08, rugoso=base_r * .1, musgo=.6)
    for lod, f in enumerate((1.0, .65, .4)):
        M = piedra[lod]
        rl = random.Random(nombre)
        for i in range(max(3, int(n * f))):
            a = i * 2.39996
            d = 0 if not i else base_r * (.25 + .75 * math.sqrt(i / n))
            base = Vector((math.cos(a) * d, math.sin(a) * d, base_r * .15))
            eje = Vector((math.cos(a) * d / base_r * .75, math.sin(a) * d / base_r * .75, 1)) + rvec(rl) * .18
            k = 1.0 if not i else rl.uniform(.28, .72)
            cristal(M, rl, base, eje, r * (.45 + .55 * k), largo * k, roto=i % 4 == 2)
        for i in range(int(n * 1.5 * (lod == 0))):  # astillas al pie
            a = rl.random() * TAU
            d = base_r * rl.uniform(.6, 1.15)
            cristal(M, rl, (math.cos(a) * d, math.sin(a) * d, base_r * .05),
                    (math.cos(a) * .7, math.sin(a) * .7, 1), r * .25, largo * rl.uniform(.1, .2))
    objs = montar(nombre, piedra, [], impost=False)
    if col:
        objs.append(nat.col_prisma("col0", 0, 0, 0, largo * .6, base_r * .9, r))
    return objs


pieza("cristal_a", cristales)
pieza("cristal_b", cristales, n=13, r=.2, largo=1.9, base_r=.7)
pieza("cristal_c", cristales, n=7, r=.07, largo=.5, base_r=.24, col=False)
pieza("cristal_gigante", cristales, n=15, r=.75, largo=7.0, base_r=1.9)
pieza("veta_cristal", cristales, n=8, r=.13, largo=.85, base_r=.8)


def veta_mineral(nombre, rng):
    """Roca oscura partida con pepitas y vetas doradas que destellan."""
    lods = roca_malla(nombre, rng, [((0, 0, .55), (1.7, 1.4, 1.5)), ((.7, .2, .28), (.9, .9, .8)),
                                    ((-.65, .3, .2), (.7, .7, .6))], .045, (950, 380, 110), estrato=.4, sal=.05,
                      musgo=.5)
    arbol_bvh = nat.BVHTree.FromPolygons(lods[0].v, lods[0].f)
    for lod, f in enumerate((1.0, .5, .25)):
        M = lods[lod]
        rl = random.Random(nombre)
        for veta in range(5):
            a = veta * 1.35 + .4
            z = rl.uniform(.35, .9)
            d = Vector((math.cos(a), math.sin(a), .25)).normalized()
            for i in range(max(2, int(9 * f))):
                o = Vector((0, 0, z)) + d * 4 + rvec(rl) * .22 + UP.cross(d) * (i - 4) * .06
                hit = arbol_bvh.ray_cast(o, -d, 8)
                if hit[0] is None:
                    continue
                cristal(M, rl, hit[0] - hit[1] * .02, hit[1] + rvec(rl) * .5, rl.uniform(.035, .09),
                        rl.uniform(.06, .15), mat="oro")
    objs = montar(nombre, lods, [], impost=False)
    objs.append(nat.convexa("col0", lods[-1].v))
    return objs


pieza("veta_mineral", veta_mineral)


def flotante(nombre, rng, r=2.2):
    """Isla rota: tapa plana musgosa, panza en punta, raíces colgantes y vetas de cristal."""
    bloques = [((0, 0, r * 1.55), (r * 2.1, r * 1.9, r * .6)), ((r * .2, -.1, r * 1.15), (r * 1.5, r * 1.4, r * .8)),
               ((-r * .15, .15, r * .72), (r * .95, r * .9, r * .85)), ((0, 0, r * .28), (r * .45, r * .42, r * .7)),
               ((r * .75, r * .3, r * 1.4), (r * .7, r * .7, r * .7)), ((-r * .7, -r * .35, r * 1.45), (r * .8, r * .7, r * .5))]
    lods = roca_malla(nombre, rng, bloques, r / 26, (1900, 650, 200), estrato=r * .22, sal=r * .05, rugoso=r * .05,
                      musgo=1.6)
    bvh = nat.BVHTree.FromPolygons(lods[0].v, lods[0].f)
    for lod, f in enumerate((1.0, .5, .25)):
        M = lods[lod]
        rl = random.Random(nombre)
        for i in range(int(22 * f)):
            a = i * 2.39996
            d = r * .8 * math.sqrt((i + .5) / 22)
            hit = bvh.ray_cast(Vector((math.cos(a) * d, math.sin(a) * d, -2)), UP, 9)
            if hit[0] is None:
                continue
            p = hit[0] + UP * .12
            l = min(p.z + .3, rl.uniform(.6, r * 1.2))
            M.tubo([p, p - UP * l * .35 + rvec(rl, 0) * .2, p - UP * l * .7 + rvec(rl, 0) * .28,
                    p - UP * l + rvec(rl, 0) * .35], [r * .035, r * .022, r * .012, .006], 4 if lod == 0 else 3,
                   "corteza", viento=(0, .55))
        for i in range(max(2, int(7 * f))):
            a = i * 1.9 + .3
            d = Vector((math.cos(a), math.sin(a), -.25)).normalized()
            hit = bvh.ray_cast(Vector((0, 0, r * rl.uniform(.7, 1.3))) + d * 9, -d, 12)
            if hit[0] is None:
                continue
            for k in range(3):
                cristal(M, rl, hit[0] - hit[1] * .1 + rvec(rl) * .18, hit[1] + rvec(rl) * .5, r * rl.uniform(.05, .09),
                        r * rl.uniform(.18, .42))
    objs = montar(nombre, lods, [], impost=False)
    objs.append(nat.convexa("col0", [v for v in lods[-1].v]))
    return objs


pieza("roca_flotante_a", flotante)
pieza("roca_flotante_b", flotante, r=1.3)


def estalagmita(nombre, rng, sitios):
    lods = []
    partes = []
    for x, y, h, r in sitios:
        n = 9
        pts = [(x + rng.uniform(-.04, .04) * h * t, y + rng.uniform(-.04, .04) * h * t, -.15 + (h + .15) * t)
               for t in (i / (n - 1) for i in range(n))]
        radios = [r * ((1 - i / (n - 1)) ** .85 + .04) * (1.35 if i == 0 else 1) * (1.2 if i % 2 else .9)
                  for i in range(n)]
        partes.append(nat.tubo_cerrado(pts, radios, 10))
    me = nat.remallar(partes, .035)
    nat.esculpir_roca(me, rng.randrange(99), .28, .025, .035)
    for t in (900, 320, 90):
        d = nat.decimar(me, t)
        v, c = nat.arrays(d)
        M = Malla(nombre)
        M.volcar(v, c, M.caja_uv(v, c, 4.0), "roca", [(1, 0, 0, 0)] * len(v))
        M.hornear(range(len(M.v)), dist=.8, n=14)
        M.musgo_arriba(range(len(M.v)), [n.z for n in nat.normales(d)], .7, bajo=.4)
        lods.append(M)
    objs = montar(nombre, lods, [], impost=False)
    for o in objs:
        o.data.set_sharp_from_angle(angle=math.radians(40))
    x, y, h, r = sitios[0]
    objs.append(nat.col_prisma("col0", x, y, 0, h * .9, r, r * .15))
    return objs


pieza("estalagmita_a", estalagmita, [(0, 0, 2.4, .46), (.55, .15, 1.2, .3), (-.4, .35, .7, .22), (.1, -.5, .45, .18)])
pieza("estalagmita_b", estalagmita, [(0, 0, 1.3, .42), (-.5, -.1, 1.8, .3), (.45, .3, .8, .26), (.35, -.4, .5, .17)])


# ====================================================================== salida


def exportar(nombre):
    kit.reset()
    rng = random.Random(f"{nombre}:3")
    objs = PIEZAS[nombre](rng)
    nat.exportar(nombre, objs)
    tris = []
    for o in objs:
        if "_lod" in o.name:
            o.data.calc_loop_triangles()
            tris.append(len(o.data.loop_triangles))
    print("TRIS", nombre, tris, flush=True)


def importar(nombre, lod="_lod0"):
    """Importa un GLB exportado y devuelve el objeto del LOD pedido (oculta el resto)."""
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=os.path.join(nat.SALIDA, nombre + ".glb"))
    elegido = None
    for o in [o for o in bpy.data.objects if o not in antes]:
        if o.name.split(".")[0] == nombre + lod:
            elegido = o
            if o.data.color_attributes:
                o.data.color_attributes[0].name = "Col"
        else:
            bpy.data.objects.remove(o)
    return elegido


def hoja(png, nombres, lod="_lod0", cols=None, celda=350):
    """Contacto: un render por pieza (encuadrada) con su nombre, alto y tris."""
    import cv2
    celdas = []
    for n in nombres:
        kit.reset()
        o = importar(n, lod)
        bpy.context.view_layer.update()
        o.data.calc_loop_triangles()
        rot = f"{n}{lod if lod != '_lod0' else ''}  {o.dimensions.z:.1f} m  {len(o.data.loop_triangles)} t"
        bpy.context.scene.cycles.transparent_max_bounces = 40
        kit.luz("SUN", (0, 0, 9), "ffd6a0", 4.5, mira=(-4, -8, 3))
        kit.luz("SUN", (0, 0, 9), "86a6e0", 2.2, mira=(7, 2, 5))
        kit.luz("SUN", (0, 0, 9), "b8bccb", 1.2, mira=(2, -9, 8))
        kit.preview([o], f"/tmp/hoja_{n}.png", res=(celda, celda), muestras=12, luces=False, vista=(.35, 1, .32),
                    lente=60, exposicion=.3)
        im = cv2.imread(f"/tmp/hoja_{n}.png")
        cv2.putText(im, rot, (8, 18), cv2.FONT_HERSHEY_SIMPLEX, .45, (225, 225, 225), 1, cv2.LINE_AA)
        celdas.append(im)
    cols = cols or (4 if len(celdas) <= 16 else 5)
    while len(celdas) % cols:
        celdas.append(np.zeros_like(celdas[0]))
    cv2.imwrite(png, np.vstack([np.hstack(celdas[i:i + cols]) for i in range(0, len(celdas), cols)]))


def vineta(png, res=(1280, 720), muestras=40):
    """Claro de bosque embrujado: sol bajo cálido, niebla, para juzgar silueta/densidad/color."""
    kit.reset()
    rng = random.Random(5)
    sc = bpy.context.scene
    base = {}

    def poner(nombre, x, y, s=1.0, rz=None, z=0.0):
        if nombre not in base:
            base[nombre] = importar(nombre)
            base[nombre].location = (0, -500, 0)
        o = base[nombre].copy()
        sc.collection.objects.link(o)
        o.location = (x, y, z)
        o.scale = (s, s, s)
        o.rotation_euler = (0, 0, rng.random() * TAU if rz is None else rz)
        o.rotation_mode = "XYZ"
        return o

    def hay(n):
        return os.path.exists(os.path.join(nat.SALIDA, n + ".glb"))

    # cámara en y=-11 mirando +Y
    for x, y, s, rz in ((-5.2, -.5, 1.05, .4), (6.0, 2.5, 1.0, 2.6), (-9, 9, 1.2, 4.0), (2.5, 14, 1.15, 1.1),
                        (11, 12, 1.1, 5.0), (-3, 22, 1.3, 2.0), (-15, 18, 1.2, .2), (9, 24, 1.3, 3.3),
                        (17, 4, 1.0, 1.0), (-14, 1, 1.1, 2.2)):
        nombres = [n for n in ("arbol_bosque_a", "arbol_bosque_b", "arbol_bosque_c") if hay(n)]
        poner(nombres[rng.randrange(len(nombres))] if len(nombres) > 1 and abs(x) > 7 else "arbol_bosque_a", x, y, s, rz)
    for i in range(22):
        poner("arbol_bosque_b" if hay("arbol_bosque_b") and i % 3 else "arbol_bosque_a",
              rng.uniform(-38, 38), rng.uniform(27, 48), rng.uniform(1.0, 1.5))
    if hay("arbol_muerto_a"):
        poner("arbol_muerto_a", .2, 8.5, .9, 1.0)
    poner("roca_a", 3.6, -2.2, .85, .6)
    poner("roca_a", -7.5, 4, 1.4, 2.5)
    poner("roca_a", 1.0, 11, 1.2, 4.2)
    for i in range(170):
        x, y = rng.uniform(-13, 13), rng.uniform(-6.5, 17)
        if abs(x - math.sin(y * .22) * 1.6) < 1.5 + rng.random():
            continue
        poner("helecho", x, y, rng.uniform(.75, 1.45))
    for i in range(2600):
        x, y = rng.uniform(-12, 12), rng.uniform(-8, 16) if i % 4 else rng.uniform(-8, 2)
        if abs(x - math.sin(y * .22) * 1.6) < .9 + rng.random() * .5:
            continue
        poner("pasto_a", x, y, rng.uniform(.7, 1.35))
    for o in base.values():
        o.hide_render = True
    # suelo
    n = 90
    vs, fs = [], []
    for j in range(n + 1):
        for i in range(n + 1):
            x, y = -60 + 120 * i / n, -20 + 90 * j / n
            h = noise.noise(Vector((x * .18, y * .18, 0))) * .35 - .12
            vs.append((x, y, h))
    for j in range(n):
        for i in range(n):
            a = j * (n + 1) + i
            fs.append((a, a + 1, a + n + 2, a + n + 1))
    me = bpy.data.meshes.new("_s")
    me.from_pydata(vs, [], fs)
    for p in me.polygons:
        p.use_smooth = True
    m = bpy.data.materials.new("_suelo")
    nt, N, L = nat._nodos(m)
    out = N("ShaderNodeOutputMaterial")
    bsdf = N("ShaderNodeBsdfPrincipled")
    bsdf.inputs["Roughness"].default_value = .95
    geo = N("ShaderNodeNewGeometry")
    nz = N("ShaderNodeTexNoise")
    nz.inputs["Scale"].default_value = .7
    nz.inputs["Detail"].default_value = 9
    L(geo.outputs["Position"], nz.inputs["Vector"])
    ramp = N("ShaderNodeValToRGB")
    e = ramp.color_ramp.elements
    e[0].position, e[0].color = .38, (*kit.lin("241e17"), 1)
    e[1].position, e[1].color = .66, (*kit.lin("353c1e"), 1)
    e2 = ramp.color_ramp.elements.new(.5)
    e2.color = (*kit.lin("3f3424"), 1)
    L(nz.outputs[0], ramp.inputs[0])
    L(ramp.outputs[0], bsdf.inputs["Base Color"])
    bp = N("ShaderNodeBump")
    bp.inputs["Distance"].default_value = .12
    L(nz.outputs[0], bp.inputs["Height"])
    L(bp.outputs[0], bsdf.inputs["Normal"])
    L(bsdf.outputs[0], out.inputs[0])
    me.materials.append(m)
    sc.collection.objects.link(bpy.data.objects.new("_s", me))
    for mm in bpy.data.materials:
        nat.mat_preview(mm)
    # niebla baja: volumen homogéneo
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Translation((0, 25, 4)) @ Matrix.Diagonal((120, 80, 10, 1)))
    vm = bpy.data.meshes.new("_niebla")
    bm.to_mesh(vm)
    mv = bpy.data.materials.new("_niebla")
    nt, N, L = nat._nodos(mv)
    out = N("ShaderNodeOutputMaterial")
    vol = N("ShaderNodeVolumePrincipled")
    vol.inputs["Color"].default_value = (*kit.lin("a8b4ae"), 1)
    vol.inputs["Density"].default_value = .022
    vol.inputs["Anisotropy"].default_value = .55
    L(vol.outputs[0], out.inputs["Volume"])
    vm.materials.append(mv)
    sc.collection.objects.link(bpy.data.objects.new("_niebla", vm))
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (*kit.lin("58677a"), 1)
    bg.inputs[1].default_value = 1.3
    kit.luz("SUN", (0, 0, 10), "ffb365", 9.0, mira=(-9, -7, 6.2))  # viene de atrás-derecha, bajo
    kit.luz("SUN", (0, 0, 10), "7d92b8", 2.6, mira=(-4, 9, 5))
    kit.camara((.3, -11.5, 2.3), (0, 2, 2.6), 26)
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = muestras
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 4
    sc.cycles.volume_bounces = 0
    sc.cycles.transparent_max_bounces = 32
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = png
    sc.view_settings.view_transform = "AgX"
    sc.view_settings.look = "AgX - Medium High Contrast"
    sc.view_settings.exposure = .35
    bpy.ops.render.render(write_still=True)


if __name__ == "__main__":
    a = sys.argv[1:]
    if a[:1] == ["--atlas"]:
        nat.atlas(set(a[1:]))
    elif a[:1] == ["--hoja"]:
        lod = "_lod0"
        if a[1].startswith("_lod"):
            lod = a.pop(1)
        hoja(a[1], a[2:], lod)
    elif a[:1] == ["--vineta"]:
        vineta(a[1], *([(int(a[2]), int(a[3])), int(a[4])] if len(a) > 4 else []))
    else:
        for nombre in a or PIEZAS:
            exportar(nombre)
