@echo off
cd /d "%~dp0ComfyUI_windows_portable"
.\python_embeded\python.exe -s ComfyUI\main.py --windows-standalone-build --disable-smart-memory --reserve-vram 2.0
pause
