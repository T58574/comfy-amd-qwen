# Comfy AMD Qwen

Windows setup scripts, launcher, and ComfyUI workflows for running **Qwen-Image 2.1 (GGUF Q4_K_M)** on AMD Radeon RDNA3 GPUs (tested on RX 7800 XT 16 GB VRAM) using ComfyUI Portable for AMD.

## Contents

- `setup_qwen.ps1`: PowerShell automation script to unpack ComfyUI Portable for AMD and configure custom nodes and model directories.
- `start_comfyui.bat`: Windows launcher with `--windows-standalone-build --disable-smart-memory --reserve-vram 2.0`.
- `workflows/`:
  - `qwen_2_1_ready_workflow.json`: Base text-to-image generation workflow.
  - `qwen_2_1_multiref.json`: Multi-reference composition and virtual try-on workflow.
  - `qwen_2_1_resolution.json`: Resolution presets workflow.
- `docs/`: Detailed Russian setup and prompting guides ([setup-guide-ru.md](docs/setup-guide-ru.md), [prompting-guide-ru.md](docs/prompting-guide-ru.md)).

## Quick Start (Windows + AMD GPU)

1. Download the latest `ComfyUI_windows_portable_amd.7z` release from [ComfyUI Releases](https://github.com/comfyanonymous/ComfyUI/releases) into the repository root.
2. Ensure [7-Zip](https://www.7-zip.org/) is installed.
3. Run the setup script and launch ComfyUI:

```powershell
git clone https://github.com/T58574/comfy-amd-qwen.git
cd comfy-amd-qwen

powershell -ExecutionPolicy Bypass -File .\setup_qwen.ps1
.\start_comfyui.bat
```

4. Import any JSON file from `workflows/` directly into the ComfyUI web UI.

## License

MIT. See [LICENSE](LICENSE).
