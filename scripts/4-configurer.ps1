<#
.SYNOPSIS
  Installe le correctif d'attention pour RDNA 4, le lanceur, et l'outil comfy-mcp (serveur MCP + comfy-cli).

.DESCRIPTION
  - custom_nodes\rocm_gfx1201_sdpa.py : sans lui, Hunyuan3D 2.1 plante (« CUDA error: invalid argument ») sur RX 9070,
    cf. docs\05-depannage.md.
  - Lancer-ComfyUI-3D.bat dans le dossier d'installation, avec le bon --cuda-device : ROCm voit aussi l'iGPU des
    Ryzen (device 0, non pris en charge), la carte dédiée est souvent le device 1.
  - Outil uv « comfy-mcp » (Comfy-Org) avec comfy-cli : le serveur MCP pour Claude Code, et le convertisseur de
    workflows dont se sert generer3d.py. Télémétrie de comfy-cli désactivée.

.PARAMETER Gfx
  Architecture du GPU à donner à ComfyUI (défaut gfx1201 = RX 9070 / 9070 XT).
#>
param(
    [string]$Racine,
    [int]$Port,
    [string]$Gfx = 'gfx1201'
)
. "$PSScriptRoot\commun.ps1"
if (-not (Test-ComfyInstalle)) { Echec "ComfyUI introuvable dans $Racine : lancer d'abord 1-installer-comfyui.ps1"; exit 1 }

Etape 'Correctif d''attention RDNA 4'
Copy-Item (Join-Path $DepotRacine 'custom_nodes\rocm_gfx1201_sdpa.py') (Join-Path $ComfyDossier 'custom_nodes') -Force
Ok 'custom_nodes\rocm_gfx1201_sdpa.py'

Etape 'Lanceur'
$env:PYTHONIOENCODING = 'utf-8'
$index = Get-Sortie $VenvPython -X utf8 (Join-Path $PSScriptRoot 'detecter_gpu.py') --gfx $Gfx --index-seul
if (-not $index) {
    Attention "GPU $Gfx non trouvé : device 0 par défaut (voir scripts\detecter_gpu.py)"; $index = 0
}
$bat = Join-Path $Racine 'Lancer-ComfyUI-3D.bat'
@"
@echo off
rem ComfyUI 3D (TRELLIS.2, Pixal3D, Hunyuan3D 2.1, UltraTex) - http://127.0.0.1:$Port
rem --cuda-device $index : GPU $Gfx (ROCm peut aussi voir l'iGPU du processeur, non pris en charge).
title ComfyUI 3D
cd /d "%~dp0ComfyUI"
"%~dp0venv\Scripts\python.exe" main.py --cuda-device $index --port $Port --listen 127.0.0.1 %*
"@ | Set-Content -Encoding ascii $bat
Ok "$bat (--cuda-device $index, port $Port)"

Etape "Outil comfy-mcp $ComfyMcpVersion + comfy-cli $ComfyCliVersion"
$present = if (Test-Path $OutilPython) { Get-Sortie $OutilPython -c "import importlib.metadata as m;print(m.version('comfy-mcp'))" }
if ($present -eq $ComfyMcpVersion) { Ok "déjà installé ($present)" }
else {
    Invoke-Natif uv tool install --force "comfy-mcp==$ComfyMcpVersion" --with "comfy-cli==$ComfyCliVersion" | Select-Object -Last 1 | ForEach-Object { Info $_ }
    Ok "installé dans $OutilComfyMcp"
}
$comfy = Join-Path $OutilComfyMcp 'comfy.exe'
Invoke-Natif $comfy --skip-prompt tracking disable | Out-Null
Ok 'télémétrie de comfy-cli désactivée'
