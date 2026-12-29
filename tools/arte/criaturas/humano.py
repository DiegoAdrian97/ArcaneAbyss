"""Persona con ropa sobre bipedo.py (bandidos, guardia y gente de Las Agujas) y el armazón de sus clips. El cuerpo es
común; la ropa, las armas, la postura, el andar y cada golpe los pone la familia (cuerpo_<familia>.py)."""
import numpy as np

import bipedo as bp
import core
import garb
import sdf
from bipedo import E, arc, v
from fam_util import hand, ring, sleeve


def joints(k=1.0, shoulder=0.19, hip=0.10, stance=0.135, stoop=0.0, arm=1.0):
    """k: estatura (1 = 1,80 m). stoop: cuánto se adelanta la cabeza y se curva la espalda."""
    J = dict(root=(0, 0, 0), hips=(0, 0.3 * stoop, 0.98), spine=(0, 0.6 * stoop, 1.11), chest=(0, 0.6 * stoop, 1.30),
             head=(0, -0.01 - stoop, 1.56 - 0.5 * stoop))
    top = 1.46 - 0.25 * stoop
    for s, x in (("l", 1), ("r", -1)):
        e = (x * (shoulder + 0.09), 0.01, top - 0.27 * arm)
        h = (x * (shoulder + 0.115), -0.06, top - 0.53 * arm)
        J.update({f"upperarm.{s}": (x * shoulder, 0.3 * stoop, top), f"lowerarm.{s}": e, f"hand.{s}": h,
                  f"handslot.{s}": (h[0], h[1] - 0.02, h[2] - 0.07),
                  f"upperleg.{s}": (x * hip, 0.3 * stoop, 0.94), f"lowerleg.{s}": (x * (hip + stance) / 2, -0.02, 0.52),
                  f"foot.{s}": (x * stance, 0.02, 0.09), f"toes.{s}": (x * (stance + 0.005), -0.13, 0.03)})
    return {n: tuple(np.round(np.array(p, float) * (k, k, k), 4)) for n, p in J.items()}


def base_mats(**kw):
    m = dict(
        skin=dict(c="b4856c", c2="855a48", kind="hide", rough=0.55, hi=0.45, bump=0.35, cav=0.75),
        hair=dict(c="24160e", c2="3c2718", kind="fur", rough=0.72),
        leather=dict(c="5a3820", c2="34200f", kind="hide", rough=0.6, hi=0.75),
        dleather=dict(c="33221a", c2="1c120c", kind="hide", rough=0.55, hi=0.8),
        pants=dict(c="3c342a", c2="262018", kind="cloth", rough=0.94),
        linen=dict(c="8f816a", c2="5f5442", kind="cloth", rough=0.93, burn_hem=0.012),
        steel=dict(c="9a9aa2", c2="5e5e66", kind="metal", rough=0.34, metal=0.95, rust="4a3226", rusty=0.45),
        iron=dict(c="55504c", c2="34302e", kind="metal", rough=0.5, metal=0.85, hi=0.85, rust="6a3a20", rusty=0.75),
        brass=dict(c="c09040", c2="7a5520", kind="metal", rough=0.32, metal=0.95, hi=1.0, rust="3c5040", rusty=0.4),
        copper=dict(c="b4653a", c2="70361e", kind="metal", rough=0.36, metal=0.92, hi=0.9, rust="3a6a5a", rusty=0.45),
        wood=dict(c="4e3420", c2="2e1e12", kind="bone", rough=0.75, bump=1.6),
        rope=dict(c="9a8055", c2="6a5434", kind="cloth", rough=0.95),
        dark=dict(c="140e0b", rough=1.0))
    m.update(kw)
    return m


