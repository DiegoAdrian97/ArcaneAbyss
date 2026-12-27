@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "PYTHON=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
if not exist "%PYTHON%" set "PYTHON=python"
"%PYTHON%" -c "import sys; sys.exit(sys.version_info[:2] != (3,12) or sys.maxsize < 2**32)" >nul 2>&1
if errorlevel 1 (
    echo Hace falta Python 3.12 de 64 bits.
    goto error
)
set "MODE="
if /i "%~1"=="--jugar" set "MODE=--jugar"
"%PYTHON%" -u -B "tools\instalador\windows_build.py" %MODE%
if errorlevel 1 goto error
if /i "%~1"=="--jugar" exit /b 0
echo.
echo Ejecuta el instalador para actualizar el juego instalado.
pause
exit /b 0

:error
echo No se reemplazo el instalador anterior.
pause
exit /b 1
