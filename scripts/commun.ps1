# Chemins, versions et fonctions partagés par les scripts (chargé par « . $PSScriptRoot\commun.ps1 »).

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # sinon Invoke-WebRequest est très lent sous PowerShell 5.1
[Console]::OutputEncoding = [Text.Encoding]::UTF8   # accents des scripts Python

# Dossier d'installation : paramètre -Racine des scripts, sinon variable d'environnement COMFYUI3D_RACINE,
# sinon %USERPROFILE%\ComfyUI-3D. tests\tester-tout.ps1 s'en sert pour installer une copie jetable.
if (-not $Racine) { $Racine = if ($env:COMFYUI3D_RACINE) { $env:COMFYUI3D_RACINE } else { Join-Path $env:USERPROFILE 'ComfyUI-3D' } }
$Racine       = [IO.Path]::GetFullPath($Racine)
$ComfyDossier = Join-Path $Racine 'ComfyUI'                 # le dépôt ComfyUI (main.py, models\, custom_nodes\, output\)
$VenvPython   = Join-Path $Racine 'venv\Scripts\python.exe'
$DepotRacine  = Split-Path $PSScriptRoot
if (-not $Port) { $Port = if ($env:COMFYUI3D_PORT) { [int]$env:COMFYUI3D_PORT } else { 8189 } }
$UrlComfy     = "http://127.0.0.1:$Port"

# Versions de référence (testées ensemble le 2026-12-18)
$ComfyVersion   = 'v0.49.2'
$PythonVersion  = '3.12'
$ComfyMcpVersion = '0.13.0'
$ComfyCliVersion = '1.32.0'

# Outils de l'outil uv « comfy-mcp » (serveur MCP + comfy-cli, dont generer3d.py réutilise le convertisseur de workflows)
$OutilComfyMcp = Join-Path $env:APPDATA 'uv\tools\comfy-mcp\Scripts'
$OutilPython   = Join-Path $OutilComfyMcp 'python.exe'

function Etape([string]$t)     { Write-Host "`n=== $t ===" -ForegroundColor Cyan }
function Ok([string]$t)        { Write-Host "  [OK] $t" -ForegroundColor Green }
function Attention([string]$t) { Write-Host "  [!]  $t" -ForegroundColor Yellow }
function Echec([string]$t)     { Write-Host "  [X]  $t" -ForegroundColor Red }
function Info([string]$t)      { Write-Host "       $t" }

function Test-Commande([string]$nom) { [bool](Get-Command $nom -ErrorAction SilentlyContinue) }

function Test-ComfyInstalle { (Test-Path (Join-Path $ComfyDossier 'main.py')) -and (Test-Path $VenvPython) }

# Processus python de cette ComfyUI (lancé depuis ce dossier d'installation)
function Get-ComfyProcessus {
    Get-CimInstance Win32_Process -Filter "Name='python.exe'" |
        Where-Object { $_.CommandLine -like '*main.py*' -and $_.ExecutablePath -like "$Racine*" }
}

function Test-ComfyRepond {
    try { Invoke-WebRequest "$UrlComfy/system_stats" -UseBasicParsing -TimeoutSec 3 | Out-Null; $true } catch { $false }
}

# Interroge un exécutable natif : renvoie sa sortie standard, ou $null s'il échoue (sans exception, sans bruit).
# Nécessaire sous PowerShell 5.1 : avec ErrorActionPreference = Stop, même « 2>$null » transforme stderr en exception.
function Get-Sortie {
    param([string]$Exe, [Parameter(ValueFromRemainingArguments)]$Arguments)
    $ancien = $ErrorActionPreference; $ErrorActionPreference = 'SilentlyContinue'
    try { $s = & $Exe @Arguments 2>$null } catch { $s = $null } finally { $ErrorActionPreference = $ancien }
    if ($LASTEXITCODE -ne 0) { return $null }
    $s
}

# Lance un exécutable natif sans que PowerShell 5.1 transforme sa sortie d'erreur en exception
function Invoke-Natif {
    param([string]$Exe, [Parameter(ValueFromRemainingArguments)]$Arguments)
    $ancien = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { & $Exe @Arguments 2>&1 | ForEach-Object { "$_" } } finally { $ErrorActionPreference = $ancien }
    if ($LASTEXITCODE -ne 0) { throw "$Exe a échoué (code $LASTEXITCODE)" }
}
