@echo off
setlocal
title FACI ROBLOX SKILL
pushd "%~dp0" || exit /b 1
set "PATH=%USERPROFILE%\.local\bin;%PATH%"
py -3 -c "import sys; sys.exit(sys.version_info < (3, 10))" >nul 2>nul
if not errorlevel 1 (
  py -3 setup.py demarrer
  goto :done
)
python -c "import sys; sys.exit(sys.version_info < (3, 10))" >nul 2>nul
if not errorlevel 1 (
  python setup.py demarrer
  goto :done
)
echo Python 3.10+ est introuvable. Ouvre ce dossier dans ton terminal Python habituel.
pause
exit /b 1
:done
set "result=%errorlevel%"
if not "%result%"=="0" pause
popd
exit /b %result%
