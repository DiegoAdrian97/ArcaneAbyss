"""Estira una criatura ya armada (sólidos, telas, huesos y puntos) por tramos de altura: x' = x·sx(z), y' = y + dy(z),
z' = tramo(z). Cambia postura, largo de patas y volumen sin rehacer cada coordenada."""
import itertools

import numpy as np


def estirar(c, z, sx, dy=None):
    """z = ([antes], [después]) creciente; sx y dy = ([alturas de antes], [valores])."""
    dy = dy or ((0, 1), (0, 0))
    z0, z1 = (np.array(a, float) for a in z)
    z0, z1 = np.r_[-1.0, z0, 5.0], np.r_[-1.0, z1, 5.0 + z1[-1] - z0[-1]]     # fuera de rango sigue derecho, sin aplastar

    def ida(p):
        p = np.asarray(p, float)
        q = p.reshape(-1, 3).copy()
        h = q[:, 2].copy()
        q[:, 0] *= np.interp(h, *sx)
        q[:, 1] += np.interp(h, *dy)
        q[:, 2] = np.interp(h, z0, z1)
        return q.reshape(p.shape)

    def vuelta(p):
        q = p.copy()
        h = np.interp(p[:, 2], z1, z0)
        q[:, 2] = h
        q[:, 0] /= np.interp(h, *sx)
        q[:, 1] -= np.interp(h, *dy)
        return q

    cortes = sorted(set(z0) | set(sx[0]) | set(dy[0]))
    for b in c.bodies:
        b.noise = tuple(b.noise)
        for pr in b.prims:
            zs = [pr.mn[2], pr.mx[2]] + [h for h in cortes if pr.mn[2] < h < pr.mx[2]]
            box = ida(np.array(list(itertools.product((pr.mn[0], pr.mx[0]), (pr.mn[1], pr.mx[1]), zs))))
            pr.mn, pr.mx = box.min(0), box.max(0)
            pr.fn = (lambda f: lambda p: f(vuelta(p)))(pr.fn)
    for s in c.sheets:
        s.V = ida(s.V)
    c.bones = {n: (p, tuple(ida(h)), tuple(ida(t))) for n, (p, h, t) in c.bones.items()}
    c.mouth, c.centre = tuple(ida(c.mouth)), tuple(ida(c.centre))
