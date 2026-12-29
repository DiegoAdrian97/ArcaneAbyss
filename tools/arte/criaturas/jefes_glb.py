"""Jefes que ya tienen malla y esqueleto en assets/models/chars (su generador no está en el repo): no se toca el .glb ni las
texturas; acá salen los 16 clips y los sockets, y godot_build.gd arma el .tscn (escala en el nodo del modelo).
Uso: python tools/arte/criaturas/jefes_glb.py <id>...   y después godot_build.gd -- <id>..."""
import json
import math
import os
import sys

import build  # deja las rutas armadas  # noqa: F401

import bpy
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import bipedo as bp
import core
from bipedo import E, arc, v

TAU = math.tau
s = math.sin


class Arms:
    """Poses dichas por dónde va la muñeca respecto del hombro, en largos de brazo (afuera, adelante, arriba):
    sirve igual con reposo en T."""

    def __init__(self, rig):
        H = lambda n: rig.head[rig.ix[n]]
        self.rest = {k: H(f"hand.{k}") - H(f"upperarm.{k}") for k in "lr"}
        self.L = {k: float(np.linalg.norm(H(f"lowerarm.{k}") - H(f"upperarm.{k}")) +
                           np.linalg.norm(H(f"hand.{k}") - H(f"lowerarm.{k}"))) for k in "lr"}
        self.rig = rig
        self.leg = float(H("upperleg.l")[2] - H("foot.l")[2])

    def __call__(self, P, side, out, fwd, up):
        x = 1 if side == "l" else -1
        P.hand[side] = v(x * out, -fwd, up) * self.L[side] - self.rest[side]


def aim(rig, P, side, d):
    """Apunta lo que lleva la mano (en reposo mira al frente, -Y) hacia d = (afuera, adelante, arriba), en el marco del pecho:
    así la hoja va donde se le dice y no donde caiga el giro del antebrazo."""
    D = bp.solve(rig, P)[0]
    x = 1 if side == "l" else -1
    to = D[rig.ix["chest"]] @ v(x * d[0], -d[1], d[2])
    to /= np.linalg.norm(to)
    a = D[rig.ix["chest"]] @ v(0, -1, 0)
    n, c = np.cross(a, to), float(a @ to)
    K = np.array(((0, -n[2], n[1]), (n[2], 0, -n[0]), (-n[1], n[0], 0)))
    turn = np.eye(3) + K + K @ K / (1 + c) if c > -0.999 else np.diag((-1.0, -1.0, 1.0))
    P.wrist[side] = D[rig.ix[f"lowerarm.{side}"]].T @ turn @ D[rig.ix["chest"]]


def mix(a, b, k):
    return tuple(x + (y - x) * k for x, y in zip(a, b))


def keys(x, rest, *poses):
    """(peso, destino) encadenados sobre la postura de reposo."""
    out = rest
    for k, to in poses:
        out = mix(out, to, k)
    return out


