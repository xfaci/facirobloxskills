"""Monter les prises Studio, la voix, les SFX et les cartes dans une version dédiée."""
import argparse
import json
import math
import os
import re
import shutil
import subprocess
import tempfile
from pathlib import Path
from PIL import Image
from habillage import W, H, Overlays, anchor
import banniere

FPS = 30


def read(path):
    return json.loads(path.read_text(encoding="utf-8-sig"))


def probe(path):
    return json.loads(subprocess.check_output(["ffprobe", "-v", "error", "-show_format", "-show_streams", "-of", "json", str(path)]))


def ff(args, **kw):
    return subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", *map(str,args)], check=True, **kw)


def flash(path):
    vf = "scale=32:16,signalstats,metadata=print:key=lavfi.signalstats.YAVG:file=-"
    result = ff(["-i",path,"-t","8","-vf",vf,"-an","-f","null","-"], capture_output=True, text=True)
    times = re.findall(r"pts_time:([0-9.]+)", result.stdout)
    levels = [float(v) for v in re.findall(r"YAVG=([0-9.]+)", result.stdout)]
    for i, value in enumerate(levels[1:], 1):
        if value > 150 and min(levels[max(0,i-5):i]) < 40:
            return float(times[i])
    raise ValueError(f"Flash noir/blanc absent dans {path.name}. Reprendre la prise.")


def segments(ep, timing, records):
    result = []
    for take in records:
        path = ep / take["file"]
        plan = take["plan"]
        meta = probe(path)
        v = next(s for s in meta["streams"] if s["codec_type"] == "video")
        length = float(v.get("duration") or meta["format"]["duration"])
        zero = flash(path) + 1.0
        for seg in plan["segs"]:
            speed = float(plan["speed"])
            start = zero + seg["rec"] + seg["hold"]
            dur = seg["dur"]
            end = start + dur/speed
            if end > length + 0.04 or speed <= 0 or dur <= 0:
                raise ValueError(f"Prise trop courte ou vitesse invalide · {path.name} · plan {seg['shot']}.")
            result.append((seg["shot"], seg["film0"], dur, path, start, speed, plan["rotate"]))
    result.sort(key=lambda s: s[0])
    at = 0
    for i, s in enumerate(result, 1):
        if s[0] != i or abs(s[1]-at) > 0.002:
            raise ValueError(f"Trou, doublon ou décalage près du plan {i}. Corriger prises.json.")
        at = s[1]+s[2]
    if not result or abs(at-timing["duration"]) > 0.025:
        raise ValueError("La couverture des prises doit rejoindre la fin de la voix montée.")
    return result


def music_envelope(timing, path):
    """Mono envelope on the film clock, at 1 ms resolution."""
    from array import array
    import sys
    import wave
    rate = 1000
    values = array("h", [32767]) * (math.ceil(timing["duration"] * rate) + 1)
    floor = 10 ** (-7 / 20)
    for line in timing["lines"]:
        for word in line["words"]:
            start, end = round(word["start"]*rate), round(word["end"]*rate)
            for i in range(max(0, start), min(len(values), end + 250)):
                depth = min(1, (i-start)/20, (end+250-i)/250)
                values[i] = min(values[i], round(32767 * (1-(1-floor)*depth)))
    if sys.byteorder == "big":
        values.byteswap()
    with wave.open(str(path), "wb") as file:
        file.setparams((1, 2, rate, 0, "NONE", "not compressed"))
        file.writeframes(values.tobytes())


def premix(ep, timing, style, raw, voix=True):
    """La voix, les musiques (baissées sous les mots) et les bruitages, avant la mise au niveau. voix=False : l’accompagnement seul."""
    duration = timing["duration"]
    inputs = ["-i",ep / "Audio/voice.wav"]
    filters = ["[0:a]aresample=48000,aformat=channel_layouts=stereo" + ("" if voix else ",volume=0") + "[a0]"]
    music = [i for i, obj in enumerate(style["audio"], 1) if obj.get("type") == "music"]
    for i,obj in enumerate(style["audio"],1):
        start = anchor(obj, timing) + obj.get("offset",0)
        if not 0 <= start < duration:
            raise ValueError(f"Repère audio {i} hors épisode.")
        inputs.extend(["-i",ep / obj["file"]])
        span = min(obj.get("duration", duration-start), duration-start)
        offset = obj.get("source",0)
        if span <= 0 or offset < 0:
            raise ValueError(f"Durée ou point d’entrée invalide pour la piste {i}.")
        fades = ""
        for key, kind in (("fade_in","in"),("fade_out","out")):
            d = min(float(obj.get(key,0)), span)
            if d > 0:
                fades += f",afade=t={kind}:st={0 if kind == 'in' else span-d}:d={d}"
        delay = round(start*1000)
        filters.append(f"[{i}:a]atrim=start={offset}:duration={span},asetpts=PTS-STARTPTS,aresample=48000,"
                       f"aformat=channel_layouts=stereo,volume={obj.get('gain_db', -14 if i in music else 0)}dB{fades},adelay={delay}|{delay}[{'bed' if i in music else 'a'}{i}]")
    count = 1+len(style["audio"])
    if music:
        envelope = raw.with_name("enveloppe.wav")
        music_envelope(timing, envelope)
        inputs.extend(["-i", envelope])
        channels = "".join(f"[env{i}]" for i in music)
        filters.append(f"[{count}:a]aresample=48000,pan=stereo|c0=c0|c1=c0,asplit={len(music)}{channels}")
        filters.extend(f"[bed{i}][env{i}]amultiply[a{i}]" for i in music)
    mix = "".join(f"[a{i}]" for i in range(count)) + f"amix=inputs={count}:normalize=0:duration=first"
    ff([*inputs,"-filter_complex",";".join(filters+[mix+"[m]"]),"-map","[m]","-ar","48000",raw])


