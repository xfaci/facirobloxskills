"""Mesurer le son d’un épisode avant le rendu : où l’accompagnement est vide, la part du film sous musique, les bruitages par plan.

  son.py EP              lit Audio/voice.wav, Audio/timing.json et habillage.json, refait le mixage sans la voix et mesure
  son.py EP --seuil -30  change le niveau sous lequel l’accompagnement compte comme vide (-26 dB sous la voix par défaut)

Objectif : de la musique sur 90 % du film au moins, aucun trou, deux à trois bruitages par plan.
"""
import argparse
import array
import json
import math
import subprocess
import sys
import tempfile
from pathlib import Path

import banniere
import rendu
from habillage import anchor

SR, PAS = 8000, 0.1   # mesure par dixième de seconde
TROU = 0.4            # un trou : au moins 0,4 s sous le seuil
MUET = -40            # en dessous : pas de musique du tout


def niveaux(wav):
    """Niveau en dB de chaque dixième de seconde d’un fichier, en mono."""
    brut = subprocess.check_output(["ffmpeg", "-nostdin", "-v", "error", "-i", str(wav), "-ac", "1", "-ar", str(SR), "-f", "s16le", "-"])
    son = array.array("h")
    son.frombytes(brut[:len(brut) // 2 * 2])
    if sys.byteorder == "big":
        son.byteswap()
    n = round(SR * PAS)
    return [10 * math.log10(max(sum(v * v for v in son[i:i + n]) / n, 1) / 32768 ** 2) for i in range(0, len(son) - n + 1, n)]


def plages(niveau, seuil, minimum):
    """Les passages sous le seuil pendant au moins `minimum` secondes : [(début, fin)]."""
    res, i = [], 0
    while i < len(niveau):
        if niveau[i] < seuil:
            j = i
            while j < len(niveau) and niveau[j] < seuil:
                j += 1
            if (j - i) * PAS >= minimum - 1e-9:
                res.append((round(i * PAS, 1), round(j * PAS, 1)))
            i = j
        else:
            i += 1
    return res


def mesurer(ep, seuil=-26.0):
    timing, style = (rendu.read(ep / p) for p in ("Audio/timing.json", "habillage.json"))
    duree = timing["duration"]
    pistes = style.get("audio", [])
    musiques = [o for o in pistes if o.get("type") == "music"]
    bruitages = [o for o in pistes if o.get("type") != "music"]
    voix = niveaux(ep / "Audio/voice.wav")
    # la référence : le niveau de la voix pendant les mots (médiane des dixièmes de seconde parlés)
    parle = sorted(voix[i] for line in timing["lines"] for w in line["words"]
                   for i in range(int(w["start"] / PAS), min(len(voix), int(w["end"] / PAS) + 1)))
    if not parle:
        raise ValueError("Aucun mot dans timing.json : monte d’abord la voix.")
    ref = parle[len(parle) // 2]
    with tempfile.TemporaryDirectory() as temp:
        tmp = Path(temp)

        def accompagnement(choix, nom):
            if not choix:
                return [-120.0] * len(voix)
            rendu.premix(ep, timing, {**style, "audio": choix}, tmp / nom, voix=False)
            return niveaux(tmp / nom)
        tout = [v - ref for v in accompagnement(pistes, "tout.wav")]
        musique = [v - ref for v in accompagnement(musiques, "musique.wav")]
    trous = plages(tout, seuil, TROU)

    def replique(t):
        return next((i for i, l in enumerate(timing["lines"], 1) if l["start"] - 0.1 <= t <= l["end"] + 0.15), 0)
    # les plans : ceux des prises si l’épisode est tourné, sinon une réplique = un plan
    prises = ep / "prises.json"
    if prises.exists():
        plans = sorted((s["film0"], s["film0"] + s["dur"]) for take in rendu.read(prises) for s in take["plan"]["segs"])
        unite = "plan"
    else:
        plans = [(l["start"], timing["lines"][i + 1]["start"] if i + 1 < len(timing["lines"]) else duree) for i, l in enumerate(timing["lines"])]
        unite = "réplique"
    departs = [anchor(o, timing) + o.get("offset", 0) for o in bruitages]
    par_plan = [sum(a - 0.05 <= t < b - 0.05 for t in departs) for a, b in plans]
    return {"duree": duree, "musique": sum(v > MUET for v in musique) / max(len(musique), 1),
            "vide": sum(b - a for a, b in trous) / duree, "trous": [(a, b, replique((a + b) / 2)) for a, b in trous],
            "bruitages": len(bruitages), "plans": len(plans), "unite": unite,
            "sans": [i for i, n in enumerate(par_plan, 1) if n == 0], "seuil": seuil}


def bilan(m):
    fr = lambda x, n=1: f"{x:.{n}f}".replace(".", ",")
    pc = lambda x: f"{round(100 * x)} %"
    print(f"Film {fr(m['duree'])} s · musique sur {pc(m['musique'])} du film · accompagnement vide sur {pc(m['vide'])}")
    if m["trous"]:
        print(f"Trous ({fr(TROU)} s ou plus où musique et bruitages sont à plus de {fr(abs(m['seuil']), 0)} dB sous la voix) :")
        for a, b, ligne in m["trous"]:
            print(f"  {fr(a)} → {fr(b)} s" + (f" · réplique {ligne}" if ligne else " · entre deux répliques"))
    else:
        print("Aucun trou.")
    u = m["unite"]
    print(f"Bruitages : {m['bruitages']} pour {m['plans']} {u}s, soit {fr(m['bruitages'] / max(m['plans'], 1))} par {u}"
          + (f" · sans bruitage : {u}s " + ", ".join(map(str, m["sans"])) if m["sans"] else ""))
    manque = []
    if m["musique"] < 0.9:
        manque.append("prolonge ou ajoute une musique")
    if m["trous"]:
        manque.append("pose une ambiance ou un bruitage dans chaque trou")
    if m["bruitages"] < 2 * m["plans"]:
        manque.append(f"vise deux à trois bruitages par {u}")
    print("À faire : " + " ; ".join(manque) + "." if manque else "Le son est plein : musique, ambiance et bruitages sont là.")


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("episode", type=Path)
    p.add_argument("--seuil", type=float, default=-26.0, help="dB par rapport à la voix, -26 par défaut")
    args = p.parse_args()
    banniere.utf8()
    banniere.entete("SON", "trous, musique, bruitages")
    try:
        bilan(mesurer(args.episode, args.seuil))
    except (OSError, ValueError, KeyError, IndexError, subprocess.CalledProcessError, json.JSONDecodeError) as err:
        p.exit(1, f"{err}\n")
