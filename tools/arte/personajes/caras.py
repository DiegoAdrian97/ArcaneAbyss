"""Caras y peinados modulares de diseño propio. Arcilla: la malla base MakeHuman (CC0); el diseño (morphs, escultura,
piel, ojos, pelo) es nuestro.

  flock /tmp/pesado.lock nice -n 5 /home/claude/tools/bl/bin/python tools/arte/personajes/caras.py [--sin-piel]
Sale assets/models/caras/<id>.glb + texturas. Cada cara y cada pelo cuelga del esqueleto común (huesos head/chest).
"""
import heapq
import math
import os
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

import bpy
import cv2
import numpy as np
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree

import caras_pelo
import caras_piel
import geo
import mh
import rig
import tex
from geo import smooth, vnoise
from mh import BI, BONES

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
OUT = f"{ROOT}/assets/models/caras"
ESCALA_CABEZA = 1.02  # los cuerpos viejos usaban 1.07 (cabeza de muñeco)
TRIS_CABEZA = 3880  # con ojos, dientes y pestañas la cara entera queda bajo 5000
TRIS_PELO = 5600
UNIT = "expression/units/caucasian/"

# ---------- fichas: quién es cada uno ----------
def _ficha(ficha, sexo, edad, altura, old=0.0, muscle=0.0, weight=0.0, raza=None, detail=None, esc=None, **k):
    """Ficha corta: lo que no se dice toma un valor común a su sexo."""
    m = sexo == "m"
    escultura = dict(puente=0.0010 if m else 0.0006, desvio=0.0006, punta=(0.0008, 0.0) if m else (0.0006, 0.0008), arco_ceja=0.0016 if m else 0.0006,
                     parpado=(0.0005, 0.0003), ojera=0.0007, pomulo=0.0012, hundido=0.0010 if m else 0.0006, surco=0.0004, papada=0.0, hoyuelo=0.0,
                     mandibula=0.0014 if m else -0.0004, oreja=0.002 if m else 0.0008, asimetria=0.0014, entrecejo=0.0003 if m else 0.0)
    escultura.update(esc or {})
    base = dict(ficha=ficha, sexo=sexo, edad=edad, altura=altura, escultura=escultura, detail=detail or {},
                morph=dict(female=not m, old=old, muscle=muscle, weight=weight, ideal=0.4, race=raza or {"caucasian": 1.0}),
                ceja="33231a", ceja_grosor=0.0046 if m else 0.0036, ceja_arco=-0.0004 if m else 0.0013, ceja_densidad=1.05 if m else 0.95,
                cuero="4a3628", sangre=1.0, ojeras=0.4, mugre=0.3 if m else 0.2, frente=edad * 0.9, entrecejo=edad * 0.8,
                labio_sup=0.0062 if m else 0.0076, labio_inf=0.0085 if m else 0.0098, busto="3b3a36")
    base.update(k)
    return base


