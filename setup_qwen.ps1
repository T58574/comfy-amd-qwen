# Setup script for ComfyUI + Qwen-Image 2.1 (AMD Windows)
$ErrorActionPreference = "Stop"

$baseDir = $PSScriptRoot
if (-not $baseDir) { $baseDir = Get-Location }

Write-Host "=== [1/6] Unpacking ComfyUI Portable for AMD ===" -ForegroundColor Cyan
$archivePath = Join-Path $baseDir "ComfyUI_windows_portable_amd.7z"
$sevenZip = "C:\Program Files\7-Zip\7z.exe"

if (-not (Test-Path $archivePath)) {
    throw "Archive $archivePath not found. Please wait until download completes."
}

if (-not (Test-Path (Join-Path $baseDir "ComfyUI_windows_portable"))) {
    Write-Host "Extracting archive using 7-Zip..."
    & $sevenZip x $archivePath "-o$baseDir" -y
} else {
    Write-Host "ComfyUI_windows_portable already extracted."
}

$comfyDir = Join-Path $baseDir "ComfyUI_windows_portable\ComfyUI"
$pythonExe = Join-Path $baseDir "ComfyUI_windows_portable\python_embeded\python.exe"

Write-Host "=== [2/6] Installing ComfyUI-GGUF (leejet fork) ===" -ForegroundColor Cyan
$customNodesDir = Join-Path $comfyDir "custom_nodes"
$ggufNodeDir = Join-Path $customNodesDir "ComfyUI-GGUF"

if (-not (Test-Path $ggufNodeDir)) {
    git clone https://github.com/leejet/ComfyUI-GGUF.git $ggufNodeDir
} else {
    Write-Host "ComfyUI-GGUF is already cloned. Pulling latest..."
    git -C $ggufNodeDir pull
}

Write-Host "=== [3/6] Installing Python dependencies (gguf, etc.) ===" -ForegroundColor Cyan
& $pythonExe -m pip install --no-warn-script-location gguf sentencepiece protobuf

Write-Host "=== [4/6] Placing Diffusion Model ===" -ForegroundColor Cyan
$diffDir = Join-Path $comfyDir "models\diffusion_models"
if (-not (Test-Path $diffDir)) { New-Item -ItemType Directory -Path $diffDir -Force | Out-Null }

$userModel = Join-Path $baseDir "qwen-image-2.1-UC-Q4_K_M.gguf"
$targetModel = Join-Path $diffDir "qwen-image-2.1-UC-Q4_K_M.gguf"

if (Test-Path $userModel) {
    if (-not (Test-Path $targetModel)) {
        Write-Host "Moving $userModel to $targetModel..."
        Move-Item -Path $userModel -Destination $targetModel -Force
    } else {
        Write-Host "Model already in diffusion_models folder."
    }
}

Write-Host "=== [5/6] Downloading VAE (qwen_image_2.1_vae_bf16.safetensors, ~644 MB) ===" -ForegroundColor Cyan
$vaeDir = Join-Path $comfyDir "models\vae"
if (-not (Test-Path $vaeDir)) { New-Item -ItemType Directory -Path $vaeDir -Force | Out-Null }
$vaeFile = Join-Path $vaeDir "qwen_image_2.1_vae_bf16.safetensors"

if (-not (Test-Path $vaeFile)) {
    $vaeUrl = "https://huggingface.co/abenzerps/Qwen-Image-2.1-Uncensored-GGUF/resolve/main/vae/qwen_image_2.1_vae_bf16.safetensors"
    Write-Host "Downloading VAE from HuggingFace..."
    curl.exe -L -C - --progress-bar -o $vaeFile $vaeUrl
} else {
    Write-Host "VAE already downloaded."
}

Write-Host "=== [6/6] Downloading Text Encoder (qwen3vl_8b_int8_convrot.safetensors, ~8.7 GB) ===" -ForegroundColor Cyan
$clipDir = Join-Path $comfyDir "models\text_encoders"
if (-not (Test-Path $clipDir)) { New-Item -ItemType Directory -Path $clipDir -Force | Out-Null }
$clipFile = Join-Path $clipDir "qwen3vl_8b_int8_convrot.safetensors"

if (-not (Test-Path $clipFile)) {
    $clipUrl = "https://huggingface.co/abenzerps/Qwen-Image-2.1-Uncensored-GGUF/resolve/main/text_encoders/qwen3vl_8b_int8_convrot.safetensors"
    Write-Host "Downloading Text Encoder from HuggingFace (9.35 GB, please wait)..."
    curl.exe -L -C - --progress-bar -o $clipFile $clipUrl
} else {
    Write-Host "Text Encoder already downloaded."
}

Write-Host "`nSetup complete! You can run ComfyUI via run_gpu.bat in ComfyUI_windows_portable" -ForegroundColor Green