class Gente:
    """Ayuda para armar partes rígidas. `menos` escala el presupuesto de triángulos."""

    def __init__(self, c, J, menos=0.72):
        self.c, self.J, self.menos, self.pre = c, J, menos, ""
        self.H = {k: np.array(x, float) for k, x in J.items()}

    def part(self, name, bone, tris, mat, voxel=0.0065, k=0.012, noise=((0.0015, 45, 1),), **kw):
        return self.c.body(self.pre + name, voxel, int(tris * self.menos), mat, bone=bone, rigid=bone, k=k, noise=noise, **kw)

    def tube(self, name, path, radii, bone, mat, seg=5, closed=False):
        radii = list(radii) if isinstance(radii, (list, tuple)) else radii
        self.c.sheet(sdf.tube(name, path, radii, bone, mat, seg=seg, closed=closed))

    def belt(self, name, centre, rx, ry, r, bone, mat):
        self.tube(name, ring(centre, rx, ry, 30), r, bone, mat, closed=True)

    def torso(self, mat="linen", w=1.0, d=1.0, belly=1.0, pants="pants"):
        """Pecho, vientre y cadera. w/d: ancho y fondo; belly: panza."""
        H = self.H
        hp, sp, ch = H["hips"], H["spine"], H["chest"]
        k = ch[2] / 1.30
        to = self.part("torso", "chest", 750, mat, 0.0085, 0.04, ((0.003, 22, 2),))
        to.cap(sp + (0, 0, 0.07 * k), ch + (0, 0, 0.02), 0.105 * w, 0.135 * w, squash=(1.1, 0.8 * d, 1.0))
        to.ell(ch + (0, -0.005, 0.08 * k), (0.170 * w, 0.118 * d, 0.12 * k))
        sh = H["upperarm.l"][0] - 0.03
        to.cap((-sh, ch[1], H["upperarm.l"][2]), (sh, ch[1], H["upperarm.l"][2]), 0.056 * w)
        ab = self.part("vientre", "spine", 260, mat, 0.009, 0.03)
        ab.cap(hp + (0, 0, 0.07), sp + (0, 0, 0.08), 0.110 * w * belly, 0.103 * w, squash=(1.1, 0.8 * d * belly, 1.0))
        pv = self.part("cadera", "hips", 250, pants, 0.009, 0.04)
        pv.ell(hp + (0, 0.01, 0.0), (0.135 * w, 0.105 * d, 0.10))

    def o(self):
        """Centro de la cabeza."""
        return self.H["head"] + (0, -0.005, 0.105 * self.H["chest"][2] / 1.30)

    def opcion(self, nombre, hacer):
        """Lo que arme `hacer` queda en el nodo `nombre` (cara_b, toca_a…): src/enemies/variedad.gd prende uno por grupo."""
        self.pre = nombre + ":"
        hacer()
        self.pre = ""

    def tube_o(self, name, *a, **kw):
        self.tube(self.pre + name, *a, **kw)

    def caras(self, jaws=(1.0, 1.0, 1.0)):
        """Tres caras: la llana, la de nariz larga y ceja hundida, y la ancha de pómulos marcados."""
        rasgos = (dict(nose=1.0, brow=1.0, cheek=0.0, ancho=1.0, largo=1.0),
                  dict(nose=1.35, brow=1.4, cheek=0.0, ancho=0.92, largo=1.10),
                  dict(nose=0.75, brow=0.85, cheek=1.0, ancho=1.10, largo=0.93))
        for letra, jaw, r in zip("abc", jaws, rasgos):
            self.opcion("cara_" + letra, lambda: self.cara(jaw, **r))

    def cara(self, jaw, nose, brow, cheek, ancho, largo):
        o = self.o()

        def p(x, y, z):
            return o + (x * ancho, y, z * largo)
        nk = self.part("cuello", "head", 90, "skin", 0.0055, 0.008)
        nk.cap(p(0, 0.015, -0.19), p(0, 0.003, -0.07), 0.052 * jaw, 0.046)
        hd = self.part("rostro", "head", 800, "skin", 0.0044, 0.016, ())
        hd.ell(p(0, 0, 0), (0.082 * ancho, 0.096, 0.110 * largo))
        hd.ell(p(0, -0.040, -0.060), (0.060 * jaw, 0.052, 0.040))
        hd.cap(p(-0.045, -0.077, 0.030), p(0.045, -0.077, 0.030), 0.014 * brow)
        hd.cap(p(0, -0.093, 0.020), p(0, -0.100 - 0.013 * nose, -0.023 * nose), 0.009, 0.016 * (0.6 + 0.4 * nose), k=0.008)
        for x in (-1, 1):
            hd.ell(p(x * 0.032, -0.093, 0.010), (0.019, 0.018, 0.012), sub=True, k=0.008)
            hd.ell(p(x * 0.084, 0.010, 0.0), (0.012, 0.022, 0.030))
            if cheek:
                hd.ell(p(x * 0.050, -0.066, -0.018), (0.026, 0.026, 0.020))
        hd.cap(p(-0.022, -0.091, -0.051), p(0.022, -0.091, -0.051), 0.004, sub=True, k=0.003, mat="dark")
        for x in (-1, 1):
            self.part(f"ojo{x}", "head", 36, "dark", 0.003, 0.001, ()).ell(p(x * 0.032, -0.081, 0.009), (0.010, 0.006, 0.0058))

    def barbas(self):
        """a: corta con bigote; b: larga en punta."""
        o = self.o()
        for letra, low, r in (("a", -0.130, 0.020), ("b", -0.235, 0.030)):
            def hacer():
                bd = self.part("vello", "head", 240, "hair", 0.0048, 0.01, ((0.004, 70, 6),))
                for x in (-1, 1):
                    bd.cap(o + (x * 0.058, -0.038, -0.050), o + (0, -0.086, -0.087), 0.017, 0.027)
                bd.cap(o + (0, -0.082, -0.087), o + (0, -0.088, low), r, 0.005)
                bd.cap(o + (-0.030, -0.095, -0.040), o + (0.030, -0.095, -0.040), 0.009)
            self.opcion("barba_" + letra, hacer)

    def pelo(self, estilo="corto"):
        o = self.o()
        hr = self.part("pelo", "head", 300, "hair", 0.0055, 0.015, ((0.006, 40, 8),))
        if estilo == "cresta":
            hr.limb([o + (0, -0.07, 0.10), o + (0, 0.0, 0.15), o + (0, 0.08, 0.10), o + (0, 0.11, 0.0)], [0.014, 0.028, 0.026, 0.010])
            return
        if estilo == "rapado":
            hr.ell(o + (0, 0.008, 0.018), (0.087, 0.099, 0.099))
            hr.ell(o + (0, -0.070, -0.015), (0.100, 0.085, 0.100), sub=True, k=0.006)
            return
        hr.ell(o + (0, 0.018, 0.030), (0.094, 0.102, 0.100))
        hr.ell(o + (0, -0.085, -0.020), (0.092, 0.076, 0.100), sub=True, k=0.008)
        if estilo == "melena":
            for x in (-1, 0, 1):
                hr.limb([o + (x * 0.065, 0.05, 0.03), o + (x * 0.095, 0.075, -0.09), o + (x * 0.085, 0.085, -0.20)], [0.045, 0.036, 0.008])
        if estilo == "rodete":
            hr.ell(o + (0, 0.115, 0.035), (0.050, 0.048, 0.050))

    def cofia(self, mat="wrap", nudo=True):
        """Pañuelo o cofia ceñida."""
        o = self.o()
        cf = self.part("cofia", "head", 320, mat, 0.0055, 0.012, ((0.003, 40, 4),))
        cf.ell(o + (0, 0.010, 0.030), (0.101, 0.111, 0.100))
        cf.ell(o + (0, -0.095, -0.030), (0.105, 0.085, 0.095), sub=True, k=0.006)
        if nudo:
            cf.ell(o + (0.035, 0.115, -0.010), (0.030, 0.028, 0.026))
            cf.limb([o + (0.035, 0.12, -0.02), o + (0.07, 0.14, -0.12)], [0.020, 0.004])

    def arms(self, sleeve_mat="linen", r=(0.058, 0.046, 0.033), bracer="leather", glove="skin", size=1.05, tris=200):
        for s, x in (("l", 1), ("r", -1)):
            a, e, h = self.H[f"upperarm.{s}"], self.H[f"lowerarm.{s}"], self.H[f"hand.{s}"]
            up = self.part(f"brazo_{s}", f"upperarm.{s}", tris, sleeve_mat, 0.007, 0.02, ((0.003, 24, 3),))
            up.cap(a + (-x * 0.012, 0, -0.005), e, r[0], r[1])
            lo = self.part(f"antebrazo_{s}", f"lowerarm.{s}", tris, sleeve_mat, 0.006, 0.015, ((0.002, 28, 4),))
            lo.cap(e, h + (0, 0, 0.01), r[1], r[2])
            if bracer:
                br = self.part(f"brazal_{s}", f"lowerarm.{s}", 180, bracer, 0.005, 0.006)
                br.cap(e + (h - e) * 0.34, h + (0, 0, 0.022), r[1] * 0.92, r[2] * 1.15)
                for u in (0.45, 0.8):
                    rr = r[1] * (0.93 - 0.2 * u)
                    self.belt(f"hebilla_{s}{int(u * 100)}", e + (h - e) * u, rr, rr, 0.0048, f"lowerarm.{s}", "dleather")
            hand(self.c, f"mano_{s}", f"hand.{s}", h, down=(0, -0.3, -1), side=(0, -1, 0), mat=glove,
                 tris=int(260 * self.menos), size=size)

    def legs(self, pants="pants", boot="leather", r=(0.080, 0.054, 0.040), toe=1.0):
        for s, x in (("l", 1), ("r", -1)):
            hp, kn, an = self.H[f"upperleg.{s}"], self.H[f"lowerleg.{s}"], self.H[f"foot.{s}"]
            th = self.part(f"muslo_{s}", f"upperleg.{s}", 220, pants, 0.0085, 0.02, ((0.004, 18, 4),))
            th.cap(hp, kn, r[0], r[1])
            sh = self.part(f"pierna_{s}", f"lowerleg.{s}", 180, pants, 0.008, 0.02, ((0.003, 22, 5),))
            sh.cap(kn, an + (0, 0, 0.10), r[1], r[2])
            bt = self.part(f"cana_{s}", f"lowerleg.{s}", 220, boot, 0.0065, 0.008)
            bt.cap(kn + (an - kn) * 0.38, an + (0, 0, 0.02), r[1] * 1.14, r[2] * 1.2)
            bt.torus(tuple(kn + (an - kn) * 0.38), r[1] * 1.06, 0.014)
            ft = self.part(f"bota_{s}", f"foot.{s}", 260, boot, 0.006, 0.02)
            ft.cap(an + (0, 0.005, 0.0), (an[0], 0.02, 0.060), min(r[2] * 1.25, 0.062), min(r[2] * 1.3, 0.060))
            ft.cap((an[0], 0.03, 0.050), (an[0] + x * 0.008, -0.14 * toe, 0.038), min(r[2] * 1.28, 0.062), 0.035 * toe, squash=(1.0, 1.0, 0.72))
            ft.box((an[0], -0.04, 0.012), (r[2] * 1.3, 0.125 * toe, 0.012), round_=0.006, mat="dark")

    def skirt(self, name, levels, mat, **kw):
        self.c.sheet(garb.robe(name, self.J, levels, mat, **kw))


