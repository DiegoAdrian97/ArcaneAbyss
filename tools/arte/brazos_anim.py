"""Animaciones en primera persona: esqueleto completo con cinemática inversa, clips por familia de arma a 30 cuadros.

  flock /tmp/pesado.lock nice -n 5 /home/claude/bl/bin/python tools/arte/brazos_anim.py
Lee las poses clave de src/player/viewmodel_poses.gd (una sola fuente) y los dedos de assets/models/fp/brazos.glb.
Sale assets/models/fp/brazos_anim.glb. No renderiza nada.

Cadena por lado: hombro > brazo > antebrazo > torsion > mano > (arma, dedos).
`arma` es el marco del mango (lo que sigue el arma); `mano` es la muñeca ya limitada.
Huesos sueltos: `dato` = (peso de la base, 1 si el brazo participa, instante del contacto) y `base` = base nominal.
Todo se escribe en espacio de cámara de Godot (x derecha, y arriba, -z adelante).
"""
import json
import math
import os
import re
import struct

import bpy
from mathutils import Euler, Matrix, Quaternion, Vector

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "../.."))
BRAZOS = os.path.join(RAIZ, "assets/models/fp/brazos.glb")
SALIDA = os.path.join(RAIZ, "assets/models/fp/brazos_anim.glb")
TABLAS = os.path.join(RAIZ, "src/player/viewmodel_poses.gd")
FPS = 30
DEDOS = ["indice", "medio", "anular", "menique", "pulgar"]
C_GB = Matrix(((1, 0, 0, 0), (0, 0, -1, 0), (0, 1, 0, 0), (0, 0, 0, 1)))  # Godot -> Blender
# mismos números que viewmodel.gd
SHOULDER = Vector((0.21, -0.30, 0.06))
UPPER, FORE = 0.31, 0.29
WRIST_AT = Vector((0.022, -0.006, 0.076))
WRIST_LIMIT, WRIST_SOFT = math.radians(18), math.radians(40)
GRIP_TILT, OPEN_TILT, GRIP_ROLL = math.radians(55), math.radians(26), math.radians(35)
BONE_BASIS = Matrix(((0, 0, -1), (1, 0, 0), (0, -1, 0)))  # columnas (0,1,0) (0,0,-1) (-1,0,0)


# ================================================================ tablas del juego
def V(x, y, z):
    return Vector((x, y, z))


def _bloque(texto, nombre):
    i = re.search(rf"^(const|static var) {nombre}\b[^=]*=\s*", texto, re.M).end()
    hondo = 0
    for j in range(i, len(texto)):
        hondo += texto[j] in "[{"
        hondo -= texto[j] in "]}"
        if hondo == 0:
            return texto[i:j + 1]
    raise ValueError(nombre)


def tablas():
    texto = open(TABLAS, encoding="utf-8").read()
    texto = re.sub(r"(?m)^\s*#.*$", "", texto)
    env = {"V": V, "true": True, "false": False, "null": None}
    env["Vector3"] = type("Vector3", (), {"__new__": lambda _, *a: V(*a), "ZERO": V(0, 0, 0)})
    for n in ("SHIELD", "GUARDIA_R", "GUARDIA_L", "BASE", "CLIPS", "MEZCLAS"):
        codigo = _bloque(texto, n).replace('&"', '"')
        env[n] = eval(codigo, {"__builtins__": {}}, env)
    return env


T = tablas()
# solo las claves de cada mano (las marcas hold/add/dos no son pistas)
for _n, _c in T["CLIPS"].items():
    T["CLIPS"][_n] = {s: v for s, v in _c.items() if s in ("r", "l")}
BASE, SHIELD, CLIPS = T["BASE"], T["SHIELD"], T["CLIPS"]
DUAL = [V(-0.27, -0.20, -0.55), V(-28, -8, -20), "agarre"]


def espejo(p):
    return V(-p.x, p.y, p.z)


# familia -> (base derecha, base izquierda, manos que sostienen algo)
FAMILIAS = {
    "escudo": (BASE["espada"]["r"], SHIELD, (True, True)),
    "espada": (BASE["espada"]["r"], BASE["espada"]["l"], (True, False)),
    "mandoble": (BASE["espada"]["r"], None, (True, False)),
    "daga": (BASE["espada"]["r"], DUAL, (True, True)),
    "varita": (BASE["varita"]["r"], BASE["varita"]["l"], (True, False)),
    "baston": (BASE["baston"]["r"], BASE["baston"]["l"], (True, False)),
    "orbe": (BASE[""]["r"], BASE[""]["l"], (True, False)),
    "arco": (BASE["arco"]["r"], BASE["arco"]["l"], (False, True)),
    "manos": (BASE[""]["r"], BASE[""]["l"], (False, False)),
}


# ================================================================ curvas
def quat(deg):
    """Como Quaternion.from_euler de Godot (orden YXZ)."""
    return Euler([math.radians(a) for a in deg], "ZXY").to_quaternion()


def curva(tipo, t):
    if tipo == "in":  # anticipa y acelera hasta el contacto
        return t * t * (0.35 + 0.65 * t)
    if tipo == "out":
        return 1 - (1 - t) ** 3
    if tipo == "back":
        return 1 + 2.2 * (t - 1) ** 3 + 1.2 * (t - 1) ** 2
    if tipo == "lin":
        return t
    return t * t * (3 - 2 * t)


def catmull(p0, p1, p2, p3, w):
    return 0.5 * ((2 * p1) + (-p0 + p2) * w + (2 * p0 - 5 * p1 + 4 * p2 - p3) * w * w
                  + (-p0 + 3 * p1 - 3 * p2 + p3) * w ** 3)


class Pista:
    """Claves de una mano: [t, curva, posición|None, rotación|None, dedos?]. None = base."""

    def __init__(self, claves, base, suma=False, contacto=None):
        self.k, self.base, self.suma = claves, base, suma
        self.c = contacto

    def pos(self, k):
        if k[2] is None:
            return self.base[0].copy()
        return self.base[0] + k[2] if self.suma else k[2].copy()

    def rot(self, k):
        if k[3] is None:
            return quat(self.base[1])
        return quat(self.base[1] + k[3] if self.suma else k[3])

    def peso(self, k):
        return 1.0 if self.suma or k[2] is None else 0.0

    def dedo(self, k):
        return k[4] if len(k) > 4 else self.base[2]

    def tramo(self, t):
        i = 0
        while i < len(self.k) - 2 and t > self.k[i + 1][0]:
            i += 1
        a, b = self.k[i], self.k[i + 1]
        u = min(1, max(0, (t - a[0]) / max(1e-6, b[0] - a[0])))
        return i, a, b, curva(b[1], u), u

    def punto(self, t):
        i, a, b, w, u = self.tramo(min(1, max(0, t)))
        pa, pb = self.pos(a), self.pos(b)
        p = catmull(self.pos(self.k[max(i - 1, 0)]), pa, pb, self.pos(self.k[min(i + 2, len(self.k) - 1)]), w)
        # arco: el recorrido se abre hacia afuera de la línea recta (cero en las claves)
        d = pb - pa
        lado = d.cross(Vector((0, 0, 1)))
        if lado.length > 0.05:
            if lado.y < 0:
                lado = -lado
            p += lado.normalized() * min(0.035, d.length * 0.08) * math.sin(math.pi * u) ** 2
        return p

    def giro(self, t):
        _, a, b, w, _u = self.tramo(min(1, max(0, t)))
        return self.rot(a).slerp(self.rot(b), min(1.0, max(0.0, w)))

    def peso_en(self, t):
        _, a, b, w, _u = self.tramo(t)
        return min(1.0, max(0.0, self.peso(a) * (1 - w) + self.peso(b) * w))

    def ventana(self, t):
        """1 lejos de los extremos y del contacto, 0 en ellos: ahí no hay retraso."""
        v = min(1.0, t / 0.12, (1 - t) / 0.12)
        if self.c is not None:
            v = min(v, abs(t - self.c) / 0.12)
        return max(0.0, v)


def anticipar(claves, base):
    """Contramovimiento corto antes de la preparación."""
    a, b = claves[0], claves[1]
    if a[2] is not None or b[2] is None or b[0] < 0.1:
        return claves
    p = base[0] - (b[2] - base[0]) * 0.10
    r = V(*(base[1][i] - (b[3][i] - base[1][i]) * 0.08 for i in range(3)))
    medio = [b[0] * 0.38, "inout", p, r] + ([b[4]] if len(b) > 4 else [])
    return [a, medio] + claves[1:]


def asentar(claves, base):
    """La vuelta a la base se pasa un poco y se acomoda."""
    fin, previa = claves[-1], claves[-2]
    if fin[2] is not None or previa[2] is None or fin[0] - previa[0] < 0.18:
        return claves
    p = base[0] - (previa[2] - base[0]) * 0.055
    casi = [previa[0] + (1 - previa[0]) * 0.72, "inout", p, V(*base[1])] + ([fin[4]] if len(fin) > 4 else [])
    return claves[:-1] + [casi, [1.0, "out", None, None] + fin[4:]]


# ================================================================ cinemática (la misma que viewmodel.gd)
def codo_ik(lado, hombro, muneca):
    a_ = muneca - hombro
    largo = a_.length
    k = max(1.0, largo / (UPPER + FORE) * 1.02)
    a, b = UPPER * k, FORE * k
    d = a_ / max(largo, 0.001)
    ang = math.acos(max(-1, min(1, (a * a + largo * largo - b * b) / (2 * a * max(largo, 0.02)))))
    return d, a, ang


def codo(lado, hombro, muneca, abre=0.0):
    d, a, ang = codo_ik(lado, hombro, muneca)
    polo = Vector(((0.35 + abre) * lado, -1.0, 0.1))
    polo = (polo - d * polo.dot(d)).normalized()
    return hombro + (Quaternion(d.cross(polo).normalized(), ang) @ d) * a


def _rumbo(a, b, eje):
    return math.atan2(a.cross(b).dot(eje), a.dot(b))


def resolver(lado, pos, rot, hombro, abre, sostiene):
    """(muñeca, codo, base de la mano) como _build_arm."""
    off = Vector((WRIST_AT.x * lado, WRIST_AT.y, WRIST_AT.z))
    R = rot.to_matrix()
    mano = R
    muneca = pos + mano @ off
    c = V(0, 0, 0)
    for _ in range(2):
        c = codo(lado, hombro, muneca, abre)
        ante = (c - muneca).normalized()
        mano = R
        if sostiene:
            y, z = mano.col[1].copy(), mano.col[2].copy()
            plano = ante - y * ante.dot(y)
            if plano.length > 1e-6:
                k = min(1, max(0, (plano.length - 0.25) / 0.45))
                giro = _rumbo(z, plano, y) * k * k * (3 - 2 * k)
                if abs(giro) > math.pi / 2:
                    giro = math.copysign(math.pi - abs(giro), giro)
                mano = Matrix.Rotation(max(-GRIP_ROLL, min(GRIP_ROLL, giro)), 3, y) @ mano
        z = mano.col[2].copy()
        dobla = z.angle(ante)
        if dobla > 0.001:
            cede = min(dobla - WRIST_LIMIT * math.tanh(dobla / WRIST_SOFT), GRIP_TILT if sostiene else OPEN_TILT)
            mano = Matrix.Rotation(cede, 3, z.cross(ante).normalized()) @ mano
        muneca = pos + mano @ off
    atras = mano.col[2].copy()
    alcance = c - muneca
    queda = atras.angle(alcance)
    if queda > WRIST_LIMIT:
        c = muneca + Quaternion().slerp(atras.rotation_difference(alcance.normalized()), WRIST_LIMIT / queda) @ atras * alcance.length
    return muneca, c, mano


