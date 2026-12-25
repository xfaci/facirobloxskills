"""Planche du film monté : trois images par plan (début, milieu, fin), avec le numéro du plan. À regarder en entier avant d’envoyer.

  planche.py EP N   lit Rendus/vNN/film.mp4 et son prises.json, écrit Rendus/vNN/planche-1.jpg, planche-2.jpg…

Ce qu’on y cherche : un corps traversé, une caméra bouchée ou dans un mur, un visage caché, une texture pas encore chargée,
une carte ou un sous-titre sur un visage, deux plans de suite au même cadrage.
"""
import argparse
import subprocess
from pathlib import Path

from PIL import Image, ImageDraw

import banniere
import rendu
from habillage import font

LARGEUR, HAUTEUR = 234, 416   # une vignette 9:16
COLONNES, RANGEES = 9, 4      # 36 vignettes : douze plans par planche


def planche(ep, version):
    dossier = ep / "Rendus" / f"v{version:02d}"
    film = dossier / "film.mp4"
    if not film.is_file():
        raise ValueError(f"Pas de film dans {dossier}. Lance d’abord rendu.py.")
    segs = sorted((s["shot"], s["film0"], s["dur"]) for take in rendu.read(dossier / "prises.json") for s in take["plan"]["segs"])
    meta = rendu.probe(film)
    total = int(next(s for s in meta["streams"] if s["codec_type"] == "video")["nb_frames"])
    voulues = []
    for plan, debut, duree in segs:
        a, b = round(debut * rendu.FPS), round((debut + duree) * rendu.FPS) - 1
        for image in (a + 1, (a + b) // 2, b - 1):
            voulues.append((plan, min(max(image, a, 0), b, total - 1)))
    garder = {image for _, image in voulues}
    dec = subprocess.Popen(["ffmpeg", "-nostdin", "-v", "error", "-i", str(film), "-vf", f"scale={LARGEUR}:{HAUTEUR}",
                            "-pix_fmt", "rgb24", "-f", "rawvideo", "-"], stdout=subprocess.PIPE)
    images, n, taille = {}, 0, LARGEUR * HAUTEUR * 3
    try:
        while True:
            brut = dec.stdout.read(taille)
            if len(brut) < taille:
                break
            if n in garder:
                images[n] = Image.frombytes("RGB", (LARGEUR, HAUTEUR), brut)
            n += 1
    finally:
        dec.stdout.close()
        if dec.wait() != 0:
            raise ValueError("Lecture du film impossible.")
    if len(images) != len(garder):
        raise ValueError("Le film est plus court que ses plans : refais le rendu.")
    par_page, sorties = COLONNES * RANGEES, []
    for k in range(0, len(voulues), par_page):
        page = Image.new("RGB", (COLONNES * (LARGEUR + 3), RANGEES * (HAUTEUR + 3)), "#101010")
        dessin = ImageDraw.Draw(page)
        for i, (plan, image) in enumerate(voulues[k:k + par_page]):
            x, y = (i % COLONNES) * (LARGEUR + 3), (i // COLONNES) * (HAUTEUR + 3)
            page.paste(images[image], (x, y))
            dessin.text((x + 6, y + 3), str(plan), font=font(26), fill="yellow", stroke_width=3, stroke_fill="black")
        sortie = dossier / f"planche-{k // par_page + 1}.jpg"
        page.save(sortie, quality=88)
        sorties.append(sortie)
    return sorties, len(segs)


if __name__ == "__main__":
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("episode", type=Path)
    p.add_argument("version", type=int)
    args = p.parse_args()
    banniere.utf8()
    banniere.entete("PLANCHE", f"rendu v{args.version:02d}")
    try:
        sorties, plans = planche(args.episode, args.version)
    except (OSError, ValueError, KeyError, IndexError, StopIteration, subprocess.CalledProcessError) as err:
        p.exit(1, f"{err}\n")
    print(f"{plans} plans, trois images chacun (début, milieu, fin) :")
    for s in sorties:
        print(f"  {s}")