# ------------------------------------------------------------------ clips
KEYS = ("r", "l", "ar", "al", "turn", "lean", "z", "y", "head")


def animar(c, st, own=None):
    """st: dict con la postura de guardia (hands, aim, crouch, lean, twist, head, spread, lead), el andar (walk, run), los
    golpes (atk) y cómo cae (fall). own(name, t, x, P): lo propio de la familia, encima de todo."""
    def pose(name, t, x):
        P = make(st, name, t, x)
        if own:
            own(name, t, x, P)
        return P
    c.clips = lambda rig: bp.clips(rig, pose, ground=lambda D, pos: c.ground(D, pos) - 0.012, apoyar=("death", "spawn"))


def make(st, name, t, x):
    P = bp.Pose()
    s, TAU = np.sin, bp.TAU
    hands = {k: v(*st["hands"][k]) for k in "lr"}
    aim = {k: v(*a) for k, a in st.get("aim", {}).items()}
    crouch, lean, twist, head = st.get("crouch", 0.02), st.get("lean", 0.0), st.get("twist", 0.0), st.get("head", 0.0)
    off = v(0, 0, -crouch)
    spine, chest, hips, hd = v(lean, 0, 0), v(0, twist, 0), v(0, 0, 0), v(head, -twist, 0)
    lead, spread = st.get("lead", 0.0), st.get("spread", 0.0)
    feet = dict(l=v(spread, -lead, 0), r=v(-spread, lead, 0))
    if name == "idle":
        b = s(TAU * t)
        off += (st.get("weight", 0.015) * b, 0, 0.006 * s(2 * TAU * t))
        chest += (0.022 * b, 0.03 * s(TAU * t + 1), 0)
        hd += (0.02 * s(TAU * t + 2), 0.22 * s(TAU * t + 1.3) * abs(b), 0)
        for k in "lr":
            hands[k] += (0, 0, 0.012 * s(TAU * t - 0.6))
    elif name in ("walk", "run"):
        g = st[name]
        fr = dict(l=t, r=t + 0.5 + g.get("limp", 0.0))
        w = s(TAU * t)
        for k in "lr":
            y, z = bp.step(fr[k], g["duty"], g["amp"], g["lift"])
            feet[k] = v(feet[k][0], y, z)
        off = v(g.get("sway", 0.02) * w, 0, -g.get("sink", 0.04) + g.get("bob", 0.03) * abs(np.cos(TAU * t)))
        hips += (0, g.get("hip", 0.06) * w, g.get("roll", 0.0) * w)
        spine += (g.get("lean", 0.05), -g.get("hip", 0.06) * w, -g.get("roll", 0.0) * w)
        chest += (g.get("lean", 0.05) * 0.4, -g.get("shoulder", 0.1) * w, 0)
        hd += (-g.get("lean", 0.05) * 1.1, g.get("shoulder", 0.1) * w, 0)
        swing, up = g.get("swing", 0.13), g.get("up", 0.0)
        for k, sg in (("l", 1), ("r", -1)):
            a = g.get("arm", dict(l=1.0, r=1.0))[k]
            hands[k] += (sg * 0.02 * a, sg * swing * w * a, up * a + abs(swing * w) * 0.3 * a)
    elif name in st["atk"]:
        _strike(st["atk"][name], x, P, hands, aim, feet, off, spine, chest, hd, bp.LEN[name])
    elif name == "taunt":
        pass
    elif name == "hit":
        k = arc(t, (0, 0), (0.3, 1), (1, 0))
        spine += (-0.18 * k, 0, 0)
        chest += (-0.14 * k, 0.28 * k, -0.08 * k)
        hd += (-0.32 * k, 0.3 * k, 0.15 * k)
        off += (0, 0.09 * k, -0.04 * k)
        hands["l"] += (0.10 * k, -0.04 * k, 0.10 * k)
        hands["r"] += (-0.08 * k, -0.06 * k, 0.12 * k)
    elif name == "stagger":
        k = arc(t, (0, 0), (0.2, 1), (0.7, 0.85), (1, 0))
        spine += (0.20 * k, 0, 0.16 * k * s(t * 8))
        chest += (0.14 * k, 0.25 * k * s(t * 7), 0)
        hd += (0.28 * k, 0.4 * k * s(t * 11), 0.25 * k * s(t * 13))
        off += (0.07 * k * s(t * 8), 0.09 * k, -0.12 * k)
        hands["l"] += (0.14 * k, -0.02, -0.05 * k)
        hands["r"] += (-0.14 * k, -0.02, -0.05 * k)
        feet["r"] = v(feet["r"][0], feet["r"][1] + 0.18 * k, 0)
    elif name == "block":
        k = min(1.0, t * 2.2)
        _mix(st["block"], k, hands, aim, off, spine, chest, hd)
    elif name == "dodge":
        k = arc(t, (0, 0), (0.45, 1), (1, 0))
        off += (0, 0.14 * k, -0.16 * k)
        chest += (0.12 * k, -0.35 * k, 0)
        feet["l"] += (0, 0.10 * k, 0.10 * k)
        feet["r"] += (0, 0.20 * k, 0.05 * k)
        hands["l"] += (0.04 * k, -0.06 * k, 0.08 * k)
        hands["r"] += (-0.06 * k, -0.08 * k, 0.12 * k)
    elif name == "death":
        fall = st.get("fall", "knees")
        k = arc(x, (0, 0), (0.55, 1), (1.7, 1))
        f = arc(x, (0, 0), (0.55, 0), (1.15, 1), (1.27, 0.93), (1.4, 1), (1.7, 1))
        if fall == "back":
            off += (0.05 * f, 0.30 * k + 0.20 * f, -0.30 * k - 0.45 * f)
            hips += (-1.25 * f, 0.15 * f, 0)
            spine += (-0.20 * f, 0, 0.1 * f)
            hd += (-0.3 * k + 0.45 * f, 0.4 * f, 0)
            for kk, sg in (("l", 1), ("r", -1)):
                hands[kk] += (sg * 0.20 * f, 0.05 * f, 0.20 * k - 0.05 * f)
                feet[kk] += (sg * 0.05 * f, -0.30 * f * (kk == "l"), 0)
        elif fall == "front":
            off += (0, -0.20 * f, -0.28 * k - 0.45 * f)
            hips += (1.30 * f, 0, 0.12 * f)
            spine += (0.12 * k, 0.2 * f, 0)
            hd += (0.3 * k - 0.6 * f, 0.6 * f, 0)
            for kk, sg in (("l", 1), ("r", -1)):
                hands[kk] += (sg * 0.16 * f, -0.10 * f, 0.30 * f)
                feet[kk] += (sg * 0.04 * f, 0.20 * k, 0)
        else:   # de rodillas y de costado
            off += (0.14 * f, 0.02 * f, -0.40 * k - 0.34 * f)
            hips += (0, 0.1 * f, 0.95 * f)
            spine += (0.10 * k, 0.25 * f, 0)
            chest += (-0.08 * k + 0.1 * f, 0.2 * f, 0)
            hd += (-0.35 * k * (1 - f) + 0.2 * f, 0.35 * f, 0.2 * f)
            hands["l"] += (0.10 * k, -0.10 * f, 0.10 * f)
            hands["r"] += (-0.10 * k, -0.15 * f, 0.10 * f)
            feet["l"] += (0.04 * f, 0.34 * k, 0)
            feet["r"] += (-0.04 * f, 0.20 * k, 0)
        for kk in aim:
            aim[kk] = aim[kk] + v(*st.get("drop", dict(l=(0, 0, 0), r=(1.2, 0, 0))).get(kk, (0, 0, 0))) * f
    elif name == "spawn":   # se levanta de agazapado, mirando al final
        k = arc(x, (0, 1), (0.35, 1), (1.3, 0), (1.7, 0))
        off += (0, 0.06 * k, -0.48 * k)
        spine += (0.50 * k, 0, 0)
        hd += (0.15 * k, 0.5 * k * s(x * 4), 0)
        feet["l"] += (0.03 * k, -0.18 * k, 0)
        feet["r"] += (-0.03 * k, 0.24 * k, 0)
        hands["l"] += (0.10 * k, -0.10 * k, 0.26 * k)
        hands["r"] += (-0.14 * k, -0.04 * k, 0.30 * k)
        for kk in aim:
            aim[kk] = aim[kk] + v(*st.get("rise", dict(l=(0, 0, 0), r=(-0.5, 0, 0))).get(kk, (0, 0, 0))) * k
    P.hand["l"], P.hand["r"] = hands["l"], hands["r"]
    P.aim = {k: E(*a) for k, a in aim.items()}
    P.foot["l"], P.foot["r"] = feet["l"], feet["r"]
    P.off = off
    P.hips, P.spine, P.chest, P.head = E(*hips), E(*spine), E(*chest), E(*hd)
    return P


