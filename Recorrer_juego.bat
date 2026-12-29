@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "PYTHON=%LOCALAPPDATA%\Programs\Python\Python312\python.exe"
if not exist "%PYTHON%" set "PYTHON=python"
"%PYTHON%" -u -B "tools\recorrido\recorrer.py" %*
set "RESULT=%ERRORLEVEL%"
pause
exit /b %RESULT%
