"""Articulaciones de un humanoide de proporciones libres (T-pose KayKit, frente -Y, izquierda +X)."""
import numpy as np


def joints(hips=1.0, spine=1.12, chest=1.32, neck=1.55, neck_y=0.0, shoulder=0.19, sh_z=1.48,
           upper=0.30, fore=0.28, hand=0.09, hip_w=0.10, knee=0.54, ankle=0.09, foot_fwd=0.13, stance=0.0):
    J = {"root": (0, 0, 0), "hips": (0, 0, hips), "spine": (0, 0, spine), "chest": (0, 0, chest), "head": (0, neck_y, neck)}
    for s, x in (("l", 1), ("r", -1)):
        sx = x * shoulder
        J[f"upperarm.{s}"] = (sx, 0, sh_z)
        J[f"lowerarm.{s}"] = (sx + x * upper, 0.01, sh_z)
        J[f"wrist.{s}"] = (sx + x * (upper + fore * 0.9), 0, sh_z)
        J[f"hand.{s}"] = (sx + x * (upper + fore), 0, sh_z)
        J[f"handslot.{s}"] = (sx + x * (upper + fore + hand), -0.02, sh_z - 0.02)
        J[f"upperleg.{s}"] = (x * hip_w, 0, hips - 0.05)
        J[f"lowerleg.{s}"] = (x * (hip_w + stance * 0.5), -0.01, knee)
        J[f"foot.{s}"] = (x * (hip_w + stance), 0.02, ankle)
        J[f"toes.{s}"] = (x * (hip_w + stance), -foot_fwd + 0.02, 0.03)
    return {k: np.array(v, float) for k, v in J.items()}
