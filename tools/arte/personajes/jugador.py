"""El personaje jugador: cuerpo base + 3 familias de armadura (2 variantes por ranura), un solo esqueleto.

  flock /tmp/pesado.lock nice -n 5 /home/claude/tools/bl/bin/python tools/arte/personajes/jugador.py [--rapido] [--vista]
Sale assets/models/chars/jugador.glb (una malla por pieza) y jugador_<atlas>_{albedo,normal,orm,tinte}.png.
La escena .tscn la arma después jugador_build.gd.
"""
import json
import math
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import numpy as np
from mathutils import Matrix

import anim
import build
import geo
import mh
import pelo
import rig
import ropa
import tex
from geo import smooth, vnoise
from mh import BI, BONES
from ropa import st

ALTO = 1.78
FAMILIAS = ("tunica", "cuero", "placas")
SLOTS = ("cabeza", "torso", "manos", "piernas", "botas")
# triángulos máximos por pieza: vestido entero queda bajo 16 mil
TOPE = dict(cabeza=1700, torso=5200, manos=1800, piernas=2000, botas=2200)
TOPE_BASE = dict(base_cabeza=3000, base_pelo=2600, base_torso=1600, base_cadera=900, base_canillas=400,
                 base_antebrazos=400, base_manos=1100, base_pies=700)

# ---------- estilos: lo teñible se hornea en gris medio y la máscara dice qué es ----------
G = "8a8a8a"
TELA = st("cloth", G, tinte="tela", stitch=0.5)
TELA_B = st("cloth", G, tinte="tela", trim="808080", trim_w=0.022)            # con ribete
RUNA = st("cloth", G, tinte="tela", trim="787878", trim_w=0.034, motif="d8d8d8")  # ribete con runas
RIB = st("cloth", G, tinte="ribete", stitch=0.4)
GEMA = st("gem", "a0a0a0", tinte="ribete")
CUERO = st("leather", "54382a", tinte="metal", stitch=1.0)
CUERO_O = st("leather", "33231b", tinte="metal")
CUERO_B = st("leather", "5a3c2a", tinte="metal", trim="848484", trim_w=0.016)
SUELA = st("leather", "251c16", rough=0.85)
ACERO = st("metal", "7c828c", tinte="metal", rivets=0.06)
ACERO_L = st("metal", "8a9099", tinte="metal", rough=0.34)
ORO = st("metal", "8a6c3c", tinte="metal", rough=0.38)
NEGRO = st("leather", "08070a", rough=0.9)


# ---------- piezas de apoyo ----------
def guantes(c, style, desde=None, off=0.005, budget=1300):
    x0 = desde if desde is not None else c.wrist - 0.035
    c.shell("glove", style, lambda V: np.maximum(x0 - np.abs(V[:, 0]), c.sh_z - 0.4 - V[:, 2]), off=off, sub=0, relax=0,
            hem=0.004, budget=budget)


def antebrazo(c, name, style, a, b, off, flare=0.0, budget=220):
    """Tubo en los dos antebrazos entre las fracciones a y b (codo -> muñeca)."""
    for s, sx in (("l", 1), ("r", -1)):
        x0 = c.elbow + (c.wrist - c.elbow) * a
        x1 = c.elbow + (c.wrist - c.elbow) * b
        # el ensanche va hacia el codo (guantelete): se recorre de la muñeca al codo
        ropa.arm_tube(c, f"{name}_{s}", style, sx * x1, sx * x0, off, nx=8, flare=flare, budget=budget)


def anillo_brazo(c, name, style, t, off, width=0.022, thick=0.007):
    for s, sx in (("l", 1), ("r", -1)):
        ropa._ring_x(c, f"{name}_{s}", style, sx * (c.elbow + (c.wrist - c.elbow) * t), width, off, thick, budget=80)


def pierna(c, name, style, z, alto, off, thick, budget=110):
    for s, sx in (("l", 1), ("r", -1)):
        ropa.leg_ring(c, f"{name}_{s}", style, sx, z, alto, off, thick, budget=budget)


def rodilleras(c, style, r=(0.058, 0.035, 0.066)):
    V = c.body.V
    for s, sx in (("l", 1), ("r", -1)):
        sel = V[(np.abs(V[:, 2] - c.knee_z) < 0.02) & (V[:, 0] * sx > 0.01) & (np.abs(V[:, 0]) < 0.25)]
        p = (float(sel[:, 0].mean()), float(sel[:, 1].min()) - 0.014, c.knee_z + 0.012)
        c.ellipsoid(f"knee_{s}", style, p, r, {f"lowerleg.{s}": 0.6, f"upperleg.{s}": 0.4}, pow_=0.8, nu=16, nv=10,
                    budget=130)


