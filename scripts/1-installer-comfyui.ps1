<#
.SYNOPSIS
  Installe une ComfyUI dédiée à la 3D (tag v0.49.2) et son environnement Python 3.12, dans un dossier à part.

.DESCRIPTION
  TRELLIS.2 et Pixal3D sont intégrés à ComfyUI depuis la version 0.34 : la ComfyUI de l'AMD AI Bundle (0.3.68) est
  trop ancienne. Plutôt que de la mettre à jour (et de risquer de casser ce qui marche), on en installe une seconde :
  git clone du tag, venv Python 3.12 créé par uv. Les deux peuvent coexister (ports 8188 et 8189).
  Prérequis : git et uv (winget install Git.Git ; winget install astral-sh.uv). uv télécharge Python 3.12 si besoin.

.PARAMETER Racine
  Dossier d'installation (défaut : %USERPROFILE%\ComfyUI-3D ou variable COMFYUI3D_RACINE).
#>
param([string]$Racine)
. "$PSScriptRoot\commun.ps1"

Etape "ComfyUI $ComfyVersion dans $Racine"
foreach ($c in 'git', 'uv') {
    if (-not (Test-Commande $c)) { Echec "$c introuvable : winget install $(if ($c -eq 'git') { 'Git.Git' } else { 'astral-sh.uv' })"; exit 1 }
}
New-Item -ItemType Directory -Force $Racine | Out-Null

if (Test-Path (Join-Path $ComfyDossier 'main.py')) {
    $tag = Get-Sortie git -C $ComfyDossier describe --tags
    if ($tag -eq $ComfyVersion) { Ok "ComfyUI déjà présent ($tag)" }
    else {
        Attention "ComfyUI présent en version « $tag » : passage à $ComfyVersion"
        Invoke-Natif git -C $ComfyDossier fetch --depth 1 origin tag $ComfyVersion | Out-Null
        Invoke-Natif git -C $ComfyDossier checkout -q $ComfyVersion | Out-Null
        Ok "ComfyUI $ComfyVersion"
    }
} else {
    Invoke-Natif git -c advice.detachedHead=false clone -q --depth 1 --branch $ComfyVersion https://github.com/comfyanonymous/ComfyUI.git $ComfyDossier | Out-Null
    Ok "ComfyUI $ComfyVersion cloné"
}

Etape "Environnement Python $PythonVersion"
if (Test-Path $VenvPython) { Ok "venv déjà présent : $(& $VenvPython --version)" }
else {
    Invoke-Natif uv venv --python $PythonVersion (Join-Path $Racine 'venv') | Out-Null
    Ok "venv créé : $(& $VenvPython --version)"
}
