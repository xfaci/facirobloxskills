"""Bilan du poste : outils, applications et connexions MCP.

Tourne avec le Python du système, avant toute installation. La voix passe par le
MCP ElevenLabs : aucune clé API n’est demandée ni lue.

  python3 outils/verifier.py              bilan lisible
  python3 outils/verifier.py --json       bilan pour Claude
  python3 outils/verifier.py --sans-mcp   sans lancer « claude mcp list » (plus rapide)
  python3 outils/verifier.py --noter      écrit le bilan dans Mon studio/Setup.md

Le contrôle « Kit à jour » compare la version locale à la dernière release GitHub
(4 s au plus, ignoré hors ligne ou avec FACI_SANS_RESEAU=1).
"""
import argparse
import datetime
import textwrap
import glob
import json
import os
import platform
import re
import shutil
import subprocess
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import banniere  # noqa: E402

ROOT = Path(__file__).resolve().parents[1]
VAULT = ROOT / "Mon studio"
VENV_PY = ROOT / ".venv" / ("Scripts/python.exe" if os.name == "nt" else "bin/python")
FONT = ROOT / "assets/Montserrat-ExtraBold.ttf"
MAC, WIN = sys.platform == "darwin", os.name == "nt"
HOME = Path.home()
LOCAL = Path(os.environ.get("LOCALAPPDATA") or HOME / "AppData/Local")
ROAMING = Path(os.environ.get("APPDATA") or HOME / "AppData/Roaming")
SYS_PY = "py -3" if WIN else "python3"
ELEVEN_URL = "https://api.elevenlabs.io/v1/mcp"
RELEASES_API = "https://api.github.com/repos/xfaci/facirobloxskills/releases/latest"
RELEASES_PAGE = "https://github.com/xfaci/facirobloxskills/releases/latest"

# Filtres et encodeurs FFmpeg appelés par voix.py et rendu.py.
FILTRES = ("loudnorm", "ebur128", "signalstats", "transpose", "atempo", "asetrate",
           "aresample", "aecho", "lowpass", "amix", "adelay", "afade")
ENCODEURS = ("libx264", "aac")
ETAPES = {
    "ecrire": "écrire",
    "voix": "enregistrer la voix",
    "tournage": "tourner dans Studio",
    "montage": "monter le MP4",
}
MARQUES = {"ok": "OK", "manque": "--", "attention": "!!", "inconnu": "??"}
DEBUT, FIN = "<!-- bilan automatique : début -->", "<!-- bilan automatique : fin -->"


def controle(cid, groupe, nom, etat, detail="", geste="", bloque=()):
    return {"id": cid, "groupe": groupe, "nom": nom, "etat": etat,
            "detail": detail, "geste": geste, "bloque": list(bloque)}


def lancer(cmd, timeout=20, cwd=None):
    try:
        run = subprocess.run(cmd, capture_output=True, text=True, encoding="utf-8",
                             errors="replace", timeout=timeout, cwd=cwd)
        return run.returncode, (run.stdout or "") + (run.stderr or "")
    except (OSError, subprocess.SubprocessError, ValueError) as error:
        return None, type(error).__name__


def lire_json(path):
    try:
        data = json.loads(Path(path).read_text(encoding="utf-8-sig"))
        return data if isinstance(data, dict) else {}
    except (OSError, ValueError):
        return {}


def meme_dossier(a, b):
    try:
        return Path(a).resolve() == Path(b).resolve()
    except OSError:
        return False


def premier(chemins):
    return next((Path(p) for p in chemins if p and Path(p).exists()), None)


# ---------- Poste ----------

def check_python():
    v = sys.version_info
    texte = f"Python {v.major}.{v.minor}.{v.micro}"
    if v < (3, 10):
        return controle("python", "Poste", "Python 3.10+", "manque", texte,
                        "Installe Python 3.12 depuis python.org (Windows : coche « Add to PATH »).",
                        ETAPES)
    return controle("python", "Poste", "Python 3.10+", "ok", texte)


