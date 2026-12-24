"""Invocador: encorvado, costillar abierto en la espalda con velas, cornamenta de ciervo, grimorio encadenado."""
import math

import numpy as np

import anims
import core
import garb
import sdf
from human import joints

POSES = [("walk", 0.25, 35), ("summon", 0.55, 25), ("cast", 0.69, 60), ("idle", 0.0, 145)]
J = joints(hips=0.98, spine=1.10, chest=1.30, neck=1.52, neck_y=-0.16, shoulder=0.21, sh_z=1.48,
           upper=0.34, fore=0.34, hand=0.09, hip_w=0.11, knee=0.53, ankle=0.08, stance=0.03)


def build(cid="invocador", pal=None):
    pal = pal or {}
    flame = pal.get("flame", "ffa132")
    c = core.Creature(cid, tex=1024, emis=4.0)
    c.J = J
    c.mouth, c.centre = (0, -0.6, 1.25), (0, 0, 1.2)
    c.mats = dict(
        robe=dict(c=pal.get("robe", "34403a"), c2=pal.get("robe2", "202a27"), kind="cloth", rough=0.95, burn_hem=0.025, cav=0.6),
        hide=dict(c="5a4634", c2="3b2d22", kind="hide", rough=0.9),
        skin=dict(c="817668", c2="5c5046", kind="hide", rough=0.8),
        bone=dict(c="f0e2bc", c2="b8a276", kind="bone", rough=0.65, cav=0.45),
        wax=dict(c="d9cba6", c2="b9a57a", rough=0.5),
        flame=dict(c=flame, glow=(flame, 1.0)),
        void=dict(c="0a0806", rough=1.0),
        iron=dict(c="50545a", kind="metal", rough=0.45, metal=0.85, rusty=0.5),
        leather=dict(c=pal.get("book", "5e2320"), c2="3a1512", kind="hide", rough=0.55),
        page=dict(c="c9b98e", c2="8f7c55", rough=0.85),
        brass=dict(c="8c6a33", kind="metal", rough=0.45, metal=0.9),
    )
    t = c.body("torso", 0.009, 1600, "robe", bone="chest", k=0.05, noise=((0.006, 14, 3),))
    t.cap((0, 0, 0.98), (0, 0.03, 1.16), 0.13, 0.13, bone="spine")
    t.ell((0, 0.07, 1.36), (0.21, 0.19, 0.22), (28, 0, 0))
    t.cap((-0.20, 0.0, 1.47), (0.20, 0.0, 1.47), 0.085)
    t.cap((0, -0.02, 1.45), (0, -0.14, 1.52), 0.07)
    # costillar abierto sobre la joroba: jaula de costillas y espinas
    rib = c.body("cage", 0.006, 1800, "bone", bone="chest", rigid="chest", k=0.01)
    spine = [(0, 0.06, 1.66), (0, 0.24, 1.60), (0, 0.33, 1.46), (0, 0.32, 1.30), (0, 0.24, 1.16)]
    rib.limb(spine, [0.026, 0.032, 0.034, 0.028, 0.018])
    for i, (z, y, w) in enumerate(((1.60, 0.23, 0.24), (1.49, 0.31, 0.30), (1.37, 0.33, 0.29), (1.25, 0.29, 0.22))):
        for x in (-1, 1):
            rib.limb([(0, y, z), (x * w * 0.65, y + 0.03, z + 0.03), (x * w, y - 0.13, z - 0.01), (x * w * 0.75, y - 0.30, z - 0.08)],
                     [0.026, 0.022, 0.018, 0.008])
    # velas sobre las costillas
    rng = np.random.default_rng(4)
    wax = c.body("candles", 0.0045, 1500, "wax", bone="chest", rigid="chest", k=0.008, noise=((0.002, 40, 5),))
    flames = []
    for x, y, z, h in ((0.0, 0.25, 1.62, 0.17), (-0.17, 0.30, 1.55, 0.11), (0.16, 0.31, 1.55, 0.13), (-0.27, 0.22, 1.49, 0.07),
                       (0.26, 0.22, 1.49, 0.09), (0.02, 0.36, 1.49, 0.08), (-0.11, 0.21, 1.62, 0.09)):
        wax.cap((x, y, z - 0.02), (x, y, z + h), 0.027, 0.022)
        wax.ell((x, y, z), (0.042, 0.042, 0.018))
        for _ in range(2):
            a = rng.uniform(0, 6.28)
            d = np.array((math.cos(a), math.sin(a), 0)) * 0.022
            wax.cap(np.array((x, y, z + h)) + d, np.array((x, y, z + h - rng.uniform(0.03, 0.08))) + d * 1.15, 0.008, 0.006)
        flames.append(sdf.shard(f"fl{len(flames)}", (x, y, z + h + 0.012), (x, y + 0.008, z + h + 0.085), 0.02, "chest", "flame", seg=5, seed=len(flames)))
    c.sheet(flames)
    # cabeza: cara en sombra bajo un cráneo de ciervo
    hd = c.body("head", 0.007, 900, "hide", bone="head", rigid="head", k=0.025)
    hd.ell((0, -0.17, 1.62), (0.13, 0.14, 0.14))
    hd.ell((0, -0.28, 1.59), (0.085, 0.09, 0.10), sub=True, k=0.012, mat="void")
    sk = c.body("mask", 0.0045, 900, "bone", bone="head", rigid="head", k=0.012)
    sk.ell((0, -0.27, 1.69), (0.095, 0.07, 0.06), (18, 0, 0))
    sk.cap((0, -0.30, 1.67), (0, -0.39, 1.52), 0.05, 0.022, squash=(1.0, 0.8, 1.0))
    for x in (-1, 1):
        sk.ell((x * 0.05, -0.335, 1.665), (0.028, 0.035, 0.022), (0, x * 20, 0), sub=True, k=0.004, mat="void")
    ey = c.body("eyes", 0.003, 80, "flame", bone="head", rigid="head", k=0.001)
    for x in (-1, 1):
        ey.ell((x * 0.048, -0.310, 1.665), (0.008, 0.006, 0.007))
    an = c.body("antlers", 0.0055, 1700, "bone", bone="head", rigid="head", k=0.012)
    for x in (-1, 1):
        beam = [(x * 0.06, -0.22, 1.72), (x * 0.19, -0.18, 1.86), (x * 0.36, -0.14, 1.93), (x * 0.46, -0.18, 2.09), (x * 0.43, -0.27, 2.21)]
        an.limb(beam, [0.028, 0.025, 0.021, 0.016, 0.004])
        for i, tip in ((1, (0.17, -0.31, 1.98)), (2, (0.37, -0.10, 2.13)), (3, (0.60, -0.20, 2.14))):
            an.limb([beam[i], (x * tip[0], tip[1], tip[2])], [0.017, 0.003])
    # manto de pieles, túnica y faldón
    c.sheet(garb.robe("pelt", J, [(1.56, 0.13, 0.12, -0.08), (1.45, 0.34, 0.19, -0.03), (1.27, 0.37, 0.21, -0.02)], "hide",
                      folds=0.025, nfold=13, nu=64, nv=8, arc=(-2.3, 2.3), ragged=0.5, seed=8))
    c.sheet(garb.robe("robe", J, [(1.16, 0.15, 0.14, 0.02), (0.92, 0.20, 0.18, 0.02), (0.50, 0.27, 0.24, 0.04),
                                  (0.05, 0.34, 0.31, 0.06)], "robe", folds=0.03, nfold=9, nu=72, nv=24, ragged=0.3, seed=2, follow=0.65))
    c.sheet(garb.robe("apron", J, [(1.08, 0.17, 0.18, 0.0), (0.35, 0.20, 0.30, 0.02)], "hide", folds=0.006, arc=(-0.5, 0.5),
                      nu=14, nv=18, ragged=0.35, seed=9, follow=0.6))
    for s, x in (("l", 1), ("r", -1)):
        c.sheet(garb.sleeve(f"sl{s}", J, s, "robe", r0=0.085, r1=0.12, drop=0.2, ragged=0.5, seed=1 if x > 0 else 6))
        e, w = J[f"lowerarm.{s}"], J[f"hand.{s}"]
        a = c.body(f"arm{s}", 0.006, 300, "skin", bone=f"lowerarm.{s}", rigid=f"lowerarm.{s}", k=0.008)
        a.cap(e, w, 0.036, 0.024)
        h = c.body(f"hand{s}", 0.0045, 600, "skin", bone=f"hand.{s}", rigid=f"hand.{s}", k=0.006)
        garb.skeletal_hand(h, J, s, r=0.012, spread=0.026, length=0.11, claw=0.035)
        ft = c.body(f"foot{s}", 0.007, 200, "hide", bone=f"foot.{s}", rigid=f"foot.{s}", k=0.02)
        ft.cap((x * 0.14, 0.03, 0.06), (x * 0.14, -0.14, 0.045), 0.065, 0.045)
        belt_w = J[f"hand.{s}"]
        c.sheet(sdf.tube(f"cuff{s}", [(belt_w[0] - x * 0.04, 0.045 * math.cos(a_), belt_w[2] + 0.045 * math.sin(a_))
                                       for a_ in np.linspace(0, 6.283, 14)[:-1]], 0.009, f"lowerarm.{s}", "iron", seg=4, closed=True))
    # grimorio colgado de la cadera izquierda, con cadenas
    bk = c.body("book", 0.0055, 700, "leather", bone="hips", rigid="hips", k=0.004, sharp=30)
    bx, by, bz = 0.31, -0.19, 0.80
    bk.box((bx, by, bz), (0.115, 0.055, 0.15), (0, -8, 20), round_=0.012)
    bk.box((bx + 0.012, by - 0.004, bz), (0.118, 0.036, 0.135), (0, -8, 20), round_=0.004, mat="page", k=0.001)
    for dz in (-0.075, 0.075):
        bk.box((bx - 0.01, by - 0.012, bz + dz), (0.125, 0.062, 0.016), (0, -8, 20), round_=0.004, mat="brass", k=0.002)
    bk.ell((bx + 0.02, by - 0.062, bz), (0.032, 0.014, 0.032), (0, 0, 20), mat="brass")
    c.sheet(sdf.chain("chb", (0.10, -0.19, 1.08), (bx - 0.02, by - 0.05, bz + 0.15), "hips", "iron", link=0.05, thick=0.008, sag=0.03))
    c.sheet(sdf.chain("chw", J["hand.l"] + (-0.04, -0.02, -0.04), (bx + 0.08, by, bz + 0.13),
                      lambda t: "lowerarm.l" if t < 0.35 else "hips", "iron", link=0.06, thick=0.008, sag=0.22))

    def overlay(rot, clip, t):
        if clip != "death":
            rot("spine", anims.anim.X, 0.20)
            rot("chest", anims.anim.X, 0.14)
            rot("head", anims.anim.X, -0.24)

    anims.humanoid(c, table=dict(
        walk=("Walking_A", 1.4), idle=("Idle", 3.4), attack_a=("Spellcast_Shoot", "hit"), attack_b=("1H_Melee_Attack_Chop", "hit"),
        attack_c=("Spellcast_Shoot", "hit"), cast_big=("Spellcast_Raise", 1.5), death=("Death_A", 1.8)), overlay=overlay)
    return c
