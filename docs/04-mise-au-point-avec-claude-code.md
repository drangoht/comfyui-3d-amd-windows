# Mise au point avec Claude Code

Tout ce dépôt a été fait le 18 décembre 2026 en une session de dialogue avec **Claude Code**, dans l'application de
bureau Claude, sur la machine décrite dans le README. La demande de départ : « Recherche ce dont tu as besoin pour
générer des modèles 3D de très bonne qualité en local […] et mets en place ce qui est nécessaire ».

## 1. Recherche

Claude Code a fait l'état des lieux de la machine (RX 9070, ComfyUI 0.3.68 de l'AMD AI Bundle déjà corrigée par
[comfyui-sdxl-amd-windows](https://github.com/drangoht/comfyui-sdxl-amd-windows), Blender 4.5 et 5.0, MCP blender) puis
cherché sur le web :

- **modèles** : TRELLIS.2 et Hunyuan3D en tête des modèles ouverts ; **TRELLIS.2 et Pixal3D natifs dans ComfyUI
  depuis la 0.34**, réécrits en PyTorch pur sans nvdiffrast ni kernel CUDA — le point décisif pour une carte AMD ;
- **MCP** : `comfy-mcp`, le serveur officiel de Comfy-Org pour une ComfyUI locale ; le MCP blender déjà en place (dont
  le `generate_3d` est un service cloud payant) ;
- **skills** : `EL4CTEO/blender-skills` demandait Blender 5.2, non retenu.

## 2. Installation à part

Plutôt que de mettre à jour la ComfyUI de l'AMD AI Bundle (et de risquer de casser ce qui marchait), une seconde
ComfyUI 0.49.2 dans son propre venv, avec le même PyTorch ROCm 10. Premier écueil : `uv pip install` des wheels AMD
refusait torch (« rocm[libraries]==10.0.0 introuvable ») ; il manquait `rocm-10.0.0.tar.gz`, retrouvé dans le script
de l'autre dépôt. Les 38 Go de modèles ont été extraits des templates de ComfyUI eux-mêmes (URL et dossiers), puis
leurs SHA256 recoupés avec ceux de Hugging Face.

## 3. Premier modèle

`generer3d.py` est né de l'idée de piloter le template officiel par l'API plutôt que de réécrire un workflow : la
conversion « format interface → format API » est reprise de comfy-cli. Premier GLB TRELLIS.2 en 4 min 30, contrôlé
par un rendu Blender sans interface (`apercu_glb.py`) : 700 000 faces, textures 4K, propre sous tous les angles.

## 4. Le plantage de Hunyuan3D

Hunyuan3D 2.1 plantait au décodage sur une simple addition (« CUDA error: invalid argument »). Démarche :

1. mode synchrone (`HIP_LAUNCH_BLOCKING=1`) : même ligne ;
2. `--disable-dynamic-vram`, `--bf16-vae` : sans effet ;
3. reproduction hors de ComfyUI avec des hooks qui synchronisent après chaque module : `ln_1` et `attn` « passent »,
   l'addition échoue, et même un `clone()` ; en fp32, dès le premier bloc ;
4. lecture du code de ComfyUI : son test de démarrage de flash attention échoue, ComfyUI s'en protège pour sa propre
   attention, mais le VAE de Hunyuan appelle `F.scaled_dot_product_attention` directement ;
5. test des backends **en forçant la relecture de l'erreur** : seul MATH fonctionne. Les premiers tests isolés
   disaient « tout passe » parce que l'échec est muet.

Premier correctif global (MATH partout) : Hunyuan passe, mais TRELLIS.2 passe de 269 à 475 s. Restreint aux drapeaux
globaux : toujours lent. Ciblé sur le seul module du VAE Hunyuan : toujours lent… et sans le correctif du tout, 629 s.
La lenteur de TRELLIS.2 n'avait donc rien à voir : elle reste inexpliquée (voir [03-moteurs.md](03-moteurs.md)). Le
correctif ciblé a été gardé, car le plus sûr.

## 5. Comparaison, version jeu, dépôt

- Hunyuan modélisait le fond et le socle de l'image : détourage BiRefNet ajouté au vol.
- Comparaison des trois moteurs sur la même image : Pixal3D le plus fidèle, devenu le moteur par défaut.
- Import dans Blender par le MCP, puis une **version jeu** régénérée à 12 000 faces (la normal map garde le relief),
  exportée en GLB de 1,8 Mo.
- Ce dépôt : scripts paramétrables, `generer3d.py` découplé de l'installation (template et GLB passent par l'API),
  `tourner_glb.py` pour les vidéos, test de bout en bout sur une copie jetable (modèles repris par liens durs).

Les choix (installation à part, moteur par défaut, profils rendu et jeu) ont été proposés par Claude Code, validés au
fil du dialogue ; la publication de ce dépôt a été demandée par le propriétaire de la machine.
