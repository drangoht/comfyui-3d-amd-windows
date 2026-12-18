"""Image -> modèle 3D (GLB) avec la ComfyUI 3D : Pixal3D, TRELLIS.2 ou Hunyuan3D 2.1.

Lance les templates officiels de ComfyUI par son API HTTP :
  - « Pixal3D & TRELLIS.2: Image to Model » : forme + texture PBR, remaillage, décimation, UV, export GLB ;
  - « Hunyuan3D 2.1 » : forme seule (le script y ajoute le détourage BiRefNet que le template n'a pas).
Le template est lu depuis le serveur, la conversion « format interface -> format API » est celle de comfy-cli, et le
GLB est récupéré par l'API : le script peut tourner de n'importe où, même contre une ComfyUI distante.

À exécuter avec le Python de l'outil uv comfy-mcp (il contient comfy_cli) :
  & "$env:APPDATA\\uv\\tools\\comfy-mcp\\Scripts\\python.exe" generer3d.py image.png [options]

Exemples :
  generer3d.py hache.png                                     Pixal3D, 700 000 faces, textures 4K (rendu)
  generer3d.py hache.png --faces 12000 --texture 2048        version jeu (relief dans la normal map)
  generer3d.py hache.png --moteur trellis2 --seed 7          autre moteur, autre graine
  generer3d.py hache.png --moteur hunyuan21                  forme seule, sans texture
"""
from __future__ import annotations

import argparse
import json
import sys
import time
import urllib.parse
import urllib.request
import uuid
from pathlib import Path

from comfy_cli.workflow_to_api import convert_ui_to_api

TEMPLATE = "3d_pixal3d_trellis2_image_to_model.json"
TEMPLATE_HUNYUAN = "3d_hunyuan3d-v2.1.json"  # forme seule, sans texture

# Identifiants des nœuds des templates (comfyui-workflow-templates 0.11.139, livré avec ComfyUI 0.49.2)
N_IMAGE = "122"           # LoadImage
N_SWITCH_TRELLIS = "316"  # PrimitiveBoolean : true = TRELLIS.2, false = Pixal3D
N_FOND = "248"            # ComfySwitchNode : suppression du fond
N_TEXTURE = "288"         # PrimitiveInt : résolution de texture
N_DECIMATE = "186"        # DecimateMesh : nombre de faces cible
N_SAVE = "322"            # Save3DAdvanced
H_IMAGE, H_SAVE = "2", "10"  # Hunyuan3D 2.1 : LoadImage, SaveGLB
EXTENSIONS_3D = (".glb", ".gltf", ".obj", ".fbx")


def requete(url: str, data: bytes | None = None, entetes: dict | None = None, delai: int = 60) -> bytes:
    req = urllib.request.Request(url, data=data, headers=entetes or {})
    with urllib.request.urlopen(req, timeout=delai) as r:
        return r.read()


def poster_json(url: str, objet: dict) -> dict:
    corps = requete(url, json.dumps(objet).encode(), {"Content-Type": "application/json"})
    return json.loads(corps) if corps.strip() else {}


def televerser(base: str, image: Path) -> str:
    limite = uuid.uuid4().hex
    corps = (
        f"--{limite}\r\nContent-Disposition: form-data; name=\"image\"; filename=\"{image.name}\"\r\n"
        f"Content-Type: application/octet-stream\r\n\r\n"
    ).encode() + image.read_bytes() + (
        f"\r\n--{limite}\r\nContent-Disposition: form-data; name=\"overwrite\"\r\n\r\ntrue\r\n--{limite}--\r\n"
    ).encode()
    rep = json.loads(requete(f"{base}/upload/image", corps, {"Content-Type": f"multipart/form-data; boundary={limite}"}))
    return rep["name"] if not rep.get("subfolder") else f"{rep['subfolder']}/{rep['name']}"


