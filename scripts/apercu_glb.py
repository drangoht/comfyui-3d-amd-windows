"""Contrôle d'un GLB dans Blender sans interface : statistiques + rendu d'aperçu (4 vues).

blender -b --factory-startup --python apercu_glb.py -- modele.glb apercu.png
"""
import math
import sys

import bpy
from mathutils import Vector

glb, png = sys.argv[sys.argv.index("--") + 1:][:2]
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.import_scene.gltf(filepath=glb)
meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
v = sum(len(o.data.vertices) for o in meshes)
f = sum(len(o.data.polygons) for o in meshes)
print(f"STATS objets={len(meshes)} sommets={v} faces={f}")
for m in bpy.data.materials:
    print("MATERIAU", m.name)
for im in bpy.data.images:
    print("TEXTURE", im.name, tuple(im.size))

pts = [o.matrix_world @ Vector(c) for o in meshes for c in o.bound_box]
mini = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
maxi = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
centre, taille = (mini + maxi) / 2, (maxi - mini).length
print("DIMENSIONS", tuple(round(x, 3) for x in (maxi - mini)))

sc = bpy.context.scene
for moteur in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try:
        sc.render.engine = moteur
        break
    except TypeError:
        pass
sc.render.resolution_x, sc.render.resolution_y = 1024, 1024
sc.render.film_transparent = False
w = bpy.data.worlds.new("W"); sc.world = w
if bpy.app.version < (5, 0):  # nœuds toujours actifs depuis Blender 5 (use_nodes obsolète)
    w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs[0].default_value = (0.35, 0.35, 0.38, 1); bg.inputs[1].default_value = 1.2
sol = bpy.data.lights.new("Soleil", "SUN"); sol.energy = 3
so = bpy.data.objects.new("Soleil", sol); sc.collection.objects.link(so); so.rotation_euler = (0.8, 0.2, 0.6)

cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam")); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 50
vues = []
for i, az in enumerate((35, 125, 215, 305)):
    a = math.radians(az)
    d = taille * 1.6
    cam.location = centre + Vector((d * math.cos(a), d * math.sin(a), d * 0.45))
    cam.rotation_euler = (centre - cam.location).to_track_quat("-Z", "Y").to_euler()
    chemin = png.replace(".png", f"_{i}.png")
    sc.render.filepath = chemin
    bpy.ops.render.render(write_still=True)
    vues.append(chemin)

# planche 2x2
imgs = [bpy.data.images.load(p) for p in vues]
W = imgs[0].size[0]
planche = bpy.data.images.new("planche", W * 2, W * 2)
import array
px = array.array("f", [0.0]) * (W * 2 * W * 2 * 4)
for k, im in enumerate(imgs):
    src = array.array("f", [0.0]) * (W * W * 4); im.pixels.foreach_get(src)
    ox, oy = (k % 2) * W, (1 - k // 2) * W
    for y in range(W):
        d0 = ((oy + y) * W * 2 + ox) * 4
        px[d0:d0 + W * 4] = src[y * W * 4:(y + 1) * W * 4]
planche.pixels.foreach_set(px)
planche.filepath_raw = png; planche.file_format = "PNG"; planche.save()
print("APERCU", png)
