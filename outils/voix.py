"""Voix Adam et alignements par ligne. Le montage et le devis fonctionnent hors ligne."""
import argparse
import base64
import getpass
import hashlib
import json
import os
import re
import subprocess
import tempfile
import urllib.error
import urllib.request
import wave
from pathlib import Path

ADAM = "pNInz6obpgDQGcFmaJgB"
MODEL = "eleven_multilingual_v2"
SR = 48000


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def dump(path, value):
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def takes(ep):
    lines = read(ep / "script.json")["lines"]
    if not lines:
        raise ValueError("Écrire d’abord les lignes dans script.json.")
    for i, line in enumerate(lines, 1):
        text = line["text"].strip()
        if not text:
            raise ValueError(f"Ligne vide L{i}")
        payload = {"model_id": MODEL, "text": text}
        spoken_as = line.get("settings")
        if spoken_as:
            payload["voice_settings"] = spoken_as
        key = hashlib.sha256(json.dumps([ADAM, payload], sort_keys=True).encode()).hexdigest()[:16]
        path = ep / "Bruts/Voix" / f"adam-{key}.json"
        yield i, line, payload, path


def estimate(ep):
    pending = {}
    for i, line, payload, path in takes(ep):
        print(f"L{i} · {line.get('who', 'Adam')} · {payload['text']}")
        if not path.exists():
            pending[path] = len(payload["text"])
    print(f"{len(pending)} prise(s) à générer · {sum(pending.values())} caractères nouveaux.")
    print("Appliquer le tarif du modèle affiché dans le compte pour estimer les crédits.")


def generate(ep):
    estimate(ep)
    key = None
    for i, _, payload, path in takes(ep):
        if path.exists():
            continue
        if key is None:
            key = os.getenv("ELEVENLABS_API_KEY") or getpass.getpass("Clé ElevenLabs (saisie masquée dans le terminal personnel) : ")
        req = urllib.request.Request(
            f"https://api.elevenlabs.io/v1/text-to-speech/{ADAM}/with-timestamps",
            data=json.dumps(payload).encode(),
            headers={"xi-api-key": key, "Content-Type": "application/json"},
        )
        pending = path.with_suffix(".pending")
        with pending.open("x", encoding="utf-8") as file:
            file.write(f"Ligne {i} · vérifier l’historique avant de retenter.")
        try:
            with urllib.request.urlopen(req, timeout=100) as response:
                data = json.load(response)
                data["faci_usage"] = {"characters": response.headers.get("character-cost"),
                                      "request_id": response.headers.get("request-id")}
        except urllib.error.HTTPError as error:
            if error.code in (400, 401, 403, 404, 422, 429):
                pending.unlink()
            raise ValueError(f"ElevenLabs HTTP {error.code}, ligne {i}. Vérifier le compte, Adam et le quota.") from None
        temp = path.with_suffix(".part")
        dump(temp, data)
        temp.replace(path)
        pending.unlink()
        print(f"Prise L{i} conservée dans {path.name}.")


def word_times(data, line):
    a = data["alignment"]
    chars, starts, ends = a["characters"], a["character_start_times_seconds"], a["character_end_times_seconds"]
    if not (len(chars) == len(starts) == len(ends)):
        raise ValueError("Alignement ElevenLabs incomplet.")
    text, spans = "", []
    for char, start, end in zip(chars, starts, ends):
        text += char
        spans.extend([(start, end)] * len(char))
    words = [(m[0], spans[m.start()][0], spans[m.end()-1][1]) for m in re.finditer(r"\S+", text)]
    labels = line.get("display", line["text"]).split()
    if not words or len(labels) != len(words):
        raise ValueError("Vérifier display et le nombre de mots alignés dans la prise.")
    return [(label, start, end) for label, (_, start, end) in zip(labels, words)]


def mount(ep):
    folder = ep / "Audio"
    folder.mkdir(exist_ok=True)
    total = 0
    lines = []
    lp = lambda freq: ",".join([f"lowpass=f={freq}:p=2"] * 4)
    for_stage = list(takes(ep))
    with tempfile.TemporaryDirectory(dir=folder) as temp:
        tmp = Path(temp)
        with wave.open(str(tmp / "voice.wav"), "wb") as track:
            track.setparams((1, 2, SR, 0, "NONE", "not compressed"))
            for i, line, _, path in for_stage:
                data = read(path)
                marks = word_times(data, line)
                src = tmp / "raw.mp3"
                src.write_bytes(base64.b64decode(data["audio_base64"], validate=True))
                start = max(0, marks[0][1] - float(line.get("avant", 0.06)))
                end = marks[-1][2] + float(line.get("apres", 0.12))
                tempo = float(line.get("tempo", 1.15))
                pause = float(line.get("pause", 0.10 if i < len(for_stage) else 0))
                if not 0.5 <= tempo <= 2 or pause < 0:
                    raise ValueError(f"Tempo ou pause invalide à L{i}")
                filters = (f"aresample={SR},atrim=start={start}:end={end},asetpts=PTS-STARTPTS,"
                           f"atempo={tempo},loudnorm=I=-18:TP=-2:LRA=7,aresample={SR},"
                           f"{lp(8000)},asetrate=62400,aresample={SR},{lp(11000)}")
                raw = subprocess.check_output(["ffmpeg", "-v", "error", "-i", str(src), "-af", filters,
                                               "-ar", str(SR), "-ac", "1", "-f", "s16le", "-"])
                length = len(raw) // 2 / SR
                if length <= 0:
                    raise ValueError(f"Audio vide à L{i}")
                def at(t):
                    return round(total / SR + max(0, min((t - start) / (tempo * 1.3), length)), 5)
                words = [{"text": w, "start": at(a), "end": at(b)} for w, a, b in marks]
                if any(w["start"] >= w["end"] for w in words):
                    raise ValueError(f"Timing tronqué à L{i}. Vérifier le brut et sa fin acoustique.")
                lines.append({"line": i, "who": line.get("who", "Adam"), "start": words[0]["start"],
                              "end": words[-1]["end"], "words": words})
                pad = round(pause * SR)
                track.writeframes(raw)
                track.writeframes(b"\0\0" * pad)
                total += len(raw) // 2 + pad
        duration = total / SR
        dump(tmp / "timing.json", {"duration": duration, "lines": lines})
        rows = ["  {" + f"{l['start']}, {l['end']}, {{" + ", ".join(str(w["start"]) for w in l["words"]) + "}}," for l in lines]
        (tmp / "Timing.lua").write_text("return {duration = " + str(duration) + ", lines = {\n" + "\n".join(rows) + "\n}}\n", encoding="utf-8")
        for name in ("voice.wav", "timing.json"):
            (tmp / name).replace(folder / name)
        (tmp / "Timing.lua").replace(ep / "Studio/Timing.lua")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("devis", "generer", "monter"))
    parser.add_argument("episode", type=Path)
    parser.add_argument("--accord", action="store_true", help="Le créateur a accepté ce texte et son coût.")
    args = parser.parse_args()
    if args.action == "generer" and not args.accord:
        parser.error("Présenter le devis, puis utiliser --accord après validation.")
    try:
        {"devis": estimate, "generer": generate, "monter": mount}[args.action](args.episode)
    except (OSError, ValueError, KeyError) as error:
        parser.exit(1, f"{error}\n")
