"""Custodio de Ceniza (jefe, 3.4 m): placas carbonizadas rajadas con luz fundida, yelmo-brasero encendido,
mandoble encadenado y capa de ceniza."""
import math

import numpy as np

import anims
import core
import garb
import sdf
from human import joints

POSES = [("walk", 0.25, 35), ("attack_a", 0.55, 35), ("attack_a", 0.70, 60), ("taunt", 0.45, 15)]
J = joints(hips=1.52, spine=1.72, chest=2.05, neck=2.68, neck_y=-0.08, shoulder=0.52, sh_z=2.55,
           upper=0.58, fore=0.58, hand=0.20, hip_w=0.27, knee=0.84, ankle=0.20, foot_fwd=0.26, stance=0.12)
MOLTEN = "ff6a14"


def build(cid="custodio", pal=None):
    pal = pal or {}
    glow = pal.get("molten", MOLTEN)
    c = core.Creature(cid, tex=2048, emis=4.0)
    c.J = J
    c.mouth, c.centre = (0, -0.75, 2.6), (0, 0, 2.0)
    c.mats = dict(
        plate=dict(c="56504c", c2="2a2624", kind="metal", rough=0.5, metal=0.65, rust="8a827a", rusty=0.5, hi=1.0, cav=0.6,
                   crack_glow=(glow, 2.6, 0.026, -0.12)),
        trim=dict(c="b88a44", c2="7a5626", kind="metal", rough=0.38, metal=0.95, rust="3a2a18", rusty=0.2, cav=0.5),
        iron=dict(c="55565a", kind="metal", rough=0.45, metal=0.9, rusty=0.5),
        under=dict(c="1a1210", c2="0c0908", kind="stone", rough=0.95, crack_glow=(glow, 6, 0.07, 0.1)),
        cape=dict(c="3e3836", c2="1e1b1a", kind="cloth", rough=0.97, burn_hem=0.09, hem_glow=glow, cav=0.6),
        tabard=dict(c="6a201a", c2="3c120f", kind="cloth", rough=0.95, burn_hem=0.07, hem_glow=glow, trim="9a7a3a"),
        coal=dict(c="14100e", c2="050404", kind="stone", crack_glow=(glow, 11, 0.16, 0.4)),
        hot=dict(c="ffb040", glow=("ffa030", 1.15)),
        flame=dict(c=glow, glow=(glow, 1.1)),
    )

    def part(name, bone, tris, mat="plate", voxel=0.016, noise=((0.004, 12, 3),), k=0.012):
        return c.body(name, voxel, int(tris * 0.68), mat, bone=bone, rigid=bone, k=k, noise=noise, sharp=35)

    def spike(p, a, b, r):
        p.cap(a, b, r, 0.006, k=0.006)

    # núcleo interno fundido (se ve entre las placas)
    u = c.body("under", 0.018, 1200, "under", bone="spine", k=0.06, noise=((0.012, 8, 4),))
    u.cap((0, 0, 1.48), (0, 0, 1.80), 0.22, 0.24, bone="spine")
    u.cap((0, 0, 1.92), (0, 0, 2.36), 0.30, 0.34, bone="chest")
    u.cap((-0.46, 0, 2.55), (0.46, 0, 2.55), 0.15, bone="chest")
    # peto en quilla, con brecha fundida en el pecho
    t = part("cuirass", "chest", 3600, voxel=0.015)
    t.box((0, -0.03, 2.33), (0.50, 0.36, 0.36), (4, 0, 0), round_=0.15, taper=0.38)
    t.ell((0, -0.25, 2.38), (0.36, 0.20, 0.30))
    t.box((0, -0.45, 2.34), (0.020, 0.10, 0.26), round_=0.008)                                      # quilla
    t.ell((0, -0.47, 2.30), (0.095, 0.11, 0.135), sub=True, k=0.012, mat="under")                  # horno
    t.box((0, 0.20, 2.60), (0.38, 0.22, 0.13), (-16, 0, 0), round_=0.08)
    for x in (-1, 1):
        for i in range(3):
            t.box((x * (0.22 - i * 0.02), -0.40 + i * 0.045, 2.14 - i * 0.085), (0.17, 0.03, 0.028), (10, x * 18, -x * 16), round_=0.012)
    hrt = part("heart", "chest", 300, "hot", 0.01, ((0.012, 20, 5),))
    hrt.ell((0, -0.36, 2.30), (0.062, 0.05, 0.095))
    frame = part("frame", "chest", 900, "trim", 0.01, ((0.002, 30, 2),), 0.006)
    frame.torus((0, -0.435, 2.31), 0.135, 0.024, (90, 0, 0))
    for x in (-0.045, 0.045):
        frame.cap((x, -0.465, 2.44), (x, -0.465, 2.18), 0.012)
    gor = part("gorget", "chest", 900)
    gor.torus((0, -0.05, 2.66), 0.21, 0.075, (10, 0, 0))
    gt = part("gorget_trim", "chest", 500, "trim", 0.01)
    gt.torus((0, -0.06, 2.72), 0.19, 0.022, (10, 0, 0))
    # abdomen segmentado, cinturón y escarcelas
    for i, z in enumerate((1.90, 1.78, 1.66)):
        p = part(f"lame{i}", "spine", 500)
        p.torus((0, -0.01, z), 0.235 + i * 0.012, 0.058)
    belt = part("belt", "hips", 900, "trim", 0.012, ((0.003, 24, 2),))
    belt.torus((0, 0, 1.56), 0.32, 0.055)
    belt.ell((0, -0.37, 1.55), (0.12, 0.05, 0.11))
    belt.ell((0, -0.41, 1.55), (0.05, 0.03, 0.05), mat="hot")
    pv = part("pelvis", "hips", 800, "under")
    pv.box((0, 0, 1.44), (0.28, 0.20, 0.17), round_=0.08)
    for x, y, rz in ((-0.36, -0.10, -55), (0.36, -0.10, 55), (-0.27, 0.22, -140), (0.27, 0.22, 140)):
        f = part(f"tasset{x}{y}", "upperleg.l" if x > 0 else "upperleg.r", 600)
        f.box((x * 1.08, y, 1.28), (0.17, 0.05, 0.24), (0, 0, rz), round_=0.03, taper=0.4, chisel=3)
    c.sheet(garb.robe("tabard", J, [(1.55, 0.20, 0.36, 0.0), (1.05, 0.20, 0.42, 0.0), (0.50, 0.24, 0.44, 0.0)], "tabard",
                      folds=0.012, arc=(-0.55, 0.55), nu=18, nv=22, ragged=0.4, seed=4, follow=0.55))
    # yelmo con visera en T y corona-brasero
    hd = part("helm", "head", 1800, voxel=0.01, k=0.015)
    hd.ell((0, -0.13, 2.86), (0.175, 0.19, 0.20))
    hd.box((0, -0.24, 2.79), (0.125, 0.10, 0.11), (8, 0, 0), round_=0.04, taper=0.45)
    hd.box((0, -0.315, 2.885), (0.15, 0.04, 0.028), (16, 0, 0), round_=0.012)
    hd.box((0, -0.34, 2.845), (0.115, 0.075, 0.020), sub=True, k=0.004, mat="under")
    hd.box((0, -0.35, 2.78), (0.020, 0.09, 0.075), sub=True, k=0.004, mat="under")
    eye = part("eye", "head", 150, "hot", 0.007, (), 0.004)
    eye.box((0, -0.285, 2.845), (0.105, 0.018, 0.018), round_=0.008)
    cr = part("brazier", "head", 2400, "iron", 0.01, ((0.003, 26, 2),), 0.01)
    cr.torus((0, -0.11, 3.00), 0.19, 0.035)
    cr.torus((0, -0.11, 3.11), 0.25, 0.030)
    for i in range(8):
        a = math.tau * i / 8 + math.tau / 16
        sx, sy = math.sin(a), -math.cos(a)
        cr.limb([(sx * 0.18, -0.11 + sy * 0.18, 2.99), (sx * 0.25, -0.11 + sy * 0.25, 3.11),
                 (sx * 0.31, -0.11 + sy * 0.31, 3.27 + 0.05 * (i % 2))], [0.028, 0.025, 0.004])
    co = part("coals", "head", 700, "coal", 0.012, ((0.018, 16, 7),), 0.02)
    co.ell((0, -0.11, 3.04), (0.17, 0.17, 0.08))
    rng = np.random.default_rng(3)
    flames = []
    for i in range(22):
        a, r = rng.uniform(0, 6.283), math.sqrt(rng.random()) * 0.15
        base = np.array((math.sin(a) * r, -0.11 - math.cos(a) * r, 3.07))
        hgt = rng.uniform(0.14, 0.40) * (1.15 - r * 3)
        mid = base + (rng.uniform(-0.03, 0.03), rng.uniform(-0.02, 0.05), hgt * 0.6)
        tip = mid + (rng.uniform(-0.05, 0.05), rng.uniform(0.0, 0.09), hgt * 0.55)
        flames.append(sdf.tube(f"fl{i}", [base, mid, tip], [rng.uniform(0.022, 0.045), 0.022, 0.001], "head", "flame", seg=4, smooth_=False))
    c.sheet(flames)
    # hombreras en capas, brazos, guanteletes y piernas
    for s, x in (("l", 1), ("r", -1)):
        p = part(f"pauld{s}", f"upperarm.{s}", 1900, voxel=0.014)
        p.ell((x * 0.72, 0.0, 2.70), (0.33, 0.34, 0.24), (0, x * 22, 0))
        p.ell((x * 0.70, 0.0, 2.56), (0.31, 0.33, 0.20), (0, x * 22, 0), sub=True, k=0.01, mat="under")
        p.ell((x * 0.82, 0.0, 2.60), (0.24, 0.28, 0.13), (0, x * 38, 0))
        p.ell((x * 0.90, 0.0, 2.49), (0.18, 0.23, 0.09), (0, x * 52, 0))
        for dx, dy, h in ((0.66, 0.0, 0.34), (0.82, 0.12, 0.26), (0.82, -0.12, 0.22)):
            spike(p, (x * dx, dy, 2.86), (x * (dx + 0.16), dy * 1.6, 2.86 + h), 0.07)
        rim = part(f"prim{s}", f"upperarm.{s}", 600, "trim", 0.011)
        rim.torus((x * 0.74, 0.0, 2.645), 0.30, 0.024, (0, x * 22, 0))
        a = part(f"arm{s}", f"upperarm.{s}", 500, "under")
        a.cap((x * 0.56, 0, 2.55), (x * 1.10, 0.01, 2.55), 0.16, 0.12)
        b = part(f"brace{s}", f"upperarm.{s}", 600)
        b.cap((x * 0.82, 0, 2.55), (x * 1.00, 0, 2.55), 0.175, 0.15)
        f = part(f"fore{s}", f"lowerarm.{s}", 1500)
        f.ell((x * 1.13, 0.05, 2.55), (0.14, 0.15, 0.14))
        spike(f, (x * 1.11, 0.14, 2.55), (x * 1.00, 0.38, 2.62), 0.07)
        f.cap((x * 1.22, 0.01, 2.55), (x * 1.62, 0.01, 2.55), 0.13, 0.19)
        f.box((x * 1.60, 0.01, 2.55), (0.07, 0.20, 0.20), round_=0.05, chisel=3)
        cu = part(f"cuff{s}", f"lowerarm.{s}", 350, "trim", 0.01)
        cu.torus((x * 1.56, 0.01, 2.55), 0.19, 0.028, (0, 90, 0))
        h = part(f"fist{s}", f"hand.{s}", 1100, voxel=0.01, k=0.006)
        h.box((x * 1.79, 0.0, 2.55), (0.11, 0.15, 0.11), round_=0.05)
        for i in range(4):
            y = -0.10 + i * 0.067
            h.cap((x * 1.86, y, 2.60), (x * 1.99, y, 2.55), 0.038, 0.034, k=0.004)
            h.cap((x * 1.99, y, 2.55), (x * 1.91, y, 2.45), 0.034, 0.028, k=0.004)
        h.cap((x * 1.76, -0.14, 2.50), (x * 1.90, -0.16, 2.43), 0.052, 0.036)
        th = part(f"thigh{s}", f"upperleg.{s}", 800)
        th.cap((x * 0.27, 0, 1.45), (x * 0.33, -0.01, 0.93), 0.175, 0.125)
        kn = part(f"knee{s}", f"lowerleg.{s}", 500, voxel=0.012)
        kn.ell((x * 0.33, -0.10, 0.85), (0.12, 0.10, 0.13))
        spike(kn, (x * 0.33, -0.17, 0.88), (x * 0.34, -0.33, 1.02), 0.055)
        sh = part(f"shin{s}", f"lowerleg.{s}", 1100)
        sh.cap((x * 0.34, 0.0, 0.80), (x * 0.39, 0.02, 0.25), 0.12, 0.19)
        sh.box((x * 0.38, -0.13, 0.50), (0.025, 0.06, 0.28), (8, 0, 0), round_=0.012)
        kt = part(f"ktrim{s}", f"lowerleg.{s}", 300, "trim", 0.01)
        kt.torus((x * 0.33, -0.10, 0.85), 0.118, 0.022, (90, 0, 0))
        st = part(f"strim{s}", f"lowerleg.{s}", 300, "trim", 0.01)
        st.torus((x * 0.385, 0.018, 0.30), 0.19, 0.026)
        tt = part(f"ttrim{s}", f"upperleg.{s}", 250, "trim", 0.01)
        tt.torus((x * 0.31, -0.005, 1.12), 0.155, 0.020, (0, -x * 7, 0))
        ft = part(f"foot{s}", f"foot.{s}", 700)
        ft.box((x * 0.40, -0.08, 0.12), (0.17, 0.26, 0.12), round_=0.07)
        ft.box((x * 0.40, -0.34, 0.085), (0.13, 0.11, 0.08), round_=0.05, taper=-0.2)
        ft.cap((x * 0.40, -0.40, 0.07), (x * 0.40, -0.54, 0.03), 0.06, 0.008)
    # mandoble en la mano derecha, hoja hacia el frente
    h = J["hand.r"]
    x0, z0 = h[0] - 0.09, h[2]
    bl = part("blade", "hand.r", 2600, "plate", 0.011, ((0.003, 30, 6),), 0.006)
    bl.box((x0, -1.02, z0), (0.040, 0.78, 0.19), round_=0.01, chisel=3)
    bl.box((x0, -1.90, z0), (0.037, 0.20, 0.134), (45, 0, 0), round_=0.006)
    bl.box((x0, -1.05, z0), (0.07, 0.68, 0.032), sub=True, k=0.006, mat="under")                     # canal fundido
    for y, z, r in ((-0.75, 0.16, 0.07), (-1.35, -0.16, 0.085), (-1.62, 0.16, 0.05)):
        bl.ell((x0, y, z0 + z), (0.08, r, r * 0.8), sub=True, k=0.004)
    gd = part("hilt", "hand.r", 900, "trim", 0.011)
    gd.box((x0, -0.21, z0), (0.055, 0.04, 0.27), round_=0.02)
    for dz in (-0.29, 0.29):
        gd.ell((x0, -0.23, z0 + dz), (0.055, 0.055, 0.055))
    gd.cap((x0, -0.18, z0), (x0, 0.30, z0), 0.038)
    gd.ell((x0, 0.34, z0), (0.07, 0.07, 0.07))
    # cadenas: enrolladas en la hoja, colgando al antebrazo y cruzando el torso
    wrap = [(x0 + 0.055 * math.cos(q), -0.32 - q / (math.tau * 3.5) * 1.0, z0 + 0.215 * math.sin(q)) for q in np.linspace(0, math.tau * 3.5, 60)]
    for i in range(len(wrap) - 1):
        if i % 3 == 0:
            c.sheet(sdf.chain(f"wr{i}", wrap[i], wrap[min(i + 3, len(wrap) - 1)], "hand.r", "iron", link=0.075, thick=0.014))
    c.sheet(sdf.chain("hang", (x0, -0.30, z0 - 0.16), (-1.36, 0.0, 2.38), lambda t: "hand.r" if t < 0.5 else "lowerarm.r",
                      "iron", link=0.085, thick=0.015, sag=0.34))
    c.sheet(sdf.chain("sash", (0.50, -0.36, 2.55), (-0.30, -0.42, 1.62), lambda t: "chest" if t < 0.6 else "spine",
                      "iron", link=0.10, thick=0.018, sag=0.02))
    c.sheet(sdf.chain("hip", (-0.33, -0.20, 1.55), (0.36, -0.18, 1.55), "hips", "iron", link=0.085, thick=0.015, sag=0.28))
    # capa de ceniza
    c.sheet(garb.robe("cape", J, [(2.70, 0.48, 0.30, 0.10), (2.30, 0.62, 0.38, 0.20), (1.55, 0.62, 0.40, 0.30),
                                  (0.75, 0.82, 0.48, 0.38), (0.12, 0.98, 0.56, 0.45)], "cape",
                      folds=0.06, nfold=8, nu=56, nv=30, arc=(math.pi - 1.3, math.pi + 1.3), ragged=0.34, seed=6,
                      holes=0.07, follow=0.35))

    def overlay(rot, clip, t):
        for s, x in (("l", 1), ("r", -1)):
            rot(f"upperarm.{s}", anims.anim.Y, -x * 0.16)
        if clip not in ("death", "spawn"):
            rot("spine", anims.anim.X, 0.05)

    anims.humanoid(c, table=dict(
        walk=("Walking_D_Skeletons", 1.7), run=("Running_A", 0.95), idle=("Idle", 3.6),
        attack_a=("2H_Melee_Attack_Chop", "hit"), attack_b=("1H_Melee_Attack_Slice_Horizontal", "hit"),
        attack_c=("1H_Melee_Attack_Slice_Diagonal", "hit"), cast_big=("Spellcast_Raise", 1.8),
        summon=("Spellcast_Summon", 1.8), block=("Blocking", None), hit=("Hit_A", 0.4), stagger=("Hit_B", 1.3),
        death=("Death_C_Skeletons", 2.6), spawn=("Skeletons_Awaken_Standing", 2.4), taunt=("Taunt_Longer", 2.4)),
        overlay=overlay)
    return c
