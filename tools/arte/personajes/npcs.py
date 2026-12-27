"""NPC: silueta, ropa y paleta apagada con un color de acento por personaje."""
import math

import numpy as np

import anim
import geo
import pelo
import ropa
from ropa import st

IRON = st("metal", "3d4046")
BRONZE = st("metal", "7a5c34", rough=0.38)


# ---------- piezas comunes ----------
def base(c, skin, iris, brow=None, sleeve=1.0):
    """Cabeza, manos (y antebrazos si va arremangado), ojos y cejas."""
    arms = None if sleeve >= 0.99 else (lambda V: np.maximum(c.shoulder + (c.wrist - c.shoulder) * sleeve - 0.08
                                                           - np.abs(V[:, 0]), c.sh_z - 0.3 - V[:, 2]))
    ropa.body_skin(c, skin, arms)
    ropa.eyes(c, iris)
    if brow:
        ropa.brows(c, brow, thick=0.0034)


def skirt(c, style, top=None, bottom=None, off=0.02, flare=0.12, folds=0.02, name="skirt", **kw):
    return c.loft(name, style, top or c.waist_z + 0.01, c.ankle_z + 0.04 if bottom is None else bottom, off=off,
                  flare=flare, folds=folds, nz=26, nu=72, budget=1100, **kw)


def legs(c, pant, boot, top=None):
    ropa.pants(c, pant)
    ropa.boots(c, boot, top=top or c.knee_z - 0.12)


def shoes(c, style):
    ropa.boots(c, style, top=c.ankle_z + 0.07, cuff=False)


def grab(c, side, *meshes):
    """Piezas modeladas en la pose idle (frente -Y, piso z=0) que quedan rígidas en la mano `side`."""
    _, back = anim.idle_to_rest(c.J, c.clips, f"handslot.{side}")
    for m in meshes:
        m.V = back(m.V)


def hand_at(c, side):
    return anim.idle_to_rest(c.J, c.clips, f"handslot.{side}")[0]


def clava(c, side, *meshes):
    """Bastón o lanza: se modela parado sobre el piso, con el eje en x=y=0. En `side` queda agarrado en el puño a la altura
    ALTO_APOYO; andar.gd (`_apoya`) pone el puño ahí y deja el palo a plomo."""
    p, alto = c.J[f"handslot.{side}"], ALTO_APOYO * c.J[f"upperarm.{side}"][2]
    for m in meshes:
        m.V = m.V + (p[0], p[1], p[2] - alto)


ALTO_APOYO = 0.76


def ring(c, name, style, z, r_in, r_out, drop=0.0, thick=0.012, lift=0.0, w="head", budget=420):
    """Ala de sombrero / yelmo: anillo elíptico alrededor del cráneo."""
    cy = c.skull[0][1]
    rx, ry = c.skull[1][:2]
    th = np.arange(40) * 2 * math.pi / 40
    prof = [(r_in, 0.0), (r_out, -drop), (r_out, -drop - thick), (r_in, -thick)]
    P = np.array([np.stack([np.sin(th) * (rx + r), cy - np.cos(th) * (ry + r), z + dz + lift * np.cos(th) ** 2], 1)
                  for r, dz in prof + prof[:1]])
    V, F, UV = geo.grid(P, closed_u=True, flip=True)
    return c.add(geo.Mesh(name, V, F, UV, c.weigh(V, w), {}, style, budget=budget, sharp=40))


def dome(c, style, z, off=0.018, extra=0.02, vmin=0.0, name="dome"):
    cy = c.skull[0][1]
    rx, ry = c.skull[1][:2]
    return c.ellipsoid(name, style, (0, cy, z), (rx + off, ry + off, c.top - z + extra), "head", vmin=vmin, nu=28, nv=12,
                       budget=420)


def panel(c, name, style, z0, z1, half=0.55, off=0.045, back=False, flare=0.0):
    """Faldón plano (tabardo, delantal largo)."""
    mid = math.pi if back else 0.0
    return c.loft(name, style, z0, z1, off=off, theta=(mid - half, mid + half), nz=24, nu=20, flare=flare, folds=0.006, thick=0.008,
                  budget=350)


def over_skirt(c, style, drop, flare, off=0.055, half=0.8):
    """Delantal que sigue el vuelo de una falda `skirt(flare=…)` sin hundirse en ella."""
    z0, z1 = c.waist_z, c.knee_z - drop
    panel(c, "apron", style, z0, z1, half=half, off=off, flare=flare * ((z0 - z1) / (z0 - c.ankle_z - 0.04)) ** 1.4)


