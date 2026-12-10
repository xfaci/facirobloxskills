"""Contrôles du dépôt, sans réseau : liens de la documentation, version, journal des versions, décors."""
from pathlib import Path
import re
import sys
from urllib.parse import unquote

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "outils"))
sys.path.insert(0, str(ROOT / ".github/scripts"))
import banniere  # noqa: E402
import notes_version  # noqa: E402

IGNORE = {".git", ".venv", ".modeles", "Mon studio", "__pycache__", "modeles"}  # modeles : liens relatifs au coffre
LIEN = re.compile(r"\[[^\]]*\]\(([^)\s]+)\)")
CODE = re.compile(r"```.*?```|`[^`\n]*`", re.S)  # les exemples dans du code ne sont pas des liens

# 1. Chaque lien relatif d’un fichier Markdown mène à un fichier ou un dossier du kit.
cassés = []
for md in ROOT.rglob("*.md"):
    if IGNORE & set(md.relative_to(ROOT).parts):
        continue
    for cible in LIEN.findall(CODE.sub("", md.read_text(encoding="utf-8"))):
        if re.match(r"[a-z]+:", cible) or cible.startswith("#"):
            continue
        chemin = unquote(cible.split("#", 1)[0])
        if not (md.parent / chemin).exists():
            cassés.append(f"{md.relative_to(ROOT)} → {cible}")
assert not cassés, "Liens cassés :\n" + "\n".join(cassés)

# 2. La version du kit est la même partout.
v = banniere.VERSION
assert f"FACI ROBLOX SKILL · v{v}" in (ROOT / "README.md").read_text(encoding="utf-8"), "Bannière du README à mettre à jour"
changelog = (ROOT / "CHANGELOG.md").read_text(encoding="utf-8")
assert notes_version.section(v, changelog), f"CHANGELOG.md n’a pas de section pour {v}"

# 3. Les notes de release : refus d’un mauvais tag ou d’une section « à publier », notes complètes sinon.
def refuse(tag, texte):
    try:
        notes_version.notes(tag, texte)
    except SystemExit:
        return True
    return False

assert refuse("v0.0.1", changelog)
date = notes_version.section(v, changelog)[0]
publiable = changelog.replace(f"## {v} — {date} —", f"## {v} — 1 janvier 2027 —", 1)
assert refuse(f"v{v}", publiable.replace(f"## {v} — 1 janvier 2027 —", f"## {v} — à publier —", 1))
titre, texte = notes_version.notes(f"v{v}", publiable)
assert titre.startswith(f"facirobloxskills {v} — ") and texte.startswith("### Nouveautés"), texte[:80]
assert f"facirobloxskills-v{v}.zip" in texte and "## Installer" in texte

# 4. Chaque décor de départ est décrit dans decors/README.md, et le README de decors ne cite que des fichiers présents.
decors = sorted(p.name for p in (ROOT / "decors").glob("*.luau"))
assert decors, "Aucun décor de départ"
liste = (ROOT / "decors/README.md").read_text(encoding="utf-8")
for nom in decors:
    assert nom in liste, f"{nom} absent de decors/README.md"
    source = (ROOT / "decors" / nom).read_text(encoding="utf-8")
    assert "Decors" in source and "set =" in source and "VUES" in source, f"{nom} : en-tête incomplet (Decors, set, VUES)"

print(f"Liens, version {v}, notes de release et {len(decors)} décors de départ vérifiés.")
