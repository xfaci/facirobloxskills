"""Build the empty local Studio place from the readable engine sources, or bring the engine of a series' place up to date.

  python outils/place.py NOUVELLE.rbxlx                crée une place vide
  python outils/place.py --maj CHEMIN/Serie.rbxlx      met à jour le moteur d’une place existante (Studio fermé)
"""
import datetime
import shutil
import tempfile
from pathlib import Path
import xml.etree.ElementTree as ET

import banniere

ROOT = Path(__file__).resolve().parents[1]


def item(parent, kind, name):
    node = ET.SubElement(parent, "Item", {"class": kind})
    properties = ET.SubElement(node, "Properties")
    ET.SubElement(properties, "string", name="Name").text = name
    return node


def write_place(path):
    tree = ET.Element("roblox", version="4")
    space = item(tree, "Workspace", "Workspace")
    ET.SubElement(space.find("Properties"), "bool", name="StreamingEnabled").text = "false"
    lighting = item(tree, "Lighting", "Lighting")
    # Future : les lampes du décor projettent des ombres. Aucun script ne peut changer ce réglage ensuite.
    ET.SubElement(lighting.find("Properties"), "token", name="Technology").text = "4"
    players = item(tree, "Players", "Players")
    ET.SubElement(players.find("Properties"), "bool", name="CharacterAutoLoads").text = "false"
    storage = item(tree, "ReplicatedStorage", "ReplicatedStorage")
    cinema = item(storage, "Folder", "Cinematic")
    backstage = item(cinema, "Folder", "Backstage")
    for folder in ("Cast", "Props"):
        item(backstage, "Folder", folder)
    for source in sorted((ROOT / "moteur").glob("*.lua")):
        mod = item(cinema, "ModuleScript", source.stem)
        ET.SubElement(mod.find("Properties"), "ProtectedString", name="Source").text = source.read_text(encoding="utf-8")
    with path.open("xb") as file:
        ET.ElementTree(tree).write(file, encoding="utf-8", xml_declaration=True)


# Ce que chaque série règle elle-même : jamais remplacé par une mise à jour, seulement ajouté s’il manque.
A_TOI = {"Config", "Faces", "Shots", "Timing", "Lips"}


def update_place(path, dossier="Cinematic"):
    """Remplace les modules du moteur dans une place .rbxlx et ajoute ceux qui manquent. Renvoie (remplacés, ajoutés, sauvegarde)."""
    path = Path(path)
    if path.suffix.lower() != ".rbxlx":
        raise ValueError("Il faut une place .rbxlx (le format texte des places du kit).")
    if Path(str(path) + ".lock").exists():
        raise ValueError("Cette place est ouverte dans Studio : ferme Studio, puis relance.")
    for prefixe, uri in (("xmime", "http://www.w3.org/2005/05/xmlmime"), ("xsi", "http://www.w3.org/2001/XMLSchema-instance")):
        ET.register_namespace(prefixe, uri)
    tree = ET.parse(path)

    def nom(node):
        return node.findtext("Properties/string[@name='Name']")

    cinema = [f for rs in tree.getroot().findall("Item[@class='ReplicatedStorage']")
              for f in rs.findall("Item[@class='Folder']") if nom(f) == dossier]
    if len(cinema) != 1:
        raise ValueError(f"ReplicatedStorage.{dossier} introuvable dans cette place : ce n’est pas une place du kit.")
    cinema = cinema[0]
    avant = sum(1 for _ in tree.getroot().iter("Item"))
    modules = {nom(m): m for m in cinema.findall("Item[@class='ModuleScript']")}
    remplaces, ajoutes = [], []
    for source in sorted((ROOT / "moteur").glob("*.lua")):
        texte = source.read_text(encoding="utf-8")
        mod = modules.get(source.stem)
        if mod is None:
            mod = item(cinema, "ModuleScript", source.stem)
            ET.SubElement(mod.find("Properties"), "ProtectedString", name="Source").text = texte
            ajoutes.append(source.stem)
        elif source.stem not in A_TOI:
            champ = mod.find("Properties/ProtectedString[@name='Source']")
            if champ is None:
                champ = ET.SubElement(mod.find("Properties"), "ProtectedString", name="Source")
            if champ.text != texte:
                champ.text = texte
                remplaces.append(source.stem)
    if not remplaces and not ajoutes:
        return remplaces, ajoutes, None
    assert sum(1 for _ in tree.getroot().iter("Item")) == avant + len(ajoutes)
    sauvegarde = path.with_name(f"{path.stem}.avant-maj-{datetime.datetime.now():%Y%m%d-%H%M%S}{path.suffix}")
    shutil.copy2(path, sauvegarde)
    with tempfile.NamedTemporaryFile("wb", dir=path.parent, suffix=".tmp", delete=False) as file:
        ET.ElementTree(tree.getroot()).write(file, encoding="utf-8", xml_declaration=True)
        tmp = Path(file.name)
    ET.parse(tmp)  # le fichier écrit se relit
    tmp.replace(path)
    return remplaces, ajoutes, sauvegarde


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="Crée une nouvelle place vide depuis les modules du kit, ou met à jour le moteur d’une place.")
    parser.add_argument("destination", type=Path)
    parser.add_argument("--maj", action="store_true", help="mettre à jour le moteur de cette place (Studio fermé) : une copie de l’ancienne est gardée à côté")
    args = parser.parse_args()
    banniere.utf8()
    if args.maj:
        banniere.entete("STUDIO", "moteur à jour")
        try:
            remplaces, ajoutes, sauvegarde = update_place(args.destination)
        except (ValueError, ET.ParseError, OSError) as erreur:
            raise SystemExit(f"Mise à jour impossible : {erreur}")
        if sauvegarde is None:
            print("Le moteur de cette place est déjà à jour.")
        else:
            print(f"Remplacés : {', '.join(remplaces) or 'aucun'} · ajoutés : {', '.join(ajoutes) or 'aucun'}.")
            print(f"Tes réglages ({', '.join(sorted(A_TOI))}), ton casting et tes décors n’ont pas bougé.")
            print(f"L’ancienne place est gardée ici : {sauvegarde}")
    else:
        banniere.entete("STUDIO", "nouvelle place")
        write_place(args.destination)
