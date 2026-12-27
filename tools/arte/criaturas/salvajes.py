"""Los que nadie montó: potro, toro y fiera (los cuerpos de monturas.py sin aperos y con otro pelaje) y el ciervo."""
import math

import numpy as np

import core
import monturas as M
from anims import kf
from monturas import BASE, POSES, V, Surf, bones, cord, creature, ear, garb_point, ground_cut, legs_hoofed, mix_w, rear, ribbon

COATS = dict(
    potro=dict(coat=dict(c="8a6a48", c2="6a4e34", low=("2a211b", 0.42, 0.74), patch=[]), hair=dict(c="2a2018", c2="4a3826")),
    toro=dict(coat=dict(c="6a4a34", c2="4a3324"), pale=dict(c="8a6a50", c2="6a4e3a"), ruff=dict(c="4a3426", c2="64483a")),
    fiera=dict(coat=dict(c="a5713c", c2="7a4f28", rosette=None), face=dict(c="b07c46", c2="8a5a30"), muzzle=dict(c="d8c4a4", c2="b89a78"),
               eye=dict(c="e0a030", glow=("e0a030", 0.25))),
)


def wild(cid):
    M.BARE = True
    was = M.creature
    M.creature = lambda _cid, *a, **kw: was(cid, *a, **kw)
    try:
        c = dict(potro=M.horse, toro=M.ox, fiera=M.panther)[cid]()
    finally:
        M.BARE, M.creature = False, was
    c.tex = 1024
    for m, look in COATS[cid].items():
        c.mats[m] = {k: v for k, v in dict(c.mats[m], **look).items() if v is not None and v != []}
    return c