def coloso(A):
    """Montaña de cristal: lenta, el peso cae a cada paso, los puños pegan como derrumbes."""
    leg = A.leg

    def pose(name, t, x):
        P = bp.Pose()
        down = (0.42, 0.10, -0.86)          # puños colgando separados del cuerpo
        hl, hr = down, down
        P.spine, P.chest, P.head = E(0.10), E(0.08), E(-0.05)
        P.off = v(0, 0, -0.06 * leg)
        for k, sx in (("l", 1), ("r", -1)):
            P.foot[k] = v(sx * 0.05 * leg, 0, 0)
        if name == "idle":
            b = s(TAU * t)
            P.off = v(0.02 * leg * s(TAU * t + 1.5), 0, (-0.06 + 0.012 * b) * leg)
            P.chest = E(0.08 + 0.035 * b, 0.04 * s(TAU * t + 1))
            P.head = E(-0.05, 0.22 * s(TAU * t))
            hl = (0.42 + 0.03 * b, 0.10, -0.86)
            hr = (0.42 + 0.03 * s(TAU * t + 2), 0.10, -0.86)
        elif name in ("walk", "run"):
            fast = name == "run"
            amp, duty = (0.42, 0.55) if fast else (0.32, 0.70)
            for k, ph in (("l", 0.0), ("r", 0.5)):
                y, z = bp.step(t + ph, duty, amp * leg, (0.22 if fast else 0.16) * leg)
                P.foot[k] = P.foot[k] + v(0, y, z)
            w = s(TAU * t)
            thud = abs(s(TAU * t)) ** 0.4
            P.off = v(0.09 * leg * w, 0, (-0.16 + 0.07 * thud) * leg)
            P.hips = E(0, 0.12 * w, -0.06 * w)
            P.spine = E(0.24 if fast else 0.14, -0.05 * w, 0.08 * w)
            P.chest = E(0.10, -0.20 * w, 0.06 * w)
            P.head = E(-0.20 if fast else -0.08, 0.08 * w)
            sw = 0.38 if fast else 0.24
            hl = (0.46, 0.08 - sw * w, -0.82)
            hr = (0.46, 0.08 + sw * w, -0.82)
        elif name == "attack_a":   # puñetazo de derecha: recoge atrás y descarga todo el torso
            g = arc(x, (0, 0), (0.75, 1), (0.9, 1.06), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.9, 0), (1.0, 1), (1.2, 1), (1.45, 0))
            hr = keys(1, down, (g, (0.60, -0.55, 0.15)), (go, (0.10, 0.95, -0.22)))
            hl = keys(1, down, (g, (0.45, 0.45, -0.45)), (go, (0.60, -0.30, -0.65)))
            P.spine = E(0.10 - 0.10 * g + 0.22 * go, -0.30 * g + 0.30 * go)
            P.chest = E(0.08 - 0.08 * g + 0.14 * go, -0.40 * g + 0.34 * go)
            P.off = v(0, (0.08 * g - 0.20 * go) * leg, (-0.06 - 0.10 * go) * leg)
            P.foot["l"] = P.foot["l"] + v(0, -0.20 * leg * go, 0)
        elif name == "attack_b":   # los dos puños arriba y martillazo al piso
            g = arc(x, (0, 0), (0.75, 1), (0.9, 1.04), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.9, 0), (1.0, 1), (1.2, 1), (1.45, 0))
            hl = keys(1, down, (g, (0.30, 0.12, 0.92)), (go, (0.12, 0.66, -0.72)))
            hr = hl
            P.spine = E(0.10 - 0.24 * g + 0.34 * go)
            P.chest = E(0.08 - 0.16 * g + 0.22 * go)
            P.head = E(-0.05 - 0.22 * g + 0.10 * go)
            P.off = v(0, -0.10 * leg * go, (-0.06 + 0.04 * g - 0.22 * go) * leg)
        elif name == "attack_c":   # abre los brazos, junta la gravedad y la suelta golpeando el pecho hacia afuera
            g = arc(x, (0, 0), (0.70, 1), (0.9, 1), (1.02, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.9, 0), (1.02, 1), (1.22, 1), (1.45, 0))
            hl = keys(1, down, (g, (0.95, 0.12, 0.10)), (go, (0.14, 0.72, -0.30)))
            hr = hl
            P.chest = E(0.08 - 0.22 * g + 0.20 * go)
            P.spine = E(0.10 - 0.10 * g + 0.20 * go)
            P.head = E(-0.05 - 0.20 * g + 0.20 * go, 0, 0.04 * s(t * 70) * g)
            P.off = v(0, -0.06 * leg * go, (-0.06 + 0.03 * g - 0.16 * go) * leg)
        elif name == "cast":       # apunta el brazo izquierdo: de ahí sale el rayo
            k = arc(x, (0, 0), (0.70, 1), (1.15, 1), (1.45, 0))
            rec = arc(x, (0, 0), (0.95, 0), (1.02, 1), (1.3, 0))
            hl = keys(1, down, (k, (0.20, 0.92 - 0.14 * rec, 0.08)))
            hr = keys(1, down, (k, (0.62, -0.20, -0.62)))
            P.chest = E(0.08 - 0.10 * rec, -0.22 * k)
            P.spine = E(0.10, -0.12 * k)
            P.head = E(-0.05, 0.10 * k)
            P.off = v(0, (-0.05 * k + 0.06 * rec) * leg, -0.08 * leg)
        elif name in ("cast_big", "summon"):   # alza los brazos al cielo y los clava abiertos
            k = arc(x, (0, 0), (0.80, 1), (0.92, 1), (1.45, 0))
            go = arc(x, (0, 0), (0.92, 0), (1.02, 1), (1.22, 1), (1.45, 0))
            hl = keys(1, down, (k, (0.55, 0.15, 0.80)), (go, (0.75, 0.40, -0.45)))
            hr = hl
            P.spine = E(0.10 - 0.18 * k + 0.20 * go)
            P.chest = E(0.08 - 0.20 * k + 0.20 * go)
            P.head = E(-0.05 - 0.35 * k + 0.20 * go)
            P.off = v(0, 0, (-0.06 + 0.04 * k - 0.16 * go) * leg)
        elif name == "taunt":      # se golpea los puños delante del pecho y ruge
            up = arc(t, (0, 0), (0.2, 1), (0.82, 1), (1, 0))
            hit = max(0.0, s(TAU * 2.5 * t)) * up
            hl = keys(1, down, (up, (0.42 - 0.44 * hit, 0.62, -0.22)))
            hr = hl
            P.chest = E(0.08 - 0.20 * up + 0.10 * hit)
            P.head = E(-0.05 - 0.28 * up, 0.25 * s(TAU * 3 * t) * up)
            P.off = v(0, 0, (-0.06 - 0.05 * hit) * leg)
        elif name == "hit":
            k = arc(t, (0, 0), (0.3, 1), (1, 0))
            P.spine, P.chest = E(0.10 - 0.14 * k), E(0.08 - 0.10 * k, 0.16 * k)
            P.head = E(-0.05 - 0.2 * k, -0.2 * k)
            P.off = v(0, 0.05 * leg * k, -0.08 * leg)
            hl = hr = keys(1, down, (k, (0.62, -0.10, -0.66)))
        elif name == "stagger":    # cae sobre una rodilla y se apoya en el puño derecho
            k = arc(t, (0, 0), (0.2, 1), (0.75, 0.9), (1, 0))
            P.spine = E(0.10 + 0.26 * k, 0, 0.08 * k)
            P.chest = E(0.08 + 0.18 * k, -0.20 * k)
            P.head = E(-0.05 + 0.40 * k, 0.2 * k * s(t * 9))
            P.off = v(-0.05 * leg * k, 0.04 * leg * k, (-0.06 - 0.25 * k) * leg)
            P.foot["r"] = P.foot["r"] + v(0, 0.45 * leg * k, 0)
            hr = keys(1, down, (k, (0.25, 0.45, -0.88)))
            hl = keys(1, down, (k, (0.70, -0.20, -0.60)))
        elif name == "block":      # antebrazos como portón delante de la lente
            k = min(1.0, t * 2.2)
            hl = hr = keys(1, down, (k, (-0.05, 0.62, 0.02)))
            P.head = E(-0.05 + 0.2 * k)
            P.chest = E(0.08 + 0.10 * k)
            P.off = v(0, 0, (-0.06 - 0.10 * k) * leg)
        elif name == "dodge":
            k = arc(t, (0, 0), (0.45, 1), (1, 0))
            P.off = v(0, 0.14 * leg * k, (-0.06 - 0.10 * k) * leg)
            P.chest = E(0.08 - 0.12 * k)
            P.foot["r"] = P.foot["r"] + v(0, 0.30 * leg * k, 0.08 * leg * k)
            hl = hr = keys(1, down, (k, (0.55, 0.35, -0.70)))
        elif name == "death":      # se le vencen las rodillas y se derrumba de boca
            k = arc(x, (0, 0), (0.7, 1), (2.4, 1))
            f = arc(x, (0, 0), (0.8, 0), (1.7, 1), (1.85, 0.93), (2.0, 1), (2.4, 1))
            P.off = v(0, 0, (-0.06 - 0.38 * k) * leg)
            P.root = E(1.30 * f)
            P.spine = E(0.10 + 0.20 * k - 0.10 * f, 0, 0.10 * f)
            P.chest = E(0.08 + 0.16 * k - 0.10 * f, 0.2 * f)
            P.head = E(-0.05 + 0.35 * k - 0.55 * f, 0.5 * f)
            hl = keys(1, down, (k, (0.70, 0.20, -0.62)), (f, (0.85, 0.30, 0.20)))
            hr = keys(1, down, (k, (0.60, 0.30, -0.66)), (f, (0.80, 0.55, -0.05)))
        elif name == "spawn":      # brota del suelo hecho un ovillo y se endereza
            k = arc(x, (0, 0), (1.4, 1), (2.4, 1))
            g = arc(x, (0, 0), (1.1, 0), (2.0, 1), (2.4, 1))
            P.root_off = v(0, 0, -4.6 * (1 - k))
            P.spine = E(0.10 + 0.30 * (1 - g))
            P.chest = E(0.08 + 0.25 * (1 - g))
            P.head = E(-0.05 + 0.45 * (1 - g))
            P.off = v(0, 0, (-0.06 - 0.22 * (1 - g)) * leg)
            hl = hr = keys(1, down, (1 - g, (0.05, 0.60, -0.45)))
        A(P, "l", *hl)
        A(P, "r", *hr)
        return P
    return pose


