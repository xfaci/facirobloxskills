"""Voix d’Adam générée par le MCP ElevenLabs, minutée mot à mot par Whisper sur ce PC.

  devis EP              écrit le texte exact de chaque prise (Bruts/Voix/prise-A.txt) et compte les caractères
  importer EP A SOURCE  range la prise générée (lien full_res_url du MCP, ou fichier) dans Bruts/Voix/prise-A.mp3
  monter EP             retrouve chaque mot avec Whisper, coupe, traite et exporte voice.wav, timing.json, Timing.lua
                        et Lips.lua (les bouches calées sur la voix)
  hauteur EP            mesure la hauteur de chaque réplique sur la voix montée, rôle par rôle, et signale celles
                        qui s’écartent de leur rôle : la voix d’un personnage doit rester la même d’un bout à l’autre

La génération se fait dans Claude, avec l’outil creative_generate_speech du MCP ElevenLabs.
Aucune clé API n’est utilisée ici.
"""
import argparse
import datetime
import difflib
import hashlib
import json
import math
import os
import re
import shutil
import subprocess
import tempfile
import unicodedata
import wave
from pathlib import Path

import banniere
import levres

ADAM = "pNInz6obpgDQGcFmaJgB"
MODEL = "eleven_v4"
SR = 48000
ROOT = Path(__file__).resolve().parents[1]
MODELES = ROOT / ".modeles"
WHISPER = os.environ.get("FACI_WHISPER", "large-v3-turbo")
SEUIL = 0.6  # part minimale des mots du script retrouvés dans la prise


def read(path):
    return json.loads(Path(path).read_text(encoding="utf-8-sig"))


def dump(path, value):
    Path(path).write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def empreinte(texte):
    return hashlib.sha256(texte.strip().encode("utf-8")).hexdigest()[:16]


# ---------- Script et prises ----------

def lignes(ep):
    lines = read(ep / "script.json").get("lines") or []
    if not lines:
        raise ValueError("Écrire d’abord les lignes dans script.json.")
    for i, line in enumerate(lines, 1):
        text = str(line.get("text", "")).strip()
        if not text:
            raise ValueError(f"L{i} : texte vide.")
        if "[" in text or "]" in text:
            raise ValueError(f"L{i} : les indications de jeu vont dans « jeu », pas dans « text ».")
        if not re.fullmatch(r"[A-Z]", str(line.get("prise", "A")).upper()):
            raise ValueError(f"L{i} : « prise » attend une lettre (A, B…).")
        if len(str(line.get("display", text)).split()) != len(text.split()):
            raise ValueError(f"L{i} : « display » doit avoir autant de mots que « text ».")
    return lines


def prises(ep):
    """{lettre: [(numéro de ligne, ligne)]}, dans l’ordre du script."""
    groupes = {}
    for i, line in enumerate(lignes(ep), 1):
        groupes.setdefault(str(line.get("prise", "A")).upper(), []).append((i, line))
    return groupes


def texte_prise(items):
    """Texte envoyé au MCP : une réplique par ligne, l’indication de jeu quand elle change."""
    parts, jeu = [], None
    for _, line in items:
        j = str(line.get("jeu") or "").strip()
        if j and not j.startswith("["):
            j = f"[{j}]"
        text = line["text"].strip()
        if j and j != jeu:
            text, jeu = f"{j} {text}", j
        parts.append(text)
    return "\n".join(parts)


def plage(items):
    nums = [i for i, _ in items]
    morceaux, debut = [], nums[0]
    for a, b in zip(nums, nums[1:] + [None]):
        if b != a + 1:
            morceaux.append(f"{debut}" if debut == a else f"{debut}–{a}")
            debut = b
    return ", ".join(morceaux)


def devis(ep):
    folder = ep / "Bruts/Voix"
    folder.mkdir(parents=True, exist_ok=True)
    total = 0
    for lettre, items in prises(ep).items():
        texte = texte_prise(items)
        (folder / f"prise-{lettre}.txt").write_text(texte + "\n", encoding="utf-8")
        info = folder / f"prise-{lettre}.json"
        deja = info.exists() and read(info).get("sha") == empreinte(texte)
        print(f"\nPrise {lettre} · lignes {plage(items)} · {len(texte)} caractères"
              + (" · déjà enregistrée, rien à payer" if deja else ""))
        print("\n".join("    " + t for t in texte.splitlines()))
        if not deja:
            total += len(texte)
    print(f"\n{total} caractères à générer · modèle {MODEL} · voix Adam {ADAM}.")
    print("Prix exact : creative_generate_speech avec estimate_only=true, une fois par prise, avant tout accord.")


