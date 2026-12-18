# Utilisation

Trois façons de faire, du plus simple au plus manuel : demander à Claude Code, la ligne de commande, l'interface web.

## 1. Avec Claude Code (skill `modele-3d-local`)

Installé par `installer.ps1 -AvecClaude`. Aucune commande à taper : il suffit de le demander, dans une session Claude
Code. Le skill se déclenche dès que la demande parle de créer, générer ou obtenir un modèle, un asset ou un objet 3D.

| Tu dis… | Claude fait… |
|---|---|
| « Fais-moi un modèle 3D de cette image » + une image | image → GLB texturé → aperçu |
| « Génère un coffre au trésor en 3D pour mon jeu » | génère d'abord une image, te la montre, puis la 3D en version jeu |
| « Compare TRELLIS et Pixal3D sur ce dessin » | lance les deux moteurs et assemble une planche de comparaison |
| « Importe le modèle dans Blender » | ouvre Blender si besoin, importe, met à l'échelle, pose au sol, enregistre le projet |
| « Fais une version jeu » | régénère en peu de faces, textures 2K, exporte un GLB léger |
| « Fais une vidéo du modèle qui tourne » | MP4 (et GIF) en rotation, rendue par Blender |

Plus la demande est précise (usage : rendu ou jeu, taille réelle, style), moins Claude a à deviner.

Ce que fait le skill, étape par étape :

