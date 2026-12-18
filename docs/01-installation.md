# Installation pas à pas

`scripts\installer.ps1` enchaîne les étapes ci-dessous. Chacune peut être lancée seule (mêmes paramètres `-Racine`,
`-Port`) ou faite à la main. Toutes sont **relançables** : ce qui est déjà fait est sauté.

```powershell
powershell -ExecutionPolicy Bypass -File scripts\installer.ps1 [-Racine D:\IA\ComfyUI-3D] [-Modeles tout] [-AvecClaude] [-AvecBlender]
```

| Paramètre | Défaut | Rôle |
|---|---|---|
| `-Racine` | `%USERPROFILE%\ComfyUI-3D` (ou variable `COMFYUI3D_RACINE`) | dossier d'installation |
| `-Port` | `8189` (ou `COMFYUI3D_PORT`) | port de la ComfyUI 3D ; celle de l'AMD AI Bundle garde 8188 |
| `-Gfx` | `gfx1201` | architecture du GPU : `gfx1201` RX 9070 (XT), `gfx1200` RX 9060 XT, `gfx1151` Ryzen AI Max |
| `-Modeles` | `base,hunyuan` | lots de modèles (`base`, `hunyuan`, `ultratex`, `tout`) |
| `-Source` | — | dossier `models` d'une autre ComfyUI d'où reprendre les modèles (lien dur ou copie) |
| `-AvecClaude` | non | serveur MCP `comfy-3d` + skill `modele-3d-local` pour Claude Code |
| `-AvecBlender` | non | avec `-AvecClaude` : addon MCP for Blender |

## Prérequis

```powershell
winget install Git.Git astral-sh.uv
winget install BlenderFoundation.Blender Gyan.FFmpeg      # aperçus et vidéos (facultatif)
```

Pilote AMD Adrenalin récent. ≈ 30 Go libres pour `base,hunyuan`, ≈ 45 Go pour `tout` (+ ≈ 2 Go de wheels PyTorch en
cache dans `%LOCALAPPDATA%\comfyui-3d-amd-windows\wheels`, supprimable après installation).

## 1. ComfyUI — `1-installer-comfyui.ps1`

TRELLIS.2 et Pixal3D sont natifs dans ComfyUI depuis la 0.34 (nœuds réécrits en PyTorch pur : pas de nvdiffrast ni de
kernel CUDA compilé, ce qui les rend utilisables sur AMD). La ComfyUI de l'AMD AI Bundle est en 0.3.68 : on en installe
une **seconde**, sans toucher à la première.

À la main :
```powershell
git clone --depth 1 --branch v0.49.2 https://github.com/comfyanonymous/ComfyUI.git $env:USERPROFILE\ComfyUI-3D\ComfyUI
uv venv --python 3.12 $env:USERPROFILE\ComfyUI-3D\venv
```

## 2. PyTorch ROCm 10 — `2-installer-pytorch-rocm10.ps1`