CARAS = dict(
    bruno=dict(
        ficha="Bruno, 41: mercenario vuelto herrero; nariz rota dos veces, ceja partida de un tajo, piel curtida y ceño fijo.",
        sexo="m", edad=0.55, altura=1.79,
        morph=dict(female=False, old=0.22, muscle=0.45, weight=0.05, ideal=0.35, race={"caucasian": 0.9, "african": 0.1}),
        detail={"head/head-square": 0.45, "head/head-rectangular": 0.2, "chin/chin-width-incr": 0.5, "chin/chin-bones-incr": 0.55,
                "chin/chin-prominent-incr": 0.2, "cheek/cheek-bones-incr": 0.55, "cheek/cheek-volume-decr": 0.35,
                "nose/nose-hump-incr": 0.45, "nose/nose-width1-incr": 0.3, "nose/nose-nostrils-width-incr": 0.25,
                "nose/nose-scale-vert-incr": 0.15, "eyes/eye-scale-decr": 0.1, "eyes/eye-push1-in": 0.25,
                "mouth/mouth-scale-horiz-incr": 0.15, "mouth/mouth-upperlip-volume-decr": 0.3,
                UNIT + "eyebrows-left-down": 0.25, UNIT + "eyebrows-right-down": 0.3},
        escultura=dict(puente=0.0014, desvio=0.0042, punta=(0.0012, -0.0008), arco_ceja=0.0026, parpado=(0.0006, 0.0014),
                       ojera=0.0012, pomulo=0.0016, hundido=0.0022, surco=0.0014, papada=0.0, hoyuelo=0.0016,
                       mandibula=0.0022, oreja=0.003, asimetria=0.0022, entrecejo=0.0009),
        melanina="b98a6e", labios="9c6258", ojos="6b7f86", ceja="3a2a20", ceja_grosor=0.0052, ceja_arco=-0.001,
        ceja_densidad=1.15, cuero="4d3a30", sangre=1.05, ojeras=0.55, mugre=0.5, frente=0.75, entrecejo=0.85,
        labio_sup=0.0062, labio_inf=0.0085, lunares=[(-0.043, 0.030, 0.0017)],
        cicatrices=[([(0.040, 0.044), (0.031, 0.024), (0.0285, 0.0135)], 0.0017, 0.0006),
                    ([(-0.052, -0.030), (-0.038, -0.047), (-0.030, -0.052)], 0.0012, 0.0004)],
        corte_ceja={1: [(0.0305, 0.0212), (0.0312, 0.0180), (0.0318, 0.0240)]},
        pelo=("4a3424", "7a5c42", 0.18), busto="3b332c"),
    isela=dict(
        ficha="Isela, 23: herbolaria de la aldea; pecas de juntar plantas al sol, lunar sobre el labio y sueño atrasado.",
        sexo="f", edad=0.12, altura=1.68,
        morph=dict(female=True, old=0.0, muscle=0.05, weight=-0.15, ideal=0.45, race={"caucasian": 0.85, "asian": 0.15}),
        detail={"head/head-oval": 0.45, "head/head-invertedtriangular": 0.25, "chin/chin-width-decr": 0.25,
                "chin/chin-height-decr": 0.15, "cheek/cheek-bones-incr": 0.35, "cheek/cheek-volume-decr": 0.1,
                "nose/nose-point-up": 0.3, "nose/nose-scale-horiz-decr": 0.25, "nose/nose-hump-incr": 0.12,
                "nose/nose-width3-decr": 0.2, "eyes/eye-corner2-up": 0.4, "eyes/eye-scale-incr": 0.05,
                "eyes/eye-height2-decr": 0.15, "mouth/mouth-lowerlip-volume-incr": 0.3, "mouth/mouth-cupidsbow-incr": 0.4,
                "mouth/mouth-scale-horiz-decr": 0.05, UNIT + "eyebrows-left-up": 0.15},
        escultura=dict(puente=0.0006, desvio=0.0, punta=(0.0006, 0.0012), arco_ceja=0.0006, parpado=(0.0004, 0.0001),
                       ojera=0.0006, pomulo=0.0012, hundido=0.0008, surco=0.0002, papada=0.0, hoyuelo=0.0,
                       mandibula=-0.0006, oreja=0.0006, asimetria=0.0014, entrecejo=0.0),
        melanina="c9a18a", labios="a8645f", ojos="5f7348", ceja="442c1d", ceja_grosor=0.0036, ceja_arco=0.0016,
        ceja_densidad=0.95, cuero="54382a", sangre=0.85, ojeras=0.4, mugre=0.22, frente=0.05, entrecejo=0.05,
        labio_sup=0.0076, labio_inf=0.0098, pecas=0.6, lunares=[(0.0215, 0.0150, 0.0013), (-0.038, -0.028, 0.0010)],
        pelo=("4f2b18", "8c5630", 0.0), busto="38402f"),
    # ----- las otras catorce de los vecinos -----
    osvaldo=_ficha("Osvaldo, 63: tabernero jubilado; papada, nariz de vino y risa fácil.", "m", 0.8, 1.74, old=0.7, weight=0.7, muscle=0.1,
        detail={"head/head-round": 0.7, "cheek/cheek-volume-incr": 0.7, "nose/nose-volume-incr": 0.7, "nose/nose-width1-incr": 0.5, "chin/chin-width-incr": 0.3,
                "mouth/mouth-angles-up": 0.4}, esc=dict(papada=0.006, surco=0.002, ojera=0.0016, punta=(0.002, -0.0012), oreja=0.004, mandibula=0.0012),
        melanina="c39678", labios="a2645a", ojos="5b6d78", sangre=1.5, ojeras=0.7, frente_alta=0.010, entradas=1.0),
    ceferino=_ficha("Ceferino, 71: sacristán; huesos afuera, mejillas hundidas y mirada de haber leído de noche.", "m", 1.0, 1.75, old=1.0, weight=-0.7, muscle=-0.5,
        detail={"head/head-rectangular": 0.6, "head/head-scale-vert-incr": 0.3, "cheek/cheek-volume-decr": 0.9, "cheek/cheek-bones-incr": 0.6, "nose/nose-hump-incr": 0.6,
                "nose/nose-scale-vert-incr": 0.5, "nose/nose-point-down": 0.4, "mouth/mouth-upperlip-volume-decr": 0.5},
        esc=dict(hundido=0.0038, pomulo=0.002, surco=0.0024, ojera=0.0024, parpado=(0.0014, 0.0008), oreja=0.004, puente=0.0018), melanina="c2a08a", labios="966660",
        ojos="7b8a90", ojeras=0.9, sangre=0.8, frente_alta=0.014, entradas=1.0, ceja_grosor=0.0058, ceja_densidad=0.8),
    ramiro=_ficha("Ramiro, 24: mozo de cuadra; cara limpia, orejas grandes, barba que todavía no se decide.", "m", 0.15, 1.77, old=0.0, muscle=0.2, weight=-0.15,
        detail={"head/head-oval": 0.5, "nose/nose-point-up": 0.25, "chin/chin-width-incr": 0.2, "mouth/mouth-scale-horiz-incr": 0.2, "cheek/cheek-bones-incr": 0.2},
        esc=dict(oreja=0.005, asimetria=0.0018), melanina="c59c80", labios="a8695f", ojos="5c4630", ceja="4a3420", mugre=0.4, pecas=0.25, sombra_barba=0.45),
    tupac=_ficha("Tupac, 38: arriero de la cordillera; pómulos anchos, piel de sol y nariz de águila.", "m", 0.45, 1.72, old=0.18, muscle=0.35, weight=0.1,
        raza={"asian": 0.55, "caucasian": 0.45}, detail={"head/head-square": 0.4, "cheek/cheek-bones-incr": 0.8, "nose/nose-hump-incr": 0.8, "nose/nose-width2-incr": 0.4,
                "nose/nose-point-down": 0.35, "eyes/eye-height2-decr": 0.25, "mouth/mouth-scale-horiz-incr": 0.3},
        esc=dict(pomulo=0.0028, puente=0.002, surco=0.0014, arco_ceja=0.0018), melanina="93603f", labios="7e4438", ojos="2c1a10", ceja="140d0a", sangre=0.8, mugre=0.5,
        sombra_barba=0.3, ceja_grosor=0.0048),
    kofi=_ficha("Kofi, 33: estibador; mandíbula firme, cicatriz ritual en el pómulo y calma de quien carga por dos.", "m", 0.3, 1.86, old=0.08, muscle=0.7, weight=0.15,
        raza={"african": 0.95, "caucasian": 0.05}, detail={"head/head-square": 0.5, "chin/chin-width-incr": 0.4, "chin/chin-prominent-incr": 0.2, "cheek/cheek-bones-incr": 0.4,
                "mouth/mouth-lowerlip-volume-incr": 0.2}, esc=dict(mandibula=0.0024, arco_ceja=0.002, pomulo=0.0014), melanina="5a3623", labios="6b3a30", ojos="22140c",
        ceja="0c0807", sangre=0.45, ojeras=0.3, mugre=0.25, sombra_barba=0.5,
        cicatrices=[([(0.040, -0.022), (0.052, -0.016)], 0.0011, 0.0003), ([(0.040, -0.029), (0.053, -0.023)], 0.0011, 0.0003)]),
    wen=_ficha("Wen, 52: relojero de la Liga; párpado liso, canas en las sienes y pulso de cirujano.", "m", 0.6, 1.70, old=0.45, weight=0.05, muscle=-0.1,
        raza={"asian": 0.97, "caucasian": 0.03}, detail={"head/head-oval": 0.4, "cheek/cheek-bones-incr": 0.4, "chin/chin-width-decr": 0.1, "eyes/eye-scale-decr": 0.15,
                "nose/nose-scale-depth-decr": 0.2}, esc=dict(surco=0.0016, ojera=0.0018, parpado=(0.0012, 0.0010), hundido=0.0012), melanina="c79b74", labios="99655a",
        ojos="2e1b10", ceja="1a1310", sangre=0.7, ojeras=0.6, frente_alta=0.006, entradas=0.6, sombra_barba=0.35, ceja_densidad=0.75),
    lisandro=_ficha("Lisandro, 44: escribano; nariz fina, ceja levantada y la sonrisa guardada para cobrar.", "m", 0.45, 1.80, old=0.3, weight=-0.1, muscle=0.0,
        detail={"head/head-rectangular": 0.4, "head/head-invertedtriangular": 0.3, "nose/nose-scale-horiz-decr": 0.4, "nose/nose-greek-incr": 0.4, "chin/chin-cleft-incr": 0.6,
                "cheek/cheek-volume-decr": 0.4, "cheek/cheek-bones-incr": 0.5, UNIT + "eyebrows-left-up": 0.5}, esc=dict(hoyuelo=0.0012, hundido=0.002, pomulo=0.0014),
        melanina="cda68c", labios="a26c62", ojos="4e6a4a", ceja="33241a", ceja_arco=0.0012, frente_alta=0.004, entradas=0.7, lunares=[(0.031, 0.012, 0.0014)]),
    eufemia=_ficha("Eufemia, 74: la que sabe de todos; arrugas de sol, ojos vivos.", "f", 1.0, 1.60, old=1.0, weight=0.05, muscle=-0.4,
        detail={"head/head-round": 0.3, "cheek/cheek-volume-decr": 0.4, "nose/nose-volume-incr": 0.4, "nose/nose-point-down": 0.4, "chin/chin-prominent-incr": 0.4,
                "mouth/mouth-upperlip-volume-decr": 0.6}, esc=dict(surco=0.0026, papada=0.003, ojera=0.0022, parpado=(0.0014, 0.0012), hundido=0.002, oreja=0.002),
        melanina="bd9379", labios="975f57", ojos="6d8a94", ceja="6e6258", ojeras=0.8, sangre=1.1, ceja_densidad=0.6, lunares=[(0.034, -0.020, 0.0018)]),
    carmela=_ficha("Carmela, 49: panadera; cachetes de horno, brazos fuertes, cara de buen día.", "f", 0.5, 1.64, old=0.38, weight=0.8, muscle=0.1,
        detail={"head/head-round": 0.8, "cheek/cheek-volume-incr": 0.8, "nose/nose-volume-incr": 0.2, "nose/nose-point-up": 0.3, "mouth/mouth-angles-up": 0.5},
        esc=dict(papada=0.004, surco=0.0012, pomulo=0.0016), melanina="cb9c80", labios="b0665c", ojos="4a3018", ceja="38241a", sangre=1.35, ojeras=0.35),
    amina=_ficha("Amina, 29: tintorera; frente alta, labios llenos y manos siempre de algún color.", "f", 0.2, 1.71, old=0.04, weight=0.0, muscle=0.15,
        raza={"african": 0.95, "caucasian": 0.05}, detail={"head/head-oval": 0.6, "cheek/cheek-bones-incr": 0.6, "eyes/eye-corner2-up": 0.4, "chin/chin-width-decr": 0.2},
        esc=dict(pomulo=0.0018), melanina="70452e", labios="85453c", ojos="28160c", ceja="100a08", sangre=0.5, ojeras=0.25, mugre=0.1, frente_alta=0.004),
    mei=_ficha("Mei, 34: boticaria; cara de luna, mirada que mide dosis.", "f", 0.25, 1.62, old=0.1, weight=0.05, muscle=0.0,
        raza={"asian": 0.97, "caucasian": 0.03}, detail={"head/head-round": 0.4, "cheek/cheek-volume-incr": 0.2, "eyes/eye-corner2-up": 0.3, "nose/nose-scale-depth-decr": 0.2,
                "mouth/mouth-cupidsbow-incr": 0.5, "mouth/mouth-scale-horiz-decr": 0.15}, esc=dict(pomulo=0.0010), melanina="d3aa86", labios="b2665f", ojos="2a1810",
        ceja="1c1310", sangre=0.8, ojeras=0.3, mugre=0.1, ceja_arco=0.0010),
    juana=_ficha("Juana, 43: lavandera; pómulos altos, ceño de río frío.", "f", 0.5, 1.63, old=0.28, weight=0.3, muscle=0.25,
        raza={"asian": 0.5, "caucasian": 0.5}, detail={"head/head-square": 0.35, "cheek/cheek-bones-incr": 0.7, "nose/nose-width2-incr": 0.35, "nose/nose-hump-incr": 0.35,
                "mouth/mouth-scale-horiz-incr": 0.2}, esc=dict(pomulo=0.0022, surco=0.0012, mandibula=0.001), melanina="9c6a4a", labios="8a4d42", ojos="321e12",
        ceja="17100c", sangre=0.9, ojeras=0.55, mugre=0.35),
    sofia=_ficha("Sofía, 31: esgrimista retirada; mandíbula marcada, nariz recta y una marca en la barbilla.", "f", 0.2, 1.75, old=0.05, weight=-0.3, muscle=0.4,
        detail={"head/head-rectangular": 0.4, "head/head-square": 0.2, "cheek/cheek-bones-incr": 0.7, "cheek/cheek-volume-decr": 0.4, "nose/nose-greek-incr": 0.5,
                "chin/chin-width-incr": 0.15, "chin/chin-prominent-incr": 0.25, "eyes/eye-corner2-up": 0.3}, esc=dict(mandibula=0.0014, pomulo=0.0016, hundido=0.0014),
        melanina="d2a88e", labios="ab6a62", ojos="6a7f8c", ceja="3f2c1e", ojeras=0.35, cicatrices=[([(-0.012, -0.036), (-0.004, -0.043)], 0.0011, 0.0004)]),
    rita=_ficha("Rita, 26: vendedora de cintas; hoyuelos, nariz respingada, pecas de vereda.", "f", 0.1, 1.61, old=0.0, weight=0.45, muscle=0.0,
        detail={"head/head-round": 0.6, "cheek/cheek-volume-incr": 0.5, "nose/nose-point-up": 0.6, "nose/nose-scale-vert-decr": 0.3, "mouth/mouth-angles-up": 0.4,
                "eyes/eye-scale-incr": 0.15, "chin/chin-height-decr": 0.2}, esc=dict(punta=(0.0006, 0.0014)), melanina="d6ab92", labios="b96a62", ojos="4c7384",
        ceja="6a4426", sangre=1.2, ojeras=0.2, pecas=0.8, mugre=0.12),
    # ----- las ocho del personaje -----
    teo=_ficha("Teo: joven, delgado, ojos despiertos.", "m", 0.1, 1.78, old=0.0, muscle=0.25, weight=-0.2,
        detail={"head/head-oval": 0.4, "cheek/cheek-bones-incr": 0.4, "chin/chin-width-incr": 0.15, "nose/nose-greek-incr": 0.2, "eyes/eye-scale-incr": 0.1},
        melanina="c99f84", labios="a8695f", ojos="5b6e4a", ceja="3a281a", sombra_barba=0.6),
    dario=_ficha("Darío: mandíbula cuadrada, nariz ancha, un corte en la ceja.", "m", 0.35, 1.80, old=0.15, muscle=0.6, weight=0.1,
        detail={"head/head-square": 0.7, "chin/chin-width-incr": 0.5, "chin/chin-cleft-incr": 0.5, "nose/nose-width1-incr": 0.35, "nose/nose-hump-incr": 0.3, "cheek/cheek-bones-incr": 0.4},
        esc=dict(mandibula=0.0026, arco_ceja=0.0026, entrecejo=0.0006), melanina="b98a6c", labios="98605a", ojos="54402a", ceja="2c1e14", ceja_grosor=0.005,
        cicatrices=[([(0.034, 0.030), (0.030, 0.014)], 0.0013, 0.0005)], corte_ceja={1: [(0.0312, 0.0195)]}),
    amaru=_ficha("Amaru: piel cobriza, pómulos altos, nariz de águila.", "m", 0.25, 1.76, old=0.06, muscle=0.4, weight=-0.05, raza={"asian": 0.5, "caucasian": 0.5},
        detail={"head/head-invertedtriangular": 0.3, "cheek/cheek-bones-incr": 0.8, "nose/nose-hump-incr": 0.6, "nose/nose-width2-incr": 0.25, "chin/chin-width-incr": 0.2},
        esc=dict(pomulo=0.0022, puente=0.0014), melanina="9a6745", labios="84493d", ojos="2e1c12", ceja="150e0a", sombra_barba=0.3, sangre=0.8),
    idris=_ficha("Idris: piel oscura, rasgos fuertes, mirada serena.", "m", 0.25, 1.82, old=0.05, muscle=0.5, weight=0.0, raza={"african": 0.95, "caucasian": 0.05},
        detail={"head/head-oval": 0.4, "cheek/cheek-bones-incr": 0.5, "chin/chin-width-incr": 0.25, "chin/chin-prominent-incr": 0.15},
        esc=dict(arco_ceja=0.0018, mandibula=0.0016), melanina="623b27", labios="70403a", ojos="26160d", ceja="0d0908", sangre=0.45, ojeras=0.25, sombra_barba=0.5),
    abril=_ficha("Abril: cara ovalada, ojos grandes, gesto tranquilo.", "f", 0.08, 1.68, old=0.0, muscle=0.15, weight=-0.1,
        detail={"head/head-oval": 0.7, "eyes/eye-scale-incr": 0.2, "cheek/cheek-bones-incr": 0.3, "chin/chin-width-decr": 0.2, "mouth/mouth-lowerlip-volume-incr": 0.3},
        melanina="cfa389", labios="b06a62", ojos="5a4028", ceja="3a261a", ojeras=0.2, mugre=0.12, lunares=[(-0.020, -0.012, 0.0010)]),
    zaira=_ficha("Zaira: piel oscura, pómulos altos, labios llenos.", "f", 0.15, 1.72, old=0.02, muscle=0.25, weight=-0.05, raza={"african": 0.9, "caucasian": 0.1},
        detail={"head/head-oval": 0.4, "cheek/cheek-bones-incr": 0.7, "eyes/eye-corner2-up": 0.5, "chin/chin-width-decr": 0.15},
        esc=dict(pomulo=0.0018), melanina="7b4c33", labios="8d4b42", ojos="2e1b10", ceja="120c09", sangre=0.5, ojeras=0.2, mugre=0.1),
    mika=_ficha("Mika: rasgos orientales, mirada afilada.", "f", 0.12, 1.66, old=0.0, muscle=0.2, weight=-0.15, raza={"asian": 0.95, "caucasian": 0.05},
        detail={"head/head-invertedtriangular": 0.4, "cheek/cheek-bones-incr": 0.4, "eyes/eye-corner2-up": 0.5, "chin/chin-width-decr": 0.2, "mouth/mouth-cupidsbow-incr": 0.4},
        melanina="d4ac8a", labios="b0655e", ojos="2b1a10", ceja="1b1310", ojeras=0.2, mugre=0.1, ceja_arco=0.0012),
    greta=_ficha("Greta: mandíbula firme, pecas, nariz recta.", "f", 0.22, 1.74, old=0.05, muscle=0.45, weight=0.1,
        detail={"head/head-square": 0.45, "cheek/cheek-bones-incr": 0.5, "nose/nose-greek-incr": 0.4, "chin/chin-width-incr": 0.2, "chin/chin-prominent-incr": 0.2},
        esc=dict(mandibula=0.0012, pomulo=0.0014), melanina="d8ad95", labios="b46c64", ojos="5f8296", ceja="7a5230", sangre=1.1, ojeras=0.3, pecas=0.7, mugre=0.2),
)


