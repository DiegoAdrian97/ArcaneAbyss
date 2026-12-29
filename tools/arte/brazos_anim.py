"""Animaciones en primera persona: esqueleto completo con cinemática inversa, clips por familia de arma a 30 cuadros.

  flock /tmp/pesado.lock nice -n 5 /home/claude/bl/bin/python tools/arte/brazos_anim.py
Lee las poses clave de src/player/viewmodel_poses.gd (una sola fuente) y los dedos de assets/models/fp/brazos.glb.
Sale assets/models/fp/brazos_anim.glb. No renderiza nada.

Cadena por lado: hombro > brazo > antebrazo > torsion > mano > (arma, dedos).
`arma` es el marco del mango (lo que sigue el arma); `mano` es la muñeca ya limitada.
Huesos sueltos: `dato` = (peso de la base, 1 si el brazo participa, instante del contacto) y `base` = base nominal.
Todo se escribe en espacio de cámara de Godot (x derecha, y arriba, -z adelante).
"""
import math
import os
import re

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


def cuadros_para(seg, c):
    n0 = max(4, round(seg * FPS))
    if c is None or not 0 < c < 1:
        return n0
    return min(range(n0, n0 + 4), key=lambda n: abs(round(c * n) / n - c))


def hornear(esq, nombre, fam, pistas, seg, contacto=None, mandoble=False, temblor=0.0):
    """pistas: {"r": Pista, "l": Pista}; las que faltan quedan en la base."""
    base_r, base_l, sost = FAMILIAS[fam]
    mandoble = mandoble or fam == "mandoble"
    n = cuadros_para(seg, contacto)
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
        cuadros.append(esq.locales(mundo, dedos))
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

    bpy.context.scene.render.fps = FPS
    bpy.context.scene.frame_set(0)
    bpy.ops.object.select_all(action="DESELECT")
    for o in (esq.ob, *esq.ob.children):
        o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=SALIDA, export_format="GLB", use_selection=True, export_yup=True,
                              export_materials="NONE", export_animations=True, export_animation_mode="NLA_TRACKS",
                              export_force_sampling=True, export_optimize_animation_size=True,
                              export_anim_slide_to_zero=True, export_image_format="NONE")
    print(f"clips {len(CLIPS_HECHOS)} cuadros {sum(n + 1 for n in CLIPS_HECHOS.values())} huesos {len(esq.rep)}")
    print("máximos: muñeca %.1f°, codo %.1f°, z más atrasada en contacto %.3f" %
          (NUMEROS["muneca"], NUMEROS["codo"], NUMEROS["z_contacto"]))
    print("GLB", SALIDA, os.path.getsize(SALIDA) // 1024, "KB")


if __name__ == "__main__":
    main()
