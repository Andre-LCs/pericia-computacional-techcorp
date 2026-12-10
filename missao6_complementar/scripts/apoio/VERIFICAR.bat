@echo off
net session >nul 2>&1
if %errorlevel% neq 0 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0VERIFICAR.ps1" > "%~dp0verificar_console.txt" 2>&1
robocopy C:\LabForensic "%~dp0LabForensic_final" /E /NFL /NDL /NJH /NJS >nul
