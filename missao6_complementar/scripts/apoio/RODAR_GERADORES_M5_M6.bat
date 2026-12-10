@echo off
setlocal
rem Auto-elevacao (UAC): necessario para gravar no Event Viewer
net session >nul 2>&1
if %errorlevel% neq 0 (
  powershell -NoProfile -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)
cd /d "%~dp0"
if not exist out mkdir out
echo === Missao 5 === 
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0M5.ps1" > out\m5_saida.txt 2>&1
echo === Missao 6 ===
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0M6.ps1" > out\m6_saida.txt 2>&1
echo === Info do ambiente ===
powershell -NoProfile -Command "Get-ComputerInfo | Select WindowsProductName,WindowsVersion,OsBuildNumber,CsName | Format-List; $PSVersionTable.PSVersion; whoami; Get-Date -Format o; where.exe gcc; where.exe wireshark; where.exe pktmon; where.exe exiftool; where.exe strings" > out\ambiente.txt 2>&1
echo === Eventos gravados ===
powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{LogName='Application'} -MaxEvents 300 | Where-Object { $_.Message -like '*[LAB]*' -or $_.ProviderName -eq 'CorpSync_Service' } | Select TimeCreated,Id,ProviderName,LevelDisplayName,Message | Format-List" > out\eventos.txt 2>&1
echo === Copia ===
robocopy C:\LabForensic "%~dp0LabForensic_copia" /E /NFL /NDL /NJH /NJS >nul
echo FIM > out\FIM.txt
echo Concluido. Pode fechar.
timeout /t 5 >nul
endlocal
