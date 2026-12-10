@echo off
setlocal
title TechCorp - Missao 6 - Gerador de Evidencias Complementares - FLARE-VM

echo ============================================================
echo   PROJETO INTEGRADOR - PERICIA COMPUTACIONAL
echo   MISSAO 6 - GERADOR DE EVIDENCIAS FICTICIAS - CASO TECHCORP
echo ============================================================
echo.
echo Este script deve ser executado SOMENTE na FLARE-VM/laboratorio.
echo Recomenda-se criar um snapshot da VM antes de continuar.
echo Nao utilize dados pessoais ou dispositivos reais.
echo.
echo Nenhuma conexao de rede real sera realizada por este laboratorio.
echo.

where powershell >nul 2>&1
if errorlevel 1 (
    echo [ERRO] PowerShell nao foi encontrado neste sistema.
    echo Instale o Windows PowerShell ou execute este laboratorio em uma
    echo estacao com PowerShell disponivel ^(ja incluso na FLARE-VM^).
    pause
    exit /b 1
)

if not exist "%~dp0TECHCORP_GERAR_EVIDENCIAS.ps1" (
    echo [ERRO] Arquivo TECHCORP_GERAR_EVIDENCIAS.ps1 nao encontrado na mesma pasta deste .bat.
    pause
    exit /b 1
)

powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0TECHCORP_GERAR_EVIDENCIAS.ps1"

if errorlevel 1 (
    echo.
    echo [ERRO] O PowerShell retornou erro durante a geracao das evidencias.
    echo Verifique as mensagens acima.
    pause
    exit /b 1
)

echo.
echo [OK] Evidencias da Missao 6 criadas com sucesso.
echo.
echo Diretorio principal:
echo   C:\LabForensic\Caso_TechCorp
echo.
echo Novos artefatos (Missao 6):
echo   C:\LabForensic\Caso_TechCorp\Nova_Evidencia
echo.
echo Hashes e inventario:
echo   C:\LabForensic\Caso_TechCorp\Hashes
echo   C:\LabForensic\Caso_TechCorp\Inventario_Evidencias_Missao6.csv
echo.
echo Cadeia de custodia inicial:
echo   C:\LabForensic\Caso_TechCorp\Cadeia_Custodia
echo.
echo IMPORTANTE - pasta exclusiva do PROFESSOR (gabarito/codigo-fonte):
echo   C:\LabForensic\_Professor_Missao6
echo   Mova ou oculte esta pasta ANTES de liberar a VM aos alunos.
echo.
timeout /t 5 /nobreak >nul

del /f /q "%~dp0TECHCORP_GERAR_EVIDENCIAS.ps1" >nul 2>&1
del /f /q "%~f0" >nul 2>&1

endlocal
