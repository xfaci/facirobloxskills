"""Premier lancement et reprise du studio Faci : installe, vérifie le poste, ouvre Claude."""
import argparse
import json
import os
import subprocess
import sys
import tempfile
import venv
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "outils"))
import banniere  # noqa: E402
import verifier  # noqa: E402

ENV = ROOT / ".venv"
PY = verifier.VENV_PY


def prepare():
    subprocess.run([sys.executable, str(ROOT / "outils/projet.py"), "vault"], check=True)
    if not (verifier.pillow_ok() and verifier.whisper_ok()):
        print("Préparation des outils de montage et du minutage des voix dans ce dossier…", flush=True)
        if not PY.is_file():
            venv.EnvBuilder(with_pip=True).create(ENV)
        pip = [str(PY), "-m", "pip", "install", "--disable-pip-version-check"]
        subprocess.run(pip + ["-r", str(ROOT / "requirements.txt"), "-r", str(ROOT / "requirements-voix.txt")],
                       check=True)
        # Sans ses dépendances : onnxruntime ne sert qu’au filtre VAD, inutilisé, et manque pour les Python récents.
        subprocess.run(pip + ["--no-deps", "faster-whisper>=1.2,<2"], check=True)


def configure_mcp():
    """Déclare dans .mcp.json les serveurs qui manquent à la config Claude Code de ce poste."""
    path = ROOT / ".mcp.json"
    cfg = json.loads(path.read_text(encoding="utf-8-sig")) if path.exists() else {}
    if not isinstance(cfg, dict) or not isinstance(cfg.get("mcpServers", {}), dict):
        raise ValueError("Format .mcp.json à vérifier avec Claude.")
    servers = cfg.setdefault("mcpServers", {})
    wanted = {"elevenlabs": {"type": "http", "url": verifier.ELEVEN_URL}}
    _, bridge = verifier.studio()
    if bridge and bridge.is_file():
        if os.name == "nt":
            wanted["Roblox_Studio"] = {"type": "stdio", "command": "cmd.exe",
                                       "args": ["/c", "%LOCALAPPDATA%\\Roblox\\mcp.bat"]}
        else:
            wanted["Roblox_Studio"] = {"type": "stdio", "command": str(bridge), "args": []}
    # Un serveur déjà déclaré pour l’utilisateur ou ce dossier n’est pas redoublé.
    deja = verifier.mcp_declares()
    ailleurs = {g for g, items in deja.items() if any(i["portee"] in ("utilisateur", "local") for i in items)}
    missing = {k: v for k, v in wanted.items()
               if k not in servers and v not in servers.values()
               and verifier.genre(k, json.dumps(v)) not in ailleurs}
    if missing:
        servers.update(missing)
        with tempfile.NamedTemporaryFile(mode="w", encoding="utf-8", delete=False, dir=ROOT) as temp:
            json.dump(cfg, temp, indent=2)
            temp.write("\n")
        os.replace(temp.name, path)
    return ", ".join(missing) or "aucune nouvelle"


def resume(b):
    """Bilan court passé à Claude au lancement."""
    points = [f"{c['nom']} : {c['detail']}" for c in b["controles"] if c["etat"] != "ok"]
    pret = ", ".join(f"{verifier.ETAPES[e]} {'oui' if v['pret'] else 'non'}" for e, v in b["etapes"].items())
    return ("Prêt pour : " + pret + ". " + (" ; ".join(points) if points else "Tous les contrôles locaux sont bons.")
            + (" MCP testés par claude mcp list." if b["mcp_teste"] else " MCP non testés en direct."))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("demarrer", "installer", "verifier"))
    args, reste = parser.parse_known_args()
    verifier.utf8()
    os.chdir(ROOT)
    if args.action == "verifier":
        return verifier.main(reste)
    banniere.logo()
    notes = []
    try:
        prepare()
    except (OSError, subprocess.SubprocessError) as error:
        notes.append(f"Préparation locale incomplète ({type(error).__name__}).")
    try:
        print("Connexions ajoutées au projet : " + configure_mcp(), flush=True)
    except (OSError, ValueError):
        notes.append("Configuration MCP du projet (.mcp.json) à vérifier avec Claude.")
    print("Vérification du poste et des connexions MCP…", flush=True)
    b = verifier.bilan(avec_mcp=True)
    verifier.noter(b)
    if banniere.humain():
        verifier.joli(b)
    else:
        print(verifier.texte(b), flush=True)
    for note in notes:
        print(note)
    if args.action == "installer":
        return int(not b["complet"] or bool(notes))
    cli, origine = verifier.trouver_claude()
    if origine != "terminal":
        coul = banniere.couleurs()
        fleche = "▶" if banniere.unicode() else ">"
        print()
        banniere.section("OUVRIR CLAUDE")
        print("  " + banniere.teinte(fleche, "manque", coul) + " Ouvre l’app Claude, onglet Code, et choisis ce dossier :")
        print("    " + banniere.teinte(str(ROOT), "2", coul))
        print("  " + banniere.teinte(fleche, "manque", coul) + " Puis tape : " + banniere.teinte("/facirobloxskills verifier", "accent", coul))
        print()
        return 1
    prompt = ("Utilise le skill facirobloxskills. Le lanceur vient de faire le bilan du poste, ne le relance pas. "
              + resume(b) + " " + " ".join(notes)
              + " Confirme dans cette session les connexions MCP marquées à confirmer, puis guide-moi un geste "
                "à la fois pour ce qui bloque. Si tout est prêt, propose de reprendre ou de créer un épisode "
                "In this town.")
    return subprocess.call([cli, prompt], cwd=ROOT)


if __name__ == "__main__":
    sys.exit(main())
