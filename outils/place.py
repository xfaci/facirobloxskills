"""Build the empty local Studio place from the readable engine sources."""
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


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser(description="Crée une nouvelle place vide depuis les modules du kit.")
    parser.add_argument("destination", type=Path)
    destination = parser.parse_args().destination
    banniere.utf8()
    banniere.entete("STUDIO", "nouvelle place")
    write_place(destination)