def herrero_bram(c):
    skin = st("skin", "b37f62", brow="2a1a10", brow_w=0.0062, stubble="4a2a1c", lips="8a4f45", dirt=0.22)
    hairc = st("hair", "4a2c1b", grey="8a7a6c", grey_amt=0.35)
    shirt = st("cloth", "54463a", trim="3a2e26", trim_w=0.018)
    apron = st("leather", "5e3d26", stitch=1.0, rough=0.7)
    dark = st("leather", "33231a")
    pant = st("cloth", "3a3936", mud=0.6)
    ropa.body_skin(c, skin, lambda V: np.maximum(c.elbow - 0.06 - np.abs(V[:, 0]), c.sh_z - 0.3 - V[:, 2]))
    ropa.eyes(c, "5a3a22")
    ropa.shirt(c, shirt, sleeve=0.60, vneck=0.09, off=0.01)
    ropa.pants(c, pant, off=0.008)
    ropa.boots(c, st("leather", "3a291c", mud=0.7), top=c.knee_z - 0.15)
    ropa.bracers(c, dark, trim=IRON, a=0.42, b=0.98)
    ropa.apron(c, apron, strap_style=dark, width=1.0, bib=0.5, bottom=c.knee_z - 0.06, off=0.035)
    ropa.belt(c, dark, z=c.waist_z - 0.035, height=0.085, off=0.045, buckle=IRON)
    ropa.pouch(c, apron, 1.15, off=0.065, size=(0.075, 0.04, 0.085))
    # martillo colgado a la derecha
    p = ropa.hip_point(c, -1.45, c.waist_z - 0.06, 0.09)
    c.tube("hammer_haft", st("wood", "6a5440"), [p + (0, 0, 0.03), p + (-0.02, 0, -0.33)], 0.019, n=10, w="hips", budget=80)
    c.box("hammer_head", IRON, p + (0, 0, 0.055), (0.045, 0.09, 0.042), "hips", pow_=0.28, budget=160)
    c.band("hammer_loop", dark, p[2] - 0.02, 0.05, 0.05, 0.01, theta=(-1.75, -1.15), w="hips", budget=40)
    # pañuelo color brasa al cuello
    c.band("kerchief", st("cloth", "8c4a26", trim="6e3a20"), c.neck_z - 0.045, 0.045, 0.008, 0.012, tilt=-0.025,
           w={"chest": 1.0}, xmax=0.095, budget=220)
    c.tube("kerchief_tail", st("cloth", "8c4a26"), [c.front(0.0, c.neck_z - 0.07, 0.025), c.front(0.012, c.neck_z - 0.12, 0.03),
           c.front(0.022, c.neck_z - 0.17, 0.035)], [0.035, 0.022, 0.003], n=8, squash=0.25, up=(0, -1, 0), w={"chest": 1.0})
    ropa.brows(c, hairc, thick=0.0042, angle=-0.004)
    pelo.cap(c, hairc, off=0.007, front=0.09, temple=0.04)
    pelo.short(c, hairc, n=24, length=0.085, radius=0.026, sweep=(0.0, 0.85, -0.1))
    pelo.beard(c, hairc, length=0.17, radius=0.025, n=24, cheek=0.004, off=0.011, braid_tip=BRONZE, budget=700)


def anciana_ysra(c):
    skin = st("skin", "b08f7c", lips="85605a", brow="9a948c")
    hairc = st("hair", "a8a6a4", grey="dcdad6", grey_amt=0.9)
    gown = st("cloth", "34323a", trim="232228")
    violet = st("cloth", "54406a", trim="8d84a0", trim_w=0.022, stitch=1.0)
    under = st("cloth", "4a4248", trim="54406a", trim_w=0.03)
    base(c, skin, "5a6a74", hairc)
    ropa.shirt(c, gown, sleeve=1.0, neck=0.035, bottom=c.waist_z - 0.06)
    skirt(c, gown, flare=0.07, folds=0.014)
    shoes(c, st("leather", "241c18"))
    ropa.belt(c, st("leather", "2a201c"), height=0.045, off=0.028)
    # chal en capas
    ropa.cloak(c, under, bottom=c.hip_z - 0.08, off=0.04, open_a=0.5, flare=0.05, folds=0.012, budget=800)
    ropa.shawl(c, violet, bottom=c.chest_z - 0.05, off=0.035, jag=0.045, budget=750)
    c.ellipsoid("brooch", st("metal", "b9b4a8"), c.front(0.0, c.sh_z - 0.055, 0.052), (0.024, 0.011, 0.024), "chest")
    pelo.cap(c, hairc, off=0.01, front=0.075, temple=0.03, budget=1200)
    pelo.bun(c, hairc, up=0.35, size=0.062)
    pts = [c.front(-0.085, c.eyes[2] - 0.05, 0.0) + (-0.01, 0.07, 0), c.front(-0.085, c.neck_z - 0.04, 0.03),
           c.front(-0.11, c.sh_z - 0.06, 0.11), c.front(-0.1, c.chest_z - 0.1, 0.1)]
    pelo.braid(c, hairc, pts, radius=0.024, tie=violet, turns=6)
    # bastón nudoso, más alto que la mano
    wood = st("wood", "4a3626")
    H = 1.34
    clava(c, "r", c.tube("cane", wood, [(0.012, 0, 0.0), (-0.006, 0.004, 0.45), (0.0, 0.0, 0.9), (0.0, 0.0, 1.14), (0.010, -0.006, H)],
                         [0.013, 0.016, 0.0165, 0.017, 0.024], n=10, w="handslot.r"),
          c.ellipsoid("cane_knob", st("metal", "b9b4a8"), (0.012, -0.007, H + 0.03), (0.032, 0.032, 0.036), "handslot.r"),
          c.tube("cane_ring", st("metal", "8a8478"), [(0.006, -0.003, H - 0.05), (0.008, -0.004, H - 0.02)], 0.026, n=10, w="handslot.r"))


def tabernera_lio(c):
    skin = st("skin", "c08a6e", lips="a0524c", freckles=True)
    hairc = st("hair", "8a3f22")
    blouse = st("cloth", "b8a88e", trim="8a7a62")
    wine = st("cloth", "6e2632", trim="4a1a24", stitch=1.0)
    apron = st("cloth", "a89e8a", trim="6e2632", trim_w=0.016, mud=0.25)
    base(c, skin, "4a6a3a", st("hair", "6a2f1a"), sleeve=0.58)
    ropa.shirt(c, blouse, sleeve=0.58, vneck=0.07, baggy=0.012)
    c.loft("bodice", wine, c.chest_z + 0.03, c.waist_z - 0.03, off=0.022, nz=12, nu=64, thick=0.006, w=c.weights,
           grow=False, xmax=c.shoulder - 0.02, budget=500)
    skirt(c, st("cloth", "4a3430", mud=0.4), flare=0.14, folds=0.028)
    over_skirt(c, apron, 0.16, 0.14, off=0.065, half=0.9)
    ropa.belt(c, wine, height=0.06, off=0.06)
    shoes(c, st("leather", "3a261a"))
    pelo.cap(c, hairc, off=0.012, front=0.075, temple=0.03, budget=1200)
    pelo.bun(c, hairc, up=0.85, size=0.078)
    for sx in (-1, 1):
        pelo.lock(c, hairc, pelo.scalp_point(c, sx * 0.9, 0.55), (sx * 0.4, 0.1, -1), 0.13, 0.014, gravity=0.8, w="head",
                  wave=0.008)


