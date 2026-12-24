"""Acechador: sabueso de ceniza. Patas largas, costillar abierto con brasas, omóplatos como cuchillas, fauces partidas."""
import numpy as np

import core
import quad
import sdf

POSES = [("walk", 0.15, 90), ("run", 0.75, 90), ("attack_b", 0.62, 60), ("attack_a", 0.52, 30)]
EMBER = "ff5a0c"

BONES = {
    "root": (None, (0, 0, 0), (0, 0, 0.15)),
    "hips": ("root", (0, 0.40, 0.90), (0, 0.55, 0.92)),
    "spine1": ("hips", (0, 0.20, 0.94), (0, -0.05, 0.98)),
    "chest": ("spine1", (0, -0.12, 0.98), (0, -0.42, 1.02)),
    "neck": ("chest", (0, -0.48, 1.02), (0, -0.70, 1.00)),
    "head": ("neck", (0, -0.70, 1.00), (0, -1.12, 0.92)),
    "jaw": ("head", (0, -0.78, 0.90), (0, -1.08, 0.78)),
    "tail1": ("hips", (0, 0.56, 0.94), (0, 0.82, 0.88)),
    "tail2": ("tail1", (0, 0.82, 0.88), (0, 1.08, 0.76)),
    "tail3": ("tail2", (0, 1.08, 0.76), (0, 1.36, 0.66)),
}
for S, x in (("l", 1), ("r", -1)):
    BONES.update({
        f"scap_f{S}": ("chest", (x * 0.12, -0.26, 1.14), (x * 0.20, -0.42, 0.86)),
        f"upper_f{S}": (f"scap_f{S}", (x * 0.20, -0.42, 0.86), (x * 0.23, -0.22, 0.54)),
        f"lower_f{S}": (f"upper_f{S}", (x * 0.23, -0.22, 0.54), (x * 0.23, -0.42, 0.13)),
        f"paw_f{S}": (f"lower_f{S}", (x * 0.23, -0.42, 0.13), (x * 0.23, -0.58, 0.04)),
        f"upper_h{S}": ("hips", (x * 0.17, 0.42, 0.88), (x * 0.23, 0.20, 0.57)),
        f"lower_h{S}": (f"upper_h{S}", (x * 0.23, 0.20, 0.57), (x * 0.21, 0.58, 0.33)),
        f"hock_h{S}": (f"lower_h{S}", (x * 0.21, 0.58, 0.33), (x * 0.21, 0.45, 0.09)),
        f"paw_h{S}": (f"hock_h{S}", (x * 0.21, 0.45, 0.09), (x * 0.21, 0.30, 0.04)),
    })


