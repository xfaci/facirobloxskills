# Décors de départ

Quatre lieux déjà construits, habillés et éclairés selon les trois passes de [la fiche décor](../.claude/skills/facirobloxskills/fiches/decor.md). Ils servent de base : on les adapte à l’univers de la série au lieu de partir d’une place vide. Ils ne reprennent aucun lieu d’une œuvre existante.

| Fichier | Lieu | Réglage de lumière | Origine | Mur amovible |
|---|---|---|---|---|
| [ruelle_nuit.luau](ruelle_nuit.luau) | Ruelle de nuit : distributeurs, enseigne au néon, escalier de secours, rue et ville au fond | `night` | `0, 0, 0` | aucun (extérieur) |
| [salle_classe.luau](salle_classe.luau) | Salle de classe de jour : tableau, 20 pupitres, fenêtres sur la cour, couloir par la porte | `indoor` | `0, 0, 200` | `Decors.SalleClasse.MurFond` |
| [superette.luau](superette.luau) | Supérette : vitrine sur la rue, rayons, frigos à boissons, caisse | `indoor` | `0, 0, 400` | `Decors.Superette.MurFond` |
| [chambre.luau](chambre.luau) | Chambre au coucher du soleil : lit, bureau, armoire, guirlande, ville par la fenêtre | `sunset` | `0, 0, 600` | `Decors.Chambre.MurFond`, `Decors.Chambre.Plafond` |

Chaque décor fait de 250 à 500 pièces, avec ses propres sources de lumière (ombres actives), ses écritures en SurfaceGui et un fond complet derrière chaque ouverture. Les origines sont espacées de 200 studs : les quatre tiennent dans la même place.

## Utiliser un décor

1. Copie le fichier dans `Series/<slug>/Studio/decors/` et renomme-le d’après le lieu de la série.
2. En haut du fichier, change ce qui doit l’être :
   - `TEXTES` : enseignes, affiches, tableau, plaques. En anglais, comme tout ce qui est écrit à l’image.
   - `COULEURS` : les teintes dominantes et l’accent du lieu.
   - `ORIGINE` : seulement si un autre décor occupe déjà cette zone.
   - `NOM` : le nom du modèle dans `Workspace.Decors`.
3. Dans Studio, en Edit, colle le fichier dans `execute_luau`. Il détruit l’ancienne version du même nom, reconstruit le décor, applique son réglage de lumière pour l’aperçu et renvoie le nombre de pièces, de lumières et d’écritures, puis les trois vues caméra (`large`, `moyen`, `gros_plan`) en coordonnées absolues.
4. Ajoute les objets signature de l’univers (passe 2), puis lance l’audit et les trois captures (contrôle de la fiche décor).
5. Dans les plans, appelle le réglage avec `set = "night"` (ou `indoor`, `sunset`) et cache le mur amovible avec `hide` quand la caméra recule.

Le réglage de lumière vient de `Config.sets` dans la place. Une place créée avant la v1.2 n’a peut-être pas `indoor` ni `sunset` : le script le signale, et il faut alors ajouter l’entrée depuis [moteur/Config.lua](../moteur/Config.lua). `Lighting.Technology` doit valoir Future pour que les lampes fassent des ombres.

## Écrire un nouveau décor de départ

Pars d’un des quatre fichiers : garde l’en-tête (lieu, `set =`, origine, mur amovible, `VUES`, ce qu’il faut adapter), le bloc d’outils communs et le bloc de construction final. Le test `tests/depot.py` vérifie que chaque décor est listé ici et contient `Decors`, `set =` et `VUES`. `selene` relit le Luau à chaque pull request.
