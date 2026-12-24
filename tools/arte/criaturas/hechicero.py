"""Hechicero: acólito demacrado, capucha alta partida, sin cara (runa de brasa flotante), mangas largas, ruedo quemado."""
import numpy as np

import anims
import core
import garb
import sdf
from human import joints

POSES = [("walk", 0.25, 35), ("cast", 0.69, 35), ("cast_big", 0.7, 20), ("attack_a", 0.69, 60)]
J = joints(hips=1.02, spine=1.14, chest=1.34, neck=1.60, neck_y=-0.04, shoulder=0.18, sh_z=1.53,
           upper=0.32, fore=0.31, hand=0.09, hip_w=0.10, knee=0.55, ankle=0.08)
EMBER = "ff7a1e"


def build(cid="hechicero", pal=None):
    pal = pal or {}
    ember = pal.get("ember", EMBER)
    c = core.Creature(cid, tex=1024, emis=4.0)
    c.J = J
    c.mouth, c.centre = (0, -0.45, 1.45), (0, 0, 1.15)
    c.mats = dict(
        robe=dict(c=pal.get("robe", "4a3038"), c2=pal.get("robe2", "2e2029"), kind="cloth", rough=0.95, burn_hem=0.07, hem_glow=ember, trim="8a6a34", cav=0.6),
        under=dict(c="6e5f4a", c2="4c4034", kind="cloth", rough=0.95, burn_hem=0.05),
        hood=dict(c=pal.get("hood", "54333a"), c2="33222a", kind="cloth", rough=0.95, cav=0.5),
        void=dict(c="050303", rough=1.0),
        skin=dict(c="7d746a", c2="55493f", kind="hide", rough=0.8),
        leather=dict(c="33251a", kind="hide", rough=0.7),
        brass=dict(c="96713a", kind="metal", rough=0.4, metal=0.9),
        rune=dict(c=ember, glow=(ember, 1.0)),
    )
    t = c.body("torso", 0.009, 900, "void", bone="chest", k=0.04)
    t.cap((0, 0.0, 1.04), (0, 0.01, 1.22), 0.095, 0.085, bone="spine")
    t.cap((0, 0.01, 1.26), (0, 0.0, 1.48), 0.11, 0.13)
    t.cap((-0.17, 0.0, 1.50), (0.17, 0.0, 1.50), 0.07)
    # capucha alta partida: cáscara con boca al frente y dos picos
    h = c.body("hood", 0.007, 2600, "hood", bone="head", rigid="head", k=0.03, noise=((0.004, 16, 2),))
    h.ell((0, -0.03, 1.74), (0.165, 0.19, 0.20))
    for x in (-1, 1):
        h.limb([(x * 0.07, 0.0, 1.85), (x * 0.115, 0.04, 2.02), (x * 0.19, 0.12, 2.16)], [0.085, 0.045, 0.006], ["head"])
    h.cap((0, 0.02, 1.68), (0, 0.04, 1.54), 0.13, 0.16)
    h.box((0, 0.05, 2.02), (0.018, 0.14, 0.16), round_=0.008, sub=True, k=0.02)          # la partición
    h.ell((0, -0.17, 1.72), (0.115, 0.19, 0.165), sub=True, k=0.012, mat="void")
    lip = [(0.118 * np.sin(a), -0.185 - 0.035 * np.cos(a), 1.725 + 0.172 * np.cos(a)) for a in np.linspace(0, 6.283, 36)[:-1]]
    c.sheet(sdf.tube("lip", lip, 0.008, "head", "hood", seg=5, closed=True))
    # runa de brasa flotante: rombo, barra y dos ganchos
    ry, rz = -0.165, 1.725
    P = lambda x, z: (x, ry, rz + z)
    strokes = [[P(0, 0.065), P(0.032, 0.012), P(0, -0.04), P(-0.032, 0.012), P(0, 0.065)],
               [P(0, -0.04), P(0, -0.09)], [P(-0.055, 0.05), P(-0.058, -0.005), P(-0.03, -0.05)],
               [P(0.055, 0.05), P(0.058, -0.005), P(0.03, -0.05)]]
    for i, s in enumerate(strokes):
        c.sheet(sdf.tube(f"rune{i}", s, 0.0065, "head", "rune", seg=4))
    # manto corto y túnica
    c.sheet(garb.robe("mantle", J, [(1.60, 0.11, 0.12, 0.01), (1.50, 0.27, 0.17, 0.0), (1.30, 0.29, 0.20, 0.0)], "hood",
                      folds=0.014, nfold=9, nu=56, nv=9, ragged=0.4, seed=4))
    c.sheet(garb.robe("robe", J, [(1.50, 0.17, 0.125, 0), (1.14, 0.125, 0.11, 0), (0.95, 0.19, 0.15, 0),
                                  (0.50, 0.27, 0.23, 0.02), (0.02, 0.37, 0.33, 0.05)], "robe",
                      folds=0.032, nfold=9, nu=80, nv=30, ragged=0.16, seed=1, follow=0.6))
    c.sheet(garb.robe("tabard", J, [(1.40, 0.13, 0.16, -0.01), (1.0, 0.13, 0.165, -0.01), (0.22, 0.21, 0.37, 0.0)], "under",
                      folds=0.004, arc=(-0.42, 0.42), nu=14, nv=24, ragged=0.3, seed=7, follow=0.55))
    for s, x in (("l", 1), ("r", -1)):
        c.sheet(garb.sleeve(f"sl{s}", J, s, "robe", r0=0.07, r1=0.14, drop=0.42, ragged=0.35, seed=2 if x > 0 else 5))
        e, w = J[f"lowerarm.{s}"], J[f"hand.{s}"]
        a = c.body(f"arm{s}", 0.006, 250, "skin", bone=f"lowerarm.{s}", rigid=f"lowerarm.{s}", k=0.008)
        a.cap(e, w, 0.032, 0.020)
        hd = c.body(f"hand{s}", 0.0045, 600, "skin", bone=f"hand.{s}", rigid=f"hand.{s}", k=0.006)
        garb.skeletal_hand(hd, J, s, r=0.011, spread=0.024, length=0.12, claw=0.035)
        ft = c.body(f"foot{s}", 0.007, 200, "leather", bone=f"foot.{s}", rigid=f"foot.{s}", k=0.02)
        ft.cap((x * 0.10, 0.03, 0.06), (x * 0.10, -0.14, 0.045), 0.06, 0.042)
    # cinturón y amuleto
    belt = [(0.14 * np.sin(a), -0.125 * np.cos(a), 1.10 + 0.012 * np.sin(a * 2)) for a in np.linspace(0, 6.283, 40)[:-1]]
    c.sheet(sdf.tube("belt", belt, 0.018, "spine", "leather", seg=5, closed=True))
    c.sheet(sdf.chain("chain", (-0.11, -0.16, 1.45), (0.11, -0.16, 1.45), "chest", "brass", link=0.035, thick=0.005, sag=0.09))
    c.sheet(sdf.shard("charm", (0, -0.20, 1.36), (0, -0.21, 1.25), 0.028, "chest", "brass", seg=4))

    def overlay(rot, clip, t):
        if clip != "death":
            rot("spine", anims.anim.X, 0.08)
            rot("head", anims.anim.X, -0.04)

    anims.humanoid(c, table=dict(
        walk=("Walking_A", 1.3), run=("Running_A", 0.8), idle=("Idle", 3.0), attack_a=("Spellcast_Shoot", "hit"),
        attack_b=("1H_Melee_Attack_Slice_Diagonal", "hit"), attack_c=("Spellcast_Shoot", "hit"),
        death=("Death_A", 1.7)), overlay=overlay)
    return c
