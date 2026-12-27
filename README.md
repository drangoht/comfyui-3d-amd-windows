# Modèles 3D en local avec ComfyUI sur Windows et une carte AMD (Radeon RX 9070)

Génération **locale, gratuite et hors ligne** (une fois les modèles téléchargés) de **modèles 3D texturés** à partir
d'une image, avec **Pixal3D, TRELLIS.2 et Hunyuan3D 2.1** dans **ComfyUI**, sur Windows 11 avec une **Radeon RX 9070**.
Le dépôt contient :

- des **scripts** qui installent tout (ComfyUI dédiée, PyTorch ROCm 10, 26 à 38 Go de modèles vérifiés par SHA256,
  correctif pour RDNA 4) ;
- **`generer3d.py`** : une image → un GLB texturé PBR, en une commande, version « rendu » ou version « jeu » ;
- des outils de contrôle : aperçu 4 vues, **vidéo en rotation**, planche de comparaison des moteurs ;
- un **skill pour Claude Code** (et le serveur MCP de ComfyUI) : il suffit de demander « fais-moi un modèle 3D de… » ;
- un **test de bout en bout** qui rejoue l'installation sur une copie jetable et génère des modèles.

Il prolonge [comfyui-sdxl-amd-windows](https://github.com/drangoht/comfyui-sdxl-amd-windows) (génération d'images
SDXL / Qwen sur la même machine), dont il reprend l'installation de PyTorch ROCm 10. Les deux coexistent.

| Image de départ | Modèle 3D généré (Pixal3D, rendu) | Version jeu (12 000 triangles) |
|---|---|---|
| ![image de départ](exemples/hache-viking/image-source.png) | ![rotation rendu](exemples/hache-viking/rotation-rendu.gif) | ![rotation jeu](exemples/hache-viking/rotation-jeu.gif) |
| une seule image (exemple officiel du template ComfyUI) | 700 000 faces, textures PBR 4K — **3 min 25** | 12 000 triangles, textures 2K, GLB de **1,8 Mo** — 4 min 40 |

Vidéos MP4 et modèle GLB : [exemples/hache-viking/](exemples/hache-viking/).

