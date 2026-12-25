# Premiers tests de vidéos

Ces deux films sont **mes tout premiers tests de vidéos** avec Blender et Claude Code, en décembre 2026, sur la machine
décrite dans le [README principal](../../README.md) (Radeon RX 9070). Ce sont des essais, avec leurs défauts : ils
montrent ce que la chaîne sait faire aujourd'hui, pas un travail de studio.

## La Dernière Orbite — bataille spatiale

https://github.com/user-attachments/assets/fbfbc719-0880-4af2-9fb3-23d97ca8e50a

Une minute de bataille autour de la Terre, entre une flotte de cuirassés et des vaisseaux vivants. Pas de voix.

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
