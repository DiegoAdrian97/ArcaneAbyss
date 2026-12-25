"""Íconos 256×256 (fondo transparente) desde cualquier GLB o desde modelos hechos para ícono.

  flock /tmp/pesado.lock nice -n 5 python tools/arte/iconos.py [id ...] [--hoja]
Sin ids: todos los de data/item/*.tres (armas desde su GLB; el resto se modela en iconos_modelos.py).
"""
import argparse
import glob
import math
import os
import re
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector
from PIL import Image, ImageChops, ImageFilter

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path[:0] = [AQUI, os.path.join(AQUI, "lib")]
import arma  # noqa: E402

SALIDA = os.path.join(arma.RAIZ, "assets/textures/iconos")
ARMAS = os.path.join(arma.RAIZ, "assets/models/armas")
PREV = "/home/claude/prev/iconos"
RAREZA = {"legendario": "ff8a2a", "mitico": "e0335a"}


def _luces():
    sc = bpy.context.scene
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (.20, .21, .26, 1)
    bg.inputs[1].default_value = 1.0
    # clave cálida arriba-izquierda, contra fría por detrás, relleno suave (cámara mirando +Y... -Y)
    for d, color, e, ang in (((-.7, -.8, .9), (1.0, .80, .58), 4.2, 20), ((.9, .7, .35), (.35, .55, 1.0), 5.5, 8),
                             ((-.9, .6, -.1), (.45, .6, 1.0), 1.6, 8), ((.5, -1.0, -.3), (.8, .75, .9), 1.0, 40)):
        l = bpy.data.lights.new("s", "SUN")
        l.color, l.energy, l.angle = color, e, math.radians(ang)
        o = bpy.data.objects.new("s", l)
        sc.collection.objects.link(o)
        o.rotation_euler = Vector(d).normalized().to_track_quat("Z", "Y").to_euler()


def render_escena(ruta, tam, muestras=32, inclinacion=35.0, giro=None, margen=.90, contorno=True, color_halo=None,
                  plano=False):
    """Encuadra todas las mallas de la escena en vista 3/4 ortográfica y guarda PNG transparente."""
    sc = bpy.context.scene
    mallas = [o for o in sc.collection.all_objects if o.type == "MESH"]
    bpy.context.view_layer.update()
    pts = np.array([o.matrix_world @ v.co for o in mallas for v in o.data.vertices])
    mn, mx = pts.min(0), pts.max(0)
    centro = (mn + mx) / 2
    dim = mx - mn
    if giro is None:  # la cara más ancha mira a la cámara
        giro = 90 - 24 if dim[1] > dim[0] * 1.15 else -24
    R = Matrix.Rotation(math.radians(inclinacion), 4, "Y") @ Matrix.Rotation(math.radians(giro), 4, "Z")
    M = R @ Matrix.Translation(-Vector(centro))
    for o in [o for o in sc.collection.all_objects if o.parent is None]:
        o.matrix_world = M @ o.matrix_world
    elev = math.radians(14)
    dirc = Vector((0, -math.cos(elev), math.sin(elev)))
    cam = bpy.data.cameras.new("c")
    cam.type = "ORTHO"
    co = bpy.data.objects.new("c", cam)
    sc.collection.objects.link(co)
    co.rotation_euler = dirc.to_track_quat("Z", "Y").to_euler()
    bpy.context.view_layer.update()
    Rc = co.rotation_euler.to_matrix()
    der, arriba = Rc.col[0], Rc.col[1]
    pts = np.array([o.matrix_world @ v.co for o in mallas for v in o.data.vertices])
    px, py = pts @ np.array(der), pts @ np.array(arriba)
    cx, cy = (px.min() + px.max()) / 2, (py.min() + py.max()) / 2
    w, h = tam
    esc = max((px.max() - px.min()) * max(1, h / w), (py.max() - py.min()) * max(1, w / h)) / margen
    cam.ortho_scale = esc
    co.location = der * cx + arriba * cy + dirc * 5
    sc.camera = co
    _luces()
    sc.render.engine = "CYCLES"
    sc.cycles.device = "CPU"
    sc.cycles.samples = muestras
    sc.cycles.use_denoising = True
    sc.cycles.max_bounces = 4
    sc.render.film_transparent = True
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    if plano:  # sin curva: el teñido en 2D necesita los valores tal cual
        sc.view_settings.view_transform = "Standard"
        for o in sc.collection.all_objects:
            if o.type == "LIGHT":
                o.data.energy *= 0.6
    else:
        sc.view_settings.view_transform = "AgX"
        sc.view_settings.look = "AgX - Medium High Contrast"
    sc.render.filepath = ruta
    bpy.ops.render.render(write_still=True)
    if contorno:
        _halo(ruta, color_halo)


def _halo(ruta, color=None):
    """Filo oscuro + resplandor tenue para leerse a 48 px sobre cualquier fondo."""
    im = Image.open(ruta).convert("RGBA")
    a = im.getchannel("A")
    k = max(3, im.width // 64) | 1
    filo = a.filter(ImageFilter.MaxFilter(k))
    glow = a.filter(ImageFilter.MaxFilter(k * 2 + 1)).filter(ImageFilter.GaussianBlur(im.width / 40))
    rgb = tuple(int((color or "a8b8d8")[i:i + 2], 16) for i in (0, 2, 4))
    out = Image.new("RGBA", im.size, rgb + (0,))
    out.putalpha(glow.point(lambda v: int(v * (.55 if color else .38))))
    borde = Image.new("RGBA", im.size, (12, 10, 16, 0))
    borde.putalpha(filo.point(lambda v: int(v * .92)))
    out = Image.alpha_composite(out, borde)
    Image.alpha_composite(out, im).save(ruta)


def render_glb(glb, ruta, tam=(256, 256), **kw):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=glb)
    render_escena(ruta, tam, **kw)


