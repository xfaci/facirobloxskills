# Construire et filmer dans Roblox Studio

## Place, décors et casting

Ouvre `Mon studio/Series/<serie>/Studio/Serie.rbxlx`, créée avec le premier épisode. C’est la place de travail de cette série. Dans Explorer, **ReplicatedStorage → Cinematic** contient **Director**, **Config**, **Faces**, **VFX**, **Timing**, **Shots** et **Backstage**. Le modèle vierge peut être régénéré sous un nouveau nom avec `outils/place.py destination.rbxlx`.

Dans Workspace, construis chaque lieu dans `Decors.<Nom>` en trois passes : les volumes utiles au mouvement, les détails visibles à la caméra, puis la lumière (voir « Habiller et éclairer un décor »). Avant d’écrire les plans, repasse sur chaque lieu : lumières améliorées cadrage par cadrage, 100 à 200 pièces de plus là où la caméra regarde, effets choisis et essayés. Conserve dans la bible une référence pour la couleur, les proportions et la silhouette. Dans **Backstage/Cast**, place tes rigs R6 avec tête classique, jointures Motor6D standard, HumanoidRootPart et décal **Head.face**. Nomme les modèles comme les clés de `actors`. Conserve la texture de repos dans l’attribut **DefaultFace** du modèle. Glisse tes modèles d’accessoires dans **Backstage/Props**, définis leur pivot de prise en main et renseigne le nombre de copies dans `Config.models`. Dans `Faces`, associe chaque expression au contenu Roblox autorisé pour cette place.

Avant de filmer, regarde ensemble le visage de près, la silhouette du groupe et le décor en format portrait. Comme point de départ pour deux rigs R6 de taille standard, laisse environ **4,05 studs** côte à côte ou **1,05 stud** de décalage en profondeur. Revois pendant le mouvement les mains, les cheveux, le contact avec la chaise et les objets au bord du cadre.

## Habiller et éclairer un décor

Le cadre 9:16 est haut et étroit : il montre beaucoup de mur, de plafond et de sol. Un décor qui suffit en paysage paraît vide en portrait.

**Détails.** Le lieu se reconnaît en une seconde : enseigne, plaque, affiches lisibles en SurfaceGui (`PixelsPerStud` 80, `LightInfluence` 1) et un objet signature de l’univers. Mélange trois échelles d’objets : gros meubles, objets moyens (distributeurs, casiers, étagères), petit désordre (canettes, cartons, câbles). Un petit coin de ruelle crédible compte environ 120 pièces. Donne une matière aux grandes surfaces (Concrete, Brick, WoodPlanks, Metal, Fabric) et casse les murs unis par une plinthe, une bande ou des tuyaux. Habille au-dessus des têtes et au sol. Derrière une fenêtre, une porte ou au bout d’une rue, montre une cour, une façade, un horizon. Garde 11,5 studs libres au-dessus des acteurs debout et 4 studs derrière eux pour la caméra, ou un mur amovible (`hide` dans le plan). Écris chaque décor dans un script `Series/<serie>/Studio/decors/<Nom>.luau` pour pouvoir le reconstruire.

**Lumière.** `Lighting.Technology` vaut Future dans les places du kit ; aucun script ne peut le changer, une place plus ancienne se règle dans les Properties de Lighting. Chaque lieu a son réglage dans `Config.sets` (`day`, `indoor`, `sunset`, `night` pour commencer), appelé par `set` dans le plan. À l’intérieur, garde l’ambiant sombre (vers `#34302E`) et laisse les lampes du lieu, ombres actives, éclairer les visages : un tube Neon avec une PointLight (Range 18), une fenêtre avec une SurfaceLight (Brightness 1,5, Range 12, Angle 110). Une lampe de pièce vaut 0,3 à 0,55 de Brightness, un lampadaire 1, un projecteur 1,5 : au-dessus, la scène brûle. Pour un gros plan, une lumière principale de côté, une contre-lumière qui détache les cheveux et un débouchage faible sans ombre. Une scène de nuit reste lisible sur le gros plan. Le Neon opaque vire au blanc avec le Bloom : vers 0,68 de transparence pour un halo. Le grade `day` garde l’horizon clair en extérieur. `lights = {["Decors.Rue.Lampadaire3"] = false}` éteint une lampe dans un plan.