def mercader_tobias(c):
    skin = st("skin", "a8745a", brow="3a2a20", stubble="3a2a22", lips="8a504a")
    hairc = st("hair", "33261e", grey="8a8076", grey_amt=0.3)
    coat = st("cloth", "4c4234", trim="a87a24", trim_w=0.02, stitch=1.0, mud=0.4)
    mustard = st("cloth", "a87a24", trim="6e5018")
    leather = st("leather", "4a3020", stitch=1.0)
    base(c, skin, "3a2a1a", hairc)
    ropa.shirt(c, coat, sleeve=1.0, neck=0.02, off=0.022, baggy=0.01)
    legs(c, st("cloth", "33302c", mud=0.5), st("leather", "2e2018", mud=0.7))
    skirt(c, coat, bottom=c.knee_z - 0.2, off=0.035, flare=0.13, folds=0.022, name="coat", theta=(0.32, 2 * math.pi - 0.32))
    ropa.belt(c, leather, height=0.075, off=0.05, buckle=BRONZE)
    for i, (ang, z) in enumerate(((0.75, c.waist_z - 0.2), (-0.75, c.waist_z - 0.22), (1.6, c.waist_z - 0.12),
                                  (-1.7, c.waist_z - 0.1), (0.55, c.chest_z - 0.05), (-0.6, c.chest_z + 0.02))):
        ropa.pouch(c, mustard if i % 3 == 0 else leather, ang, z=z, off=0.085 if z < c.waist_z else 0.05,
                   size=(0.062, 0.034, 0.066), name=f"pocket{i}")
    c.band("scarf", mustard, c.neck_z - 0.04, 0.07, 0.02, 0.022, tilt=-0.02, w={"chest": 1.0}, xmax=0.1, budget=250)
    pelo.cap(c, hairc, off=0.008, front=0.08, temple=0.035)
    pelo.beard(c, hairc, length=0.045, radius=0.016, n=22, off=0.008, budget=500)
    hat = st("leather", "3c2c20", stitch=1.0)
    z = c.eyes[2] + 0.075
    dome(c, hat, z - 0.012, off=0.022, extra=0.085)
    ring(c, "brim", hat, z, 0.012, 0.17, drop=0.025, lift=0.02)
    ring(c, "hatband", mustard, z + 0.04, 0.024, 0.03, thick=0.035, budget=200)
    # armazón de mochila con fardos
    wood = st("wood", "6a5038")
    yb, top = 0.25, c.sh_z + 0.36
    for sx in (-1, 1):
        c.tube("frame", wood, [(sx * 0.17, yb - 0.03, c.waist_z - 0.02), (sx * 0.17, yb, top)], 0.018, n=8, w="chest")
    for z in (c.waist_z + 0.04, c.chest_z, top - 0.03):
        c.tube("frame", wood, [(-0.2, yb, z), (0.2, yb, z)], 0.014, n=8, w="chest")
    c.box("pack", st("cloth", "6a5c44", trim="4a3c2c", stitch=1.0), (0, yb + 0.11, c.chest_z - 0.02), (0.19, 0.1, 0.22),
          "chest", pow_=0.5, budget=300)
    c.tube("bedroll", mustard, [(-0.27, yb + 0.07, top - 0.1), (0.27, yb + 0.07, top - 0.1)], 0.085, n=14, w="chest")
    c.ellipsoid("pot", BRONZE, (0.21, yb + 0.14, c.waist_z + 0.02), (0.07, 0.07, 0.075), "chest", vmin=-1, vmax=0.3)
    for sx in (-1, 1):
        ropa.strap(c, leather, [(sx * 0.1, 0.25, c.sh_z), (sx * 0.12, 0.0, c.sh_z + 0.13), (sx * 0.13, -0.25, c.sh_z - 0.05),
                                (sx * 0.14, -0.25, c.chest_z - 0.1)], width=0.022, off=0.04, name=f"packstrap{sx}")


