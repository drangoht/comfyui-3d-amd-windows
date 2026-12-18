<#
.SYNOPSIS
  Télécharge les modèles 3D depuis Hugging Face (dépôts officiels Comfy-Org), avec reprise et contrôle SHA256.

.DESCRIPTION
  Trois lots :
    base     (≈ 19 Go) TRELLIS.2 + Pixal3D (+ multivues), VAE forme/texture, DINOv3, BiRefNet, MoGe-2
    hunyuan  (≈ 7 Go)  Hunyuan3D 2.1 (forme seule) — licence Tencent, ne s'applique pas dans l'UE, au Royaume-Uni
                       ni en Corée du Sud
    ultratex (≈ 12 Go) Flux.2 Klein 9B int8 + LoRA UltraTex : retexturage PBR d'un mesh existant
  Un fichier déjà présent avec le bon SHA256 est sauté. -Source permet de reprendre des modèles déjà présents ailleurs
  (autre installation) : lien dur si même disque, copie sinon, toujours vérifiés.

.PARAMETER Lots
  base, hunyuan, ultratex ou tout (défaut : base,hunyuan).
.PARAMETER Source
  Dossier « models » d'une autre ComfyUI où chercher les fichiers avant de les télécharger.
.PARAMETER Taille
  Affiche seulement la liste et la taille, sans rien télécharger.
#>
param(
    [string]$Racine,
    [ValidateSet('base', 'hunyuan', 'ultratex', 'tout')][string[]]$Lots = @('base', 'hunyuan'),
    [string]$Source,
    [switch]$Taille
)
. "$PSScriptRoot\commun.ps1"
if ($Lots -contains 'tout') { $Lots = @('base', 'hunyuan', 'ultratex') }
$Modeles = Join-Path $ComfyDossier 'models'
$HF = 'https://huggingface.co'

# dossier de models\, dépôt Hugging Face, chemin dans le dépôt, taille, SHA256 (vérifiés le 2026-12-18)
$Catalogue = @{
    base = @(
        @('diffusion_models', 'Comfy-Org/TRELLIS.2', 'diffusion_models/trellis_2_int8_convrot.safetensors', 5253048192, 'd01952ad137213f6a868f86b6b877026276f84af5eec23069217475a0bad3a31'),
        @('diffusion_models', 'Comfy-Org/Pixal3D', 'diffusion_models/pixal3d_int8_convrot.safetensors', 5584555824, '4621eac3b715484f79303c7152af641fe0b2b14f4d0e3d394fd6922d00f955ec'),
        @('diffusion_models', 'Comfy-Org/Pixal3D', 'diffusion_models/pixal3d_multiview_int8_convrot.safetensors', 5584555824, '6b1eb3328930d921d3b57508d9c46cceec1c174dcedeebc14f176ab67d49f477'),
        @('vae', 'Comfy-Org/Pixal3D', 'vae/trellis_2_shape_vae_bf16.safetensors', 1095844024, 'de0cb4949a76c59ee5c091a995a69bcc8c51d5aeda939f0c641a50d2a72341f4'),
        @('vae', 'Comfy-Org/Pixal3D', 'vae/trellis_2_texture_vae_bf16.safetensors', 948461364, '714e5ebf094a610e12a8e3b5175c18a62f37f6ea4218acb6073644456b73ab0e'),
        @('clip_vision', 'Comfy-Org/Pixal3D', 'clip_vision/dino_v3_L_naf_fp32.safetensors', 1215214176, '4ad2ec4e0879a5b5b04cd97325cc37da954a7b6edca5170b86510f17f2b2290f'),
        @('background_removal', 'Comfy-Org/BiRefNet', 'background_removal/birefnet.safetensors', 444473596, '9ab37426bf4de0567af6b5d21b16151357149139362e6e8992021b8ce356a154'),
        @('geometry_estimation', 'Comfy-Org/MoGe', 'geometry_estimation/moge_2_vitl_normal_fp16.safetensors', 661859924, 'cb1a692d03235671e959e81360d7b4d9f44aefadb1f852d6ca6aa17799d5e31f')
    )
    hunyuan = @(
        , @('checkpoints', 'Comfy-Org/hunyuan3D_2.1_repackaged', 'hunyuan_3d_v2.1.safetensors', 7365943290, '5f21e98a6cb99b13b5e224abaee33929570fff7af2b6a0060001559a04ba9d72')
    )
    ultratex = @(
        @('diffusion_models', 'Comfy-Org/UltraTex', 'diffusion_models/flux-2-klein-base-9b_int8_convrot.safetensors', 9439884541, '6cb081e6ad1bc876f5edaf757ce36ec1419969e8b97e6dc0771cd3ff7d864771'),
        @('loras', 'Comfy-Org/UltraTex', 'loras/ultratex_flux2_klein_9b_albedo_lora_bf16.safetensors', 478172752, '3b1915177a81bc2ab43f501355bf39113df0128e6cbc6fedf8b8621d5e06a01c'),
        @('loras', 'Comfy-Org/UltraTex', 'loras/ultratex_flux2_klein_9b_metallic_roughness_lora_bf16.safetensors', 478172752, '13e94f5a30a789b1e3e76d8c96cbba5f52fb2f68411e56377f382e145da23fc1'),
        @('loras', 'Comfy-Org/UltraTex', 'loras/flux-2-klein-9b_distill_lora_avg_rank_345_bf16.safetensors', 1955413970, 'a9a237e964289a842db1d900c46fb949d15cab9b46f87c950e6b53454fb3d882'),
        @('embeddings', 'Comfy-Org/UltraTex', 'embeddings/flux-2-klein-9b_empty_prompt.safetensors', 25170136, 'e669c60cb10b22a71b4fd5b7150595cc95090bd7958abe4a8e6917a482957de7'),
        @('vae', 'Comfy-Org/UltraTex', 'vae/ultratex_flux2_vae_fp32.safetensors', 336211292, '48d3b69e2c4667ea8d26972d67b28cdf4e0d63fa25b39dd2bb2849041ddc5a1f')
    )
}