def trouver_claude():
    """Renvoie (chemin du CLI, origine) ou (None, None)."""
    cli = shutil.which("claude")
    if cli:
        return cli, "terminal"
    for p in (HOME / ".local/bin/claude", HOME / ".local/bin/claude.exe", HOME / ".claude/local/claude"):
        if p.is_file():
            return str(p), "terminal"
    if MAC:
        motifs = [str(HOME / "Library/Application Support/Claude/claude-code/*/*/claude.app/Contents/MacOS/claude")]
    elif WIN:
        motifs = [str(ROAMING / "Claude/claude-code/*/*/claude.exe"), str(ROAMING / "Claude/claude-code/*/claude.exe")]
    else:
        motifs = []
    trouves = [p for m in motifs for p in glob.glob(m)]
    if trouves:
        return max(trouves, key=os.path.getmtime), "app"
    return None, None


def app_claude():
    if MAC:
        return premier(["/Applications/Claude.app", HOME / "Applications/Claude.app"])
    if WIN:
        return premier([LOCAL / "AnthropicClaude/claude.exe", LOCAL / "Programs/Claude/Claude.exe"])
    return None


def check_claude(cli, origine):
    skill = (ROOT / ".claude/skills/facirobloxskills/SKILL.md").is_file()
    if not skill:
        return controle("claude", "Poste", "Claude Code + skill", "manque",
                        "Le skill facirobloxskills est absent de ce dossier.",
                        "Retélécharge le kit complet et extrais tout le ZIP.", ETAPES)
    if cli:
        code, sortie = lancer([cli, "--version"])
        version = sortie.strip().splitlines()[0] if code == 0 and sortie.strip() else "version illisible"
        ou = "terminal" if origine == "terminal" else "fourni par l’app Claude"
        return controle("claude", "Poste", "Claude Code + skill", "ok", f"{version} · {ou}")
    if app_claude():
        return controle("claude", "Poste", "Claude Code + skill", "attention",
                        "App Claude trouvée, pas de commande claude dans le terminal.",
                        "Dans l’app Claude, onglet Code, choisis ce dossier puis tape /facirobloxskills.")
    return controle("claude", "Poste", "Claude Code + skill", "manque", "Introuvable.",
                    "Installe Claude Code : https://claude.com/product/claude-code", ETAPES)


def check_ffmpeg():
    ff, fp = shutil.which("ffmpeg"), shutil.which("ffprobe")
    geste = ("winget install Gyan.FFmpeg puis rouvre le terminal" if WIN
             else "brew install ffmpeg" if MAC else "installe ffmpeg avec le gestionnaire de paquets")
    if not ff or not fp:
        absent = " et ".join(n for n, p in (("ffmpeg", ff), ("ffprobe", fp)) if not p)
        return controle("ffmpeg", "Poste", "FFmpeg + FFprobe", "manque", f"{absent} introuvable.",
                        geste, ("voix", "montage"))
    code, version = lancer([ff, "-hide_banner", "-version"])
    _, filtres = lancer([ff, "-hide_banner", "-filters"])
    _, encodeurs = lancer([ff, "-hide_banner", "-encoders"])
    manquants = [f for f in FILTRES if not re.search(rf"\s{f}\s", filtres)]
    manquants += [e for e in ENCODEURS if not re.search(rf"\s{e}\s", encodeurs)]
    ligne = version.strip().splitlines()[0] if code == 0 and version.strip() else "ffmpeg"
    ligne = re.sub(r"\s*Copyright.*", "", ligne)
    if manquants:
        return controle("ffmpeg", "Poste", "FFmpeg + FFprobe", "manque",
                        f"{ligne} · absents : {', '.join(manquants)}",
                        "Installe une version complète de FFmpeg (" + geste + ").", ("voix", "montage"))
    return controle("ffmpeg", "Poste", "FFmpeg + FFprobe", "ok", ligne)