# ---------- decimado propio: colapsos a vértices existentes (las formas y los pesos salen gratis) ----------
def reducir(V, F, UV, objetivo, peso):
    """Devuelve (F, UV) con índices sobre V. peso alto = se conserva."""
    F = [list(map(int, f)) for f in F]
    uv = [[tuple(np.round(u, 6)) for u in t] for t in UV] if UV is not None else [[(0, 0)] * 3 for _ in F]
    vivas = [True] * len(F)
    caras_v = [set() for _ in V]
    for i, f in enumerate(F):
        for v in f:
            caras_v[v].add(i)
    Q = np.zeros((len(V), 4, 4))

    def normal(a, b, c):
        return np.cross(V[b] - V[a], V[c] - V[a])

    bordes = {}
    for i, f in enumerate(F):
        nr = normal(*f)
        ar = np.linalg.norm(nr)
        nr = nr / (ar + 1e-15)
        pl = np.append(nr, -nr @ V[f[0]])
        K = np.outer(pl, pl) * ar
        for v in f:
            Q[v] += K
        for k in range(3):
            e = tuple(sorted((f[k], f[(k + 1) % 3])))
            bordes.setdefault(e, []).append(nr)
    es_borde = set()
    for (a, b), ns in bordes.items():
        if len(ns) != 1:
            continue
        es_borde.update((a, b))
        d = V[b] - V[a]
        nr = np.cross(d, ns[0])
        nr /= np.linalg.norm(nr) + 1e-15
        pl = np.append(nr, -nr @ V[a])
        K = np.outer(pl, pl) * (d @ d) * 8
        Q[a] += K
        Q[b] += K
    ver = [0] * len(V)
    heap = []

    def vecinos(v):
        return {w for i in caras_v[v] for w in F[i]} - {v}

    def empuja(u):
        for v in vecinos(u):
            p = np.append(V[v], 1)
            largo = V[u] - V[v]
            costo = (p @ (Q[u] + Q[v]) @ p + (largo @ largo) ** 2 * 0.04) * peso[u]
            heapq.heappush(heap, (costo, u, v, ver[u], ver[v]))

    for u in range(len(V)):
        empuja(u)
    n = len(F)
    while heap and n > objetivo:
        _, u, v, a, b = heapq.heappop(heap)
        if ver[u] != a or ver[v] != b or not caras_v[u]:
            continue
        comunes = caras_v[u] & caras_v[v]
        if not comunes:
            continue
        if u in es_borde and len(comunes) != 1:
            continue
        opuestos = {w for i in comunes for w in F[i]} - {u, v}
        if (vecinos(u) & vecinos(v)) != opuestos:
            continue
        mapa = {}
        for i in comunes:
            mapa[uv[i][F[i].index(u)]] = uv[i][F[i].index(v)]
        resto = caras_v[u] - comunes
        if any(uv[i][F[i].index(u)] not in mapa for i in resto):
            continue
        ok = True
        for i in resto:
            viejo = normal(*F[i])
            nuevo = normal(*[v if w == u else w for w in F[i]])
            la, lb = np.linalg.norm(viejo), np.linalg.norm(nuevo)
            if lb < 1e-10 or viejo @ nuevo < 0.35 * la * lb:
                ok = False
                break
        if not ok:
            continue
        for i in comunes:
            vivas[i] = False
            for w in F[i]:
                caras_v[w].discard(i)
            n -= 1
        for i in list(caras_v[u]):
            k = F[i].index(u)
            uv[i][k] = mapa[uv[i][k]]
            F[i][k] = v
            caras_v[v].add(i)
        caras_v[u] = set()
        Q[v] += Q[u]
        peso[v] = max(peso[v], peso[u])
        toca = vecinos(v) | {v}
        for w in toca:
            ver[w] += 1
        for w in toca:
            empuja(w)
    F = np.array([f for f, ok in zip(F, vivas) if ok])
    return F, np.array([t for t, ok in zip(uv, vivas) if ok], float)


