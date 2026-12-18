<#
.SYNOPSIS
  Démarre la ComfyUI 3D en arrière-plan et attend qu'elle réponde (ou dit qu'elle tourne déjà).

.PARAMETER Arreter
  Arrête la ComfyUI 3D lancée depuis ce dossier d'installation.
.PARAMETER Journal
  Fichier où écrire la sortie de ComfyUI (défaut : <Racine>\comfyui.log).
#>
param([string]$Racine, [int]$Port, [switch]$Arreter, [string]$Journal)
. "$PSScriptRoot\commun.ps1"

if ($Arreter) {
    $p = Get-ComfyProcessus
    if (-not $p) { Info 'ComfyUI 3D ne tourne pas.'; exit 0 }
    $p | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
    Ok 'ComfyUI 3D arrêtée'; exit 0
}
if (Test-ComfyRepond) { Ok "ComfyUI répond déjà sur $UrlComfy"; exit 0 }
$bat = Join-Path $Racine 'Lancer-ComfyUI-3D.bat'
if (-not (Test-Path $bat)) { Echec "$bat introuvable : lancer scripts\installer.ps1"; exit 1 }
if (-not $Journal) { $Journal = Join-Path $Racine 'comfyui.log' }
# cmd /c retire le premier et le dernier guillemet de la ligne : l'entourer d'une paire de plus
Start-Process cmd -ArgumentList "/c `"`"$bat`" > `"$Journal`" 2>&1`"" -WindowStyle Hidden
for ($i = 0; $i -lt 90; $i++) {
    if (Test-ComfyRepond) { Ok "ComfyUI 3D prête : $UrlComfy (journal : $Journal)"; exit 0 }
    Start-Sleep 2
}
Echec "ComfyUI ne répond pas après 3 min : voir $Journal"; exit 1