def mangas(c, style, off=0.011, baggy=0.012, neck=0.025, bottom=None):
    ropa.shirt(c, style, sleeve=0.97, neck=neck, off=off, baggy=baggy, bottom=bottom or c.waist_z - 0.07, cuff=False,
               budget=1500)


def falda(c, style, bottom, off=0.026, flare=0.1, folds=0.018, theta=None, name="skirt", budget=1100):
    return c.loft(name, style, c.waist_z + 0.01, bottom, off=off, flare=flare, folds=folds, nz=22, nu=64, theta=theta,
                  budget=budget)


def peto(c, style, off=0.026, z0=None, z1=None, ancho=None, name="plate", budget=900, sub=1):
    z0 = z0 if z0 is not None else c.waist_z - 0.02
    z1 = z1 if z1 is not None else c.neck_z - 0.04
    ancho = ancho or c.shoulder - 0.005

    def field(V):
        x = np.abs(V[:, 0])
        cuello = np.where(x < 0.085, V[:, 2] - (c.neck_z - 0.05), -1)
        return np.maximum.reduce([z0 - V[:, 2], V[:, 2] - z1, x - ancho, cuello])
    return c.shell(name, style, field, off=off, relax=5, sub=sub, budget=budget, hem=0.012)


def faldon(c, name, style, z0, z1, half=0.5, off=0.06, back=False, flare=0.05):
    mid = math.pi if back else 0.0
    c.loft(name, style, z0, z1, off=off, theta=(mid - half, mid + half), nz=18, nu=14, flare=flare, folds=0.006,
           thick=0.008, budget=320)


# ---------- familia túnica ----------
def tunica_cabeza(c, v):
    hondo = 0.045 + 0.02 * v
    ropa.hood(c, dict(RUNA if v else TELA_B, lining="5a5a5a", trim=G), up=True, deep=hondo, off=0.028, budget=600)
    if v:
        z = c.eyes[2] + 0.056
        c.band("circlet", RIB, z, 0.017, 0.012, 0.007, w="head", xmax=0.2, budget=200)
        c.ellipsoid("gem", GEMA, c.front(0, z, 0.018), (0.016, 0.01, 0.022), "head", pow_=1.6, nu=12, nv=8)


def tunica_torso(c, v):
    mangas(c, RUNA if v else TELA_B, baggy=0.022)
    if not v:
        falda(c, TELA_B, c.knee_z - 0.08)
        ropa.belt(c, RIB, height=0.07, off=0.036)
        c.tube("sash_end", RIB, [ropa.hip_point(c, 0.45, c.waist_z - 0.05, 0.05), ropa.hip_point(c, 0.5, c.hip_z - 0.1, 0.09),
               ropa.hip_point(c, 0.52, c.knee_z + 0.12, 0.11)], [0.028, 0.03, 0.022], n=8, squash=0.25, up=(0, -1, 0))
        return
    falda(c, RUNA, c.ankle_z + 0.16, flare=0.15, folds=0.024, budget=1300)
    for s, sx in (("l", 1), ("r", -1)):  # mangas acampanadas
        ropa.arm_tube(c, f"bell_{s}", RUNA, sx * (c.elbow - 0.02), sx * (c.wrist - 0.05), 0.022, flare=0.07, budget=260)
    for sx in (-1, 1):
        c.loft("stole", st("cloth", G, tinte="ribete", stitch=1.0), c.sh_z - 0.02, c.knee_z - 0.06, off=0.058,
               theta=(sx * 0.4 - 0.12, sx * 0.4 + 0.12), nz=24, nu=6, thick=0.008, budget=200)
    c.loft("mantle", RUNA, c.sh_z + 0.085, c.chest_z + 0.02, off=0.062, nz=12, nu=56, flare=0.05, folds=0.01,
           nfold=9, w=c.weights, grow=True, thick=0.008, budget=600, jag=0.06)
    ropa.belt(c, RIB, height=0.11, off=0.062)
    c.ellipsoid("brooch", ORO, c.front(0, c.sh_z - 0.04, 0.085), (0.036, 0.012, 0.036), "chest", nu=16, nv=8)
    c.ellipsoid("brooch_gem", GEMA, c.front(0, c.sh_z - 0.04, 0.097), (0.019, 0.012, 0.022), "chest", pow_=1.5, nu=12, nv=8)


