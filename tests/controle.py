"""Contrôle hors ligne sur des mires temporaires. Aucun compte de production requis."""
import base64
import io
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "outils"))
import projet
import rendu
import voix


def ff(*args):
    return subprocess.check_output(["ffmpeg", "-nostdin", "-v", "error", "-y", *map(str, args)])


def technical_voice(ep):
    """Prises A et B comme si elles venaient du MCP ElevenLabs. Whisper est remplacé par des mots déjà minutés."""
    script = {"lines": [{"text": "Check", "pause": 0.2, "jeu": "deadpan"},
                        {"text": "Frame", "pause": 0.25, "prise": "B", "jeu": "[whispers]"}]}
    voix.dump(ep / "script.json", script)
    voix.devis(ep)
    voix_dir = ep / "Bruts/Voix"
    assert (voix_dir / "prise-A.txt").read_text(encoding="utf-8").strip() == "[deadpan] Check"
    assert (voix_dir / "prise-B.txt").read_text(encoding="utf-8").strip() == "[whispers] Frame"
    ton = ep / "ton.mp3"
    ff("-f", "lavfi", "-i", "sine=frequency=220:duration=2.2", ton)
    for lettre, mot in (("a", "Check."), ("B", "frame")):
        voix.importer(ep, lettre, str(ton), flux="essai", generation=lettre)
        voix.dump(voix_dir / f"prise-{lettre.upper()}.mots.json", [{"w": mot, "s": 0.4, "e": 1.1}])
    voix.importer(ep, "A", str(ton))  # une nouvelle prise garde l’ancienne
    assert (voix_dir / "prise-A-ancienne-1.mp3").is_file() and (voix_dir / "prise-A-ancienne-1.mots.json").is_file()
    voix.dump(voix_dir / "prise-A.mots.json", [{"w": "Check.", "s": 0.4, "e": 1.1}])
    voix.mount(ep)
    timeline = voix.read(ep / "Audio/timing.json")
    assert [line["words"][0]["text"] for line in timeline["lines"]] == ["Check", "Frame"]
    assert timeline["lines"][0]["end"] < timeline["lines"][1]["start"]
    script["lines"][1]["text"] = "Frames"  # texte changé après l’enregistrement
    voix.dump(ep / "script.json", script)
    try:
        voix.mount(ep)
    except ValueError:
        pass
    else:
        raise AssertionError("Un texte modifié après la prise doit être refusé.")
    script["lines"][1]["text"] = "Frame"
    voix.dump(ep / "script.json", script)
    temps, part = voix.caler(["a", "b", "c"], [{"w": "A", "s": 0, "e": 1}, {"w": "c!", "s": 3, "e": 4}])
    assert temps[1] == (1.0, 3.0) and abs(part - 2 / 3) < 1e-9
    return timeline["duration"]


def check(directory):
    projet.VAULT = directory / "Mon studio"
    projet.episode("controle", 1)
    ep = projet.VAULT / "Series/controle/ep01"
    fiche = ep / "Episode.md"
    fiche.write_text("Notes personnelles", encoding="utf-8")
    projet.episode("controle", 1)
    assert fiche.read_text(encoding="utf-8") == "Notes personnelles"
    assert (projet.VAULT / "Accueil.md").read_text(encoding="utf-8").count("controle · ep01") == 1
    tree = ET.parse(ep.parent / "Studio/Serie.rbxlx")
    for mod in tree.findall(".//Item[@class='ModuleScript']/Properties"):
        name = mod.findtext("string[@name='Name']")
        assert mod.findtext("ProtectedString") == (ROOT / "moteur" / (name + ".lua")).read_text(encoding="utf-8")

    duration = technical_voice(ep)
    take = ep / "Bruts/Prises/mire.mp4"
    ff("-f", "lavfi", "-i", "color=black:s=320x180:r=30:d=10", "-vf",
       "drawbox=c=white:t=fill:enable='between(t,0.5,0.75)',drawbox=c=blue:t=fill:enable='gte(t,1.5)'",
       "-c:v", "libx264", take)
    segs = [{"shot": 1, "film0": 0, "rec": 0, "hold": 0.2, "dur": duration / 2},
            {"shot": 2, "film0": duration / 2, "rec": 0.2 + duration, "hold": 0.2, "dur": duration / 2}]
    voix.dump(ep / "prises.json", [{"file": take.relative_to(ep).as_posix(),
                                    "plan": {"speed": 0.5, "rotate": True, "segs": segs}}])
    voix.dump(ep / "habillage.json", {"cards": [{"name": "TEST", "tag": "TECHNIQUE", "color": "#A04948", "line": 1, "word": 1}],
                                      "keywords": ["check"], "audio": [{"file": "Audio/voice.wav", "type": "music", "gain_db": -22, "at": 0}],
                                      "end_card": "FIN"})
    rendu.render(ep, 1)
    film = ep / "Rendus/v01/film.mp4"
    frame = ff("-ss", "0.4", "-i", film, "-frames:v", "1", "-f", "image2pipe", "-c:v", "png", "-")
    image = Image.open(io.BytesIO(frame)).convert("RGB")
    assert image.size == (1080, 1920)
    for box in ((40, 140, 800, 400), (200, 1100, 900, 1380)):
        assert len(image.crop(box).getcolors(2000000)) > 50
    try:
        rendu.render(ep, 1)
    except FileExistsError:
        pass
    else:
        raise AssertionError("Une version existante doit être protégée.")


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as temp:
        check(Path(temp))
    print("Vault, sources Studio, traitement voix, titres, sous-titres, encodage et versions vérifiés.")
