"""Stills Blender (Cycles) de un personaje ya armado: frente/perfil/cara y poses de animación."""
import math
import os

import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector

import anim

PREV = os.environ.get("PREV", "/home/claude/prev/personajes")


def material(ob, maps, meta):
    mat = ob.data.materials[0]
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    os.makedirs("/tmp/personajes/pv", exist_ok=True)
    import tex

    def img(name, color):
        p = f"/tmp/personajes/pv/{meta['id']}_{name}.png"
        tex.save(p, maps[name])
        n = nt.nodes.new("ShaderNodeTexImage")
        n.image = bpy.data.images.load(p)
        if not color:
            n.image.colorspace_settings.name = "Non-Color"
        return n
    nt.links.new(img("albedo", True).outputs["Color"], bsdf.inputs["Base Color"])
    nm = nt.nodes.new("ShaderNodeNormalMap")
    nt.links.new(img("normal", False).outputs["Color"], nm.inputs["Color"])
    nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    sep = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(img("orm", False).outputs["Color"], sep.inputs["Color"])
    nt.links.new(sep.outputs["Green"], bsdf.inputs["Roughness"])
    nt.links.new(sep.outputs["Blue"], bsdf.inputs["Metallic"])


def setup(samples=16):
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    sc.cycles.samples = samples
    sc.cycles.use_denoising = True
    sc.render.film_transparent = False
    w = bpy.data.worlds.new("w")
    sc.world = w
    w.use_nodes = True
    bg = w.node_tree.nodes["Background"]
    bg.inputs[0].default_value = (0.09, 0.10, 0.12, 1)
    bg.inputs[1].default_value = 1.0
    sc.view_settings.view_transform = "AgX"
    cam = bpy.data.objects.new("cam", bpy.data.cameras.new("cam"))
    sc.collection.objects.link(cam)
    sc.camera = cam
    for pos, color, e in (((-2.2, -2.6, 3.0), (1.0, 0.9, 0.78), 190), ((2.8, -1.2, 1.4), (0.65, 0.75, 1.0), 55),
                          ((1.6, 2.4, 2.6), (0.8, 0.85, 1.0), 170)):
        li = bpy.data.lights.new("l", "AREA")
        li.energy, li.color, li.size = e, color, 1.2
        o = bpy.data.objects.new("l", li)
        o.location = pos
        o.rotation_euler = (Vector((0, 0, 1.0)) - Vector(pos)).to_track_quat("-Z", "Y").to_euler()
        sc.collection.objects.link(o)
    bpy.ops.mesh.primitive_plane_add(size=12)
    floor = bpy.context.object
    m = bpy.data.materials.new("floor")
    m.use_nodes = True
    m.node_tree.nodes["Principled BSDF"].inputs["Base Color"].default_value = (0.07, 0.065, 0.06, 1)
    floor.data.materials.append(m)
    return cam


def shoot(cam, path, target, dist, yaw, res, lens=70, pitch=4):
    sc = bpy.context.scene
    y, p = math.radians(yaw), math.radians(pitch)
    pos = Vector(target) + Vector((math.sin(y) * math.cos(p), -math.cos(y) * math.cos(p), math.sin(p))) * dist
    cam.location = pos
    cam.data.lens = lens
    cam.rotation_euler = (Vector(target) - pos).to_track_quat("-Z", "Y").to_euler()
    sc.render.resolution_x, sc.render.resolution_y = res
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


def pose(arm, clip, t, meta):
    frames = clip["basis"]
    k = int(round(t * (len(frames) - 1)))
    for i, name in enumerate(anim.kk.NAMES):
        pb = arm.pose.bones[name]
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = Quaternion(frames[k][i, 3:])
        pb.location = Vector(frames[k][i, :3]) * meta["hips"]
    bpy.context.view_layer.update()


def stills(cid, ob, arm, maps, meta, which=None):
    os.makedirs(PREV, exist_ok=True)
    material(ob, maps, meta)
    cam = setup()
    h = meta["height"]
    import glob
    from PIL import Image
    tmp = f"/tmp/personajes/pv/{cid}"
    for f in glob.glob(tmp + "_v*.png"):
        os.remove(f)
    for i, yaw in enumerate((0, 35, 90, 180)):
        shoot(cam, f"{tmp}_v{i}.png", (0, 0, h * 0.5), h * 2.3, yaw, (400, 800))
    sheet([f"{tmp}_v{i}.png" for i in range(4)], f"{PREV}/{cid}_turn.png")
    mz = meta["mouth"][2]
    for i, yaw in enumerate((0, 35, 80)):
        shoot(cam, f"{tmp}_f{i}.png", (0, 0, mz), 1.0, yaw, (500, 600), lens=85)
    sheet([f"{tmp}_f{i}.png" for i in range(3)], f"{PREV}/{cid}_cara.png")
    if which is None:
        which = [("idle", 0.0), ("walk", 0.2), ("walk", 0.7), ("work", 0.45), ("sit", 0.5), ("cheer", 0.5)]
    clips = anim.library()
    logical = anim.mapping(meta["anims"])
    out = []
    for i, (name, t) in enumerate(which):
        pose(arm, clips[logical.get(name, name)], t, meta)
        p = f"{tmp}_a{i}.png"
        shoot(cam, p, (0, 0, h * 0.48), h * 2.4, 40, (400, 800))
        out.append(p)
    sheet(out, f"{PREV}/{cid}_anim.png")
    for pb in arm.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)


def sheet(paths, out):
    from PIL import Image
    ims = [Image.open(p).convert("RGB") for p in paths]
    s = Image.new("RGB", (sum(i.width for i in ims), max(i.height for i in ims)))
    x = 0
    for i in ims:
        s.paste(i, (x, 0))
        x += i.width
    s.save(out)


def mini(cid, ob, arm, maps, meta):
    """Vista 3/4 en idle + cara, para hojas con varios personajes (sheet de *_mini.png)."""
    from PIL import Image
    material(ob, maps, meta)
    cam = setup(12)
    idle = meta["clips"]["idle"]["tracks"]
    for n, tr in idle.items():
        pb = arm.pose.bones[n]
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = Quaternion(tr["q"][0])
        if tr["p"]:
            pb.location = Vector(tr["p"][0])
    bpy.context.view_layer.update()
    tmp = f"/tmp/personajes/pv/{cid}"
    h = meta["height"]
    shoot(cam, tmp + "_b.png", (0, 0, 1.15), 5.6, 28, (420, 760))
    shoot(cam, tmp + "_h.png", (0, 0, meta["mouth"][2] + 0.03), 1.15, 20, (420, 420), lens=85)
    s = Image.new("RGB", (420, 1180))
    s.paste(Image.open(tmp + "_b.png"), (0, 0))
    s.paste(Image.open(tmp + "_h.png"), (0, 760))
    s.save(tmp + "_mini.png")
    for pb in arm.pose.bones:
        pb.rotation_quaternion = (1, 0, 0, 0)
        pb.location = (0, 0, 0)
