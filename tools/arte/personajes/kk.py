"""Lectura de KayKit (CC0): reposo y animaciones de los huesos deformantes. Se cachea en /tmp/personajes/kk.npz."""
import os

import numpy as np

SRC = os.environ.get("KAYKIT_GLB", "/home/claude/ext/KayKit-Character-Pack-Skeletons-1.0/addons/"
                     "kaykit_character_pack_skeletons/Characters/gltf/Skeleton_Warrior.glb")
TMP = "/tmp/personajes"
CACHE = f"{TMP}/kk.npz"
NAMES = ["root", "hips", "spine", "chest", "head"] + [
    f"{b}.{s}" for s in "lr" for b in
    ("upperarm", "lowerarm", "wrist", "hand", "handslot", "upperleg", "lowerleg", "foot", "toes")]
PARENT = {"root": None, "hips": "root", "spine": "hips", "chest": "spine", "head": "chest"}
for _s in "lr":
    PARENT.update({f"upperarm.{_s}": "chest", f"lowerarm.{_s}": f"upperarm.{_s}", f"wrist.{_s}": f"lowerarm.{_s}",
                   f"hand.{_s}": f"wrist.{_s}", f"handslot.{_s}": f"hand.{_s}", f"upperleg.{_s}": "hips",
                   f"lowerleg.{_s}": f"upperleg.{_s}", f"foot.{_s}": f"lowerleg.{_s}", f"toes.{_s}": f"foot.{_s}"})


def extract():
    import bpy
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=SRC)
    arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
    out = {"rest": np.array([np.array(arm.data.bones[n].matrix_local) for n in NAMES])}
    sc = bpy.context.scene
    fps = sc.render.fps / sc.render.fps_base
    if arm.animation_data is None:
        arm.animation_data_create()
    for t in list(arm.animation_data.nla_tracks):
        arm.animation_data.nla_tracks.remove(t)
    for act in bpy.data.actions:
        arm.animation_data.action = act
        if act.slots:
            arm.animation_data.action_slot = act.slots[0]
        f0, f1 = act.frame_range
        n = max(2, int(round((f1 - f0) / fps * 30)) + 1)
        data = np.zeros((n, len(NAMES), 7))  # loc + quat (wxyz) de matrix_basis
        for k in range(n):
            f = f0 + (f1 - f0) * k / (n - 1)
            sc.frame_set(int(f), subframe=f - int(f))
            for i, name in enumerate(NAMES):
                m = arm.pose.bones[name].matrix_basis
                data[k, i, :3] = m.to_translation()
                data[k, i, 3:] = m.to_quaternion()
        out["a:" + act.name] = data
        out["d:" + act.name] = np.array((f1 - f0) / fps)
    os.makedirs(TMP, exist_ok=True)
    np.savez_compressed(CACHE, **out)


def load():
    if not os.path.exists(CACHE):
        extract()
    return dict(np.load(CACHE))


if __name__ == "__main__":
    extract()