def deer(cid="ciervo"):
    j = dict(f=[(0.095, -0.37, 1.10), (0.125, -0.59, 0.89), (0.130, -0.38, 0.71), (0.115, -0.47, 0.385), (0.115, -0.47, 0.125), (0.115, -0.55, 0.03)],
             h=[(0.115, 0.46, 1.04), (0.145, 0.29, 0.75), (0.125, 0.67, 0.49), (0.115, 0.61, 0.125), (0.115, 0.53, 0.03)])
    back = dict(hips=V(0, 0.42, 1.05), mid=V(0, 0.03, 1.04), neck=V(0, -0.50, 1.10), head=V(0, -0.80, 1.56), nose=V(0, -1.12, 1.43),
                jaw=(V(0, -0.88, 1.48), V(0, -1.10, 1.385)), tail=[V(0, 0.72, 1.10), V(0, 0.79, 1.04), V(0, 0.82, 0.98), V(0, 0.83, 0.91)])
    B = bones(j, back)
    k = dict(walk=dict(duty=0.64, amp=0.31, lift=0.13, cf=1.35, ch=0.6, drop=-0.04),
             trot=dict(duty=0.42, amp=0.35, lift=0.22, cf=1.8, ch=0.75, drop=-0.05),
             run=dict(duty=0.24, amp=0.46, lift=0.30, cf=1.9, ch=0.85, drop=-0.08),
             neck=0.0, stretch=0.26, flex=0.16, rock=0.10, flag=0.8, call=lambda P, t, x, T: rear(P, x, T, up=0.1))
    c = creature(cid, 1024, B, (0.02, 1.2), k, dict(BASE, trot=0.62, run=0.46))
    H = lambda n: V(*B[n][1])
    white = [((0, 0.80, 1.00), (0.13, 0.12, 0.17), "ddd0b6"), ((0, -0.72, 1.22), (0.07, 0.10, 0.13), "cdbb9a"), ((0, -0.05, 0.80), (0.13, 0.42, 0.07), "cbb795")]
    c.mats = dict(
        coat=dict(c="7e4d2a", c2="5e3820", kind="fur", rough=0.72, hi=0.3, cav=0.6, low=("35241a", 0.18, 0.6), patch=white),
        muzzle=dict(c="1d1512", c2="2a1d18", kind="fur", rough=0.35, hi=0.3),
        hoof=dict(c="1c1612", c2="2c231c", kind="bone", rough=0.4, hi=0.4),
        horn=dict(c="8a6e4c", c2="5a4430", kind="bone", rough=0.6, hi=0.7),
        eye=dict(c="0c0705", rough=0.06, hi=0.2, cav=0.1),
        hair=dict(c="d8cbb0", c2="8a5a34", rough=0.8, feather=0.3),
    )
    b = c.body("torso", 0.010, 6200, "coat", bone="chest", k=0.08, blend=0.045, noise=((0.0018, 16, 3),))
    b.ell((0, -0.36, 0.94), (0.175, 0.29, 0.25), bone="chest")
    b.ell((0, -0.55, 0.95), (0.115, 0.13, 0.17), bone="chest", k=0.06)
    b.cap((0, -0.26, 0.95), (0, 0.34, 0.96), 0.185, 0.18, bone="spine1", squash=(0.92, 1, 1))
    b.ell((0, 0.02, 0.90), (0.18, 0.34, 0.17), bone="spine1", k=0.07)
    b.ell((0, 0.48, 1.00), (0.185, 0.27, 0.205), (-8, 0, 0), bone="hips")
    for x in (-1, 1):
        b.ell((x * 0.085, 0.60, 0.95), (0.105, 0.17, 0.20), bone="hips", k=0.05)
        b.ell((x * 0.105, -0.48, 0.96), (0.065, 0.12, 0.18), (26, 0, 0), bone=f"scap_f{'l' if x > 0 else 'r'}", k=0.05)
    b.cap((0, -0.50, 1.05), (0, -0.80, 1.52), 0.125, 0.064, bone="neck", squash=(0.78, 1, 1), k=0.08)
    b.cap((0, -0.58, 0.98), (0, -0.78, 1.40), 0.085, 0.05, bone="neck", squash=(0.8, 1, 1), k=0.06)  # garganta peluda
    b.ell((0, -0.86, 1.555), (0.070, 0.10, 0.078), (24, 0, 0), bone="head", k=0.035)
    b.cap((0, -0.89, 1.545), (0, -1.09, 1.45), 0.060, 0.036, bone="head", squash=(0.88, 1, 1), k=0.03)
    b.ell((0, -1.112, 1.438), (0.034, 0.030, 0.030), (30, 0, 0), bone="head", mat="muzzle", k=0.012)
    b.cap((0, -0.92, 1.475), (0, -1.07, 1.405), 0.034, 0.024, bone="jaw", k=0.015)
    for s, x in (("l", 1), ("r", -1)):
        ear(c, f"ear{s}", (x * 0.058, -0.825, 1.600), (x * 0.205, -0.795, 1.680), 0.085, "coat", "hair")
        b.ell((x * 0.064, -0.925, 1.565), (0.016, 0.024, 0.019), bone="head", mat="eye", k=0.004)
        legs_hoofed(b, B, H, s, dict(sh=0.085, arm=0.050, knee=0.032, cannon=0.0195, fet=0.027, hoof=0.040, thigh=0.125), "coat", "hoof", cloven=True)
    pts = [H(f"tail{i}") for i in (1, 2, 3)] + [V(*B["tail3"][2])]
    b.limb([pts[0] - V(0, 0.05, 0)] + pts[1:], [0.040, 0.036, 0.028, 0.012], ["tail1", "tail2", "tail3"], k=0.03)
    ground_cut(b)
    if cid == "cierva":
        return c
    # la cornamenta: una vara que se abre hacia atrás y vuelve, con cinco puntas por lado
    horns = c.body("horns", 0.0062, 1500, "horn", bone="head", rigid="head", k=0.010)
    for x in (-1, 1):
        beam = [(x * 0.040, -0.835, 1.625), (x * 0.105, -0.775, 1.735), (x * 0.215, -0.700, 1.860), (x * 0.300, -0.715, 1.995), (x * 0.305, -0.815, 2.120), (x * 0.265, -0.900, 2.200)]
        horns.limb(beam, [0.022, 0.0185, 0.0165, 0.0145, 0.012, 0.005], ["head"])
        for at, tip in ((0, (0.085, -1.000, 1.735)), (1, (0.150, -0.930, 1.850)), (2, (0.300, -0.860, 1.915)), (3, (0.390, -0.770, 2.110)), (4, (0.350, -0.760, 2.225))):
            a = V(*beam[at])
            t = V(x * tip[0], tip[1], tip[2])
            m = (a + t) / 2 + (0, 0, -0.018)
            horns.cap(a, m, 0.0145, 0.011, k=0.006)
            horns.cap(m, t, 0.011, 0.003, k=0.006)
        horns.torus(beam[0], 0.020, 0.008, (0, 25 * x, 0))
    rng = np.random.default_rng(5)
    nw = mix_w([(-0.78, "neck"), (-0.62, "neck"), (-0.50, "chest")])
    for i in range(26):  # la gorguera del macho
        t = i / 25
        a = V(rng.uniform(-0.05, 0.05), -0.80 + t * 0.20, 1.40 - t * 0.42)
        c.sheet(ribbon(f"ruff{i}", [a, a + (a[0] * 0.5, -0.045, -0.05), a + (a[0] * 0.7, -0.050, -0.13)], 0.045, (1, 0, 0), nw, "hair", n=3))
    return c


def build(cid):
    return deer(cid) if cid in ("ciervo", "cierva") else wild(cid)