def tunica_manos(c, v):
    guantes(c, TELA if v else st("cloth", "8a7e6a", tinte="metal", weave=1.8))
    if v:
        antebrazo(c, "cuff", RUNA, 0.35, 0.98, 0.022, flare=0.035)
        for s, sx in (("l", 1), ("r", -1)):
            p = c.J[f"hand.{s}"] + (sx * 0.045, 0.0, 0.028)
            c.ellipsoid(f"gem_{s}", GEMA, p, (0.018, 0.016, 0.01), f"hand.{s}", pow_=1.4, nu=10, nv=6)
    else:
        antebrazo(c, "wrap", st("cloth", "8a7e6a", tinte="metal", weave=1.8), 0.4, 0.98, 0.018)
        for k, t in enumerate((0.45, 0.66, 0.9)):
            anillo_brazo(c, f"wrapring{k}", TELA, t, 0.021, width=0.018)


def tunica_piernas(c, v):
    ropa.pants(c, TELA, off=0.009, baggy=0.012, budget=1500)
    pierna(c, "ankleband", RIB, c.ankle_z + 0.12, 0.04, 0.02, 0.008)
    if v:
        pierna(c, "thigh", RIB, c.hip_z - 0.22, 0.05, 0.022, 0.01)
        pierna(c, "kneeband", RIB, c.knee_z - 0.06, 0.035, 0.022, 0.01)


def tunica_botas(c, v):
    cuero = st("leather", "4a3a30", tinte="metal")
    if v:
        ropa.boots(c, cuero, top=c.knee_z - 0.08, sole=SUELA, trim=RIB, pointed=0.035, budget=500)
        pierna(c, "bootband", RIB, c.ankle_z + 0.11, 0.022, 0.03, 0.008)
    else:
        ropa.boots(c, cuero, top=c.ankle_z + 0.17, sole=SUELA, trim=TELA, budget=400, bulk=0.96)


# ---------- familia cuero ----------
def cuero_cabeza(c, v):
    if not v:
        cy = c.skull[0][1]
        rx, ry = c.skull[1][:2]
        z = c.eyes[2] + 0.028
        c.ellipsoid("cap", CUERO, (0, cy, z), (rx + 0.022, ry + 0.026, c.top - z + 0.03), "head", vmin=0.0, nu=28, nv=12,
                    budget=500)
        c.band("capband", RIB, z + 0.012, 0.028, 0.019, 0.01, w="head", xmax=0.2, budget=250)
        for s in (-1, 1):  # orejeras
            c.box(f"flap{s}", CUERO, (s * (rx + 0.016), cy + 0.012, z - 0.045), (0.009, 0.038, 0.055), "head", pow_=0.6,
                  budget=100)
        return
    ropa.hood(c, dict(TELA_B, lining="4a4a4a", trim=G), up=True, deep=0.055, off=0.034, budget=650)
    c.band("mask", TELA, c.mouth[2] - 0.006, 0.075, 0.01, 0.008, tilt=0.012, w="head", xmax=0.2, budget=300)


def cuero_torso(c, v):
    mangas(c, TELA, baggy=0.008)
    if not v:
        c.loft("vest", CUERO_B, c.sh_z - 0.05, c.waist_z - 0.07, off=0.024, theta=(0.2, 2 * math.pi - 0.2), nz=18, nu=60,
               w=c.weights, grow=False, xmax=c.shoulder - 0.02, budget=800)
        ropa.belt(c, CUERO_O, height=0.065, off=0.042, buckle=ORO)
        ropa.strap(c, CUERO_O, [(0.14, -0.2, c.sh_z + 0.06), (0.0, -0.3, c.chest_z - 0.02), (-0.15, -0.22, c.waist_z)],
                   width=0.02, off=0.042, name="bandolier")
        return
    peto(c, CUERO_B, off=0.022, z0=c.waist_z - 0.06, budget=1300)
    falda(c, CUERO_B, c.knee_z + 0.16, off=0.034, flare=0.07, folds=0.008, theta=(0.35, 2 * math.pi - 0.35), name="tails",
          budget=700)
    falda(c, TELA_B, c.knee_z + 0.05, off=0.022, flare=0.05, folds=0.012, name="under", budget=600)
    for s in "lr":
        ropa.pauldron(c, CUERO, s, size=0.92, layers=2, trim=RIB)
    ropa.belt(c, CUERO_O, height=0.09, off=0.05, buckle=ORO)
    ropa.pouch(c, CUERO, 1.2, off=0.075, size=(0.052, 0.03, 0.062))
    ropa.pouch(c, CUERO, -2.0, off=0.075, size=(0.06, 0.035, 0.06), name="pouch2")
    c.band("collar", CUERO_B, c.neck_z - 0.04, 0.05, 0.022, 0.014, tilt=-0.02, w={"chest": 1.0}, xmax=0.1, budget=220)
    c.ellipsoid("clasp", GEMA, c.front(0, c.sh_z - 0.04, 0.05), (0.022, 0.012, 0.028), "chest", pow_=1.6, nu=12, nv=8)


