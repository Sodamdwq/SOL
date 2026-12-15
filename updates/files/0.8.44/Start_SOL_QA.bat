@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0SOL_Animation_QA.ps1"
if errorlevel 1 pause
