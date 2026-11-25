@echo off
setlocal
cd /d "%~dp0"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Iniciar-UTES.ps1" %*
set "codigo=%errorlevel%"
echo.
if not "%codigo%"=="0" echo Termino con errores (codigo %codigo%).
pause
endlocal