def pillow_ok():
    if not VENV_PY.is_file():
        return False
    test = ("from PIL import ImageFont,__version__; import sys; "
            "assert 11<=int(__version__.split('.')[0])<14; ImageFont.truetype(sys.argv[1],104)")
    code, _ = lancer([str(VENV_PY), "-c", test, str(FONT)], timeout=60)
    return code == 0


def check_pillow():
    if pillow_ok():
        return controle("pillow", "Poste", "Pillow + Montserrat", "ok", "Environnement .venv du kit")
    return controle("pillow", "Poste", "Pillow + Montserrat", "manque",
                    "Environnement .venv absent ou incomplet.",
                    f"Relance le lanceur, ou {SYS_PY} setup.py installer", ("montage",))


def whisper_ok():
    if not VENV_PY.is_file():
        return False
    code, _ = lancer([str(VENV_PY), "-c", "import numpy, faster_whisper"], timeout=60)
    return code == 0


def check_whisper():
    nom = "Whisper (minutage)"
    if not whisper_ok():
        return controle("whisper", "Poste", nom, "manque", "faster-whisper absent de .venv.",
                        f"Relance le lanceur, ou {SYS_PY} setup.py installer", ("voix",))
    modeles = ROOT / ".modeles"
    if any("faster-whisper" in p.name for p in modeles.glob("models--*")):
        return controle("whisper", "Poste", nom, "ok", "faster-whisper et son modèle présents")
    return controle("whisper", "Poste", nom, "attention", "Installé. Le modèle n’est pas encore téléchargé.",
                    "Rien à faire : environ 1,6 Go se téléchargent au premier montage de voix.")


def check_disque():
    libre = shutil.disk_usage(ROOT).free / 2**30
    texte = f"{libre:.0f} Go libres"
    if libre < 2:
        return controle("disque", "Poste", "Espace disque", "manque", texte,
                        "Libère de la place : une prise brute pèse 50 à 300 Mo.", ("tournage", "montage"))
    if libre < 10:
        return controle("disque", "Poste", "Espace disque", "attention", texte,
                        "Prévois 10 Go pour un épisode avec ses prises.")
    return controle("disque", "Poste", "Espace disque", "ok", texte)


# ---------- Mise à jour du kit ----------

def version_tuple(texte):
    """« v1.2.0 » → (1, 2, 0). None si le texte n’est pas une version."""
    m = re.fullmatch(r"v?(\d+)\.(\d+)(?:\.(\d+))?", (texte or "").strip())
    return tuple(int(x or 0) for x in m.groups()) if m else None


def nouveautes(corps):
    """Les nouveautés d’une note de release : les points de la première liste, sans titres ni gras.
    Sans liste, les lignes de texte non vides."""
    lignes = (corps or "").splitlines()
    points = []
    for ligne in lignes:
        ligne = ligne.strip()
        if ligne.startswith("#"):
            if points:
                break   # titre suivant : fin de la liste des nouveautés
            continue
        if ligne.startswith(("- ", "* ")):
            points.append(ligne[2:].replace("**", "").strip())
    if not points:
        points = [l.replace("**", "").strip("-* ").strip() for l in lignes if l.strip() and not l.strip().startswith("#")]
    return [n for n in points if n][:12]