def build(cid="acechador", pal=None):
    pal = pal or {}
    ember = pal.get("ember", EMBER)
    c = core.Creature(cid, tex=1024, emis=5.0)
    c.bones = BONES
    c.hands = ("paw_fr", "paw_fl")
    c.mouth, c.centre = (0, -1.15, 0.88), (0, -0.1, 0.9)
    H = lambda n: np.array(BONES[n][1], float)
    c.mats = dict(
        hide=dict(c=pal.get("hide", "3d3735"), c2=pal.get("hide2", "625a54"), kind="hide", rough=0.92,
                  crack_glow=(ember, 4.2, 0.07, 0.05)),
        bone=dict(c="978a72", c2="6e6152", kind="bone", rough=0.65),
        blade=dict(c="7d7266", c2="2e2926", kind="bone", rough=0.5, hi=0.9),
        claw=dict(c="2a2422", kind="bone", rough=0.4, hi=0.8),
        ember=dict(c=ember, glow=(ember, 1.0)),
        core=dict(c="ffb040", glow=("ffa030", 1.2)),
        flesh=dict(c="241412", c2="4a1c10", kind="hide", rough=0.6, crack_glow=(ember, 8.0, 0.14, 0.4)),
        ash=dict(c="6b655f", c2="3a3634", kind="hide", rough=0.98),
    )
    b = c.body("torso", 0.009, 6200, "hide", bone="chest", k=0.05, blend=0.035,
               noise=((0.007, 22, 1), (0.012, 8, 2)))
    # pecho profundo, cintura hundida, grupa huesuda
    b.ell((0, -0.24, 0.96), (0.235, 0.33, 0.29), (12, 0, 0), bone="chest")
    b.ell((0, -0.34, 1.12), (0.19, 0.20, 0.13), bone="chest")
    b.cap((0, -0.05, 1.05), (0, 0.36, 0.95), 0.115, 0.095, bone="spine1", squash=(1, 1, 0.85))
    b.ell((0, 0.02, 0.90), (0.10, 0.19, 0.09), bone="spine1", k=0.09)
    b.ell((0, 0.42, 0.91), (0.17, 0.20, 0.17), (-14, 0, 0), bone="hips")
    for x in (-1, 1):
        b.cap((x * 0.13, 0.33, 1.03), (x * 0.17, 0.52, 0.93), 0.05, 0.035, bone="hips", k=0.04)
        # costado abierto
        b.ell((x * 0.245, -0.17, 0.90), (0.17, 0.235, 0.20), (14, 0, 0), sub=True, k=0.02, mat="flesh")
    # cuello y cabeza en cuña
    b.cap((0, -0.44, 1.05), (0, -0.72, 1.02), 0.125, 0.085, bone="neck", squash=(0.85, 1, 1))
    b.cap((0, -0.50, 0.94), (0, -0.73, 0.94), 0.07, 0.05, bone="neck")
    b.ell((0, -0.80, 1.015), (0.125, 0.15, 0.10), bone="head", k=0.035)
    b.cap((0, -0.84, 1.00), (0, -1.14, 0.945), 0.085, 0.038, bone="head", squash=(1.05, 1, 0.8), k=0.025)
    for x in (-1, 1):
        b.cap((x * 0.085, -0.90, 1.045), (x * 0.10, -0.74, 1.09), 0.024, 0.05, bone="head", k=0.018)   # ceja ciega
        b.cap((x * 0.10, -0.76, 1.08), (x * 0.20, -0.52, 1.20), 0.042, 0.004, bone="head", mat="blade", k=0.012)  # orejas-púa
    b.box((0, -1.02, 0.885), (0.13, 0.22, 0.038), (-9, 0, 0), sub=True, k=0.008, mat="flesh")   # boca
    b.cap((0, -1.22, 1.00), (0, -0.82, 1.14), 0.02, 0.012, sub=True, k=0.008, mat="ember")      # hocico partido
    b.ell((0, -0.90, 0.925), (0.055, 0.17, 0.028), (-9, 0, 0), bone="head", mat="ember", k=0.004)
    # patas
    for S, x in (("l", 1), ("r", -1)):
        sc, up, lo, pw = H(f"scap_f{S}"), H(f"upper_f{S}"), H(f"lower_f{S}"), H(f"paw_f{S}")
        toe = np.array(BONES[f"paw_f{S}"][2])
        b.cap(sc, up, 0.085, 0.085, bone=f"scap_f{S}", squash=(0.75, 1, 1), k=0.05)
        b.cap(up, lo, 0.085, 0.042, bone=f"upper_f{S}", k=0.03)
        b.ell(lo + (0, 0.015, 0), (0.048, 0.06, 0.055), bone=f"lower_f{S}", k=0.015)
        b.cap(lo, pw, 0.042, 0.034, bone=f"lower_f{S}", k=0.015)
        b.cap(pw, toe, 0.052, 0.045, bone=f"paw_f{S}", squash=(1.3, 1, 0.75), k=0.02)
        hp, kn, hk, hw = H(f"upper_h{S}"), H(f"lower_h{S}"), H(f"hock_h{S}"), H(f"paw_h{S}")
        htoe = np.array(BONES[f"paw_h{S}"][2])
        b.cap(hp + (0, 0, -0.02), kn, 0.115, 0.055, bone=f"upper_h{S}", squash=(0.7, 1, 1), k=0.05)
        b.ell(kn, (0.045, 0.06, 0.055), bone=f"lower_h{S}", k=0.02)
        b.cap(kn, hk, 0.055, 0.032, bone=f"lower_h{S}", k=0.015)
        b.cap(hk, hw, 0.034, 0.030, bone=f"hock_h{S}", k=0.015)
        b.cap(hw, htoe, 0.048, 0.042, bone=f"paw_h{S}", squash=(1.3, 1, 0.75), k=0.02)
    pts = [H("tail1"), H("tail2"), H("tail3"), np.array(BONES["tail3"][2])]
    b.limb(pts, [0.07, 0.045, 0.03, 0.008], ["tail1", "tail2", "tail3"], k=0.02)

    jaw = c.body("jaw", 0.006, 600, "hide", bone="jaw", rigid="jaw", k=0.015, noise=((0.004, 30, 5),))
    jaw.cap((0, -0.80, 0.905), (0, -1.09, 0.80), 0.055, 0.026, squash=(1.35, 1, 0.65))
    for x in (-1, 1):
        jaw.cap((x * 0.085, -0.77, 0.93), (x * 0.045, -0.92, 0.855), 0.028, 0.022)
    jaw.ell((0, -0.93, 0.885), (0.045, 0.14, 0.018), (-20, 0, 0), mat="ember", k=0.004)

    ribs = c.body("ribs", 0.0065, 1700, "bone", bone="chest", k=0.008, blend=0.02)
    for x in (-1, 1):
        for i, (y, sc_) in enumerate(((-0.34, 0.92), (-0.245, 1.0), (-0.15, 1.0), (-0.055, 0.92), (0.035, 0.76))):
            bone = "chest" if y < -0.05 else "spine1"
            top = (x * 0.07, y - 0.01, 1.12 - 0.01 * i)
            mid = (x * 0.235 * sc_, y + 0.035, 0.945)
            low = (x * 0.175 * sc_, y + 0.06, 0.80 + 0.012 * i)
            end = (x * 0.045, y + 0.045, 0.72 + 0.04 * i)
            ribs.limb([top, mid, low, end], [0.028, 0.022, 0.018, 0.008], [bone])
    heart = c.body("heart", 0.011, 500, "ember", bone="chest", rigid="chest", k=0.03, noise=((0.018, 14, 8),))
    heart.ell((0, -0.19, 0.90), (0.075, 0.17, 0.12), (14, 0, 0))
    heart.ell((0, -0.22, 0.93), (0.10, 0.07, 0.07), mat="core")
    heart.cap((0, -0.08, 0.90), (0, 0.10, 0.92), 0.05, 0.02)

    # cuchillas de omóplato y cresta
    for S, x in (("l", 1), ("r", -1)):
        bl = c.body(f"blade{S}", 0.0065, 450, "blade", bone=f"scap_f{S}", rigid=f"scap_f{S}", k=0.012, sharp=35)
        root = np.array((x * 0.14, -0.30, 1.10))
        bl.cap(root, (x * 0.24, -0.18, 1.36), 0.075, 0.042, squash=(0.33, 1, 1))
        bl.cap((x * 0.24, -0.18, 1.36), (x * 0.29, 0.10, 1.50), 0.043, 0.002, squash=(0.33, 1, 1))
        bl.cap((x * 0.19, -0.30, 1.19), (x * 0.27, -0.36, 1.30), 0.030, 0.002, squash=(0.5, 1, 1))
    claws, spine = [], []
    for S, x in (("l", 1), ("r", -1)):
        for leg in "fh":
            toe = np.array(BONES[f"paw_{leg}{S}"][2])
            for k in (-1, 0, 1):
                a = toe + (k * 0.036, 0.02, 0.008)
                claws.append(sdf.shard(f"claw{leg}{S}{k}", a, a + (k * 0.012, -0.085, -0.045), 0.016, f"paw_{leg}{S}", "claw", seed=k + 2))
    rng = np.random.default_rng(4)
    for i, (y, z, h, bone) in enumerate(((-0.56, 1.12, 0.10, "neck"), (-0.44, 1.19, 0.15, "chest"), (-0.14, 1.22, 0.17, "chest"),
                                         (-0.01, 1.15, 0.16, "spine1"), (0.11, 1.10, 0.14, "spine1"), (0.23, 1.06, 0.13, "spine1"),
                                         (0.36, 1.07, 0.12, "hips"), (0.50, 1.06, 0.10, "hips"), (0.70, 0.95, 0.08, "tail1"),
                                         (0.96, 0.85, 0.07, "tail2"))):
        spine.append(sdf.shard(f"spk{i}", (rng.uniform(-.01, .01), y, z - 0.04), (rng.uniform(-.02, .02), y + h * 0.75, z + h), 0.032, bone, "blade", seed=i))
        for j in range(2):  # ceniza que chorrea
            x = rng.choice((-1, 1)) * rng.uniform(0.05, 0.11)
            y2 = y + rng.uniform(-0.05, 0.05)
            L = rng.uniform(0.07, 0.19)
            spine.append(sdf.tube(f"drip{i}_{j}", [(x * 0.6, y2, z - 0.015), (x, y2 + 0.015, z - 0.06), (x * 1.12, y2 + 0.025, z - 0.06 - L)],
                                  [0.014, 0.009, 0.002], bone, "ash", seg=4))
    for k in range(5):  # colmillos
        for x in (-1, 1):
            y = -0.90 - k * 0.052
            w = 0.062 - k * 0.007
            spine.append(sdf.shard(f"t{k}{x}", (x * w, y, 0.935 - k * 0.006), (x * w * 0.95, y - 0.008, 0.875 - k * 0.012 - (0.03 if k == 3 else 0)), 0.011, "head", "bone", seed=k))
            spine.append(sdf.shard(f"u{k}{x}", (x * w * 0.8, y - 0.02, 0.85 - k * 0.012), (x * w * 0.8, y - 0.02, 0.905 - k * 0.014), 0.009, "jaw", "bone", seed=k + 7))
    c.sheet(claws, spine)
    c.clips = quad.clips
    return c