def exploradora_nara(c):
    skin = st("skin", "9a6248", lips="80443c", dirt=0.18, freckles=True)
    hairc = st("hair", "1e1612")
    teal = st("cloth", "2a5f5a", trim="1c403c", stitch=1.0, mud=0.3)
    tunic = st("cloth", "6a5c46", trim="4a3e2e")
    leather = st("leather", "3e281a", stitch=1.0)
    base(c, skin, "5a4018", hairc, sleeve=0.55)
    ropa.shirt(c, tunic, sleeve=0.55, vneck=0.05, bottom=c.waist_z - 0.12)
    legs(c, st("cloth", "333028", mud=0.6), st("leather", "33231a", mud=0.6), top=c.knee_z - 0.03)
    ropa.bracers(c, leather, trim=BRONZE, a=0.3, b=0.98)
    ropa.belt(c, leather, height=0.07, off=0.03, buckle=BRONZE, tilt=0.025)
    for sx in (-1, 1):
        ropa.strap(c, leather, [(sx * 0.12, -0.25, c.sh_z + 0.03), (-sx * 0.02, -0.3, c.chest_z),
                                (-sx * 0.13, -0.25, c.waist_z)], width=0.026, off=0.022, name=f"harness{sx}")
    ropa.pouch(c, leather, 1.3, off=0.05)
    ropa.pouch(c, teal, -2.3, off=0.05, size=(0.075, 0.04, 0.07), name="pouch2")
    ropa.cloak(c, teal, bottom=c.hip_z - 0.02, off=0.035, open_a=0.95, flare=0.09, folds=0.02, jag=0.07, clasp=BRONZE,
               budget=800)
    rope = st("cloth", "9a8056", weave=0.6)
    a = np.arange(21) * 2 * math.pi / 20
    p = ropa.hip_point(c, -1.35, c.waist_z - 0.13, 0.085)
    for k in range(3):
        c.tube("rope", rope, [p + (0.012 * k - 0.012, math.sin(t) * 0.085, math.cos(t) * 0.115 - 0.006 * k) for t in a], 0.014,
               n=6, w="hips", caps=False, budget=200)
    pelo.cap(c, hairc, off=0.012, front=0.07, temple=0.02, budget=1200)
    pelo.short(c, hairc, n=26, length=0.075, radius=0.024, sweep=(0.55, -0.45, -0.3))


def guardia(c):
    skin = st("skin", "b07a5c", brow="3a2418", stubble="4a3224", lips="8a4c44")
    hairc = st("hair", "5a3a22")
    gamb = st("cloth", "7a6a50", trim="5a4a36", stitch=1.0)
    blue = st("cloth", "2c4670", trim="b0a488", trim_w=0.022, mud=0.3)
    leather = st("leather", "33231a")
    base(c, skin, "3a4a5a", hairc)
    ropa.shirt(c, gamb, sleeve=1.0, off=0.026, neck=0.035, bottom=c.waist_z - 0.1)
    skirt(c, gamb, bottom=c.knee_z + 0.08, off=0.03, flare=0.04, folds=0.012, name="gambeson_skirt")
    legs(c, st("cloth", "33322e", mud=0.5), st("leather", "2a1e16", mud=0.6))
    for back in (False, True):
        panel(c, "tabard", blue, c.sh_z - 0.03, c.knee_z - 0.04, half=0.62, off=0.062, back=back, flare=0.06)
    ropa.belt(c, leather, height=0.075, off=0.065, buckle=IRON)
    ropa.bracers(c, leather, trim=IRON, a=0.35)
    steel = st("metal", "5c6068", rivets=0.05)
    z = c.eyes[2] + 0.055
    dome(c, steel, z, off=0.022, extra=0.04)
    ring(c, "kettle", steel, z + 0.008, 0.014, 0.11, drop=0.045)
    pelo.cap(c, hairc, off=0.007, front=0.02, temple=0.0, budget=500)
    clava(c, "r", c.tube("shaft", st("wood", "5a4230"), [(0, 0, 0.0), (0, 0, 2.18)], 0.0165, n=10, w="handslot.r"),
          c.tube("socket", IRON, [(0, 0, 2.12), (0, 0, 2.22)], 0.026, n=8, w="handslot.r"),
          c.tube("spearhead", st("metal", "8a8e96"), [(0, 0, 2.2), (0, 0, 2.29), (0, 0, 2.46)], [0.02, 0.052, 0.002], n=4,
                 squash=0.25, up=(0, -1, 0), w="handslot.r"))


def aldeano(c):
    skin = st("skin", "a87456", brow="4a3018", stubble="5a3a24", lips="86483e", dirt=0.3)
    hairc = st("hair", "7a5a30")
    tunic = st("cloth", "5c6438", trim="3e4426", stitch=1.0, mud=0.4)
    base(c, skin, "4a3a1a", hairc, sleeve=0.6)
    ropa.shirt(c, tunic, sleeve=0.6, vneck=0.08, off=0.014, baggy=0.01)
    skirt(c, tunic, bottom=c.knee_z + 0.12, off=0.022, flare=0.05, folds=0.014, name="tunic_skirt")
    legs(c, st("cloth", "5a4c3a", mud=0.7), st("leather", "3a291c", mud=0.8), top=c.knee_z - 0.2)
    ropa.belt(c, st("leather", "3a281a"), height=0.055, off=0.04)
    ropa.pouch(c, st("leather", "5a3c24"), 1.2, off=0.065)
    pelo.cap(c, hairc, off=0.012, front=0.07, temple=0.02, budget=1200)
    pelo.short(c, hairc, n=22, length=0.095, radius=0.028, sweep=(0.0, -0.8, -0.35))
    straw = st("cloth", "a8905a", weave=1.8, trim="7a6438")
    z = c.eyes[2] + 0.085
    dome(c, straw, z - 0.01, off=0.02, extra=0.05)
    ring(c, "brim", straw, z, 0.012, 0.1, drop=0.04)


