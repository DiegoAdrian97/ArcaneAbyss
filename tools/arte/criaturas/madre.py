"""Madre de los Ecos (jefa del marjal, 4 m): árbol-madre ahogada. Pelo-raíz mojado tapando la cara, máscaras de
porcelana que gritan en turquesa, falda de raíces en vez de piernas, manos enormes y abiertas."""
import math

import numpy as np

import anims
import core
import garb
import sdf
from human import joints

POSES = [("walk", 0.25, 30), ("attack_a", 0.69, 30), ("cast_big", 0.7, 0), ("idle", 0.0, 90)]
J = joints(hips=1.75, spine=2.05, chest=2.50, neck=3.25, neck_y=-0.30, shoulder=0.50, sh_z=2.92,
           upper=0.82, fore=0.86, hand=0.30, hip_w=0.30, knee=0.92, ankle=0.16, foot_fwd=0.3, stance=0.1)
TEAL = "3fe0c4"


def build(cid="madre_ecos", pal=None):
    c = core.Creature(cid, tex=2048, emis=3.0)
    c.J = J
    c.mouth, c.centre = (0, -0.75, 2.55), (0, 0, 2.2)
    c.light = TEAL
    c.mats = dict(
        bark=dict(c="5a5042", c2="2c2a20", kind="hide", rough=0.8, bump=1.4, moss=0.8, moss_c="3c4a2c"),
        root=dict(c="3a3226", c2="1c1a14", kind="hide", rough=0.5, moss=0.7, moss_c="34442a"),
        wet=dict(c="1c2420", c2="0b0f0e", kind="hide", rough=0.22, hi=0.8),
        weed=dict(c="34462e", c2="1a261a", kind="hide", rough=0.35),
        porcelain=dict(c="ece8da", c2="c6c1b0", kind="plain", rough=0.25, cav=0.35, hi=0.3),
        hollow=dict(c="04100e", rough=1.0),
        echo=dict(c=TEAL, glow=(TEAL, 0.85)),
    )
    # tronco: cadera ancha, cintura retorcida, pecho ahuecado, joroba
    t = c.body("trunk", 0.018, 6500, "bark", bone="chest", k=0.14, blend=0.07, noise=((0.022, 7, 3), (0.008, 20, 4)))
    t.cap((0, 0, 1.60), (0, -0.02, 2.05), 0.32, 0.22, bone="spine")
    t.cap((0, -0.02, 2.05), (0, -0.02, 2.55), 0.22, 0.34, bone="chest")
    t.ell((0, 0.10, 2.70), (0.46, 0.34, 0.38))
    t.cap((-0.50, 0, 2.92), (0.50, 0, 2.92), 0.19)
    t.cap((0, -0.10, 2.95), (0, -0.30, 3.28), 0.17, 0.11)
    for i in range(9):  # venas de madera retorcida
        a = i * math.tau / 9
        t.limb([(math.sin(a) * 0.34, -math.cos(a) * 0.30, 1.62), (math.sin(a + 0.8) * 0.22, -math.cos(a + 0.8) * 0.22, 2.1),
                (math.sin(a + 1.4) * 0.36, -math.cos(a + 1.4) * 0.30 + 0.04, 2.68)], [0.07, 0.05, 0.06], ["hips", "chest"], k=0.05)
    head = c.body("head", 0.012, 1000, "wet", bone="head", rigid="head", k=0.05)
    head.ell((0, -0.36, 3.42), (0.20, 0.23, 0.27), (22, 0, 0))
    # ramas-corona rotas
    rng = np.random.default_rng(5)
    br = c.body("branches", 0.013, 2400, "root", bone="head", rigid="head", k=0.03, noise=((0.008, 14, 9),))
    for x, y, h, lean in ((-1, 0.0, 0.62, 0.45), (1, 0.05, 0.50, 0.55), (-1, 0.14, 0.34, 0.75), (1, -0.05, 0.30, 0.20), (0.2, 0.15, 0.45, 0.05)):
        a = np.array((x * 0.10, y - 0.28, 3.60))
        m = a + (x * lean * h * 0.5, 0.05, h * 0.55)
        e = m + (x * lean * h * 0.7, 0.10, h * 0.40)
        br.limb([a, m, e], [0.06, 0.035, 0.006], ["head"])
        br.limb([m, m + (-x * 0.14, -0.04, 0.22)], [0.026, 0.004], ["head"])
    # pelo-raíz: cortina mojada sobre la cara, hasta la cintura
    def hw(p):
        if p[2] > 3.15:
            return {"head": 1.0}
        k = float(np.clip((3.15 - p[2]) / 0.6, 0, 1))
        return {"head": 1 - k, "chest": k} if k < 1 else {"chest": 1.0}

    for i in range(96):
        a = rng.uniform(-math.pi, math.pi) if i % 3 == 0 else rng.uniform(-1.25, 1.25)  # 0 = frente
        sx, sy = math.sin(a), -math.cos(a)
        front = max(0.0, math.cos(a))
        short = front > 0.9
        top = (sx * 0.10, -0.33 + sy * 0.10, 3.68)
        brow = (sx * 0.24, -0.36 + sy * 0.27, 3.45)
        chin = (sx * (0.27 + 0.10 * (1 - front)), -0.34 + sy * (0.33 + 0.08 * front), 3.08)
        L = rng.uniform(1.7, 2.6) if i % 4 else rng.uniform(2.3, 2.9)
        end = (sx * rng.uniform(0.22, 0.42) + rng.uniform(-0.05, 0.05), -0.30 + sy * rng.uniform(0.28, 0.45) - 0.12 * front, L)
        if short:
            L = rng.uniform(2.75, 3.0)
        c.sheet(garb.strand(f"hair{i}", [top, brow, chin, end], rng.uniform(0.022, 0.042), 0.004, hw,
                            "wet" if i % 5 else "weed", seg=3, n=10))
    # máscaras-eco
    def mask(name, pos, rot, s, bone, mouth):
        R = sdf.rotm(rot)
        at = lambda x, y, z: np.array(pos) + R @ (np.array((x, y, z)) * s)
        m = c.body(name, 0.009 if s > 0.8 else 0.008, int(900 * s), "porcelain", bone=bone, rigid=bone, k=0.02, noise=())
        m.ell(at(0, 0, 0), np.array((0.17, 0.10, 0.23)) * s, rot)
        m.cap(at(-0.09, -0.085, 0.075), at(0.09, -0.085, 0.075), 0.026 * s)
        m.cap(at(0, -0.10, 0.08), at(0, -0.125, -0.01), 0.018 * s, 0.028 * s)
        for x in (-1, 1):
            m.ell(at(x * 0.065, -0.10, 0.035), np.array((0.040, 0.05, 0.022)) * s, (rot[0], rot[1] - x * 14, rot[2]), sub=True, k=0.008, mat="hollow")
        m.ell(at(0, -0.10, -0.105), np.array((0.050, 0.09, mouth)) * s, rot, sub=True, k=0.008, mat="hollow")
        g = c.body(name + "_g", 0.006, 120, "echo", bone=bone, rigid=bone, k=0.002)
        g.ell(at(0, -0.040, -0.105), np.array((0.043, 0.022, mouth * 0.82)) * s, rot)
        # raíces que la sujetan
        for i, (x, z) in enumerate(((-0.17, 0.12), (0.16, 0.17), (0.17, -0.13), (-0.15, -0.16))):
            c.sheet(sdf.tube(f"{name}_r{i}", [at(x * 1.5, 0.16, z * 1.3), at(x, -0.02, z), at(x * 0.55, -0.085, z * 1.05)],
                             [0.035 * s, 0.022 * s, 0.003], bone, "root", seg=4))

    mask("m0", (0.10, -0.66, 2.42), (-8, 8, 6), 1.55, "chest", 0.085)
    mask("m1", (-0.60, -0.20, 3.06), (-4, -20, -25), 1.05, "chest", 0.055)
    mask("m2", (0.66, -0.17, 3.00), (6, 24, 28), 0.92, "chest", 0.065)
    mask("m3", (-0.30, -0.40, 2.16), (10, -30, -30), 0.72, "spine", 0.045)
    mask("m4", (0.40, -0.34, 2.82), (-14, 30, 36), 0.62, "chest", 0.050)
    mask("m5", (1.10, -0.16, 3.00), (-10, 14, 10), 0.55, "upperarm.l", 0.045)
    # falda de raíces
    fw = lambda p: garb.skirt_w(p, J, "chest", 0.45)
    core_sk = c.body("stump", 0.02, 1800, "root", bone="hips", k=0.1, noise=((0.03, 6, 8),))
    core_sk.cap((0, 0.02, 1.68), (0, 0.04, 1.00), 0.34, 0.30, bone="hips")
    for i in range(52):
        a = math.tau * i / 52 + rng.uniform(-0.05, 0.05)
        sx, sy = math.sin(a), -math.cos(a)
        back = max(0.0, -math.cos(a))
        R = rng.uniform(0.75, 1.25) + back * 0.35
        r0 = rng.uniform(0.05, 0.11) if i % 2 else rng.uniform(0.03, 0.06)
        pts = [(sx * 0.22, sy * 0.20, rng.uniform(1.65, 1.95)), (sx * 0.42, sy * 0.38, 1.30),
               (sx * R * 0.55 + rng.uniform(-0.08, 0.08), sy * R * 0.55, 0.62), (sx * R * 0.82, sy * R * 0.82, 0.10),
               (sx * R * 1.12 + rng.uniform(-0.12, 0.12), sy * R * 1.12 + rng.uniform(-0.12, 0.12), 0.03)]
        c.sheet(garb.strand(f"rt{i}", pts, r0, 0.006, fw, "root", seg=5, n=12))
    for i in range(40):  # algas colgando de la cadera
        a = rng.uniform(0, math.tau)
        sx, sy = math.sin(a), -math.cos(a)
        z = rng.uniform(1.55, 1.95)
        c.sheet(garb.strand(f"wd{i}", [(sx * 0.30, sy * 0.27, z), (sx * 0.50, sy * 0.46, z - 0.35), (sx * 0.60, sy * 0.55, z - rng.uniform(0.8, 1.35))],
                            rng.uniform(0.018, 0.035), 0.003, fw, "weed", seg=3, n=8))
    # brazos de tronco y manos enormes abiertas
    for s, x in (("l", 1), ("r", -1)):
        a, e, w = J[f"upperarm.{s}"], J[f"lowerarm.{s}"], J[f"hand.{s}"]
        arm = c.body(f"arm{s}", 0.013, 2200, "bark", bone=f"upperarm.{s}", k=0.06, blend=0.04, noise=((0.015, 10, 6),))
        arm.cap(a, e, 0.17, 0.085, bone=f"upperarm.{s}")
        arm.ell(e, (0.11, 0.11, 0.11), bone=f"lowerarm.{s}")
        arm.cap(e, w, 0.085, 0.13, bone=f"lowerarm.{s}")
        for i in range(3):
            q = i * 2.1
            d = lambda r: np.array((0, math.cos(q) * r, math.sin(q) * r))
            arm.limb([a + d(0.16), (a + e) / 2 + d(-0.12), e + d(0.10), (e + w) / 2 + d(-0.10), w + d(0.09)],
                     [0.05, 0.035, 0.04, 0.035, 0.035], [f"upperarm.{s}", f"upperarm.{s}", f"lowerarm.{s}"], k=0.025)
        hd = c.body(f"hand{s}", 0.011, 2400, "bark", bone=f"hand.{s}", rigid=f"hand.{s}", k=0.03, noise=((0.007, 18, 7),))
        hd.ell(w + (x * 0.14, 0, 0), (0.20, 0.23, 0.09))
        garb.skeletal_hand(hd, J, s, r=0.052, spread=0.125, length=0.58, claw=0.16)
        for i, (dx, L) in enumerate(((-0.55, 0.85), (-0.3, 0.55), (-0.1, 0.40))):
            base = w + (x * dx, 0.02, -0.08)
            c.sheet(garb.strand(f"drip{s}{i}", [base, base + (0.02, 0.03, -L * 0.6), base + (0, 0, -L)], 0.028, 0.003,
                                lambda p, s=s: {f"lowerarm.{s}": 1.0}, "weed", seg=3, n=7))

    def overlay(rot, clip, t):
        if clip != "death":
            rot("spine", anims.anim.X, 0.12)
            rot("head", anims.anim.X, 0.06)
            for s, x in (("l", 1), ("r", -1)):
                rot(f"upperarm.{s}", anims.anim.Y, -x * 0.12)

    anims.humanoid(c, table=dict(
        walk=("Walking_D_Skeletons", 2.2), run=("Walking_D_Skeletons", 1.4), idle=("Idle", 4.5),
        attack_a=("1H_Melee_Attack_Slice_Horizontal", "hit"), attack_b=("2H_Melee_Attack_Chop", "hit"),
        attack_c=("1H_Melee_Attack_Slice_Diagonal", "hit"), cast_big=("Spellcast_Raise", 2.0),
        summon=("Spellcast_Summon", 2.0), hit=("Hit_A", 0.45), stagger=("Hit_B", 1.4), death=("Death_C_Skeletons", 3.0),
        spawn=("Skeletons_Awaken_Floor", 3.0), taunt=("Taunt_Longer", 2.6)), overlay=overlay)
    return c
