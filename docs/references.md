# Références et licences

Versions utilisées et vérifiées le 2026-12-18. **Aucun poids de modèle n'est redistribué dans ce dépôt** : les
scripts les téléchargent depuis les dépôts officiels, et chacun reste soumis à sa licence. Lire celles-ci avant tout
usage commercial des modèles générés.

## Modèles (Hugging Face)

| Modèle | Dépôt de téléchargement | Origine | Licence |
|---|---|---|---|
| TRELLIS.2 (int8 convrot, VAE forme et texture) | [Comfy-Org/TRELLIS.2](https://huggingface.co/Comfy-Org/TRELLIS.2) | [microsoft/TRELLIS.2-4B](https://huggingface.co/microsoft/TRELLIS.2-4B) | MIT |
| Pixal3D (image unique et multivue) | [Comfy-Org/Pixal3D](https://huggingface.co/Comfy-Org/Pixal3D) | Pixal3D | MIT (fiche Comfy-Org) |
| DINOv3 ViT-L (encodeur d'image de TRELLIS.2 / Pixal3D) | Comfy-Org/TRELLIS.2 | [facebook/dinov3-vitl16-pretrain-lvd1689m](https://huggingface.co/facebook/dinov3-vitl16-pretrain-lvd1689m) | **DINOv3 License** (Meta) |
| MoGe-2 ViT-L normal (estimation de la caméra, Pixal3D) | [Comfy-Org/MoGe](https://huggingface.co/Comfy-Org/MoGe) | [Ruicheng/moge-2-vitl-normal](https://huggingface.co/Ruicheng/moge-2-vitl-normal) | **CC BY-NC-SA 4.0** (non commercial) |
| BiRefNet (détourage) | [Comfy-Org/BiRefNet](https://huggingface.co/Comfy-Org/BiRefNet) | [ZhengPeng7/BiRefNet](https://huggingface.co/ZhengPeng7/BiRefNet) | MIT |
| Hunyuan3D 2.1 (forme) | [Comfy-Org/hunyuan3D_2.1_repackaged](https://huggingface.co/Comfy-Org/hunyuan3D_2.1_repackaged) | [tencent/Hunyuan3D-2.1](https://huggingface.co/tencent/Hunyuan3D-2.1) | **Tencent Hunyuan Community License** : ne s'applique pas dans l'UE, au Royaume-Uni ni en Corée du Sud |
| UltraTex (Flux.2 Klein 9B + LoRA PBR) | [Comfy-Org/UltraTex](https://huggingface.co/Comfy-Org/UltraTex) | [black-forest-labs/FLUX.2-klein-base-9B](https://huggingface.co/black-forest-labs/FLUX.2-klein-base-9B) | **FLUX Non-Commercial License** |

En pratique : pour un usage **personnel ou non commercial**, tout est utilisable (sauf Hunyuan3D 2.1 dans l'UE, au
Royaume-Uni et en Corée du Sud). Pour un usage **commercial**, vérifier en particulier MoGe-2 (dont dépend Pixal3D),
DINOv3 et UltraTex ; TRELLIS.2 avec `--moteur trellis2` n'utilise pas MoGe-2.

### Modèles du film Seuils (non installés par les scripts)

| Modèle | Dépôt de téléchargement | Licence |
|---|---|---|
| LTX-2.5 22B distillé (int8), encodeur Gemma 4 12B, VAE vidéo et audio | [Lightricks/LTX-2.5](https://huggingface.co/Lightricks/LTX-2.5) (accès conditionné) | [LTX-2.x Community License](https://github.com/Lightricks/LTX-2/blob/main/LICENSE-2_x) |
| Qwen-Image-Edit-2511 | [Comfy-Org/Qwen-Image-Edit_ComfyUI](https://huggingface.co/Comfy-Org/Qwen-Image-Edit_ComfyUI) | Apache-2.0 |
| LoRA Qwen-Image-Edit-2511 Lightning | [lightx2v/Qwen-Image-Edit-2511-Lightning](https://huggingface.co/lightx2v/Qwen-Image-Edit-2511-Lightning) | Apache-2.0 |
| Qwen2.5-VL 7B et VAE Qwen-Image | [Comfy-Org/Qwen-Image_ComfyUI](https://huggingface.co/Comfy-Org/Qwen-Image_ComfyUI) | Apache-2.0 |

Fichiers, tailles, outils et crédits des photos de référence : [exemples/videos/seuils.md](../exemples/videos/seuils.md).

## Logiciels

| Outil | Version | Lien | Licence |
|---|---|---|---|
| ComfyUI | 0.49.2 | [comfyanonymous/ComfyUI](https://github.com/comfyanonymous/ComfyUI) | GPL-3.0 |
| comfyui-workflow-templates (templates 3D utilisés par `generer3d.py`) | 0.11.139 | [Comfy-Org/workflow_templates](https://github.com/Comfy-Org/workflow_templates) | MIT |
| PyTorch ROCm (paquets AMD) | torch 2.13.0+rocm10.0.0 | [AMD ROCm](https://rocm.docs.amd.com/) | BSD-3 (PyTorch), licences AMD (ROCm) |
| comfy-mcp (serveur MCP de Comfy-Org) | 0.13.0 | [PyPI comfy-mcp](https://pypi.org/project/comfy-mcp/) | voir PyPI |
| comfy-cli | 1.32.0 | [Comfy-Org/comfy-cli](https://github.com/Comfy-Org/comfy-cli) | GPL-3.0 |
| MCP for Blender | addon 22 | [PyPI mcp-for-blender](https://pypi.org/project/mcp-for-blender/) | voir PyPI |
| Blender | 4.5 / 5.0 | [blender.org](https://www.blender.org/) | GPL |
| uv | — | [astral-sh/uv](https://github.com/astral-sh/uv) | MIT / Apache-2.0 |
| ffmpeg | — | [ffmpeg.org](https://ffmpeg.org/) | LGPL / GPL |
| Claude Code | — | [claude.com/claude-code](https://claude.com/claude-code) | conditions d'Anthropic |

## Contenus d'exemple

- `exemples/hache-viking/image-source.png` : image d'entrée du template « Pixal3D & TRELLIS.2: Image to Model »,
  dépôt [Comfy-Org/workflow_templates](https://github.com/Comfy-Org/workflow_templates) (MIT).
- Le GLB, les aperçus et les vidéos du même dossier, et `images/comparaison-moteurs.png`, ont été générés à partir de
  cette image avec les scripts de ce dépôt. Aucun modèle 3D issu de Hunyuan3D 2.1 n'est fourni : seul son aperçu
  figure dans la planche de comparaison.

## Dépôt voisin

- [drangoht/comfyui-sdxl-amd-windows](https://github.com/drangoht/comfyui-sdxl-amd-windows) : génération d'images
  (SDXL, Qwen-Image) sur la même machine avec la ComfyUI de l'AMD AI Bundle ; utile pour créer les images de départ.