def derniere_version():
    """Dernière release publiée sur GitHub : (tag, lien, notes). None hors ligne ou sans réponse."""
    if os.environ.get("FACI_SANS_RESEAU"):
        return None
    import urllib.request
    req = urllib.request.Request(RELEASES_API, headers={"Accept": "application/vnd.github+json",
                                                         "User-Agent": "facirobloxskills-verifier"})
    try:
        with urllib.request.urlopen(req, timeout=4) as rep:
            data = json.loads(rep.read().decode("utf-8"))
    except Exception:
        # Le Python de python.org sur Mac n’a souvent pas les certificats racine : curl (Mac, Windows 10+) les a.
        curl = shutil.which("curl")
        if not curl:
            return None
        code, sortie = lancer([curl, "-sS", "-m", "4", "-H", "Accept: application/vnd.github+json",
                               "-A", "facirobloxskills-verifier", RELEASES_API], timeout=8)
        try:
            data = json.loads(sortie) if code == 0 else None
        except ValueError:
            data = None
        if not isinstance(data, dict) or "tag_name" not in data:
            return None
    tag = data.get("tag_name") or ""
    return tag, data.get("html_url") or RELEASES_PAGE, nouveautes(data.get("body"))


def check_maj():
    locale = banniere.VERSION
    trouve = derniere_version()
    nom = "Kit à jour"
    if trouve is None:
        return controle("maj", "Poste", nom, "inconnu",
                        f"v{locale} · GitHub ne répond pas, vérification reportée au prochain lancement.")
    tag, lien, notes = trouve
    distante, ici = version_tuple(tag), version_tuple(locale)
    if not distante or not ici or distante <= ici:
        return controle("maj", "Poste", nom, "ok", f"v{locale}, la dernière version publiée")
    if (ROOT / ".git").exists():
        geste = f"Mets le kit à jour : dans le dossier du kit, « git pull ». Nouveautés : {lien}"
    else:
        geste = (f"Télécharge le ZIP {tag} ({lien}), extrais-le dans un nouveau dossier, "
                 "copie ton dossier « Mon studio » dedans, puis relance le lanceur depuis ce nouveau dossier.")
    c = controle("maj", "Poste", nom, "attention", f"{tag} disponible, tu as v{locale}", geste)
    c["version_disponible"], c["lien"], c["nouveautes"] = tag, lien, notes
    return c


# ---------- Applications ----------

def studio():
    if MAC:
        app = premier(["/Applications/RobloxStudio.app", HOME / "Applications/RobloxStudio.app"])
        return app, (app / "Contents/MacOS/StudioMCP") if app else None
    if WIN:
        exes = sorted(glob.glob(str(LOCAL / "Roblox/Versions/*/RobloxStudioBeta.exe")), key=os.path.getmtime)
        return (Path(exes[-1]) if exes else None), LOCAL / "Roblox/mcp.bat"
    return None, None


def check_studio():
    app, pont = studio()
    if not MAC and not WIN:
        return controle("studio", "Applications", "Roblox Studio", "manque",
                        "Roblox Studio ne tourne que sur Windows et macOS.", "", ("tournage",))
    if not app:
        return controle("studio", "Applications", "Roblox Studio", "manque", "Non installé.",
                        "Installe Studio : https://create.roblox.com/docs/studio/setup puis connecte-toi.",
                        ("tournage",))
    if not pont or not pont.is_file():
        return controle("studio", "Applications", "Roblox Studio", "manque",
                        "Studio installé, pont MCP absent.",
                        "Ouvre Studio (mise à jour auto), puis Assistant → … → Manage MCP Servers → "
                        "active « Enable Studio as MCP server ».", ("tournage",))
    return controle("studio", "Applications", "Roblox Studio", "ok", "Studio et son pont MCP présents")


def obsidian_config():
    if MAC:
        return HOME / "Library/Application Support/obsidian/obsidian.json"
    if WIN:
        return ROAMING / "obsidian/obsidian.json"
    return HOME / ".config/obsidian/obsidian.json"