**Ambiances plus riches.** `Config.sets` porte aussi trois extérieurs prêts : `sun` (plein jour), `dusk` (fin d’après-midi) et `moon` (nuit). En plus de `clock`, `bright`, `amb`, `out`, `exposure` et `grade`, un réglage accepte `lat` (direction du soleil : change-le pour éclairer la façade que tu filmes), `shift` (teinte du soleil), `diffuse` et `specular` (lumière du ciel sur les objets), `soft` (douceur des ombres), `rays = {force, étalement}` (rayons du soleil) et `style = "Realistic"` (rendu plus contrasté que `Soft` : choisis-le pour toute la série, pas plan par plan). Un champ absent reprend la valeur de la place.

**Lumière de personnage.** Un réglage qui porte `key = {"#FFEEDC", 0.8}` et `rim = {"#FFC45A", 2.4}` (couleur, force) pose deux projecteurs invisibles à chaque plan : la principale, douce, de côté et un peu au-dessus de ce que la caméra regarde ; la contre-lumière, colorée, derrière, de l’autre côté. Ils suivent la caméra d’un plan à l’autre. Dans un plan, `keylight = {side = 1}` met la principale à droite de la caméra (à gauche par défaut), `key = 1.3` et `rim = 0.5` dosent, `d` règle la distance, `low = true` éclaire par en dessous (peur, révélation) et `keylight = false` coupe les deux. Le réglage `room` de `Config` sert d’exemple. Ces projecteurs n’ont pas d’ombres : sur une chemise, elles dessinent des hachures. Quand ils sont allumés, baisse les lampes de la pièce vers 40 % de leur force. Dehors en plein jour, monte la principale vers 1,1 : à contre-jour, une chemise blanche vire au gris.

**Lampes et fenêtres selon le moment.** `lights = {["Decors.Rue.Lampadaires"] = true}` dans un réglage de `Config.sets` allume ces lampes pour tous les plans qui l’utilisent ; `lights` dans un plan passe par-dessus. Un nombre dose : `0.4` met la lampe à 40 % de sa force. Chaque plan repart de l’état enregistré dans la place, donc une lampe non citée revient toute seule à cet état. Donne l’étiquette `Glow` (CollectionService) aux vitres, ampoules et enseignes : elles passent en Neon dans les réglages qui ont `glow` (`true`, ou une part : `0.34` allume une fenêtre sur trois, toujours les mêmes) et restent telles que tu les as bâties ailleurs. L’attribut `Glow = "#AC643A"` choisit la couleur allumée. Prends une couleur sombre : un Neon clair vire au jaune ou au blanc.

**Juger une lumière.** Après un saut de caméra, Studio met 5 à 6 s à poser la lumière, en Edit aussi : pose la caméra, attends 7 s, puis regarde. Une capture prise avec une position de caméra en paramètre sort sans les lampes : place d’abord la caméra de Studio, attends, puis capture sans paramètre. Pour un univers existant, pars d’une image officielle de la scène, pas d’une description : direction de la lumière, teinte, contraste.

**Contrôle.** Colle [audit_decor.luau](../outils/studio/audit_decor.luau) dans `execute_luau`, puis `return _G.FACI_AUDIT("Decors.<Nom>")` : nombre de pièces, matières, couleurs, lampes et ombres, écritures, hauteur, réglages trop clairs. Traite chaque alerte, relis le lieu (enseigne lisible, aucune grande surface unie, rien de vide derrière une ouverture, une lampe de côté pour chaque visage), puis relance l’audit. Pas besoin de capture d’écran du décor.

## Visages AltiWyre

