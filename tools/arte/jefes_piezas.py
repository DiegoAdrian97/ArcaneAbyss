#!/usr/bin/env python
"""Piezas de jefes -> assets/models/bosses/: piezas.glb (quietas) y ala/brazo/fauces/costilla.glb (huesos y clips).

    /home/claude/bl/bin/python tools/arte/jefes_piezas.py

Superficies por nombre: armadura, brillo, membrana, piel, colmillo (el juego pone el material) o del mundo.
Medidas: las de armadura y crecimientos son en alturas de jefe (h=1); las demás, en metros.
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "lib"))
import org  # noqa: E402
from org import V, TAU, aB  # noqa: E402
import bpy  # noqa: E402
from mathutils import Matrix, Quaternion  # noqa: E402

CARPETA = os.path.join(org.RAIZ, "assets/models/bosses")


def T(x=0.0, y=0.0, z=0.0):
    return Matrix.Translation((x, y, z))


def RZ(a):
    return Matrix.Rotation(a, 4, "Z")


def RX(a):
    return Matrix.Rotation(a, 4, "X")


def RY(a):
    return Matrix.Rotation(a, 4, "Y")


def E(sx, sy, sz):
    return Matrix.Diagonal((sx, sy, sz, 1))


def bez(a, b, c, d, n=10):
    a, b, c, d = V(*a), V(*b), V(*c), V(*d)
    return [a * (1 - t) ** 3 + b * 3 * t * (1 - t) ** 2 + c * 3 * t * t * (1 - t) + d * t ** 3 for t in (i / n for i in range(n + 1))]


def punta(a, b, r, mat, lados=5, curva=.15, tramos=4):
    a, b = V(*a), V(*b)
    d = b - a
    lado = d.orthogonal().normalized()
    return org.tubo([a, a + d * .5 + lado * d.length * curva, b], lambda t: r * (1 - t), lados=lados, tramos=tramos, mat=mat)


def chapa(puntos, mat, grosor, comba, bisel, semilla=0):
    """Placa labrada: contorno XY, abombada hacia -Z, con espesor."""
    mx = max(abs(x) for x, _ in puntos) or 1
    pts = []
    for x, y in puntos:
        z = comba * (x / mx) ** 2
        pts += [(x, y, z), (x * .94, y, z + grosor), (x * .55, y * .9, z - comba * .45)]
    pts.append((0, 0, -comba * .8))
    return org.casco(pts, mat=mat, bisel=bisel, semilla=semilla, ruido=bisel * .3)


def gema(semilla, mat="brillo"):
    """Cristal de radio 1 y alto 2 centrado, con dos hijas."""
    rng = random.Random(semilla)
    pts = [(.08, 1.0, -.05), (-.1, -1.0, .06)]
    for i in range(6):
        a = TAU * i / 6 + rng.uniform(-.2, .2)
        r = rng.uniform(.75, 1.05)
        pts += [(math.cos(a) * r, rng.uniform(.3, .55), math.sin(a) * r),
                (math.cos(a) * r * .9, -rng.uniform(.35, .55), math.sin(a) * r * .9)]
    s = org.casco(pts, mat=mat, bisel=.06)
    for k, (dx, dz, ang) in enumerate(((.75, .2, -.45), (-.6, -.5, .6))):
        s.suma(org.casco([(p[0] * .42, p[1] * .45, p[2] * .42) for p in pts], mat=mat, bisel=.02).mover(T(dx, -.35, dz) @ RZ(ang)))
    s.ajustar((-1, -1, -1), (1, 1, 1))
    return s


# ------------------------------------------------------------ armadura y cuernos (h = 1, lado derecho)

def hombrera():
    s = org.Malla()
    for i, (y, r) in enumerate(((0.0, .125), (.028, .1), (.052, .07))):
        arco = []
        for k in range(9):
            a = math.pi * (.08 + .84 * k / 8)
            arco.append(V(math.cos(a) * r + .012 * i, y + math.sin(a) * r * .38 - .02, math.sin(a * 2) * .012))
        for dz in (-.055, .055):
            pass
        s.suma(org.casco([p + V(0, 0, dz) for p in arco for dz in (-r * .72, r * .72)]
                         + [V(.012 * i, y + r * .5, 0), V(.012 * i, y - .028, -r * .5), V(.012 * i, y - .028, r * .5)],
                         mat="armadura", bisel=.006, ruido=.003, semilla=i))
    s.suma(punta((.045, .05, 0), (.13, .16, .015), .03, "armadura", lados=6, curva=.22, tramos=5))
    s.suma(punta((-.01, .065, -.035), (.02, .125, -.05), .016, "armadura"))
    for k in range(3):
        s.suma(org.bulto(.009, 1, .1, k, mat="armadura").mover(T(-.05 + .05 * k, .02, -.093)))
    return s


def peto():
    s = chapa([(-.075, .085), (0, .07), (.082, .09), (.155, .045), (.11, -.02), (.085, -.085), (0, -.1), (-.09, -.078), (-.108, -.015), (-.145, .05)],
              "armadura", .03, .035, .006, 2)
    s.suma(org.tubo([V(0, .07, -.035), V(.004, -.01, -.047), V(0, -.095, -.026)], lambda t: .01 - .004 * t, lados=5, tramos=6, mat="armadura", punta=False))
    for x in (-1, 1):
        s.suma(org.tubo([V(x * .02, .035, -.034), V(x * .07, .02, -.024), V(x * .11, .045, -.004)], lambda t: .007 * (1 - .6 * t),
                        lados=4, tramos=5, mat="armadura", punta=False))
        for k in range(3):
            s.suma(org.bulto(.008, 1, .1, k, mat="armadura").mover(T(x * (.03 + .03 * k), -.06 + .008 * k, -.026 + .006 * k)))
    return s


def yelmo():
    s = org.casco([(math.cos(a) * r * (1.0 if i % 2 else .93), y, math.sin(a) * r * 1.08)
                   for y, r in ((-.045, .082), (-.005, .08), (.028, .058), (.045, .032)) for i, a in enumerate(TAU * k / 10 for k in range(10))],
                  mat="armadura", bisel=.006, ruido=.002, semilla=4)
    s.suma(org.hoja([(.02, -.05, .045), (.055, -.035, .025), (.085, -.02, -.002), (.11, -.045, -.045)], .006, mat="armadura").mover(RY(math.pi / 2)))
    for x in (-1, 1):
        s.suma(punta((x * .06, .01, -.03), (x * .12, .055, -.05), .018, "armadura"))
    s.suma(org.tubo([V(-.07, -.012, -.055), V(0, -.028, -.09), V(.07, -.012, -.055)], lambda t: .009, lados=4, tramos=8, mat="armadura", punta=False))
    return s


def cuerno():
    a = bez((0, 0, 0), (.07, .0, .01), (.15, .03, .0), (.14, .12, -.03), 8)
    s = org.tubo(a, lambda t: .042 - .018 * t, lados=9, tramos=14, mat="armadura", nudos=.11, frec=40, punta=False, semilla=1)
    s.suma(org.tubo(bez((.14, .12, -.03), (.132, .18, -.055), (.11, .22, -.09), (.075, .24, -.14), 6),
                    lambda t: .024 * (1 - t), lados=8, tramos=10, mat="brillo", nudos=.07, frec=30, semilla=2))
    s.suma(punta((.075, .015, .0), (.12, -.04, -.02), .016, "armadura"))
    s.suma(punta((.125, .06, -.02), (.19, .075, -.02), .012, "armadura"))
    return s


# ------------------------------------------------------------ escenario (metros)

def piedra_labrada(y0, y1, r0, r1, semilla, lados=9, mat="piedra_rustica", dx=0.0):
    rng = random.Random(semilla)
    pts = []
    for k in range(4):
        t = k / 3
        for i in range(lados):
            a = TAU * i / lados + semilla + rng.uniform(-.1, .1)
            r = (r0 + (r1 - r0) * t) * rng.uniform(.88, 1.1)
            pts.append((math.cos(a) * r + dx * t, y0 + (y1 - y0) * t + (rng.uniform(-.05, .05) if 0 < k < 3 else 0), math.sin(a) * r))
    return org.casco(pts, mat=mat, bisel=min(r0, .12) * .28, semilla=semilla)


def pilar_cobertura():
    s = piedra_labrada(0, .45, 1.0, .9, 1, 11)
    s.suma(piedra_labrada(.42, 1.55, .84, .72, 2, 9, dx=.04))
    s.suma(piedra_labrada(1.52, 2.4, .72, .62, 3, 8, dx=-.05))
    s.suma(piedra_labrada(2.36, 3.1, .48, .08, 4, 6, dx=.2))
    s.suma(piedra_labrada(2.3, 2.75, .2, .05, 8, 5, dx=-.25).mover(T(-.42, 0, .1)))
    s.suma(org.bulto(.42, 1, .3, 7, (1.1, .9, 1), mat="piedra_rustica").mover(T(-.78, .34, .25)))
    for k in range(4):
        s.suma(org.bulto(.17, 1, .3, k + 9, (1.2, .7, 1), mat="piedra_rustica").mover(T(math.cos(k * 1.7) * 1.05, .08, math.sin(k * 1.7) * 1.05)))
    return s


def palanca():
    s = piedra_labrada(0, .35, .56, .45, 5)
    s.suma(piedra_labrada(.3, .46, .2, .14, 6, 6, "hierro"))
    s.suma(org.tubo([V(.02, .3, 0), V(.27, .86, 0), V(.53, 1.42, 0)], lambda t: .062 + .03 * math.exp(-((t - .92) / .05) ** 2),
                    lados=8, tramos=14, mat="hierro", punta=False))
    for z in (-.13, .13):
        s.suma(chapa([(-.12, .15), (.12, .15), (.17, -.12), (-.17, -.12)], "hierro", .03, .0, .012, 1).mover(T(.03, .48, z)))
    for x, z, a in ((-.05, .11, .5), (.05, -.11, -.4)):
        s.suma(punta((.5 + x, 1.35, z), (.62 + x * 3, 1.62, z * 1.6), .035, "hierro"))
    s.suma(gema(3).mover(T(.57, 1.52, 0) @ RZ(-.45) @ E(.17, .22, .17)))
    return s


def brasero(llama=True):
    s = org.tubo([V(0, .06, 0), V(0, .45, 0), V(0, .92, 0)], lambda t: .15 + .2 * (2 * t - 1) ** 2, lados=10, tramos=8, mat="hierro", punta=False, nudos=.05, frec=40)
    perfil = ((.88, .3), (1.04, .5), (1.24, .64), (1.33, .66), (1.33, .57), (1.16, .4), (1.1, .02))
    n = 14
    cuenco = org.Malla()
    aros = [[cuenco.punto((math.cos(TAU * i / n) * r * (1 + .05 * math.sin(i * 2.6)), y + .025 * math.sin(i * 1.9) * (r > .6), math.sin(TAU * i / n) * r))
             for i in range(n)] for y, r in perfil]
    for k in range(len(perfil) - 1):
        for i in range(n):
            j = (i + 1) % n
            cuenco.cara((aros[k][i], aros[k][j], aros[k + 1][j], aros[k + 1][i]), "hierro")
    cuenco.cara(aros[0], "hierro")
    cuenco.cara(aros[-1][::-1], "hierro")
    s.suma(org.orientar(cuenco))
    for k in range(5):
        a = TAU * k / 5 + .3
        c, q = math.cos(a), math.sin(a)
        s.suma(org.tubo([V(c * .5, .02, q * .5), V(c * .28, .3, q * .28), V(c * .2, .72, q * .2), V(c * .52, 1.06, q * .52)],
                        lambda t: .038 - .012 * t, lados=5, tramos=10, mat="hierro", punta=False))
        s.suma(punta((c * .62, 1.3, q * .62), (c * .78, 1.56 + .07 * (k % 2), q * .78), .04, "hierro"))
    if llama:
        for k, (x, z, h, r) in enumerate(((0, 0, 1.15, .32), (.2, .1, .7, .18), (-.19, .06, .55, .16), (.02, -.21, .62, .15))):
            s.suma(punta((x, 1.18, z), (x * .5 + .06 * math.sin(k * 3), 1.18 + h, z * .5), r, "brillo", lados=7, curva=.22, tramos=7))
    return s


def llama():
    s = punta((0, -.55, 0), (.05, .62, -.02), .36, "brillo", lados=8, curva=.14, tramos=8)
    for k in range(3):
        a = TAU * k / 3 + .7
        s.suma(punta((math.cos(a) * .2, -.45, math.sin(a) * .2), (math.cos(a) * .3, .1 + .12 * k, math.sin(a) * .3), .15, "brillo", lados=6, curva=.3, tramos=5))
    return s


def pilar_flojo():
    s = piedra_labrada(0, .4, .66, .55, 11, 10)
    s.suma(piedra_labrada(.37, 1.7, .52, .48, 12, 8, dx=-.08))
    s.suma(piedra_labrada(1.68, 2.6, .47, .46, 13, 8, dx=-.14).mover(T(-.07, 0, .03)))
    s.suma(piedra_labrada(2.57, 3.5, .49, .45, 14, 8, dx=-.1).mover(T(-.18, 0, -.02)))
    s.suma(piedra_labrada(3.47, 3.92, .72, .6, 15, 9, dx=-.04).mover(T(-.27, 0, 0)))
    s.suma(gema(5).mover(T(-.06, 1.2, -.52) @ E(.15, .36, .12)))
    return s


def peana():
    s = piedra_labrada(0, .28, .64, .56, 21, 10)
    s.suma(piedra_labrada(.25, .52, .47, .34, 22, 8))
    for k in range(4):
        a = TAU * k / 4 + .4
        s.suma(punta((math.cos(a) * .42, .3, math.sin(a) * .42), (math.cos(a) * .52, .95 + .12 * (k % 2), math.sin(a) * .52), .1, "piedra_rustica", curva=-.2))
    s.suma(gema(1).mover(T(0, 1.35, 0) @ E(.45, .85, .45)))
    return s


def pieza_prisma(mat_):
    """Cristal grande del coloso: caja x±.5 y±1.5 z±.5."""
    s = gema(7, mat_)
    s.suma(gema(8, mat_).mover(T(.55, -.45, .25) @ RZ(-.35) @ E(.45, .55, .45)))
    s.ajustar((-.5, -1.5, -.5), (.5, 1.5, .5))
    return s


def placa_prisma():
    s = org.casco([(-.55, -.62, -.08), (.52, -.65, -.1), (.55, -.05, -.14), (.08, .65, -.07), (-.34, .34, -.13), (-.55, -.1, -.09),
                   (-.45, -.52, .14), (.42, -.55, .15), (.4, -.02, .2), (.06, .48, .12), (-.3, .22, .18), (0, -.1, -.2), (.05, -.1, .2)],
                  mat="brillo", bisel=.035, semilla=9, ruido=.02)
    for x, y, a in ((-.3, -.3, .5), (.27, -.12, -.4), (.02, .22, .1)):
        s.suma(gema(int(abs(x) * 10) + 2).mover(T(x, y, -.13) @ RZ(a) @ RX(-.5) @ E(.09, .24, .07)))
    s.ajustar((-.55, -.65, -.2), (.55, .65, .2))
    return s


# ------------------------------------------------------------ Devorador (mismos puntos de control de antes)

def tubo_bez(pts, r0, r1, lados=9, tramos=18, mat="piel", semilla=0):
    return org.tubo(bez(*pts), lambda t: (r0 + (r1 - r0) * t) if not (r1 < .02 and t >= .999) else 0, lados=lados, tramos=tramos,
                    mat=mat, nudos=.17, frec=34, semilla=semilla)


def con_espinas(s, pts, r0, n, largo, semilla=0):
    camino = bez(*pts, n=20)
    rng = random.Random(semilla)
    for k in range(n):
        i = 2 + k * 16 // n
        p, d = camino[i], (camino[i + 1] - camino[i - 1]).normalized()
        fuera = d.orthogonal().normalized()
        fuera.rotate(Quaternion(d, rng.uniform(0, TAU)))
        sp = punta(p + fuera * r0 * .5, p + fuera * (r0 + largo) - d * largo * .4, r0 * .34, "piel", lados=4, tramos=3)
        sp.uv = [[(u, i / 20) for u, _ in uv] if uv else None for uv in sp.uv]
        s.suma(sp)
    return s


def devorador():
    out = {}
    out["corazon"] = org.bulto(1.0, 3, .15, 31, mat="piel", frec=2.6)
    org.uv_cilindro(out["corazon"])
    for nombre, pts, r0, r1, esp in (
            ("cola", [(0, 2.6, .5), (0, 1.9, 1.0), (0, 1.0, .7), (.3, .25, 1.3)], .5, .01, 8),
            ("lomo", [(0, 1.9, .9), (0, 3.2, .9), (0, 3.9, .45), (0, 4.2, -.2)], .42, .2, 9),
            ("brazo_dev", [(0, 0, 0), (1.2, .35, .1), (1.75, -.9, -.4), (1.45, -2.0, -1.2)], .36, .14, 6),
            ("garra", [(0, 0, 0), (.05, -.35, -.3), (-.1, -.7, -.35), (-.35, -.9, -.2)], .12, .005, 0),
            ("zarcillo", [(0, 0, 0), (.9, -.4, .5), (1.3, -1.3, .3), (1.0, -2.0, -.3)], .24, .01, 4),
            ("cuerno_dev", [(0, 0, 0), (.65, .3, .1), (.95, 1.0, -.15), (.6, 1.55, -.55)], .2, .005, 3)):
        s = tubo_bez(pts, r0, r1, lados=10 if r0 > .3 else 8, tramos=22 if r0 > .2 else 14)
        out[nombre] = con_espinas(s, pts, r0, esp, r0 * .75, len(nombre)) if esp else s
    c = org.bulto(1.0, 3, .1, 41, (1, 1, 1), mat="piel")
    for v in c.v:  # cráneo: hocico hacia -Z, cuencas y ceja
        if v.z < 0:
            v.z *= 1.18
            v.x *= 1 + .25 * v.z
        for x in (-.46, .46):
            d = math.dist((v.x, v.y, v.z), (x, .5, -.86))
            if d < .45:
                v *= 1 - .35 * (1 - d / .45)
    org.uv_cilindro(c)
    for x in (-1, 1):
        c.suma(punta((x * .55, .55, -.55), (x * 1.25, 1.1, .1), .2, "piel", lados=6))
        c.suma(punta((x * .8, -.1, -.35), (x * 1.35, -.15, .2), .15, "piel"))
    out["craneo_dev"] = c
    out["ojo"] = org.casco([(1, 0, 0), (-1, .15, 0), (0, 1, 0), (0, -.8, 0), (0, 0, 1), (.1, 0, -1), (.6, .5, -.6), (-.6, -.4, -.6)], mat="brillo", bisel=.08)
    out["astilla"] = org.casco([(.1, 1.0, 0), (-.15, -.7, .05), (.38, .1, 0), (0, -.1, .25), (-.3, .2, 0), (.05, 0, -.22), (.26, .48, .08),
                                (-.2, -.3, -.1), (.2, -.3, .12)], mat="piel", bisel=.02)
    org.uv_cilindro(out["astilla"])
    out["colmillo"] = org.tubo([V(0, -.21, 0), V(.015, .02, -.045), V(0, .21, -.02)], lambda t: .07 * (1 - t), lados=6, tramos=6, mat="brillo")
    out["plataforma"] = piedra_labrada(-.275, .12, 1.55, 1.75, 31, 14)
    out["plataforma"].suma(piedra_labrada(.1, .275, 1.85, 1.8, 32, 16))
    return out


# ------------------------------------------------------------ piezas con huesos

def rig(nombre, huesos, partes, clips, archivo):
    """huesos: [(nombre, cabeza, cola, padre)]; partes: [(Malla, pesos(punto)->{hueso: w})];
    clips: {nombre: {hueso: [(segundo, eje, radianes)]}} con ejes de Godot."""
    org.reset()
    arm = bpy.data.armatures.new(nombre + "_esq")
    esq = bpy.data.objects.new("esqueleto", arm)
    bpy.context.scene.collection.objects.link(esq)
    bpy.context.view_layer.objects.active = esq
    bpy.ops.object.mode_set(mode="EDIT")
    for n, a, b, padre in huesos:
        h = arm.edit_bones.new(n)
        h.head, h.tail = aB(V(*a)), aB(V(*b))
        if padre:
            h.parent = arm.edit_bones[padre]
    bpy.ops.object.mode_set(mode="OBJECT")
    todo, pesos = org.Malla(), []
    for malla, f in partes:
        for p in malla.v:
            w = {k: v for k, v in f(p).items() if v > 1e-3}
            total = sum(w.values())
            assert total > 0 and len(w) <= 4, (nombre, w)
            pesos.append({k: v / total for k, v in w.items()})
        todo.suma(malla)
    ob = org.objeto(nombre, todo, liso=50, padre=esq)
    grupos = {n: ob.vertex_groups.new(name=n) for n, *_ in huesos}
    for i, w in enumerate(pesos):
        assert abs(sum(w.values()) - 1) < 1e-6
        for k, v in w.items():
            grupos[k].add([i], v, "REPLACE")
    ob.modifiers.new("esq", "ARMATURE").object = esq
    fps = 30
    bpy.context.scene.render.fps = fps
    esq.animation_data_create()
    for clip, pistas in clips.items():
        acc = bpy.data.actions.new(clip)
        esq.animation_data.action = acc
        for pb in esq.pose.bones:
            pb.rotation_mode = "QUATERNION"
            pb.rotation_quaternion = (1, 0, 0, 0)
        for hueso, claves in pistas.items():
            pb = esq.pose.bones[hueso]
            rest = arm.bones[hueso].matrix_local.to_quaternion()
            for seg, eje, ang in claves:
                q = rest.inverted() @ Quaternion(aB(V(*eje)), ang) @ rest
                pb.rotation_quaternion = q
                pb.keyframe_insert("rotation_quaternion", frame=round(seg * fps))
        pista = esq.animation_data.nla_tracks.new()
        pista.name = clip
        pista.strips.new(clip, 0, acc)
        esq.animation_data.action = None
    org.exportar(os.path.join(CARPETA, archivo), animado=True)
    print(f"{archivo}: {todo.tris()} triángulos, {len(huesos)} huesos, clips {list(clips)}")
    return todo.tris()


def mezcla(p, cadena):
    """Pesos a lo largo de una cadena [(hueso, punto de arranque)]: transición corta en cada articulación."""
    mejor, dist = 0, 1e9
    for i in range(len(cadena) - 1):
        a, b = V(*cadena[i][1]), V(*cadena[i + 1][1])
        ab = b - a
        t = max(0, min(1, (p - a).dot(ab) / ab.length_squared))
        d = (p - a - ab * t).length
        if d < dist:
            mejor, dist, tm = i, d, t
    w = {cadena[mejor][0]: 1.0}
    if tm < .2 and mejor > 0:
        k = .5 * (1 - tm / .2)
        w = {cadena[mejor][0]: 1 - k, cadena[mejor - 1][0]: k}
    elif tm > .8 and mejor < len(cadena) - 2:
        k = .5 * (tm - .8) / .2
        w = {cadena[mejor][0]: 1 - k, cadena[mejor + 1][0]: k}
    return w


def ala():
    hombro, codo, muneca = V(0, 0, 0), V(.2, .26, .05), V(.4, .4, .07)
    puntas = [V(.55, .75, .05), V(1.0, .45, .12), V(.9, -.05, .12), V(.6, -.45, .08), V(.1, -.3, 0)]
    huesos = [("brazo", hombro, codo, None), ("antebrazo", codo, muneca, "brazo")]
    huesos += [(f"dedo{i}", muneca, puntas[i], "antebrazo") for i in range(4)]
    huesos.append(("anca", hombro, puntas[4], "brazo"))
    partes = []
    cad = [("brazo", hombro), ("antebrazo", codo), ("dedo0", muneca)]
    hueso_ = org.tubo([hombro, V(.09, .16, .02), codo, V(.3, .35, .065), muneca], lambda t: .045 - .02 * t + .012 * math.exp(-((t - .5) / .07) ** 2),
                      lados=7, tramos=14, mat="armadura", punta=False)
    partes.append((hueso_, lambda p: mezcla(p, cad) if (p - muneca).length > .05 else {"antebrazo": 1}))
    partes.append((punta(muneca, muneca + V(.02, .17, -.05), .028, "armadura", curva=.25), lambda p: {"antebrazo": 1}))
    for i in range(4):
        fin = puntas[i]
        medio = muneca.lerp(fin, .55) + V(0, .02, .05)
        dedo = org.tubo([muneca, medio, fin], lambda t: (.022 - .018 * t), lados=5, tramos=10, mat="armadura", punta=False, nudos=.14, frec=22)
        dedo.suma(punta(fin, fin + (fin - medio) * .2 + V(0, -.04, 0), .008, "armadura", lados=4, tramos=2))
        partes.append((dedo, lambda p, i=i: {f"dedo{i}": 1.0}))
    nombres = ["dedo0", "dedo1", "dedo2", "dedo3", "anca"]
    nr, na = 7, 5
    for i in range(4):
        a, b = puntas[i], puntas[i + 1]
        origen = muneca if i < 3 else hombro.lerp(codo, .6)
        m = org.Malla()
        pesos = []
        for capa, dz in ((0, -.004), (1, .004)):
            g = []
            for r in range(nr + 1):
                t = r / nr
                fila = []
                for c in range(na + 1):
                    u = c / na
                    borde = a.lerp(b, u).lerp(origen, .3 * math.sin(math.pi * u))
                    org_ = origen if i < 3 else muneca.lerp(hombro, u)
                    p = org_.lerp(borde, t)
                    p.z += .035 * math.sin(math.pi * u) * t + dz
                    fila.append(m.punto(p))
                    k = min(1, t * 1.6)
                    w = {nombres[i]: k * (1 - u), nombres[i + 1]: k * u}
                    base = "antebrazo" if i < 3 else None
                    if base:
                        w[base] = 1 - k
                    else:
                        w["brazo"] = (1 - k) * (.5 + .5 * u)
                        w["antebrazo"] = (1 - k) * (.5 - .5 * u)
                    pesos.append(w)
                g.append(fila)
            for r in range(nr):
                for c in range(na):
                    q = (g[r][c], g[r + 1][c], g[r + 1][c + 1], g[r][c + 1])
                    q = q if capa == 0 else q[::-1]
                    if len({tuple(round(x, 5) for x in m.v[k]) for k in q}) < 3:
                        continue
                    m.cara(q, "membrana")
        it = iter(pesos)
        tabla = {id(p): next(it) for p in m.v}
        partes.append((m, lambda p, tabla=tabla: tabla[id(p)]))
    z, y = (0, 0, 1), (0, 1, 0)

    def plegada(t):
        return {"brazo": [(t, z, .5)], "antebrazo": [(t, z, -.9)], "dedo0": [(t, z, -.9)], "dedo1": [(t, z, -.5)],
                "dedo2": [(t, z, -.05)], "dedo3": [(t, z, .5)], "anca": [(t, z, .1)]}

    abrir = {}
    for h, claves in plegada(0.0).items():
        _, eje, ang = claves[0]
        abrir[h] = [(0, eje, ang), (.25, eje, ang * .8), (.62, eje, -ang * .14), (.82, eje, ang * .05), (1.0, eje, 0)]
    aleteo = {"brazo": [(0, y, 0), (.45, y, .34), (.75, y, .05), (1.0, y, -.2), (1.4, y, 0)],
              "antebrazo": [(0, y, 0), (.55, y, .26), (1.05, y, -.2), (1.4, y, 0)]}
    for i in range(4):
        aleteo[f"dedo{i}"] = [(0, y, 0), (.65, y, .16 + .02 * i), (1.15, y, -.13), (1.4, y, 0)]
    return rig("ala", huesos, partes, {"abrir": abrir, "aleteo": aleteo}, "ala.glb")


def brazo():
    hombro, codo, muneca = V(0, 0, 0), V(.19, .07, -.01), V(.23, -.05, -.14)
    huesos = [("brazo", hombro, codo, None), ("antebrazo", codo, muneca, "brazo"), ("mano", muneca, V(.21, -.09, -.19), "antebrazo")]
    cad = [("brazo", hombro), ("antebrazo", codo), ("mano", muneca), ("fin", V(.2, -.1, -.22))]
    carne = org.tubo([hombro, V(.09, .065, .0), codo, V(.225, .02, -.075), muneca],
                     lambda t: .046 - .024 * t + .016 * math.exp(-((t - .2) / .12) ** 2) + .012 * math.exp(-((t - .52) / .07) ** 2) + .008 * math.exp(-((t - .68) / .1) ** 2),
                     lados=9, tramos=22, mat="armadura", punta=False, nudos=.05, frec=60)
    carne.suma(punta(codo, codo + V(.07, .08, .03), .022, "armadura", curva=.2))
    carne.suma(org.bulto(.03, 1, .2, 2, (1.2, .8, 1.3), mat="armadura").mover(T(*muneca.lerp(V(.21, -.09, -.19), .4))))
    partes = [(carne, lambda p: mezcla(p, cad))]
    for c in range(3):
        nombre = f"garra{c}"
        a = V(.21 + (c - 1) * .024, -.085, -.175)
        m, b = a + V((c - 1) * .025, .0, -.06), a + V((c - 1) * .035, -.07, -.075)
        huesos.append((nombre, a, b, "mano"))
        dedo = org.tubo([a, m, b], lambda t: .015 * (1 - t), lados=5, tramos=7, mat="brillo", nudos=.14, frec=20)
        partes.append((dedo, lambda p, n=nombre: {n: 1.0}))
    x, y, z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
    abrir = {"brazo": [(0, z, -1.1), (.45, z, .18), (.7, z, -.06), (.9, z, 0)],
             "antebrazo": [(0, y, 1.5), (.3, y, 1.3), (.65, y, -.22), (.9, y, 0)],
             "mano": [(0, x, .9), (.5, x, .7), (.75, x, -.3), (.9, x, 0)]}
    reposo = {"brazo": [(0, z, 0), (.8, z, .1), (1.6, z, -.05), (2.2, z, 0)],
              "antebrazo": [(0, y, 0), (1.0, y, -.14), (1.8, y, .05), (2.2, y, 0)],
              "mano": [(0, x, 0), (1.2, x, .2), (2.2, x, 0)]}
    for c in range(3):
        abrir[f"garra{c}"] = [(0, x, -.9), (.55, x, -.9), (.75, x, .45), (.9, x, 0)]
        reposo[f"garra{c}"] = [(0, x, 0), (.4 + .2 * c, x, 0), (.55 + .2 * c, x, -.5), (.95 + .2 * c, x, 0), (2.2, x, 0)]
    return rig("brazo", huesos, partes, {"abrir": abrir, "reposo": reposo}, "brazo.glb")


def fauces():
    """Las dos mandíbulas del Devorador; origen en la bisagra de la de arriba."""
    huesos = [("craneo", (0, -.07, .15), (0, -.07, -.05), None), ("sup", (0, 0, 0), (0, 0, -.6), "craneo"),
              ("inf", (0, -.15, 0), (0, -.15, -.6), "craneo")]
    partes = []
    colmillo = org.tubo([V(0, -.21, 0), V(.015, .02, -.05), V(0, .21, -.01)], lambda t: .062 * (1 - t), lados=6, tramos=6, mat="colmillo")
    for h, up, y0 in (("sup", 1.0, 0.0), ("inf", -1.0, -.15)):
        pts = [(-.42, y0, 0), (-.35, y0 - up * .05, -.75), (.35, y0 - up * .05, -.75), (.42, y0, 0)]
        m = tubo_bez(pts, .11, .11, lados=8, tramos=22)
        for i in range(7):
            k = (i - 3) / 3
            giro = RX(math.pi) if up > 0 else Matrix()
            grande = 1.0 - .28 * (i % 2)
            m.suma(colmillo.__class__().suma(colmillo, T(k * .34, y0 - up * .2 * grande, -.55 + k * k * .25) @ giro @ E(grande, grande, grande)))
        for x in (-1, 1):
            m.suma(punta((x * .4, y0, -.12), (x * .62, y0 + up * .2, .08), .07, "piel"))
        partes.append((m, lambda p, h=h: {h: 1.0}))
    x = (1, 0, 0)
    reposo = {"sup": [(0, x, .03), (.75, x, .1), (1.5, x, .03)], "inf": [(0, x, -.06), (.75, x, -.2), (1.5, x, -.06)]}
    morder = {"sup": [(0, x, .06), (.28, x, .42), (.36, x, .46), (.45, x, -.07), (.55, x, .02), (.8, x, .06)],
              "inf": [(0, x, -.12), (.28, x, -.78), (.36, x, -.84), (.45, x, .08), (.55, x, -.05), (.8, x, -.12)]}
    return rig("fauces", huesos, partes, {"reposo": reposo, "morder": morder}, "fauces.glb")


def costilla():
    """Costilla derecha (alcance 1.3); el juego la espeja y la achica."""
    r = 1.3
    pts = [(0, 0, 0), (r, .15, -.15), (r * 1.05, -.1, -1.0), (r * .35, -.25, -1.45)]
    camino = bez(*pts, n=20)
    nombres = ["c0", "c1", "c2", "c3"]
    cortes = [camino[i] for i in (0, 5, 10, 15, 20)]
    huesos = [(n, cortes[i], cortes[i + 1], nombres[i - 1] if i else None) for i, n in enumerate(nombres)]
    cad = [(n, cortes[i]) for i, n in enumerate(nombres)] + [("fin", cortes[4])]
    m = con_espinas(tubo_bez(pts, .13, .01, lados=8, tramos=24), pts, .12, 5, .12, 3)
    partes = [(m, lambda p: mezcla(p, cad))]
    y = (0, 1, 0)
    latir = {n: [(0, y, 0), (.14 + .06 * i, y, -.09 - .02 * i), (.3 + .06 * i, y, .03), (.46 + .06 * i, y, -.05), (1.0 + .06 * i, y, 0), (1.6, y, 0)]
             for i, n in enumerate(nombres)}
    return rig("costilla", huesos, partes, {"latir": latir}, "costilla.glb")


def main():
    org.reset()
    piezas = {"hombrera": hombrera(), "peto": peto(), "yelmo": yelmo(), "cuerno": cuerno(), "cristal": gema(2),
              "pilar_cobertura": pilar_cobertura(), "palanca": palanca(), "brasero": brasero(), "brasero_custodio": brasero(False),
              "llama": llama(), "pilar_flojo": pilar_flojo(), "peana": peana(), "prisma_coloso": pieza_prisma("brillo"),
              "placa_prisma": placa_prisma()}
    piezas.update(devorador())
    for n, s in piezas.items():
        mundo = any(m.startswith("piedra") or m == "hierro" for m in s.m)
        org.objeto(n, s, liso=40, color=mundo)
    for n, s in sorted(piezas.items()):
        print(f"  {n}: {s.tris()}")
    org.informe("piezas", piezas)
    org.exportar(os.path.join(CARPETA, "piezas.glb"))
    ala()
    brazo()
    fauces()
    costilla()


if __name__ == "__main__":
    main()