def audio(ep, timing, style, output):
    raw = output.with_name("premix.wav")
    premix(ep, timing, style, raw)
    norm = "loudnorm=I=-14:TP=-1.5:LRA=11"
    measure = subprocess.run(["ffmpeg","-hide_banner","-i",str(raw),"-af",norm+":print_format=json","-f","null","-"],
                             check=True, capture_output=True,text=True)
    stats, _ = json.JSONDecoder().raw_decode(measure.stderr[measure.stderr.rfind("{"):])
    if math.isfinite(float(stats["input_i"])):
        norm += (f":measured_I={stats['input_i']}:measured_TP={stats['input_tp']}:measured_LRA={stats['input_lra']}"
                 f":measured_thresh={stats['input_thresh']}:offset={stats['target_offset']}:linear=true")
    ff(["-i",raw,"-af",norm,"-ar","48000",output])


def render(ep, version):
    timing, style, records = (read(ep / p) for p in ("Audio/timing.json", "habillage.json", "prises.json"))
    shots = segments(ep, timing, records)
    painter = Overlays(timing, style)
    parent = ep / "Rendus"
    parent.mkdir(exist_ok=True)
    dest = parent / f"v{version:02d}"
    if dest.exists():
        raise FileExistsError(f"Version existante · {dest}. Choisir le numéro suivant.")
    if abs(float(probe(ep/"Audio/voice.wav")["format"]["duration"])-timing["duration"]) > 0.025:
        raise ValueError("voice.wav et timing.json ont des durées différentes.")
    with tempfile.TemporaryDirectory(dir=parent) as work:
        tmp = Path(work)
        audio(ep,timing,style,tmp/"mix.wav")
        stage = tmp / "livraison"
        stage.mkdir()
        target = stage / "film.mp4"
        cmd = ["ffmpeg","-nostdin","-v","error","-f","rawvideo","-pix_fmt","rgb24","-s",f"{W}x{H}","-r","30","-i","-",
               "-i",str(tmp/"mix.wav"),"-map","0:v","-map","1:a","-c:v","libx264","-preset","fast","-crf","17",
               "-pix_fmt","yuv420p","-c:a","aac","-b:a","256k","-movflags","+faststart",str(target)]
        idx = 0
        enc = subprocess.Popen(cmd, stdin=subprocess.PIPE)
        try:
            for number, film0, duration, path, start, speed, rotate in shots:
                total = round((film0+duration)*FPS)-round(film0*FPS)
                if total < 1:
                    raise ValueError(f"Plan {number} inférieur à une image.")
                turn = "transpose=cclock," if rotate else ""
                vf = (f"setpts=(PTS-STARTPTS)*{speed},fps={FPS},{turn}scale={W}:{H}:force_original_aspect_ratio=increase,"
                      f"crop={W}:{H},setsar=1,tpad=stop_mode=clone:stop_duration=0.15")
                dec = subprocess.Popen(["ffmpeg","-nostdin","-v","error","-ss",str(start),"-t",str(duration/speed),
                                        "-i",str(path),"-an","-vf",vf,"-frames:v",str(total),"-f","rawvideo","-pix_fmt","rgb24","-"],
                                       stdout=subprocess.PIPE)
                try:
                    for _ in range(total):
                        buf = dec.stdout.read(W*H*3)
                        if len(buf) != W*H*3:
                            raise ValueError(f"Images manquantes au plan {number}.")
                        frame = Image.frombytes("RGB",(W,H),buf)
                        painter.paint(frame, idx/FPS)
                        enc.stdin.write(frame.tobytes())
                        idx += 1
                    if dec.wait() != 0:
                        raise ValueError(f"Décodage impossible au plan {number}.")
                finally:
                    dec.stdout.close()
                    if dec.poll() is None:
                        dec.kill()
                    dec.wait()
            enc.stdin.close()
            if enc.wait() != 0:
                raise ValueError("Échec de l’encodage du MP4.")
        finally:
            if enc.poll() is None:
                enc.kill()
            enc.wait()
        info = probe(target)
        video = next(s for s in info["streams"] if s["codec_type"] == "video")
        if int(video["nb_frames"]) != idx or not any(s["codec_type"]=="audio" for s in info["streams"]):
            raise ValueError("Le fichier encodé est incomplet.")
        for name in ("prises.json","habillage.json","script.json","Audio/timing.json","Studio/Shots.lua","Studio/Timing.lua"):
            shutil.copyfile(ep/name,stage/Path(name).name)
        print(f"{idx} images · {idx/FPS:.2f} s · {W} × {H} · {dest / 'film.mp4'}")
        os.rename(stage, dest)


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("episode",type=Path)
    p.add_argument("version",type=int)
    args = p.parse_args()
    if args.version < 1:
        p.error("La version commence à 1.")
    banniere.utf8()
    banniere.entete("MP4", f"rendu v{args.version:02d}")
    try:
        render(args.episode,args.version)
    except (OSError,ValueError,KeyError,IndexError,subprocess.CalledProcessError) as err:
        p.exit(1,f"{err}\n")