La place vierge embarque dans **ReplicatedStorage.Cinematic.Faces** les références Roblox des **25 expressions** de notre casting. Le Director les précharge. Pour écrire une réaction, donne par exemple `face = "skeptical"` à l’acteur dans le plan, puis `face = "shocked"` à la révélation. Reviens à son expression de repos sur le plan suivant. La liste complète est dans [Faces.lua](../moteur/Faces.lua).

Pour le casting, utilise une tête R6 classique (`HumanoidDescription.Head = 0` à la création), un Decal de face avant nommé `face` et l’attribut de modèle `DefaultFace` qui contient l’URI de sa texture au repos. Dans Studio, vérifie deux expressions sur un acteur en gros plan et revois la première image après une coupe. Si la tête reste figée, vérifie la tête classique, le décal et les accessoires devant les yeux.

**Changement d’expression net.** Le Director ne pose plus le visage sur la tête de l’acteur, mais sur une copie invisible de la tête, rangée dans `FaciCinematicStage.FacePlates`. Un décalque qui change sur la tête elle-même oblige Roblox à recomposer tout le personnage : visage en gros pixels et chemise floue pendant une seconde de prise. Tu n’as rien à faire. `faces = {{0.8, "shocked"}}` change d’expression à 0,8 s du plan, sans défaut.

**Bouches et clignements.** Les personnages bougent la bouche sur la vraie voix et clignent des yeux. `outils/voix.py monter` écrit `Studio/Lips.lua` à côté de `Timing.lua` : recopie-le dans le ModuleScript `Lips`, comme `Timing`.

- **Qui parle.** Le rig qui porte le nom du rôle (`who` dans `script.json`) parle sur ses lignes. Pour un autre nom, ou plusieurs tenues du même personnage : `roles = {Baker = {"Baker", "BakerApron"}}` dans `Config`. Le narrateur n’a pas de rig : personne ne bouge.
- **Qui se tait.** Une pensée ou une voix hors champ : `"bouche": false` sur la ligne dans `script.json`, puis remonte la voix. Dans un plan, `talk = false` ou `blink = false` sur un acteur coupe l’un ou l’autre : personnage impassible, télépathe, statue, mannequin. `D.TALK = false` coupe tout.
- **Ce qui parle.** 20 des 25 expressions parlent et 14 clignent. `evil`, `nervous`, `sleepy`, `smile_closed` et `wide_nervous` gardent leur bouche : pour une réplique, prends une expression voisine. Le visage de repos (`DefaultFace`) doit être une expression de `Faces`.
- **Comment.** Les bouches et les paupières sont des dessins du kit, peints en mémoire par-dessus le visage du pack, sur une pastille de la couleur de la tête. Rien n’est envoyé sur Roblox et aucune image du pack n’est copiée. Il faut une tête R6 classique d’une seule couleur.
- **À regarder.** Sur un gros plan de chaque personnage qui parle : la bouche bouge sur la bonne personne, se ferme dans les silences, et la pastille ne se voit pas. Une écharpe ou un col haut cache le bas d’une bouche ouverte : monte la caméra ou baisse le col.

Rien ne se colle sur un visage : pas de nez rouge, de joues ou de larmes en 3D, pas de main modelée. Une émotion passe par l’expression, un geste par le vrai bras du rig. Un visage du catalogue posé en accessoire doit avoir la même teinte que le corps : compare la joue et le cou sous une lumière plate, à la taille qu’il aura dans le plan. `SpecialMesh.VertexColor` ne peut que foncer ; un visage plus sombre que le corps se remplace.