> [!WARNING]
> **Cette installation correspond à MA configuration.** Elle a été mise au point et testée sur une seule machine :
>
> | | |
> |---|---|
> | Carte graphique | **AMD Radeon RX 9070** (RDNA 4, `gfx1201`, 16 Go) |
> | Processeur | AMD Ryzen 7 9800X3D, **avec graphiques intégrés** (iGPU vu par ROCm, à écarter) |
> | Mémoire | 32 Go |
> | Système | Windows 11 Pro |
> | ComfyUI | **0.49.2** (installation dédiée, à côté de celle de l'AMD AI Bundle) |
> | PyTorch | **2.13.0 + ROCm 10.0** (paquets AMD `*_device_gfx1201`) |
>
> Avec une autre carte, il faudra sûrement adapter : voir [docs/05-depannage.md](docs/05-depannage.md#autre-configuration).

## Seuils : un film d'une minute généré en local

Neuf portes, neuf capitales, un seul mouvement. Une femme de dos pousse une porte à Paris et ressort à Londres, puis à Rome,
Rabat, Le Caire, Pékin, Tokyo, La Havane et Reykjavik. **Toutes les images sont générées par IA**, sur la même Radeon RX 9070, avec
**Qwen-Image-Edit** (images) et **LTX-2.5** (vidéo) dans ComfyUI. Musique originale, sans voix ni bruitage.

[![Aperçu animé de Seuils](exemples/videos/seuils.gif)](exemples/videos/seuils.md)

**Le film complet, avec le son** (il commence dans le noir) :

https://github.com/user-attachments/assets/04a85d52-fb8c-4f72-993e-0f0e7c05e05e

**[Les étapes de fabrication, les modèles et les outils](exemples/videos/seuils.md)** · Télécharger en
[4K](https://github.com/drangoht/comfyui-3d-amd-windows/releases/download/seuils-v7/Seuils_4K.mp4) (239 Mo) ou en
[1080p](https://github.com/drangoht/comfyui-3d-amd-windows/releases/download/seuils-v7/Seuils_1080p.mp4) (26 Mo)

> [!NOTE]
> LTX-2.5 et Qwen-Image-Edit ne sont pas installés par les scripts de ce dépôt. La page de fabrication indique où les
> trouver et avec quels réglages.

## Premiers tests de vidéos

Deux petits films d'animation faits sur la même machine avec Blender et Claude Code. **Ce sont mes tout premiers tests de
vidéos** : des essais pour voir jusqu'où va la chaîne, avec leurs défauts, pas des productions finies.
Cliquer sur un aperçu pour ouvrir la vidéo (avec le son).

| La Dernière Orbite — bataille spatiale (1 min) | La Planète Juteuse — planète des fruits (30 s) |
|---|---|
| [![Aperçu de La Dernière Orbite](exemples/videos/la-derniere-orbite.gif)](exemples/videos/README.md#la-dernière-orbite--bataille-spatiale) | [![Aperçu de La Planète Juteuse](exemples/videos/la-planete-juteuse.gif)](exemples/videos/README.md#la-planète-juteuse--planète-des-fruits) |
| Vaisseaux et personnages générés avec **Pixal3D**, puis mis en scène dans Blender. Musique et effets, sans voix. | Dessin animé modélisé **directement dans Blender**, sans modèle généré par ComfyUI. Voix de synthèse en français. |
| Créé en **≈ 3 h 30**, du prompt au film monté | Créé en **≈ 1 h 30**, du prompt au film monté |
| [Voir](exemples/videos/README.md#la-dernière-orbite--bataille-spatiale) · [Télécharger en 1080p](https://github.com/drangoht/comfyui-3d-amd-windows/releases/download/videos-tests-1/La_Derniere_Orbite.mp4) (65 Mo) | [Voir](exemples/videos/README.md#la-planète-juteuse--planète-des-fruits) · [Télécharger en 1080p](https://github.com/drangoht/comfyui-3d-amd-windows/releases/download/videos-tests-1/La_Planete_Juteuse.mp4) (57 Mo) |

**Lecture directe — La Dernière Orbite :**

https://github.com/user-attachments/assets/fbfbc719-0880-4af2-9fb3-23d97ca8e50a

**Lecture directe — La Planète Juteuse :**

https://github.com/user-attachments/assets/25a2a4e7-eae5-460a-a0fa-733b34be2426

Prompts d'origine, étapes, durées et crédits : [exemples/videos/](exemples/videos/).

## Installation rapide

**Prérequis** : Windows 10/11, carte AMD RDNA 4 avec un pilote Adrenalin récent, ≈ 30 Go libres (≈ 45 Go avec
UltraTex), [git](https://git-scm.com/) et [uv](https://docs.astral.sh/uv/) :

```powershell
winget install Git.Git astral-sh.uv
```

Les scripts fonctionnent avec **Windows PowerShell 5.1** (livré avec Windows) comme avec **PowerShell 7**
(`winget install Microsoft.PowerShell`) : le test complet passe avec les deux. Avec PowerShell 7, remplacer
`powershell -ExecutionPolicy Bypass -File` par `pwsh -File` dans les commandes ci-dessous.

Pour les aperçus et les vidéos : [Blender](https://www.blender.org/) 4.2 ou plus et [ffmpeg](https://ffmpeg.org/)
(`winget install BlenderFoundation.Blender Gyan.FFmpeg`). Pour l'intégration à Claude :
[Claude Code](https://claude.com/claude-code).

1. **Récupérer ce dépôt** :
   ```powershell
   git clone https://github.com/drangoht/comfyui-3d-amd-windows.git
   cd comfyui-3d-amd-windows
   ```
2. **Tout installer** dans `%USERPROFILE%\ComfyUI-3D` (ComfyUI 0.49.2, PyTorch ROCm 10, modèles Pixal3D + TRELLIS.2 +
   Hunyuan3D ≈ 26 Go, correctif, lanceur, comfy-mcp), et brancher Claude Code et Blender :
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\installer.ps1 -AvecClaude -AvecBlender
   ```
   Autre dossier : `-Racine D:\IA\ComfyUI-3D`. Tous les modèles (avec UltraTex, ≈ 38 Go) : `-Modeles tout`.
   Durée : ≈ 10 min + le téléchargement. Relançable : les étapes déjà faites sont sautées.
3. **Lancer la ComfyUI 3D** (http://127.0.0.1:8189) :
   ```powershell
   powershell -ExecutionPolicy Bypass -File scripts\lancer-comfyui-3d.ps1
   ```
4. *(facultatif)* **Vérifier** toute la chaîne sur une copie jetable : [tests/tester-tout.ps1](#tester-tout-en-local).

Chaque script se lance aussi seul, et chaque étape est expliquée pour être faite à la main :
[docs/01-installation.md](docs/01-installation.md).

## Utilisation

### Avec Claude Code

Après `installer.ps1 -AvecClaude`, il suffit de demander, dans une session Claude Code :

> « Fais-moi un modèle 3D de cette image », « Génère un coffre au trésor en 3D pour mon jeu »,
> « Compare Pixal3D et TRELLIS sur ce dessin », « Importe le modèle dans Blender », « Fais une version jeu »,
> « Fais une vidéo du modèle qui tourne ».

Le skill `modele-3d-local` lui donne la marche à suivre : lancer le serveur, préparer l'image, générer, contrôler
l'aperçu, importer dans Blender (via le MCP blender), exporter. Détails : [docs/02-utilisation.md](docs/02-utilisation.md).

### En ligne de commande

```powershell
$py = "$env:APPDATA\uv\tools\comfy-mcp\Scripts\python.exe"
& $py scripts\generer3d.py mon-image.png --sortie modeles                           # rendu : 700 000 faces, 4K
& $py scripts\generer3d.py mon-image.png --faces 12000 --texture 2048 --sortie jeu  # version jeu
& $py scripts\generer3d.py mon-image.png --moteur trellis2 --seed 7                 # autre moteur, autre graine
```

Contrôle et vidéo (Blender sans interface) :

```powershell
blender -b --factory-startup --python scripts\apercu_glb.py -- modele.glb apercu.png
blender -b --factory-startup --python scripts\tourner_glb.py -- modele.glb rotation.mp4 --gif
```

### Dans l'interface web

http://127.0.0.1:8189 → **Templates** → « Pixal3D & TRELLIS.2: Image to Model » (ou « Hunyuan3D 2.1 »,
« Pixal3D: Multi Views to 3D », « UltraTex »), déposer l'image, **Exécuter**. Le GLB arrive dans `ComfyUI\output\3d\`.

## Les moteurs

![Comparaison des trois moteurs sur la même image](images/comparaison-moteurs.png)

| Moteur | Option | Temps (RX 9070) | Résultat |
|---|---|---|---|
| **Pixal3D** | `--moteur pixal3d` (défaut) | ≈ 3 min 30 | **Le plus fidèle à l'image** : couleurs, détails, proportions. Texture PBR. |
| **TRELLIS.2** (Microsoft) | `--moteur trellis2` | 4 min 30 à 10 min | Géométrie très propre, mais interprète davantage l'image. Texture PBR. |
| **Hunyuan3D 2.1** (Tencent) | `--moteur hunyuan21` | ≈ 1 min 30 | **Forme seule**, sans texture. Base à sculpter ou à retexturer (UltraTex). |

Pixal3D et TRELLIS.2 produisent : maillage remaillé et décimé, UV dépliées, couleur de base, métal/rugosité, normal map
et occlusion ambiante cuites, export GLB. Comparaison détaillée et conseils : [docs/03-moteurs.md](docs/03-moteurs.md).

## Ce que corrigent les scripts

| Problème | Symptôme | Correction | Script |
|---|---|---|---|
| ComfyUI de l'AMD AI Bundle trop ancienne (0.3.68) : TRELLIS.2 et Pixal3D natifs seulement depuis 0.34 | templates et nœuds 3D absents | ComfyUI **0.49.2** installée **à part** (rien n'est modifié dans l'autre) | `1-installer-comfyui.ps1` |
| PyTorch générique sans kernels pour `gfx1201` | `hipErrorInvalidImage` | PyTorch **2.13 + ROCm 10.0** d'AMD, **avec `rocm-10.0.0.tar.gz`** sans lequel torch refuse de s'installer | `2-installer-pytorch-rocm10.ps1` |
| `requirements.txt` de ComfyUI réinstalle un torch CUDA/CPU | GPU plus utilisé | dépendances installées **sans** les lignes torch | `2-installer-pytorch-rocm10.ps1` |
| Flash/efficient attention de PyTorch **échouent sans erreur** sur RDNA 4 pour certaines formes | Hunyuan3D : `CUDA error: invalid argument` sur une simple addition | nœud `rocm_gfx1201_sdpa.py` : backend MATH pour les seuls modules touchés | `4-configurer.ps1` |
| ROCm voit aussi l'iGPU du Ryzen (device 0, non pris en charge) | plantage | `--cuda-device` détecté (`detecter_gpu.py`) dans le lanceur | `4-configurer.ps1` |
| Le template Hunyuan3D 2.1 ne détoure pas l'image | le fond et le socle deviennent des murs de géométrie | détourage BiRefNet ajouté au vol | `generer3d.py` |

Diagnostics, mesures et impasses : [docs/05-depannage.md](docs/05-depannage.md) et
[docs/04-mise-au-point-avec-claude-code.md](docs/04-mise-au-point-avec-claude-code.md).

## Contenu du dépôt

```
scripts/
  installer.ps1                  tout, dans l'ordre (1 → 4, et 5 avec -AvecClaude)
  1-installer-comfyui.ps1        ComfyUI v0.49.2 (git) + venv Python 3.12 (uv)
  2-installer-pytorch-rocm10.ps1 PyTorch 2.13 + ROCm 10 (SHA256) + dépendances sans torch
  3-telecharger-modeles.ps1      modèles Hugging Face (lots base / hunyuan / ultratex), reprise, SHA256, -Source
  4-configurer.ps1               correctif d'attention, lanceur (--cuda-device), outil comfy-mcp
  5-configurer-claude.ps1        MCP comfy-3d, skill modele-3d-local, addon MCP for Blender (facultatif)
  lancer-comfyui-3d.ps1          démarrer / arrêter (-Arreter) la ComfyUI 3D
  generer3d.py                   image → GLB (Pixal3D, TRELLIS.2, Hunyuan3D 2.1) par l'API de ComfyUI
  apercu_glb.py                  statistiques + planche 4 vues d'un GLB (Blender sans interface)
  tourner_glb.py                 vidéo MP4 / GIF du modèle en rotation (Blender + ffmpeg)
  planche_comparaison.py         image source + aperçus de plusieurs moteurs sur une planche
  detecter_gpu.py                GPU vus par PyTorch / ROCm
custom_nodes/rocm_gfx1201_sdpa.py  correctif d'attention RDNA 4, copié dans ComfyUI\custom_nodes
claude/skills/modele-3d-local/   le skill Claude Code (modèle ; les chemins sont renseignés à l'installation)
exemples/hache-viking/           image de départ, GLB version jeu, aperçus, vidéos en rotation
exemples/videos/                 films : Seuils (et sa fabrication), bataille spatiale, planète des fruits
images/                          planche de comparaison des moteurs
tests/tester-tout.ps1            test complet sur une copie jetable
docs/                            documentation
```

## Tester tout en local

`tests\tester-tout.ps1` installe le dépôt dans `.test\` (port 8190), **sans toucher à l'installation réelle ni à la
configuration de Claude Code**, génère la hache d'exemple avec Pixal3D (version jeu) et Hunyuan3D 2.1, contrôle les
GLB dans Blender, puis supprime la copie (≈ 10 min ; vérifié le 2026-12-18 sous PowerShell 5.1 et 7.7). Pour ne pas retélécharger les modèles, les reprendre d'une installation
existante (liens durs, SHA256 vérifiés) :

```powershell
powershell -ExecutionPolicy Bypass -File tests\tester-tout.ps1 -SourceModeles $env:USERPROFILE\ComfyUI-3D\ComfyUI\models
```

## Mis au point avec Claude Code

La recherche des outils, l'installation, le diagnostic du plantage de Hunyuan3D, la comparaison des moteurs, les
scripts, les exemples et cette documentation ont été réalisés en décembre 2026 avec
**[Claude Code](https://claude.com/claude-code)** (Anthropic), dans l'application de bureau Claude, par dialogue avec le
propriétaire de la machine. Le récit : [docs/04-mise-au-point-avec-claude-code.md](docs/04-mise-au-point-avec-claude-code.md).

## Références et licences

Les scripts, le skill et la documentation de ce dépôt sont sous **licence MIT** ([LICENSE](LICENSE)).
**Aucun modèle n'est redistribué ici** : ils sont téléchargés depuis les dépôts officiels Comfy-Org sur Hugging Face et
restent soumis à leur propre licence — en particulier **Hunyuan3D 2.1 (Tencent Hunyuan Community License), qui ne
s'applique pas dans l'Union européenne, au Royaume-Uni ni en Corée du Sud**, et, pour un usage commercial, MoGe-2
(CC BY-NC-SA, utilisé par Pixal3D), DINOv3 et UltraTex (FLUX non commercial). L'image d'exemple de la hache vient du
dépôt [Comfy-Org/workflow_templates](https://github.com/Comfy-Org/workflow_templates) (licence MIT) ; les modèles 3D,
aperçus et vidéos de `exemples/hache-viking/` ont été générés à partir d'elle par ce dépôt. Liste complète des outils et modèles avec
versions, liens et licences : [docs/references.md](docs/references.md).