def cuero_manos(c, v):
    guantes(c, CUERO)
    antebrazo(c, "bracer", CUERO_B if v else CUERO, 0.08 if v else 0.4, 0.98, 0.022, flare=0.012 if v else 0)
    anillo_brazo(c, "strapa", RIB if v else CUERO_O, 0.82, 0.025)
    if v:
        anillo_brazo(c, "strapb", RIB, 0.42, 0.028)
        for s, sx in (("l", 1), ("r", -1)):
            p = c.J[f"hand.{s}"] + (sx * 0.05, 0.0, 0.025)
            c.box(f"knuckle_{s}", ACERO, p, (0.03, 0.038, 0.009), f"hand.{s}", pow_=0.5, budget=80)


def cuero_piernas(c, v):
    ropa.pants(c, TELA if v else st("leather", "4a3628", tinte="metal", stitch=1.0), off=0.009, budget=1300)
    pierna(c, "thigh", CUERO, c.hip_z - 0.2, 0.035, 0.022, 0.01)
    if v:
        pierna(c, "cuisse", CUERO_B, c.knee_z + 0.17, 0.17, 0.02, 0.006, budget=150)
        rodilleras(c, CUERO)
        pierna(c, "kneeband", RIB, c.knee_z + 0.07, 0.025, 0.034, 0.008)


def cuero_botas(c, v):
    ropa.boots(c, CUERO, top=c.knee_z - (0.03 if v else 0.14), sole=SUELA, trim=CUERO_B, budget=500)
    pierna(c, "strapa", RIB if v else CUERO_O, c.ankle_z + 0.11, 0.022, 0.026, 0.01)
    if v:
        pierna(c, "strapb", RIB, c.knee_z - 0.16, 0.028, 0.032, 0.01)
        rodilleras(c, CUERO_B, r=(0.05, 0.022, 0.05))


# ---------- familia placas ----------
def placas_cabeza(c, v):
    cy = c.skull[0][1]
    rx, ry = c.skull[1][:2]
    z = c.eyes[2]
    front = cy - ry - 0.034
    if not v:  # yelmo abierto con nasal
        zz = z + 0.022
        c.ellipsoid("helm", ACERO, (0, cy, zz), (rx + 0.026, ry + 0.03, c.top - zz + 0.035), "head", vmin=0.0, nu=32, nv=12,
                    budget=600)
        c.band("rim", ORO, zz + 0.01, 0.03, 0.024, 0.012, w="head", xmax=0.2, budget=300)
        c.box("nasal", ORO, (0, front + 0.004, z - 0.012), (0.011, 0.008, 0.042), "head", budget=80)
        c.tube("aventail", ACERO, [(rx + 0.02, cy, zz), (rx + 0.024, cy + 0.02, z - 0.06)], [0.012, 0.03], n=8, w="head",
               squash=0.4, up=(1, 0, 0))
        c.tube("aventail2", ACERO, [(-rx - 0.02, cy, zz), (-rx - 0.024, cy + 0.02, z - 0.06)], [0.012, 0.03], n=8, w="head",
               squash=0.4, up=(1, 0, 0))
        return
    c.ellipsoid("helm", ACERO, (0, cy, z - 0.005), (rx + 0.03, ry + 0.034, c.top - z + 0.055), "head", vmin=-0.8, nu=32,
                nv=20, pow_=0.85, budget=900)
    c.box("slit", NEGRO, (0, front + 0.002, z + 0.004), (0.072, 0.012, 0.009), "head", budget=60)
    c.box("nasal", ORO, (0, front - 0.005, z - 0.035), (0.01, 0.012, 0.078), "head", budget=80)
    c.box("brow", RIB, (0, front - 0.001, z + 0.024), (0.078, 0.01, 0.009), "head", budget=80)
    c.tube("crest", RIB, [(0, front + 0.04, c.top + 0.035), (0, cy - ry * 0.6, c.top + 0.095), (0, cy, c.top + 0.115),
                          (0, cy + ry * 0.7, c.top + 0.085), (0, cy + ry + 0.07, c.top + 0.0), (0, cy + ry + 0.1, c.top - 0.09),
                          (0, cy + ry + 0.1, c.top - 0.18)], [0.012, 0.036, 0.047, 0.048, 0.042, 0.028, 0.004], n=10, squash=0.35,
           up=(1, 0, 0), w="head")


