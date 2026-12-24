"""Esbirro óseo: esqueleto chico mal articulado, atado con alambre, hoja oxidada fundida a la mano."""
import numpy as np

import anims
import core
import garb
import sdf
from human import joints

POSES = [("walk", 0.3, 35), ("attack_a", 0.55, 35), ("attack_a", 0.69, 60), ("run", 0.4, 90)]
J = joints(hips=0.76, spine=0.86, chest=1.02, neck=1.25, neck_y=-0.09, shoulder=0.17, sh_z=1.18,
           upper=0.27, fore=0.28, hand=0.07, hip_w=0.10, knee=0.42, ankle=0.07, foot_fwd=0.12, stance=0.04)


def build(cid="esbirro_oseo", pal=None):
    pal = pal or {}
    c = core.Creature(cid, tex=1024, emis=5.0)
    c.J = J
    c.mouth, c.centre = (0, -0.3, 1.15), (0, 0, 0.9)
    eye = pal.get("eye", "5dffb0")
    c.mats = dict(
        bone=dict(c=pal.get("bone", "d8c9a2"), c2=pal.get("bone2", "a8916a"), kind="bone", rough=0.7, cav=0.55, moss=pal.get("moss", 0), frost=pal.get("frost", 0)),
        dark=dict(c="2a2019", kind="bone"),
        wire=dict(c="4a4640", kind="metal", rough=0.45, metal=0.85),
        iron=dict(c="55585c", kind="metal", rough=0.45, metal=0.85, rusty=0.85, rust="6a3a20", hi=0.9),
        rag=dict(c=pal.get("rag", "3a2a24"), kind="cloth", rough=0.95, burn_hem=0.03),
        eye=dict(c=eye, glow=(eye, 1.0)),
    )
    H = lambda n: J[n]
    b = c.body("spine", 0.006, 1300, "bone", bone="chest", k=0.012, blend=0.02)
    for i, z in enumerate(np.linspace(0.78, 1.22, 11)):
        y = 0.04 + 0.05 * np.sin((z - 0.78) / 0.44 * 3.0)
        bone = "hips" if z < 0.85 else "spine" if z < 1.0 else "chest"
        b.ell((0, y, z), (0.030, 0.032, 0.020), bone=bone)
        b.cap((0, y, z), (0, y + 0.065, z - 0.015), 0.013, 0.004, bone=bone)
    for x in (-1, 1):
        for i, (z, w) in enumerate(((1.17, 0.11), (1.115, 0.135), (1.06, 0.13), (1.005, 0.11))):
            drop = 0.05 * (x > 0 and i == 3)  # una costilla salida
            b.limb([(x * 0.015, 0.07, z), (x * w, 0.02, z - 0.015), (x * w * 0.9, -0.08 - drop, z - 0.05),
                    (x * (0.02 + drop), -0.11 - drop * 2, z - 0.055 - drop)], [0.016, 0.013, 0.012, 0.007], ["chest"])
    b.cap((0, -0.11, 1.14), (0, -0.115, 0.99), 0.020, 0.012, bone="chest")
    pv = c.body("pelvis", 0.006, 500, "bone", bone="hips", rigid="hips", k=0.02)
    pv.ell((0, 0.02, 0.77), (0.105, 0.065, 0.065))
    for x in (-1, 1):
        pv.ell((x * 0.085, 0.035, 0.80), (0.055, 0.03, 0.075), (0, x * 30, 0))
        pv.ell((x * 0.05, -0.03, 0.755), (0.028, 0.05, 0.028), sub=True, k=0.006, mat="dark")
    hd = c.body("skull", 0.0055, 1300, "bone", bone="head", rigid="head", k=0.014, noise=((0.002, 50, 1),))
    tilt = 0.035  # cabeza ladeada
    hd.cap((0, 0.02, 1.22), (tilt * 0.6, -0.08, 1.32), 0.022, 0.028)
    hd.ell((tilt, -0.09, 1.38), (0.092, 0.105, 0.09), (8, 13, 0))
    hd.ell((tilt, -0.155, 1.325), (0.062, 0.05, 0.048), (0, 13, 0))
    for x, r in ((-1, 0.030), (1, 0.024)):
        hd.ell((tilt + x * 0.036, -0.195, 1.362 - x * 0.008), (r, 0.038, r), sub=True, k=0.005, mat="dark")
    hd.cap((tilt, -0.20, 1.345), (tilt, -0.21, 1.318), 0.004, 0.011, sub=True, k=0.002, mat="dark")
    hd.box((tilt, -0.20, 1.288), (0.055, 0.045, 0.007), (0, 13, 0), round_=0.003, sub=True, k=0.002, mat="dark")
    jw = c.body("jawb", 0.0045, 300, "bone", bone="head", rigid="head", k=0.008)
    jw.limb([(tilt - 0.06, -0.085, 1.305), (tilt - 0.042, -0.165, 1.245), (tilt, -0.19, 1.232),
             (tilt + 0.045, -0.16, 1.252), (tilt + 0.065, -0.08, 1.32)], [0.012, 0.014, 0.016, 0.014, 0.012])
    ey = c.body("eyes", 0.003, 120, "eye", bone="head", rigid="head", k=0.001)
    ey.ell((tilt - 0.036, -0.170, 1.368), (0.013, 0.008, 0.012))
    ey.ell((tilt + 0.036, -0.170, 1.352), (0.009, 0.007, 0.008))
    teeth = [sdf.shard(f"tt{i}", (tilt - 0.036 + i * 0.0145, -0.19 + abs(i - 2.5) * 0.006, 1.29), (tilt - 0.036 + i * 0.0145, -0.194 + abs(i - 2.5) * 0.006, 1.262), 0.006, "head", "bone", seed=i) for i in range(6)]
    c.sheet(teeth)
    for s, x in (("l", 1), ("r", -1)):
        a, e, h = H(f"upperarm.{s}"), H(f"lowerarm.{s}"), H(f"hand.{s}")
        arm = c.body(f"arm{s}", 0.006, 550, "bone", bone=f"upperarm.{s}", k=0.01, blend=0.012)
        arm.ell(a, (0.042, 0.036, 0.036), bone=f"upperarm.{s}")
        mid = (a + e) / 2 + (0, 0.02 * x, 0.012)
        arm.limb([a, mid, e], [0.022, 0.015, 0.024], [f"upperarm.{s}"])
        arm.limb([e + (0, 0.018, 0), h + (0, 0.02, 0)], [0.015, 0.012], [f"lowerarm.{s}"])
        arm.limb([e + (0, -0.018, 0), h + (0, -0.016, 0)], [0.012, 0.016], [f"lowerarm.{s}"])
        arm.ell(e, (0.030, 0.030, 0.030), bone=f"lowerarm.{s}")
        hand = c.body(f"hand{s}", 0.0045, 500, "bone", bone=f"hand.{s}", rigid=f"hand.{s}", k=0.006)
        if x > 0:
            garb.skeletal_hand(hand, J, s, r=0.010, spread=0.022, length=0.085, claw=0.035)
        else:  # muñón crecido alrededor de la hoja
            hand.ell(h + (x * 0.05, 0, 0), (0.05, 0.045, 0.04))
            for k in range(4):
                hand.cap(h + (x * 0.01, -0.02 + 0.013 * k, 0.02), h + (x * 0.09, -0.07, 0.03 - 0.02 * k), 0.011, 0.007)
        hp, kn, an = H(f"upperleg.{s}"), H(f"lowerleg.{s}"), H(f"foot.{s}")
        leg = c.body(f"leg{s}", 0.006, 650, "bone", bone=f"upperleg.{s}", k=0.012, blend=0.012)
        out = 0.035 if x > 0 else -0.005
        leg.ell(hp, (0.032, 0.032, 0.032), bone=f"upperleg.{s}")
        leg.limb([hp, (hp + kn) / 2 + (x * out, -0.02, 0), kn], [0.026, 0.018, 0.028], [f"upperleg.{s}"])
        leg.ell(kn + (0, -0.025, 0), (0.026, 0.020, 0.028), bone=f"lowerleg.{s}")
        leg.limb([kn, (kn + an) / 2 + (0, 0.025 * x, 0), an], [0.026, 0.015, 0.020], [f"lowerleg.{s}"])
        ft = c.body(f"foot{s}", 0.005, 300, "bone", bone=f"foot.{s}", rigid=f"foot.{s}", k=0.01)
        for k in (-1, 0, 1):
            ft.limb([an, (an[0] + k * 0.025, -0.05, 0.028), (an[0] + k * 0.042, -0.135, 0.012)], [0.020, 0.013, 0.005])
        ft.cap(an, (an[0], 0.065, 0.02), 0.022, 0.014)
        # alambre en las coyunturas
        for bone, p0, p1, r, turns in ((f"lowerarm.{s}", e - (x * 0.035, 0, 0), e + (x * 0.06, 0, 0), 0.036, 4),
                                       (f"lowerarm.{s}", h - (x * 0.07, 0, 0), h + (x * 0.01, 0, 0), 0.033, 3),
                                       (f"lowerleg.{s}", kn + (0, 0, 0.04), kn - (0, 0, 0.06), 0.04, 4)):
            ax = (p1 - p0) / np.linalg.norm(p1 - p0)
            u = np.cross(ax, (0.1, 0.99, 0.05))
            u /= np.linalg.norm(u)
            v = np.cross(ax, u)
            pts = [p0 + (p1 - p0) * t + (u * np.cos(t * turns * 6.28) + v * np.sin(t * turns * 6.28)) * r for t in np.linspace(0, 1, turns * 9)]
            c.sheet(sdf.tube(f"w{bone}{r}{turns}", pts, 0.0048, bone, "wire", seg=4))
    for k, z in enumerate((1.10, 1.03)):
        pts = [(0.15 * np.sin(t), -0.02 - 0.115 * np.cos(t), z + 0.025 * np.sin(t * 2 + k) + (k - .5) * 0.04 * np.sin(t)) for t in np.linspace(0, 6.28, 28)[:-1]]
        c.sheet(sdf.tube(f"band{k}", pts, 0.006, "chest", "wire", seg=4, closed=True))
    # hoja oxidada: sale del muñón derecho hacia el frente, mellada
    h = H("hand.r")
    bl = c.body("blade", 0.0045, 800, "iron", bone="hand.r", rigid="hand.r", k=0.004, sharp=30, noise=((0.0025, 45, 6),))
    x0 = h[0] - 0.07
    bl.box((x0, -0.37, h[2]), (0.014, 0.30, 0.052), round_=0.004, chisel=4)
    bl.box((x0, -0.70, h[2] + 0.02), (0.013, 0.09, 0.035), (22, 0, 0), round_=0.003, chisel=5)
    bl.box((x0, -0.075, h[2]), (0.024, 0.02, 0.085), round_=0.006)
    for y, z, r in ((-0.30, 0.055, 0.035), (-0.52, -0.055, 0.04), (-0.60, 0.055, 0.02)):
        bl.ell((x0, y, h[2] + z), (0.04, r, r * 0.75), sub=True, k=0.003)
    # trapos
    c.sheet(garb.robe("loin", J, [(0.82, 0.125, 0.10, 0.02), (0.45, 0.16, 0.13, 0.02)], "rag", folds=0.012, nfold=7, nu=36, nv=8, ragged=0.55, seed=3, upper="spine"))

    def overlay(rot, clip, t):
        if clip != "death":
            rot("spine", anims.anim.X, 0.16)
            rot("chest", anims.anim.X, 0.10)
            rot("chest", anims.anim.Y, 0.09)     # un hombro caído
            rot("head", anims.anim.X, -0.16)

    anims.humanoid(c, table=dict(
        walk=("Walking_D_Skeletons", 1.2), run=("Running_C", None), idle=("Idle_Combat", None),
        death=("Death_C_Skeletons", 1.4), spawn=("Spawn_Ground_Skeletons", 1.6), stagger=("Hit_B", 0.9),
        cast=("Throw", "hit"), dodge=("Dodge_Backward", 0.4)), overlay=overlay)
    return c
