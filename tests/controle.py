"""Contrôle hors ligne sur des mires temporaires. Aucun compte de production requis."""
import base64
import io
import re
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "outils"))
import habillage
import place
import planche
import projet
import rendu
import son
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
    lips = re.findall(r'^\t\{([\d.]+), ([\d.]+), "([^"]*)", \{(.*)\}\},', (ep / "Studio/Lips.lua").read_text(encoding="utf-8"), re.M)
    assert len(lips) == 2, "une ligne de bouches par ligne prononcée"
    for debut, fin, _, formes in lips:  # des formes connues, dans l’ordre, à l’intérieur de la ligne
        temps = [float(t) for t in re.findall(r'([\d.]+), "', formes)]
        assert set(re.findall(r'"(\w+)"', formes)) <= {"closed", "small", "mid", "wide", "round", "teeth"}
        assert temps and temps == sorted(temps) and float(debut) <= temps[0] + 0.05 and temps[-1] <= float(fin)
    script["lines"][0]["bouche"] = False  # une pensée : personne ne bouge les lèvres
    voix.dump(ep / "script.json", script)
    voix.mount(ep)
    assert (ep / "Studio/Lips.lua").read_text(encoding="utf-8").count('\t{') == 1
    del script["lines"][0]["bouche"]
    voix.dump(ep / "script.json", script)
    voix.mount(ep)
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

    # Mise à jour du moteur d’une place déjà décorée : moteur remplacé, module manquant ajouté, réglages et décors gardés, copie de l’ancienne.
    serie = ep.parent / "Studio/Serie.rbxlx"
    assert place.update_place(serie) == ([], [], None), "une place neuve est déjà à jour"
    root = tree.getroot()
    cinema = next(f for f in root.iter("Item") if f.get("class") == "Folder" and f.findtext("Properties/string[@name='Name']") == "Cinematic")
    for mod in list(cinema.findall("Item[@class='ModuleScript']")):
        name = mod.findtext("Properties/string[@name='Name']")
        if name == "Director":
            mod.find("Properties/ProtectedString").text = "return {} -- ancien moteur"
        elif name == "Config":
            mod.find("Properties/ProtectedString").text = "return {sets = {mine = {clock = 3}}}"
        elif name == "Talk":
            cinema.remove(mod)
    decor = ET.SubElement(root.find("Item[@class='Workspace']"), "Item", {"class": "Part"})
    ET.SubElement(ET.SubElement(decor, "Properties"), "string", name="Name").text = "MonDecor"
    tree.write(serie, encoding="utf-8", xml_declaration=True)
    remplaces, ajoutes, sauvegarde = place.update_place(serie)
    assert remplaces == ["Director"] and ajoutes == ["Talk"] and sauvegarde.is_file() and "ancien moteur" in sauvegarde.read_text(encoding="utf-8")
    apres = {m.findtext("string[@name='Name']"): m.findtext("ProtectedString") for m in ET.parse(serie).findall(".//Item[@class='ModuleScript']/Properties")}
    assert apres["Config"] == "return {sets = {mine = {clock = 3}}}", "les réglages de la série ne bougent pas"
    assert all(apres[f.stem] == f.read_text(encoding="utf-8") for f in (ROOT / "moteur").glob("*.lua") if f.stem not in place.A_TOI)
    assert "MonDecor" in serie.read_text(encoding="utf-8") and place.update_place(serie) == ([], [], None)
    (Path(str(serie) + ".lock")).write_text("", encoding="utf-8")
    try:
        place.update_place(serie)
        raise AssertionError("une place ouverte dans Studio ne se met pas à jour")
    except ValueError:
        pass
    Path(str(serie) + ".lock").unlink()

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


    # Planche du rendu : trois images par plan, numérotées.
    sorties, plans = planche.planche(ep, 1)
    assert plans == 2 and len(sorties) == 1 and Image.open(sorties[0]).size == (9 * 237, 4 * 419)

    # Mesure du son : sans bruitage, chaque plan est signalé ; un bruitage fort bouche le début du film.
    assert son.plages([-10, -50, -50, -50, -50, -50, -10, -50], -26, 0.4) == [(0.1, 0.6)]
    mesure = son.mesurer(ep)
    assert mesure["plans"] == 2 and mesure["unite"] == "plan" and mesure["bruitages"] == 0 and mesure["sans"] == [1, 2]
    style = voix.read(ep / "habillage.json")
    style["audio"].append({"file": "ton.mp3", "gain_db": 0, "at": 0, "duration": duration / 2})
    voix.dump(ep / "habillage.json", style)
    plein = son.mesurer(ep)
    assert plein["bruitages"] == 1 and plein["sans"] == [2] and plein["vide"] <= mesure["vide"]
    assert not [t for t in plein["trous"] if t[1] <= duration / 2 - 0.2], "le bruitage couvre la première moitié"

    # Sous-titres par groupes : deux à quatre mots avec leur ponctuation, jamais à cheval sur une phrase, puis un rendu entier.
    mots = [(w, k * 0.3, k * 0.3 + 0.25) for k, w in enumerate("In this town, nobody ever leaves the bakery. Except on Tuesdays.".split())]
    groupes = habillage.split_groups(mots)
    assert [w for g in groupes for w in g] == mots and all(1 <= len(g) <= 4 for g in groupes)
    assert groupes[0][-1][0] == "town," and any(g[-1][0] == "bakery." for g in groupes)
    lignes = {"duration": 4, "lines": [{"words": [{"text": w, "start": a, "end": b} for w, a, b in mots]}]}
    peintre = habillage.Overlays(lignes, {"keywords": ["nobody"], "cards": [], "subtitles": "groups"})
    assert all(isinstance(quoi, tuple) for quoi, _, _ in peintre.words) and peintre.caption(peintre.words[0][0]).width <= 1080
    try:
        habillage.Overlays(lignes, {"keywords": [], "cards": [], "subtitles": "phrases"})
        raise AssertionError("un mode de sous-titres inconnu doit être refusé")
    except ValueError:
        pass
    style["subtitles"] = "groups"
    voix.dump(ep / "habillage.json", style)
    rendu.render(ep, 2)
    assert (ep / "Rendus/v02/film.mp4").is_file()
    voix_constante(directory / "hauteur")


