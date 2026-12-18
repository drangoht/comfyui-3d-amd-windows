"""Vidéo d'un modèle GLB qui tourne sur lui-même (« turntable »), rendue par Blender sans interface.

  blender -b --factory-startup --python tourner_glb.py -- modele.glb sortie.mp4 [--images 120] [--taille 720]
          [--gif] [--fond 0.30] [--echantillons 32]

Rend une image PNG par pas de rotation (EEVEE, éclairage studio trois points), puis assemble avec ffmpeg (dans le
PATH) une MP4 H.264 et, avec --gif, un GIF animé à côté (s'affiche dans un README GitHub, contrairement à une MP4).
"""
import argparse
import math
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

import bpy
from mathutils import Vector

p = argparse.ArgumentParser()
p.add_argument("glb")
p.add_argument("sortie")
p.add_argument("--images", type=int, default=120, help="images pour un tour complet (120 = 4 s à 30 i/s)")
p.add_argument("--taille", type=int, default=720, help="côté de l'image carrée, en pixels")
p.add_argument("--gif", action="store_true", help="produire aussi un GIF (480 px, 15 i/s)")
p.add_argument("--fond", type=float, default=0.30, help="gris du fond (0 noir, 1 blanc)")
p.add_argument("--echantillons", type=int, default=32)
a = p.parse_args(sys.argv[sys.argv.index("--") + 1:])

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene
bpy.ops.import_scene.gltf(filepath=a.glb)
objets = [o for o in sc.objects if o.type == "MESH"]
if not objets:
    sys.exit("aucun mesh dans le GLB")

# Boîte englobante réelle (sommets en coordonnées monde) ; le modèle n'est pas touché : c'est la caméra qui tourne
bpy.context.view_layer.update()
pts = [o.matrix_world @ v.co for o in objets for v in o.data.vertices]
mini = Vector((min(v.x for v in pts), min(v.y for v in pts), min(v.z for v in pts)))
maxi = Vector((max(v.x for v in pts), max(v.y for v in pts), max(v.z for v in pts)))
centre, dims = (mini + maxi) / 2, maxi - mini
rayon = max((v - centre).length for v in pts)  # sphère englobante : l'objet tient dans toutes les orientations
pivot = bpy.data.objects.new("Pivot", None)
sc.collection.objects.link(pivot)
pivot.location = centre

# Rotation de la caméra autour du centre : un tour complet, linéaire, bouclant sans à-coup
sc.frame_start, sc.frame_end = 1, a.images
pivot.rotation_euler = (0, 0, 0)
pivot.keyframe_insert("rotation_euler", index=2, frame=1)
pivot.rotation_euler = (0, 0, 2 * math.pi)
pivot.keyframe_insert("rotation_euler", index=2, frame=a.images + 1)
for fc in getattr(pivot.animation_data.action, "fcurves", []):
    for k in fc.keyframe_points:
        k.interpolation = "LINEAR"
try:  # Blender 5 : actions en couches
    for couche in pivot.animation_data.action.layers:
        for bande in couche.strips:
            for cb in bande.channelbags:
                for fc in cb.fcurves:
                    for k in fc.keyframe_points:
                        k.interpolation = "LINEAR"
except AttributeError:
    pass

# Caméra légèrement plongeante, cadrée pour que l'objet tienne dans toutes les orientations
cam = bpy.data.objects.new("Camera", bpy.data.cameras.new("Camera"))
sc.collection.objects.link(cam)
sc.camera = cam
cam.data.lens = 50
cible = centre
champ = 2 * math.atan(cam.data.sensor_width / (2 * cam.data.lens))
distance = rayon / math.sin(champ / 2) * 1.05
cam.location = cible + Vector((0, -distance, distance * 0.28))
cam.rotation_euler = (cible - cam.location).to_track_quat("-Z", "Y").to_euler()
cam.parent = pivot
cam.matrix_parent_inverse = pivot.matrix_world.inverted()

# Éclairage studio trois points + monde gris
def lampe(nom, energie, loc, taille):
    l = bpy.data.lights.new(nom, "AREA"); l.energy = energie; l.size = taille
    o = bpy.data.objects.new(nom, l); sc.collection.objects.link(o)
    o.location = cible + Vector(loc) * rayon * 2
    o.rotation_euler = (cible - o.location).to_track_quat("-Z", "Y").to_euler()
    o.parent = pivot  # les lampes tournent avec la caméra : éclairage constant à l'écran
    o.matrix_parent_inverse = pivot.matrix_world.inverted()

lampe("Principale", 1600 * rayon ** 2, (-1.6, -1.8, 2.0), 2 * rayon)
lampe("Debouchage", 600 * rayon ** 2, (2.0, -1.2, 0.8), 3 * rayon)
lampe("Contre", 1200 * rayon ** 2, (0.5, 2.2, 1.8), 1.5 * rayon)
w = bpy.data.worlds.new("Monde"); sc.world = w
if bpy.app.version < (5, 0):  # nœuds toujours actifs depuis Blender 5 (use_nodes obsolète)
    w.use_nodes = True
bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
bg.inputs[0].default_value = (a.fond, a.fond, a.fond, 1)
bg.inputs[1].default_value = 0.6

for moteur in ("BLENDER_EEVEE_NEXT", "BLENDER_EEVEE"):
    try:
        sc.render.engine = moteur
        break
    except TypeError:
        pass
try:
    sc.eevee.taa_render_samples = a.echantillons
except AttributeError:
    pass
sc.render.resolution_x = sc.render.resolution_y = a.taille
sc.render.resolution_percentage = 100
sc.render.image_settings.file_format = "PNG"
try:
    sc.view_settings.view_transform = "AgX"
except TypeError:
    pass

if not shutil.which("ffmpeg"):
    sys.exit("ffmpeg introuvable dans le PATH (winget install Gyan.FFmpeg)")
dossier = Path(tempfile.mkdtemp(prefix="tourner_glb_"))
sc.render.filepath = str(dossier / "img_")
bpy.ops.render.render(animation=True)

sortie = Path(a.sortie)
sortie.parent.mkdir(parents=True, exist_ok=True)
motif = str(dossier / "img_%04d.png")
subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "30", "-i", motif, "-c:v", "libx264",
                "-pix_fmt", "yuv420p", "-crf", "20", "-movflags", "+faststart", str(sortie)], check=True)
print("VIDEO", sortie)
if a.gif:
    gif = sortie.with_suffix(".gif")
    filtre = "fps=15,scale=480:-1:flags=lanczos,split[a][b];[a]palettegen=max_colors=128[p];[b][p]paletteuse=dither=bayer"
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-framerate", "30", "-i", motif, "-vf", filtre,
                    "-loop", "0", str(gif)], check=True)
    print("GIF", gif)
shutil.rmtree(dossier, ignore_errors=True)
