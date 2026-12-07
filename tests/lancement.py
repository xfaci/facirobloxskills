"""Tester le vrai lanceur du système sans connecter de compte personnel."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
with tempfile.TemporaryDirectory() as temp:
    root = Path(temp) / "kit avec espaces"
    shutil.copytree(ROOT, root, ignore=shutil.ignore_patterns(".git", ".venv", "Mon studio", "__pycache__", ".mcp.json"))
    fake = Path(temp) / "bin"
    fake.mkdir()
    if os.name == "nt":
        command = ["cmd.exe", "/d", "/c", "Setup-Windows.cmd"]
        (fake / "claude.cmd").write_text('@echo off\necho %* > appel.txt\n', encoding="ascii")
    else:
        command = ["bash", "Setup-Mac.command"]
        cli = fake / "claude"
        cli.write_text('#!/bin/sh\nprintf "%s" "$1" > appel.txt\n', encoding="ascii")
        cli.chmod(0o755)
    env = dict(os.environ, PATH=str(fake) + os.pathsep + os.environ["PATH"], PYTHONUTF8="1")
    def launch():
        run = subprocess.run(command, cwd=root, env=env, input=b"\n", capture_output=True, timeout=900)
        assert run.returncode == 0, (run.stdout, run.stderr)
        assert b"FACI ROBLOX SKILL" in run.stdout
        assert b"facirobloxskills" in (root / "appel.txt").read_bytes()
        assert (root / "Mon studio/Accueil.md").is_file()
        return run.stdout
    launch()
    config = root / ".mcp.json"
    cfg = json.loads(config.read_text(encoding="utf-8"))
    assert cfg["mcpServers"]["elevenlabs"]["type"] == "http"
    cfg["mcpServers"]["perso"] = {"command": "custom"}
    config.write_text(json.dumps(cfg), encoding="utf-8")
    note = root / "Mon studio/Setup.md"
    note.write_text("Mes choix\n", encoding="utf-8")
    second = launch()
    assert b"pip install" not in second
    assert "Prêt pour".encode() in second
    assert json.loads(config.read_text(encoding="utf-8")) == cfg
    texte = note.read_text(encoding="utf-8")
    assert texte.startswith("Mes choix") and texte.count("bilan automatique : début") == 1
    local_py = root / (".venv/Scripts/python.exe" if os.name == "nt" else ".venv/bin/python")
    subprocess.run([str(local_py), "-c", "from PIL import ImageFont"], check=True)
    print("Bannière, bilan du poste, ouverture de Claude, dépendances, coffre et reprise vérifiés.")