# ---------- cabeza densa ----------
def grupo_tris(nombre):
    _, VT, g = mh.base()
    F, T = [], []
    for f in g[nombre]:
        for k in range(1, len(f) - 1):
            tri = (f[0], f[k], f[k + 1])
            F.append([v for v, _ in tri])
            T.append([VT[t] for _, t in tri])
    return np.array(F), np.array(T)


def islas(F, T):
    par = {}

    def find(a):
        while par.setdefault(a, a) != a:
            par[a] = par[par[a]]
            a = par[a]
        return a
    clave = [[(int(v), round(u[0] * 1e5), round(u[1] * 1e5)) for v, u in zip(f, t)] for f, t in zip(F, T)]
    for c in clave:
        for k in c[1:]:
            par[find(k)] = find(c[0])
    out = {}
    for i, c in enumerate(clave):
        out.setdefault(find(c[0]), []).append(i)
    return sorted(out.values(), key=len, reverse=True)


def uv_propia(F, T):
    """Recorta las islas de la cabeza, endereza la principal y la agranda donde está la cara."""
    out = np.zeros_like(T)
    isl = islas(F, T)

    def gira(U):  # la cabeza de MH está acostada (mentón hacia +u)
        return np.stack([U[..., 1], -U[..., 0]], -1)

    def ancha(x, c, k):  # más texeles cerca de c
        y = x + (k - 1) * 0.17 * np.tanh((x - c) / 0.17)
        lo, hi = (v + (k - 1) * 0.17 * math.tanh((v - c) / 0.17) for v in (0.0, 1.0))
        return (y - lo) / (hi - lo)

    main = gira(T[isl[0]])
    lo, hi = main.reshape(-1, 2).min(0), main.reshape(-1, 2).max(0)
    q = (main - lo) / (hi - lo)
    q = np.stack([ancha(q[..., 0], 0.5, 1.6), ancha(q[..., 1], 0.42, 1.5)], -1)
    alto = (hi - lo)[1] / (hi - lo)[0] * 1.12
    alto = min(alto, 0.70)
    out[isl[0]] = q * (0.99, alto) + (0.005, 1 - alto - 0.005)
    # resto en la franja de abajo
    x, y = 0.005, 0.005
    libres = 1 - alto - 0.02
    resto = [gira(T[i]) for i in isl[1:]]
    tam = [r.reshape(-1, 2).max(0) - r.reshape(-1, 2).min(0) for r in resto]
    k = min(0.98 / sum(t[0] for t in tam), libres / max(t[1] for t in tam))
    for i, r, t in zip(isl[1:], resto, tam):
        out[i] = (r - r.reshape(-1, 2).min(0)) * k + (x, y)
        x += t[0] * k + 0.004
    return out, isl


