"""Install the kit's local Python environment and create the personal Obsidian vault."""
import argparse
import os
import shutil
import subprocess
import sys
import venv
from pathlib import Path

ROOT = Path(__file__).resolve().parent
ENV = ROOT / ".venv"
PY = ENV / ("Scripts/python.exe" if os.name == "nt" else "bin/python")


def doctor():
    checks = [
        ("Claude Code", shutil.which("claude")),
        ("FFmpeg", shutil.which("ffmpeg")),
        ("FFprobe", shutil.which("ffprobe")),
        ("Vault Obsidian", (ROOT / "Mon studio/Accueil.md").is_file()),
    ]
    if PY.is_file():
        art = subprocess.run([str(PY), "-c", "from PIL import ImageFont; import sys; ImageFont.truetype(sys.argv[1],104)",
                              str(ROOT/"assets/Montserrat-ExtraBold.ttf")], capture_output=True)
        checks.append(("Pillow et Montserrat ExtraBold", art.returncode == 0))
    else:
        checks.append(("Environnement Python local", False))
    for label, ok in checks:
        print(f"{'OK' if ok else 'À installer ou configurer'} · {label}")
    print("Dans Claude, ouvrir /mcp et tester chaque connexion. Dans Obsidian, ouvrir Mon studio.")
    return all(ok for _, ok in checks)


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("action", choices=("installer", "verifier"))
    args = p.parse_args()
    if args.action == "installer":
        if sys.version_info < (3,10):
            p.exit(1,"Installer Python 3.12 puis relancer.\n")
        if not PY.exists():
            venv.EnvBuilder(with_pip=True).create(ENV)
        subprocess.run([str(PY), "-m", "pip", "install", "-r", str(ROOT/"requirements.txt")], check=True)
        subprocess.run([str(PY), str(ROOT/"outils/projet.py"), "vault"], check=True)
    sys.exit(0 if doctor() else 1)
