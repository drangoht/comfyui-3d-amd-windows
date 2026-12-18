<#
.SYNOPSIS
  Test de bout en bout : installe le dépôt dans une copie jetable (.test\), génère la hache d'exemple avec Pixal3D
  (version jeu) et Hunyuan3D 2.1, contrôle les GLB dans Blender, puis supprime la copie.

.DESCRIPTION
  N'utilise pas l'installation réelle et ne touche pas à la configuration de Claude Code (5-configurer-claude.ps1 n'est
  pas lancé). Port 8190. Pour ne pas retélécharger 26 Go, -SourceModeles reprend les modèles d'une installation
  existante (liens durs, SHA256 vérifiés).

.EXAMPLE
  powershell -ExecutionPolicy Bypass -File tests\tester-tout.ps1 -SourceModeles $env:USERPROFILE\ComfyUI-3D\ComfyUI\models
#>
param([string]$SourceModeles, [switch]$Garder)
$ErrorActionPreference = 'Stop'
$depot = Split-Path $PSScriptRoot
$racine = Join-Path $depot '.test\ComfyUI-3D'
$sorties = Join-Path $depot '.test\sorties'
$port = 8190
$py = Join-Path $env:APPDATA 'uv\tools\comfy-mcp\Scripts\python.exe'
$debut = Get-Date
$resultats = [ordered]@{}

function Verifier([string]$nom, [scriptblock]$bloc) {
    $t = Get-Date
    try { & $bloc; $resultats[$nom] = 'OK ({0:N0} s)' -f ((Get-Date) - $t).TotalSeconds }
    catch { $resultats[$nom] = "ÉCHEC : $_"; throw }
}

try {
    Verifier 'installation' {
        $p = @{ Racine = $racine; Port = $port; Modeles = @('base', 'hunyuan') }
        if ($SourceModeles) { $p.Source = $SourceModeles }
        & "$depot\scripts\installer.ps1" @p
        if (-not $?) { throw 'installer.ps1 a échoué' }
    }
    Verifier 'démarrage' {
        & "$depot\scripts\lancer-comfyui-3d.ps1" -Racine $racine -Port $port
        if (-not $?) { throw 'ComfyUI ne démarre pas' }
        if (-not (Select-String -Path "$racine\comfyui.log" -Pattern 'rocm_gfx1201_sdpa' -Quiet)) { throw 'correctif d''attention non chargé' }
    }
    New-Item -ItemType Directory -Force $sorties | Out-Null
    $env:PYTHONIOENCODING = 'utf-8'
    $image = Join-Path $depot 'exemples\hache-viking\image-source.png'
    foreach ($cas in @(@('pixal3d', @('--faces', '12000', '--texture', '1024')), @('hunyuan21', @()))) {
        $moteur, $opts = $cas
        Verifier "génération $moteur" {
            & $py "$depot\scripts\generer3d.py" $image --moteur $moteur --url "http://127.0.0.1:$port" --sortie $sorties --nom "test_$moteur" @opts
            if ($LASTEXITCODE -ne 0) { throw "generer3d.py $moteur : code $LASTEXITCODE" }
        }
    }
    $blender = Get-ChildItem 'C:\Program Files\Blender Foundation\Blender *\blender.exe' -ErrorAction SilentlyContinue | Select-Object -Last 1
    if ($blender) {
        foreach ($glb in Get-ChildItem $sorties -Filter *.glb) {
            Verifier "contrôle $($glb.Name)" {
                # Blender écrit ses avertissements sur stderr : sous PowerShell 5.1 avec Stop, ce serait une exception
                $ErrorActionPreference = 'Continue'
                $s = & $blender.FullName -b --factory-startup --python "$depot\scripts\apercu_glb.py" -- $glb.FullName ($glb.FullName -replace '\.glb$', '.png') 2>&1 |
                    ForEach-Object { "$_" } | Where-Object { $_ -match '^STATS' }
                $ErrorActionPreference = 'Stop'
                if (-not $s -or $s -match 'faces=0') { throw "GLB illisible ou vide : $s" }
                Write-Host "  $s"
            }
        }
    } else { $resultats['contrôle Blender'] = 'sauté (Blender introuvable)' }
}
finally {
    & "$depot\scripts\lancer-comfyui-3d.ps1" -Racine $racine -Port $port -Arreter | Out-Null
    Write-Host "`n=== Bilan ($('{0:N0}' -f ((Get-Date) - $debut).TotalMinutes) min) ===" -ForegroundColor Cyan
    $resultats.GetEnumerator() | ForEach-Object { Write-Host ("  {0,-34} {1}" -f $_.Key, $_.Value) }
    if (-not $Garder) { Start-Sleep 2; Remove-Item (Join-Path $depot '.test') -Recurse -Force -ErrorAction SilentlyContinue }
    else { Write-Host "  copie conservée : $racine ; sorties : $sorties" }
}
