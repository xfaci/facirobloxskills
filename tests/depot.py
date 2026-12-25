"""Contrôles du dépôt, sans réseau : liens de la documentation, guides des effets et de la caméra, version, journal des versions."""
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

# 4. Le guide des effets décrit exactement les effets du moteur.
sources = [ROOT / "moteur/VFX.lua", *sorted((ROOT / "moteur").glob("Pack*VFX.lua"))]  # le module de base et les packs chargés par le Director
trouves = [k for f in sources for k in re.findall(r"^\s*FX\.(\w+) = function", f.read_text(encoding="utf-8"), re.M)]
moteur = set(trouves)
assert len(trouves) == len(moteur), f"Effet défini deux fois : {sorted(k for k in moteur if trouves.count(k) > 1)}"
guide = set(re.findall(r"^## ([a-z]+)$", (ROOT / "guides/Effets.md").read_text(encoding="utf-8"), re.M))
assert moteur and moteur == guide, f"Effets sans guide : {moteur - guide} · dans le guide seulement : {guide - moteur}"
annonce = re.search(r"\*\*(\d+) effets\*\*", (ROOT / "guides/Effets.md").read_text(encoding="utf-8"))
assert annonce and int(annonce.group(1)) == len(moteur), f"Le guide annonce {annonce and annonce.group(1)} effets, le moteur en a {len(moteur)}"
for fichier in ("README.md", ".claude/skills/facirobloxskills/fiches/finition.md"):
    assert f"{len(moteur)} effets" in (ROOT / fichier).read_text(encoding="utf-8"), f"{fichier} : le nombre d’effets n’est pas {len(moteur)}"

# 4 bis. Les bouches : chaque expression qui parle existe dans Faces, et ses dessins sont dans Mouths.
faces = set(re.findall(r"^\s*(\w+) = \"rbxassetid", (ROOT / "moteur/Faces.lua").read_text(encoding="utf-8"), re.M))
bouches = (ROOT / "moteur/Mouths.lua").read_text(encoding="utf-8")
parlent = dict(re.findall(r'^\t\t(\w+) = \{mood = "(\w+)"', bouches, re.M))
dessins = set(re.findall(r'^\t\t(\w+) = \{\d+, \d+, "', bouches, re.M))
assert faces and parlent and set(parlent) <= faces, f"Bouches sans expression dans Faces : {set(parlent) - faces}"
for humeur in set(parlent.values()):
    manque = {f"{humeur}_{forme}" for forme in ("closed", "small", "mid", "wide", "round", "teeth")} - dessins
    assert not manque, f"Dessins de bouche manquants : {manque}"
muettes = sorted(faces - set(parlent))
studio = (ROOT / "guides/Studio.md").read_text(encoding="utf-8")
assert all(f"`{n}`" in studio for n in muettes) and f"{len(parlent)} des {len(faces)} expressions parlent" in studio, f"guides/Studio.md : expressions muettes à jour ? {muettes}"

# 5. Le guide de la caméra décrit exactement les réglages du moteur.
champs = re.search(r"D\.CAM_FIELDS = \{(.*?)\}", (ROOT / "moteur/Director.lua").read_text(encoding="utf-8"), re.S).group(1)
champs = set(re.findall(r"(\w+) = 1", champs))
lignes = re.search(r"## Les réglages\n(.*?)\n## ", (ROOT / "guides/Camera.md").read_text(encoding="utf-8"), re.S).group(1)
decrits = {n for ligne in re.findall(r"^\| (`[^|]*) \|", lignes, re.M) for n in re.findall(r"`(\w+)`", ligne)}
assert champs and champs == decrits, f"Réglages de caméra sans guide : {champs - decrits} · dans le guide seulement : {decrits - champs}"

print(f"Liens de la documentation, {len(champs)} réglages de caméra, guide des {len(moteur)} effets, {len(parlent)} expressions qui parlent, version {v} et notes de release vérifiés.")
