@echo off
where gcc >nul 2>&1
if errorlevel 1 (
  echo GCC nao encontrado. O arquivo CorpSync_Service.c pode ser analisado como fonte.
  exit /b 1
)
gcc -O0 -o "C:\LabForensic\Caso_TechCorp\Evidence\CorpSync_Service.exe" "C:\LabForensic\Caso_TechCorp\Tools\CorpSync_Service.c"
echo Executavel de laboratorio criado.
