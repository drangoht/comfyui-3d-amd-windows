"""Correctif local RX 9070 (gfx1201) + torch 2.13.0+rocm10.0.0 sous Windows (2026-12-18).

Avec ces wheels, les backends FLASH_ATTENTION et EFFICIENT_ATTENTION de scaled_dot_product_attention échouent sur
gfx1201 pour certaines formes (ex. 1x16x4096x64 en fp16) : le lancement échoue SANS lever d'erreur, et
« CUDA error: invalid argument » sort à l'opération suivante. D'autres formes marchent, et ComfyUI s'en sert
(TRELLIS.2/Pixal3D). Le VAE de Hunyuan3D 2.1 appelle F.scaled_dot_product_attention directement, avec une forme
qui échoue : le décodage plantait systématiquement.

Ce module, chargé comme nœud personnalisé après comfy.*, force le backend MATH uniquement dans les modules listés
dans MODULES_A_CORRIGER. Il ne fait rien si le GPU n'est pas gfx1201 ou si flash/efficient passent le test
(un futur torch les corrigera peut-être). Diagnostic du 2026-12-18 : https://github.com/drangoht/comfyui-3d-amd-windows (docs/05-depannage.md).
"""
import importlib
import logging

import torch

# Modules qui font « import torch.nn.functional as F » puis F.scaled_dot_product_attention(...) directement
# et qui plantent sur gfx1201. Ajouter ici tout autre module concerné (symptôme : « CUDA error: invalid argument »).
MODULES_A_CORRIGER = ["comfy.ldm.hunyuan3d.vae"]

NODE_CLASS_MAPPINGS = {}
NODE_DISPLAY_NAME_MAPPINGS = {}


def _backend_marche(backend) -> bool:
    from torch.nn.attention import sdpa_kernel
    try:
        q = torch.randn(1, 16, 4096, 64, device="cuda", dtype=torch.float16)  # forme du VAE Hunyuan3D 2.1
        with sdpa_kernel(backend):
            torch.nn.functional.scaled_dot_product_attention(q, q, q)
        torch.cuda.synchronize()
        torch.zeros(1, device="cuda").add_(1).item()
        return True
    except Exception:
        return False


def _appliquer():
    if not (torch.cuda.is_available() and getattr(torch.version, "hip", None)):
        return
    arch = torch.cuda.get_device_properties(torch.cuda.current_device()).gcnArchName.split(":")[0]
    if arch != "gfx1201":
        return
    from torch.nn.attention import SDPBackend
    if _backend_marche(SDPBackend.FLASH_ATTENTION) and _backend_marche(SDPBackend.EFFICIENT_ATTENTION):
        logging.info("[rocm_gfx1201_sdpa] flash/efficient fonctionnent : correctif inutile, rien changé")
        return
    # Correctif CIBLÉ sur les modules qui appellent F.scaled_dot_product_attention eux-mêmes. Un correctif global
    # (drapeaux torch.backends.cuda.enable_*_sdp ou priorité de comfy.ops) faisait passer TRELLIS.2 de 269 s à
    # 475 s : flash marche pour certaines de ses formes, et ComfyUI s'en sert.
    import types
    from torch.nn.attention import sdpa_kernel

    def sdpa_math(*args, **kwargs):
        with sdpa_kernel(SDPBackend.MATH):
            return torch.nn.functional.scaled_dot_product_attention(*args, **kwargs)

    F_math = types.SimpleNamespace(**{k: getattr(torch.nn.functional, k) for k in dir(torch.nn.functional)
                                      if not k.startswith("__")})
    F_math.scaled_dot_product_attention = sdpa_math
    corriges = []
    for nom in MODULES_A_CORRIGER:
        try:
            mod = importlib.import_module(nom)
        except Exception:
            continue
        if getattr(mod, "F", None) is torch.nn.functional:
            mod.F = F_math
            corriges.append(nom)
    logging.info(f"[rocm_gfx1201_sdpa] gfx1201 : SDPA forcé sur MATH dans {', '.join(corriges) or 'aucun module'}")


try:
    _appliquer()
except Exception as e:  # ne jamais empêcher ComfyUI de démarrer
    logging.warning(f"[rocm_gfx1201_sdpa] ignoré : {e}")