# ================================================================ esqueleto
def cargar_brazos():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=BRAZOS)
    rig = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    reposo = {b.name: b.matrix_local.copy() for b in rig.data.bones}
    colas = {b.name: (b.tail_local - b.head_local).length for b in rig.data.bones}
    huesos = [f"{d}_{i}.{s}" for s in "rl" for d in DEDOS for i in (1, 2, 3)]
    poses = {}
    for ac in bpy.data.actions:
        curvas = {}
        for capa in ac.layers:
            for tira in capa.strips:
                for bolsa in tira.channelbags:
                    for f in bolsa.fcurves:
                        curvas[(f.data_path, f.array_index)] = f
        nombre = ac.name.split("_esqueleto")[0].split(".")[0]
        poses[nombre] = {}
        for h in huesos:
            ruta = f'pose.bones["{h}"].rotation_quaternion'
            poses[nombre][h] = Quaternion([curvas[(ruta, i)].keyframe_points[0].co.y if (ruta, i) in curvas else (i == 0)
                                           for i in range(4)])
    for nombre, filas in T["MEZCLAS"].items():
        poses[nombre] = {}
        for f, d in enumerate(DEDOS):
            for i in (1, 2, 3):
                for s in "rl":
                    h = f"{d}_{i}.{s}"
                    de, a = filas[f][0], filas[f][1]
                    poses[nombre][h] = poses[de][h].slerp(poses[a][h], filas[f][1 + i])
    bpy.ops.wm.read_factory_settings(use_empty=True)
    return reposo, colas, poses