def items():
    """id -> texto del .tres de cada objeto."""
    out = {}
    for f in sorted(glob.glob(os.path.join(arma.RAIZ, "data/item/*.tres"))):
        out[os.path.splitext(os.path.basename(f))[0]] = open(f, encoding="utf-8").read()
    return out


def hoja(ids, ruta, col=16):
    """Hoja de control: cada ícono a 96 y a 48 px."""
    from PIL import ImageDraw
    col = min(col, len(ids))
    filas = math.ceil(len(ids) / col)
    c = 104
    img = Image.new("RGB", (col * c, filas * (c + 62)), (34, 31, 38))
    d = ImageDraw.Draw(img)
    for i, k in enumerate(ids):
        p = os.path.join(SALIDA, k + ".png")
        if not os.path.exists(p):
            continue
        im = Image.open(p).convert("RGBA")
        x, y = (i % col) * c, (i // col) * (c + 62)
        g, s = im.resize((96, 96), Image.LANCZOS), im.resize((48, 48), Image.LANCZOS)
        img.paste(g, (x + 4, y), g)
        d.rectangle((x + 27, y + 100, x + 77, y + 150), fill=(52, 46, 52))
        img.paste(s, (x + 28, y + 101), s)
        d.text((x + 3, y + 153), k.replace("cj_", "")[:17], fill=(215, 210, 220))
    img.save(ruta)


def _importar(ruta):
    """.import del icono: sin pérdida y con mipmaps (se ve a 48 px)."""
    if not os.path.exists(ruta + ".import"):
        open(ruta + ".import", "w").write(
            '[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[deps]\n\nsource_file="res://%s"\n\n'
            '[params]\n\ncompress/mode=0\nmipmaps/generate=true\ndetect_3d/compress_to=0\n' % os.path.relpath(ruta, arma.RAIZ))


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("ids", nargs="*")
    ap.add_argument("--hoja", action="store_true")
    ap.add_argument("--solo-hoja", action="store_true")
    a = ap.parse_args(sys.argv[1:])
    os.makedirs(SALIDA, exist_ok=True)
    import iconos_modelos as im
    os.makedirs(im.TMP, exist_ok=True)
    todos = items()
    ids = a.ids or list(todos) + im.MATERIALES
    hechos = set()  # renders compartidos por muchos ids (una pieza o un GLB)
    for k in [] if a.solo_hoja else ids:
        txt = todos.get(k, "")
        png = os.path.join(SALIDA, k + ".png")
        slot, clase = im.campo(txt, "slot"), im.clase_de(txt)
        halo = im.KIND[clase][2] if clase else None
        modelo = re.search(r'model_path = "res://assets/models/armas/(\w+)\.glb"', txt)
        if slot in ("cabeza", "torso", "manos", "piernas", "botas"):
            fam = next((f for f in im.COMUN if '&"%s"' % f in txt), "tunica" if k.startswith("tunica") else "cuero")
            n = k.rsplit("_", 1)[-1]
            v = 1 if im.campo(txt, "collection") or (n.isdigit() and int(n) >= 3) else 0
            pieza = f"{fam}_{slot}_{v}"
            if pieza not in hechos:
                im.render_pieza(pieza, render_escena)
                hechos.add(pieza)
            im.componer(pieza, txt, "", png)
            _halo(png, halo)
        elif modelo and os.path.exists(os.path.join(ARMAS, modelo.group(1) + ".glb")):
            nombre = modelo.group(1)
            base = f"{im.TMP}/glb_{nombre}.png"
            if base not in hechos:
                incl = 18 if nombre.startswith(("escudo", "grimorio", "orbe")) else 40
                render_glb(os.path.join(ARMAS, nombre + ".glb"), base, inclinacion=incl, contorno=False)
                hechos.add(base)
            img = Image.open(base).convert("RGBA")
            if clase:  # mismo velo de color que en la mano
                tono = halo if clase == "animas" else im.KIND[clase][1]
                alfa = img.getchannel("A")
                velado = ImageChops.multiply(img.convert("RGB"), Image.new("RGB", img.size, "#" + tono))
                img = Image.blend(img.convert("RGB"), velado, .5).point(lambda x: min(255, int(x * 1.18))).convert("RGBA")
                img.putalpha(alfa)
            img.save(png)
            if not clase:
                halo = next((c for r, c in (("abismo", RAREZA["mitico"]), ("custodio", RAREZA["legendario"]),
                                            ("baston_vacio", RAREZA["legendario"]), ("espada_ceniza", RAREZA["legendario"]))
                             if r in k), None)
            _halo(png, halo)
        else:
            bpy.ops.wm.read_factory_settings(use_empty=True)
            opciones = im.construir(k, txt)
            if opciones is None:
                print("SIN_MODELO", k)
                continue
            render_escena(png, (256, 256), **opciones)
        _importar(png)
        print("ICONO", k, flush=True)
    if a.hoja or a.solo_hoja:
        os.makedirs(PREV, exist_ok=True)
        hoja(ids, os.path.join(PREV, "iconos.png"))


if __name__ == "__main__":
    main()