def placas_torso(c, v):
    mangas(c, st("cloth", G, tinte="tela", stitch=1.0), off=0.013, baggy=0.004, neck=0.035)
    peto(c, ACERO, off=0.028, budget=1200)
    ropa.belt(c, CUERO_O, height=0.075, off=0.06, buckle=ORO)
    for s in "lr":
        ropa.pauldron(c, ACERO, s, size=1.12 if v else 0.9, layers=3 if v else 1, trim=ORO if v else None)
    if not v:
        falda(c, TELA_B, c.knee_z + 0.14, off=0.03, flare=0.06, budget=700)
        return
    falda(c, st("metal", "565a62", tinte="metal", rough=0.55), c.knee_z + 0.08, off=0.028, flare=0.05, folds=0.008,
          name="mail", budget=700)
    for back in (False, True):
        faldon(c, "tabard", RUNA, c.waist_z - 0.01, c.knee_z - 0.06, half=0.42, off=0.062, back=back, flare=0.06)
    faldon(c, "bib", RUNA, c.sh_z - 0.03, c.waist_z - 0.02, half=0.34, off=0.042, flare=0.0)
    c.band("gorget", ORO, c.neck_z - 0.035, 0.055, 0.026, 0.016, tilt=-0.018, w={"chest": 1.0}, xmax=0.1, budget=240)
    antebrazo(c, "rerebrace", ACERO, -0.75, -0.2, 0.026, budget=160)
    c.ellipsoid("boss", GEMA, c.front(0, c.chest_z + 0.04, 0.062), (0.028, 0.014, 0.034), "chest", pow_=1.6, nu=12, nv=8)


def placas_manos(c, v):
    guantes(c, ACERO_L, off=0.007)
    antebrazo(c, "vambrace", ACERO, 0.12 if v else 0.45, 0.97, 0.024, flare=0.022 if v else 0.01)
    anillo_brazo(c, "cuffring", ORO, 0.95, 0.028)
    if v:
        anillo_brazo(c, "cuffring2", RIB, 0.2, 0.046, width=0.03)
        for s, sx in (("l", 1), ("r", -1)):
            p = c.J[f"hand.{s}"] + (sx * 0.052, 0.0, 0.027)
            c.box(f"knuckle_{s}", ACERO, p, (0.028, 0.04, 0.011), f"hand.{s}", pow_=0.5, budget=80)
            c.ellipsoid(f"gem_{s}", GEMA, p + (-sx * 0.02, 0, 0.012), (0.014, 0.014, 0.008), f"hand.{s}", nu=10, nv=6)


def placas_piernas(c, v):
    ropa.pants(c, st("cloth", G, tinte="tela", stitch=1.0), off=0.009, budget=1000 if not v else 500)
    rodilleras(c, ACERO_L, r=(0.062, 0.042, 0.07))
    if not v:
        pierna(c, "greave", ACERO, c.knee_z - 0.19, 0.2, 0.018, 0.006, budget=160)
        return
    pierna(c, "cuisse", ACERO, c.knee_z + 0.19, 0.22, 0.02, 0.008, budget=200)
    pierna(c, "greave", ACERO, c.knee_z - 0.2, 0.25, 0.02, 0.008, budget=200)
    pierna(c, "trimhi", ORO, c.knee_z + 0.31, 0.025, 0.03, 0.007)
    pierna(c, "trimlo", RIB, c.knee_z - 0.09, 0.028, 0.03, 0.007)
    for ang in (-1.25, 1.25):
        p = ropa.hip_point(c, ang, c.hip_z - 0.03, 0.045)
        c.box("tasset", ACERO, p, (0.07, 0.014, 0.1), "hips" , rot=ropa.rotz(ang), pow_=0.45, budget=120)


def placas_botas(c, v):
    ropa.boots(c, ACERO, top=c.knee_z - (0.07 if v else 0.17), sole=SUELA, trim=ORO, budget=500, bulk=1.06)
    pierna(c, "plate_a", ACERO_L, c.ankle_z + 0.08, 0.035, 0.028, 0.012)
    if v:
        pierna(c, "plate_b", ACERO_L, c.ankle_z + 0.17, 0.05, 0.028, 0.012)
        pierna(c, "plate_c", RIB, c.knee_z - 0.13, 0.03, 0.036, 0.01)


