"""Emblema de Arcane: Abyss: aguja-A sobre el foso, partida por la Fractura. Genera icono.png (1024) e icono.ico."""
import math, random, sys, numpy as np, cairocffi as cairo, cv2
from PIL import Image
N = 1024; C = N / 2
def layer(draw):
    s = cairo.ImageSurface(cairo.FORMAT_ARGB32, N, N); c = cairo.Context(s); draw(c)
    return np.frombuffer(s.get_data(), np.uint8).reshape(N, N, 4).astype(np.float32).copy() / 255  # BGRA premult
def over(a, b): return b + a * (1 - b[..., 3:4])
def add(a, b, k=1.0):
    a = a.copy(); a[..., :3] = np.clip(a[..., :3] + b[..., :3] * k, 0, 1); a[..., 3:] = np.maximum(a[..., 3:], np.clip(b[..., 3:] * k, 0, 1)); return a
def blur(a, r): return cv2.GaussianBlur(a, (0, 0), r)
def base(c):
    g = cairo.RadialGradient(C, C * .9, 40, C, C, 470)
    for t, col in ((0, (.23, .06, .20)), (.45, (.10, .05, .13)), (1, (.035, .035, .05))): g.add_color_stop_rgb(t, *col)
    c.arc(C, C, 470, 0, 7); c.set_source(g); c.fill()
def rims(c):
    for r, w, col in ((458, 30, (.42, .33, .22)), (458, 14, (.70, .55, .34)), (452, 4, (.95, .83, .58)), (404, 5, (.55, .42, .26))):
        c.arc(C, C, r, 0, 7); c.set_line_width(w); c.set_source_rgb(*col); c.stroke()
    random.seed(7)
    for i in range(24):  # glifos en el aro
        a = i / 24 * math.tau; c.save(); c.translate(C + math.cos(a) * 429, C + math.sin(a) * 429); c.rotate(a + math.pi / 2)
        c.set_line_width(5); c.set_source_rgb(.80, .64, .40); c.move_to(0, -13); c.line_to(0, 13)
        for _ in range(2):
            y = random.choice((-12, -4, 4, 12)); c.move_to(0, y); c.line_to(random.choice((-9, 9)), y + random.choice((-7, 7)))
        c.stroke(); c.restore()
A = [(C, 120), (C + 235, 800), (C + 128, 800), (C + 78, 640), (C - 78, 640), (C - 128, 800), (C - 235, 800)]
def spire(c):
    g = cairo.LinearGradient(C - 200, 0, C + 220, 0)
    for t, col in ((0, (.34, .33, .36)), (.48, (.78, .74, .70)), (.5, (.30, .28, .32)), (1, (.13, .12, .16))): g.add_color_stop_rgb(t, *col)
    c.move_to(*A[0]); [c.line_to(*p) for p in A[1:]]; c.close_path()
    c.move_to(C, 372); c.line_to(C + 52, 552); c.line_to(C - 52, 552); c.close_path()
    c.set_fill_rule(cairo.FILL_RULE_EVEN_ODD); c.set_source(g); c.fill_preserve(); c.set_line_width(7); c.set_source_rgb(.06, .05, .08); c.stroke()
def crack_pts():
    random.seed(11); y = 60; x = C + 60; p = []
    while y < 960: p.append((x, y)); y += random.uniform(38, 74); x += random.uniform(-62, 44) if len(p) % 2 else random.uniform(-30, 58)
    return p
P = crack_pts()
def crack(w):
    def f(c):
        c.set_line_join(cairo.LINE_JOIN_MITER); n = len(P)
        for s in (1, -1):
            c.move_to(*P[0]) if s == 1 else None
            for i in (range(n) if s == 1 else range(n - 1, -1, -1)):
                c.line_to(P[i][0] + s * w * math.sin(math.pi * i / (n - 1)) * (.55 + .45 * (i % 2)), P[i][1])
        c.close_path(); c.set_source_rgb(1, .18, .70); c.fill()
        for i in range(2, n - 2, 2):
            d = 1 if i % 4 else -1; x, y = P[i]; c.move_to(x, y - w * .5); c.line_to(x + d * (70 + 9 * i), y - 46); c.line_to(x, y + w * .5); c.fill()
    return f
im = layer(base); im = over(im, layer(rims)); im = over(im, layer(spire))
mask = layer(lambda c: (c.arc(C, C, 474, 0, 7), c.set_source_rgb(1, 1, 1), c.fill()))[..., 3:4]
k = layer(crack(20)); core = layer(crack(9)); core[..., :3] = core[..., 3:4]
im = add(im, blur(k, 46) * mask, 1.5); im = add(im, blur(k, 14) * mask, 1.2); im = over(im, k * mask); im = over(im, core * mask)
out = np.clip(im, 0, 1); a = out[..., 3:4]; rgb = np.where(a > 0, out[..., :3] / np.maximum(a, 1e-4), 0)[..., ::-1]
img = Image.fromarray((np.concatenate([np.clip(rgb, 0, 1), a], -1) * 255).astype(np.uint8), "RGBA")
d = sys.argv[1]; img.save(d + "/icono.png"); img.save(d + "/icono.ico", sizes=[(s, s) for s in (16, 24, 32, 48, 64, 128, 256)])