1. **Serveur** — vérifie que la ComfyUI 3D répond (http://127.0.0.1:8189), sinon la lance (≈ 20 s).
2. **Image source** — c'est elle qui fait la qualité du modèle (voir plus bas). Sans image, Claude en génère une (par
   exemple avec [comfyui-sdxl-amd-windows](https://github.com/drangoht/comfyui-sdxl-amd-windows)) et te la montre.
3. **Génération** — `generer3d.py` : détourage, forme, texture PBR, remaillage, décimation, UV, cuisson des cartes,
   export GLB.
4. **Contrôle** — `apercu_glb.py` rend le modèle sous 4 angles ; Claude regarde l'aperçu avant de te le présenter.
5. **Blender** — via le MCP blender : import, échelle réelle, pose au sol, origine en bas, export jeu, projet enregistré.

Le serveur MCP `comfy-3d` (comfy-mcp de Comfy-Org) donne en plus à Claude un accès direct à ComfyUI : chercher et lancer
d'autres templates, inspecter les nœuds, récupérer des sorties.

> Le `generate_3d` du MCP blender est un **service cloud payant** : le skill dit à Claude de ne l'utiliser que si tu le
> demandes explicitement.

## 2. En ligne de commande

`generer3d.py` s'exécute avec le Python de l'outil comfy-mcp (il contient `comfy_cli`) et parle à ComfyUI par son API
HTTP : il peut tourner de n'importe où, y compris contre une ComfyUI sur une autre machine (`--url`).

```powershell
powershell -ExecutionPolicy Bypass -File scripts\lancer-comfyui-3d.ps1
$py = "$env:APPDATA\uv\tools\comfy-mcp\Scripts\python.exe"
& $py scripts\generer3d.py exemples\hache-viking\image-source.png --sortie sorties
```

| Option | Effet |
|---|---|
| `--moteur pixal3d / trellis2 / hunyuan21` | moteur (défaut : pixal3d) — cf. [03-moteurs.md](03-moteurs.md) |
| `--faces N` | faces après décimation (défaut 700 000) |
| `--texture 1024 / 2048 / 4096` | résolution des textures (défaut 4096) |
| `--seed N` | autre graine, pour une variante |
| `--nom X` | nom du fichier GLB (défaut : `<image>_<moteur>`) |
| `--garder-fond` | ne pas détourer (image déjà sur fond uni) |
| `--garder-modeles` | ne pas décharger les modèles avant (relance du même moteur) |
| `--url` | adresse de la ComfyUI (défaut http://127.0.0.1:8189) |
| `--api-seulement f.json` | écrire le workflow au format API sans lancer |

### Rendu ou jeu

| | Rendu / impression | Jeu |
|---|---|---|
| Faces | 700 000 (défaut) | `--faces 5000` à `50000` selon l'objet |
| Textures | 4096 (défaut) | `--texture 2048` (1024 pour un petit accessoire) |
| Relief | dans la géométrie | dans la normal map, cuite depuis le modèle détaillé |
| Poids du GLB | ~60 Mo | ~2 Mo après export Blender en JPEG |

Repères : arme ou accessoire tenu en main 5 000 à 15 000 faces, objet de décor 1 000 à 10 000, personnage principal
20 000 à 60 000. **Régénérer** avec `--faces` plutôt que décimer dans Blender : la normal map est alors cuite depuis
le maillage détaillé, et les polygones se concentrent sur les parties sculptées.

Exemple ([exemples/hache-viking](../exemples/hache-viking/)) :

| | Version rendu | Version jeu |
|---|---|---|
| Commande | `--moteur pixal3d` | `--moteur pixal3d --faces 12000 --texture 2048` |
| Génération | 3 min 25 | 4 min 40 |
| Maillage | 700 000 faces | 11 998 triangles, 9 958 sommets |
| Textures | 4096² ×2 + normal map 2048² | 2048² ×3 |
| GLB | 60 Mo | 12,6 Mo brut → **1,8 Mo** exporté par Blender (JPEG 90) |
| Aperçu | ![rendu](../exemples/hache-viking/apercu-rendu.jpg) | ![jeu](../exemples/hache-viking/apercu-jeu.jpg) |

Export jeu depuis Blender (objet seul, ramené en (0,0,0) le temps de l'export) :

```python
bpy.ops.export_scene.gltf(filepath="hache_jeu.glb", use_selection=True, export_apply=True,
                          export_image_format="JPEG", export_jpeg_quality=90, export_yup=True)
```

Le GLB obtenu est en mètres, Y vers le haut, origine en bas de l'objet : il s'importe tel quel dans Unity, Godot ou
Unreal.

### Contrôle et vidéo

```powershell
$blender = "C:\Program Files\Blender Foundation\Blender 5.0\blender.exe"
& $blender -b --factory-startup --python scripts\apercu_glb.py -- modele.glb apercu.png
& $blender -b --factory-startup --python scripts\tourner_glb.py -- modele.glb rotation.mp4 --gif
& "$env:USERPROFILE\ComfyUI-3D\venv\Scripts\python.exe" scripts\planche_comparaison.py source.png planche.png "Pixal3D=apercu1.png" "TRELLIS.2=apercu2.png"
```

- `apercu_glb.py` : objets, sommets, faces, textures et leurs tailles, dimensions ; planche 2×2 (et les 4 vues `_0` à
  `_3`, utilisées par `planche_comparaison.py`).
- `tourner_glb.py` : la caméra et l'éclairage studio tournent autour du centre du modèle, cadré sur sa sphère
  englobante. Options : `--images 120` (un tour, 4 s à 30 i/s), `--taille 720`, `--gif` (480 px, 15 i/s, pour un
  README), `--fond 0.30`, `--echantillons 32`. ≈ 1 à 3 min.

## 3. Dans l'interface web

http://127.0.0.1:8189 → **Templates** → catégorie 3D :

- « **Pixal3D & TRELLIS.2: Image to Model** » : le nœud « Switch to Trellis2 » choisit le moteur ;
- « **Hunyuan3D 2.1** » : forme seule (penser à détourer l'image avant) ;
- « **Pixal3D: Multi Views to 3D** » : à partir d'une planche de vues (face, profil, dos) d'un personnage ;
- « **UltraTex** » : retexturer en PBR un mesh existant (lot `ultratex`).

Déposer l'image dans le nœud « Load Image », **Exécuter**. Le GLB arrive dans `ComfyUI\output\3d\` et s'affiche dans
le nœud « Preview 3D ».

## Réussir l'image de départ

C'est elle qui fait l'essentiel de la qualité :

- **un seul objet**, entier, non recadré, centré ;
- vue de **trois quarts**, légèrement en hauteur (on voit le dessus et deux côtés) ;
- **fond uni**, éclairage doux, sans ombres portées dures ni reflets violents ;
- pas de texte, pas de filigrane ; 1024 px ou plus.

Prompt type pour la générer : « *<objet>, single object, full view, three-quarter view, centered, plain light grey
background, studio lighting, product shot, highly detailed* » ; négatif : « *cropped, multiple objects, text, shadow,
busy background* ».

### Quand l'image est mauvaise, la régénérer plutôt que la réparer

Une image trouvée en ligne ne remplit souvent pas ces conditions : filigranes (banques d'images), vue unique et
inclinée, détails peints dans l'image (reflets, intérieur vu à travers une vitre). Le modèle 3D en hérite, et la texture
aussi : UltraTex recopie les filigranes de l'image de référence, les faces cachées sont inventées et « bavent ».

On peut tenter de corriger après coup (retirer un filigrane répété en grille par inversion du mélange alpha, retoucher
la texture par zones, redessiner une vitre, découper en pièces…), mais chaque correction en révèle une autre. Retour
d'expérience sur un vaisseau spatial tiré d'une banque d'images : une dizaine d'itérations de retouche pour un résultat
toujours imparfait.

**Il est souvent plus rapide et plus propre de régénérer l'image en local** (SDXL ou autre modèle d'images, une
minute) avec le prompt ci-dessus, en s'inspirant de l'image d'origine pour la description, puis de relancer la
génération 3D. Règle pratique : si l'image source a un filigrane, un fond chargé, un cadrage coupé ou une vue de profil,
la régénérer **avant** de passer à la 3D.