PIEZAS = {f"{f}_{s}_{v}": (globals()[f"{f}_{s}"], v) for f in FAMILIAS for s in SLOTS for v in (0, 1)}


# ---------- cuerpo base ----------
def base_parts(c):
    piel = st("skin", "b4836a", brow="2c1c12", brow_w=0.0048, stubble="4e3426", stubble_amt=0.8, lips="8c564c")
    pelo_st = st("hair", "3a271a", grey="6a5240", grey_amt=0.25)
    lino = st("cloth", "9a8e76", trim="7c705c", trim_w=0.016, mud=0.25, weave=1.6)
    pant = st("cloth", "6e6455", trim="544c40", trim_w=0.016, weave=1.6)
    piel_c = dict(piel)
    grupo = {}

    def g(name, fn):
        n = len(c.parts)
        fn()
        grupo[name] = c.parts[n:]

    def recorte(name, field, budget, imp=0.9):
        b = c.body
        m = geo.Mesh(name, b.V.copy(), b.F.copy(), b.UV.copy(), b.W.copy(), {k: v.copy() for k, v in b.A.items()},
                     piel_c, imp=imp, budget=budget, sharp=80)
        m.clip(field(m.V))
        c.add(m)

    def cabeza():
        hz = c.neck_z - 0.07
        recorte("head", lambda V: np.maximum(hz - V[:, 2], np.abs(V[:, 0]) - 0.2), 2400, imp=2.6)
        ropa.eyes(c, "4a3a28")
        ropa.brows(c, pelo_st, thick=0.0032)

    def cabellera():
        pelo.cap(c, pelo_st, off=0.012, front=0.072, temple=0.035, budget=1800)
        pelo.short(c, pelo_st, n=26, length=0.055, radius=0.02, sweep=(0.15, 0.8, -0.1))

    g("base_cabeza", cabeza)
    g("base_pelo", cabellera)
    g("base_torso", lambda: ropa.shirt(c, lino, sleeve=0.5, neck=0.0, off=0.007, bottom=c.waist_z - 0.07, cuff=False,
                                        budget=1600))
    g("base_cadera", lambda: ropa.pants(c, pant, bottom=c.knee_z - 0.02, off=0.006, baggy=0.004, budget=900))
    g("base_canillas", lambda: recorte("shin", lambda V: np.maximum.reduce(
        [V[:, 2] - (c.knee_z + 0.01), c.ankle_z - V[:, 2], np.abs(V[:, 0]) - 0.3]), 400))
    g("base_antebrazos", lambda: recorte("forearm", lambda V: np.maximum.reduce(
        [c.shoulder + (c.wrist - c.shoulder) * 0.5 - 0.04 - np.abs(V[:, 0]), np.abs(V[:, 0]) - c.wrist,
         c.sh_z - 0.3 - V[:, 2]]), 400))
    g("base_manos", lambda: recorte("hands", lambda V: np.maximum(c.wrist - 0.015 - np.abs(V[:, 0]), c.sh_z - 0.4 - V[:, 2]),
                                    1100, imp=1.2))
    g("base_pies", lambda: recorte("feet", lambda V: np.maximum(V[:, 2] - (c.ankle_z + 0.015), np.abs(V[:, 0]) - 0.4), 700))
    for ms in grupo.values():
        for m in ms:
            if m.style.get("kind") == "skin":
                m.style["face"] = dict(mouth=c.mouth.tolist(), eyes={s: c.eye[s][0].tolist() for s in "lr"},
                                       chin=float(c.chin), age=0.2)
    return grupo


# ---------- montaje ----------
def brazos_aparte(c, partes):
    """Separa mangas y hombreras del tronco: en primera persona los brazos son otros."""
    tronco, brazos = [], []
    for m in partes:
        if m.name.startswith("pauld"):
            brazos.append(m)
            continue
        campo = ropa.arm_mask(c, m.V)
        if (campo <= 0).all():
            tronco.append(m)
        elif (campo > 0).all():
            brazos.append(m)
        else:
            if "edge" not in m.A:
                m.edge_distance()
            otro = geo.Mesh(m.name, m.V.copy(), m.F.copy(), m.UV.copy(), m.W.copy(), {k: v.copy() for k, v in m.A.items()},
                            m.style, m.imp, m.budget, m.sharp)
            resto = lambda n: int(n.budget * len(n.F) / total) if n.budget else n.budget
            tronco.append(m.clip(campo))
            brazos.append(otro.clip(-ropa.arm_mask(c, otro.V)))
            total = max(len(m.F) + len(otro.F), 1)
            m.budget, otro.budget = resto(m), resto(otro)
    return tronco, brazos