def check_obsidian():
    if MAC:
        app = premier(["/Applications/Obsidian.app", HOME / "Applications/Obsidian.app"])
    elif WIN:
        app = premier([LOCAL / "Programs/Obsidian/Obsidian.exe", LOCAL / "Obsidian/Obsidian.exe"])
    else:
        app = shutil.which("obsidian")
    coffres = lire_json(obsidian_config()).get("vaults", {})
    ouvert = any(isinstance(v, dict) and meme_dossier(v.get("path", ""), VAULT) for v in coffres.values())
    if ouvert:
        return controle("obsidian", "Applications", "Obsidian + coffre", "ok",
                        "Coffre « Mon studio » enregistré dans Obsidian")
    if app or coffres:
        return controle("obsidian", "Applications", "Obsidian + coffre", "attention",
                        "Obsidian présent, coffre « Mon studio » pas encore ouvert.",
                        "Obsidian → Ouvrir un dossier comme coffre → choisis « Mon studio » dans le kit.")
    return controle("obsidian", "Applications", "Obsidian + coffre", "attention",
                    "Obsidian introuvable (conseillé, pas obligatoire : le coffre est en Markdown).",
                    "Installe Obsidian : https://obsidian.md/download")


def check_coffre():
    if (VAULT / "Accueil.md").is_file():
        return controle("coffre", "Applications", "Dossier Mon studio", "ok", str(VAULT.name))
    return controle("coffre", "Applications", "Dossier Mon studio", "manque", "Pas encore créé.",
                    f"Relance le lanceur, ou {SYS_PY} setup.py installer", ("ecrire",))


# ---------- Connexions MCP ----------

def config_claude():
    base = os.environ.get("CLAUDE_CONFIG_DIR")
    return Path(base) / ".claude.json" if base else HOME / ".claude.json"


def config_app():
    if MAC:
        return HOME / "Library/Application Support/Claude/claude_desktop_config.json"
    if WIN:
        return ROAMING / "Claude/claude_desktop_config.json"
    return HOME / ".config/Claude/claude_desktop_config.json"


def genre(nom, cible):
    texte = (nom + " " + cible).lower()
    if "elevenlabs" in texte:
        return "elevenlabs"
    if "roblox" in texte or "studiomcp" in texte or "mcp.bat" in texte:
        return "roblox"
    return None


def mcp_declares():
    """Serveurs déclarés dans les fichiers de configuration, par genre."""
    vus = {"roblox": [], "elevenlabs": []}

    def ajouter(portee, serveurs):
        if not isinstance(serveurs, dict):
            return
        for nom, spec in serveurs.items():
            if isinstance(spec, dict):
                g = genre(nom, json.dumps(spec))
                if g:
                    vus[g].append({"nom": nom, "portee": portee})

    ajouter("projet (.mcp.json)", lire_json(ROOT / ".mcp.json").get("mcpServers"))
    cfg = lire_json(config_claude())
    ajouter("utilisateur", cfg.get("mcpServers"))
    for dossier, projet in (cfg.get("projects") or {}).items():
        if isinstance(projet, dict) and meme_dossier(dossier, ROOT):
            ajouter("local", projet.get("mcpServers"))
    ajouter("app Claude", lire_json(config_app()).get("mcpServers"))
    return vus


def etat_ligne(texte):
    t = texte.lower()
    if "✓" in texte or "✔" in texte or ("connected" in t and "fail" not in t):
        return "connecte"
    if "auth" in t:
        return "authentification"
    if "pending" in t or "approval" in t or "⏸" in texte:
        return "approbation"
    if "disabled" in t:
        return "desactive"
    if "✗" in texte or "✘" in texte or "fail" in t or "error" in t:
        return "echec"
    return "inconnu"


def mcp_en_direct(cli):
    """Lit « claude mcp list » : {genre: [(nom, état)]}, ou None si impossible."""
    code, sortie = lancer([cli, "mcp", "list"], timeout=120, cwd=str(ROOT))
    if code is None:
        return None
    vus = {"roblox": [], "elevenlabs": []}
    for ligne in sortie.splitlines():
        if " - " not in ligne or ": " not in ligne:
            continue
        tete, etat = ligne.strip().rsplit(" - ", 1)
        nom, _, cible = tete.partition(": ")
        g = genre(nom, cible)
        if g:
            vus[g].append((nom.strip(), etat_ligne(etat)))
    return vus