class Cabeza:
    """Cara en el espacio de referencia (hueso head en el mismo sitio para todas)."""

    def __init__(self, cid):
        f = CARAS[cid]
        self.id, self.f = cid, f
        rest = {UNIT + "eye-left-closure": 0.06, UNIT + "eye-right-closure": 0.06, UNIT + "mouth-compression": 0.15}
        det = {**rest, **f["detail"]}
        raw = mh.morph(detail=det, **f["morph"])
        habla = mh.morph(detail={**det, UNIT + "mouth-open": 0.55, UNIT + "mouth-compression": 0.0}, **f["morph"])
        cierra = mh.morph(detail={**det, UNIT + "eye-left-closure": 1.0, UNIT + "eye-right-closure": 1.0}, **f["morph"])

        cuerpo = np.unique([v for q in mh.base()[2]["body"] for v, _ in q])
        k = f["altura"] / (raw[cuerpo, 2].max() - raw[cuerpo, 2].min()) * ESCALA_CABEZA
        jn = mh.joints(raw)[0]
        origen = jn["neck02"]
        self.ref = referencia()

        def pone(V):
            return (V - origen) * k + self.ref["head"]

        V = pone(raw)
        deltas = dict(parpadeo=(pone(cierra) - V) * 1.1, habla=pone(habla) - V)  # 1.1: que los párpados lleguen a tocarse
        self.ojo = {}
        for s in "lr":
            e = np.unique([v for q in mh.base()[2][f"helper-{s}-eye"] for v, _ in q])
            c = V[e].mean(0)
            self.ojo[s] = (c, float(np.linalg.norm(V[e] - c, axis=1).mean()) * 0.95)

        Fb, Tb = grupo_tris("body")
        zc = pone(jn["neck01"][None])[0][2] - 0.040 * k
        usa = ((V[Fb][:, :, 2] > zc) & (np.abs(V[Fb][:, :, 0]) < 0.17 * k)).all(1)
        Fb, Tb = Fb[usa], Tb[usa]
        self.ids = np.unique(Fb)
        remap = np.full(len(V), -1)
        remap[self.ids] = np.arange(len(self.ids))
        self.F = remap[Fb]
        self.UV, self.isl = uv_propia(Fb, Tb)
        # después de la piel y la boca van las dos cuencas: por tamaño, en algunas caras se cuela antes el cuello
        ojos = [self.ojo[s][0] for s in "lr"]
        lejos = lambda i: min(np.linalg.norm(V[Fb[i]].mean((0, 1)) - o) for o in ojos)
        self.isl = self.isl[:2] + sorted(self.isl[2:], key=lejos)
        self.V = V[self.ids]
        self.W = mh.merged_weights()[self.ids]
        self.Wm = mh.mh_weights()
        self.morph = V
        self.deltas = {n: d[self.ids] for n, d in deltas.items()}
        self.delta_todo = deltas
        self.marcas()
        self.esculpir(f["escultura"])
        self.rehacer()

    def rehacer(self):
        self.N = geo.vnormals(self.V, self.F)
        self.bvh = BVHTree.FromPolygons(self.V.tolist(), self.F.tolist())

    def frente(self, x, z):
        hit = self.bvh.ray_cast(Vector((x, -1.0, z)), Vector((0, 1, 0)))
        if hit[0] is None:
            return np.array(self.bvh.find_nearest(Vector((x, -0.2, z)))[0])
        return np.array(hit[0])

    def marcas(self):
        """Puntos anatómicos sobre la cabeza sin esculpir."""
        self.rehacer()
        V = self.V
        ol, orr = self.ojo["l"][0], self.ojo["r"][0]
        ez = ol[2]
        # labio: donde la piel de afuera se une con la bolsa de la boca
        principal = set(self.F[self.isl[0]].ravel())
        bolsa = set(self.F[self.isl[1]].ravel())
        sm = V[list(principal & bolsa)]
        boca_z = float(np.median(sm[:, 2]))
        boca_w = float(np.abs(sm[:, 0]).max())
        centro = sm[np.abs(sm[:, 0]) < 0.006]
        boca = np.array((0.0, float(centro[:, 1].min()) - 0.004 if len(centro) else sm[:, 1].min(), boca_z))
        med = (np.abs(V[:, 0]) < 0.006) & (V[:, 2] > boca_z + 0.012) & (V[:, 2] < ez - 0.005)
        nariz = V[med][np.argmin(V[med][:, 1])]
        boca = self.frente(0, boca_z)
        med = (np.abs(V[:, 0]) < 0.008) & (V[:, 2] < boca_z - 0.02) & (V[:, 1] < boca[1] + 0.03)
        menton = V[med][np.argmin(V[med][:, 2])]
        menton = self.frente(0, float(menton[2]) + 0.014)
        lado = (np.abs(V[:, 2] - ez + 0.012) < 0.022) & (V[:, 0] > 0.04)
        oreja = V[lado][np.argmax(V[lado][:, 0])]
        narina = np.array((0.0085, nariz[1] + 0.012, nariz[2] - 0.009))
        cuencas = [set(self.F[i].ravel()) for i in self.isl[1:]]
        parpados = []
        for c in (ol, orr):
            borde = []
            for q in cuencas:
                com = np.array(sorted(principal & q), int)
                if len(com) and np.linalg.norm(V[com].mean(0) - c) < 0.035:
                    borde = com
            P = V[borde]
            sup = P[P[:, 2] >= c[2] - 0.0005]
            inf = P[P[:, 2] <= c[2] + 0.0005]
            parpados += [sup[np.argsort(sup[:, 0])], inf[np.argsort(inf[:, 0])]]
        cy = float((V[V[:, 2] > ez][:, 1].min() + V[V[:, 2] > ez][:, 1].max()) / 2)
        self.centro = np.array((0, cy, ez))
        self.top = float(V[:, 2].max())
        male = self.f["sexo"] == "m"

        frente = self.f.get("frente_alta", 0.0)
        entradas = self.f.get("entradas", 0.15 if male else 0.0)

        def linea_pelo(P):
            """Alto de la línea del pelo según el ángulo desde la cara. La sien baja en curva hasta la patilla, delante de
            la oreja, y rodea la oreja por arriba: sin escalón no queda la sien pelada."""
            a = np.abs(np.arctan2(P[:, 0], -(P[:, 1] - cy)))
            front, temple = (0.064, 0.030) if male else (0.061, 0.020)
            z = ez + front + frente + (temple - front - frente * 0.5) * smooth(0.40, 1.02, a)
            z += 0.012 * entradas * np.exp(-((a - 0.62) / 0.2) ** 2)
            z += ((-0.020 if male else -0.006) - temple - frente * 0.5) * smooth(0.98, 1.26, a)  # patilla
            z += (0.052 if male else 0.040) * np.exp(-((a - 1.66) / 0.19) ** 2)  # por encima de la oreja
            z += -0.050 * smooth(1.9, 2.6, a)
            return z

        self.m = dict(ojo_l=ol, ojo_r=orr, boca=boca, boca_w=boca_w, nariz=nariz, menton=menton, oreja_l=oreja,
                      narina=narina, parpados=parpados, front=self.frente, linea_pelo=linea_pelo,
                      puente=np.array((0, self.frente(0, ez - 0.004)[1], ez - 0.004)), centro_y=cy)

    def esculpir(self, e):
        """Nuestra capa de diseño: desplazamientos suaves por zonas sobre la arcilla ya morfeada."""
        m = self.m
        V = self.V
        N = geo.vnormals(V, self.F)
        ol = m["ojo_l"]
        ez, nz, bz = ol[2], m["nariz"][2], m["boca"][2]
        d = np.zeros_like(V)
        rng = np.random.default_rng(len(self.id) * 7)

        def G(c, r):
            return np.exp(-(((V - c) / r) ** 2).sum(1))

        def push(c, r, amp, dir_=None):
            nonlocal d
            d += G(c, r)[:, None] * amp * (N if dir_ is None else np.asarray(dir_, float))

        fy = (0, -1, 0)
        ex = ol[0]
        puente = self.frente(0, (ez + nz) / 2 + 0.008)
        push(puente, (0.007, 0.02, 0.011), e["puente"], fy)
        push(puente, (0.012, 0.025, 0.011), e["desvio"], (1, 0, 0))
        push(self.frente(0, (ez + nz) / 2 - 0.010), (0.011, 0.022, 0.009), -e["desvio"] * 0.45, (1, 0, 0))
        push(m["nariz"], (0.012, 0.014, 0.011), e["punta"][0], fy)
        push(m["nariz"], (0.012, 0.014, 0.011), e["punta"][1], (0, 0, 1))
        push(self.frente(0, ez + 0.012), (0.008, 0.025, 0.010), -e["entrecejo"], fy)
        for sx, lado in ((1, 0), (-1, 1)):
            k = 1.0 + rng.uniform(-0.18, 0.18)
            push(self.frente(sx * (ex + 0.004), ez + 0.019), (0.022, 0.025, 0.008), e["arco_ceja"] * k, fy)
            push(self.frente(sx * ex, ez + 0.0085), (0.017, 0.02, 0.0045), e["parpado"][lado], (0, -0.25, -1))
            push(self.frente(sx * ex, ez - 0.0135), (0.014, 0.02, 0.0055), -e["ojera"] * k, fy)
            push(self.frente(sx * ex, ez - 0.022), (0.015, 0.02, 0.006), e["ojera"] * 0.45, fy)
            push(self.frente(sx * 0.050, ez - 0.026), (0.020, 0.03, 0.014), e["pomulo"] * k)
            push(self.frente(sx * 0.041, bz + 0.010), (0.016, 0.03, 0.018), -e["hundido"] * k)
            a = self.frente(sx * 0.019, nz + 0.003)
            b = self.frente(sx * (m["boca_w"] + 0.010), bz - 0.004)
            dist = tex.seg_dist(V, a, b)[0]
            d += (-np.exp(-(dist / 0.0032) ** 2) * e["surco"] * k + np.exp(-((dist - 0.0065) / 0.004) ** 2) * e["surco"] * 0.4
                  )[:, None] * N * (V[:, 1] < a[1] + 0.04)[:, None]
            push(np.array((sx * 0.054, m["menton"][1] + 0.052, m["menton"][2] + 0.016)), (0.018, 0.03, 0.016), e["mandibula"] * k)
            push(np.array((sx * m["oreja_l"][0], m["oreja_l"][1], m["oreja_l"][2])), (0.018, 0.022, 0.035),
                 e["oreja"] * (1.0 if sx > 0 else 0.5), (sx, 0, 0))
        push(m["menton"] + (0, 0, 0.001), (0.0028, 0.02, 0.011), -e["hoyuelo"], fy)
        push(m["menton"] + (0, 0.03, -0.022), (0.03, 0.03, 0.014), e["papada"], (0, -0.4, -1))
        # asimetría: nadie tiene las dos mitades iguales
        ruido = np.stack([vnoise(V, 28, 91), vnoise(V, 28, 92), vnoise(V, 28, 93)], 1)
        d += ruido * e["asimetria"] * smooth(ez + 0.09, ez + 0.04, V[:, 2])[:, None]
        # la escultura no toca el fondo del cuello (tiene que calzar con cualquier cuerpo)
        d *= smooth(m["menton"][2] - 0.045, m["menton"][2] - 0.01, V[:, 2])[:, None]
        self.V = V + d
        for k_ in ("nariz", "menton", "boca", "puente", "narina"):
            i = np.argmin(np.linalg.norm(V - m[k_], axis=1))
            m[k_] = m[k_] + d[i]
        m["parpados"] = [p + np.array([d[np.argmin(np.linalg.norm(V - q, axis=1))] for q in p]) for p in m["parpados"]]


