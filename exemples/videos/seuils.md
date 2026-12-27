# Seuils : comment ce film a été fabriqué

https://github.com/user-attachments/assets/04a85d52-fb8c-4f72-993e-0f0e7c05e05e

Une femme, toujours filmée de dos, pousse une porte à Paris et ressort à Londres. Neuf portes, neuf capitales, retour à
Paris : une minute, sans coupe apparente, avec de la musique et rien d'autre.

**Toutes les images de ce film sont générées par intelligence artificielle.** Le personnage est fictif. Les lieux
s'inspirent de portes réelles, mais ne sont pas des prises de vues.

| | |
|---|---|
| Durée | 60,00 s, 1 440 images à 24 i/s |
| Format | 2,39:1, master 3840 × 1608 (agrandi depuis 1536 × 640) |
| Son | musique originale, −14,1 LUFS, crête −1,4 dBTP |
| Machine | Radeon RX 9070 16 Go, 32 Go de RAM ([configuration](../../README.md)) |
| Coût | 0 € : tout a été calculé en local, hors abonnement à Claude |
| Temps réel | 11 h 15 du brief à la version 1, puis environ 6 h de corrections (versions 2 à 7), validations comprises |

Télécharger : [4K](https://github.com/drangoht/comfyui-3d-amd-windows/releases/download/seuils-v7/Seuils_4K.mp4) (239 Mo) ·
[1080p](https://github.com/drangoht/comfyui-3d-amd-windows/releases/download/seuils-v7/Seuils_1080p.mp4) (26 Mo) ·
[720p](seuils.mp4?raw=true) (9 Mo)

![Une image par étape : Paris, Londres, Rome, Rabat, Le Caire, Pékin, Tokyo, La Havane, Reykjavik, Paris](seuils/dix-etapes.jpg)

## Modèles et outils

Cette section liste tout ce qui a servi au film. **Les scripts d'installation de ce dépôt n'installent que la
ComfyUI 3D** : le reste est à ajouter à la main.

### Déjà dans ce dépôt

- **ComfyUI 0.49.2** et **PyTorch 2.13 + ROCm 10** : scripts [1](../../scripts/1-installer-comfyui.ps1) et
  [2](../../scripts/2-installer-pytorch-rocm10.ps1).
- **Correctif d'attention pour RDNA 4** : [rocm_gfx1201_sdpa.py](../../custom_nodes/rocm_gfx1201_sdpa.py).

Aucun modèle 3D (Pixal3D, TRELLIS.2, Hunyuan3D) n'a été utilisé : ce film ne passe pas par Blender.

### Modèles absents de ce dépôt

| Rôle | Fichier | Taille | Source | Licence |
|---|---|---|---|---|
| **Vidéo** : LTX-2.5 distillé, 22 milliards de paramètres, int8 | `ltx-2.5-22b-distilled-transformer-comfy-int8-convrot.safetensors` | 21,5 Go | [Lightricks/LTX-2.5](https://huggingface.co/Lightricks/LTX-2.5) | [LTX-2.x Community License](https://github.com/Lightricks/LTX-2/blob/main/LICENSE-2_x) |
| Encodeur de texte (Gemma 4 12B) | `gemma4-12b-with-proj-ltx-2.5-comfy-int8-convrot.safetensors` | 15,4 Go | même dépôt | même dépôt |
| VAE vidéo | `ltx-2.5-video-vae-bf16.safetensors` | 1,5 Go | même dépôt | même dépôt |
| VAE audio (exigé par le modèle, son jeté) | `ltx-2.5-audio-vae-bf16.safetensors` | 0,4 Go | même dépôt | même dépôt |
| **Images** : Qwen-Image-Edit-2511 | `qwen_image_edit_2511_scaled_fp8.safetensors` | 20,5 Go | [Comfy-Org/Qwen-Image-Edit_ComfyUI](https://huggingface.co/Comfy-Org/Qwen-Image-Edit_ComfyUI), converti | Apache-2.0 |
| LoRA Lightning (peu de pas) | `Qwen-Image-Edit-2511-Lightning-4steps-V1.0-bf16.safetensors` | 0,85 Go | [lightx2v](https://huggingface.co/lightx2v/Qwen-Image-Edit-2511-Lightning) | Apache-2.0 |
| Encodeur de texte (Qwen2.5-VL 7B) | `qwen_2.5_vl_7b_fp8_scaled.safetensors` | 9,4 Go | [Comfy-Org/Qwen-Image_ComfyUI](https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI) | Apache-2.0 |
| VAE images | `qwen_image_vae.safetensors` | 0,25 Go | même dépôt | Apache-2.0 |

- **LTX-2.5** est en accès conditionné : il faut un compte Hugging Face et accepter la licence. Fichiers à ranger dans
  `ComfyUI\models\diffusion_models`, `text_encoders` et `vae`.
- **Qwen-Image-Edit** : installation, conversion et sommes de contrôle dans le dépôt voisin
  [comfyui-sdxl-amd-windows](https://github.com/drangoht/comfyui-sdxl-amd-windows).

### Outils absents de ce dépôt

| Outil | Version | Rôle | Licence |
|---|---|---|---|
| [Claude Code](https://claude.com/claude-code), Claude Opus 5.6 | — | direction, écriture des prompts et des scripts, musique, contrôle | conditions d'Anthropic |
| [Python](https://www.python.org/) | 3.13 | scripts de montage et de retouche | PSF |
| [OpenCV](https://opencv.org/) | 5.0.0 | flux optique, retouches, recadrage, étalonnage | Apache-2.0 |
| [NumPy](https://numpy.org/) / [SciPy](https://scipy.org/) | 2.5.0 / 1.18.0 | synthèse de la musique, lissage des vitesses | BSD-3 |
| [Pillow](https://python-pillow.org/) | 12.2.0 | noms des capitales | MIT-CMU |
| [psutil](https://github.com/giampaolo/psutil) | — | surveillance de la mémoire pendant les calculs | BSD-3 |
| [ffmpeg](https://ffmpeg.org/) | 8.1.1 | encodage, mesure du volume | LGPL / GPL |
| [Lato](https://fonts.google.com/specimen/Lato) | — | police des noms de capitales | OFL 1.1 |
| [Wikimedia Commons](https://commons.wikimedia.org/) | — | photos des vraies portes ([crédits](#crédits-des-photos-de-référence)) | selon la photo |

Les scripts propres au film (lanceur LTX, retouches, montage, musique) sont écrits pour cette machine et ce film. Ils ne
sont pas publiés ici ; les réglages utiles sont donnés ci-dessous.

## Étapes

### 1. Brief

Un document rédigé avant de commencer : l'idée, le personnage, les neuf portes réelles, la lumière de chaque ville, le découpage
calé sur la musique et une liste de contrôle. Extrait :

> Une femme, toujours filmée de dos, marche dans une capitale, ouvre une porte qui existe vraiment, et ressort dans une
> autre capitale. Neuf capitales, neuf portes, un seul mouvement. Aucun dialogue, aucun bruitage : de la musique, et rien
> d'autre.

Deux règles ont guidé tous les choix techniques : le visage n'est jamais visible, et aucune coupe, aucun fondu ni effet
de portail ne doit se voir.

### 2. Vraies portes

Chaque porte a été vérifiée sur photo : l'immeuble Lavirotte à Paris et sa poignée en lézard, Bedford Square à Londres, la
bouche du monstre du Palazzo Zuccari à Rome, la kasbah des Oudayas à Rabat, Bayt al-Suhaymi au Caire, un hutong de Pékin,
Kagurazaka à Tokyo, la vieille ville de La Havane, une maison de tôle rouge à Reykjavik.

### 3. Personnage

Planche de référence générée avec Qwen-Image-Edit : manteau ocre, chignon bas, ceinture à deux boutons, sacoche cognac.
Elle est ensuite donnée en référence à chaque nouvelle image pour garder la même personne.

![Planche du personnage](seuils/personnage.jpg)

### 4. Images clés

Vingt images fixes : les portes fermées, les passages d'une ville à l'autre, l'ouverture et la fin. Environ 2 minutes
par image en 1648 × 688, 6 pas, CFG 1.

![Planche des 20 images clés](seuils/images-cles.jpg)

### 5. Musique et maquette

Musique originale à 108 BPM, de ré mineur à ré majeur, entièrement synthétisée avec NumPy, sans échantillon. Une maquette de
60 s avec les images fixes a servi à vérifier le rythme : chaque porte est franchie sur le premier temps d'une mesure.

### 6. Plans vidéo

Chaque plan dure 3 à 5 s et demande 3 à 5 minutes de calcul avec **LTX-2.5** en 1536 × 640. Plus d'une centaine de prises ont
été calculées ; le film en utilise 18.

| Réglage | Valeur |
|---|---|
| Pas | 8, sigmas `1.0, 0.99375, 0.9875, 0.98125, 0.975, 0.909375, 0.725, 0.421875, 0.0` |
| Échantillonneur | `SamplerEulerAncestral`, `eta` 0, CFG vidéo 1 |
| Images imposées | nœud `LTXVAddGuide`, force 0,5 à 1 |
| Décodage | `VAEDecodeTiled` 512 / 64, temporel 64 / 16 |
| Options de ComfyUI | `--cuda-device 1 --cache-none --reserve-vram 1.5 --disable-pinned-memory` |

Le raccord invisible tient en une règle : **chaque plan part des 9 dernières images du précédent**. Le modèle reçoit ainsi la
position et la vitesse, pas seulement une image fixe.

### 7. Portes

C'est la partie la plus difficile : le modèle ajoute des battants, change le côté de la poignée ou ouvre la porte vers la caméra.
La méthode qui marche consiste à composer soi-même une image d'appui (l'encadrement du plan précédent, avec la ville suivante dans
l'ouverture), puis à la placer au milieu du plan.

![La Havane : porte fermée, image d'appui composée, puis deux images du plan obtenu](seuils/image-appui.jpg)

*En haut : la dernière image du plan précédent et l'image d'appui composée. En bas : deux images du plan obtenu.*

### 8. Montage et finition

- **Allure** : les plans sont recoupés plutôt qu'accélérés (0,93 à 1,17 fois), avec images intermédiaires par flux optique. Au Caire,
  un recadrage progressif compense les variations de vitesse de la caméra.
- **Retouches** : la poignée de Londres est effacée d'un côté et replacée de l'autre, image par image.
- **Couleur** : étalonnage par ville, teinte du manteau ramenée à une même valeur dans tout le film.
- **Finition** : agrandissement Lanczos vers la 4K, noms des capitales, puis grain ajouté en dernier.
- **Contrôle** : recherche automatique des sauts entre images voisines, mesure de la vitesse, volume.

### 9. Versions

| Version | Ce qui a changé |
|---|---|
| 1 | premier film complet |
| 2 | La Havane et Le Caire refaits |
| 3 | Londres et Tokyo refaits, démarche régulière, noms des capitales |
| 4 | portes à un seul battant à Londres et Reykjavik, Le Caire à allure normale |
| 5 et 6 | poignée de Londres du bon côté |
| 7 | La Havane à un battant, portes de Rabat et du Caire poussées vers l'intérieur |

## Ce qu'il faut savoir avant d'essayer

- **Mémoire** : sans `--disable-pinned-memory`, LTX-2.5 a presque épuisé les 32 Go de RAM. Avec l'option, il en reste
  environ 9 Go.
- **Plantages** : Qwen-Image-Edit en mode qualité (24 pas, CFG 3,5) a fait planter le pilote graphique, jusqu'à obliger à redémarrer le PC.
  Le mode Lightning, avec un redémarrage de ComfyUI entre les images, a tenu.
- **Fondus** : deux images imposées trop différentes donnent un fondu enchaîné ou une coupe nette.
- **Fausses accélérations** : une gêne à l'œil peut venir d'une coupe d'une seule image. Comparer les images voisines
  la révèle tout de suite.

## Limites

Image 4K agrandie, donc plus douce qu'une vraie 4K. Au Caire, elle l'est un peu plus à cause du recadrage. L'ocre du manteau varie
encore légèrement, et les portes ne copient pas exactement leurs modèles réels.

## Crédits des photos de référence

Ces photos ont servi de référence au modèle d'images, qui en a tiré des images nouvelles. Elles ne figurent pas dans le dépôt.

| Ville | Sujet | Auteur | Licence | Source |
|---|---|---|---|---|
| Paris | porte de face | KatG | CC BY-SA 3.0 | [Commons](https://commons.wikimedia.org/wiki/File:Porte_Art_Nouveau_immeuble_Lavirotte.jpg) |
| Paris | poignée de bronze en lézard | Jean-Pierre Dalbéra from Paris, France | CC BY 2.0 | [Commons](https://commons.wikimedia.org/wiki/File:Immeuble_art_nouveau_de_Jules_Lavirotte_%C3%A0_Paris_-_poign%C3%A9e_de_la_porte.jpg) |
| Paris | façade | patrick janicek from Courbevoie, France | CC BY 2.0 | [Commons](https://commons.wikimedia.org/wiki/File:Immeuble_Lavirotte,_29_avenue_Rapp,_Paris_4_July_2017.jpg) |
| Londres | n° 1 : porte à éventail, perron | Georgian Boy 1776 | CC BY-SA 4.0 | [Commons](https://commons.wikimedia.org/wiki/File:1_Bedford_Square.jpg) |
| Londres | alignement de façades | JThomas | CC BY-SA 2.0 | [Commons](https://commons.wikimedia.org/wiki/File:Houses_on_Bedford_Square_WC1_-_geograph.org.uk_-_5316643.jpg) |
| Rome | portail de face, porte fermée | TheGreatRambler | CC BY-SA 4.0 | [Commons](https://commons.wikimedia.org/wiki/File:Zuccari_Palace.jpg) |
| Rome | porte ouverte, vantail vers l'intérieur | Fred Romero from Paris, France | CC BY 2.0 | [Commons](https://commons.wikimedia.org/wiki/File:Roma_-_Bibliotheca_Hertziana_Palazzetto_Zuccari_%2841995844445%29.jpg) |
| Rome | la rue | Sonse | CC BY 2.0 | [Commons](https://commons.wikimedia.org/wiki/File:Via_Gregoriana_%2831505027517%29.jpg) |
| Rabat | porte retenue | Aemazy | CC BY-SA 4.0 | [Commons](https://commons.wikimedia.org/wiki/File:Kasbah_of_the_Udayas,_Rabat_-_carved_wooden_door.jpg) |
| Rabat | rue Jamaa | Aemazy | CC BY-SA 4.0 | [Commons](https://commons.wikimedia.org/wiki/File:Kasbah_of_the_Udayas,_Rabat_-_Rue_Jamaa.jpg) |
| Le Caire | entrée côté rue : arc polylobé | لا روسا | CC BY-SA 3.0 | [Commons](https://commons.wikimedia.org/wiki/File:Bayt_El_Suhaymi_area_004.jpg) |
| Le Caire | moucharabiehs sur la ruelle | لا روسا | CC BY-SA 3.0 | [Commons](https://commons.wikimedia.org/wiki/File:Bayt_El_Suhaymi_area_001.jpg) |
| Pékin | porte retenue | Shizhao | CC BY-SA 3.0 | [Commons](https://commons.wikimedia.org/wiki/File:%E6%9D%A8%E6%98%8C%E6%B5%8E%E6%95%85%E5%B1%85.jpg) |
| Pékin | clous et anneaux | Ermell | CC BY-SA 4.0 | [Commons](https://commons.wikimedia.org/wiki/File:Peking_T%C3%BCr-20110104-RM-105040.jpg) |
| Tokyo | ruelle pavée et maisons de bois | Kabacchi | CC BY 2.0 | [Commons](https://commons.wikimedia.org/wiki/File:Kagurazaka_street_2.jpg) |
| Tokyo | ruelle pavée | Kazuhiko Maeda from Tokyo, Japan | CC BY 2.0 | [Commons](https://commons.wikimedia.org/wiki/File:Kagurazaka_path.jpg) |
| La Havane | porte retenue : petite porte dans la grande | Wolfgang Sauber | CC BY-SA 4.0 | [Commons](https://commons.wikimedia.org/wiki/File:Havanna_Vieja_-_T%C3%BCr_3.jpg) |
| La Havane | bois peint écaillé | Wolfgang Sauber | CC BY-SA 4.0 | [Commons](https://commons.wikimedia.org/wiki/File:Havanna_Vieja_-_T%C3%BCr_1.jpg) |
| Reykjavik | maison retenue : tôle rouge, porte blanche | Michal Gorski | CC BY-SA 3.0 | [Commons](https://commons.wikimedia.org/wiki/File:Bergsta%C3%B0astr%C3%A6ti_33B_-_panoramio.jpg) |