def _mix(d, k, hands, aim, off, spine, chest, hd):
    """Suma (o lleva) la pose objetivo d por k. r/l: corrimiento; ar/al: orientación del arma (absoluta)."""
    for h in "rl":
        if h in d:
            hands[h] += v(*d[h]) * k
        if "a" + h in d and h in aim:
            aim[h] += (v(*d["a" + h]) - aim[h]) * k
    if "turn" in d:
        chest += (0, d["turn"] * k, 0)
        hd += (0, -0.6 * d["turn"] * k, 0)
    if "lean" in d:
        spine += (d["lean"] * k * 0.6, 0, 0)
        chest += (d["lean"] * k * 0.4, 0, 0)
        hd += (-d["lean"] * k * 0.5, 0, 0)
    off += (0, d.get("y", 0) * k, d.get("z", 0) * k)
    hd += (d.get("head", 0) * k, 0, 0)


def _strike(a, x, P, hands, aim, feet, off, spine, chest, hd, T):
    """a = dict(w=pose de amago, h=pose de impacto, step=paso del pie, foot="l"). Impacto en 1.0 s."""
    w = arc(x, (0, 0), (0.70, 1), (0.88, 1.05), (1.0, 0), (T, 0))
    h = arc(x, (0, 0), (0.86, 0), (1.0, 1), (1.18, 1), (T, 0))
    base_h = {k: hands[k].copy() for k in "lr"}
    base_a = {k: aim[k].copy() for k in aim}
    for d, k in ((a["w"], w), (a["h"], h)):
        for s_ in "rl":
            if s_ in d:
                hands[s_] += v(*d[s_]) * k
            if "a" + s_ in d and s_ in aim:
                aim[s_] += (v(*d["a" + s_]) - base_a[s_]) * k
        if "turn" in d:
            chest += (0, d["turn"] * k, 0)
            hd += (0, -0.6 * d["turn"] * k, 0)
        if "lean" in d:
            spine += (d["lean"] * k * 0.6, 0, 0)
            chest += (d["lean"] * k * 0.4, 0, 0)
            hd += (-d["lean"] * k * 0.5, 0, 0)
        off += (0, d.get("y", 0) * k, d.get("z", 0) * k)
        hd += (d.get("head", 0) * k, 0, 0)
    if a.get("step"):
        f = a.get("foot", "l")
        go = arc(x, (0, 0), (0.80, 0), (1.0, 1), (1.22, 1), (T, 0))
        lift = 0.09 * np.sin(np.pi * min(1, max(0, (x - 0.80) / 0.20)))
        feet[f] = feet[f] + (0, -a["step"] * go, lift)
