"""Tester le bilan du poste sans compte réel : faux claude, copie temporaire du kit sans .venv."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
# Sortie réelle de « claude mcp list » (Claude Code 2.1), une fois les serveurs approuvés.
LISTE = """Checking MCP server health…

elevenlabs: https://api.elevenlabs.io/v1/mcp (HTTP) - ! Needs authentication
Roblox_Studio: /Applications/RobloxStudio.app/Contents/MacOS/StudioMCP  - ✔ Connected
plugin:design:figma: https://mcp.figma.com/mcp (HTTP) - ✔ Connected
"""

with tempfile.TemporaryDirectory() as temp:
    kit = Path(temp) / "kit avec espaces"
    shutil.copytree(ROOT, kit, ignore=shutil.ignore_patterns(".git", ".venv", ".modeles", "Mon studio", "__pycache__",
                                                             ".mcp.json"))
    fake = Path(temp) / "bin"
    fake.mkdir()
    (fake / "faux_claude.py").write_text(
        "import sys\nsys.stdout.reconfigure(encoding='utf-8')\n"
        f"print({LISTE!r} if sys.argv[1:3] == ['mcp', 'list'] else '2.1.0 (Claude Code)')\n", encoding="utf-8")
    if os.name == "nt":
        (fake / "claude.cmd").write_text(f'@"{sys.executable}" "%~dp0faux_claude.py" %*\n', encoding="ascii")
    else:
        cli = fake / "claude"
        cli.write_text(f'#!/bin/sh\nexec "{sys.executable}" "$(dirname "$0")/faux_claude.py" "$@"\n', encoding="utf-8")
        cli.chmod(0o755)
    env = dict(os.environ, PATH=str(fake) + os.pathsep + os.environ["PATH"], PYTHONUTF8="1",
               CLAUDE_CONFIG_DIR=str(Path(temp) / "config"), FACI_SANS_RESEAU="1")

    def verifier(*args):
        run = subprocess.run([sys.executable, str(kit / "outils/verifier.py"), *args], cwd=kit, env=env,
                             capture_output=True, timeout=180)
        sortie = run.stdout.decode("utf-8") + run.stderr.decode("utf-8")
        assert run.returncode in (0, 1), sortie
        return sortie

    # 1. Bilan JSON complet, MCP lus depuis le faux « claude mcp list ».
    b = json.loads(verifier("--json"))
    etats = {c["id"]: c for c in b["controles"]}
    attendus = {"python", "claude", "maj", "ffmpeg", "pillow", "whisper", "disque", "studio", "obsidian", "coffre",
                "mcp_roblox", "mcp_elevenlabs"}
    assert attendus == set(etats), set(etats)
    assert all(c["etat"] in ("ok", "manque", "attention", "inconnu") for c in b["controles"])
    assert set(b["etapes"]) == {"ecrire", "voix", "tournage", "montage"}
    assert b["mcp_teste"] is True
    assert etats["claude"]["etat"] == "ok", etats["claude"]
    assert etats["mcp_roblox"]["etat"] == "ok", etats["mcp_roblox"]
    # ElevenLabs sans compte connecté : toute la voix passe par ce MCP, l’étape voix est bloquée.
    assert etats["mcp_elevenlabs"]["etat"] == "manque" and "/mcp" in etats["mcp_elevenlabs"]["geste"]
    assert "voix" in etats["mcp_elevenlabs"]["bloque"] and "MCP ElevenLabs" in b["etapes"]["voix"]["bloque_par"]
    assert etats["pillow"]["etat"] == "manque" and "montage" in etats["pillow"]["bloque"]
    assert b["etapes"]["montage"]["pret"] is False
    # Sans .venv, Whisper manque : la voix ne peut pas être montée, mais le tournage n’en dépend pas.
    assert etats["whisper"]["etat"] == "manque" and etats["whisper"]["bloque"] == ["voix"]
    assert "Whisper (minutage)" in b["etapes"]["voix"]["bloque_par"]
    assert "Whisper (minutage)" not in b["etapes"]["tournage"]["bloque_par"]
    assert "clé" not in json.dumps(b, ensure_ascii=False).lower(), "le bilan ne doit plus parler de clé API"
    # Hors ligne, la mise à jour reste « à confirmer », sans geste ni blocage.
    assert etats["maj"]["etat"] == "inconnu" and not etats["maj"]["geste"] and not etats["maj"]["bloque"], etats["maj"]

    # 2. Bilan lisible, sans MCP en direct.
    texte = verifier("--sans-mcp")
    assert "Prêt pour" in texte and "[--]" in texte

    # 3. Whisper installé : modèle à venir, puis modèle trouvé dans .modeles, sans rien télécharger.
    sys.path.insert(0, str(kit / "outils"))
    import verifier as v
    v.whisper_ok = lambda: True
    attente = v.check_whisper()
    assert attente["etat"] == "attention" and not attente["bloque"] and "1,6 Go" in attente["geste"], attente
    (kit / ".modeles/models--Systran--faster-whisper-large-v3-turbo").mkdir(parents=True)
    assert v.check_whisper()["etat"] == "ok"

    # 3 bis. Mise à jour : release plus récente, identique, ou GitHub muet. Jamais bloquante.
    import banniere
    ici = banniere.VERSION
    majeure, mineure, corr = (int(n) for n in ici.split("."))
    corps = "### Nouveautés\n\n- **Skill allégé** : des fiches par étape.\n- **Décor sans captures** : audit et relecture.\n\n### Mettre à jour depuis la 1.2.0\n\nFais `git pull`.\n\n## Installer\n\n- Télécharge le ZIP."
    assert v.nouveautes(corps) == ["Skill allégé : des fiches par étape.", "Décor sans captures : audit et relecture."], v.nouveautes(corps)
    assert v.nouveautes("Une ligne\n\n**Deux**") == ["Une ligne", "Deux"] and v.nouveautes(None) == []
    v.derniere_version = lambda: (f"v{majeure}.{mineure + 1}.0", "https://exemple/release", ["Décors plus riches", "Lumières"])
    maj = v.check_maj()
    assert maj["etat"] == "attention" and not maj["bloque"] and maj["version_disponible"] == f"v{majeure}.{mineure + 1}.0", maj
    # Copie sans .git : comme un ZIP extrait, on garde « Mon studio » en changeant de dossier.
    assert "Mon studio" in maj["geste"] and "git pull" not in maj["geste"], maj
    assert "Décors plus riches" in maj["nouveautes"] and "disponible" in maj["detail"]
    (kit / ".git").mkdir()
    assert "git pull" in v.check_maj()["geste"]
    (kit / ".git").rmdir()
    v.derniere_version = lambda: (f"v{ici}", "https://exemple/release", [])
    assert v.check_maj()["etat"] == "ok"
    v.derniere_version = lambda: ("v0.9.0", "https://exemple/release", [])
    assert v.check_maj()["etat"] == "ok"
    v.derniere_version = lambda: None
    assert v.check_maj()["etat"] == "inconnu"
    assert v.version_tuple("v1.10.0") > v.version_tuple("1.9.3") and v.version_tuple("nightly") is None

    # 4. Le bilan entre dans Setup.md sans toucher aux notes de la personne, et n’est jamais doublé.
    subprocess.run([sys.executable, str(kit / "outils/projet.py"), "vault"], check=True, env=env, capture_output=True)
    note = kit / "Mon studio/Setup.md"
    assert "bilan automatique : début" in note.read_text(encoding="utf-8")
    verifier("--sans-mcp", "--noter")
    verifier("--sans-mcp", "--noter")
    contenu = note.read_text(encoding="utf-8")
    assert contenu.count("bilan automatique : début") == 1 and "Dernier bilan" in contenu
    assert "Contrôles dans Claude" in contenu
    note.write_text("Mes choix\n", encoding="utf-8")  # note d’une v1, sans bloc
    verifier("--sans-mcp", "--noter")
    verifier("--sans-mcp", "--noter")
    contenu = note.read_text(encoding="utf-8")
    assert contenu.startswith("Mes choix") and contenu.count("bilan automatique : début") == 1
    print("Bilan JSON et texte, lecture de claude mcp list, Whisper bloquant pour la voix, mise à jour du kit et note Setup vérifiés.")