def importer(ep, lettre, source, flux=None, generation=None):
    lettre = lettre.upper()
    folder = ep / "Bruts/Voix"
    txt = folder / f"prise-{lettre}.txt"
    if not txt.exists():
        raise ValueError(f"Lance d’abord le devis : il écrit le texte de la prise {lettre}.")
    texte = txt.read_text(encoding="utf-8").strip()
    dest = folder / f"prise-{lettre}.mp3"
    if dest.exists():
        n = 1
        while (folder / f"prise-{lettre}-ancienne-{n}.mp3").exists():
            n += 1
        for ext in (".mp3", ".json", ".mots.json"):
            old = folder / f"prise-{lettre}{ext}"
            if old.exists():
                old.rename(folder / f"prise-{lettre}-ancienne-{n}{ext}")
        print(f"Ancienne prise {lettre} gardée sous prise-{lettre}-ancienne-{n}.mp3")
    part = folder / f"prise-{lettre}.part"
    if re.match(r"https?://", source):
        curl = shutil.which("curl")
        if not curl:
            raise ValueError("curl est introuvable : télécharge le MP3 depuis le lien, puis donne son chemin.")
        subprocess.run([curl, "-fsSL", "--retry", "2", "-o", str(part), source], check=True)
    else:
        shutil.copyfile(Path(source).expanduser(), part)
    try:
        duree = float(subprocess.check_output(
            ["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(part)], text=True))
    except (subprocess.CalledProcessError, ValueError):
        part.unlink(missing_ok=True)
        raise ValueError("Le fichier reçu n’est pas un audio lisible. Le lien a peut-être expiré : redemande-le "
                         "avec creative_get_generations (gratuit).") from None
    part.replace(dest)
    dump(folder / f"prise-{lettre}.json", {
        "prise": lettre, "sha": empreinte(texte), "texte": texte, "modele": MODEL, "voix": ADAM,
        "flux": flux, "generation": generation, "duree": round(duree, 2),
        "importee": datetime.datetime.now().isoformat(timespec="seconds")})
    print(f"Prise {lettre} rangée : {dest.relative_to(ep).as_posix()} · {duree:.1f} s")


# ---------- Minutage des mots ----------

def mots_whisper(mp3):
    cache = mp3.with_suffix(".mots.json")
    if cache.exists():
        return read(cache)
    try:
        import numpy as np
        from faster_whisper import WhisperModel
    except ImportError:
        raise ValueError("Whisper manque dans .venv : relance le lanceur, il installe le minutage des mots.") from None
    pcm = subprocess.check_output(["ffmpeg", "-nostdin", "-v", "error", "-i", str(mp3),
                                   "-ac", "1", "-ar", "16000", "-f", "f32le", "-"])
    MODELES.mkdir(exist_ok=True)
    print(f"Whisper {WHISPER} · minutage de {mp3.name}… (le premier passage télécharge le modèle)", flush=True)
    model = WhisperModel(WHISPER, device="cpu", compute_type="int8", download_root=str(MODELES))
    segments, _ = model.transcribe(np.frombuffer(pcm, np.float32), word_timestamps=True,
                                   language="en", vad_filter=False)
    words = [{"w": w.word.strip(), "s": round(float(w.start), 3), "e": round(float(w.end), 3)}
             for seg in segments for w in seg.words]
    dump(cache, words)
    return words


def norme(mot):
    mot = unicodedata.normalize("NFKD", mot).encode("ascii", "ignore").decode().lower()
    return re.sub(r"[^a-z0-9']", "", mot).strip("'")


def caler(script, entendus):
    """Associe chaque mot du script à un temps de la prise. Les mots non entendus sont interpolés."""
    a, b = [norme(w) for w in script], [norme(w["w"]) for w in entendus]
    temps = [None] * len(a)
    for bloc in difflib.SequenceMatcher(a=a, b=b, autojunk=False).get_matching_blocks():
        for k in range(bloc.size):
            w = entendus[bloc.b + k]
            temps[bloc.a + k] = (w["s"], w["e"])
    trouves = sum(t is not None for t in temps)
    if not trouves:
        return temps, 0.0
    i = 0
    while i < len(temps):
        if temps[i] is not None:
            i += 1
            continue
        j = i
        while j < len(temps) and temps[j] is None:
            j += 1
        n = j - i
        bas = temps[i - 1][1] if i else max(0.0, temps[j][0] - 0.3 * n)
        haut = temps[j][0] if j < len(temps) else temps[i - 1][1] + 0.3 * n
        pas = (haut - bas) / n
        for k in range(n):
            temps[i + k] = (round(bas + k * pas, 3), round(bas + (k + 1) * pas, 3))
        i = j
    return temps, trouves / len(a)


# ---------- Montage ----------

def mount(ep):
    folder = ep / "Audio"
    folder.mkdir(exist_ok=True)
    groupes, lines = prises(ep), lignes(ep)
    marques, sources = {}, {}
    for lettre, items in groupes.items():
        mp3 = ep / "Bruts/Voix" / f"prise-{lettre}.mp3"
        if not mp3.exists():
            raise ValueError(f"Prise {lettre} absente : génère-la avec le MCP ElevenLabs, puis voix.py importer.")
        info = mp3.with_suffix(".json")
        if info.exists() and read(info).get("sha") != empreinte(texte_prise(items)):
            raise ValueError(f"Le texte de la prise {lettre} a changé depuis l’enregistrement. Remets l’ancien "
                             "texte, ou refais un devis puis une nouvelle prise.")
        script = [w for _, line in items for w in line["text"].split()]
        temps, part = caler(script, mots_whisper(mp3))
        if part < SEUIL:
            raise ValueError(f"Prise {lettre} : seulement {part:.0%} des mots retrouvés. Écoute-la et compare-la "
                             "à script.json : ce n’est peut-être pas la bonne prise.")
        print(f"Prise {lettre} · {part:.0%} des mots retrouvés par Whisper"
              + (", les autres sont placés entre leurs voisins." if part < 1 else "."))
        marques[lettre], sources[lettre] = temps, mp3
    curseurs = dict.fromkeys(groupes, 0)
    total, sortie, n = 0, [], len(lines)
    paroles = []  # ce qui est vraiment prononcé, pour les bouches (Lips.lua)
    lp = lambda freq: ",".join([f"lowpass=f={freq}:p=2"] * 4)
    with tempfile.TemporaryDirectory(dir=folder) as temp:
        tmp = Path(temp)
        with wave.open(str(tmp / "voice.wav"), "wb") as track:
            track.setparams((1, 2, SR, 0, "NONE", "not compressed"))
            for i, line in enumerate(lines, 1):
                lettre = str(line.get("prise", "A")).upper()
                tous, cursor = marques[lettre], curseurs[lettre]
                count = len(line["text"].split())
                labels = str(line.get("display", line["text"])).split()
                marks = [(label, a, b) for label, (a, b) in zip(labels, tous[cursor:cursor + count])]
                start = max(0, marks[0][1] - float(line.get("avant", 0.06)))
                end = marks[-1][2] + float(line.get("apres", 0.12))
                if cursor:
                    start = max(start, (tous[cursor - 1][1] + marks[0][1]) / 2)
                cursor += count
                curseurs[lettre] = cursor
                if cursor < len(tous):
                    end = min(end, (marks[-1][2] + tous[cursor][0]) / 2)
                finale = i == n
                tempo = float(line.get("tempo", 1.15))
                pause = float(line.get("pause", (0.22 if i == n - 1 else 0.10) if i < n else 0))
                if not 0.5 <= tempo <= 2 or pause < 0:
                    raise ValueError(f"Tempo ou pause invalide à L{i}")
                semitones = float(line.get("pitch", 5 if finale else 0))
                ratio = 2 ** (semitones / 12)
                if not 0.5 <= ratio <= 2:
                    raise ValueError(f"Pitch attendu entre -12 et +12 demi-tons à L{i}.")
                pitch = f"asetrate={round(SR * ratio)},aresample={SR},atempo={1/ratio}," if semitones else ""
                filters = (f"aresample={SR},atrim=start={start}:end={end},asetpts=PTS-STARTPTS,"
                           f"{pitch}atempo={tempo},loudnorm=I=-18:TP=-2:LRA=7,aresample={SR},"
                           f"{lp(8000)},asetrate=62400,aresample={SR},{lp(11000)}")
                if line.get("echo", finale):
                    filters += ",aecho=0.8:0.88:55|110:0.22|0.12"
                raw = subprocess.check_output(["ffmpeg", "-nostdin", "-v", "error", "-i", str(sources[lettre]),
                                               "-af", filters, "-ar", str(SR), "-ac", "1", "-f", "s16le", "-"])
                length = len(raw) // 2 / SR
                if length <= 0:
                    raise ValueError(f"Audio vide à L{i}")

                def at(t):
                    return round(total / SR + max(0, min((t - start) / (tempo * 1.3), length)), 5)
                words = [{"text": w, "start": at(a), "end": at(b)} for w, a, b in marks]
                if any(w["start"] >= w["end"] for w in words):
                    raise ValueError(f"Timing tronqué à L{i}. Vérifier le brut et sa fin acoustique.")
                sortie.append({"line": i, "who": line.get("who", "Adam"), "start": words[0]["start"],
                               "end": words[-1]["end"], "words": words})
                if line.get("bouche", True):
                    dits = [{"word": mot, "start": w["start"], "end": w["end"]}
                            for mot, w in zip(line["text"].split(), words)]
                    paroles.append({"who": line.get("who", "Adam"), "text": line["text"], "start": words[0]["start"],
                                    "end": words[-1]["end"], "words": dits})
                pad = round(pause * SR)
                track.writeframes(raw)
                track.writeframes(b"\0\0" * pad)
                total += len(raw) // 2 + pad
        duration = total / SR
        dump(tmp / "timing.json", {"duration": duration, "lines": sortie})
        rows = ["  {" + f"{l['start']}, {l['end']}, {{" + ", ".join(str(w["start"]) for w in l["words"]) + "}},"
                for l in sortie]
        (tmp / "Timing.lua").write_text("return {duration = " + str(duration) + ", lines = {\n" + "\n".join(rows)
                                        + "\n}}\n", encoding="utf-8")
        parlees, formes = levres.ecrire(paroles, tmp / "voice.wav", tmp / "Lips.lua")
        for name in ("voice.wav", "timing.json"):
            (tmp / name).replace(folder / name)
        (tmp / "Timing.lua").replace(ep / "Studio/Timing.lua")
        (tmp / "Lips.lua").replace(ep / "Studio/Lips.lua")
    print(f"Voix montée : Audio/voice.wav · {duration:.2f} s · {n} lignes · Studio/Timing.lua à jour.")
    print(f"Bouches : Studio/Lips.lua · {parlees} lignes parlées · {formes} formes.")


# ---------- Voix constante ----------

def f0(x, sr):
    """Hauteur des images voisées d’un morceau de voix (autocorrélation normalisée, 70 à 700 Hz), en Hz."""
    import numpy as np
    n, pas = sr * 40 // 1000, sr // 100
    lo, hi = sr // 700, sr // 70
    res = []
    if len(x) < n + hi:
        return res
    plancher = np.percentile(np.abs(x), 98) * 0.06
    for i in range(0, len(x) - n - hi, pas):
        a = x[i:i + n + hi].astype(np.float64)
        w = a[:n]
        if np.sqrt((w ** 2).mean()) < plancher:
            continue
        cumul = np.cumsum(np.r_[0, a ** 2])
        r = np.correlate(a, w, "valid")[lo:hi] / np.sqrt((w ** 2).sum() * (cumul[n + lo:n + hi] - cumul[lo:hi]) + 1e-9)
        k = int(r.argmax())
        if r[k] < 0.75:
            continue
        g = int(np.where(r > 0.9 * r[k])[0][0])   # le premier pic fort : pas l’octave en dessous
        while g + 1 < len(r) and r[g + 1] > r[g]:
            g += 1
        res.append(sr / (lo + g))
    return res


def hauteur(ep, marge=2.5):
    """Chaque réplique comparée à la hauteur médiane de son rôle, sur Audio/voice.wav. Renvoie les lignes qui s’en écartent."""
    try:
        import numpy as np
    except ImportError:
        raise ValueError("La mesure de hauteur a besoin de numpy : lance-la avec le Python du kit (.venv), comme le montage.")
    timing, script = read(ep / "Audio/timing.json"), lignes(ep)
    if len(timing["lines"]) != len(script):
        raise ValueError("script.json a changé depuis le montage de la voix : relance voix.py monter.")
    sr = 16000
    x = np.frombuffer(subprocess.check_output(["ffmpeg", "-nostdin", "-v", "error", "-i", str(ep / "Audio/voice.wav"),
                                               "-ac", "1", "-ar", str(sr), "-f", "f32le", "-"]), np.float32)
    roles, n = {}, len(script)
    for i, (line, t) in enumerate(zip(script, timing["lines"]), 1):
        notes = f0(x[int(t["start"] * sr):int(t["end"] * sr)], sr)
        voulu = float(line.get("pitch", 5 if i == n else 0))   # le décalage demandé dans le script ne compte pas comme un écart
        hz = float(np.median(notes)) if len(notes) >= 3 else None
        roles.setdefault(line.get("who", "Adam"), []).append((i, hz, voulu))
    fr = lambda v: f"{v:+.1f}".replace(".", ",")
    ecarts = []
    for who, items in roles.items():
        mesures = [12 * math.log2(hz) - voulu for _, hz, voulu in items if hz]
        if not mesures:
            print(f"{who} · {len(items)} répliques · trop courtes pour être mesurées")
            continue
        mediane = sorted(mesures)[len(mesures) // 2]
        print(f"{who} · {len(items)} répliques · médiane {2 ** (mediane / 12):.0f} Hz")
        for i, hz, voulu in items:
            if not hz:
                print(f"  L{i:<3} trop courte pour être mesurée")
                continue
            d = 12 * math.log2(hz) - voulu - mediane
            loin = abs(d) > marge
            if loin:
                ecarts.append(i)
            print(f"  L{i:<3} {hz:4.0f} Hz  {fr(d)} demi-ton" + (f"  (dont {fr(voulu)} demandé)" if voulu else "") + ("   ← à réécouter" if loin else ""))
    if ecarts:
        print(f"{len(ecarts)} réplique(s) à plus de {str(marge).replace('.', ',')} demi-tons de leur rôle : " + ", ".join(f"L{i}" for i in ecarts) + ".")
        print("Écoute-les. Si la voix a changé, cherche une autre lecture dans la prise ou refais ces lignes dans une nouvelle "
              "lettre de prise (devis d’abord). Ne ramène jamais une réplique à la bonne hauteur par logiciel : c’est ce qui donne une voix de robot.")
    else:
        print(f"Chaque réplique reste à moins de {str(marge).replace('.', ',')} demi-tons de son rôle.")
    return ecarts


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    cmds = parser.add_subparsers(dest="action", required=True)
    for nom in ("devis", "monter"):
        cmds.add_parser(nom).add_argument("episode", type=Path)
    haut = cmds.add_parser("hauteur", help="mesurer la hauteur de chaque réplique, rôle par rôle")
    haut.add_argument("episode", type=Path)
    haut.add_argument("--marge", type=float, default=2.5, help="écart toléré en demi-tons, 2,5 par défaut")
    imp = cmds.add_parser("importer", help="ranger une prise générée par le MCP")
    imp.add_argument("episode", type=Path)
    imp.add_argument("prise", help="lettre de la prise (A, B…)")
    imp.add_argument("source", help="lien full_res_url donné par creative_get_generations, ou chemin d’un MP3")
    imp.add_argument("--flux", help="flow_id ElevenLabs, pour retrouver la prise")
    imp.add_argument("--generation", help="generation_id ElevenLabs")
    args = parser.parse_args()
    banniere.utf8()
    banniere.entete("VOIX", args.action)
    try:
        if args.action == "importer":
            importer(args.episode, args.prise, args.source, args.flux, args.generation)
        elif args.action == "hauteur":
            hauteur(args.episode, args.marge)
        else:
            {"devis": devis, "monter": mount}[args.action](args.episode)
    except (OSError, ValueError, KeyError, subprocess.CalledProcessError) as error:
        parser.exit(1, f"{error}\n")