def inquisidor(A):
    """Voss, duelista: derecho como una vara, en guardia de esgrima, la mano izquierda a la espalda; pega seco y vuelve."""
    leg, rig = A.leg, A.rig

    j = rig.ix["hand.r"]
    blade_pts = A.points["r"] - rig.head[j]        # lo que cuelga de la mano derecha, en reposo

    def tip(P):
        D, pos, _ = bp.solve(rig, P)
        return float((pos[j] + blade_pts @ D[j].T)[:, 2].min())

    def pose(name, t, x):
        P = bp.Pose()
        hr, hl = (0.30, 0.34, -0.72), (0.14, -0.40, -0.66)     # espada baja adelante, izquierda atrás
        blade, palm = (-0.05, 0.86, -0.50), (0.0, 1.0, -0.2)
        rh, rb = hr, blade
        P.spine, P.chest, P.head = E(0.02), E(-0.03, 0.14), E(0.02, -0.12)
        P.foot["l"], P.foot["r"] = v(0.03, 0.12, 0), v(-0.04, -0.20, 0)
        P.off = v(0, 0, -0.05 * leg)
        if name == "idle":
            b = s(TAU * t)
            P.off = v(0.012 * s(TAU * t + 1), 0.012 * b, (-0.05 + 0.008 * s(2 * TAU * t)) * leg)
            P.chest = E(-0.03 + 0.018 * b, 0.14 + 0.03 * s(TAU * t + 2))
            P.head = E(0.02, -0.12 + 0.20 * s(TAU * t) * abs(s(TAU * t)))
            hr = (0.30, 0.34, -0.72 + 0.03 * b)
            blade = (-0.05 + 0.10 * s(TAU * t + 0.8), 0.86, -0.50)
        elif name in ("walk", "run"):
            fast = name == "run"
            for k, ph in (("l", 0.0), ("r", 0.5)):
                y, z = bp.step(t + ph, 0.42 if fast else 0.64, (0.62 if fast else 0.34) * leg, (0.22 if fast else 0.08) * leg)
                P.foot[k] = v(0.02 if k == "l" else -0.02, y, z)
            w = s(TAU * t)
            P.off = v(0.02 * w, 0, (-0.03 if fast else -0.04) * leg + 0.04 * leg * abs(w))
            P.hips = E(0, 0.10 * w)
            P.spine = E(0.24 if fast else 0.03)
            P.chest = E(0.10 if fast else -0.02, -0.12 * w)
            P.head = E(-0.18 if fast else 0.02, 0.06 * w)
            hr, blade = ((0.34, -0.10, -0.66), (0.25, -0.60, -0.40)) if fast else ((0.32, 0.26 + 0.08 * w, -0.72), blade)
            hl = (0.30, -0.45, -0.50) if fast else (0.14, -0.40 - 0.06 * w, -0.66)
        elif name == "attack_a":   # tajo en diagonal: carga sobre el hombro y cruza hasta la cadera contraria
            g = arc(x, (0, 0), (0.55, 1), (0.88, 1.04), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.9, 0), (1.0, 1), (1.14, 1), (1.45, 0))
            hr = keys(1, rh, (g, (0.42, -0.10, 0.36)), (go, (-0.34, 0.62, -0.48)))
            blade = keys(1, rb, (g, (0.30, -0.55, 0.75)), (go, (-0.80, 0.45, -0.40)))
            P.chest = E(-0.03 - 0.08 * g + 0.20 * go, 0.14 - 0.55 * g + 0.45 * go)
            P.spine = E(0.02 + 0.14 * go, -0.18 * g + 0.16 * go)
            P.head = E(0.02, -0.12 + 0.35 * g - 0.25 * go)
            P.off = v(0, -0.16 * leg * go, (-0.05 - 0.10 * go) * leg)
            P.foot["r"] = P.foot["r"] + v(0, -0.30 * leg * go, 0.10 * leg * s(math.pi * min(1, go)))
        elif name == "attack_b":   # sentencia: gira el torso entero y barre de lado a lado, a fondo
            g = arc(x, (0, 0), (0.70, 1), (0.88, 1.05), (1.02, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.9, 0), (1.02, 1), (1.2, 1), (1.45, 0))
            hr = keys(1, rh, (g, (0.85, -0.45, -0.02)), (go, (-0.20, 0.92, -0.12)))
            blade = keys(1, rb, (g, (0.75, -0.65, 0.05)), (go, (-0.55, 0.83, -0.05)))
            hl = keys(1, hl, (g, (0.30, 0.55, -0.20)), (go, (0.65, -0.55, -0.35)))
            P.chest = E(-0.03 + 0.14 * go, 0.14 - 0.80 * g + 0.55 * go)
            P.spine = E(0.02 + 0.14 * go, -0.25 * g + 0.20 * go)
            P.head = E(0.02, -0.12 + 0.60 * g - 0.30 * go)
            P.off = v(0, (0.08 * g - 0.26 * go) * leg, (-0.05 - 0.14 * go) * leg)
            P.foot["r"] = P.foot["r"] + v(0, -0.46 * leg * go, 0)
        elif name == "attack_c":   # carga del juramento: la hoja por delante como un ariete
            g = arc(x, (0, 0), (0.60, 1), (0.85, 1), (1.0, 0), (1.45, 0))
            go = arc(x, (0, 0), (0.85, 0), (1.0, 1), (1.30, 1), (1.45, 0))
            hr = keys(1, rh, (g, (0.20, -0.35, -0.30)), (go, (0.02, 0.96, -0.14)))
            blade = keys(1, rb, (g, (0.0, 1.0, 0.0)), (go, (0.0, 1.0, -0.02)))
            hl = keys(1, hl, (go, (0.45, -0.75, -0.20)))
            P.spine = E(0.02 - 0.06 * g + 0.30 * go)
            P.chest = E(-0.03 - 0.06 * g + 0.14 * go, 0.14 - 0.45 * g + 0.20 * go)
            P.head = E(0.02 - 0.26 * go, -0.12)
            P.off = v(0, (0.10 * g - 0.20 * go) * leg, (-0.05 - 0.10 * g - 0.16 * go) * leg)
            P.foot["r"] = P.foot["r"] + v(0, -0.45 * leg * go, 0)
            P.foot["l"] = P.foot["l"] + v(0, 0.20 * leg * go, 0)
        elif name == "cast":       # el sello: extiende la izquierda abierta y la cierra como una llave
            k = arc(x, (0, 0), (0.75, 1), (1.15, 1), (1.45, 0))
            lock = arc(x, (0, 0), (0.92, 0), (1.02, 1), (1.3, 0))
            hl = keys(1, hl, (k, (0.06, 0.94, 0.04)))
            palm = keys(1, palm, (k, (0.0, 0.5, 0.9)), (lock, (-0.9, 0.4, 0.0)))
            P.chest = E(-0.03, 0.14 - 0.50 * k)
            P.head = E(0.02 + 0.08 * k, -0.12 + 0.2 * k)
        elif name in ("cast_big", "summon"):   # juicio: la espada al cielo, y la baja señalando
            k = arc(x, (0, 0), (0.75, 1), (0.90, 1), (1.45, 0))
            go = arc(x, (0, 0), (0.90, 0), (1.02, 1), (1.22, 1), (1.45, 0))
            hr = keys(1, rh, (k, (0.22, 0.20, 0.94)), (go, (0.10, 0.90, -0.20)))
            blade = keys(1, rb, (k, (0.0, 0.05, 1.0)), (go, (0.0, 0.90, -0.45)))
            hl = keys(1, hl, (k, (0.62, 0.20, 0.10)))
            P.spine = E(0.02 - 0.08 * k + 0.16 * go)
            P.chest = E(-0.03 - 0.14 * k + 0.20 * go, 0.14 * (1 - k))
            P.head = E(0.02 - 0.30 * k + 0.30 * go)
            P.off = v(0, -0.08 * leg * go, (-0.05 + 0.03 * k - 0.08 * go) * leg)
        elif name == "block":      # la parada: hoja en vertical cruzada delante de la cara
            k = min(1.0, t * 3.0)
            hr = keys(1, rh, (k, (-0.20, 0.52, -0.02)))
            blade = keys(1, rb, (k, (-0.45, 0.12, 0.88)))
            P.chest = E(-0.03, 0.14 + 0.28 * k)
            P.head = E(0.02 + 0.12 * k, -0.12 - 0.2 * k)
            P.off = v(0, 0.02 * k, (-0.05 - 0.06 * k) * leg)
        elif name == "taunt":      # saludo de duelo: el pomo a la boca y un corte al aire
            up = arc(t, (0, 0), (0.22, 1), (0.55, 1), (0.70, 0), (1, 0))
            cut = arc(t, (0, 0), (0.55, 0), (0.70, 1), (0.86, 1), (1, 0))
            hr = keys(1, rh, (up, (-0.16, 0.44, 0.06)), (cut, (0.62, 0.42, -0.55)))
            blade = keys(1, rb, (up, (0.0, 0.08, 1.0)), (cut, (0.60, 0.50, -0.62)))
            P.head = E(0.02 + 0.22 * up - 0.10 * cut, -0.12)
            P.chest = E(-0.03 + 0.08 * up - 0.06 * cut)
        elif name == "hit":
            k = arc(t, (0, 0), (0.3, 1), (1, 0))
            P.spine, P.chest = E(0.02 - 0.12 * k), E(-0.03 - 0.10 * k, 0.14 + 0.25 * k)
            P.head = E(0.02 - 0.22 * k, -0.12 + 0.3 * k)
            P.off = v(0, 0.09 * leg * k, -0.08 * leg)
            hr = keys(1, rh, (k, (0.52, 0.16, -0.62)))
            hl = keys(1, hl, (k, (0.55, -0.30, -0.45)))
        elif name == "stagger":    # clava una rodilla, apoya la punta y levanta la cara
            k = arc(t, (0, 0), (0.2, 1), (0.75, 0.9), (1, 0))
            P.spine = E(0.02 + 0.22 * k)
            P.chest = E(-0.03 + 0.16 * k, 0.14)
            P.head = E(0.02 + 0.30 * k, -0.12 + 0.2 * k * s(t * 9))
            P.off = v(0, 0.02 * k, (-0.05 - 0.30 * k) * leg)
            P.foot["l"] = P.foot["l"] + v(0, 0.40 * leg * k, 0)
            hr = keys(1, rh, (k, (0.24, 0.55, -0.60)))
            blade = keys(1, rb, (k, (0.0, 0.42, -0.90)))
        elif name == "dodge":      # paso atrás de esgrima, sin perder la línea
            k = arc(t, (0, 0), (0.45, 1), (1, 0))
            P.off = v(0, 0.18 * leg * k, (-0.05 - 0.10 * k) * leg)
            P.foot["l"] = P.foot["l"] + v(0, 0.55 * leg * k, 0.08 * leg * k)
            P.chest = E(-0.03 + 0.10 * k, 0.14)
            hr = keys(1, rh, (k, (0.20, 0.62, -0.45)))
        elif name == "death":      # se sostiene en la espada, cae de rodillas y se va de costado
            k = arc(x, (0, 0), (0.7, 1), (2.2, 1))
            f = arc(x, (0, 0), (0.9, 0), (1.6, 1), (1.72, 0.94), (1.85, 1), (2.2, 1))
            P.off = v(0, 0, (-0.05 - 0.50 * k) * leg)
            P.foot["l"], P.foot["r"] = v(0.03, 0.12 + 0.35 * leg * k, 0), v(-0.04, -0.20 + 0.30 * leg * k, 0)
            P.root = E(0, 0, 1.35 * f)
            P.spine = E(0.02 + 0.24 * k)
            P.chest = E(-0.03 + 0.16 * k, 0.14)
            P.head = E(0.02 + 0.40 * k, 0, 0.3 * f)
            hr = keys(1, rh, (k, (0.22, 0.55, -0.66)), (f, (0.55, 0.45, -0.20)))
            blade = keys(1, rb, (k, (0.0, 0.35, -0.94)), (f, (0.5, 0.86, 0.0)))
            hl = keys(1, hl, (f, (0.40, 0.30, -0.50)))
        elif name == "spawn":      # entra ya saludando: se levanta de una genuflexión
            g = arc(x, (0, 0), (0.6, 0), (1.5, 1), (1.9, 1))
            P.off = v(0, 0, (-0.05 - 0.45 * (1 - g)) * leg)
            P.foot["l"] = P.foot["l"] + v(0, 0.45 * leg * (1 - g), 0)
            P.spine = E(0.02 + 0.22 * (1 - g))
            P.head = E(0.02 + 0.45 * (1 - g), -0.12)
            hr = keys(1, rh, (1 - g, (0.18, 0.52, -0.52)))
            blade = keys(1, rb, (1 - g, (0.0, 0.20, -0.98)))
        A(P, "r", *hr)
        A(P, "l", *hl)
        up = blade[2]
        for _ in range(12):     # la punta de la espada raspa el piso, no lo atraviesa
            aim(rig, P, "r", (blade[0], blade[1], up))
            if name == "death" or tip(P) >= 0.02:
                break
            up += 0.14
        aim(rig, P, "l", palm)
        return P
    return pose