Même PyTorch que [comfyui-sdxl-amd-windows](https://github.com/drangoht/comfyui-sdxl-amd-windows/blob/main/docs/02-installation.md) :
`torch 2.13.0+rocm10.0.0`, torchvision 0.28.0, torchaudio 2.11.0.2, les paquets `rocm_sdk_*` et les paquets propres au
GPU `amd_torch_device_gfx1201` / `amd_torchvision_device_gfx1201` / `rocm_sdk_device_gfx1201`. Les wheels sont
reprises de `C:\Program Files\AMD\AMDInstallManager\DownloadedFiles` (si l'AMD AI Bundle est installé) ou du cache de
l'autre dépôt, sinon téléchargées depuis `stable.repo.amd.com`. SHA256 vérifiés.

Deux pièges :
- **`rocm-10.0.0.tar.gz`** doit faire partie de l'installation : c'est lui qui fournit `rocm[libraries]==10.0.0`, dont
  torch dépend. Sans lui : « No solution found when resolving dependencies ».
- Les dépendances de ComfyUI s'installent **sans** les lignes `torch`, `torchvision`, `torchaudio` de
  `requirements.txt` (fichier filtré `requirements-sans-torch.txt`), sinon pip remplace le torch ROCm par un torch
  CUDA ou CPU. Le script vérifie que torch est toujours en `2.13.0+rocm10.0.0` à la fin.

À la main (wheels dans le dossier courant) :
```powershell
uv pip install --python $env:USERPROFILE\ComfyUI-3D\venv\Scripts\python.exe rocm-10.0.0.tar.gz rocm_sdk_*.whl torch-*.whl torchvision-*.whl torchaudio-*.whl amd_*gfx1201*.whl
```

## 3. Modèles — `3-telecharger-modeles.ps1`

| Lot | Fichiers (dossier de `ComfyUI\models`) | Taille |
|---|---|---|
| `base` | `diffusion_models\` trellis_2_int8_convrot, pixal3d_int8_convrot, pixal3d_multiview_int8_convrot · `vae\` trellis_2_shape_vae_bf16, trellis_2_texture_vae_bf16 · `clip_vision\` dino_v3_L_naf_fp32 · `background_removal\` birefnet · `geometry_estimation\` moge_2_vitl_normal_fp16 | 19,4 Go |
| `hunyuan` | `checkpoints\` hunyuan_3d_v2.1 | 6,9 Go |
| `ultratex` | `diffusion_models\` flux-2-klein-base-9b_int8_convrot · `loras\` UltraTex albedo, metallic/roughness, distill · `embeddings\` flux-2-klein-9b_empty_prompt · `vae\` ultratex_flux2_vae_fp32 | 11,8 Go |

Sources : dépôts Comfy-Org sur Hugging Face (TRELLIS.2, Pixal3D, BiRefNet, MoGe, hunyuan3D_2.1_repackaged, UltraTex),
les mêmes que ceux indiqués dans les templates de ComfyUI. Téléchargement avec reprise (`curl -C -`) dans un fichier
`.part`, renommé seulement si taille et SHA256 sont bons. `-Taille` affiche la liste sans rien télécharger.

## 4. Correctif, lanceur, comfy-mcp — `4-configurer.ps1`

- Copie `custom_nodes\rocm_gfx1201_sdpa.py` dans `ComfyUI\custom_nodes` (pourquoi : [05-depannage.md](05-depannage.md#hunyuan3d-cuda-error-invalid-argument)).
- Écrit `Lancer-ComfyUI-3D.bat` dans le dossier d'installation avec `--cuda-device N --port 8189`. N est trouvé par
  `detecter_gpu.py` : sur un Ryzen avec graphiques intégrés, ROCm voit l'iGPU en device 0 (non pris en charge) et la
  RX 9070 en device 1.
- Installe l'outil uv `comfy-mcp` 0.13.0 avec `comfy-cli` 1.32.0 (`uv tool install`) : serveur MCP pour Claude Code,
  et convertisseur de workflows dont se sert `generer3d.py`. Désactive la télémétrie de comfy-cli.

## 5. Claude Code et Blender — `5-configurer-claude.ps1` (facultatif)

- `claude mcp add comfy-3d --scope user …` : le serveur MCP de Comfy-Org, pointé sur `http://127.0.0.1:8189`.
- Copie le skill `claude\skills\modele-3d-local\SKILL.md` dans `%USERPROFILE%\.claude\skills\`, avec les chemins de la
  machine (installation, dépôt, Blender).
- Avec `-AvecBlender` : `uvx mcp-for-blender install-addon` (addon « MCP for Blender ») et déclaration du serveur MCP
  `blender` s'il manque. Dans Blender : Préférences → Add-ons → activer « MCP for Blender » ; il démarre son serveur
  tout seul à l'ouverture.

Redémarrer Claude Code ensuite.

## Mettre à jour ComfyUI

Changer `$ComfyVersion` dans `scripts\commun.ps1`, puis relancer `1-installer-comfyui.ps1` et
`2-installer-pytorch-rocm10.ps1` (qui réinstalle les dépendances sans toucher à torch). Les identifiants de nœuds
utilisés par `generer3d.py` sont ceux des templates de `comfyui-workflow-templates` 0.11.139 : les revérifier avec
`--api-seulement` après une mise à jour.

## Désinstaller

Supprimer le dossier d'installation, `%LOCALAPPDATA%\comfyui-3d-amd-windows`, l'outil (`uv tool uninstall comfy-mcp`),
le serveur MCP (`claude mcp remove comfy-3d --scope user`) et le skill (`%USERPROFILE%\.claude\skills\modele-3d-local`).