GESTES_MCP = {
    "roblox": ("Roblox Studio", "tournage",
               "Ouvre Studio → Assistant → … → Manage MCP Servers → active « Enable Studio as MCP server », "
               "puis Quick connect → Claude Code. Ou relance le lanceur : il déclare le pont dans le projet."),
    "elevenlabs": ("ElevenLabs", "voix",
                   f"Dans le terminal du kit : claude mcp add --transport http elevenlabs {ELEVEN_URL} "
                   "puis, dans Claude, /mcp → elevenlabs → Authenticate."),
}


def check_mcp(g, declares, direct):
    titre, etape, geste_absent = GESTES_MCP[g]
    nom = f"MCP {titre}"
    bloque = (etape,)  # Roblox pour le tournage, ElevenLabs pour la voix
    vivants = (direct or {}).get(g, [])
    if vivants:
        etats = [e for _, e in vivants]
        noms = ", ".join(n for n, _ in vivants)
        if "connecte" in etats:
            detail = f"{noms} : connecté"
            if g == "roblox":
                detail += " (Studio doit être ouvert sur ta place pour agir)"
            return controle("mcp_" + g, "Connexions MCP", nom, "ok", detail)
        if "authentification" in etats:  # la voix passe entièrement par ce MCP : rien ne s’enregistre sans compte
            return controle("mcp_" + g, "Connexions MCP", nom, "manque", f"{noms} : connexion au compte à faire",
                            f"Dans Claude, tape /mcp, choisis {vivants[0][0]} puis Authenticate.", bloque)
        if "approbation" in etats:
            return controle("mcp_" + g, "Connexions MCP", nom, "attention", f"{noms} : à approuver",
                            "Au lancement de Claude dans ce dossier, accepte les serveurs du projet (.mcp.json).")
        if "desactive" in etats:
            return controle("mcp_" + g, "Connexions MCP", nom, "manque", f"{noms} : désactivé",
                            f"Dans Claude, tape /mcp et réactive {vivants[0][0]}.", bloque)
        geste = ("Ouvre Roblox Studio, vérifie « Enable Studio as MCP server », puis relance Claude."
                 if g == "roblox" else "Vérifie ta connexion internet puis /mcp → elevenlabs → Reconnect.")
        return controle("mcp_" + g, "Connexions MCP", nom, "manque", f"{noms} : connexion impossible", geste, bloque)
    trouves = declares.get(g, [])
    if trouves:
        ou = ", ".join(sorted({t["portee"] for t in trouves}))
        if all(t["portee"] == "app Claude" for t in trouves):
            geste = ("Déclaré pour l’app Claude : travaille dans l’onglet Code de l’app, ou, pour le terminal, "
                     "importe-le avec claude mcp add-from-claude-desktop.")
        else:
            geste = "Dans Claude, tape /mcp pour voir son état, ou demande « vérifie mes connexions »."
        return controle("mcp_" + g, "Connexions MCP", nom, "inconnu", f"Déclaré ({ou}), état non testé", geste)
    if direct is None:
        return controle("mcp_" + g, "Connexions MCP", nom, "inconnu",
                        "Aucune déclaration dans les fichiers. Un connecteur claude.ai reste possible.",
                        geste_absent)
    detail = "Absent de « claude mcp list »."
    if g == "elevenlabs":
        detail += " Un connecteur claude.ai n’y figure que si Claude Code est connecté à ton compte claude.ai."
    return controle("mcp_" + g, "Connexions MCP", nom, "manque", detail, geste_absent, bloque)


# ---------- Bilan ----------