def decimar(partes, tope):
    fijo = sum(len(m.F) for m in partes if not m.budget)
    quiere = sum(min(len(m.F), m.budget) for m in partes if m.budget)
    k = min(1.0, (tope - fijo) / max(quiere, 1))
    for m in partes:
        if m.budget:
            m.budget = max(int(min(len(m.F), m.budget) * k), 40)
    return [build.decimate(m) for m in partes]


def montado(clips):
    """A horcajadas: muslos abiertos y adelante, manos tomando las riendas, respiración y trote apenas."""
    ours, _, hips, _ = anim.reference()
    idle = np.array(clips["Idle"]["basis"], float)
    fr = anim.resample(idle, 1.6, clips["Idle"]["len"])
    Rr, _ = ours.fk(np.tile((0, 0, 0, 1.0, 0, 0, 0), (len(anim.kk.NAMES), 1)), 1.0)
    for i, f in enumerate(fr):
        t = i / (len(fr) - 1)
        s = math.sin(2 * math.pi * t * 2)
        for lado, sx in (("l", 1), ("r", -1)):
            for hueso, adelante, afuera in ((f"upperleg.{lado}", -1.15, 0.5), (f"lowerleg.{lado}", 0.12 + 0.03 * s, 0.14),
                                            (f"foot.{lado}", -0.06, 0.08)):
                R, _ = ours.fk(f, hips)
                k = anim.IX[hueso]
                nueva = rig.axis_rot(np.array((0, 1.0, 0)), -sx * afuera) @ rig.axis_rot(np.array((1.0, 0, 0)), adelante) @ Rr[k]
                f[k, 3:] = anim.m2q(ours.parent_frame(R, hueso).T @ nueva)
            f[anim.IX[f"toes.{lado}"], 3:] = (1, 0, 0, 0)
        anim.world_rot(ours, f, "spine", anim.X, 0.07 + 0.015 * s, hips)
        anim.world_rot(ours, f, "head", anim.X, -0.06 - 0.01 * s, hips)
        for lado, sx in (("l", 1), ("r", -1)):
            anim.world_rot(ours, f, f"upperarm.{lado}", anim.X, -0.42 - 0.025 * s, hips)
            anim.world_rot(ours, f, f"lowerarm.{lado}", anim.X, -0.95 + 0.05 * s, hips)
            anim.world_rot(ours, f, f"lowerarm.{lado}", anim.Z, -sx * 0.35, hips)
    clips["montado"] = dict(basis=fr, len=1.6, loop=True)


def objeto(nombre, lows, uvs, arm, mat):
    off, Fs = 0, []
    for m in lows:
        Fs.append(m.F + off)
        off += len(m.V)
    V = np.vstack([m.V for m in lows])
    W = np.vstack([m.W for m in lows])
    me = build.mesh_data(nombre, V, np.vstack(Fs), np.concatenate(uvs))
    me.shade_smooth()
    me.set_sharp_from_angle(angle=math.radians(62))
    me.materials.append(mat)
    ob = bpy.data.objects.new(nombre, me)
    bpy.context.scene.collection.objects.link(ob)
    groups = {n: ob.vertex_groups.new(name=n) for n in arm.data.bones.keys()}
    idx = np.argsort(-W, axis=1)[:, :4]
    val = np.take_along_axis(W, idx, 1)
    val /= val.sum(1, keepdims=True)
    for i in range(len(V)):
        for j, w in zip(idx[i], val[i]):
            if w > 0.004:
                groups[BONES[j]].add([i], float(w), "REPLACE")
    ob.parent = arm
    ob.modifiers.new("arm", "ARMATURE").object = arm
    return ob


