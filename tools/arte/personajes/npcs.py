"""NPC: silueta, ropa y paleta apagada con un color de acento por personaje."""
import math

import numpy as np

import geo
import pelo
import ropa
from ropa import st

IRON = st("metal", "3d4046")
BRONZE = st("metal", "7a5c34", rough=0.38)


def herrero_bram(c):
    skin = st("skin", "b37f62", brow="2a1a10", brow_w=0.0062, stubble="4a2a1c", lips="8a4f45", dirt=0.22)
    hairc = st("hair", "4a2c1b", grey="8a7a6c", grey_amt=0.35)
    shirt = st("cloth", "54463a", trim="3a2e26", trim_w=0.018)
    apron = st("leather", "5e3d26", stitch=1.0, rough=0.7)
    dark = st("leather", "33231a")
    pant = st("cloth", "3a3936", mud=0.6)
    ropa.body_skin(c, skin, lambda V: np.maximum(c.elbow - 0.06 - np.abs(V[:, 0]), c.sh_z - 0.3 - V[:, 2]))
    ropa.eyes(c, "5a3a22")
    ropa.shirt(c, shirt, sleeve=0.60, vneck=0.09, off=0.01)
    ropa.pants(c, pant, off=0.008)
    ropa.boots(c, st("leather", "3a291c", mud=0.7), top=c.knee_z - 0.15)
    ropa.bracers(c, dark, trim=IRON, a=0.42, b=0.98)
    ropa.apron(c, apron, strap_style=dark, width=1.0, bib=0.5, bottom=c.knee_z - 0.06, off=0.035)
    ropa.belt(c, dark, z=c.waist_z - 0.035, height=0.085, off=0.045, buckle=IRON)
    ropa.pouch(c, apron, 1.15, off=0.065, size=(0.075, 0.04, 0.085))
    # martillo colgado a la derecha
    p = ropa.hip_point(c, -1.45, c.waist_z - 0.06, 0.09)
    c.tube("hammer_haft", st("wood", "6a5440"), [p + (0, 0, 0.03), p + (-0.02, 0, -0.33)], 0.019, n=10, w="hips", budget=80)
    c.box("hammer_head", IRON, p + (0, 0, 0.055), (0.045, 0.09, 0.042), "hips", pow_=0.28, budget=160)
    c.band("hammer_loop", dark, p[2] - 0.02, 0.05, 0.05, 0.01, theta=(-1.75, -1.15), w="hips", budget=40)
    # pañuelo color brasa al cuello
    c.band("kerchief", st("cloth", "8c4a26", trim="6e3a20"), c.neck_z - 0.045, 0.045, 0.008, 0.012, tilt=-0.025,
           w={"chest": 1.0}, xmax=0.095, budget=220)
    c.tube("kerchief_tail", st("cloth", "8c4a26"), [c.front(0.0, c.neck_z - 0.07, 0.025), c.front(0.012, c.neck_z - 0.12, 0.03),
           c.front(0.022, c.neck_z - 0.17, 0.035)], [0.035, 0.022, 0.003], n=8, squash=0.25, up=(0, -1, 0), w={"chest": 1.0})
    ropa.brows(c, hairc, thick=0.0042, angle=-0.004)
    pelo.cap(c, hairc, off=0.007, front=0.09, temple=0.04)
    pelo.short(c, hairc, n=24, length=0.085, radius=0.026, sweep=(0.0, 0.85, -0.1))
    pelo.beard(c, hairc, length=0.17, radius=0.025, n=24, cheek=0.004, off=0.011, braid_tip=BRONZE, budget=700)


CHARS = {
    "herrero_bram": dict(
        fn=herrero_bram, height=1.90, seed=4, wrinkles=0.35,
        morph=dict(female=False, old=0.35, muscle=1.0, weight=0.5, height=0.0, ideal=0.5,
                   detail={"nose/nose-scale-horiz-incr": 0.6, "nose/nose-volume-incr": 0.5, "nose/nose-hump-incr": 0.5,
                           "forehead/forehead-trans-forward": 0.35, "eyebrows/eyebrows-trans-down": 0.5,
                           "chin/chin-width-incr": 0.8, "head/head-square": 0.7, "neck/neck-scale-horiz-incr": 0.8,
                           "neck/neck-scale-depth-incr": 0.6, "torso/torso-scale-horiz-incr": 0.5,
                           "measure/measure-shoulder-dist-incr": 0.6, "measure/measure-upperarm-circ-incr": 0.6,
                           "measure/measure-lowerarm-length-incr": 0.0}),
        anims={"work": "work_martillo"}),
}
