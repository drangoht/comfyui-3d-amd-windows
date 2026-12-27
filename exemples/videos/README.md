# Vidéos

## Seuils

[![Aperçu de Seuils](seuils.gif)](seuils.md)

Neuf portes, neuf capitales, une minute, avec des images entièrement générées par IA (Qwen-Image-Edit et LTX-2.5).
**[Voir le film et ses étapes de fabrication](seuils.md)**

## Premiers tests de vidéos

Ces deux films sont **mes tout premiers tests de vidéos** avec Blender et Claude Code, en décembre 2026, sur la machine
décrite dans le [README principal](../../README.md) (Radeon RX 9070). Ce sont des essais, avec leurs défauts : ils
montrent ce que la chaîne sait faire aujourd'hui, pas un travail de studio.

| Film | Durée du film | Temps de création total | dont rendu final |
|---|---|---|---|
| La Dernière Orbite | 1 min | **3 h 32** | ≈ 1 h 40 (14 plans sur 21 rendus deux fois) |
| La Planète Juteuse | 30 s | **1 h 31** | ≈ 1 h 05 |

Temps réel écoulé entre l'envoi du prompt et le film monté, relevé dans les journaux de session et les dates des
fichiers : réflexion de Claude Code, calculs, essais et corrections compris. Les outils (Blender, ComfyUI et ses modèles)
étaient déjà installés.

## La Dernière Orbite — bataille spatiale

https://github.com/user-attachments/assets/fbfbc719-0880-4af2-9fb3-23d97ca8e50a

Une minute de bataille autour de la Terre, entre une flotte de cuirassés et des vaisseaux vivants. Pas de voix.

### Prompt d'origine

> créé un film de combat spatiaux aux alentours de la planète terre avec des myriades de vaisseaux et d'énorme cuirassés, des tirs lasers des explosion, digne d'un georges lucas ou steven spielberg. Tu peux prendre des inspirations de la guerre des étoiles, star gate, battlestar galactica, albator, star trek. Ce film doit durer 1 min, il doit mélanger des vues extérieurs et intérieurs opposants des vaisseaux très technologique à des vaisseaux biologiques. La vidéo oit durer 1  minute. Pas de voix mais des effets sonores accompagnés de musiques épiques à la hans zimmer.

Un seul message a suivi, en cours de route :

> n'oublie pas le post processing cinema à la fin

### Étapes et durées

| Étape | Durée |
|---|---|
| Images de concept (SDXL), simulations d'explosions et musique, en parallèle | 35 min |
| 10 modèles 3D (Pixal3D), pendant l'écriture des plans et les premiers essais | 40 min |
| Animatique complète en basse définition, puis corrections | 30 min |
| Premier rendu final en 1080p | 1 h |
| Correction d'un défaut (tirs et débris visibles trop tôt) et nouveau rendu de 14 plans | 40 min |
| Mixage du son, post-traitement cinéma et montage | 7 min |
| **Total** | **3 h 32** |

### Fabrication

- **Vaisseaux et personnages** : images créées avec SDXL, converties en modèles 3D avec **Pixal3D** (ComfyUI, ce dépôt).
- **Mise en scène et rendu** : 21 plans construits par scripts Python dans Blender 5.0, 1440 images rendues avec Cycles.
- **Explosions** : simulations de feu de Blender (Mantaflow).
- **Finition** : étalonnage, halos, reflets d'objectif et grain ajoutés par script, montage avec ffmpeg.
- **Son** : musique originale jouée avec la banque de sons FluidR3 (licence MIT), effets sonores synthétisés.

Fichier 720p : [la-derniere-orbite.mp4](la-derniere-orbite.mp4?raw=true) (9 Mo) ·
[Télécharger en 1080p](https://github.com/drangoht/comfyui-3d-amd-windows/releases/download/videos-tests-1/La_Derniere_Orbite.mp4) (65 Mo)

## La Planète Juteuse — planète des fruits

https://github.com/user-attachments/assets/25a2a4e7-eae5-460a-a0fa-733b34be2426

Trente secondes de dessin animé : quatre fruits se demandent si leur planète ne serait pas, elle aussi, un fruit.

### Prompt d'origine

> Créé un film en 3d de 30 secondes impliquant des fruits discutant entre eux sur une planète du même thème, tu peux utiliser claude 3d builder ou toutes ressources dont tu as besoin. Le monde doit être très coloré, dans le style pixar avec de magnifique effets graphiques juicy.

### Étapes et durées

| Étape | Durée |
|---|---|
| Dialogues et voix, modélisation, animation, musique et bruitages, essais de rendu | 25 min |
| Rendu final des 720 images | 1 h 05 |
| Montage | 1 min |
| **Total** | **1 h 31** |

### Fabrication

- **Décor, personnages et animation** : construits par script **directement dans Blender**, sans modèle généré par ComfyUI.
- **Voix** : synthèse vocale locale avec Piper, puis transformées en voix de dessin animé.
- **Son** : musique et bruitages synthétisés.

Fichier 720p : [la-planete-juteuse.mp4](la-planete-juteuse.mp4?raw=true) (9 Mo) ·
[Télécharger en 1080p](https://github.com/drangoht/comfyui-3d-amd-windows/releases/download/videos-tests-1/La_Planete_Juteuse.mp4) (57 Mo)

### Crédits des voix (Piper, français)

| Voix | Source | Licence indiquée |
|---|---|---|
| siwis | [SIWIS French Speech Synthesis Database](https://datashare.is.ed.ac.uk/handle/10283/2353) | CC BY 4.0 |
| tom | [French-tts-model-piper](https://git.bksp.space/Tjiho/French-tts-model-piper) | AGPLv3 |
| upmc | [upmc-jessica-data](https://github.com/marytts/upmc-jessica-data), [upmc-pierre-data](https://github.com/marytts/upmc-pierre-data) | CC BY-SA 4.0 |

Les voix ont été modifiées (hauteur et vitesse).