class Esqueleto:
    def __init__(self):
        rep, colas, self.poses = cargar_brazos()
        arm = bpy.data.armatures.new("esqueleto")
        ob = bpy.data.objects.new("esqueleto", arm)
        bpy.context.scene.collection.objects.link(ob)
        bpy.context.view_layer.objects.active = ob
        bpy.ops.object.mode_set(mode="EDIT")

        def hueso(nombre, m, largo, padre=None):
            e = arm.edit_bones.new(nombre)
            e.head, e.tail = (0, 0, 0), (0, largo, 0)
            e.matrix = m
            e.parent = arm.edit_bones[padre] if padre else None
        for s, x in (("r", 0.2), ("l", -0.2)):
            en = Matrix.Translation
            hueso(f"hombro.{s}", en((x, -0.3, 0)), 0.04)
            hueso(f"brazo.{s}", en((x, -0.15, 0)), UPPER, f"hombro.{s}")
            hueso(f"antebrazo.{s}", en((x, 0.0, 0)), colas[f"antebrazo.{s}"], f"brazo.{s}")
            hueso(f"torsion.{s}", en((x, 0.14, 0)), 0.1, f"antebrazo.{s}")
            hueso(f"mano.{s}", rep[f"mano.{s}"], colas[f"mano.{s}"], f"torsion.{s}")
            hueso(f"arma.{s}", en((x, 0.36, 0)), 0.12, f"mano.{s}")
            for d in DEDOS:
                for i in (1, 2, 3):
                    h = f"{d}_{i}.{s}"
                    hueso(h, rep[h], colas[h], f"mano.{s}" if i == 1 else f"{d}_{i - 1}.{s}")
            for n in ("dato", "base"):
                hueso(f"{n}.{s}", Matrix.Identity(4), 0.05)
        bpy.ops.object.mode_set(mode="OBJECT")
        self.ob = ob
        self.rep = {b.name: b.matrix_local.copy() for b in arm.bones}
        self.padre = {b.name: b.parent.name if b.parent else None for b in arm.bones}
        # malla mínima con piel: sin ella el glTF no sale como esqueleto
        me = bpy.data.meshes.new("piel")
        me.from_pydata([(0, 0, 0), (0.001, 0, 0), (0, 0.001, 0)], [], [(0, 1, 2)])
        m = bpy.data.objects.new("piel", me)
        bpy.context.scene.collection.objects.link(m)
        m.vertex_groups.new(name="hombro.r").add([0, 1, 2], 1.0, "REPLACE")
        m.parent = ob
        m.modifiers.new("arm", "ARMATURE").object = ob

    def locales(self, mundo, dedos):
        """{hueso: (loc, quat)} de pose a partir de los marcos globales (Godot)."""
        out = {}
        g = {}
        for h, m in mundo.items():
            g[h] = C_GB @ m
        for h, q in dedos.items():
            p = self.padre[h]
            g[h] = g[p] @ (self.rep[p].inverted() @ self.rep[h]) @ q.to_matrix().to_4x4()
            out[h] = (Vector((0, 0, 0)), q)
        for h in mundo:
            p = self.padre[h]
            resto = self.rep[h] if p is None else self.rep[p].inverted() @ self.rep[h]
            rel = g[h] if p is None else g[p].inverted() @ g[h]
            b = resto.inverted() @ rel
            out[h] = (b.to_translation(), b.to_quaternion())
        return out

    def accion(self, nombre, cuadros):
        ac = bpy.data.actions.new(nombre)
        ad = self.ob.animation_data_create()
        ad.action = ac
        previo = {}
        series = {}
        for f, pose in enumerate(cuadros):
            for h, (loc, q) in pose.items():
                if h in previo and previo[h].dot(q) < 0:
                    q.negate()
                previo[h] = q
                for i in range(3):
                    series.setdefault((h, "location", i), []).extend((f, loc[i]))
                for i in range(4):
                    series.setdefault((h, "rotation_quaternion", i), []).extend((f, q[i]))
        for (h, canal, i), co in series.items():
            fc = ac.fcurve_ensure_for_datablock(self.ob, f'pose.bones["{h}"].{canal}', index=i, group_name=h)
            fc.keyframe_points.add(len(co) // 2)
            fc.keyframe_points.foreach_set("co", co)
            fc.update()
        ranura = ad.action_slot
        ad.action = None
        pista = ad.nla_tracks.new()
        pista.name = nombre
        tira = pista.strips.new(nombre, 0, ac)
        tira.action_slot = ranura
        pista.mute = True


# ================================================================ horneado
RETARDO_DEDO = {"pulgar": 0.0, "indice": 0.012, "medio": 0.024, "anular": 0.036, "menique": 0.05}
CLIPS_HECHOS = {}
NUMEROS = {"muneca": 0.0, "codo": 0.0, "z_contacto": -9.0}


def reloj(n, c):
    """Instantes muestreados; el contacto cae justo en un cuadro."""
    if c is None or not 0 < c < 1:
        return [i / n for i in range(n + 1)]
    k = min(n - 1, max(1, round(c * n)))
    return [c * i / k if i <= k else c + (1 - c) * (i - k) / (n - k) for i in range(n + 1)]


def cuadros_para(seg, c, fps=FPS):
    n0 = max(4, round(seg * fps))
    if c is None or not 0 < c < 1:
        return n0
    return min(range(n0, n0 + 4), key=lambda n: abs(round(c * n) / n - c))


def hornear(esq, nombre, fam, pistas, seg, contacto=None, mandoble=False, temblor=0.0, fps=FPS, solo=False):
    """pistas: {"r": Pista, "l": Pista}; las que faltan quedan en la base."""
    base_r, base_l, sost = FAMILIAS[fam]
    mandoble = mandoble or fam == "mandoble"
    n = cuadros_para(seg, contacto, fps)
    tiempos = reloj(n, contacto)
    paso = 1.0 / n
    cuadros = []
    for f, t in enumerate(tiempos):
        mundo, dedos = {}, {}
        der = None
        for s, lado, base in (("r", 1.0, base_r), ("l", -1.0, base_l)):
            apoyo = mandoble and s == "l" and ("l" not in pistas)
            if base is None:  # mandoble: la izquierda acompaña a la derecha
                base = [base_r[0] + quat(base_r[1]) @ V(0, -0.105, 0), base_r[1], "agarre"]
            p = pistas.get(s) or Pista([[0, "lin", None, None], [1, "lin", None, None]], base)
            p.c = contacto
            v = p.ventana(t)
            tr = max(0.0, t - min(0.07, 0.033 / seg) * v)  # la muñeca llega tarde
            pos = p.punto(t)
            if temblor:
                pos += V(math.sin(t * math.tau * 2 + lado), math.sin(t * math.tau * 3), 0) * temblor
            rot = p.giro(tr)
            peso = p.peso_en(t)
            activo = s in pistas
            if apoyo and der is not None:
                pos = der[0] + der[1] @ V(0, -0.105, 0)
                rot = der[1] @ Quaternion((0, 1, 0), math.pi)
                peso = der[2]
                activo = "r" in pistas
            if s == "r":
                der = (pos, rot, peso)
            # el hombro tira primero
            tira = p.punto(min(1.0, t + min(0.1, 0.05 / seg) * v)) - p.base[0]
            empuje = tira * Vector((0.2, 0.14, 0.24))
            if empuje.length > 0.07:
                empuje *= 0.07 / empuje.length
            hombro = Vector((SHOULDER.x * lado, SHOULDER.y, SHOULDER.z)) + empuje
            vel = (p.punto(min(1, t + paso)) - p.punto(max(0, t - paso))).length / max(1e-3, 2 * paso * seg)
            abre = min(0.35, vel * 0.12) * v  # el codo se abre con la velocidad
            sostiene = sost[0 if s == "r" else 1] or p.dedo(p.tramo(t)[1]) == "agarre"
            muneca, c, mano = resolver(lado, pos, rot, hombro, abre, sostiene)

            ante = (muneca - c).normalized()
            zz = mano.col[0] * lado
            zz = (zz - ante * zz.dot(ante)).normalized()
            m_ante = Matrix((ante.cross(zz), ante, zz)).transposed()
            alto = (c - hombro).normalized()
            zb = (zz - alto * zz.dot(alto)).normalized()
            m_brazo = Matrix((alto.cross(zb), alto, zb)).transposed()
            largo = (muneca - c).length
            hueso_mano = mano @ (BONE_BASIS if lado > 0 else BONE_BASIS @ Matrix.Rotation(math.pi, 3, "Y"))

            def marco(R, o):
                M = R.to_4x4()
                M.translation = o
                return M
            mundo[f"hombro.{s}"] = marco(m_brazo, hombro)
            mundo[f"brazo.{s}"] = marco(m_brazo, hombro)
            mundo[f"antebrazo.{s}"] = marco(m_ante, c)
            mundo[f"torsion.{s}"] = marco(m_brazo.to_quaternion().slerp(m_ante.to_quaternion(), 1.0).to_matrix(),
                                          c + ante * largo * 0.5)
            mundo[f"mano.{s}"] = marco(hueso_mano, muneca)
            mundo[f"arma.{s}"] = marco(rot.to_matrix(), pos)
            mundo[f"dato.{s}"] = Matrix.Translation((peso, 1.0 if activo else 0.0,
                                                     contacto if contacto is not None else -1.0))
            mundo[f"base.{s}"] = marco(quat(p.base[1]).to_matrix(), p.base[0])

            # dedos: reaccionan en cadena y aprietan en el contacto
            aprieta = max(0.0, 1 - abs(t - contacto) / 0.14) if contacto is not None else 0.0
            for d in DEDOS:
                td = max(0.0, t - RETARDO_DEDO[d] / seg * v)
                _, a, b, _w, u = p.tramo(td)
                ua = u * u * (3 - 2 * u)
                da, db = p.dedo(a), p.dedo(b)
                if apoyo:
                    da = db = "agarre"
                for i in (1, 2, 3):
                    h = f"{d}_{i}.{s}"
                    q = esq.poses[da][h].slerp(esq.poses[db][h], ua)
                    if aprieta and activo:
                        q = q.slerp(esq.poses["punio"][h], 0.12 * aprieta)
                    dedos[h] = q

            flex = math.degrees(mano.col[2].angle(c - muneca))
            NUMEROS["muneca"] = max(NUMEROS["muneca"], flex)
            dobla = math.degrees(math.pi - (hombro - c).angle(muneca - c))
            NUMEROS["codo"] = max(NUMEROS["codo"], dobla)
            if activo and contacto is not None and abs(t - contacto) < 1e-4 and not nombre.startswith(("guard", "drink")):
                NUMEROS["z_contacto"] = max(NUMEROS["z_contacto"], pos.z)
        pose = esq.locales(mundo, dedos)
        if solo:  # el brazo que no participa queda en reposo: no ocupa lugar
            pose = {h: v for h, v in pose.items() if h[-1] in pistas}
        cuadros.append(pose)
    CLIPS_HECHOS[nombre] = n
    esq.accion(nombre, cuadros)


# ================================================================ clips
def k(t, tipo, pos=None, rot=None, dedos=None):
    out = [t, tipo, V(*pos) if pos is not None else None, V(*rot) if rot is not None else None]
    return out + [dedos] if dedos else out


def base_de(fam, lado):
    b = FAMILIAS[fam][0 if lado == "r" else 1]
    if b is None:
        r = FAMILIAS[fam][0]
        b = [r[0] + quat(r[1]) @ V(0, -0.105, 0), r[1], "agarre"]
    return b


def de_tabla(esq, nombre, fam, claves, seg, contacto, suaviza=True, suma=False, **extra):
    pistas = {}
    for s, kk in claves.items():
        base = base_de(fam, s)
        kk = [list(x) for x in kk]
        if suaviza and not suma:
            kk = asentar(anticipar(kk, base), base)
        pistas[s] = Pista(kk, base, suma)
    hornear(esq, nombre, fam, pistas, seg, contacto, **extra)


def golpe(fam, lado, c, prep, impacto, sigue, fin=0.68, dedos="agarre"):
    """Preparación, contacto en c, arrastre y vuelta. Cada pose: (pos, rot)."""
    return [k(0, "out"), k(c * 0.52, "out", *prep, dedos), k(c * 0.7, "inout", V(*prep[0]) + V(0.015, 0.01, 0.012),
                                                            prep[1], dedos),
            k(c, "in", *impacto, dedos), k((c + fin) / 2, "out", *sigue, dedos),
            k(fin, "out", V(*sigue[0]) * 1.0 + V(sigue[0][0] * 0.08, -0.025, 0.02), sigue[1], dedos),
            k(1, "inout")]


def acompana(fam, c, fuerza=1.0):
    """El brazo libre (o el escudo) se recoge en la preparación y contrapesa en el golpe."""
    b = base_de(fam, "l")[0]
    d = base_de(fam, "l")[2]
    r = base_de(fam, "l")[1]
    return [k(0, "out"), k(c * 0.55, "out", b + V(0.02, 0.025, -0.02) * fuerza, r + V(6, 8, 0) * fuerza, d),
            k(min(0.9, c + 0.1), "inout", b + V(-0.04, -0.035, 0.05) * fuerza, r + V(-8, -6, -6) * fuerza, d), k(1, "inout")]


def ataques_mandoble(esq):
    f = "mandoble"
    for nombre, c, seg, prep, imp, sig in (
        ("slash_1", 0.42, 0.48, ((0.34, 0.02, -0.46), (26, -30, -48)), ((0.07, -0.17, -0.66), (-72, 0, -10)),
         ((-0.20, -0.33, -0.50), (-96, 46, 36))),
        ("slash_2", 0.42, 0.48, ((-0.12, -0.14, -0.48), (-18, 46, 72)), ((0.08, -0.15, -0.66), (-82, 6, 28)),
         ((0.38, -0.14, -0.50), (-76, -56, -36))),
        ("slash_3", 0.45, 0.64, ((0.14, 0.12, -0.42), (48, 4, 4)), ((0.10, -0.08, -0.67), (-60, 2, 4)),
         ((0.06, -0.38, -0.52), (-118, 4, 2))),
        ("heavy_release", 0.24, 0.60, ((0.30, 0.10, -0.40), (44, -30, -54)), ((0.08, -0.14, -0.64), (-78, -4, -8)),
         ((-0.22, -0.36, -0.46), (-108, 58, 50))),
    ):
        kk = golpe(f, "r", c, prep, imp, sig)
        if nombre == "heavy_release":
            kk = [k(0, "out", (0.33, 0.06, -0.40), (34, -28, -56), "agarre"), k(0.13, "out", *prep, "agarre"),
                  k(c, "in", *imp, "agarre"), k(0.38, "out", *sig, "agarre"),
                  k(0.62, "out", (-0.25, -0.40, -0.44), (-112, 66, 60), "agarre"), k(1, "inout")]
        hornear(esq, f"{f}__{nombre}", f, {"r": Pista(asentar(kk, base_de(f, "r")), base_de(f, "r"))}, seg, c)
    carga = [k(0, "out"), k(0.55, "out", (0.30, 0.02, -0.42), (24, -24, -44)), k(1, "out", (0.33, 0.06, -0.40), (34, -28, -56))]
    hornear(esq, f"{f}__heavy_charge", f, {"r": Pista(carga, base_de(f, "r"))}, 0.9)
    bucle(esq, f"{f}__heavy_charge", f, {"r": carga[-1]}, 1.0, 0.004)


def ataques_daga(esq):
    f = "daga"
    r, l = base_de(f, "r"), base_de(f, "l")
    s1 = golpe(f, "r", 0.42, ((0.31, -0.14, -0.40), (-18, -22, -30)), ((0.07, -0.12, -0.72), (-82, -4, -6)),
               ((0.00, -0.20, -0.62), (-86, 24, 26)), 0.66)
    s2 = golpe(f, "r", 0.42, ((-0.10, -0.18, -0.46), (-34, 46, 64)), ((0.10, -0.13, -0.68), (-78, 4, 22)),
               ((0.38, -0.10, -0.52), (-70, -50, -34)), 0.66)
    s3r = golpe(f, "r", 0.45, ((0.26, 0.04, -0.42), (30, 4, 6)), ((0.09, -0.12, -0.68), (-60, 4, 14)),
                ((0.02, -0.34, -0.54), (-108, 10, 20)))
    s3l = golpe(f, "l", 0.45, ((-0.26, 0.04, -0.42), (30, -4, -6)), ((-0.09, -0.12, -0.68), (-60, -4, -14)),
                ((-0.02, -0.34, -0.54), (-108, -10, -20)))
    heavy = [k(0, "out", (0.20, 0.06, -0.40), (44, -6, -10), "agarre"), k(0.13, "out", (0.18, 0.09, -0.38), (54, -8, -12), "agarre"),
             k(0.24, "in", (0.07, -0.11, -0.72), (-72, 0, -6), "agarre"), k(0.4, "out", (0.04, -0.30, -0.60), (-106, 6, 0), "agarre"),
             k(0.62, "out", (0.06, -0.33, -0.54), (-110, 6, 2), "agarre"), k(1, "inout")]
    heavy_l = [k(0, "out", (-0.20, 0.04, -0.42), (44, 6, 10), "agarre"), k(0.13, "out", (-0.18, 0.07, -0.40), (52, 8, 12), "agarre"),
               k(0.27, "in", (-0.07, -0.13, -0.70), (-70, 0, 6), "agarre"), k(0.45, "out", (-0.06, -0.30, -0.58), (-104, -6, 0), "agarre"),
               k(1, "inout")]
    for nombre, c, seg, pr, pl in (("slash_1", 0.42, 0.48, s1, acompana(f, 0.42)), ("slash_2", 0.42, 0.48, s2, acompana(f, 0.42)),
                                   ("slash_3", 0.45, 0.64, s3r, s3l), ("heavy_release", 0.24, 0.60, heavy, heavy_l)):
        hornear(esq, f"{f}__{nombre}", f, {"r": Pista(asentar(pr, r), r), "l": Pista(pl, l)}, seg, c)
    de_tabla(esq, f"{f}__dual_cut", f, CLIPS["dual_cut"], 0.48, 0.48)


def ataques_orbe(esq):
    f = "orbe"
    r, l = base_de(f, "r"), base_de(f, "l")
    for nombre, c, seg, prep, imp, sig in (
        ("slash_1", 0.42, 0.48, ((0.30, -0.14, -0.36), (10, 20, 40)), ((0.08, -0.10, -0.70), (24, -10, 30)),
         ((0.06, -0.13, -0.66), (18, -8, 24))),
        ("slash_2", 0.42, 0.48, ((-0.08, -0.18, -0.44), (10, 40, -20)), ((0.12, -0.10, -0.66), (20, -6, 30)),
         ((0.34, -0.12, -0.52), (24, -40, 52))),
        ("slash_3", 0.45, 0.64, ((0.24, 0.06, -0.40), (50, 10, 20)), ((0.10, -0.12, -0.66), (-20, 0, 20)),
         ((0.10, -0.32, -0.54), (-56, 0, 16))),
        ("heavy_release", 0.24, 0.60, ((0.30, 0.04, -0.36), (40, 24, 30)), ((0.07, -0.08, -0.74), (30, -14, 30)),
         ((0.08, -0.14, -0.68), (10, -10, 26))),
    ):
        kk = golpe(f, "r", c, prep, imp, sig, dedos="garra")
        if nombre == "heavy_release":
            kk[0] = k(0, "out", (0.28, 0.0, -0.36), (30, 20, 36), "garra")
        hornear(esq, f"{f}__{nombre}", f, {"r": Pista(asentar(kk, r), r), "l": Pista(acompana(f, c, 1.4), l)}, seg, c)
    carga = [k(0, "out"), k(0.6, "out", (0.27, -0.03, -0.38), (26, 18, 34), "garra"), k(1, "out", (0.28, 0.0, -0.36), (30, 20, 36), "garra")]
    hornear(esq, f"{f}__heavy_charge", f, {"r": Pista(carga, r)}, 0.9)
    bucle(esq, f"{f}__heavy_charge", f, {"r": carga[-1]}, 1.0, 0.003)


def escalar_pose(claves, base, factor, giro):
    """Variación de un lanzamiento para encadenarlo: mismo tiempo, otro recorrido."""
    out = []
    for x in claves:
        x = list(x)
        if x[2] is not None:
            x[2] = base[0] + (x[2] - base[0]) * factor + V(*giro[0])
            x[3] = x[3] + V(*giro[1])
        out.append(x)
    return out


def ataques_distancia(esq):
    # bastón: tres descargas y la cargada
    b = base_de("baston", "r")
    st = CLIPS["staff_cast"]["r"]
    for nombre, giro, fac in (("staff_cast", ((0, 0, 0), (0, 0, 0)), 1.0), ("staff_cast_2", ((-0.08, 0.02, 0), (0, 14, 26)), 1.0),
                              ("staff_cast_3", ((0.03, 0.06, 0), (10, -8, -16)), 1.1),
                              ("staff_cast_pesado", ((-0.02, 0.0, -0.03), (-12, 0, 0)), 1.35)):
        hornear(esq, f"baston__{nombre}", "baston",
                {"r": Pista(asentar(anticipar(escalar_pose(st, b, fac, giro), b), b), b), "l": Pista(acompana("baston", 0.34), base_de("baston", "l"))},
                0.35, 0.34)
    # varita
    b = base_de("varita", "r")
    a, bb = CLIPS["wand_flick_a"]["r"], CLIPS["wand_flick_b"]["r"]
    for nombre, claves in (("wand_flick_a", a), ("wand_flick_b", bb),
                           ("wand_flick_c", escalar_pose(a, b, 1.1, ((-0.05, 0.05, 0), (16, -20, -26)))),
                           ("staff_cast", escalar_pose(a, b, 1.45, ((0, 0.02, -0.04), (-6, 0, 0))))):
        hornear(esq, f"varita__{nombre}", "varita", {"r": Pista(asentar(anticipar(claves, b), b), b)}, 0.3, 0.38)
    for f in ("baston", "varita"):
        r, l = base_de(f, "r"), base_de(f, "l")
        if f == "baston":
            claves = CLIPS["staff_charge"]
        else:
            claves = {"r": [k(0, "out"), k(0.4, "out", (0.20, -0.20, -0.48), (-48, 16, 16), "varita"),
                            k(1, "out", (0.18, -0.16, -0.46), (-40, 18, 24), "varita")],
                      "l": CLIPS["staff_charge"]["l"]}
        hornear(esq, f"{f}__staff_charge", f, {"r": Pista(claves["r"], r), "l": Pista(claves["l"], l)}, 0.9)
        bucle(esq, f"{f}__staff_charge", f, {"r": claves["r"][-1], "l": claves["l"][-1]}, 1.2, 0.0035)
    # arco: tensar (entrada y bucle) y soltar con retrocesos distintos; a tensión plena, más fuerte
    r, l = base_de("arco", "r"), base_de("arco", "l")
    d = CLIPS["bow_draw"]
    hornear(esq, "arco__bow_draw", "arco", {"r": Pista(d["r"], r), "l": Pista(d["l"], l)}, 0.9)
    bucle(esq, "arco__bow_draw", "arco", {"r": d["r"][-1], "l": d["l"][-1]}, 1.2, 0.0018)
    sr, sl = CLIPS["bow_release"]["r"], CLIPS["bow_release"]["l"]
    for nombre, fac, giro in (("bow_release", 1.0, (0, 0, 0)), ("bow_release_2", 1.0, (0.012, 0.018, 0.01)),
                              ("bow_release_3", 1.0, (-0.008, -0.012, 0.016)), ("bow_release_pesado", 1.0, (0.03, 0.01, 0.045))):
        rr = [list(x) for x in sr]
        ll = [list(x) for x in sl]
        rr[1][2] = rr[1][2] + V(*giro)
        ll[1][2] = ll[1][2] + V(giro[0] * 0.3, -abs(giro[1]) - giro[2] * 0.4, -giro[2] * 0.3)
        hornear(esq, f"arco__{nombre}", "arco", {"r": Pista(asentar(rr, r), r), "l": Pista(asentar(ll, l), l)}, 0.35, 0.18)


def bucle(esq, nombre, fam, finales, seg, amp):
    """El clip sostenido sigue vivo: vuelve exactamente a la pose final de la entrada."""
    pistas = {}
    for s, fin in finales.items():
        base = base_de(fam, s)
        p = fin[2] if fin[2] is not None else base[0]
        r = fin[3] if fin[3] is not None else V(*base[1])
        d = fin[4] if len(fin) > 4 else base[2]
        sg = 1 if s == "r" else -1
        pistas[s] = Pista([k(0, "inout", p, r, d), k(0.3, "inout", p + V(amp * sg, amp * 1.4, amp), r + V(1.2, 0.8 * sg, 0), d),
                           k(0.68, "inout", p + V(-amp * sg * 0.7, -amp, -amp * 0.5), r + V(-0.9, -0.6 * sg, 0.8 * sg), d),
                           k(1, "inout", p, r, d)], base)
    hornear(esq, nombre + "_bucle", fam, pistas, seg)


def comunes_por_familia(esq, fam):
    r, l = base_de(fam, "r"), base_de(fam, "l")
    lados = {"r": r, "l": l}
    # reposo con respiración (el juego suma la diferencia contra la base)
    pistas = {}
    for s, b in lados.items():
        sg = 1 if s == "r" else -1
        p, q, d = b[0], b[1], b[2]
        pistas[s] = Pista([k(0, "lin", p, q, d), k(0.36, "inout", p + V(0.002 * sg, 0.007, 0.002), q + V(1.6, 0, 0.7 * sg), d),
                           k(0.62, "inout", p + V(0.001 * sg, 0.004, 0.003), q + V(0.7, 0.5 * sg, 0.3 * sg), d),
                           k(1, "inout", p, q, d)], b)
    hornear(esq, f"{fam}__reposo", fam, pistas, 3.4 if fam != "daga" else 2.4)
    # sacar y guardar
    eq, un = CLIPS["equip"], CLIPS["unequip"]
    peso = {"mandoble": 1.35, "baston": 1.2, "daga": 0.8, "manos": 0.7, "varita": 0.85}.get(fam, 1.0)
    saca, guarda = {}, {}
    for s in "rl":
        sg = 1 if s == "r" else -1
        saca[s] = [k(0, "out", V(*eq[s][0][2]) * peso, V(*eq[s][0][3]) * peso),
                   k(0.45, "out", (0.035 * sg, -0.09 * peso, 0.02), (-8, 6 * sg, 12 * sg)),
                   k(0.8, "back", (0, 0.016 * peso, -0.008), (5, 0, -2 * sg)), k(1, "inout", (0, 0, 0), (0, 0, 0))]
        guarda[s] = [k(0, "out", (0, 0, 0), (0, 0, 0)), k(0.25, "inout", (-0.012 * sg, 0.022, -0.012), (7, -4 * sg, -5 * sg)),
                     k(1, "in", V(*un[s][1][2]) * peso, V(*un[s][1][3]) * peso)]
    de_tabla(esq, f"{fam}__equip", fam, saca, 0.3 * peso, 0.8, suaviza=False, suma=True)
    de_tabla(esq, f"{fam}__unequip", fam, guarda, 0.3 * peso, None, suaviza=False, suma=True)
    # inspeccionar: lo levanta, mira las dos caras y lo vuelve a acomodar
    p, q, d = r[0], r[1], r[2]
    if fam == "manos":
        ins = {"r": [k(0, "out"), k(0.24, "inout", (0.11, -0.13, -0.42), (30, 30, 70), "abierta"),
                     k(0.42, "inout", (0.11, -0.12, -0.42), (36, -10, -60), "relajada"),
                     k(0.56, "inout", (0.10, -0.13, -0.40), (20, 0, 20), "punio"), k(0.76, "inout", (0.11, -0.13, -0.42), (20, 0, 20), "abierta"),
                     k(1, "inout")],
               "l": [k(0, "out"), k(0.28, "inout", (-0.11, -0.14, -0.42), (30, -30, -70), "abierta"),
                     k(0.48, "inout", (-0.11, -0.13, -0.42), (36, 10, 60), "relajada"),
                     k(0.62, "inout", (-0.10, -0.14, -0.40), (20, 0, -20), "punio"), k(0.8, "inout", (-0.11, -0.14, -0.42), (20, 0, -20), "abierta"),
                     k(1, "inout")]}
    elif fam == "arco":
        ins = {"l": [k(0, "out"), k(0.28, "inout", (-0.10, -0.12, -0.52), (10, 30, -60)), k(0.52, "inout", (-0.09, -0.11, -0.52), (4, -40, -66)),
                     k(0.74, "inout", (-0.12, -0.15, -0.54), (-8, 0, -34)), k(1, "inout")],
               "r": [k(0, "out"), k(0.34, "inout", (0.02, -0.19, -0.47), (20, 30, 40), "cuerda"), k(0.58, "inout", (0.07, -0.20, -0.45), (16, 20, 36), "cuerda"),
                     k(0.78, "inout", (0.18, -0.30, -0.42), (4, 0, 22), "relajada"), k(1, "inout")]}
    else:
        eje = {"daga": 150.0, "varita": 40.0, "orbe": 30.0}.get(fam, 0.0)
        alto = p * 0.55 + V(0.02, -0.04 if fam != "baston" else -0.11, -0.20)
        ins = {"r": [k(0, "out"), k(0.24, "inout", alto, (-34 + eje * 0.2, 48, 66), d),
                     k(0.40, "inout", alto + V(0.005, 0.012, 0), (-30 + eje * 0.2, 50, 64), d),
                     k(0.58, "inout", alto + V(-0.02, 0.008, 0), (-40, -52, 58 - eje * 0.3), d),
                     k(0.74, "inout", alto + V(-0.015, 0, 0.01), (-44 - eje * 0.3, -46, 50), d),
                     k(0.88, "back", p + V(0.01, 0.04, -0.01), q + V(8, 0, -6), d), k(1, "inout")]}
        if fam in ("escudo", "daga"):
            lp, lq, ld = l[0], l[1], l[2]
            ins["l"] = [k(0, "out"), k(0.3, "inout", lp + V(0.09, 0.05, -0.02), lq + V(0, -34, 6), ld),
                        k(0.6, "inout", lp + V(0.10, 0.055, -0.02), lq + V(6, -28, 2), ld), k(1, "inout")]
        elif fam in ("varita", "orbe", "espada"):
            ins["l"] = [k(0, "out"), k(0.34, "inout", (-0.10, -0.20, -0.46), (30, 10, -30), "abierta"),
                        k(0.66, "inout", (-0.04, -0.18, -0.48), (24, 16, -20), "relajada"), k(1, "inout")]
    hornear(esq, f"{fam}__inspect", fam, {s: Pista(v, lados[s]) for s, v in ins.items()}, 2.6)
    # guardia, parada e impacto
    if fam in ("escudo", "espada", "mandoble", "daga", "orbe", "manos"):
        sufijo = {"escudo": "_shield", "manos": "_fists"}.get(fam, "")
        g = CLIPS["guard" + sufijo]
        claves = {s: [list(x) for x in g[s]] for s in g}
        hornear(esq, f"{fam}__guard{sufijo}", fam, {s: Pista(v, lados[s]) for s, v in claves.items()}, 0.14, 1.0)
        bucle(esq, f"{fam}__guard{sufijo}", fam, {s: v[-1] for s, v in claves.items()}, 2.0, 0.0022)
        de_tabla(esq, f"{fam}__parry{sufijo}", fam, CLIPS["parry" + sufijo], 0.35, 0.28, suaviza=False)
        golpe_ = {s: [k(0, "out", (0, 0, 0), (0, 0, 0)), k(0.18, "out", (0.012 * (1 if s == "r" else -1), -0.022, 0.06), (14, 0, 7 * (1 if s == "r" else -1))),
                      k(0.46, "inout", (-0.006, 0.008, -0.012), (-4, 0, -2)), k(1, "inout", (0, 0, 0), (0, 0, 0))] for s in g}
        de_tabla(esq, f"{fam}__impact", fam, golpe_, 0.28, 0.18, suaviza=False, suma=True)
    # lanzar rápido con la mano libre
    if fam != "arco":
        claves = {"l": CLIPS["spell_cast_throw"]["l"]}
        p_, q_, d_ = r[0], r[1], r[2]
        claves["r"] = [k(0, "out"), k(0.2, "out", p_ + V(0.02, -0.03, 0.04), q_ + V(-6, -8, -6), d_),
                       k(0.42, "inout", p_ + V(0.04, -0.05, 0.05), q_ + V(-10, -12, -10), d_), k(1, "inout")]
        pistas = {"l": Pista(asentar(anticipar([list(x) for x in claves["l"]], l), l), l), "r": Pista(claves["r"], r)}
        hornear(esq, f"{fam}__spell_cast_throw", fam, pistas, 0.45, 0.36, mandoble=False)


def generales(esq):
    """Sin familia: comunes y gestos de lanzar por elemento."""
    f = "manos"
    for nombre, seg in (("drink", 0.7), ("pickup", 0.5), ("door", 0.5), ("chest_open", 0.9), ("vault", 0.45), ("ultimate", 0.9)):
        c = {"drink": 0.6, "pickup": 0.55, "door": 0.62, "chest_open": 0.4, "vault": 0.3, "ultimate": 0.55}[nombre]
        de_tabla(esq, nombre, f, CLIPS[nombre], seg, c, suaviza=nombre != "drink")
    # interactuar: el índice toca; empujar: las dos palmas cargan el peso
    l, r = base_de(f, "l"), base_de(f, "r")
    hornear(esq, "interact", f, {"l": Pista(asentar(anticipar([
        k(0, "out"), k(0.3, "out", (-0.13, -0.17, -0.50), (20, -12, -36), "apunta"), k(0.52, "in", (-0.08, -0.13, -0.68), (14, -12, -30), "apunta"),
        k(0.64, "out", (-0.08, -0.14, -0.66), (12, -12, -30), "relajada"), k(1, "inout")], l), l), l)}, 0.55, 0.52)
    empuja = {}
    for s, b, sg in (("r", r, 1), ("l", l, -1)):
        empuja[s] = Pista([k(0, "out"), k(0.22, "out", (0.19 * sg, -0.19, -0.42), (62, 8 * sg, 12 * sg), "abierta"),
                           k(0.48, "in", (0.16 * sg, -0.15, -0.66), (70, 6 * sg, 8 * sg), "abierta"),
                           k(0.70, "out", (0.16 * sg, -0.165, -0.69), (74, 6 * sg, 8 * sg), "abierta"), k(1, "inout")], b)
    hornear(esq, "push", f, empuja, 0.8, 0.48)
    de_tabla(esq, "land", f, CLIPS["land"], 0.55, 0.2, suaviza=False, suma=True)
    for nombre, clip in CLIPS.items():
        if nombre.startswith("cast_"):
            c = clip["l"][2][0]
            largo = base_de(f, "l")
            claves = [list(x) for x in clip["l"]]
            hornear(esq, nombre, f, {"l": Pista(asentar(claves, largo), largo)}, 0.5, c)
            var = []
            for x in claves:
                x = list(x)
                if x[2] is not None:
                    x[2] = x[2] + V(-0.025, 0.045, 0)
                    x[3] = x[3] + V(-4, -4, -10)
                var.append(x)
            hornear(esq, nombre + "__b", f, {"l": Pista(asentar(var, largo), largo)}, 0.5, c)
        elif nombre.startswith("spell_charge_"):
            b = base_de(f, "l")
            hornear(esq, nombre, f, {"l": Pista([list(x) for x in clip["l"]], b)}, 0.8)
            bucle(esq, nombre, f, {"l": clip["l"][-1]}, 1.1, 0.0025)


# ================================================================ gestos por técnica (firmas)
# Coordenadas de la mano DERECHA (se espejan para la izquierda). Los nombres por técnica están en firma.gd.
# g(lado, preparación, contacto, arrastre, curva_del_medio, bucle); cada pose: (pos, rot, dedos)
P_LISTO, P_CONTACTO = 0.16, 0.40  # viewmodel.gd reubica estos dos instantes en el ritmo de cada técnica
LENTO = 10  # cargas y bucles: pocos cuadros; viewmodel.gd estira el bucle x3
BASES_CLASE = {"gue": "espada", "ase": "espada", "nin": "espada", "arc": "varita", "men": "varita", "dru": "baston"}
A, P_, AB, AP, CA, GA, SE, CO, RE = "agarre", "punio", "abierta", "apunta", "canto", "garra", "sello", "conjuro", "relajada"


def g(lado, prep, hit, fin, medio=None, vivo="respira"):
    return (lado, prep, hit, fin, medio, vivo)


def q(x, y, z, rx, ry, rz, d=A):
    return ((x, y, z), (rx, ry, rz), d)


GESTOS = {
    "gue": {
        "tajo": g("r", q(.40, -.02, -.44, 14, -36, -58), q(.02, -.17, -.66, -78, 8, -6), q(-.26, -.31, -.50, -94, 62, 42), (.30, -.04, -.62), "tension"),
        "reves": g("r", q(-.22, -.24, -.44, -34, 58, 80), q(.14, -.14, -.66, -76, -8, 4), q(.46, -.10, -.47, -68, -68, -52), (-.06, -.18, -.64), "tension"),
        "hender": g("r", q(.24, .11, -.38, 54, -6, -8), q(.11, -.14, -.66, -74, 0, -2), q(.12, -.38, -.52, -116, -2, -4), (.18, .09, -.58), "tension"),
        "torbellino": g("r", q(.45, -.18, -.40, -72, -62, -52), q(.04, -.14, -.70, -90, 8, -4), q(-.30, -.19, -.52, -88, 78, 60), (.38, -.15, -.66), "gira"),
        "pomo": g("r", q(.28, -.14, -.34, 62, 10, 20), q(.11, -.10, -.67, 66, -6, 24), q(.12, -.13, -.60, 56, 0, 22), (.18, -.10, -.54), "tension"),
        "arrastre": g("r", q(.12, -.07, -.66, -70, 10, -26), q(.28, -.20, -.46, -58, -10, -34), q(.40, -.32, -.34, -46, -26, -40), (.18, -.15, -.62), "tension"),
        "picas": g("r", q(.31, -.34, -.38, -20, 6, 12), q(.21, -.17, -.72, -82, 4, 8), q(.22, -.19, -.66, -78, 4, 8), (.26, -.30, -.56), "respira"),
        "mazazo": g("r", q(.40, .07, -.35, 32, -40, -46), q(.16, -.24, -.64, -86, 8, 8), q(.08, -.41, -.52, -116, 18, 20), (.34, .06, -.58), "tension"),
        "clavar": g("r", q(.28, -.02, -.56, -122, 4, 8), q(.22, -.28, -.64, -132, 4, 6), q(.22, -.34, -.63, -136, 4, 4), (.26, .02, -.62), "respira"),
        "barrido": g("r", q(.45, -.34, -.44, -84, -46, -30), q(.04, -.36, -.64, -98, 4, -2), q(-.28, -.40, -.50, -104, 62, 30), (.34, -.40, -.62), "tension"),
        "quebranta": g("r", q(.40, -.15, -.40, -20, -56, -84), q(.05, -.19, -.63, -64, 36, 16), q(-.06, -.27, -.52, -76, 52, 34), (.30, -.08, -.58), "tension"),
        "martillo": g("ambas", q(.18, .09, -.40, 48, 4, 6), q(.10, -.22, -.62, -80, 4, 4), q(.10, -.42, -.53, -126, 4, 4), (.16, .08, -.58), "tension"),
        "rugido": g("ambas", q(.20, -.28, -.40, 14, 6, 22, P_), q(.40, -.08, -.48, 34, -30, -42, P_), q(.44, -.12, -.46, 30, -34, -46, P_), (.26, -.14, -.56), "ruge"),
        "juicio": g("ambas", q(.16, .10, -.48, 138, 4, 0), q(.11, -.20, -.62, 150, 2, 0), q(.10, -.29, -.60, 154, 2, 0), (.14, .11, -.58), "tension"),
        "pisoton": g("pie", q(.30, -.03, -.46, 36, 6, 24), q(.30, -.34, -.54, -40, 8, 30), q(.31, -.38, -.50, -48, 8, 30), (.34, -.08, -.58), "respira"),
        "avalancha": g("pie", q(.43, -.20, -.38, -30, -20, -60), q(.36, -.06, -.58, -50, 30, 20), q(.30, -.14, -.56, -56, 40, 30), (.48, -.04, -.50), "ruge"),
        "alzar": g("escudo", q(.24, -.36, -.46, -10, 24, 0), q(.13, -.03, -.54, 36, 30, 4), q(.14, -.06, -.52, 34, 28, 4), (.22, -.14, -.56), "tension"),
        "muralla": g("escudo", q(.34, -.34, -.46, -20, 44, 16), q(.11, -.16, -.61, 4, -14, 2), q(.11, -.19, -.59, 0, -12, 2), (.26, -.18, -.60), "respira"),
        "embate": g("escudo", q(.38, -.27, -.34, -4, 36, 18), q(.11, -.20, -.73, 0, -14, 2), q(.12, -.21, -.68, 0, -10, 2), (.28, -.22, -.56), "tension"),
        "ultima": g("escudo", q(.22, -.19, -.42, 16, 10, 0), q(.18, -.35, -.50, -26, 20, 8), q(.18, -.38, -.49, -30, 20, 8), (.20, -.12, -.52), "tension"),
    },
    "ase": {
        "corte": g("r", q(.31, -.15, -.42, 0, -30, -50), q(-.02, -.12, -.67, -82, 14, 22), q(-.21, -.17, -.54, -90, 46, 52), (.20, -.10, -.63)),
        "estocada": g("r", q(.22, -.18, -.36, -78, 2, 6), q(.10, -.12, -.74, -92, 0, 0), q(.16, -.17, -.50, -82, 0, 2), (.17, -.14, -.56)),
        "rasante": g("r", q(.22, -.35, -.36, -100, 0, 20), q(.09, -.30, -.73, -95, 10, 0), q(.16, -.33, -.58, -90, 0, 10), (.17, -.38, -.56)),
        "deguello": g("r", q(-.20, -.04, -.42, -20, 60, 80), q(.20, -.06, -.66, -78, -34, -20), q(.46, -.10, -.45, -70, -76, -60), (-.06, -.02, -.64), "tension"),
        "mordida": g("r", q(.18, .08, -.45, 34, 0, 0, P_), q(.12, -.19, -.67, -96, 0, 0, P_), q(.12, -.29, -.59, -118, 0, 0, P_), (.16, .05, -.66), "tension"),
        "ascendente": g("r", q(.26, -.33, -.40, -132, 0, 30), q(.05, .00, -.66, -42, 20, 0), q(-.04, .10, -.54, 0, 30, -20), (.14, -.24, -.66), "tension"),
        "curva": g("r", q(.42, .03, -.38, 10, -40, -40), q(.06, -.14, -.66, -72, 26, 22), q(-.24, -.21, -.45, -70, 70, 60), (.34, -.04, -.66)),
        "robar": g("r", q(.12, -.13, -.71, -70, 0, 0, GA), q(.23, -.20, -.40, 6, 18, 58, GA), q(.27, -.25, -.34, 20, 24, 70, P_), (.10, -.18, -.56), "tira"),
        "salpicar": g("r", q(.27, -.31, -.34, -10, 10, 40, AB), q(.11, -.01, -.69, -60, 0, -20, AB), q(.09, .05, -.60, -40, 0, -30, AB), (.22, -.22, -.58)),
        "pua": g("r", q(.26, -.04, -.33, -60, 20, 90, AP), q(.05, -.10, -.73, -90, 0, -90, AP), q(.08, -.12, -.65, -88, 0, -60, AP), (.20, -.02, -.54)),
        "retirada": g("r", q(.00, -.18, -.53, -60, 40, 40, RE), q(.34, -.27, -.33, 16, -28, -30, RE), q(.37, -.33, -.28, 32, -36, -40, RE), (.14, -.10, -.50)),
        "arrojar": g("r", q(.20, .00, -.30, 80, 0, 0, P_), q(.16, -.12, -.71, -60, 0, 0, AB), q(.18, -.18, -.62, -92, 0, 20, AB), (.24, .08, -.50), "tension"),
        "contrato": g("r", q(.36, .09, -.34, 26, -14, -24, AP), q(.02, -.08, -.72, -86, 30, 20, AP), q(.31, -.31, -.49, -120, -20, -20, AP), (.22, .12, -.60), "sella"),
        "abanico": g("l", q(.01, -.14, -.40, -30, 45, 90, AB), q(.32, -.07, -.68, -70, -32, -14, AB), q(.45, -.12, -.52, -58, -58, -32, AB), (.06, -.06, -.68)),
        "tajo_viuda": g("l", q(.31, .01, -.40, -40, -50, -90), q(.04, -.12, -.66, -84, 14, 0), q(-.09, -.23, -.52, -106, 42, 30), (.24, -.02, -.66)),
        "canto": g("l", q(.35, -.10, -.35, 0, 70, 30, CA), q(.03, -.10, -.70, -80, 30, 0, CA), q(-.07, -.15, -.59, -80, 46, -10, CA), (.26, -.04, -.56)),
        "dardo": g("l", q(.31, -.19, -.33, -72, -20, -60, AP), q(.10, -.04, -.72, -86, 0, -20, AP), q(.04, -.07, -.64, -84, 12, 0, AP), (.24, -.08, -.54)),
        "nube": g("l", q(.26, .06, -.30, 52, 10, 20, AB), q(.16, -.06, -.68, -60, 0, 40, AB), q(.11, -.15, -.58, -92, 0, 50, AB), (.30, .08, -.52)),
        "bajo": g("l", q(.20, -.33, -.34, -28, -8, -10, GA), q(.16, -.16, -.68, -80, -6, 0, GA), q(.20, -.08, -.60, -52, -12, 0, GA), (.18, -.34, -.56)),
        "gemelas": g("ambas", q(.30, -.04, -.37, 34, 0, 20, AP), q(.08, -.12, -.71, -72, 0, 0, AB), q(.10, -.19, -.61, -60, 0, 10, AB), (.28, -.02, -.60)),
        "pacto": g("ambas", q(.08, -.09, -.44, 20, 30, 0, AB), q(.34, -.20, -.55, -40, -20, -30, AB), q(.38, -.25, -.49, -52, -26, -36, RE), (.18, -.08, -.64), "tira"),
        "misericordia": g("ambas", q(.13, .10, -.50, 136, 0, 0, P_), q(.08, -.22, -.62, -150, 0, 0, P_), q(.08, -.31, -.58, -154, 0, 0, P_), (.12, .10, -.60), "tension"),
        "cruz": g("ambas", q(.36, -.09, -.43, -10, -40, -60), q(-.03, -.14, -.65, -80, 40, 40), q(-.10, -.22, -.55, -90, 56, 60), (.20, -.08, -.66), "tension"),
    },
    "nin": {
        "shuriken": g("r", q(-.11, -.09, -.40, -8, 60, 80, CA), q(.24, -.08, -.69, -76, -22, -22, AB), q(.43, -.10, -.52, -70, -56, -50, AB), (-.02, -.08, -.62), "quieto"),
        "voleo": g("r", q(.34, .14, -.33, 70, -10, 0, AB), q(.11, -.09, -.70, -80, 0, 0, AB), q(.09, -.23, -.59, -102, 0, 0, AB), (.28, .13, -.58), "quieto"),
        "sembrar": g("r", q(.02, -.30, -.42, -50, 30, 70, P_), q(.36, -.26, -.56, -48, -38, -56, AB), q(.45, -.30, -.45, -44, -54, -66, AB), (.12, -.38, -.60)),
        "soplo": g("r", q(.16, -.34, -.38, -66, 16, 34, P_), q(.14, .07, -.60, 0, 0, -10, AB), q(.15, .11, -.52, 14, 4, -16, AB), (.15, -.20, -.66)),
        "seda": g("r", q(.37, -.01, -.40, 0, -50, -70), q(.02, -.14, -.67, -90, 10, 80), q(-.19, -.12, -.53, -90, 42, 100), (.28, -.02, -.68), "quieto"),
        "palma": g("r", q(.31, -.31, -.33, -42, -20, -20, AB), q(.09, -.02, -.68, -30, 0, 20, AB), q(.06, .06, -.58, 8, 0, 30, AB), (.24, -.22, -.52)),
        "estoque": g("r", q(.35, -.14, -.29, -80, -40, -40), q(.03, -.12, -.77, -90, 20, 0), q(-.10, -.16, -.60, -90, 46, 20), (.20, -.13, -.52), "quieto"),
        "aguja": g("r", q(.14, .00, -.29, -90, 30, 0, AP), q(.12, -.04, -.79, -90, -20, 0, AP), q(.14, -.06, -.70, -90, -30, 0, AP), None, "quieto"),
        "torsion": g("r", q(.28, -.15, -.31, -8, 10, -20, AB), q(.11, -.05, -.73, -50, 10, 45, CA), q(.13, -.08, -.63, -46, 6, 50, CA), (.24, -.04, -.50), "gira"),
        "disco": g("r", q(.35, -.29, -.36, -92, -30, -50, AP), q(.14, .02, -.69, -20, 10, 0, AP), q(.05, .09, -.56, 20, 20, 20, AP), (.40, -.10, -.60), "gira"),
        "minar": g("r", q(.22, -.02, -.36, 32, 20, 40, GA), q(.12, -.37, -.59, -100, 0, 10, GA), q(.12, -.41, -.55, -106, 0, 10, GA), (.20, -.06, -.62)),
        "ejecucion": g("r", q(.10, .16, -.42, 20, 0, 0, SE), q(.10, -.22, -.63, -118, 0, 0, SE), q(.10, -.28, -.60, -126, 0, 0, SE), (.10, .09, -.66), "sella"),
        "oculta": g("l", q(.25, -.34, -.34, -120, 0, 0, P_), q(.12, -.14, -.73, -95, 0, 0, P_), q(.14, -.14, -.62, -90, 0, 0, P_), (.19, -.30, -.56), "quieto"),
        "niebla": g("l", q(.09, -.06, -.42, 80, 20, 0, AB), q(.34, -.18, -.53, -10, -50, -40, AB), q(.43, -.21, -.44, -20, -70, -50, AB), (.14, -.04, -.62)),
        "ceniza": g("l", q(.14, .13, -.37, 112, 0, 0, RE), q(.23, -.24, -.55, -28, -20, -30, RE), q(.28, -.33, -.47, -50, -26, -40, RE), (.18, .09, -.62)),
        "humo": g("ambas", q(.06, -.11, -.42, 70, 30, 20, P_), q(.15, -.34, -.53, -40, 10, 0, AB), q(.21, -.39, -.46, -62, 0, 0, AB), (.08, -.14, -.60), "sella"),
        "sellos": g("ambas", q(.05, -.08, -.46, 30, 24, 0, SE), q(.24, -.16, -.50, -14, -24, 30, SE), q(.29, -.24, -.42, -30, -34, 48, SE), (.03, -.02, -.56), "sella"),
        "hilo": g("ambas", q(.02, -.14, -.50, -10, 0, 90, P_), q(.34, -.16, -.54, -10, 0, 90, P_), q(.40, -.18, -.48, -10, 12, 90, P_), (.16, -.15, -.60), "tira"),
        "red": g("ambas", q(.10, -.30, -.42, -60, 0, 60, GA), q(.29, .09, -.57, 30, -20, -20, GA), q(.35, .14, -.49, 42, -30, -30, AB), (.16, -.14, -.66)),
        "circulo": g("ambas", q(.12, .16, -.44, 20, 0, 40, CO), q(.34, -.30, -.50, -90, -30, -20, CO), q(.39, -.35, -.42, -112, -36, -20, CO), (.34, .06, -.58), "gira"),
        "danza": g("ambas", q(.31, .03, -.40, -30, -40, -60), q(-.01, -.06, -.66, -70, 40, 40), q(.33, -.22, -.46, -100, -40, -40), (.24, .04, -.66), "quieto"),
        "luna": g("ambas", q(.02, -.11, -.44, -20, 0, -40, AB), q(.32, .12, -.48, 60, -20, -40, AB), q(.37, .16, -.40, 72, -30, -50, AB), (.06, .08, -.56), "gira"),
        "cadenas": g("ambas", q(.36, -.05, -.42, -40, -60, -90, P_), q(.02, -.20, -.61, -80, 40, 60, P_), q(-.03, -.25, -.52, -92, 52, 72, P_), (.34, -.14, -.64), "tira"),
    },
    "arc": {
        "orbe": g("r", q(.24, -.11, -.36, -30, 20, -4, AB), q(.14, -.12, -.68, -80, 0, -12, AB), q(.15, -.15, -.61, -72, 0, -12, AB), (.24, -.06, -.54), "orbita"),
        "orbe_zurdo": g("l", q(.24, -.12, -.34, -2, 34, 40, AB), q(.14, -.12, -.69, -70, 6, 2, AB), q(.14, -.16, -.61, -62, 8, 6, AB), (.30, -.06, -.52), "orbita"),
        "arco": g("r", q(.31, .11, -.34, 26, 30, 4, A), q(.10, -.11, -.66, -86, 0, -22, A), q(.11, -.17, -.60, -76, 0, -20, A), (.20, .14, -.58), "chispea"),
        "enlace": g("r", q(.33, .06, -.36, 40, 30, 34, AB), q(.10, -.13, -.65, -80, -2, -14, AP), q(.19, -.08, -.56, -66, -16, -8, GA), (.05, .05, -.56), "chispea"),
        "egida": g("l", q(.17, -.23, -.38, 0, 48, 14, AP), q(.08, -.08, -.56, -6, 4, -80, AP), q(.09, -.09, -.54, -6, 4, -78, AP), (.22, -.06, -.56), "orbita"),
        "barrera": g("l", q(.24, -.20, -.40, 16, 46, 34, A), q(.11, -.03, -.58, 2, 0, -70, A), q(.11, -.05, -.55, 2, 0, -68, A), (.30, .02, -.50), "tension"),
        "firmamento": g("l", q(.21, -.22, -.43, 42, 30, 74, AB), q(.10, .09, -.54, 40, -4, -40, AB), q(.11, .07, -.52, 36, -4, -40, AB), (.34, -.04, -.52), "orbita"),
        "torrente": g("ambas", q(.14, -.20, -.34, -34, -18, 0, AB), q(.09, -.13, -.67, -86, -6, -10, AB), q(.09, -.14, -.63, -84, -6, -10, AB), (.20, -.16, -.50), "tension"),
        "haz": g("ambas", q(.09, -.18, -.31, -30, -18, -2, AP), q(.06, -.12, -.66, -86, -6, -4, AP), q(.07, -.13, -.62, -84, -6, -4, AP), (.07, -.16, -.48), "chispea"),
        "cataclismo": g("ambas", q(.24, .17, -.34, 46, -14, 22, AB), q(.24, -.30, -.52, -94, 14, -8, P_), q(.26, -.36, -.48, -102, 16, -6, P_), (.34, .14, -.56), "tension"),
        "estallido": g("ambas", q(.22, .10, -.30, 46, -14, 30, GA), q(.26, -.34, -.49, -94, 14, -6, AB), q(.36, -.34, -.44, -90, 24, 0, AB), (.08, .10, -.58), "chispea"),
        "supernova": g("ambas", q(.06, .15, -.32, 80, 0, 66, CO), q(.34, -.28, -.50, -80, 22, 12, AB), q(.44, -.30, -.42, -76, 34, 20, AB), (.12, -.02, -.62), "ruge"),
    },
    "men": {
        "pulso": g("r", q(.25, -.08, -.30, 12, 8, 72, AB), q(.14, -.16, -.62, -76, -6, 10, AB), q(.15, -.17, -.56, -70, -4, 10, AB), (.24, -.11, -.46), "quieto"),
        "pulso_zurdo": g("l", q(.19, -.08, -.37, 18, 42, 64, AP), q(.11, -.16, -.65, -76, 2, 12, AP), q(.12, -.17, -.59, -70, 4, 12, AP), (.26, -.10, -.50), "quieto"),
        "suspender": g("l", q(.16, -.29, -.43, -26, 4, -6, AP), q(.15, .08, -.54, 32, -4, -18, AB), q(.15, .11, -.51, 40, -4, -18, AB), (.17, -.16, -.62), "flota"),
        "mirada": g("l", q(.20, -.32, -.42, -38, 8, -18, RE), q(.17, .06, -.53, 28, -2, -24, AB), q(.20, .05, -.52, 24, 4, -26, RE), (.30, -.10, -.56), "flota"),
        "eco": g("ambas", q(.09, -.10, -.30, 16, 28, 62, RE), q(.30, -.13, -.55, -10, -34, -42, AB), q(.34, -.15, -.52, -10, -38, -46, AB), (.14, -.09, -.52), "flota"),
        "onda": g("ambas", q(.07, -.02, -.28, -2, 36, 84, AP), q(.28, -.10, -.55, -16, -32, -34, AB), q(.36, -.13, -.50, -18, -40, -40, AB), (.09, -.04, -.62), "orbita"),
        "blindaje": g("l", q(.10, .06, -.36, 14, 20, 66, AB), q(.21, -.03, -.53, -4, -6, -6, AB), q(.22, -.04, -.52, -4, -6, -6, AB), (.30, .08, -.46), "quieto"),
        "espejo": g("l", q(.11, .10, -.34, 22, 36, 82, RE), q(.20, -.01, -.52, 2, 0, 6, CA), q(.19, -.02, -.51, 2, 4, 14, CA), (.04, .02, -.56), "flota"),
        "pozo": g("ambas", q(.25, .20, -.41, 30, -16, 56, AP), q(.13, -.28, -.54, -40, 14, 26, P_), q(.12, -.33, -.51, -48, 16, 28, P_), (.32, .10, -.58), "tension"),
        "aplastar": g("ambas", q(.28, .08, -.43, 40, -6, 58, AB), q(.14, -.33, -.54, -36, 16, 30, GA), q(.07, -.36, -.52, -44, 24, 36, P_), (.34, -.10, -.62), "tension"),
        "cielo": g("ambas", q(.22, -.36, -.40, -50, 30, 40, AB), q(.20, .10, -.54, 46, -20, 30, AB), q(.26, .15, -.46, 60, -26, 36, AB), (.34, -.18, -.62), "ruge"),
    },
    "dru": {
        "semilla": g("r", q(.28, -.07, -.36, 28, 16, 34), q(.12, -.19, -.69, -34, 4, 10, AB), q(.14, -.23, -.62, -30, 4, 10, AB), (.24, -.05, -.57)),
        "aguijon": g("r", q(.31, -.20, -.30, -30, 36, 24, AP), q(.08, -.14, -.75, -82, -4, -8, AP), q(.09, -.15, -.67, -80, -2, -8, AP), (.22, -.19, -.50), "quieto"),
        "zarzal": g("r", q(.38, -.20, -.44, 8, 50, 70), q(.08, -.30, -.58, -36, -30, -20), q(-.08, -.30, -.54, -20, -52, -40), (.30, -.36, -.56), "tension"),
        "claro": g("r", q(.20, -.34, -.47, -30, 0, 20), q(.18, .08, -.50, 14, 0, 4), q(.18, .10, -.47, 20, 0, 4), (.24, -.14, -.60), "flota"),
        "llamada": g("r", q(.16, .08, -.38, 48, -8, -10), q(.26, -.09, -.60, -40, 34, 14), q(.29, -.14, -.55, -34, 46, 22), (.12, .12, -.56), "ruge"),
        "garra": g("r", q(.39, .05, -.36, 22, 40, 70, GA), q(.10, -.22, -.62, -48, -10, 14, GA), q(-.05, -.35, -.53, -62, -32, -22, GA), (.32, -.02, -.66), "tension"),
        "guardian": g("r", q(.27, -.23, -.42, -4, 0, 2), q(.20, .04, -.52, 0, 0, -18), q(.20, .02, -.50, 0, 0, -18), (.28, -.08, -.58), "respira"),
        "brote": g("l", q(.19, -.37, -.43, -40, 8, 62, AB), q(.14, -.05, -.49, 46, 0, 30, AB), q(.16, -.02, -.47, 50, -4, 24, RE), (.24, -.20, -.56), "flota"),
        "purificar": g("l", q(.05, -.14, -.40, 0, 0, 90, AB), q(.31, -.10, -.53, 20, 36, -8, AB), q(.37, -.12, -.48, 22, 44, -14, RE), (.12, -.04, -.60), "respira"),
        "manto": g("l", q(.32, .02, -.39, 72, 0, 0, RE), q(.26, -.28, -.47, 10, 0, 40, RE), q(.24, -.33, -.43, -2, 0, 44, RE), (.18, -.06, -.60)),
        "prado": g("l", q(.00, -.22, -.47, -10, 50, 70, RE), q(.39, -.18, -.49, -10, -40, 40, AB), q(.42, -.20, -.44, -12, -46, 36, AB), (.16, -.34, -.60), "orbita"),
        "raiz": g("pie", q(.21, -.02, -.40, 62, 10, 20), q(.14, -.39, -.60, -70, 0, 14), q(.14, -.42, -.57, -76, 0, 14), (.22, -.04, -.62), "tension"),
        "corteza": g("ambas", q(.25, -.40, -.45, -24, 30, 10, AB), q(.28, -.11, -.47, 34, -10, -30, P_), q(.26, -.09, -.45, 38, -14, -34, P_), (.38, -.24, -.52), "tension"),
        "piel": g("ambas", q(.07, -.23, -.38, 22, 56, 60), q(.35, -.20, -.51, 0, -30, -10), q(.38, -.22, -.47, -4, -34, -12), (.16, -.12, -.56), "respira"),
        "bramido": g("ambas", q(.22, -.11, -.34, 26, 50, 40, GA), q(.30, -.22, -.57, -36, -6, 30, AB), q(.40, -.24, -.50, -34, -16, 36, AB), (.36, -.06, -.52), "ruge"),
        "renacer": g("ambas", q(.06, -.35, -.45, -32, 40, 40, AB), q(.30, .05, -.49, 50, -10, -20, AB), q(.36, .10, -.43, 58, -16, -26, AB), (.08, -.10, -.62), "flota"),
        "prision": g("ambas", q(.39, -.13, -.45, 0, 30, 60), q(.10, -.20, -.56, 10, 40, -30, P_), q(.06, -.24, -.52, 12, 46, -36, P_), (.30, -.18, -.66), "tira"),
        "furia": g("ambas", q(.22, -.43, -.44, -72, 0, 30), q(.25, .03, -.50, 30, 0, 10, GA), q(.30, .09, -.43, 44, -6, 6, GA), (.20, -.24, -.66), "ruge"),
    },
}


def mas(v, d):
    return tuple(a + b for a, b in zip(v, d))


def lado_de(pose, sg, base_dedos=None):
    """(pos, rot, dedos) de la mano derecha, espejada si sg = -1."""
    p, r, d = pose
    return ((p[0] * sg, p[1], p[2]), (r[0], r[1] * sg, r[2] * sg), base_dedos or d)


def claves_golpe(prep, hit, fin, medio, atraso=0.0, fuerza=1.0, dedos=None):
    """Anticipa, se carga, acelera en arco, llega justo en P_CONTACTO, se pasa, arrastra y asienta."""
    p, h, f = prep, hit, fin
    atras = tuple(p[0][i] + (p[0][i] - h[0][i]) * 0.07 for i in range(3))
    pasa = tuple(h[0][i] + (f[0][i] - h[0][i]) * 0.3 for i in range(3))
    giro_pasa = tuple(h[1][i] + (f[1][i] - h[1][i]) * 0.45 for i in range(3))
    kk = [k(0, "out"), k(P_LISTO * (1 + atraso * 4), "out", p[0], p[1], dedos or p[2]),
          k(0.23 + atraso, "inout", atras, p[1], dedos or p[2])]
    if medio:
        kk.append(k(0.315 + atraso, "in", medio, tuple((a + b) / 2 for a, b in zip(p[1], h[1])), dedos or p[2]))
    kk += [k(P_CONTACTO, "in" if not medio else "lin", h[0], h[1], dedos or h[2]),
           k(0.50, "out", pasa, giro_pasa, dedos or h[2]),
           k(0.66, "inout", tuple(h[0][i] + (f[0][i] - h[0][i]) * fuerza for i in range(3)), f[1], dedos or h[2]),
           k(1, "inout")]
    return kk


def claves_bucle(p, r, d, vivo, sg):
    """Bucle de carga: sale y vuelve a la pose de preparación, con el carácter del gesto."""
    a = {"respira": [(0, .006, 0), (0, .002, .003), (1.5, 0, 0)],
         "tension": [(.004, .005, .008), (-.004, -.003, .011), (3, 2, -2)],
         "gira": [(.014, .004, 0), (-.012, -.004, .004), (0, 6, 9)],
         "orbita": [(.012, .012, 0), (-.012, .004, 0), (2, 5, -5)],
         "chispea": [(.008, -.006, .002), (-.007, .008, -.002), (-3, 3, 4)],
         "flota": [(0, .018, 0), (0, -.010, 0), (3, -2, 2)],
         "tira": [(.012, 0, .014), (.004, -.004, .006), (-2, 0, 4)],
         "ruge": [(.008, .010, .012), (-.008, .004, .014), (6, 0, -4)],
         "sella": [(-.004, .002, -.006), (.004, -.002, .002), (0, -8, 0)],
         "quieto": [(0, .002, .001), (0, -.001, 0), (.6, 0, 0)]}[vivo]
    uno = mas(p, (a[0][0] * sg, a[0][1], a[0][2]))
    dos = mas(p, (a[1][0] * sg, a[1][1], a[1][2]))
    gira = (a[2][0], a[2][1] * sg, a[2][2] * sg)
    return [k(0, "inout", p, r, d), k(0.34, "inout", uno, mas(r, gira), d),
            k(0.68, "inout", dos, mas(r, tuple(-x * 0.6 for x in gira)), d), k(1, "inout", p, r, d)]


def pistas_de(fam, claves):
    return {s: Pista(v, base_de(fam, s)) for s, v in claves.items()}


def gesto_tecnica(esq, clase, nombre, datos):
    lado, prep, hit, fin, medio, vivo = datos
    fam = "escudo" if lado == "escudo" else BASES_CLASE[clase]
    manos = {}  # lado -> (prep, hit, fin, medio, atraso)
    der = (lado_de(prep, 1), lado_de(hit, 1), lado_de(fin, 1), medio, 0.0)
    izq_medio = (-medio[0], medio[1], medio[2]) if medio else None
    izq = (lado_de(prep, -1), lado_de(hit, -1), lado_de(fin, -1), izq_medio, 0.0)
    if lado == "r":
        manos["r"] = der
    elif lado == "l":
        manos["l"] = izq
    elif lado == "escudo":  # la izquierda lleva el escudo; sin escudo pega la derecha
        manos["l"] = tuple(lado_de(x, -1, "escudo") for x in (prep, hit, fin)) + (izq_medio, 0.0)
        manos["r"] = der
    elif lado == "ambas":  # la izquierda va un pelo atrás
        manos["r"], manos["l"] = der, izq[:4] + (0.015,)
    else:  # pie: la derecha manda y la izquierda solo contrapesa
        base = base_de(fam, "l")
        suave = [((base[0].x + (x[0][0] - base[0].x) * 0.45, base[0].y + (x[0][1] - base[0].y) * 0.45,
                   base[0].z + (x[0][2] - base[0].z) * 0.45), tuple(base[1]), "punio") for x in izq[:3]]
        manos["r"], manos["l"] = der, tuple(suave) + (None, 0.02)
    golpes = {s: claves_golpe(v[0], v[1], v[2], v[3], v[4]) for s, v in manos.items()}
    cargas, bucles = {}, {}
    for s, v in manos.items():
        sg = 1 if s == "r" else -1
        p, r, d = v[0]
        base = base_de(fam, s)
        antes = tuple(base[0][i] - (p[i] - base[0][i]) * 0.10 for i in range(3))
        giro_antes = tuple(base[1][i] - (r[i] - base[1][i]) * 0.08 for i in range(3))
        cargas[s] = [k(0, "out"), k(0.24, "inout", antes, giro_antes, d),
                     k(0.82, "out", mas(p, (0, .008, .006)), r, d), k(1, "inout", p, r, d)]
        bucles[s] = claves_bucle(p, r, d, vivo, sg)
    cid = f"tec__{clase}_{nombre}"
    hornear(esq, cid, fam, pistas_de(fam, golpes), 0.5, P_CONTACTO, solo=True)
    hornear(esq, cid + "__carga", fam, pistas_de(fam, cargas), 0.8, None, fps=14, solo=True)
    hornear(esq, cid + "__carga_bucle", fam, pistas_de(fam, bucles), 1.0, None, fps=LENTO, solo=True)


# ---------------- definitivas: una por clase y poder
DEFINITIVAS = {  # prep, contacto, arrastre (mano derecha), curva del medio
    "lluvia_meteoritos": (q(.16, .14, -.44, 70, 0, 6, AB), q(.20, -.24, -.60, -80, 0, 14, P_), q(.22, -.34, -.52, -100, 0, 16, P_), (.26, .10, -.60)),
    "forma_elemental": (q(.03, -.14, -.36, 40, 40, 70, P_), q(.36, -.08, -.52, 20, -24, -30, AB), q(.42, -.12, -.46, 10, -36, -38, AB), (.10, -.02, -.58)),
    "dragon": (q(.26, -.36, -.40, -50, 10, 30, GA), q(.14, .03, -.62, 14, -10, -10, GA), q(.18, .10, -.50, 40, -14, -16, GA), (.34, -.20, -.64)),
    "tormenta_devastadora": (q(.34, .09, -.38, 44, 30, 40, AP), q(.08, -.16, -.66, -74, -8, -6, AP), q(-.02, -.28, -.55, -96, -20, -16, AP), (.30, .12, -.60)),
}
CLASE_DEF = {  # cómo lo hace cada clase: corrimiento, giro, dedos, mano izquierda (cuánto acompaña, atraso)
    "gue": ((0.02, -.02, 0.0), (-12, 0, 8), "agarre", (0.45, 0.04)),
    "ase": ((0.03, -.05, 0.02), (-30, 10, 30), "agarre", (0.9, 0.0)),
    "nin": ((-.05, -.01, -.02), (6, 24, -30), "sello", (1.0, 0.0)),
    "arc": ((0.0, .025, 0.0), (10, 0, -16), "abierta", (0.85, 0.02)),
    "men": ((0.05, .01, 0.03), (16, -26, 20), "apunta", (0.7, 0.06)),
    "dru": ((0.04, -.03, -.02), (-4, 14, 24), "garra", (1.0, 0.03)),
}


def definitivas(esq):
    for clase, (corr, giro, dedos, (cuanto, atraso)) in CLASE_DEF.items():
        fam = BASES_CLASE[clase]
        for poder, (prep, hit, fin, medio) in DEFINITIVAS.items():
            pistas = {}
            for s, sg in (("r", 1), ("l", -1)):
                poses = []
                for p, r, d in (prep, hit, fin):
                    p = mas(p, corr)
                    d = d if clase == "arc" else dedos
                    if clase == "gue" and s == "r":
                        d = "agarre"
                    if s == "l":
                        base = base_de(fam, "l")[0]
                        p = (p[0], base.y + (p[1] - base.y) * cuanto, p[2])
                    poses.append(lado_de((p, mas(r, giro), d), sg))
                m = (medio[0] * sg, medio[1], medio[2])
                c = 0.55
                p, h, f = poses
                a = atraso if s == "l" else 0.0
                pistas[s] = [k(0, "out"), k(0.24 + a, "out", p[0], p[1], p[2]), k(0.36 + a, "inout", mas(p[0], (0, .012, .012)), p[1], p[2]),
                             k(0.46 + a, "in", m, tuple((x + y) / 2 for x, y in zip(p[1], h[1])), h[2]), k(c, "lin", h[0], h[1], h[2]),
                             k(0.70, "out", f[0], f[1], f[2]), k(1, "inout")]
            hornear(esq, f"ult_{clase}_{poder}", fam, pistas_de(fam, pistas), 0.9, 0.55)


# ---------------- lanzamiento cargado propio de cada familia de arma
# mano(s) que cargan: (pos, rot, dedos o None = los del elemento)
CARGA_FAMILIA = {
    "escudo": {"r": ((.33, -.08, -.42), (10, -22, -40), "agarre")},
    "espada": {"r": ((.20, .02, -.46), (26, 6, 20), "agarre")},
    "mandoble": {"r": ((.15, -.07, -.48), (-6, 16, 44), "agarre")},
    "daga": {"r": ((.30, -.16, -.40), (-100, -10, -16), "agarre")},
    "varita": {"r": ((.20, -.14, -.46), (-42, 20, 22), "varita")},
    "baston": {"r": ((.19, -.19, -.50), (-28, 4, 30), "agarre"), "l": ((-.13, -.14, -.52), (46, 54, 162), None)},
    "orbe": {"r": ((.17, -.20, -.44), (20, 14, -20), "agarre"), "l": ((-.14, -.09, -.50), (30, -18, 46), None)},
    "arco": {"r": ((.16, -.12, -.48), (30, 14, 28), None)},
    "manos": {"r": ((.15, -.12, -.48), (30, 16, -40), None), "l": ((-.15, -.12, -.48), (30, -16, 40), None)},
}


def cargas_por_familia(esq):
    elementos = [n[len("spell_charge_"):] for n in CLIPS if n.startswith("spell_charge_")]
    claves_el = {e: CLIPS["spell_charge_" + e]["l"][-1] for e in elementos}
    medio_p = sum((c[2] for c in claves_el.values()), V(0, 0, 0)) / len(elementos)
    medio_r = sum((c[3] for c in claves_el.values()), V(0, 0, 0)) / len(elementos)
    for fam, manos in CARGA_FAMILIA.items():
        for el in elementos:
            dp, dr = claves_el[el][2] - medio_p, claves_el[el][3] - medio_r
            entrada, vivo = {}, {}
            for s, (p, r, d) in manos.items():
                sg = 1 if s == "r" else -1
                fin_p = V(*p) + V(-dp.x * sg, dp.y, dp.z)
                fin_r = V(*r) + V(dr.x, -dr.y * sg * 0.5, -dr.z * sg * 0.5)
                dedos = d or claves_el[el][4]
                base = base_de(fam, s)
                mitad = base[0].lerp(fin_p, 0.6) + V(0.05 * sg, 0.015, 0.01)
                entrada[s] = [k(0, "inout"), k(0.55, "inout", mitad, V(*base[1]).lerp(fin_r, 0.6), dedos), k(1, "inout", fin_p, fin_r, dedos)]
                vivo[s] = claves_bucle(tuple(fin_p), tuple(fin_r), dedos,
                                       {"fuego": "tension", "hielo": "quieto", "electricidad": "chispea", "oscuridad": "tira",
                                        "arcano": "orbita", "gravedad": "flota"}[el], sg)
            hornear(esq, f"{fam}__spell_charge_{el}", fam, pistas_de(fam, entrada), 0.8, None, fps=14, solo=True)
            hornear(esq, f"{fam}__spell_charge_{el}_bucle", fam, pistas_de(fam, vivo), 1.0, None, fps=LENTO, solo=True)
        suelta = {}
        for s, (p, r, d) in manos.items():
            sg = 1 if s == "r" else -1
            atras = V(*p) + V(0.05 * sg, 0.03, 0.07)
            golpe_p = V(0.10 * sg, -0.13 + (0.03 if len(manos) > 1 else 0), -0.70)
            golpe_r = {"escudo": V(-70, -6, -14), "espada": V(-84, 4, 6), "mandoble": V(-76, 0, -4), "daga": V(-92, 0, 0),
                       "varita": V(-80, 12, 10), "baston": V(-48, 4, 16) if s == "r" else V(20, 40, 150),
                       "orbe": V(24, -10, 30) if s == "r" else V(34, -16, 14), "arco": V(36, 8 * sg, 10 * sg),
                       "manos": V(34, 14 * sg, -20 * sg)}[fam]
            dedos = d or "abierta"
            suelta[s] = [k(0, "out", p, r, dedos), k(0.14, "out", atras, r, dedos), k(0.34, "in", golpe_p, golpe_r, dedos),
                         k(0.56, "out", golpe_p + V(0.004 * sg, -0.02, 0.02), golpe_r + V(-4, 0, 0), dedos), k(1, "inout")]
        hornear(esq, f"{fam}__spell_release", fam, pistas_de(fam, suelta), 0.36, 0.34, solo=True)


# ================================================================ GLB liviano
def compactar(ruta):
    """El exportador escribe 138 pistas por clip: se sacan las que no cambian nada del reposo (y con eso el brazo que
    no participa), y los datos repetidos se guardan una sola vez."""
    d = open(ruta, "rb").read()
    n = struct.unpack_from("<I", d, 12)[0]
    j = json.loads(d[20:20 + n])
    binario = d[28 + n:]
    ancho = {"SCALAR": 1, "VEC2": 2, "VEC3": 3, "VEC4": 4, "MAT4": 16}
    tam = {5121: 1, 5123: 2, 5125: 4, 5126: 4}
    viejos, vistas = j["accessors"], j["bufferViews"]
    nuevos, vistas_n, datos, hechos = [], [], bytearray(), {}

    def crudo(i):
        a = viejos[i]
        v = vistas[a["bufferView"]]
        paso = ancho[a["type"]] * tam[a["componentType"]]
        assert v.get("byteStride", paso) == paso
        de = v.get("byteOffset", 0) + a.get("byteOffset", 0)
        return binario[de:de + paso * a["count"]]

    def copiar(i):
        a, b = viejos[i], crudo(i)
        clave = (b, a["type"], a["componentType"], a.get("normalized", False))
        if clave not in hechos:
            datos.extend(b"\0" * (-len(datos) % 4))
            vistas_n.append({"buffer": 0, "byteOffset": len(datos), "byteLength": len(b)})
            datos.extend(b)
            nuevos.append({k: v for k, v in a.items() if k not in ("byteOffset", "name")} | {"bufferView": len(vistas_n) - 1})
            hechos[clave] = len(nuevos) - 1
        return hechos[clave]

    reposo = {"translation": [0, 0, 0], "rotation": [0, 0, 0, 1], "scale": [1, 1, 1]}
    for anim in j["animations"]:
        canales, muestras = [], []
        for c in anim["channels"]:
            muestra = anim["samplers"][c["sampler"]]
            camino = c["target"]["path"]
            quieto = j["nodes"][c["target"]["node"]].get(camino, reposo[camino])
            b = crudo(muestra["output"])
            valores = struct.unpack(f"<{len(b) // 4}f", b)
            m = len(quieto)
            signo = 1
            if camino == "rotation" and sum(x * y for x, y in zip(valores[:4], quieto)) < 0:
                signo = -1
            if all(abs(valores[i] * signo - quieto[i % m]) < 2e-4 for i in range(len(valores))):
                continue
            canales.append({"sampler": len(muestras), "target": c["target"]})
            muestras.append(muestra | {"input": copiar(muestra["input"]), "output": copiar(muestra["output"])})
        anim["channels"], anim["samplers"] = canales, muestras
    for malla in j.get("meshes", []):
        for prim in malla["primitives"]:
            prim["attributes"] = {k: copiar(v) for k, v in prim["attributes"].items()}
            if "indices" in prim:
                prim["indices"] = copiar(prim["indices"])
    for piel in j.get("skins", []):
        if "inverseBindMatrices" in piel:
            piel["inverseBindMatrices"] = copiar(piel["inverseBindMatrices"])
    datos.extend(b"\0" * (-len(datos) % 4))
    j["accessors"], j["bufferViews"], j["buffers"] = nuevos, vistas_n, [{"byteLength": len(datos)}]
    texto = json.dumps(j, separators=(",", ":")).encode()
    texto += b" " * (-len(texto) % 4)
    with open(ruta, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, 28 + len(texto) + len(datos)))
        f.write(struct.pack("<I4s", len(texto), b"JSON") + texto)
        f.write(struct.pack("<I4s", len(datos), b"BIN\0") + bytes(datos))


