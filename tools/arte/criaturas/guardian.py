"""Guardián: gólem-caballero de piedra. Sin cuello, brazo-losa, rendija de cara hundida, núcleo expuesto en la espalda."""
import numpy as np

import anims
import core
import sdf
from human import joints

POSES = [("walk", 0.25, 35), ("attack_b", 0.56, 40), ("attack_a", 0.69, 40), ("idle", 0.0, 180)]
J = joints(hips=1.10, spine=1.27, chest=1.55, neck=2.02, neck_y=-0.10, shoulder=0.50, sh_z=2.00,
           upper=0.46, fore=0.46, hand=0.17, hip_w=0.25, knee=0.62, ankle=0.17, foot_fwd=0.2, stance=0.08)
EMBER = "ff8a1a"


def build(cid="guardian", pal=None):
    pal = pal or {}
    glow = pal.get("ember", EMBER)
    c = core.Creature(cid, tex=1024, emis=4.5)
    c.J = J
    c.mouth, c.centre = (0, -0.6, 1.96), (0, 0, 1.55)
    c.core, c.core_bone = (0, 0.50, 1.62), "chest"
    moss = pal.get("moss", 0.9)
    c.mats = dict(
        stone=dict(c=pal.get("stone", "6b675f"), c2=pal.get("stone2", "514e4b"), kind="stone", rough=0.9, moss=moss,
                   moss_c=pal.get("moss_c", "4b5433"), crack_glow=(glow, 2.3, 0.028, -0.18), frost=pal.get("frost", 0)),
        dark=dict(c=pal.get("dark", "45423f"), c2="34332f", kind="stone", rough=0.92, moss=moss * 0.5),
        iron=dict(c="3d4046", kind="metal", rough=0.55, metal=0.85),
        bronze=dict(c="7a5c34", kind="metal", rough=0.45, metal=0.9, rust="2f3a2a"),
        core=dict(c=glow, glow=(glow, 1.0)),
        hot=dict(c="ffd070", glow=("ffc050", 1.2)),
        cavity=dict(c="2a1810", c2="3a1a0c", kind="stone", crack_glow=(glow, 9, 0.16, 0.45)),
    )

    def part(name, bone, tris, mat="stone", voxel=0.012, noise=((0.008, 14, 3), (0.016, 5, 4)), k=0.012):
        return c.body(name, voxel, tris, mat, bone=bone, rigid=bone, k=k, noise=noise, sharp=35)

    # torso: yunque enorme, más ancho arriba
    t = part("torso", "chest", 2400)
    t.box((0, -0.02, 1.78), (0.45, 0.33, 0.34), (5, 0, 0), round_=0.09, taper=0.32, chisel=22)
    t.box((0, -0.28, 1.86), (0.30, 0.09, 0.20), (14, 0, 0), round_=0.04, taper=0.5, chisel=6)        # peto
    t.box((0, 0.16, 2.08), (0.34, 0.24, 0.13), (-14, 0, 0), round_=0.07, chisel=10)                  # joroba
    t.box((0, 0.36, 1.62), (0.215, 0.14, 0.235), round_=0.05, sub=True, k=0.01, mat="cavity")        # nicho del núcleo
    for a in (-0.6, 0.0, 0.6):
        t.box((a * 0.3, -0.385, 1.74 - abs(a) * 0.05), (0.018, 0.03, 0.14), (14, a * 20, 0), sub=True, k=0.004, mat="dark")
    rim = part("rim", "chest", 500, "iron", 0.008, ((0.003, 30, 2),), 0.006)
    rim.torus((0, 0.335, 1.62), 0.215, 0.030, (90, 0, 0))
    for x in (-0.085, 0.085):
        rim.cap((x, 0.375, 1.85), (x * 1.5, 0.385, 1.40), 0.017, 0.017)
    co = part("core", "chest", 400, "core", 0.01, ((0.012, 18, 9),))
    co.ell((0, 0.29, 1.62), (0.135, 0.105, 0.155))
    co.ell((0, 0.36, 1.64), (0.065, 0.055, 0.075), mat="hot")
    # pelvis y faldón de placas
    pv = part("pelvis", "hips", 800, "dark")
    pv.box((0, 0, 1.18), (0.27, 0.21, 0.17), round_=0.07, chisel=9)
    pv.cap((0, 0, 1.25), (0, 0, 1.55), 0.17, 0.2)
    sk = part("faulds", "hips", 700)
    for x, y, rz in ((0, -0.23, 0), (-0.27, -0.14, -35), (0.27, -0.14, 35), (0, 0.22, 0)):
        sk.box((x, y, 1.03 if x == 0 and y < 0 else 1.10), (0.13, 0.05, 0.22 if y < 0 and x == 0 else 0.16),
               (-8 if y < 0 else 8, 0, rz), round_=0.025, taper=0.35, chisel=4)
    belt = part("belt", "hips", 500, "bronze", 0.009, ((0.003, 30, 2),))
    belt.torus((0, 0, 1.24), 0.26, 0.038)
    belt.box((0, -0.29, 1.23), (0.075, 0.035, 0.085), round_=0.015, chisel=5)
    # cabeza: bloque hundido con rendija
    hd = part("head", "head", 700, "stone", 0.008, ((0.004, 18, 3),), 0.008)
    hd.box((0, -0.330, 2.09), (0.165, 0.17, 0.155), (8, 0, 0), round_=0.06, chisel=8)
    hd.box((0, -0.480, 2.165), (0.155, 0.045, 0.035), (20, 0, 0), round_=0.012)                         # visera
    hd.box((0, -0.505, 2.08), (0.105, 0.07, 0.022), sub=True, k=0.004, mat="cavity")
    hd.box((0, -0.505, 2.03), (0.016, 0.06, 0.07), sub=True, k=0.004, mat="cavity")
    eye = part("eye", "head", 120, "hot", 0.007, (), 0.004)
    eye.box((0, -0.452, 2.08), (0.10, 0.014, 0.022), round_=0.008)
    # hombreras
    for s, x in (("l", 1), ("r", -1)):
        p = part(f"pauld{s}", f"upperarm.{s}", 900)
        big = 1.0 if x > 0 else 1.12
        p.box((x * 0.60, 0.0, 2.13), (0.23 * big, 0.28 * big, 0.17 * big), (0, x * 16, 0), round_=0.09, chisel=12)
        p.box((x * 0.70, 0.0, 1.98), (0.14 * big, 0.25 * big, 0.07), (0, x * 30, 0), round_=0.035, chisel=5)
        if x < 0:
            for dx, dy, h in ((0.0, 0.08, 0.34), (-0.13, -0.05, 0.24), (0.09, -0.1, 0.18)):
                p.cap((x * (0.62 + dx), dy, 2.24), (x * (0.70 + dx * 1.5), dy * 1.3, 2.24 + h), 0.075, 0.012)
        a = part(f"arm{s}", f"upperarm.{s}", 450, "dark")
        a.cap((x * 0.52, 0, 2.0), (x * 0.93, 0.01, 2.0), 0.13, 0.105)
        f = part(f"fore{s}", f"lowerarm.{s}", 900)
        f.box((x * 1.22, 0.01, 2.0), (0.22, 0.165, 0.165), round_=0.07, chisel=11)
        f.box((x * 1.37, 0.01, 2.0), (0.085, 0.20, 0.20), round_=0.04, chisel=6)
        f.cap((x * 0.96, 0.01, 2.0), (x * 1.1, 0.01, 2.0), 0.11, 0.14)
        ring = part(f"cuff{s}", f"lowerarm.{s}", 250, "iron", 0.008, ((0.003, 30, 2),))
        ring.torus((x * 1.30, 0.01, 2.0), 0.215, 0.028, (0, 90, 0))
        h = part(f"fist{s}", f"hand.{s}", 750, "stone", 0.009, ((0.006, 16, 3),), 0.006)
        h.box((x * 1.54, 0.0, 2.0), (0.10, 0.15, 0.13), round_=0.05, chisel=7)
        for i in range(4):
            y = -0.105 + i * 0.07
            h.cap((x * 1.62, y, 2.04), (x * 1.73, y, 1.99), 0.036, 0.034, k=0.004)
            h.cap((x * 1.73, y, 1.99), (x * 1.66, y, 1.90), 0.033, 0.028, k=0.004)
        h.cap((x * 1.52, -0.14, 1.96), (x * 1.64, -0.16, 1.90), 0.05, 0.035)
        # piernas: columnas cortas
        th = part(f"thigh{s}", f"upperleg.{s}", 550, "dark")
        th.cap((x * 0.25, 0, 1.06), (x * 0.29, -0.01, 0.68), 0.155, 0.125)
        th.box((x * 0.29, -0.09, 0.86), (0.13, 0.075, 0.17), (0, -x * 6, 0), round_=0.04, chisel=5)
        sh = part(f"shin{s}", f"lowerleg.{s}", 800)
        sh.box((x * 0.31, 0.01, 0.40), (0.175, 0.19, 0.25), round_=0.07, taper=-0.0, chisel=10)
        sh.box((x * 0.31, -0.17, 0.62), (0.10, 0.075, 0.115), (-10, 0, 0), round_=0.04, chisel=5)      # rodillera
        ft = part(f"foot{s}", f"foot.{s}", 500)
        ft.box((x * 0.33, -0.07, 0.095), (0.17, 0.25, 0.095), round_=0.04, chisel=6)
        ft.box((x * 0.33, -0.31, 0.065), (0.14, 0.07, 0.062), round_=0.03, chisel=4)
    # losa-escudo en el antebrazo izquierdo (cuelga al frente del puño)
    sl = part("slab", "lowerarm.l", 1700, "stone", 0.012, ((0.007, 14, 6), (0.012, 5, 7)), 0.008)
    sl.box((1.45, -0.27, 2.04), (0.62, 0.07, 0.34), round_=0.035, chisel=9, seed=3)
    sl.box((2.04, -0.27, 2.04), (0.16, 0.065, 0.24), (0, 0, 0), round_=0.03, chisel=8, seed=5)
    for z in (1.82, 2.26):
        sl.box((1.45, -0.345, z), (0.56, 0.02, 0.028), round_=0.01, sub=True, k=0.006, mat="dark")
    band = part("bands", "lowerarm.l", 500, "bronze", 0.008, ((0.002, 30, 2),))
    for bx in (1.02, 1.86):
        band.box((bx, -0.345, 2.04), (0.035, 0.018, 0.35), round_=0.012)
    band.torus((1.45, -0.355, 2.04), 0.13, 0.024, (90, 0, 0))
    band.ell((1.45, -0.36, 2.04), (0.055, 0.035, 0.055))
    # musgo colgante
    rng = np.random.default_rng(11)
    for i in range(16):
        x = rng.choice((-1, 1)) * rng.uniform(0.45, 0.78)
        y = rng.uniform(-0.29, 0.29)
        z = 1.96 - rng.uniform(0, 0.05)
        L = rng.uniform(0.08, 0.26)
        s = "l" if x > 0 else "r"
        c.sheet(sdf.tube(f"moss{i}", [(x, y, z), (x * 1.01, y * 1.04, z - L * 0.5), (x, y * 1.02, z - L)],
                         [0.018, 0.010, 0.002], f"upperarm.{s}", "dark", seg=4))

    def overlay(rot, clip, t):
        for s, x in (("l", 1), ("r", -1)):
            rot(f"upperarm.{s}", anims.anim.Y, -x * 0.13)
        if clip not in ("death", "spawn"):
            rot("spine", anims.anim.X, 0.07)

    anims.humanoid(c, table=dict(
        walk=("Walking_D_Skeletons", 1.5), run=("Walking_A", 0.85), idle=("Idle", 3.2),
        attack_a=("2H_Melee_Attack_Chop", "hit"), attack_b=("1H_Melee_Attack_Slice_Horizontal", "hit"),
        attack_c=("Block_Attack", "hit"), block=("Blocking", None), hit=("Hit_A", 0.35), stagger=("Hit_B", 1.1),
        death=("Death_C_Skeletons", 1.8), spawn=("Skeletons_Awaken_Standing", 1.8), taunt=("Taunt_Longer", 1.8)),
        overlay=overlay)
    return c