def main():
    t0 = time.time()
    rapido = "--rapido" in sys.argv
    bpy.ops.wm.read_factory_settings(use_empty=True)
    ex = "expression/units/caucasian/"
    V = mh.morph(female=False, muscle=0.45, weight=0.0, height=0.0, ideal=0.8,
                 detail={"eyes/eye-scale-incr": 0.15, ex + "eye-left-closure": 0.22, ex + "eye-right-closure": 0.22,
                         ex + "mouth-compression": 0.25, "head/head-square": 0.4, "chin/chin-width-incr": 0.3})
    V, J, Wm, Wmh = rig.build(V, ALTO, head_scale=1.02, hand_scale=1.04, puno="lr")

    def ctx():
        c = geo.Ctx(V, J, Wm, Wmh, detail_seed=3)
        c.extra_bones = {}
        c.clips = build.clips()
        return c

    arm = rig.armature(J)
    atlas, vestido = {}, []
    for fam in ("base",) + FAMILIAS:
        c = ctx()
        grupos = {}
        if fam == "base":
            grupos = base_parts(c)
            tex.vertex_ao(c.parts)
        else:
            for s in SLOTS:
                for v in (0, 1):
                    n = len(c.parts)
                    PIEZAS[f"{fam}_{s}_{v}"][0](c, v)
                    grupos[f"{fam}_{s}_{v}"] = c.parts[n:]
                    tex.vertex_ao(grupos[f"{fam}_{s}_{v}"])
        for ms in grupos.values():
            for m in ms:
                if "edge" not in m.A:
                    m.edge_distance()
        finales, lows, altas = {}, [], []
        for nombre, ms in grupos.items():
            slot = nombre.split("_")[1]
            tope = TOPE_BASE[nombre] if fam == "base" else TOPE[slot]
            low = decimar(ms, tope) if slot != "torso" else None
            if low is not None:
                sub = [(nombre, ms, low)]
            else:  # se parte la malla densa antes de decimar: así cada baja tiene su densa para hornear
                tronco, brazos = brazos_aparte(c, ms)
                todos = decimar(tronco + brazos, tope)
                sub = [(nombre, tronco, todos[:len(tronco)]), (nombre + "_brazos", brazos, todos[len(tronco):])]
            for n2, densas, bajas in sub:
                finales[n2] = bajas
                lows += bajas
                altas += densas
        uvs, luvs, rots = build.pack(lows)
        mat = bpy.data.materials.new(f"jug_{fam}")
        datos, i = [], 0
        for nombre, lista in finales.items():
            n = len(lista)
            ob = objeto(nombre, lista, uvs[i:i + n], arm, mat)
            low = build.loop_data(ob, uvs[i:i + n], luvs[i:i + n], rots[i:i + n])
            low["part"] = low["part"] + i
            datos.append(low)
            vestido.append((nombre, len(ob.data.polygons)))
            i += n
        low = {k: np.concatenate([d[k] for d in datos]) for k in datos[0]}
        tam = 1024 if fam == "base" else 2048
        if rapido:
            tam //= 4
        maps = tex.bake(low, altas, tam, ALTO, dict(albedo=tam, normal=tam // (1 if fam == "base" else 2),
                                                    orm=tam // (2 if fam == "base" else 4), emis=64,
                                                    tinte=tam // (2)))
        for k, img in maps.items():
            p = f"{build.OUT}/jugador_{fam}_{k}.png"
            tex.save(p, img)
            build.write_import(p, k == "normal")
        print(fam, "horneado", f"{time.time() - t0:.0f}s", flush=True)

    # animaciones
    clips = dict(build.clips())
    montado(clips)
    pico = ctx()
    for s in SLOTS:
        PIEZAS[f"placas_{s}_1"][0](pico, 1)
    apertura = anim.arm_opening(J, clips, np.vstack([m.V for m in pico.parts]), np.vstack([m.W for m in pico.parts]), BONES)
    pistas = anim.char_clips(J, clips, dict(run="Running_A", jump="Jump_Idle", sit="Sit_Chair_Idle", montado="montado"),
                             False, min(apertura, math.radians(7)))
    pistas = {k: pistas[k] for k in ("idle", "walk", "run", "sit", "montado", "jump")}

    R = Matrix.Rotation(math.pi, 4, "Z")  # frente -Y -> +Y (Godot -Z)
    for o in bpy.data.objects:
        if o.type in ("MESH", "ARMATURE"):
            o.data.transform(R)
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.export_scene.gltf(filepath=f"{build.OUT}/jugador.glb", use_selection=True, export_format="GLB",
                              export_tangents=True, export_animations=False, export_materials="EXPORT",
                              export_image_format="NONE", export_def_bones=False, export_skins=True)
    g = lambda x, y, z: [round(float(-x), 4), round(float(z), 4), round(float(y), 4)]
    mx, my, mz = c.mouth
    meta = dict(id="jugador", hands=["handslot.r", "handslot.l"], mouth=g(mx, my - 0.03, mz),
                centre=g(0, 0, float(J["chest"][2]) + 0.1), clips=pistas, hips=float(J["hips"][2]), tris=dict(vestido))
    os.makedirs(build.META, exist_ok=True)
    json.dump(meta, open(f"{build.META}/jugador.json", "w"))
    print(dict(vestido))
    print(f"cadera {meta['hips']:.3f}  total {time.time() - t0:.0f}s")


if __name__ == "__main__":
    main()
