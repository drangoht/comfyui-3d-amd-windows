<#
.SYNOPSIS
  Facultatif : branche l'installation sur Claude Code (serveur MCP comfy-3d, skill modele-3d-local, addon Blender).

.DESCRIPTION
  - Déclare le serveur MCP « comfy-3d » (comfy-mcp de Comfy-Org) dans la configuration utilisateur de Claude Code,
    pointé sur cette ComfyUI.
  - Installe le skill « modele-3d-local » dans %USERPROFILE%\.claude\skills\, chemins de cette machine renseignés.
  - Avec -AvecBlender : installe ou met à jour l'addon « MCP for Blender » (mcp-for-blender) et déclare son serveur MCP
    « blender » s'il ne l'est pas déjà. Blender 4.2 ou plus doit être installé.
  Prérequis : Claude Code (commande « claude ») pour la déclaration des serveurs MCP.
#>
param(
    [string]$Racine,
    [int]$Port,
    [switch]$AvecBlender
)
. "$PSScriptRoot\commun.ps1"

function Invoke-Claude {
    # claude.ps1 (npm) avale le « -- » : passer par claude.cmd quand il existe
    $cmd = Get-Command claude.cmd -ErrorAction SilentlyContinue
    $exe = if ($cmd) { $cmd.Source } else { (Get-Command claude).Source }
    $ancien = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
    try { & $exe @args 2>&1 | ForEach-Object { "$_" } } finally { $ErrorActionPreference = $ancien }
}

Etape 'Serveur MCP comfy-3d'
$mcp = Join-Path $OutilComfyMcp 'comfy-mcp.exe'
if (-not (Test-Path $mcp)) { Echec 'comfy-mcp absent : lancer d''abord 4-configurer.ps1'; exit 1 }
if (-not (Test-Commande claude)) { Attention 'Claude Code (commande claude) introuvable : serveur MCP non déclaré' }
else {
    Invoke-Claude mcp remove comfy-3d --scope user | Out-Null
    Invoke-Claude mcp add comfy-3d --scope user -e "COMFY_BIN=$(Join-Path $OutilComfyMcp 'comfy.exe')" `
        -e "COMFY_LOCAL_URL=$UrlComfy" -e "COMFYUI_URL=$UrlComfy" -- $mcp | ForEach-Object { Info $_ }
    Invoke-Natif (Join-Path $OutilComfyMcp 'comfy.exe') --skip-prompt set-default $ComfyDossier | Out-Null
    Ok "comfy-3d -> $UrlComfy (espace de travail comfy-cli : $ComfyDossier)"
}

Etape 'Skill modele-3d-local'
$blender = Get-ChildItem 'C:\Program Files\Blender Foundation\Blender *\blender.exe' -ErrorAction SilentlyContinue |
    Sort-Object { [version]($_.Directory.Name -replace '[^\d.]', '') } -Descending | Select-Object -First 1
$blenderChemin = if ($blender) { $blender.FullName } else { 'blender.exe' }
if (-not $blender) { Attention 'Blender introuvable dans Program Files : « blender.exe » supposé dans le PATH' }
$dest = Join-Path $env:USERPROFILE '.claude\skills\modele-3d-local'
New-Item -ItemType Directory -Force $dest | Out-Null
$modele = Get-Content -Raw -Encoding UTF8 (Join-Path $DepotRacine 'claude\skills\modele-3d-local\SKILL.md')
$texte = $modele.Replace('{{RACINE}}', $Racine).Replace('{{DEPOT}}', $DepotRacine).Replace('{{URL}}', $UrlComfy).Replace('{{BLENDER}}', $blenderChemin)
[IO.File]::WriteAllText((Join-Path $dest 'SKILL.md'), $texte, (New-Object Text.UTF8Encoding $false))
Ok "$dest\SKILL.md (Blender : $blenderChemin)"

if ($AvecBlender) {
    Etape 'Addon MCP for Blender'
    Invoke-Natif uvx mcp-for-blender install-addon | Select-Object -Last 1 | ForEach-Object { Info $_ }
    if (Test-Commande claude) {
        $existe = Invoke-Claude mcp get blender
        if ($LASTEXITCODE -eq 0) { Ok 'serveur MCP blender déjà déclaré' }
        else { Invoke-Claude mcp add blender --scope user -- uvx mcp-for-blender | ForEach-Object { Info $_ }; Ok 'serveur MCP blender déclaré' }
    }
    Info 'Dans Blender : Préférences > Add-ons > activer « MCP for Blender » (il démarre son serveur tout seul).'
}
Info 'Redémarrer Claude Code pour qu''il charge les nouveaux serveurs MCP et le skill.'