def bilan(avec_mcp=True):
    cli, origine = trouver_claude()
    direct = mcp_en_direct(cli) if (avec_mcp and cli) else None
    declares = mcp_declares()
    controles = [
        check_python(), check_claude(cli, origine), check_maj(), check_ffmpeg(), check_pillow(), check_whisper(),
        check_disque(), check_studio(), check_obsidian(), check_coffre(),
        check_mcp("roblox", declares, direct), check_mcp("elevenlabs", declares, direct),
    ]
    etapes = {}
    for etape in ETAPES:
        bloquants = [c["nom"] for c in controles if c["etat"] == "manque" and etape in c["bloque"]]
        etapes[etape] = {"pret": not bloquants, "bloque_par": bloquants}
    ordre = {"manque": 0, "attention": 1, "inconnu": 2}
    a_faire = sorted((c for c in controles if c["etat"] in ordre and c["geste"]), key=lambda c: ordre[c["etat"]])
    return {
        "date": datetime.date.today().isoformat(),
        "systeme": f"{platform.system()} {platform.release()} · {platform.machine()}",
        "kit": str(ROOT),
        "claude_cli": cli,
        "mcp_teste": direct is not None,
        "controles": controles,
        "etapes": etapes,
        "prochain_geste": a_faire[0]["geste"] if a_faire else "",
        "complet": not any(c["etat"] == "manque" for c in controles),
    }


def texte(b):
    lignes = [f"Bilan du poste · {b['date']} · {b['systeme']}", ""]
    groupe = None
    for c in b["controles"]:
        if c["groupe"] != groupe:
            groupe = c["groupe"]
            lignes += ["", groupe] if len(lignes) > 2 else [groupe]
        lignes.append(f"  [{MARQUES[c['etat']]}] {c['nom']} · {c['detail']}")
        if c["etat"] != "ok" and c["geste"]:
            lignes.append(f"       → {c['geste']}")
    pret = " · ".join(f"{ETAPES[e]} {'oui' if v['pret'] else 'NON'}" for e, v in b["etapes"].items())
    lignes += ["", "Prêt pour : " + pret]
    if not b["mcp_teste"]:
        lignes.append("Connexions MCP non testées en direct : Claude les vérifie dans la session.")
    if b["prochain_geste"]:
        lignes.append("Prochain geste : " + b["prochain_geste"])
    lignes.append("[OK] prêt  [!!] conseillé  [??] à confirmer dans Claude  [--] bloquant")
    return "\n".join(lignes)


COURT = {"ecrire": "écrire", "voix": "voix", "tournage": "tournage", "montage": "montage"}


def joli(b, flux=None):
    """Bilan pour un humain dans un terminal : sections, symboles et couleurs."""
    flux = flux or sys.stdout
    coul, uni = banniere.couleurs(flux), banniere.unicode(flux)
    sym = ({"ok": "✔", "manque": "✖", "attention": "!", "inconnu": "?"} if uni
           else {"ok": "+", "manque": "x", "attention": "!", "inconnu": "?"})
    fleche, point = ("└▶", "▶") if uni else ("->", ">")
    larg = banniere.largeur()
    col = min(max(len(c["nom"]) for c in b["controles"]), 22) + 2
    sortie = [banniere.teinte(f"  Bilan du poste · {b['date']} · {b['systeme']}", "2", coul)]

    def emballe(txt, retrait, style=None):
        morceaux = textwrap.wrap(txt, width=max(30, larg - retrait - 2)) or [""]
        return [(" " * retrait if i else "") + (banniere.teinte(m, style, coul) if style else m)
                for i, m in enumerate(morceaux)]

    def section(titre):
        sortie.extend(["", banniere.ligne_section(titre, flux)])

    groupe = None
    for c in b["controles"]:
        if c["groupe"] != groupe:
            groupe = c["groupe"]
            section(groupe.upper())
        marque = banniere.teinte(sym[c["etat"]], c["etat"], coul)
        detail = emballe(c["detail"], 5 + col)
        sortie.append(f"  {marque}  {c['nom'].ljust(col)}" + detail[0])
        sortie.extend(detail[1:])
        if c["etat"] != "ok" and c["geste"]:
            geste = emballe(c["geste"], 8, "geste")
            sortie.append("     " + banniere.teinte(fleche, c["etat"], coul) + " " + geste[0])
            sortie.extend(geste[1:])
    section("PRÊT POUR")
    puces = [banniere.teinte(f"{sym['ok' if v['pret'] else 'manque']} {COURT[e]}", "ok" if v["pret"] else "manque", coul)
             for e, v in b["etapes"].items()]
    sortie.append("  " + "    ".join(puces))
    if not b["mcp_teste"]:
        sortie.append(banniere.teinte("  Connexions MCP non testées en direct : Claude les confirme dans la session.",
                                      "2", coul))
    if b["prochain_geste"]:
        section("PROCHAIN GESTE")
        geste = emballe(b["prochain_geste"], 4, "geste")
        sortie.append("  " + banniere.teinte(point, "manque", coul) + " " + geste[0])
        sortie.extend(geste[1:])
    else:
        sortie += ["", "  " + banniere.teinte(f"{sym['ok']} Tout est prêt. Ouvre Claude et donne-lui ton univers.",
                                              "ok", coul)]
    sortie.append("")
    print("\n".join(sortie), file=flux, flush=True)