Pour parcourir le pack complet, insère **AltiWyre’s Face Pack**, asset **6557969904**, depuis le Creator Store dans ta place d’édition, puis range le modèle dans **ServerStorage.AltiWyreFacePack**. Les images restent hébergées par leur auteur. La notice autorise l’usage personnel et la modification et demande de prendre contact avec l’auteur avant monétisation. [Pack original d’AltiWyre](https://create.roblox.com/store/asset/6557969904/AltiWyres-Face-Pack)

**Mettre à jour le moteur d’une place déjà décorée.** Ferme Studio, puis `PY outils/place.py --maj "Mon studio/Series/<serie>/Studio/Serie.rbxlx"`. L’outil remplace les modules du moteur (`Director`, `VFX`, `Talk`, `Mouths`, `PackPlusVFX`) et ajoute ceux qui manquent. Il ne touche ni à `Config`, `Faces`, `Shots`, `Timing` et `Lips`, ni au casting, ni aux décors, et garde une copie de l’ancienne place à côté. Rouvre la place et lance un Play d’essai avant de tourner.

**Place v1 déjà décorée.** Sauvegarde ta place de travail. En Edit, compare son ModuleScript Faces au fichier du kit. Ajoute les clés absentes en conservant tes expressions personnalisées, règle le décal et DefaultFace sur les rigs déjà créés, puis lance un nouveau Play. Garde ton casting, tes décors et tes plans actuels.

## Décrire les plans

Dans la copie locale de **Shots.lua** de l’épisode, retourne une fonction qui reçoit `D` et renvoie la liste ordonnée des plans. Le premier commence à `t = 0`. La fin du dernier est la durée de **Timing.lua**, exportée par l’outil voix. Le fragment ci-dessous décrit la forme d’un plan à renseigner pour son propre casting.

```lua
return function(D)
    return {
        {
            t = 0,
            set = "default",
            cam = {from = {0, 5, 10}, look = {0, 3, 0}, fov = 42},
            actors = {
                -- NomDuRig = {at = {0, 0, 0}, yaw = 0, pose = "stand"}
            },
        },
        -- Plan suivant : t = D.W(numeroDeLigne, numeroDeMot)
    }
end
```

`set` choisit le réglage de lumière du lieu dans `Config.sets`, `lights` allume ou éteint des lampes, `hide` rend invisibles des pièces du décor pendant le plan. `at` place les pieds, `to` ajoute un déplacement. La caméra avance, tourne, suit un acteur ou penche avec `to`, `dolly`, `orbit`, `track`, `roll`… : [tous les mouvements](Camera.md). Les poses disponibles figurent dans `Director.lua` sous `P.` (stand, walk, run, reach, sit, shrug…). `face` désigne une entrée de Faces. Pour un accessoire, ajoute dans le plan `props = {{kind = "NomModele", actor = "NomDuRig", where = "chest"}}`. Une bulle accepte `bubbles = {{actor = "NomDuRig", text = "…", delay = 0.2}}`. Un effet se demande avec `vfx = {{kind = "aura", actor = "NomDuRig"}}` : [les 21 effets et leurs réglages](Effets.md). Une carte de personnage se règle au montage. Les positions caméra et acteurs sont en studs, les temps en secondes. `D.W(2, 3)` anticipe de 0,04 s le troisième mot de la deuxième réplique.

## Transférer et répéter

Avec le MCP, Claude cible la bonne instance en **Edit**, compare les sources de la place aux copies locales et reporte **Shots.lua**, **Timing.lua** et **Lips.lua** dans les ModuleScripts homonymes. Garde une copie des révisions de série de **Config** et **Faces** dans son dossier Studio. Vérifie les sources par relecture, sauvegarde la place et lance un nouveau Play. Si la place contient une modification plus récente, réconcilie-la avant d’écrire. Roblox met `require` en cache durant une session.

Vérifie **Players.CharacterAutoLoads = false** et **Workspace.StreamingEnabled = false** en Edit. Démarre **Play**, cible le **Client**, puis inspecte le début, le milieu et la fin d’un plan avec `local d = require(game.ReplicatedStorage.Cinematic.Director); d.apply(t)`, où `t` est une seconde du film. Pour les deux gestes qui se croisent, avance aussi par petites fractions entre ces points. Sauvegarde les corrections en Edit.

Le contrôle automatique fait ce tour pour tous les plans, en Edit : colle [controle_plans.luau](../outils/studio/controle_plans.luau) dans `execute_luau`, puis `_G.FACI_PREP()` et `_G.FACI_CHECK(1, 20)`. Il signale une tête hors du cadre 9:16, un visage caché par le décor, un autre acteur ou son propre bras, une caméra dans un objet et un corps dans un meuble ou dans un autre acteur. Passe `{0.1, 0.5, 0.9}` en troisième argument pour les gestes rapides. `_G.FACI_CAMERA()` mesure les mouvements de caméra et signale les plans figés ou répétés. `_G.FACI_JOUE(4, 6)` joue les plans 4 à 6 à vitesse réelle, et `_G.FACI_ESSAI({...}, 2)` un plan libre de 2 s, pour essayer un effet ou une lumière avant d’écrire `Shots`. `_G.FACI_CLEAN()` avant de sauvegarder. En 9:16, un gros plan ne couvre qu’environ 2 studs de large : place ce qui entoure un visage au-dessus de lui, et filme un duo de trois quarts, l’un devant l’autre.

## Enregistrer les prises

0. Dans le client, `return require(game.ReplicatedStorage.Cinematic.Director).preload()` charge une fois toutes les textures et les textes des SurfaceGui, puis montre chaque plan. Avant chaque prise, `D.warm(first, last)` repasse ses plans. Une texture qui arrive pendant la prise la gâche : visage gris, cheveux blancs, enseigne vide sur la première image.
1. Dans le client, `D.takes(3.2, 20.0, 0.25, 4)` propose des plages. Ajoute 2,2 s de départ et 0,5 s de fin au temps retourné. Si un seul plan dépasse la fenêtre, augmente la vitesse de cette prise ou divise le plan dans le découpage.
2. Prépare le viewport paysage proche du 16:9 pour une caméra tournée, ou un viewport portrait avec `rotate=false`. Démarre l’enregistrement vidéo du viewport puis exécute, dans la même fenêtre de prise, `return require(game.ReplicatedStorage.Cinematic.Director).play(2.2, {first=1, last=1, hold=3.2, longHold=4, speed=0.25, rotate=true, keepStage=true})`. Adapte first et last. `keepStage` filme la scène déjà chargée au lieu de la reconstruire. Arrête l’enregistrement avant le `D.warm` de la prise suivante. Garde le noir et le flash au début du brut. Vise au plus 22,5 s de capture. Utilise l’outil MCP vidéo installé ou le mode vidéo de screen_capture. Si l’outil bloque pendant la prise, programme le lancement client avec `task.delay`, conserve le JSON dans `_G.FaciPlan`, puis lis cette variable après l’enregistrement.
3. Copie le MP4 dans **Bruts/Prises**. Dans **prises.json**, ajoute une entrée `{"file":"Bruts/Prises/prise-001.mp4","plan":{...}}` avec **l’objet JSON exact renvoyé par D.play**. Garde les valeurs de vitesse, rotation et préchauffage de cette prise. Monte une seule prise retenue par plan.
4. Vérifie le fichier vidéo : image après le flash, premier et dernier geste, mise au point des visages. Le rendu rejette une prise trop courte, un trou et un plan en double. Pour un remplacement, archive l’ancien manifeste et donne un nouveau nom à la prise.

## Continuité de tournage « In this town »

Garde le décor réutilisable séparé des objets de l’épisode. Pour une rue nocturne, distingue fenêtres, porches et lampadaires pour pouvoir les déclencher indépendamment. Coupe les ombres sur les lumières d’appoint. Ancre le HumanoidRootPart des rigs, garde la respiration au repos et une légère dérive caméra quand le plan s’y prête. Après réglage, montre le groupe, la rue et un gros plan sans texte. Dans le storyboard, vérifie l’indice aux deux apparitions et retrouve le photogramme où le public comprend le twist. Cadre dès le départ pour les cartes et les sous-titres.