def aldeana(c):
    skin = st("skin", "8e5c40", lips="7a3e38", brow="241810")
    hairc = st("hair", "241812")
    dressc = st("cloth", "6a5a48", trim="4a3c30", mud=0.4)
    rust = st("cloth", "9a4a26", trim="6a3018", stitch=1.0)
    base(c, skin, "3a240f", hairc, sleeve=0.7)
    ropa.shirt(c, dressc, sleeve=0.7, vneck=0.04)
    skirt(c, dressc, flare=0.11, folds=0.024)
    over_skirt(c, st("cloth", "8a8070", trim="9a4a26", mud=0.5), 0.1, 0.11, off=0.055, half=0.6)
    ropa.belt(c, rust, height=0.06, off=0.045)
    shoes(c, st("leather", "33231a", mud=0.6))
    pelo.cap(c, hairc, off=0.008, front=0.07, temple=0.02, budget=600)
    # pañuelo en la cabeza, anudado atrás
    pelo.cap(c, rust, off=0.022, rough=0.001, front=0.092, temple=0.025, nape=-0.05, budget=800)
    p = pelo.scalp_point(c, math.pi, 0.0)
    for sx in (-1, 1):
        c.tube("kerchief_tail", rust, [p + (0, 0.03, 0), p + (sx * 0.04, 0.07, -0.08), p + (sx * 0.06, 0.07, -0.19)],
               [0.03, 0.035, 0.004], n=8, squash=0.25, up=(0, 1, 0), w="head")
    pelo.braid(c, hairc, [p + (0, 0.02, -0.05), p + (0, 0.07, -0.16), (0, 0.2, c.chest_z)], radius=0.026, tie=rust, turns=6)


def sacerdote_orden(c):
    skin = st("skin", "b8917a", brow="8a847a", lips="8a5a52")
    hairc = st("hair", "8a867e", grey="cfccc4", grey_amt=0.8)
    robe = st("cloth", "b0a894", trim="9a7a30", trim_w=0.028, stitch=1.0, mud=0.3)
    gold = st("cloth", "9a7628", trim="6e5018", trim_w=0.012)
    base(c, skin, "4a5a6a", hairc)
    ropa.shirt(c, robe, sleeve=0.92, neck=0.045, off=0.018, baggy=0.035)
    skirt(c, robe, bottom=0.05, off=0.03, flare=0.13, folds=0.022, name="robe")
    for sx in (-1, 1):
        c.loft("stole", gold, c.sh_z - 0.01, c.knee_z - 0.12, off=0.058, theta=(sx * 0.42 - 0.12, sx * 0.42 + 0.12),
               nz=30, nu=6, thick=0.008, budget=250)
    c.band("collar", gold, c.sh_z + 0.03, 0.07, 0.035, 0.02, w={"chest": 1.0}, xmax=0.15, budget=300)
    ropa.belt(c, st("leather", "4a2a1c"), height=0.05, off=0.065)
    sun = st("metal", "b8902c", rough=0.3)
    p = c.front(0.0, c.chest_z + 0.02, 0.07)
    c.ellipsoid("medal", sun, p, (0.042, 0.012, 0.042), "chest", nu=24)
    for k in range(8):
        a = k * math.pi / 4
        d = np.array((math.sin(a), 0, math.cos(a)))
        c.tube("ray", sun, [p + d * 0.04, p + d * 0.078], [0.01, 0.001], n=4, w="chest", caps=False)
    shoes(c, st("leather", "33231a"))
    pelo.cap(c, hairc, off=0.008, front=0.12, temple=0.02, budget=600)
    pelo.beard(c, hairc, length=0.1, radius=0.018, n=24, off=0.007, budget=500)
    c.ellipsoid("zucchetto", gold, (0, c.skull[0][1] + 0.025, c.top - 0.028), (0.062, 0.068, 0.042), "head", vmin=0.1, nu=24, nv=8)


def maga_circulo(c):
    skin = st("skin", "c49a86", lips="7a3a50", brow="14101a")
    hairc = st("hair", "171220", grey="6a5a8a", grey_amt=0.35)
    robe = st("cloth", "2a2438", trim="6a3a9a", trim_w=0.028, motif="b49ad0", stitch=1.0)
    violet = st("cloth", "60348c", trim="3c2058")
    base(c, skin, "7a4ab8", hairc)
    ropa.shirt(c, robe, sleeve=0.82, vneck=0.11, baggy=0.02)
    for s, sx in (("l", 1), ("r", -1)):  # mangas acampanadas
        ropa.arm_tube(c, f"bell_{s}", robe, sx * (c.elbow + 0.02), sx * (c.wrist - 0.015), 0.022, flare=0.075, budget=250)
    skirt(c, robe, bottom=0.06, flare=0.16, folds=0.026, name="robe", theta=(0.22, 2 * math.pi - 0.22))
    legs(c, st("cloth", "1e1a26"), st("leather", "241a24"))
    ropa.belt(c, violet, height=0.12, off=0.035)
    c.ellipsoid("gem", st("gem", "c080ff", emis=2.5), c.front(0, c.waist_z - 0.03, 0.065), (0.032, 0.018, 0.042), "hips")
    ropa.cloak(c, st("cloth", "332a48", lining="4a2a6a", trim="6a3a9a"), bottom=0.3, off=0.05, open_a=1.15, flare=0.17,
               folds=0.03, clasp=st("metal", "8a84a0"), budget=800)
    pelo.cap(c, hairc, off=0.012, front=0.075, temple=0.025, budget=1100)
    pelo.flow(c, hairc, n=30, length=0.34, radius=0.022, th=(0.95, 2 * math.pi - 0.95))