def markdown(b):
    lignes = [DEBUT, f"*Dernier bilan : {b['date']} · {b['systeme']}. Relancer le lanceur pour l’actualiser.*", "",
              "| Contrôle | État | Détail | Geste |", "|---|---|---|---|"]
    mots = {"ok": "OK", "manque": "**Bloquant**", "attention": "Conseillé", "inconnu": "À confirmer"}
    for c in b["controles"]:
        cellules = [c["nom"], mots[c["etat"]], c["detail"], "" if c["etat"] == "ok" else c["geste"]]
        lignes.append("| " + " | ".join(x.replace("|", "/") for x in cellules) + " |")
    pret = " · ".join(f"{ETAPES[e]} {'✓' if v['pret'] else '✗'}" for e, v in b["etapes"].items())
    lignes += ["", "**Prêt pour** · " + pret, FIN]
    return "\n".join(lignes)


def noter(b):
    note = VAULT / "Setup.md"
    if not note.is_file():
        return False
    contenu = note.read_text(encoding="utf-8")
    bloc = markdown(b)
    if DEBUT in contenu and FIN in contenu:
        avant, reste = contenu.split(DEBUT, 1)
        contenu = avant + bloc + reste.split(FIN, 1)[1]
    else:
        contenu = contenu.rstrip("\n") + "\n\n## Bilan du poste\n\n" + bloc + "\n"
    note.write_text(contenu, encoding="utf-8")
    return True


utf8 = banniere.utf8


def main(argv=None):
    parser = argparse.ArgumentParser(description="Vérifie que ce poste peut produire un short In this town.")
    parser.add_argument("--json", action="store_true", help="sortie lisible par Claude")
    parser.add_argument("--sans-mcp", action="store_true", help="ne pas lancer « claude mcp list »")
    parser.add_argument("--noter", action="store_true", help="écrire le bilan dans Mon studio/Setup.md")
    args = parser.parse_args(argv)
    utf8()
    if not args.json and banniere.humain():
        banniere.logo()
        print("  Vérification du poste" + ("" if args.sans_mcp else " et des connexions MCP") + "…", flush=True)
    b = bilan(avec_mcp=not args.sans_mcp)
    if args.noter:
        b["note_setup"] = noter(b)
    if args.json:
        print(json.dumps(b, ensure_ascii=False, indent=2))
    elif banniere.humain():
        joli(b)
    else:
        print(texte(b))
    return 0 if b["complet"] else 1


if __name__ == "__main__":
    sys.exit(main())