# id -> poses, escala del modelo, duración de los clips que no usan la de siempre, boca de conjuro y centro (metros, frente -Y)
JEFES = dict(
    coloso_prismatico=dict(pose=coloso, escala=0.86, dur=dict(walk=2.0, run=1.3, idle=4.0, death=2.4, spawn=2.4, taunt=2.2),
                           mouth=(0, -1.45, 3.1), centre=(0, 0, 2.6), emis=4.0),
    gran_inquisidor=dict(pose=inquisidor, escala=0.9, dur=dict(walk=1.35, run=0.8, death=2.2, spawn=1.9, taunt=2.0),
                         mouth=(0, -0.75, 1.65), centre=(0, 0, 1.45), emis=3.0),
)


def load(cid):
    """GLB (frente +Y) -> armadura y mallas en el espacio de construcción (frente -Y)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=f"{core.OUT}/{cid}.glb")
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    meshes = [o for o in bpy.data.objects if o.type == "MESH" and o.find_armature()]
    R = Matrix.Rotation(math.pi, 4, "Z")
    arm.data.transform(R)
    V, W, F = [], [], []
    for o in meshes:
        o.data.transform(R)
        off = len(V)
        names = [g.name for g in o.vertex_groups]
        for x in o.data.vertices:
            V.append(np.array(x.co))
            total = sum(g.weight for g in x.groups)
            W.append({names[g.group]: g.weight / total for g in x.groups})
        F += [[off + i for i in p.vertices] for p in o.data.polygons]
    return arm, np.array(V), W, F


def clips_of(cid):
    cfg = JEFES[cid]
    arm, V, W, F = load(cid)
    rig = core.Rig(arm)
    by_bone = {}
    for k, w in enumerate(W):
        for n, x in w.items():
            by_bone.setdefault(n, np.zeros(len(V)))[k] = x
    pick = np.arange(0, len(V), 3)
    sample = {n: a[pick] for n, a in by_bone.items() if a[pick].any()}

    def ground(D, pos):
        return float(core.skinned(rig, V[pick], sample, D, pos)[:, 2].min())
    A = Arms(rig)
    A.points = {k: V[[i for i, w in enumerate(W) if max(w, key=w.get) == f"hand.{k}"]][::4] for k in "lr"}
    clips = bp.clips(rig, cfg["pose"](A), ground=ground, dur=cfg["dur"])
    return rig, V, W, F, by_bone, clips


def _inside(tree, p):
    """Paridad de cruces en tres direcciones (dos de tres): no depende de hacia dónde miran las caras."""
    votes = 0
    for d in ((0.0137, 0.0071, 1.0), (0.011, -1.0, 0.017), (0.013, 1.0, -0.019)):
        d = Vector(d).normalized()
        o, n = Vector(p), 0
        while n < 40:
            hit = tree.ray_cast(o, d)[0]
            if hit is None:
                break
            o, n = hit + d * 1e-4, n + 1
        votes += n & 1
    return votes >= 2


def report(rig, V, W, F, by_bone, clips, escala):
    """Piso por clip y antebrazos/manos metidos en el torso (puntos dentro de la malla del tronco)."""
    lead = [max(w, key=w.get) for w in W]
    trunk = [f for f in F if all(lead[i] in ("hips", "spine", "chest", "head") for i in f)]
    arms = np.array([i for i in range(len(V)) if lead[i].split(".")[0] in ("lowerarm", "wrist", "hand", "handslot")])[::7]
    floor, inside = {}, {}
    for name, cl in clips.items():
        lows = []
        for k in range(0, cl["n"], 4):
            D, pos = core.pose_of(rig, cl, k)
            S = core.skinned(rig, V, by_bone, D, pos)
            lows.append(float(S[:, 2].min()))
            if name in ("death", "spawn"):
                continue
            tree = BVHTree.FromPolygons(S.tolist(), trunk)
            bad = sum(_inside(tree, p) for p in S[arms])
            inside[name] = max(inside.get(name, 0), bad / len(arms))
        floor[name] = min(lows) * escala
    print("  piso mínimo (m): " + " ".join(f"{n} {a:.2f}" for n, a in floor.items()))
    print("  antebrazo/mano dentro del tronco (% de puntos, peor cuadro): " +
          (" ".join(f"{n} {a * 100:.0f}%" for n, a in inside.items() if a > 0.02) or "nada"))


def run(cid):
    cfg = JEFES[cid]
    rig, V, W, F, by_bone, clips = clips_of(cid)
    k = cfg["escala"]
    lead = [max(w, key=w.get) for w in W]
    print(f"== {cid}: {sum(len(f) - 2 for f in F)} tris, alto {V[:, 2].max() * k:.2f} m, {len(clips)} clips")
    report(rig, V, W, F, by_bone, clips, k)
    gd = lambda p: [round(float(-p[0]), 4), round(float(p[2]), 4), round(float(p[1]), 4)]
    meta = dict(id=cid, propio=True, escala=k, apagados=[], variantes={}, attach={}, core=None, core_bone=None, light=None,
                tint=None, anims_of=None, veil=None, emis=cfg["emis"], maps=["albedo", "emis", "normal", "orm"],
                hands=["handslot.r", "handslot.l"], mouth=gd(cfg["mouth"]), centre=gd(cfg["centre"]),
                clips={n: dict(len=round(cl["len"], 4), loop=cl["loop"], tracks={
                    b: dict(q=np.round(tr["q"], 4).tolist(), p=None if tr.get("p") is None else np.round(tr["p"], 4).tolist())
                    for b, tr in cl["tracks"].items()}) for n, cl in clips.items()})
    os.makedirs(f"{core.TMP}/meta", exist_ok=True)
    json.dump(meta, open(f"{core.TMP}/meta/{cid}.json", "w"), separators=(",", ":"))


if __name__ == "__main__":
    for cid in sys.argv[1:]:
        run(cid)
