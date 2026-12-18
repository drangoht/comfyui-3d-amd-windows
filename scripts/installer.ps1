<#
.SYNOPSIS
  Installe tout, dans l'ordre : ComfyUI 3D, PyTorch ROCm 10, modèles, correctif + lanceur + comfy-mcp,
  et (facultatif) l'intégration à Claude Code.

.PARAMETER Racine
  Dossier d'installation (défaut : %USERPROFILE%\ComfyUI-3D).
.PARAMETER Modeles
  Lots de modèles : base, hunyuan, ultratex ou tout (défaut : base,hunyuan ≈ 26 Go).
.PARAMETER Source
  Dossier « models » d'une autre ComfyUI où reprendre les modèles déjà téléchargés (lien dur ou copie).
.PARAMETER AvecClaude
  Déclare le serveur MCP comfy-3d et installe le skill modele-3d-local pour Claude Code.
.PARAMETER AvecBlender
  Avec -AvecClaude : installe aussi l'addon MCP for Blender.

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\installer.ps1 -AvecClaude -AvecBlender
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File scripts\installer.ps1 -Racine D:\IA\ComfyUI-3D -Modeles tout
#>
param(
    [string]$Racine,
    [int]$Port,
    [ValidateSet('gfx1201', 'gfx1200', 'gfx1151')][string]$Gfx = 'gfx1201',
    [ValidateSet('base', 'hunyuan', 'ultratex', 'tout')][string[]]$Modeles = @('base', 'hunyuan'),
    [string]$Source,
    [switch]$AvecClaude,
    [switch]$AvecBlender
)
. "$PSScriptRoot\commun.ps1"
$debut = Get-Date
Write-Host "Installation de la ComfyUI 3D dans $Racine (port $Port, $Gfx)" -ForegroundColor Cyan

function Lancer([string]$script, [hashtable]$params) {
    & (Join-Path $PSScriptRoot $script) -Racine $Racine @params
    if (-not $?) { Echec "$script a échoué : corriger puis relancer installer.ps1 (les étapes faites sont sautées)."; exit 1 }
}
Lancer '1-installer-comfyui.ps1' @{}
Lancer '2-installer-pytorch-rocm10.ps1' @{ Gfx = $Gfx }
$p = @{ Lots = $Modeles }; if ($Source) { $p.Source = $Source }
Lancer '3-telecharger-modeles.ps1' $p
Lancer '4-configurer.ps1' @{ Port = $Port; Gfx = $Gfx }
if ($AvecClaude) { Lancer '5-configurer-claude.ps1' @{ Port = $Port; AvecBlender = [bool]$AvecBlender } }

Etape 'Terminé'
Ok ('en {0:N0} min' -f ((Get-Date) - $debut).TotalMinutes)
Info "Lancer : powershell -ExecutionPolicy Bypass -File scripts\lancer-comfyui-3d.ps1   (ou $Racine\Lancer-ComfyUI-3D.bat)"
Info "Générer : voir README.md, « Utilisation »"
