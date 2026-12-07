@echo off
setlocal
pushd "%~dp0" || exit /b 1
set "PATH=%USERPROFILE%\.local\bin;%PATH%"
where claude >nul 2>nul
if errorlevel 1 (
  echo Installe Claude Code depuis https://code.claude.com/docs/en/quickstart
  echo Avec PowerShell : winget install Anthropic.ClaudeCode
  echo Relance ensuite ce fichier.
  pause
  exit /b 1
)
call claude "Utilise le skill facirobloxskills pour me guider dans le setup. Reprends a la premiere etape manquante."
popd