function Test-Fichier($chemin, $taille, $sha) {
    (Test-Path $chemin) -and (Get-Item $chemin).Length -eq $taille -and (Get-FileHash $chemin -Algorithm SHA256).Hash.ToLower() -eq $sha
}

Etape "Modèles 3D : $($Lots -join ', ')"
if (-not $Taille -and -not (Test-Path $ComfyDossier)) { Echec "ComfyUI introuvable dans $Racine : lancer d'abord 1-installer-comfyui.ps1"; exit 1 }
$total = 0
foreach ($lot in $Lots) {
    foreach ($m in $Catalogue[$lot]) {
        $dossier, $depot, $chemin, $octets, $sha = $m
        $nom = Split-Path $chemin -Leaf
        $dest = Join-Path (Join-Path $Modeles $dossier) $nom
        $total += $octets
        $go = '{0,6:N2} Go' -f ($octets / 1GB)
        if ($Taille) { Info "$go  [$lot] $dossier\$nom"; continue }
        New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
        if ((Test-Path $dest) -and (Get-Item $dest).Length -eq $octets) {
            if (Test-Fichier $dest $octets $sha) { Ok "$go  $dossier\$nom (déjà présent)"; continue }
            Remove-Item $dest
        }
        $src = if ($Source) { Join-Path (Join-Path $Source $dossier) $nom }
        if ($src -and (Test-Fichier $src $octets $sha)) {
            if ((Split-Path -Qualifier ([IO.Path]::GetFullPath($src))) -eq (Split-Path -Qualifier $dest)) {
                New-Item -ItemType HardLink -Path $dest -Target $src | Out-Null; Ok "$go  $dossier\$nom (lien dur vers $Source)"
            } else {
                Copy-Item $src $dest; Ok "$go  $dossier\$nom (copié de $Source)"
            }
            continue
        }
        Info "téléchargement $go  $dossier\$nom…"
        $part = "$dest.part"
        curl.exe -L -f -s -S -C - --retry 5 -o "$part" "$HF/$depot/resolve/main/$chemin"
        if ($LASTEXITCODE -ne 0) { Echec "échec : $HF/$depot/resolve/main/$chemin (relancer le script pour reprendre)"; exit 1 }
        if (-not (Test-Fichier $part $octets $sha)) { Remove-Item $part; Echec "SHA256 ou taille incorrects : $nom"; exit 1 }
        Move-Item $part $dest
        Ok "$go  $dossier\$nom (SHA256 vérifié)"
    }
}
Info ('Total : {0:N2} Go' -f ($total / 1GB))
