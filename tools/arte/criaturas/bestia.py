"""Bestias de cuatro patas sobre quad.py (fiera montaraz y toro cimarrón): huesos, patas con músculo y el apoyo en el
piso. La anatomía, las cabezas y el andar son de cada familia."""
import numpy as np

import core
import quad
import sdf


def bones(spine, fore, hind):
    """spine: dict hips/spine1/chest/neck/head/jaw/tail1..3 -> (cabeza, cola); fore: scap, upper, lower, paw, toe;
    hind: upper, lower, hock, paw, toe. Las x son del lado izquierdo."""
    parent = dict(hips="root", spine1="hips", chest="spine1", neck="chest", head="neck", jaw="head", tail1="hips",
                  tail2="tail1", tail3="tail2")
    B = {"root": (None, (0, 0, 0), (0, 0, 0.15))}
    for n, p in parent.items():
        B[n] = (p, *spine[n])
    for S, x in (("l", 1), ("r", -1)):
        m = lambda p: (x * p[0], p[1], p[2])
        for names, pts, par in (((f"scap_f{S}", f"upper_f{S}", f"lower_f{S}", f"paw_f{S}"), fore, "chest"),
                                ((f"upper_h{S}", f"lower_h{S}", f"hock_h{S}", f"paw_h{S}"), hind, "hips")):
            for i, n in enumerate(names):
                B[n] = (par if i == 0 else names[i - 1], m(pts[i]), m(pts[i + 1]))
    return B


def legs(b, c, B, r, hoof=False):
    """Patas sobre el cuerpo `b`. r: radios dict(sh, el, wr, paw, hip, knee, hock)."""
    H = lambda n: np.array(B[n][1], float)
    T = lambda n: np.array(B[n][2], float)
    for S, x in (("l", 1), ("r", -1)):
        sc, up, lo, pw, toe = H(f"scap_f{S}"), H(f"upper_f{S}"), H(f"lower_f{S}"), H(f"paw_f{S}"), T(f"paw_f{S}")
        b.cap(sc, up, r["sh"], r["sh"] * 0.95, bone=f"scap_f{S}", squash=(0.72, 1, 1), k=0.06)
        b.cap(up, lo, r["sh"] * 0.92, r["el"], bone=f"upper_f{S}", k=0.035)
        b.ell((up + lo) / 2 + (x * r["el"] * 0.3, 0.015, 0.04), (r["el"] * 1.3, r["el"] * 1.9, r["el"] * 1.7), bone=f"upper_f{S}", k=0.03)
        b.ell(lo + (0, 0.02, 0), (r["el"] * 1.05, r["el"] * 1.35, r["el"] * 1.15), bone=f"lower_f{S}", k=0.018)
        b.cap(lo, pw, r["el"], r["wr"], bone=f"lower_f{S}", k=0.018)
        hp, kn, hk, hw, htoe = H(f"upper_h{S}"), H(f"lower_h{S}"), H(f"hock_h{S}"), H(f"paw_h{S}"), T(f"paw_h{S}")
        b.cap(hp, kn, r["hip"], r["knee"], bone=f"upper_h{S}", squash=(0.72, 1, 1), k=0.06)
        b.ell(kn, (r["knee"] * 0.9, r["knee"] * 1.15, r["knee"] * 1.05), bone=f"lower_h{S}", k=0.025)
        b.cap(kn, hk, r["knee"], r["hock"], bone=f"lower_h{S}", k=0.018)
        b.cap(hk, hw, r["hock"] * 1.05, r["wr"] * 0.95, bone=f"hock_h{S}", k=0.018)
        for leg, a, end in (("f", pw, toe), ("h", hw, htoe)):
            bone = f"paw_{leg}{S}"
            if hoof:
                hf = c.body(f"pezuna_{leg}{S}", 0.0065, 190, "horn", bone=bone, rigid=bone, k=0.008, sharp=40)
                mid = np.array((a[0], (a[1] + end[1]) / 2, 0.045))
                hf.cap(a, mid, r["wr"] * 1.1, r["paw"] * 0.85)
                hf.cap(mid + (0, 0, 0.02), mid + (0, -0.015, -0.01), r["paw"] * 0.85, r["paw"] * 0.95, squash=(1.0, 1.05, 0.7))
                hf.box(mid + (0, -r["paw"], -0.01), (0.006, r["paw"] * 0.6, 0.05), sub=True, k=0.003, mat="dark")
            else:
                b.cap(a, end, r["paw"], r["paw"] * 0.82, bone=bone, squash=(1.3, 1, 0.72), k=0.022)
                claws = []
                for k in (-1.5, -0.5, 0.5, 1.5):
                    q = end + (k * r["paw"] * 0.55, 0.0, 0.0)
                    b.ell(q + (0, 0.012, 0.004), (r["paw"] * 0.34, r["paw"] * 0.55, r["paw"] * 0.4), bone=bone, k=0.008)
                    claws.append(sdf.shard(f"u{leg}{S}{k}", q + (0, -0.02, 0.012), q + (k * 0.01, -r["paw"] * 1.35, -0.010), 0.014, bone, "claw", seed=int(k * 2) + 5))
                c.sheet(claws)


def clips(rig, ground, overlay):
    out = quad.clips(rig, overlay)
    hips = rig.ix["hips"]
    for name, cl in out.items():
        for k in range(cl["n"]):
            for _ in range(3):
                D, pos = core.pose_of(rig, cl, k)
                z = ground(D, pos)
                if name != "death" and z > -0.006:
                    break
                if name == "spawn" and k < cl["n"] * 0.35:
                    break                                   # aparece desde abajo
                cl["tracks"]["hips"]["p"][k] -= rig.R[hips].T @ np.array((0, 0, z - 0.004))
    return out
