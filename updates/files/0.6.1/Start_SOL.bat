@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0SOL_Windows.ps1" -Mode Play
if errorlevel 1 pause
