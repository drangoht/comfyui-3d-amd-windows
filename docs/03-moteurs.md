# Les moteurs : comparaison et choix

Comparaison faite le 2026-12-18 sur la RX 9070, même image (la hache viking d'exemple du template ComfyUI), réglages
par défaut de chaque template.

![Comparaison](../images/comparaison-moteurs.png)

| | **Pixal3D** | **TRELLIS.2** | **Hunyuan3D 2.1** |
|---|---|---|---|
| Éditeur | équipe Pixal3D, intégré par Comfy-Org | Microsoft | Tencent |
| Option | `--moteur pixal3d` (défaut) | `--moteur trellis2` | `--moteur hunyuan21` |
| Temps | **3 min 25** | 4 min 30 à 10 min | **1 min 25** |
| Sortie | 700 000 faces, PBR 4K + normal map | 700 000 faces, PBR 4K + normal map | ~200 000 faces, **sans texture** |
| Fidélité à l'image | **la meilleure** : runes bleues lumineuses, cuir rouge, proportions exactes | interprète : runes éteintes, lame plus large | silhouette nette, détails sculptés moins fins |
| Géométrie | propre | **très propre** | propre, plus lisse |
| Licence des poids | voir la fiche Hugging Face | MIT | Tencent Hunyuan Community (**pas dans l'UE, le Royaume-Uni ni la Corée du Sud**) |

## Quand choisir quoi

- **Pixal3D** — par défaut, et dès que l'image est la référence : personnage, concept art, objet précis. Il s'appuie
  sur le cœur de TRELLIS.2 mais estime aussi la caméra de l'image (MoGe-2), d'où sa fidélité.
- **TRELLIS.2** — quand la propreté du maillage compte plus que la fidélité, ou comme seconde proposition (autre
  graine, autre moteur : deux variantes à comparer).
- **Hunyuan3D 2.1** — une forme de base rapide, à sculpter ou à retexturer (UltraTex, Blender). Usage personnel
  seulement en Europe, du fait de sa licence.

## Ce que produisent Pixal3D et TRELLIS.2

Le template « Pixal3D & TRELLIS.2: Image to Model » enchaîne :

1. détourage (BiRefNet) et recadrage de l'image ;
2. génération de la structure (voxels), puis de la forme fine, puis des textures (couleur de base, métal, rugosité)
   par trois passes d'échantillonnage ;
3. décodage en maillage, remaillage, **décimation** (`--faces`), lissage des normales ;
4. **dépliage UV**, cuisson des textures (`--texture`), de la **normal map** et de l'**occlusion ambiante** ;
5. export **GLB** (glTF binaire, matériau PBR Principled).

Les poids sont quantifiés en **int8 « convrot »** (≈ 5 Go chacun au lieu de ≈ 10) ; la multiplication int8 fonctionne
sur RDNA 4 avec ce PyTorch.

## Durée de TRELLIS.2 variable

269 s au premier passage, 470 à 630 s ensuite, avec ou sans le correctif d'attention, seul ou après un autre moteur,
sans autre programme sur la carte. C'est une étape d'échantillonnage qui passe de 9 à 15-28 s par pas. Piste non
confirmée : la gestion « DynamicVRAM » de ComfyUI (part des poids gardée en VRAM d'un passage à l'autre).
Pixal3D est resté stable sur les passages mesurés (205 s en version rendu, 281 s en version jeu).
