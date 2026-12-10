# Fiche · Casting, décor et lumière

Les amis qui ont testé la v1.1 ont tous dû repasser leurs décors pour les détails et la lumière. **Ce que tu montres au créateur est déjà cette deuxième passe** : construis, audite, capture, corrige, puis montre.

## Casting

Pour chaque personnage, compare deux ou trois tenues du catalogue sur une planche, puis teste la gagnante sur le rig à côté de ses partenaires. Rig R6, tête classique, décal `face`, attribut `DefaultFace` ([Studio](../../../../guides/Studio.md#visages-altiwyre)). Créoles en `HatAccessory`, ras-du-cou séparé en `NeckAccessory`. Vérifie la peau, le col et les cheveux sous la lumière du décor. **⏸ Montre le groupe et un gros plan.**

## Partir d’un décor du kit

Le dossier `decors/` contient des lieux déjà habillés et éclairés ([liste](../../../../decors/README.md)) : ruelle de nuit, salle de classe, supérette, chambre. Pour un lieu proche de l’un d’eux :

1. Lis l’en-tête du fichier : réglage de lumière (`set`), origine, vues caméra (`VUES`) et ce qu’il faut adapter.
2. Copie-le dans `Series/<slug>/Studio/decors/<Nom>.luau`. Change `ORIGINE` si un autre décor occupe déjà la zone, puis remplace enseignes, affiches, couleurs et objets par ceux de l’univers, d’après la bible.
3. Colle-le dans `execute_luau`, en Edit : il reconstruit `Workspace.Decors.<Nom>` et renvoie un résumé. Ajoute son réglage à `Config.sets` s’il manque.
4. Fais ensuite les trois passes comme pour un décor neuf. Un décor de départ est une base, pas un décor fini.

Sinon, construis le lieu toi-même : range-le dans `Workspace.Decors.<Nom>` et écris-le aussi dans `Series/<slug>/Studio/decors/<Nom>.luau` pour pouvoir le reconstruire. Dans les deux cas, note-le dans la section « Décors » de la bible. Avant de bâtir, relis ce que la caméra doit lire dans le lieu et liste les plans du script qui s’y passent, avec leur cadrage.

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
- Un réglage par lieu dans `Config.sets` (`clock`, `bright`, `amb`, `out`, `grade`), appelé par `set = "…"` dans chaque plan. Pars de `day`, `indoor`, `sunset` ou `night`. Le Director crée ColorCorrection, Bloom et Atmosphere s’ils manquent.
- **Intérieur** : ambiant sombre (vers `#34302E`), ce sont les lampes, ombres actives, qui dessinent les visages. Des plafonniers à Brightness 1,5 brûlaient tout un gymnase ; 0,45 suffisait.
- **Chaque source visible est une vraie source** : un tube Neon avec une PointLight (Range 18, Brightness 1,1, Shadows), une fenêtre avec une SurfaceLight (Brightness 1,6, Range 12, Angle 110), un lampadaire avec une SpotLight vers le sol.
- **Les visages des gros plans** : une lumière principale de côté, une contre-lumière derrière l’acteur qui détache ses cheveux du fond, et un débouchage faible (PointLight sans ombre) si l’autre moitié du visage tombe dans le noir. La nuit, l’image reste lisible : une ruelle presque noire a dû être rééclairée.
- **La couleur** : une teinte dominante par lieu et un accent (néon, écran, couchant). Un contraste chaud et froid entre l’intérieur et l’extérieur.
- **Le Neon** : opaque, il vire au blanc avec le Bloom et déborde sur les bords du cadre. Pour un halo ou un fantôme, Transparency vers 0,68.
- **Le jour en extérieur** : grade `day`. Une atmosphère au decay sombre noircit l’horizon des plans de jour.
- Allume ou éteins une lampe plan par plan : `lights = {["Decors.Rue.Lampadaire3"] = false}`.

## Le contrôle, avant de montrer

1. Colle `outils/studio/audit_decor.luau` dans `execute_luau`, puis `return _G.FACI_AUDIT("Decors.<Nom>")`. Traite chaque alerte, ou dis au créateur pourquoi tu la gardes.
2. Capture un plan large, un plan moyen et un gros plan du lieu. Avant les plans de l’épisode, place la caméra sur les `VUES` du décor de départ. Ensuite, avec `outils/studio/controle_plans.luau` : `_G.FACI_PREP()`, puis `_G.FACI_D.apply(t)` à un instant de chaque cadrage, et `screen_capture`. Le cadre 9:16 est la bande verticale centrale de la capture, large de 9/16 de sa hauteur : juge seulement cette bande. `_G.FACI_CLEAN()` à la fin.
3. Juge chaque capture : le lieu se reconnaît-il sans le son ? Une surface uniforme couvre-t-elle plus d’un quart du cadre ? Voit-on du vide derrière une fenêtre ou en haut du cadre ? Le visage est-il lisible, avec une ombre d’un côté ? Y a-t-il un accent de couleur ? Corrige, puis recapture.
4. Une capture identique à la précédente vient du cache de `screen_capture` : décale la caméra de quelques centièmes de stud. Des cheveux blancs ou un acteur gris en Edit : les textures ne sont pas chargées, refais la capture avant de corriger quoi que ce soit.
5. **⏸ Montre les trois captures repassées** et dis ce que la deuxième passe a changé.