_REF = None


def referencia():
    """Esqueleto común (humano neutro de 1,78): todas las cabezas se exportan contra él."""
    global _REF
    if _REF is None:
        _REF = rig.build(mh.morph(False), 1.78)[1]
    return _REF


# ---------- exportar ----------
def objeto(nombre, V, F, UV, W, N, mat, color=None, formas=None, alto=None):
    me = bpy.data.meshes.new(nombre)
    me.from_pydata(V.tolist(), [], np.asarray(F).tolist())
    uv = me.uv_layers.new(name="UVMap")
    uv.data.foreach_set("uv", np.asarray(UV, np.float32).reshape(-1))
    if alto is not None:  # UV2 = (hondo hacia atrás, alto) en reposo (el exportador da vuelta la V)
        uv2 = me.uv_layers.new(name="Alto")
        k = np.asarray(F).reshape(-1)
        uv2.data.foreach_set("uv", np.column_stack([V[k, 1], 1.0 - alto[k]]).astype(np.float32).reshape(-1))
        me.uv_layers.active = uv
    me.shade_smooth()
    me.normals_split_custom_set_from_vertices(np.asarray(N, np.float32).tolist())
    # el color es dato (lineal, pasa tal cual al juego); sin color = blanco
    ca = me.color_attributes.new("Color", "FLOAT_COLOR", "POINT")
    color = np.ones((len(V), 3)) if color is None else color
    ca.data.foreach_set("color", np.column_stack([color, np.ones(len(V))]).astype(np.float32).reshape(-1))
    me.color_attributes.active_color = ca
    ob = bpy.data.objects.new(nombre, me)
    bpy.context.scene.collection.objects.link(ob)
    me.materials.append(bpy.data.materials.get(mat) or bpy.data.materials.new(mat))
    idx = np.argsort(-W, axis=1)[:, :4]
    val = np.take_along_axis(W, idx, 1)
    val /= val.sum(1, keepdims=True)
    grupos = {}
    for i in range(len(V)):
        for j, w in zip(idx[i], val[i]):
            if w > 0.004:
                n = BONES[j]
                if n not in grupos:
                    grupos[n] = ob.vertex_groups.new(name=n)
                grupos[n].add([i], float(w), "REPLACE")
    if formas:
        ob.shape_key_add(name="Basis", from_mix=False)
        for n, d in formas.items():
            k = ob.shape_key_add(name=n, from_mix=False)
            k.data.foreach_set("co", (V + d).astype(np.float32).reshape(-1))
            k.value = 0.0
    return ob


def exportar(ruta, objs, normales=True):
    """Une las piezas en una sola malla (una superficie por material) colgada de la armadura común."""
    nombres = [k for o in objs if o.data.shape_keys for k in o.data.shape_keys.key_blocks.keys()]
    for o in objs:  # al unir, todas deben tener las mismas formas
        for n in dict.fromkeys(nombres):
            if not o.data.shape_keys:
                o.shape_key_add(name="Basis", from_mix=False)
            if n not in o.data.shape_keys.key_blocks:
                o.shape_key_add(name=n, from_mix=False)
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objs[0]
    if len(objs) > 1:
        bpy.ops.object.join()
    nombre = bpy.context.view_layer.objects.active.name
    arm = rig.armature(referencia())
    ob = bpy.data.objects[nombre]  # entrar y salir de edición invalida la referencia que había
    ob.parent = arm
    ob.modifiers.new("arm", "ARMATURE").object = arm
    R = Matrix.Rotation(math.pi, 4, "Z")  # frente -Y -> +Y (Godot -Z)
    ob.data.transform(R, shape_keys=True)
    arm.data.transform(R)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    arm.select_set(True)
    bpy.ops.export_scene.gltf(filepath=ruta, use_selection=True, export_format="GLB", export_animations=False,
                              export_materials="EXPORT", export_image_format="NONE", export_def_bones=False,
                              export_skins=True, export_tangents=True, export_morph=True, export_morph_normal=normales,
                              export_vertex_color="ACTIVE", export_active_vertex_color_when_no_material=True,
                              export_all_vertex_colors=True)
    tris = sum(len(p.vertices) - 2 for p in ob.data.polygons)
    bpy.data.objects.remove(ob)
    bpy.data.objects.remove(arm)
    return tris


def guardar(nombre, img, normal=False, abajo_primero=True):
    """img float (h,w,3|4). abajo_primero: fila 0 = v 0 (así pinta tex.rasterize)."""
    os.makedirs(OUT, exist_ok=True)
    p = f"{OUT}/{nombre}.png"
    a = (np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8)
    if abajo_primero:
        a = a[::-1]
    cv2.imwrite(p, cv2.cvtColor(a, cv2.COLOR_RGBA2BGRA if a.shape[2] == 4 else cv2.COLOR_RGB2BGR))
    if not os.path.exists(p + ".import"):
        rel = os.path.relpath(p, ROOT)
        open(p + ".import", "w").write(
            '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n[params]\n\n'
            'compress/mode=2\ncompress/high_quality=true\nmipmaps/generate=true\ncompress/normal_map=%d\n'
            'detect_3d/compress_to=0\n' % (rel, 1 if normal else 2))


# ---------- piezas de la cara ----------
def globo_ocular(c, r, mira, peso, lados=20, anillos=9):
    """Casquete frontal con córnea abombada; UV = proyección al frente sobre la celda del ojo (mitad izquierda)."""
    f = mira - c
    f /= np.linalg.norm(f)
    u = np.cross(f, (0, 0, 1))
    u /= np.linalg.norm(u)
    w = np.cross(u, f)
    V, UV, col_, N = [], [], [], []
    angs = [0.0, 0.085, 0.17, 0.29, 0.43, 0.52, 0.66, 0.90, 1.20, 1.55][:anillos + 1]
    for ang in angs:
        bulbo = max(0.0, math.cos(min(ang / 0.52, 1) * math.pi / 2)) * r * 0.05
        for j in range(lados):
            th = j / lados * 2 * math.pi
            d = f * math.cos(ang) + (u * math.cos(th) + w * math.sin(th)) * math.sin(ang)
            p = c + d * (r + bulbo)
            V.append(p)
            N.append(d)
            px, pz = (p - c) @ u / r, (p - c) @ w / r
            UV.append(((0.5 + px * 0.5) * 0.5, 0.5 + pz * 0.5))
            # sombra del párpado: el ojo nunca está iluminado parejo
            s = 1.0 - 0.55 * float(smooth(0.05, 0.42, pz)) - 0.22 * float(smooth(0.35, 0.85, abs(px))) \
                - 0.12 * float(smooth(-0.15, -0.45, pz))
            col_.append((s, s * 0.985, s * 0.975))
    F = []
    for i in range(len(angs) - 1):
        for j in range(lados):
            a, b = i * lados + j, i * lados + (j + 1) % lados
            d, e = a + lados, b + lados
            if i:
                F.append((a, b, e))
            F.append((a, e, d))
    V = np.array(V)
    W = np.zeros((len(V), len(BONES)))
    W[:, BI[peso]] = 1
    uv = np.array([[UV[i] for i in f_] for f_ in F])
    return V, np.array(F), uv, np.array(col_), np.array(N), W