def ingeniera_liga(c):
    skin = st("skin", "a06c50", lips="8a443c", brow="2a160c", dirt=0.25)
    hairc = st("hair", "a0502a")
    shirt = st("cloth", "9a9080", trim="6a6254")
    vest = st("leather", "5a3822", stitch=1.0)
    copper = st("metal", "b06a30", rough=0.34)
    dark = st("leather", "2a1e18")
    base(c, skin, "2a6a5a", hairc, sleeve=0.55)
    ropa.shirt(c, shirt, sleeve=0.55, vneck=0.06, baggy=0.012)
    c.loft("vest", vest, c.sh_z - 0.08, c.waist_z - 0.05, off=0.024, theta=(0.28, 2 * math.pi - 0.28), nz=16, nu=64,
           w=c.weights, grow=False, xmax=c.shoulder - 0.02, budget=600)
    legs(c, st("cloth", "3c4048", mud=0.5), st("leather", "33231a", mud=0.5), top=c.knee_z + 0.0)
    ropa.bracers(c, dark, trim=copper, a=0.45)
    ropa.belt(c, dark, height=0.085, off=0.038, buckle=copper)
    for i, ang in enumerate((0.8, 1.6, -1.6, -2.4)):
        ropa.pouch(c, vest, ang, off=0.065, size=(0.055, 0.035, 0.065), name=f"tool{i}")
    p = ropa.hip_point(c, -0.85, c.waist_z - 0.1, 0.085)
    c.tube("wrench", copper, [p + (0, 0, 0.05), p + (-0.03, -0.01, -0.22)], 0.016, n=8, w="hips")
    c.tube("wrench_jaw", copper, [p + (-0.075, -0.01, -0.27), p + (-0.04, -0.01, -0.21), p + (0.01, -0.01, -0.26)], 0.018,
           n=8, w="hips")
    pelo.cap(c, hairc, off=0.012, front=0.07, temple=0.02, budget=1100)
    pelo.flow(c, hairc, n=20, length=0.14, radius=0.026, th=(1.2, 2 * math.pi - 1.2), gravity=0.8)
    # antiparras en la frente
    z = c.eyes[2] + 0.062
    c.band("goggle_band", dark, z, 0.022, 0.02, 0.008, w="head", xmax=0.2, budget=200)
    for sx in (-1, 1):
        q = c.front(sx * 0.033, z, 0.024)
        a = np.arange(17) * 2 * math.pi / 16
        c.tube("goggle_rim", copper, [q + (math.sin(t) * 0.027, 0, math.cos(t) * 0.027) for t in a], 0.007, n=8, w="head",
               caps=False)
        c.ellipsoid("lens", st("gem", "7ac8c0"), q + (0, 0.004, 0), (0.024, 0.008, 0.024), "head")


def erudito(c):
    skin = st("skin", "c09a80", brow="6a645c", lips="8a5c54")
    hairc = st("hair", "7a746c", grey="d0ccc4", grey_amt=0.85)
    robe = st("cloth", "2f523a", trim="1e3626", trim_w=0.025, stitch=1.0)
    leather = st("leather", "5a3a22", stitch=1.0)
    base(c, skin, "3a4a3a", hairc)
    ropa.shirt(c, robe, sleeve=0.95, neck=0.04, baggy=0.018)
    skirt(c, robe, bottom=c.knee_z - 0.22, flare=0.08, folds=0.018, name="robe")
    legs(c, st("cloth", "2c2a28"), st("leather", "2a1e16"))
    ropa.belt(c, leather, height=0.05, off=0.04)
    c.band("capelet", st("cloth", "6a5a44", trim="4a3e30"), c.sh_z - 0.01, 0.09, 0.045, 0.025, tilt=-0.035,
           w={"chest": 1.0}, xmax=0.2, budget=400)
    ropa.strap(c, leather, [(0.12, -0.25, c.sh_z + 0.05), (-0.02, -0.3, c.chest_z), (-0.17, -0.22, c.waist_z - 0.03)],
               width=0.022, off=0.04, name="satchel_strap")
    p = ropa.hip_point(c, -1.3, c.waist_z - 0.13, 0.11)
    c.box("satchel", leather, p, (0.05, 0.13, 0.11), "hips", rot=ropa.rotz(0.0), pow_=0.35, budget=250)
    for k, col in enumerate(("7a2a22", "c8b890")):
        c.tube("scroll", st("cloth", col), [p + (0.0, -0.05 + 0.06 * k, 0.06), p + (0.01, -0.07 + 0.08 * k, 0.24)], 0.022,
               n=10, w="hips")
    pelo.cap(c, hairc, off=0.008, front=0.13, temple=0.0, budget=700)
    pelo.flow(c, hairc, n=16, length=0.15, radius=0.018, th=(1.5, 2 * math.pi - 1.5), up=(0.2, 0.5), gravity=0.8)
    pelo.beard(c, hairc, length=0.2, radius=0.019, n=28, off=0.007, budget=500)
    wire = st("metal", "b09040", rough=0.3)
    a = np.arange(17) * 2 * math.pi / 16
    for sx, s in ((1, "l"), (-1, "r")):
        e = c.eye[s][0]
        q = np.array((e[0], c.front(e[0] * 1.6, e[2], 0)[1] - 0.028, e[2] - 0.004))
        c.tube("lens_rim", wire, [q + (math.sin(t) * 0.023, 0, math.cos(t) * 0.023) for t in a], 0.0032, n=6, w="head",
               caps=False)
        c.tube("temple_arm", wire, [q + (sx * 0.023, 0, 0), (sx * 0.078, c.skull[0][1] - 0.01, e[2])], 0.0028, n=5, w="head")
    c.tube("bridge", wire, [(-0.012, q[1], q[2] + 0.01), (0.012, q[1], q[2] + 0.01)], 0.003, n=5, w="head")


