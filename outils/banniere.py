"""Bannière et habillage du terminal FACI ROBLOX SKILL.

La couleur et les en-têtes de commande ne s’affichent que dans un vrai terminal.
Quand Claude lance une commande, la sortie reste sobre (et le JSON intact).
  FACI_BANNIERE=1  force l’affichage · FACI_BANNIERE=0  le coupe
  NO_COLOR=1 ou FACI_COULEUR=0  garde le dessin sans couleur
"""
import os
import shutil
import sys

VERSION = "1.4.0"

# Lettres « ANSI Shadow », assemblées ici pour garantir l’alignement.
GLYPHES = {
    "F": ["███████╗", "██╔════╝", "█████╗  ", "██╔══╝  ", "██║     ", "╚═╝     "],
    "A": [" █████╗ ", "██╔══██╗", "███████║", "██╔══██║", "██║  ██║", "╚═╝  ╚═╝"],
    "C": [" ██████╗", "██╔════╝", "██║     ", "██║     ", "╚██████╗", " ╚═════╝"],
    "I": ["██╗", "██║", "██║", "██║", "██║", "╚═╝"],
}
LOGO = ["".join(GLYPHES[lettre][rang] for lettre in "FACI") for rang in range(6)]
LOGO_ASCII = [
    " _____  _    ___ ___ ",
    "|  ___|/ \\  / __|_ _|",
    "|  _| / _ \\| (__ | | ",
    "|_|  /_/ \\_\\\\___|___|",
    "                     ",
    "                     ",
]
COTE = [
    ("titre", "R O B L O X   S K I L L"),
    ("trait", "───────────────────────"),
    ("accent", "« In this town, … »"),
    ("doux", "ton univers, ta règle, ton twist"),
    ("doux", "Adam · Roblox Studio · MP4 9:16"),
    ("faible", f"FACI ROBLOX SKILL · v{VERSION}"),
]
COTE_ASCII = {"───────────────────────": "-----------------------", "« In this town, … »": '"In this town, ..."',
              "Adam · Roblox Studio · MP4 9:16": "Adam - Roblox Studio - MP4 9:16",
              f"FACI ROBLOX SKILL · v{VERSION}": f"FACI ROBLOX SKILL - v{VERSION}"}
DEGRADE = (124, 160, 196, 202, 208, 214)  # rouge du kit vers orange, lisible sur fond clair ou sombre
ETAPES = ("UNIVERS", "SCRIPT", "VOIX", "STUDIO", "HABILLAGE", "MP4")
STYLES = {"titre": "1", "trait": "38;5;196", "accent": "1;38;5;196", "doux": "0", "faible": "2",
          "ok": "1;38;5;34", "manque": "1;38;5;196", "attention": "1;38;5;208", "inconnu": "1;38;5;37",
          "geste": "1", "section": "1;38;5;196"}
_VT = None


def utf8():
    """Les consoles Windows en cp1252 ne savent pas écrire les flèches, les accents ni les blocs."""
    for flux in (sys.stdout, sys.stderr):
        if hasattr(flux, "reconfigure"):
            try:
                flux.reconfigure(encoding="utf-8", errors="replace")
            except (OSError, ValueError):
                pass


def humain(flux=None):
    flux = flux or sys.stdout
    force = os.environ.get("FACI_BANNIERE")
    if force in ("0", "1"):
        return force == "1"
    return hasattr(flux, "isatty") and flux.isatty()


def _vt_windows():
    global _VT
    if _VT is None:
        _VT = False
        try:
            import ctypes
            noyau = ctypes.windll.kernel32
            poignee = noyau.GetStdHandle(-11)
            mode = ctypes.c_uint32()
            if noyau.GetConsoleMode(poignee, ctypes.byref(mode)):
                _VT = bool(noyau.SetConsoleMode(poignee, mode.value | 0x0004))
        except (AttributeError, OSError, ImportError):
            _VT = False
    return _VT


def couleurs(flux=None):
    flux = flux or sys.stdout
    if os.environ.get("NO_COLOR") or os.environ.get("FACI_COULEUR") == "0":
        return False
    if not (hasattr(flux, "isatty") and flux.isatty()):
        return False
    return _vt_windows() if os.name == "nt" else os.environ.get("TERM") != "dumb"


def unicode(flux=None):
    flux = flux or sys.stdout
    try:
        "█╗─━●✔✖▶«…".encode(getattr(flux, "encoding", None) or "ascii")
        return True
    except (UnicodeEncodeError, LookupError):
        return False


def teinte(texte, style, actif):
    code = STYLES.get(style, style)
    return f"\033[{code}m{texte}\033[0m" if actif and code and code != "0" else texte


def largeur():
    return max(60, min(shutil.get_terminal_size((80, 24)).columns, 110))


def logo(flux=None):
    """Grande bannière. Toujours imprimable : sans couleur ni Unicode, elle reste lisible."""
    flux = flux or sys.stdout
    coul, uni = couleurs(flux), unicode(flux)
    dessin = LOGO if uni else LOGO_ASCII
    lignes = [""]
    for rang, (bloc, (style, texte)) in enumerate(zip(dessin, COTE)):
        if not uni:
            texte = COTE_ASCII.get(texte, texte)
        lignes.append("  " + teinte(bloc, f"1;38;5;{DEGRADE[rang]}", coul) + "    " + teinte(texte, style, coul))
    lignes.append("")
    print("\n".join(lignes), file=flux, flush=True)


def entete(etape=None, action="", flux=None):
    """En-tête compact d’une commande, avec la chaîne de production et l’étape en cours."""
    flux = flux or sys.stdout
    if not humain(flux):
        return
    coul, uni = couleurs(flux), unicode(flux)
    bloc = "██" if uni else "##"
    puce, actuel, lien, fleche = ("○", "●", " ─ ", "›") if uni else ("o", "*", " - ", ">")
    titre = teinte(f"{bloc} FACI ROBLOX SKILL {bloc}", "1;38;5;196", coul)
    quoi = " ".join(x for x in ((etape or "").upper(), fleche if action else "", action) if x)
    print("", file=flux)
    print("  " + titre + ("  " + teinte(quoi, "1", coul) if quoi else ""), file=flux)
    if etape:
        morceaux = []
        for nom in ETAPES:
            if nom == etape.upper():
                morceaux.append(teinte(f"{actuel} {nom}", "1;38;5;196", coul))
            else:
                morceaux.append(teinte(f"{puce} {nom.lower()}", "2", coul))
        print("  " + lien.join(morceaux), file=flux)
    print("", file=flux, flush=True)


def ligne_section(titre, flux=None):
    flux = flux or sys.stdout
    trait = "━" if unicode(flux) else "="
    tete = f"{trait * 2} {titre} "
    return teinte(tete + trait * max(4, min(largeur(), 72) - len(tete) - 2), "section", couleurs(flux))


def section(titre, flux=None):
    print(ligne_section(titre, flux), file=flux or sys.stdout)
