---
name: modele-3d-local
description: Génère des modèles 3D texturés (GLB, PBR) en local avec la ComfyUI 3D (Pixal3D, TRELLIS.2, Hunyuan3D 2.1, UltraTex) sur carte AMD, puis les contrôle, les met en scène et les finit dans Blender (rendu ou version jeu, vidéo en rotation). À utiliser quand l'utilisateur veut créer, générer ou obtenir un modèle 3D, un asset, un objet ou un personnage 3D à partir d'une image ou d'une description, sans service en ligne payant.
---

# Modèle 3D en local

Installation : `{{RACINE}}` ; scripts : `{{DEPOT}}\scripts` ; documentation : `{{DEPOT}}\README.md` et `docs\`.
Rien n'est payant ni envoyé en ligne. Le `generate_3d` du MCP blender, lui, est un service cloud qui peut coûter des
crédits : ne l'utiliser que si l'utilisateur le demande.

Python pour les scripts : `$py = "$env:APPDATA\uv\tools\comfy-mcp\Scripts\python.exe"` (contient comfy_cli).
Blender sans interface : `$blender = "{{BLENDER}}"`.

## 1. Serveur
- Vérifier `{{URL}}/system_stats`. Sinon lancer en tâche de fond `cmd /c "{{RACINE}}\Lancer-ComfyUI-3D.bat"` et
  attendre le port (≈ 20 s).
- Une autre ComfyUI qui génère en même temps partage la VRAM : éviter.

## 2. Image source (la qualité du modèle en dépend surtout)
- Un seul objet, entier, centré, vue de trois quarts légèrement en hauteur, fond uni, éclairage doux sans ombres
  portées dures, pas de texte, pas de recadrage. 1024 px ou plus.
- Pas d'image ? En générer une (SDXL ou autre) avec un prompt du genre « <objet>, single object, full view,
  three-quarter view, centered, plain light grey background, studio lighting, product shot, highly detailed »,
  négatif « cropped, multiple objects, text, shadow, busy background ». Montrer l'image avant de passer à la 3D.

## 3. Génération (en tâche de fond, plusieurs minutes)
```
& $py "{{DEPOT}}\scripts\generer3d.py" <image> --moteur pixal3d --sortie <dossier> [--url {{URL}}]
```
- `--moteur pixal3d` (défaut) : **le plus fidèle à l'image**, ≈ 3 min 30. `trellis2` : géométrie très propre mais
  interprète davantage, 4 min 30 à 10 min. `hunyuan21` : forme seule sans texture, ≈ 1 min 30 (licence Tencent hors
  UE). En cas de doute : pixal3d et trellis2, puis `scripts\planche_comparaison.py`.
- Rendu : réglages par défaut (700 000 faces, textures 4096). **Jeu** : `--faces N --texture 2048` (arme 5 000-15 000,
  décor 1 000-10 000, personnage 20 000-60 000) ; régénérer plutôt que décimer dans Blender, la normal map est alors
  cuite depuis le modèle détaillé.
- `--seed N` variante, `--garder-fond` image déjà détourée, `--nom` nom du fichier, `--garder-modeles` pas de
  déchargement préalable.
- « CUDA error: invalid argument » avec un nouveau modèle : ajouter son module à `MODULES_A_CORRIGER` dans
  `{{RACINE}}\ComfyUI\custom_nodes\rocm_gfx1201_sdpa.py` (cf. `docs\05-depannage.md`).
- Autres templates (interface web {{URL}} → Templates, ou MCP `comfy-3d`) : « Pixal3D: Multi Views to 3D »,
  « UltraTex » (retexturer un mesh existant en PBR).

## 4. Contrôle sans Blender ouvert
- `& $blender -b --factory-startup --python "{{DEPOT}}\scripts\apercu_glb.py" -- <glb> <apercu.png>` : faces,
  textures, dimensions + planche de 4 vues. La regarder avant de présenter le modèle.
- Vidéo en rotation : `& $blender -b --factory-startup --python "{{DEPOT}}\scripts\tourner_glb.py" -- <glb> <video.mp4> --gif`
  (≈ 1 à 3 min ; `--images`, `--taille`, `--fond`).

## 5. Blender (MCP blender)
- `get_addon_status` ; si Blender n'est pas ouvert, le lancer (l'addon démarre son serveur tout seul).
- Importer `bpy.ops.import_scene.gltf(filepath=r"...")`, renommer, origine en bas, poser au sol, vérifier que la
  taille est réaliste (bounding box), contrôler avec `look` sous plusieurs angles.
- Export jeu de l'objet seul, ramené en (0,0,0) le temps de l'export :
  `bpy.ops.export_scene.gltf(filepath=..., use_selection=True, export_apply=True, export_image_format="JPEG",
  export_jpeg_quality=90, export_yup=True)` (≈ 2 Mo au lieu de 13). Recontrôler le GLB exporté avec `apercu_glb.py`.
- Enregistrer le projet (.blend) avec l'image source et les GLB dans un sous-dossier `modeles\`.
