#!/bin/bash
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
if ! command -v claude >/dev/null; then
  echo "Installe Claude Code depuis https://code.claude.com/docs/en/quickstart puis relance ce fichier."
  echo "Avec Homebrew : brew install --cask claude-code"
  read -r -p "Entrée pour fermer. "
  exit 1
fi
exec claude "Utilise le skill facirobloxskills pour me guider dans le setup. Reprends à la première étape manquante."
