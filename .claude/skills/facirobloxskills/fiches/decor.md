# Fiche · Casting et décor

Cette fiche bâtit le lieu et pose sa lumière de base. [La finition](finition.md) repasse ensuite dessus : lumières améliorées, détails ajoutés, effets préparés. **Le créateur ne voit le décor qu’après elle.**

## Casting

Pour chaque personnage, compare deux ou trois tenues du catalogue sur une planche, puis teste la gagnante sur le rig à côté de ses partenaires. Rig R6, tête classique, décal `face`, attribut `DefaultFace` ([Studio](../../../../guides/Studio.md#visages-altiwyre)). Créoles en `HatAccessory`, ras-du-cou séparé en `NeckAccessory`. Vérifie la peau, le col et les cheveux sous la lumière du décor.

- **Référence** : pour un personnage qui existe déjà, compare-le côte à côte à une image officielle, jamais à une description écrite. Cherche d’abord le catalogue avec le nom du personnage et de l’œuvre.
- **Visage** : l’expression de repos est une de celles de `Faces`, pour que la bouche puisse suivre la voix. Rien ne se colle dessus (nez, joues, larmes en 3D). Un visage du catalogue posé en accessoire a la même teinte que le corps, vue à la taille du plan.
- **Qui parle** : le rig porte le nom du rôle de `script.json`, ou `Config.roles` fait le lien.

**⏸ Montre le groupe et un gros plan.**

## Avant de bâtir

Relis dans la bible ce que la caméra doit lire dans le lieu et liste les plans du script qui s’y passent, avec leur cadrage. Range le décor dans `Workspace.Decors.<Nom>` et écris-le aussi dans `Series/<slug>/Studio/decors/<Nom>.luau`, pour pouvoir le reconstruire. Note-le dans la section « Décors » de la bible.

## Passe 1 · Les volumes

Sol, murs, meubles que les acteurs touchent, accessoires que les mains atteignent.
- Au moins 11,5 studs libres au-dessus d’un acteur debout et 4 studs derrière les acteurs pour reculer la caméra. Sinon, un mur amovible : `hide = {"Decors.Classe.MurFond"}` dans le plan le rend invisible.
- Avant de bâtir, liste les pièces de la zone avec `workspace:GetPartBoundsInBox` : aucun décor voisin ne doit dépasser dans le nouveau.

## Passe 2 · Les détails, là où la caméra regarde

Le cadre 9:16 est haut et étroit : il montre beaucoup de mur, de plafond et de sol.
- **Le lieu se reconnaît en une seconde, sans le son** : enseigne, plaque, logo, affiches, écritures lisibles (SurfaceGui, `PixelsPerStud` 80, `LightInfluence` 1), et au moins un objet signature de l’univers tiré de la bible.
- **Trois échelles d’objets** : gros meubles ; objets moyens (distributeurs, casiers, climatiseurs, poubelles, étagères) ; petit désordre (canettes, cartons, papiers, câbles, bouteilles). Un petit coin de ruelle crédible compte déjà environ 120 pièces.
- **Matières et teintes** : aucune grande surface en Plastic ou SmoothPlastic uni. Concrete, Brick, WoodPlanks, Metal, DiamondPlate, Fabric, Glass. Casse un mur uni avec une plinthe, une bande de couleur, des taches, des tuyaux.
- **La verticale** : plafond, néons, câbles, gaines, enseignes et affiches au-dessus des têtes ; au sol, marquages, tapis, flaques, grilles.
- **Jamais de vide** derrière une fenêtre, une porte ou au bout d’une rue : une cour, une façade, des immeubles, des collines. En extérieur, l’horizon est complet et le sol ne s’arrête pas dans le cadre.
- **La profondeur** : dans les plans larges, un objet proche de la caméra au premier plan, les acteurs au milieu, un fond détaillé.
- Pour un objet complexe (véhicule, statue, machine), cherche un modèle du Creator Store (`search_asset`, puis `insert_asset`) et supprime tous les scripts qu’il contient, ou génère-le (`generate_mesh`). Note sa source dans la bible.

## Passe 3 · La lumière

Le lieu est éclairé par ses propres sources, pas par l’ambiant.
- `Lighting.Technology` doit valoir **Future**, sinon les lampes ne font pas d’ombres. Les places créées par le kit l’ont déjà. Aucun script ne peut le lire ni le changer : dans une place plus ancienne, demande au créateur de le régler dans les Properties de Lighting.
- Un réglage par lieu dans `Config.sets`, appelé par `set = "…"` dans chaque plan. Dehors, pars de `sun`, `dusk` ou `moon` et tourne le soleil avec `lat` vers la façade filmée ; dedans, de `indoor` ou de `room`, qui porte une lumière de personnage ([tous les champs](../../../../guides/Studio.md)). Le Director crée ColorCorrection, Bloom, Atmosphere et SunRays s’ils manquent.
- **Intérieur** : ambiant sombre (vers `#34302E`), ce sont les lampes, ombres actives, qui dessinent les visages. Des plafonniers à Brightness 1,5 brûlaient tout un gymnase ; 0,45 suffisait.
- **Chaque source visible est une vraie source** : un tube Neon avec une PointLight (Range 18, Shadows, Brightness 0,3 à 0,55 dans une pièce, 1 dehors la nuit), une fenêtre avec une SurfaceLight (Brightness 1,5, Range 12, Angle 110), un lampadaire avec une SpotLight vers le sol.
- **Les visages des gros plans** : une lumière principale de côté, une contre-lumière derrière l’acteur qui détache ses cheveux du fond, et un débouchage faible (PointLight sans ombre) si l’autre moitié du visage tombe dans le noir. La nuit, l’image reste lisible : une ruelle presque noire a dû être rééclairée.
- **La couleur** : une teinte dominante par lieu et un accent (néon, écran, couchant). Un contraste chaud et froid entre l’intérieur et l’extérieur.
- **Le Neon** : opaque, il vire au blanc avec le Bloom et déborde sur les bords du cadre. Pour un halo ou un fantôme, Transparency vers 0,68.
- **Le jour en extérieur** : grade `day`. Une atmosphère au decay sombre noircit l’horizon des plans de jour.
- **Un lieu, plusieurs moments** : range les lampes par famille (`Decors.Rue.Lampadaires`, `…Porches`) et enregistre-les dans l’état du jour. `lights = {["Decors.Rue.Lampadaires"] = true}` dans le réglage de nuit les allume pour tous ses plans ; `lights` dans un plan passe par-dessus, et un nombre dose (`0.4`). Donne l’étiquette `Glow` aux vitres, ampoules et enseignes : elles ne s’allument que dans les réglages qui ont `glow`. Plus de fenêtres allumées en plein jour.

## Le contrôle

Pas de capture d’écran du décor : l’audit et la relecture suffisent. Le créateur regarde le lieu lui-même dans Studio.

1. Colle `outils/studio/audit_decor.luau` dans `execute_luau`, puis `return _G.FACI_AUDIT("Decors.<Nom>")`. Traite chaque alerte, ou dis au créateur pourquoi tu la gardes.
2. Relis le décor d’après ce que tu as construit et la liste des plans : le lieu se reconnaît-il sans le son (enseigne, écritures, objet signature) ? Une grande surface reste-t-elle unie ? Y a-t-il du vide derrière une fenêtre, une porte ou au-dessus des têtes ? Chaque cadrage prévu a-t-il une lampe de côté pour le visage et une contre-lumière, ou un réglage avec `key` et `rim` ? Deux faces de couleurs différentes posées exactement au même niveau clignotent à l’image : décale l’une de 0,05 stud. Y a-t-il un accent de couleur ? Corrige, puis relance l’audit.
3. Enchaîne sur [la finition](finition.md) sans t’arrêter : c’est elle qui présente le lieu au créateur.
