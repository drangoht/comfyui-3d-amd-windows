# Dépannage

## Hunyuan3D : « CUDA error: invalid argument »

**Symptôme** : Hunyuan3D 2.1 échoue au nœud `VAEDecodeHunyuan3D`, sur une ligne aussi anodine que
`x = x + self.attn(self.ln_1(x))`, avec `torch.AcceleratorError: CUDA error: invalid argument` (`hipErrorInvalidValue`).
Ni `--disable-dynamic-vram`, ni `--bf16-vae`, ni le VAE en fp32 n'y changent rien. TRELLIS.2 et Pixal3D, eux, marchent.

**Cause** : avec torch 2.13 + ROCm 10 sur `gfx1201`, les backends **FLASH_ATTENTION** et **EFFICIENT_ATTENTION** de
`torch.nn.functional.scaled_dot_product_attention` échouent pour certaines formes (par exemple 1×16×4096×64 en fp16)
**sans lever d'erreur** : le lancement du kernel échoue, et l'erreur n'est signalée qu'à l'opération GPU suivante, ici
l'addition. Seul le backend MATH fonctionne pour ces formes. ComfyUI le détecte au démarrage (« Could not run flash
attention, disabling it ») et se rabat sur sa propre attention, mais le VAE de Hunyuan3D appelle
`F.scaled_dot_product_attention` **directement** : PyTorch y choisit flash, et le décodage plante.

**Piège du diagnostic** : un test isolé du genre « `F.scaled_dot_product_attention(q, q, q)` passe-t-il ? » répond
toujours oui, puisque l'échec est muet. Il faut forcer la relecture de l'erreur en attente :

```python
with sdpa_kernel(SDPBackend.FLASH_ATTENTION):
    F.scaled_dot_product_attention(q, q, q)
torch.cuda.synchronize(); torch.zeros(1, device="cuda").add_(1).item()   # lève l'erreur si le lancement a échoué
```

Résultat sur RX 9070 (1×16×4096×64) : défaut ÉCHEC, FLASH ÉCHEC, EFFICIENT ÉCHEC, **MATH OK**, en fp16 comme en fp32.

**Correction** : `custom_nodes/rocm_gfx1201_sdpa.py`, chargé comme nœud personnalisé. Sur `gfx1201`, et seulement si
flash/efficient échouent vraiment, il remplace `F` dans les modules listés (`MODULES_A_CORRIGER`, aujourd'hui
`comfy.ldm.hunyuan3d.vae`) par une version dont `scaled_dot_product_attention` force le backend MATH. Au démarrage :
`[rocm_gfx1201_sdpa] gfx1201 : SDPA forcé sur MATH dans comfy.ldm.hunyuan3d.vae`.

**Pourquoi pas un correctif global** (`torch.backends.cuda.enable_flash_sdp(False)`) : flash fonctionne pour d'autres
formes, et TRELLIS.2 s'en sert. Un nouveau modèle qui plante de la même façon : ajouter son module à
`MODULES_A_CORRIGER`.

## TRELLIS.2 parfois deux fois plus lent

Voir [03-moteurs.md](03-moteurs.md#durée-de-trellis2-variable). `generer3d.py` décharge les modèles (`/free`) avant
chaque génération, ce qui n'a pas suffi à supprimer l'écart. Non résolu.

## Hunyuan3D modélise le fond

Le template « Hunyuan3D 2.1 » donne l'image telle quelle au modèle : un fond sombre ou un socle deviennent des murs de
géométrie. `generer3d.py` ajoute un détourage BiRefNet et recadre l'objet sur fond blanc (le prétraitement d'origine de
Hunyuan3D-2) ; `--garder-fond` le désactive. Dans l'interface web, détourer l'image avant.

## « No solution found when resolving dependencies » à l'installation de torch

Il manque `rocm-10.0.0.tar.gz` dans la liste des fichiers installés : c'est lui qui fournit `rocm[libraries]==10.0.0`.
`2-installer-pytorch-rocm10.ps1` l'inclut.

## `hipErrorInvalidImage` ou plantage au premier calcul

Mauvais PyTorch (sans kernels `gfx1201`) ou mauvais GPU (l'iGPU du Ryzen) : relancer
`2-installer-pytorch-rocm10.ps1` puis `4-configurer.ps1`, et vérifier :

```powershell
& "$env:USERPROFILE\ComfyUI-3D\venv\Scripts\python.exe" scripts\detecter_gpu.py
```

## ComfyUI ne répond pas / port occupé

`scripts\lancer-comfyui-3d.ps1` écrit la sortie de ComfyUI dans `<installation>\comfyui.log`. Port déjà pris (par
exemple par le test de l'autre dépôt, qui utilise aussi 8189) : `-Port 8191` à l'installation, ou modifier
`Lancer-ComfyUI-3D.bat`.

## Claude ne trouve pas Blender

L'addon « MCP for Blender » doit être activé (Préférences → Add-ons) ; il démarre son serveur (port 9876) à l'ouverture
de Blender. Sinon : barre latérale de la vue 3D → MCP for Blender → *Start MCP Server*. Addon trop ancien :
`uvx mcp-for-blender install-addon`, puis désactiver et réactiver l'addon.

## Messages sans conséquence au démarrage

- `Could not run flash attention, disabling it: CUDA error: invalid argument` : voir plus haut, ComfyUI s'en protège.
- `No module named 'triton'` : pas de triton sous Windows, ComfyUI s'en passe.

## Autre configuration

- **Autre carte RDNA 4** (RX 9060 XT) ou **Ryzen AI Max** : `-Gfx gfx1200` ou `-Gfx gfx1151` à l'installation. Le
  correctif d'attention ne s'active que sur `gfx1201` : si Hunyuan3D plante pareil, ajouter l'architecture dans
  `rocm_gfx1201_sdpa.py`.
- **RDNA 3 ou plus ancien** : les paquets `amd_torch_device_*` de ce dépôt ne s'appliquent pas ; installer le PyTorch
  ROCm adapté (cf. la documentation d'AMD) à l'étape 2, le reste est identique.
- **NVIDIA** : sauter l'étape 2 et installer le torch CUDA de `requirements.txt` ; le correctif d'attention ne fait
  rien hors AMD.
- **Moins de 16 Go de VRAM** : préférer `--texture 2048` ; Hunyuan3D 2.1 est le plus léger.