def dientes(cab):
    """Dentadura de la malla base (helpers), recortada a lo que se ve; marfil oscurecido hacia el fondo."""
    partes = []
    for g in ("helper-upper-teeth", "helper-lower-teeth"):
        F, _ = grupo_tris(g)
        ids = np.unique(F)
        remap = np.full(len(cab.morph), -1)
        remap[ids] = np.arange(len(ids))
        partes.append((ids, remap[F]))
    V = np.vstack([cab.morph[i] for i, _ in partes])
    F = np.vstack([partes[0][1], partes[1][1] + len(partes[0][0])])
    d = np.vstack([cab.delta_todo["habla"][i] for i, _ in partes])
    y0, y1 = V[:, 1].min(), V[:, 1].max()
    s = 1.0 - 0.65 * smooth(y0 + 0.004, y0 + 0.035, V[:, 1])
    x = V[:, 0]
    s = s * (1 - 0.4 * smooth(0.55, 0.05, np.abs(((x / 0.0078) % 1) - 0.5) * 2))  # separación entre piezas
    color = np.stack([s, s * 0.95, s * 0.85], 1)
    UV = np.tile(np.array((0.75, 0.5)), (len(F), 3, 1))
    W = np.zeros((len(V), len(BONES)))
    W[:, BI["head"]] = 1
    return V, F, UV, color, geo.vnormals(V, F), W, dict(habla=d)


def pestanas(cab):
    """Tarjetas en el borde de cada párpado; siguen el parpadeo."""
    V, F, UV, N, formas = [], [], [], [], []
    male = cab.f["sexo"] == "m"
    pdel = cab.deltas["parpadeo"]
    for i, rim in enumerate(cab.m["parpados"]):
        arriba = i % 2 == 0
        c = cab.ojo["l" if i < 2 else "r"][0]
        L = (0.0092 if arriba else 0.0045) * (0.78 if male else 1.0)
        base = len(V)
        for k, p in enumerate(rim):
            j = int(np.argmin(np.linalg.norm(cab.V - p, axis=1)))
            t = k / (len(rim) - 1)
            fuera = p - c
            fuera /= np.linalg.norm(fuera)
            raiz = p + fuera * 0.0004
            ln = L * (0.45 + 0.55 * math.sin(math.pi * (t * 0.85 + 0.08)))
            d = fuera * 0.55 + np.array((0, -0.75, 0.50 if arriba else -0.35))
            d /= np.linalg.norm(d)
            curva = np.array((0, 0, 0.22 if arriba else -0.12)) * ln
            for s, q in enumerate((raiz, raiz + d * ln * 0.55, raiz + d * ln + curva)):
                V.append(q)
                UV.append((t if c[0] > 0 else 1 - t, 1 - s * 0.5))
                N.append(fuera * 0.4 + (0, -1, 0))
                formas.append(pdel[j])
        for k in range(len(rim) - 1):
            a = base + k * 3
            for s in (0, 1):
                F += [(a + s, a + s + 3, a + s + 4), (a + s, a + s + 4, a + s + 1)]
    V = np.array(V)
    W = np.zeros((len(V), len(BONES)))
    W[:, BI["head"]] = 1
    uv = np.array([[UV[i] for i in f] for f in F])
    return V, np.array(F), uv, np.array(N), W, dict(parpadeo=np.array(formas))


def pintar_cara(cab, rng):
    cid, f, m = cab.id, cab.f, cab.m
    # piel
    malla = geo.Mesh(cid, cab.V, cab.F, cab.UV, cab.W, {}, {})
    esferas = [geo.Mesh("ojo", *globo_ocular(c, r, c + (0, -1, 0), "head")[:3], None) for c, r in cab.ojo.values()]
    tex.vertex_ao([malla] + esferas, rays=24, dist=0.035)
    ao = np.clip(malla.A["ao"] * 1.08, 0, 1)
    L = caras_piel.Lienzo(cab.V, cab.F, cab.UV, cab.N, ao, cab.bvh)
    m["tris_boca"], m["tris_cuencas"] = np.array(cab.isl[1]), np.concatenate(cab.isl[2:4])
    albedo, normal, rugo = caras_piel.pintar(L, m, f, rng)
    guardar(f"{cid}_piel", albedo)
    guardar(f"{cid}_normal", normal, normal=True)
    guardar(f"{cid}_rugo", rugo)
    guardar(f"{cid}_ojos", caras_piel.ojo(f["ojos"], seed=len(cid)))


def construir_cara(cid, pintar=True):
    t0 = time.time()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    cab = Cabeza(cid)
    f, m = cab.f, cab.m
    rng = np.random.default_rng(len(cid) * 13 + ord(cid[0]))

    if pintar:
        pintar_cara(cab, rng)

    # geometría: se conserva ojos, boca, nariz y orejas
    V = cab.V
    w = np.ones(len(V))
    for c, r, k in ((m["ojo_l"], 0.024, 14), (m["ojo_r"], 0.024, 14), (m["boca"], 0.030, 7), (m["nariz"], 0.022, 6),
                    (m["oreja_l"], 0.032, 2.5), (m["oreja_l"] * (-1, 1, 1), 0.032, 2.5), (m["menton"], 0.03, 2)):
        w += k * np.exp(-((np.linalg.norm(V - c, axis=1) / r) ** 4))
    w[np.unique(cab.F[np.concatenate(cab.isl[1:4])])] *= 0.12  # bolsa de la boca y cuencas
    w *= 0.35 + 0.65 * smooth(0.03, -0.02, V[:, 2] - m["linea_pelo"](V) - 0.02)
    mov = sum(np.linalg.norm(d, axis=1) for d in cab.deltas.values())
    w *= 1 + np.clip(mov / 0.004, 0, 3)
    principal = np.zeros(len(V), bool)
    principal[cab.F[cab.isl[0]]] = True
    bolsa = np.zeros(len(V), bool)
    bolsa[cab.F[np.concatenate(cab.isl[1:4])]] = True
    for c in (m["ojo_l"], m["ojo_r"]):  # borde del párpado entero: si se decima, el parpadeo queda dentado
        w[(principal & bolsa) & (np.linalg.norm(V - c, axis=1) < 0.03)] = 1e6
    # del cuello para abajo queda solo el cuello: los hombros asomarían entre la ropa
    # y ese cuello baja hasta adentro de la ropa, afinándose como un tapón: ni hueco en la nuca ni piel atravesando el escote
    zn = cab.ref["head"][2]
    frente = V[(np.abs(V[:, 0]) < 0.02) & (V[:, 2] < zn - 0.01)]
    eje = np.zeros(len(V))
    for z0 in np.arange(zn - 0.20, zn + 0.01, 0.01):  # el cuello va inclinado: su centro, altura por altura
        cerca = frente[np.abs(frente[:, 2] - z0) < 0.012]
        if len(cerca) > 3:
            eje[np.abs(V[:, 2] - z0) <= 0.0051] = (cerca[:, 1].min() + cerca[:, 1].max()) / 2
    bajo = V[:, 2] < zn - 0.012
    eje[bajo & (eje == 0)] = np.median(eje[bajo & (eje != 0)]) if (bajo & (eje != 0)).any() else 0.0
    radio = np.hypot(V[:, 0], V[:, 1] - eje)
    sobra = bajo & ((V[:, 2] < zn - 0.115) | (radio > 0.135) | (np.abs(V[:, 0]) > 0.105))
    tapa = bajo & ~sobra
    cabe = 0.061 - 0.020 * smooth(zn - 0.04, zn - 0.10, V[:, 2])  # radio que entra en cualquier cuello de camisa
    k = np.where(tapa, np.minimum(1.0, cabe / np.maximum(radio, 1e-6)), 1.0)
    k = 1 + (k - 1) * smooth(zn - 0.012, zn - 0.040, V[:, 2])
    V[tapa, 0] *= k[tapa]
    V[tapa, 1] = eje[tapa] + (V[tapa, 1] - eje[tapa]) * k[tapa]
    queda = ~sobra[cab.F].any(1)
    F, UV = reducir(V, cab.F[queda], cab.UV[queda], TRIS_CABEZA, w)
    usa = np.unique(F)
    remap = np.full(len(V), -1)
    remap[usa] = np.arange(len(usa))
    piel = objeto(cid, V[usa], remap[F], UV, cab.W[usa], cab.N[usa], "piel",
                  formas={n: d[usa] for n, d in cab.deltas.items()})

    partes = [piel]
    for s, (c, r) in cab.ojo.items():
        # miran a quien está a 1,3 m: convergen apenas
        mira = np.array((0.0, c[1] - 1.3, c[2]))
        ev, ef, euv, ec, en, ew = globo_ocular(c, r, mira, "head")
        partes.append(objeto(f"ojo_{s}", ev, ef, euv, ew, en, "ojos", color=ec ** 1.8))
    dv, df, duv, dc, dn, dw, dforma = dientes(cab)
    partes.append(objeto("dientes", dv, df, duv, dw, dn, "ojos", color=dc, formas=dforma))
    pv, pf, puv, pn, pw, pforma = pestanas(cab)
    partes.append(objeto("pestanas", pv, pf, puv, pw, pn, "pestanas", formas=pforma))
    os.makedirs(OUT, exist_ok=True)
    tris = exportar(f"{OUT}/{cid}.glb", partes)
    print(f"{cid}: {tris} tris (piel {len(F)}, ojos+dientes+pestañas {tris - len(F)}), {time.time() - t0:.0f}s")
    return cab


