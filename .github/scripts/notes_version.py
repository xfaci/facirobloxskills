"""Notes de release d’une version, tirées de CHANGELOG.md, et contrôle avant publication.

  python .github/scripts/notes_version.py v1.3.0           notes complètes (section + installation)
  python .github/scripts/notes_version.py v1.3.0 --titre   titre de la release

Refuse (code 1) si le tag ne correspond pas à la version du kit, si la section manque
ou si elle est encore marquée « à publier ».
"""
import argparse
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "outils"))
import banniere  # noqa: E402

PIED = """## Installer

Télécharge **{zip}** ci-dessous et extrais le dossier en entier.

1. Double-clique sur **Setup-Mac.command** ou **Setup-Windows.cmd**. Il te faut seulement Claude Code et Python 3.10+.
2. Le lanceur vérifie ton ordinateur, tes connexions MCP et la version du kit. Claude te guide ensuite un geste à la fois pour ce qui manque.
3. Donne-lui un univers : `/facirobloxskills Je veux un In this town dans Hollow Knight. Propose-moi trois pitchs.`

Le [guide de démarrage](https://github.com/xfaci/facirobloxskills#démarrer-en-3-étapes) détaille les prérequis.
"""


def section(version, texte):
    """(date, titre, corps) de la section « ## version — date — titre »."""
    lignes = texte.splitlines()
    for i, ligne in enumerate(lignes):
        m = re.fullmatch(r"## (\S+) — ([^—]+) — (.+)", ligne.strip())
        if m and m.group(1) == version:
            fin = next((j for j in range(i + 1, len(lignes)) if lignes[j].startswith("## ")), len(lignes))
            return m.group(2).strip(), m.group(3).strip(), "\n".join(lignes[i + 1:fin]).strip()
    return None


def notes(tag, changelog=None):
    version = tag[1:] if tag.startswith("v") else tag
    if version != banniere.VERSION:
        raise SystemExit(f"Le tag {tag} ne correspond pas à la version du kit ({banniere.VERSION}, outils/banniere.py).")
    trouve = section(version, (changelog or (ROOT / "CHANGELOG.md").read_text(encoding="utf-8")))
    if not trouve:
        raise SystemExit(f"CHANGELOG.md n’a pas de section « ## {version} — date — titre ».")
    date, titre, corps = trouve
    if date == "à publier":
        raise SystemExit(f"La section {version} de CHANGELOG.md est encore « à publier » : mets la date avant le tag.")
    if not corps.startswith("### Nouveautés"):
        raise SystemExit(f"La section {version} doit commencer par « ### Nouveautés » : le contrôle des amis lit ces lignes.")
    return f"facirobloxskills {version} — {titre}", corps + "\n\n" + PIED.format(zip=f"facirobloxskills-v{version}.zip")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    p.add_argument("tag")
    p.add_argument("--titre", action="store_true")
    a = p.parse_args()
    sys.stdout.reconfigure(encoding="utf-8")
    titre, texte = notes(a.tag)
    print(titre if a.titre else texte)
