"""Espectro: torso velado flotante, mortaja translúcida hecha jirones, brazos larguísimos, halo de vidrio roto."""
import math

import numpy as np

import anims
import core
import garb
import sdf
from human import joints

POSES = [("walk", 0.25, 35), ("attack_a", 0.69, 40), ("cast", 0.69, 20), ("idle", 0.0, 90)]
J = joints(hips=1.02, spine=1.16, chest=1.38, neck=1.64, neck_y=-0.07, shoulder=0.19, sh_z=1.56,
           upper=0.44, fore=0.46, hand=0.10, hip_w=0.09, knee=0.55, ankle=0.12)
GLOW = "63d8e8"


def build(cid="espectro", pal=None):
    pal = pal or {}
    glow = pal.get("glow", GLOW)
    c = core.Creature(cid, tex=1024, emis=3.0)
    c.J = J
    c.mouth, c.centre = (0, -0.4, 1.5), (0, 0, 1.25)
    c.veil = 0.72
    c.mats = dict(
        veil=dict(c=pal.get("veil", "778b97"), c2=pal.get("veil2", "48576a"), kind="cloth", rough=0.9, cav=0.5),
        flesh=dict(c="56616b", c2="333c48", kind="hide", rough=0.7),
        dark=dict(c="11161d", c2="1a2430", kind="stone", rough=0.9, crack_glow=(glow, 8, 0.05, 0.0)),
        silver=dict(c="8b949c", kind="metal", rough=0.35, metal=0.9, rust="2a3a40"),
        glass=dict(c="b8e4ea", kind="plain", rough=0.12, metal=0.55, hi=1.0),
        core=dict(c=glow, glow=(glow, 1.0)),
    )
    # torso: caja torácica hueca con un corazón frío
    t = c.body("torso", 0.008, 2000, "flesh", bone="chest", k=0.025, noise=((0.004, 22, 3),))
    t.ell((0, 0.02, 1.43), (0.17, 0.12, 0.19))
    t.cap((-0.17, 0.01, 1.54), (0.17, 0.01, 1.54), 0.06)
    t.ell((0, -0.09, 1.38), (0.095, 0.10, 0.14), sub=True, k=0.02, mat="dark")
    t.limb([(0, 0.02, 1.34), (0, 0.05, 1.16), (0, 0.10, 0.96), (0, 0.20, 0.76), (0, 0.30, 0.66)],
           [0.085, 0.06, 0.04, 0.022, 0.004], ["spine", "spine", "hips", "hips"])
    for x in (-1, 1):
        for z, w in ((1.45, 0.12), (1.38, 0.115), (1.31, 0.09)):
            t.limb([(x * w, -0.03, z + 0.02), (x * w * 0.6, -0.12, z), (x * 0.012, -0.13, z - 0.015)],
                   [0.015, 0.012, 0.008], ["chest"])
    co = c.body("core", 0.005, 250, "core", bone="chest", rigid="chest", k=0.004, noise=((0.008, 30, 4),))
    co.ell((0, -0.055, 1.385), (0.038, 0.035, 0.055))
    # cabeza velada: un óvalo liso con el hueco de la boca y dos brasas frías
    h = c.body("head", 0.006, 1200, "veil", bone="head", rigid="head", k=0.03)
    h.ell((0, -0.08, 1.77), (0.11, 0.12, 0.145), (8, 0, 0))
    h.cap((0, -0.03, 1.62), (0, -0.07, 1.72), 0.055, 0.075)
    for x in (-1, 1):
        h.ell((x * 0.043, -0.20, 1.80), (0.028, 0.035, 0.018), (0, -x * 18, 0), sub=True, k=0.012, mat="dark")
    h.box((0, -0.19, 1.71), (0.006, 0.045, 0.085), round_=0.003, sub=True, k=0.008, mat="dark")          # rajadura
    ey = c.body("eyes", 0.003, 80, "core", bone="head", rigid="head", k=0.001)
    for x in (-1, 1):
        ey.ell((x * 0.043, -0.178, 1.798), (0.015, 0.008, 0.008))
    # halo de vidrio roto
    rng = np.random.default_rng(9)
    cz, cy, R = 1.83, 0.06, 0.29
    ring = [(R * math.sin(a), cy, cz + R * math.cos(a)) for a in np.linspace(-2.35, 2.35, 34)]
    c.sheet(sdf.tube("halo", ring, 0.008, "head", "silver", seg=4))
    for i, a in enumerate(np.linspace(-2.25, 2.25, 15)):
        a += rng.uniform(-0.07, 0.07)
        d = np.array((math.sin(a), 0, math.cos(a)))
        L = rng.uniform(0.09, 0.27) * (1.25 if i % 3 == 0 else 1.0)
        base = np.array((0, cy, cz)) + d * (R - 0.04)
        c.sheet(sdf.shard(f"g{i}", base, base + d * L + (0, rng.uniform(-0.04, 0.04), 0), 0.035, "head", "glass", seg=4, seed=i))
    # brazos larguísimos
    for s, x in (("l", 1), ("r", -1)):
        a, e, w = J[f"upperarm.{s}"], J[f"lowerarm.{s}"], J[f"hand.{s}"]
        arm = c.body(f"arm{s}", 0.006, 700, "flesh", bone=f"upperarm.{s}", k=0.015, blend=0.025)
        arm.cap(a, e, 0.052, 0.028, bone=f"upperarm.{s}")
        arm.ell(e, (0.033, 0.033, 0.033), bone=f"lowerarm.{s}")
        arm.cap(e, w, 0.030, 0.022, bone=f"lowerarm.{s}")
        hd = c.body(f"hand{s}", 0.0045, 800, "flesh", bone=f"hand.{s}", rigid=f"hand.{s}", k=0.006)
        garb.skeletal_hand(hd, J, s, r=0.012, spread=0.030, length=0.19, claw=0.07)
        c.sheet(garb.sleeve(f"sl{s}", J, s, "veil", r0=0.075, r1=0.13, drop=0.46, ragged=0.7, seed=3 if x > 0 else 8, veil=True))
    # mortaja: capuz sobre la cabeza y faldones en jirones
    c.sheet(garb.robe("shroud_head", J, [(1.93, 0.02, 0.02, -0.04), (1.89, 0.11, 0.12, -0.06), (1.78, 0.145, 0.15, -0.05),
                                         (1.62, 0.17, 0.14, 0.0), (1.50, 0.31, 0.18, 0.02)], "veil",
                      folds=0.012, nfold=8, nu=56, nv=16, arc=(0.75, math.tau - 0.75), ragged=0.15, seed=2, veil=True))
    c.sheet(garb.robe("shroud", J, [(1.52, 0.26, 0.15, 0.02), (1.20, 0.19, 0.14, 0.03), (0.80, 0.24, 0.20, 0.10),
                                    (0.25, 0.30, 0.28, 0.26)], "veil", folds=0.045, nfold=7, nu=72, nv=26,
                      open_front=0.55, ragged=0.6, seed=5, holes=0.16, veil=True, follow=0.25))
    c.sheet(garb.robe("tail", J, [(1.10, 0.10, 0.09, 0.05), (0.55, 0.15, 0.14, 0.20), (0.10, 0.05, 0.05, 0.46)], "veil",
                      folds=0.03, nfold=5, nu=36, nv=16, ragged=0.65, seed=11, holes=0.2, veil=True, follow=0.15))

    def overlay(rot, clip, t):
        if clip != "death":
            rot("spine", anims.anim.X, 0.14)
            rot("head", anims.anim.X, -0.12)
            for s, x in (("l", 1), ("r", -1)):
                rot(f"upperarm.{s}", anims.anim.Y, -x * 0.10)

    anims.humanoid(c, table=dict(
        walk=("Idle", 2.4), run=("Idle", 1.4), idle=("Idle", 3.6), attack_a=("Spellcast_Shoot", "hit"),
        attack_b=("1H_Melee_Attack_Slice_Horizontal", "hit"), attack_c=("1H_Melee_Attack_Stab", "hit")), overlay=overlay)
    return c