def main():
    esq = Esqueleto()
    generales(esq)
    for fam in FAMILIAS:
        comunes_por_familia(esq, fam)
    for fam in ("escudo", "espada"):
        for nombre, seg, c in (("slash_1", 0.48, 0.42), ("slash_2", 0.48, 0.42), ("slash_3", 0.64, 0.45), ("heavy_release", 0.6, 0.24)):
            base = base_de(fam, "r")
            kk = [list(x) for x in CLIPS[nombre]["r"]]
            if nombre != "heavy_release":
                kk = asentar(anticipar(kk, base), base)
            hornear(esq, f"{fam}__{nombre}", fam,
                    {"r": Pista(kk, base), "l": Pista(acompana(fam, c, 1.0 if fam == "escudo" else 1.3), base_de(fam, "l"))}, seg, c)
        hornear(esq, f"{fam}__heavy_charge", fam, {"r": Pista([list(x) for x in CLIPS["heavy_charge"]["r"]], base_de(fam, "r"))}, 0.9)
        bucle(esq, f"{fam}__heavy_charge", fam, {"r": CLIPS["heavy_charge"]["r"][-1]}, 1.0, 0.0035)
    ataques_mandoble(esq)
    ataques_daga(esq)
    ataques_orbe(esq)
    ataques_distancia(esq)
    for nombre, seg, c in (("punch_1", 0.48, 0.42), ("punch_2", 0.48, 0.42), ("punch_3", 0.64, 0.46), ("punch_heavy", 0.6, 0.28)):
        de_tabla(esq, f"manos__{nombre}", "manos", CLIPS[nombre], seg, c, suaviza=False)
    de_tabla(esq, "manos__punch_charge", "manos", CLIPS["punch_charge"], 0.9, None, suaviza=False)
    bucle(esq, "manos__punch_charge", "manos", {s: v[-1] for s, v in CLIPS["punch_charge"].items()}, 1.0, 0.0035)

    for clase, gestos in GESTOS.items():
        for nombre, datos in gestos.items():
            gesto_tecnica(esq, clase, nombre, datos)
    definitivas(esq)
    cargas_por_familia(esq)

    bpy.context.scene.render.fps = FPS
    bpy.context.scene.frame_set(0)
    bpy.ops.object.select_all(action="DESELECT")
    for o in (esq.ob, *esq.ob.children):
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=SALIDA, export_format="GLB", use_selection=True, export_yup=True,
                              export_materials="NONE", export_animations=True, export_animation_mode="NLA_TRACKS",
                              export_force_sampling=True, export_optimize_animation_size=True,
                              export_anim_slide_to_zero=True, export_image_format="NONE")
    compactar(SALIDA)
    print(f"clips {len(CLIPS_HECHOS)} cuadros {sum(n + 1 for n in CLIPS_HECHOS.values())} huesos {len(esq.rep)}")
    print("máximos: muñeca %.1f°, codo %.1f°, z más atrasada en contacto %.3f" %
          (NUMEROS["muneca"], NUMEROS["codo"], NUMEROS["z_contacto"]))
    print("GLB", SALIDA, os.path.getsize(SALIDA) // 1024, "KB")


if __name__ == "__main__":
    main()