def preparer_workflow(a, base: str) -> tuple[dict, str]:
    hunyuan = a.moteur == "hunyuan21"
    ui = json.loads(requete(f"{base}/templates/{TEMPLATE_HUNYUAN if hunyuan else TEMPLATE}"))
    api = convert_ui_to_api(ui, json.loads(requete(f"{base}/object_info")))
    n_image, n_save = (H_IMAGE, H_SAVE) if hunyuan else (N_IMAGE, N_SAVE)

    if not hunyuan:
        api[N_SWITCH_TRELLIS]["inputs"]["value"] = a.moteur == "trellis2"
        if a.garder_fond:
            api[N_FOND]["inputs"]["switch"] = False
        if a.texture:
            api[N_TEXTURE]["inputs"]["value"] = a.texture
        if a.faces:
            api[N_DECIMATE]["inputs"]["target_face_count"] = a.faces
    else:
        if a.texture or a.faces:
            print("hunyuan21 : --texture et --faces sont ignorés (template forme seule)", file=sys.stderr)
        if not a.garder_fond:
            # Sans détourage, le fond et le socle de l'image deviennent de la géométrie.
            # BiRefNet puis recadrage sur fond blanc (prétraitement d'origine de Hunyuan3D-2).
            api["bgm"] = {"class_type": "LoadBackgroundRemovalModel", "inputs": {"bg_removal_name": "birefnet.safetensors"}}
            api["bg"] = {"class_type": "RemoveBackground",
                         "inputs": {"resolution": 1024, "bg_removal_model": ["bgm", 0], "image": [H_IMAGE, 0]}}
            api["crop"] = {"class_type": "ImageCropToMask",
                           "inputs": {"width": 1024, "height": 1024, "pad_factor": 1.15, "grow_mask": 0,
                                      "background": "#FFFFFF", "images": [H_IMAGE, 0], "masks": ["bg", 0]}}
            for n in api.values():
                if n["class_type"] == "CLIPVisionEncode" and n["inputs"].get("image") == [H_IMAGE, 0]:
                    n["inputs"]["image"] = ["crop", 0]
    if a.seed is not None:
        for n in api.values():
            for cle in ("seed", "noise_seed"):
                if isinstance(n["inputs"].get(cle), int):
                    n["inputs"][cle] = a.seed
    api[n_save]["inputs"]["filename_prefix"] = f"3d/{a.nom or a.image.stem + '_' + a.moteur}"
    return api, n_image


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("image", type=Path)
    p.add_argument("--moteur", choices=["pixal3d", "trellis2", "hunyuan21"], default="pixal3d",
                   help="pixal3d (défaut) : le plus fidèle à l'image ; trellis2 : géométrie très propre, interprète "
                        "davantage ; hunyuan21 : forme seule sans texture (licence Tencent hors UE)")
    p.add_argument("--sortie", type=Path, default=Path.cwd(), help="dossier où écrire le GLB (défaut : dossier courant)")
    p.add_argument("--nom", help="nom du fichier sans extension (défaut : <image>_<moteur>)")
    p.add_argument("--url", default="http://127.0.0.1:8189", help="adresse de la ComfyUI 3D")
    p.add_argument("--seed", type=int, help="graine (défaut : celles du template)")
    p.add_argument("--texture", type=int, choices=[1024, 2048, 4096], help="résolution des textures (défaut 4096)")
    p.add_argument("--faces", type=int, help="faces après décimation (défaut 700 000 ; jeu : 5 000 à 50 000)")
    p.add_argument("--garder-fond", action="store_true", help="ne pas détourer l'image (déjà sur fond uni)")
    p.add_argument("--garder-modeles", action="store_true",
                   help="ne pas décharger les modèles avant (plus rapide si on relance le même moteur)")
    p.add_argument("--api-seulement", type=Path, help="écrire le workflow au format API dans ce fichier, sans lancer")
    a = p.parse_args()
    if not a.image.is_file():
        p.error(f"image introuvable : {a.image}")

    base = a.url.rstrip("/")
    try:
        requete(f"{base}/system_stats", delai=5)
    except OSError:
        print(f"ComfyUI ne répond pas sur {base} : la lancer d'abord (scripts\\lancer-comfyui-3d.ps1)", file=sys.stderr)
        return 3
    api, n_image = preparer_workflow(a, base)

    if a.api_seulement:
        api[n_image]["inputs"]["image"] = a.image.name
        a.api_seulement.write_text(json.dumps(api, indent=1), encoding="utf-8")
        print(f"workflow API écrit : {a.api_seulement}")
        return 0

    if not a.garder_modeles:
        poster_json(f"{base}/free", {"unload_models": True, "free_memory": True})
    api[n_image]["inputs"]["image"] = televerser(base, a.image)
    rep = poster_json(f"{base}/prompt", {"prompt": api, "client_id": uuid.uuid4().hex})
    if rep.get("node_errors"):
        print(json.dumps(rep["node_errors"], indent=1, ensure_ascii=False), file=sys.stderr)
        return 1
    pid = rep["prompt_id"]
    print(f"en file : {pid} ({a.moteur})", flush=True)

    debut = time.time()
    while True:
        time.sleep(3)
        hist = json.loads(requete(f"{base}/history/{pid}"))
        if pid in hist:
            h = hist[pid]
            break
    statut = h.get("status", {})
    if statut.get("status_str") != "success":
        for m in statut.get("messages", []):
            if m[0] == "execution_error":
                d = m[1]
                print(f"ERREUR nœud {d.get('node_id')} {d.get('node_type')} : {d.get('exception_message')}", file=sys.stderr)
        return 1

    a.sortie.mkdir(parents=True, exist_ok=True)
    ecrits = []
    for sorties in h.get("outputs", {}).values():
        for liste in sorties.values():
            for f in liste if isinstance(liste, list) else []:
                if isinstance(f, dict) and str(f.get("filename", "")).lower().endswith(EXTENSIONS_3D) \
                        and f.get("type", "output") == "output":
                    q = urllib.parse.urlencode({"filename": f["filename"], "subfolder": f.get("subfolder", ""), "type": "output"})
                    dst = a.sortie / f["filename"]
                    dst.write_bytes(requete(f"{base}/view?{q}", delai=300))
                    ecrits.append(dst)
    print(f"terminé en {time.time() - debut:.0f} s")
    for c in ecrits:
        print(f"GLB : {c}")
    if not ecrits:
        print("aucun fichier 3D dans les sorties (voir ComfyUI\\output\\3d)", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main())