def guardia_orden(c):
    skin = st("skin", "a06e54", brow="2a1a10", stubble="3a2418")
    white = st("cloth", "b4ac9a", trim="8a2224", trim_w=0.035, mud=0.5)
    red = st("cloth", "8a2224", trim="5a1416", stitch=1.0)
    gamb = st("cloth", "3e3a36", stitch=1.0)
    steel = st("metal", "767c86", rivets=0.055)
    leather = st("leather", "2a1c14")
    base(c, skin, "3a2a1a")
    ropa.shirt(c, gamb, sleeve=1.0, off=0.026, neck=0.04, bottom=c.waist_z - 0.1)
    skirt(c, st("metal", "4a4e54", rough=0.55), bottom=c.knee_z + 0.05, off=0.03, flare=0.05, folds=0.008, name="mail")
    legs(c, st("cloth", "2a2826", mud=0.5), steel, top=c.knee_z + 0.03)
    for back in (False, True):
        panel(c, "tabard", white, c.sh_z - 0.02, c.knee_z - 0.08, half=0.6, off=0.064, back=back, flare=0.07)
    c.box("cross_v", red, c.front(0, c.chest_z - 0.03, 0.066), (0.022, 0.01, 0.12), "chest", budget=None)
    c.box("cross_h", red, c.front(0, c.chest_z + 0.02, 0.07), (0.075, 0.01, 0.022), "chest", budget=None)
    ropa.belt(c, leather, height=0.08, off=0.07, buckle=IRON)
    ropa.bracers(c, steel, a=0.2, off=0.022)
    for s in "lr":
        ropa.pauldron(c, steel, s, size=1.1, layers=3, trim=BRONZE)
    # yelmo cerrado
    cy = c.skull[0][1]
    rx, ry = c.skull[1][:2]
    z = c.eyes[2]
    c.ellipsoid("helm", steel, (0, cy, z - 0.005), (rx + 0.03, ry + 0.032, c.top - z + 0.055), "head", vmin=-0.8, nu=32,
                nv=20, pow_=0.85, budget=700)
    black = st("leather", "08070a", rough=0.9)
    front = cy - ry - 0.032
    c.box("slit", black, (0, front + 0.004, z + 0.004), (0.075, 0.012, 0.009), "head", budget=None)
    c.box("nasal", BRONZE, (0, front - 0.004, z - 0.035), (0.009, 0.012, 0.075), "head", budget=None)
    c.tube("crest", red, [(0, front + 0.05, c.top + 0.04), (0, cy, c.top + 0.12), (0, cy + ry + 0.07, c.top + 0.0),
                          (0, cy + ry + 0.1, c.top - 0.16)], [0.015, 0.05, 0.045, 0.004], n=10, squash=0.35, up=(1, 0, 0), w="head")
    # escudo en la izquierda, espada en la derecha
    h = hand_at(c, "l")
    p = h + (0.075, -0.03, 0.08)
    grab(c, "l", c.ellipsoid("shield", red, p, (0.028, 0.24, 0.35), "handslot.l", pow_=0.75, nu=28, nv=14, budget=420),
         c.ellipsoid("boss", BRONZE, p + (0.028, 0, 0.03), (0.035, 0.07, 0.07), "handslot.l"),
         c.box("shield_v", white, p + (0.025, 0, 0), (0.008, 0.025, 0.31), "handslot.l", budget=None))
    h = hand_at(c, "r")
    d = np.array((-0.03, -0.55, -0.83))
    grab(c, "r", c.tube("grip", leather, [h - d * 0.09, h + d * 0.06], 0.019, n=8, w="handslot.r"),
         c.box("guard", BRONZE, h + d * 0.075, (0.085, 0.018, 0.018), "handslot.r", budget=None),
         c.tube("blade", st("metal", "9aa0a8"), [h + d * 0.08, h + d * 0.62, h + d * 0.74], [0.034, 0.028, 0.001], n=4,
                squash=0.22, up=(0, -0.83, 0.55), w="handslot.r"))


def adepto_circulo(c):
    skin = st("skin", "a8a0a4", brow="14101a", lips="5a4050")
    robe = st("cloth", "221e2c", trim="4a2a5a", trim_w=0.025, mud=0.6)
    plum = st("cloth", "5a1e58", trim="34103a", stitch=1.0)
    dark = st("leather", "1c1418")
    glow = st("gem", "e040d0", emis=3.0)
    base(c, skin, "e040d0")
    ropa.shirt(c, robe, sleeve=0.95, neck=0.04, baggy=0.015)
    skirt(c, robe, bottom=c.knee_z - 0.18, flare=0.11, folds=0.026, name="robe", jag=0.14)
    legs(c, st("cloth", "17141c"), dark)
    ropa.bracers(c, dark, trim=IRON, a=0.2)
    ropa.belt(c, plum, height=0.1, off=0.04)
    for back in (False, True):
        panel(c, "sash", plum, c.waist_z - 0.02, c.knee_z - 0.1, half=0.26, off=0.06, back=back)
    ropa.hood(c, st("cloth", "2c2438", lining="100c16", trim="5a1e58"), up=True, deep=0.055, off=0.035)
    c.band("mask", plum, c.mouth[2] - 0.004, 0.085, 0.008, 0.008, tilt=0.012, w="head", xmax=0.2, budget=300)
    p = c.front(0, c.chest_z + 0.03, 0.04)
    c.ellipsoid("sigil", glow, p, (0.03, 0.016, 0.045), "chest", pow_=1.6)
    for sx in (-1, 1):
        ropa.strap(c, dark, [(sx * 0.13, -0.2, c.sh_z + 0.05), p + (0, 0.02, 0)], width=0.012, off=0.026, name=f"cord{sx}")
    h = hand_at(c, "r")
    grab(c, "r", c.ellipsoid("orb", glow, h + (-0.02, -0.05, 0.02), (0.045, 0.045, 0.045), "handslot.r", nu=16, nv=10))


