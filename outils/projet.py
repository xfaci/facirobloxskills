"""Create a personal vault and the production files for a new episode."""
import argparse
import json
import re
import shutil
import sys
from pathlib import Path

import banniere

ROOT = Path(__file__).resolve().parents[1]
VAULT = ROOT / "Mon studio"
MODELS = ROOT / "modeles"
ENC = "utf-8"


def new_file(path, content):
    try:
        with path.open("x", encoding=ENC) as file:
            file.write(content)
    except FileExistsError:
        pass


def note(name, path, **fields):
    content = (MODELS / (name + ".md")).read_text(encoding=ENC)
    new_file(path / (name + ".md"), content.format(**fields))


def init():
    VAULT.mkdir(exist_ok=True)
    (VAULT / "Series").mkdir(exist_ok=True)
    for name in ("Accueil", "Journal", "Setup"):
        note(name, VAULT)
    print(VAULT)


def slug(value):
    if not re.fullmatch(r"[a-z0-9][a-z0-9-]{0,47}", value) or value.upper() in {
        "CON", "PRN", "AUX", "NUL", *("COM" + str(i) for i in range(1, 10)), *("LPT" + str(i) for i in range(1, 10))
    }:
        raise argparse.ArgumentTypeError("Utiliser lettres minuscules, chiffres et tirets pour la série.")
    return value


def link_once(path, marker, line):
    if marker not in path.read_text(encoding=ENC):
        with path.open("a", encoding=ENC) as file:
            file.write("\n" + line + "\n")


def episode(series, number):
    if not 1 <= number <= 999:
        sys.exit("Numéro d’épisode attendu entre 1 et 999.")
    init()
    series_dir = VAULT / "Series" / series
    base = series_dir / "Studio"
    base.mkdir(parents=True, exist_ok=True)
    (base / "decors").mkdir(exist_ok=True)       # un script Luau par décor, pour le reconstruire
    (series_dir / "Musiques").mkdir(exist_ok=True)  # la bande originale téléchargée par le créateur
    if not (base / "Serie.rbxlx").exists():
        shutil.copyfile(ROOT / "Studio-vierge.rbxlx", base / "Serie.rbxlx")
    note("Serie", series_dir, serie=series)
    code = f"ep{number:02d}"
    ep = series_dir / code
    for folder in ("Studio", "Bruts/Voix", "Bruts/Prises", "Audio", "Rendus"):
        (ep / folder).mkdir(parents=True, exist_ok=True)
    for name in ("Episode", "Decoupage"):
        note(name, ep, serie=series, episode=code)
    new_file(ep / "Studio/Shots.lua", (ROOT / "moteur/Shots.lua").read_text(encoding=ENC))
    for filename, obj in (("script", {"lines": []}), ("habillage", {"keywords": [], "cards": [], "audio": [], "end_card": ""}), ("prises", [])):
        new_file(ep / (filename + ".json"), json.dumps(obj, indent=2) + "\n")
    ref = f"[[Series/{series}/{code}/Episode|{series} · {code}]]"
    link_once(series_dir / "Serie.md", ref, "- " + ref)
    link_once(VAULT / "Accueil.md", ref, f"| {ref} | Idée | Fiche | À faire | Écrire l’accroche |")
    print(ep)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    cmds = parser.add_subparsers(dest="action", required=True)
    cmds.add_parser("vault")
    new = cmds.add_parser("episode")
    new.add_argument("serie", type=slug)
    new.add_argument("numero", type=int)
    args = parser.parse_args()
    banniere.utf8()
    if args.action == "vault":
        init()
    else:
        banniere.entete("UNIVERS", f"{args.serie} · ep{args.numero:02d}")
        episode(args.serie, args.numero)