# ---------- pelo: una malla, una forma por cada otra cara ----------
def atar(P, base, otra):
    """Lleva puntos pegados a la cabeza `base` a la cabeza `otra` (triángulo más cercano + desplazamiento)."""
    out = np.zeros_like(P)
    for i, p in enumerate(P):
        loc, _, f, _ = base.bvh.find_nearest(Vector(p))
        a, b, c = base.ids[base.F[f]]
        A, B, C = base.V[base.F[f]]
        v0, v1, v2 = B - A, C - A, np.array(loc) - A
        d00, d01, d11, d20, d21 = v0 @ v0, v0 @ v1, v1 @ v1, v2 @ v0, v2 @ v1
        den = d00 * d11 - d01 * d01 or 1e-12
        w1, w2 = (d11 * d20 - d01 * d21) / den, (d00 * d21 - d01 * d20) / den
        # índice MakeHuman -> vértice de la otra cabeza
        ja, jb, jc = (otra.idx[v] for v in (a, b, c))
        q = (1 - w1 - w2) * otra.V[ja] + w1 * otra.V[jb] + w2 * otra.V[jc]
        out[i] = q + (p - np.array(loc))
    # Un mechón suelto, lejos de la cabeza, no puede seguir a un triángulo: el vecino sigue a otro y la hebra se quiebra.
    # Va con el corrimiento promedio de toda la zona, más promedio cuanto más lejos.
    from scipy.spatial import cKDTree
    usa = np.unique(base.F)
    lejos, _ = cKDTree(base.V[usa]).query(P)
    corre = np.array([otra.V[otra.idx[int(base.ids[v])]] - base.V[v] for v in usa])
    d, j = cKDTree(base.V[usa]).query(P, k=160)
    w = np.exp(-((d - d[:, :1]) / (0.02 + lejos[:, None])) ** 2)
    suave = (corre[j] * w[..., None]).sum(1) / w.sum(1)[:, None]
    t = np.clip((lejos - 0.012) / 0.02, 0, 1)[:, None]
    return out * (1 - t) + (P + suave) * t


def indices(base, c):
    """c.idx: vértice de MakeHuman -> vértice de la cara `c`."""
    base.idx = {int(v): i for i, v in enumerate(base.ids)}
    c.idx = {int(v): i for i, v in enumerate(c.ids)}
    for v in base.ids:  # vértices que esa cabeza no tiene (borde del cuello)
        if int(v) not in c.idx:
            c.idx[int(v)] = int(np.argmin(np.linalg.norm(c.V - base.V[base.idx[int(v)]], axis=1)))


def construir_pelo(pid, cabezas):
    t0 = time.time()
    bpy.ops.wm.read_factory_settings(use_empty=True)
    fn, duena = caras_pelo.PEINADOS[pid]
    base = cabezas[duena]
    V, F, UV, C, N = fn(base)
    for c in cabezas.values():
        indices(base, c)
    ref_neck = referencia()["head"][2]
    W = np.zeros((len(V), len(BONES)))
    h = smooth(ref_neck - 0.16, ref_neck - 0.02, V[:, 2])
    if pid.startswith("barba"):
        h = np.ones(len(V))
    W[:, BI["head"]] = h
    W[:, BI["chest"]] = 1 - h
    formas = {f"cara_{cid}": atar(V, base, c) - V for cid, c in cabezas.items() if cid != duena}
    UV = np.stack([UV[..., 0], 1 - UV[..., 1]], -1)  # el atlas tiene la raíz arriba
    if pid.startswith("barba"):
        habla = np.zeros_like(V)
        for i, p in enumerate(V):
            loc, _, fi, _ = base.bvh.find_nearest(Vector(p))
            tri = base.F[fi]
            d = 1 / (np.linalg.norm(base.V[tri] - np.array(loc), axis=1) + 1e-4)
            habla[i] = (d[:, None] * base.deltas["habla"][tri]).sum(0) / d.sum()
        formas["habla"] = habla
    ob = objeto(pid, V, F, UV, W, N, "barba" if pid.startswith("barba") else "pelo", color=C, formas=formas,
                alto=V[:, 2] - base.m["ojo_l"][2])
    tris = exportar(f"{OUT}/{pid}.glb", [ob], normales=False)
    print(f"{pid}: {tris} tris, {time.time() - t0:.0f}s")
    assert tris <= TRIS_PELO, pid


def busto(cab):
    """Solo para la escena de prueba: torso con camisa oscura, cortado del mismo morph (no es parte de la biblioteca)."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    V = cab.morph
    F, T = grupo_tris("body")
    j = referencia()["head"][2]
    usa = ((V[F][:, :, 2] > j - 0.47) & (np.abs(V[F][:, :, 0]) < 0.42)).all(1)
    F = F[usa]
    ids = np.unique(F)
    remap = np.full(len(V), -1)
    remap[ids] = np.arange(len(ids))
    m = geo.Mesh("busto", V[ids], remap[F], T[usa], np.zeros((len(ids), len(BONES))), {})
    cz = cab.m["menton"][2]

    def cuello(P):
        x = np.abs(P[:, 0])
        borde = cz - 0.052 - 0.045 * np.clip(1 - x / 0.06, 0, 1) * (P[:, 1] < cab.centro[1]) \
            + 0.030 * smooth(-0.02, 0.05, P[:, 1] - cab.centro[1])
        return np.where(x < 0.11, P[:, 2] - borde, P[:, 2] - (cz - 0.03))
    m.clip(cuello(m.V))
    m.relax(12, 0.6)
    m.offset(0.016)
    m.hem(0.008, 0.004)
    m.W = np.zeros((len(m.V), len(BONES)))
    m.W[:, BI["chest"]] = 1
    ob = objeto("busto", m.V, m.F, m.UV, m.W, m.normals(), "tela")
    exportar(f"{OUT}/_busto_{cab.id}.glb", [ob])


if __name__ == "__main__":
    pintar = "--sin-piel" not in sys.argv  # para iterar mallas y pelo sin repintar (lo lento)
    pedidas = [a for a in sys.argv[1:] if not a.startswith("--")]  # ids de caras o peinados; sin nada, todo
    if not pedidas:
        guardar("pelo_atlas", caras_piel.atlas_pelo(), abajo_primero=False)
        guardar("pestanas_atlas", caras_piel.atlas_pestanas(), abajo_primero=False)
    quiere = lambda i: not pedidas or i in pedidas
    cabezas = {}
    for cid in CARAS:
        cabezas[cid] = construir_cara(cid, pintar) if quiere(cid) else Cabeza(cid)
    if "--bustos" in sys.argv:
        for cid in filter(quiere, cabezas):
            busto(cabezas[cid])
    for pid in filter(quiere, caras_pelo.PEINADOS):
        construir_pelo(pid, cabezas)