def _f(height, female=False, old=0.0, muscle=0.0, weight=0.0, seed=1, wrinkles=None, enemy=False, anims=None, puno="", **detail):
    d = {k.replace("__", "/").replace("_", "-"): v for k, v in detail.items()}
    return dict(height=height, seed=seed, wrinkles=old * 0.8 if wrinkles is None else wrinkles, enemy=enemy,
                anims=anims or {}, rig=dict(puno=puno), morph=dict(female=female, old=old, muscle=muscle, weight=weight, ideal=0.5, detail=d))


CHARS = {
    "herrero_bram": dict(
        fn=herrero_bram, height=1.90, seed=4, wrinkles=0.35, rig=dict(puno="r"),
        morph=dict(female=False, old=0.35, muscle=1.0, weight=0.5, height=0.0, ideal=0.5,
                   detail={"nose/nose-scale-horiz-incr": 0.6, "nose/nose-volume-incr": 0.5, "nose/nose-hump-incr": 0.5,
                           "forehead/forehead-trans-forward": 0.35, "eyebrows/eyebrows-trans-down": 0.5,
                           "chin/chin-width-incr": 0.8, "head/head-square": 0.7, "neck/neck-scale-horiz-incr": 0.8,
                           "neck/neck-scale-depth-incr": 0.6, "torso/torso-scale-horiz-incr": 0.5,
                           "measure/measure-shoulder-dist-incr": 0.6, "measure/measure-upperarm-circ-incr": 0.6,
                           "measure/measure-lowerarm-length-incr": 0.0}),
        anims={"work": "work_martillo"}),
    "anciana_ysra": dict(fn=anciana_ysra, **_f(1.80, True, puno="r", old=1.0, muscle=-0.6, weight=-0.8, seed=2, wrinkles=1.0,
        nose__nose_hump_incr=0.7, nose__nose_scale_vert_incr=0.5, cheek__cheek_bones_incr=0.8, cheek__cheek_volume_decr=0.8,
        head__head_oval=0.6, chin__chin_height_incr=0.4, neck__neck_scale_vert_incr=0.4)),
    "tabernera_lio": dict(fn=tabernera_lio, **_f(1.66, True, old=0.3, weight=1.0, seed=3, head__head_round=0.9,
        cheek__cheek_volume_incr=0.8, nose__nose_scale_vert_decr=0.5, mouth__mouth_angles_up=0.6,
        hip__hip_scale_horiz_incr=0.8, stomach__stomach_pregnant_incr=0.15, torso__torso_scale_depth_incr=0.5)),
    "mercader_tobias": dict(fn=mercader_tobias, **_f(1.78, old=0.45, weight=0.6, seed=5, nose__nose_width1_incr=0.7,
        nose__nose_volume_incr=0.7, head__head_round=0.5, chin__chin_prominent_incr=-0.0, cheek__cheek_volume_incr=0.5)),
    "exploradora_nara": dict(fn=exploradora_nara, **_f(1.74, True, muscle=0.4, weight=-0.2, seed=6,
        head__head_invertedtriangular=0.5, cheek__cheek_bones_incr=0.6, nose__nose_point_up=0.5,
        eyes__eye_corner2_up=0.5, chin__chin_width_decr=0.3)),
    "guardia": dict(fn=guardia, **_f(1.86, puno="r", old=0.2, muscle=0.7, weight=0.25, seed=7, head__head_square=0.6,
        chin__chin_prominent_incr=0.5, nose__nose_width2_incr=0.4)),
    "aldeano": dict(fn=aldeano, **_f(1.76, old=0.35, muscle=0.2, weight=-0.3, seed=8, head__head_triangular=0.4,
        nose__nose_point_width_incr=0.6, mouth__mouth_scale_horiz_incr=0.4, cheek__cheek_bones_incr=0.4)),
    "aldeana": dict(fn=aldeana, **_f(1.68, True, old=0.2, weight=0.2, seed=9, head__head_oval=0.4,
        nose__nose_width1_incr=0.6, mouth__mouth_upperlip_volume_incr=0.5, mouth__mouth_lowerlip_volume_incr=0.5)),
    "sacerdote_orden": dict(fn=sacerdote_orden, **_f(1.82, old=0.7, weight=0.35, seed=10, wrinkles=0.7,
        head__head_scale_vert_incr=0.4, nose__nose_greek_incr=0.5, eyebrows__eyebrows_trans_down=0.5)),
    "maga_circulo": dict(fn=maga_circulo, **_f(1.77, True, old=0.15, weight=-0.4, seed=11, chin__chin_height_incr=0.4,
        cheek__cheek_bones_incr=0.7, eyes__eye_corner2_up=0.7, eyebrows__eyebrows_angle_up=0.7, nose__nose_scale_horiz_decr=0.4)),
    "ingeniera_liga": dict(fn=ingeniera_liga, **_f(1.70, True, muscle=0.5, weight=0.3, seed=12, head__head_square=0.4,
        nose__nose_point_up=0.7, mouth__mouth_angles_up=0.4, chin__chin_width_incr=0.3)),
    "erudito": dict(fn=erudito, **_f(1.70, old=0.85, muscle=-0.7, weight=-0.6, seed=13, wrinkles=0.85,
        nose__nose_scale_vert_incr=0.7, nose__nose_hump_incr=0.4, forehead__forehead_scale_vert_incr=0.6,
        cheek__cheek_volume_decr=0.6)),
    "guardia_orden": dict(fn=guardia_orden, **_f(1.92, puno="lr", muscle=0.9, weight=0.5, seed=14, enemy=True, head__head_square=0.7)),
    "adepto_circulo": dict(fn=adepto_circulo, **_f(1.80, muscle=-0.3, weight=-0.7, seed=15, enemy=True,
        cheek__cheek_volume_decr=1.0, cheek__cheek_bones_incr=0.6, eyebrows__eyebrows_angle_up=0.8)),
}
