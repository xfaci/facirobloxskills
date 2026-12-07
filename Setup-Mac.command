#!/bin/bash
cd "$(dirname "$0")" || exit 1
export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
for py in python3 python3.12 python; do
  if command -v "$py" >/dev/null && "$py" -c 'import sys; sys.exit(sys.version_info < (3,10))' 2>/dev/null; then
    "$py" setup.py demarrer
    result=$?
    if [ "$result" -ne 0 ]; then read -r -p "Entrée pour fermer. "; fi
    exit "$result"
  fi
done
echo "Le lanceur cherche Python 3.10+ dans le PATH. Ouvre ce dossier dans ton terminal Python habituel."
read -r -p "Entrée pour fermer. "
exit 1