def voix_constante(ep):
    """Quatre répliques d’un même rôle, la troisième dite bien plus haut : elle seule est signalée. Le +5 voulu de la dernière ne compte pas."""
    try:
        import numpy  # noqa: F401
    except ImportError:
        return  # la mesure de hauteur demande l’environnement de la voix (numpy)
    (ep / "Audio").mkdir(parents=True)
    voix.dump(ep / "script.json", {"lines": [{"text": "One"}, {"text": "Two"}, {"text": "Three"}, {"text": "Four"}]})
    notes = (200, 205, 275, 200 * 2 ** (5 / 12))
    entrees = [x for hz in notes for x in ("-f", "lavfi", "-i", f"sine=frequency={hz}:duration=0.8")]
    ff(*entrees, "-filter_complex", "".join(f"[{k}:a]" for k in range(4)) + "concat=n=4:v=0:a=1", "-ar", "48000", ep / "Audio/voice.wav")
    voix.dump(ep / "Audio/timing.json", {"duration": 3.2, "lines": [
        {"line": k + 1, "who": "Adam", "start": k * 0.8 + 0.05, "end": k * 0.8 + 0.75,
         "words": [{"text": "x", "start": k * 0.8 + 0.05, "end": k * 0.8 + 0.75}]} for k in range(4)]})
    assert voix.hauteur(ep) == [3], "seule la réplique dite plus haut est signalée"

if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as temp:
        check(Path(temp))
    print("Vault, sources Studio, traitement voix, hauteur des répliques, titres, sous-titres par mots et par groupes, mesure du son, encodage, planche et versions vérifiés.")
