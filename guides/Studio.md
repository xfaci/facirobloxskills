# Construire et filmer dans Roblox Studio

## Place, décors et casting

Ouvre `Mon studio/Series/<serie>/Studio/Serie.rbxlx`, créée avec le premier épisode. C’est la place de travail de cette série. Dans Explorer, **ReplicatedStorage → Cinematic** contient **Director**, **Config**, **Faces**, **Timing**, **Shots** et **Backstage**. Le modèle vierge peut être régénéré sous un nouveau nom avec `outils/place.py destination.rbxlx`.

Dans Workspace, construis les volumes utiles au mouvement puis ajoute les détails visibles à la caméra. Conserve dans la bible une référence pour la couleur, les proportions et la silhouette. Dans **Backstage/Cast**, place tes rigs R6 avec tête classique, jointures Motor6D standard, HumanoidRootPart et décal **Head.face**. Nomme les modèles comme les clés de `actors`. Conserve la texture de repos dans l’attribut **DefaultFace** du modèle. Glisse tes modèles d’accessoires dans **Backstage/Props**, définis leur pivot de prise en main et renseigne le nombre de copies dans `Config.models`. Dans `Faces`, associe chaque expression au contenu Roblox autorisé pour cette place.

Avant de filmer, regarde ensemble le visage de près, la silhouette du groupe et le décor en format portrait. Comme point de départ pour deux rigs R6 de taille standard, laisse environ **4,05 studs** côte à côte ou **1,05 stud** de décalage en profondeur. Revois pendant le mouvement les mains, les cheveux, le contact avec la chaise et les objets au bord du cadre.

## Visages AltiWyre

La place vierge embarque dans **ReplicatedStorage.Cinematic.Faces** les références Roblox des **25 expressions** de notre casting. Le Director les précharge. Pour écrire une réaction, donne par exemple `face = "skeptical"` à l’acteur dans le plan, puis `face = "shocked"` à la révélation. Reviens à son expression de repos sur le plan suivant. La liste complète est dans [Faces.lua](../moteur/Faces.lua).

Pour le casting, utilise une tête R6 classique (`HumanoidDescription.Head = 0` à la création), un Decal de face avant nommé `face` et l’attribut de modèle `DefaultFace` qui contient l’URI de sa texture au repos. Dans Studio, vérifie deux expressions sur un acteur en gros plan et revois la première image après une coupe. Si la tête reste figée, vérifie la tête classique, le décal et les accessoires devant les yeux.

Pour parcourir le pack complet, insère **AltiWyre’s Face Pack**, asset **6557969904**, depuis le Creator Store dans ta place d’édition, puis range le modèle dans **ServerStorage.AltiWyreFacePack**. Les images restent hébergées par leur auteur. La notice autorise l’usage personnel et la modification et demande de prendre contact avec l’auteur avant monétisation. [Pack original d’AltiWyre](https://create.roblox.com/store/asset/6557969904/AltiWyres-Face-Pack)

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

`at` place les pieds, `to` ajoute un déplacement. La caméra accepte `to`, `lookTo`, `fov` et `still`. Les poses disponibles figurent dans `Director.lua` sous `P.` (stand, walk, run, reach, sit, shrug…). `face` désigne une entrée de Faces. Pour un accessoire, ajoute dans le plan `props = {{kind = "NomModele", actor = "NomDuRig", where = "chest"}}`. Une bulle accepte `bubbles = {{actor = "NomDuRig", text = "…", delay = 0.2}}`. Une carte de personnage se règle au montage. Les positions caméra et acteurs sont en studs, les temps en secondes. `D.W(2, 3)` anticipe de 0,04 s le troisième mot de la deuxième réplique.

## Transférer et répéter

Avec le MCP, Claude cible la bonne instance en **Edit**, compare les sources de la place aux copies locales et reporte **Shots.lua** et **Timing.lua** dans les ModuleScripts homonymes. Garde une copie des révisions de série de **Config** et **Faces** dans son dossier Studio. Vérifie les sources par relecture, sauvegarde la place et lance un nouveau Play. Si la place contient une modification plus récente, réconcilie-la avant d’écrire. Roblox met `require` en cache durant une session.

Vérifie **Players.CharacterAutoLoads = false** et **Workspace.StreamingEnabled = false** en Edit. Démarre **Play**, cible le **Client**, puis inspecte le début, le milieu et la fin d’un plan avec `local d = require(game.ReplicatedStorage.Cinematic.Director); d.apply(t)`, où `t` est une seconde du film. Pour les deux gestes qui se croisent, avance aussi par petites fractions entre ces points. Sauvegarde les corrections en Edit.

## Enregistrer les prises

1. Dans le client, `D.takes(3.2, 20.0, 0.25, 4)` propose des plages. Ajoute 2,2 s de départ et 0,5 s de fin au temps retourné. Si un seul plan dépasse la fenêtre, augmente la vitesse de cette prise ou divise le plan dans le découpage.
2. Prépare le viewport paysage proche du 16:9 pour une caméra tournée, ou un viewport portrait avec `rotate=false`. Démarre l’enregistrement vidéo du viewport puis exécute, dans la même fenêtre de prise, `return require(game.ReplicatedStorage.Cinematic.Director).play(2.2, {first=1, last=1, hold=3.2, longHold=4, speed=0.25, rotate=true})`. Adapte first et last. Garde le noir et le flash au début du brut. Vise au plus 22,5 s de capture. Utilise l’outil MCP vidéo installé ou le mode vidéo de screen_capture. Si l’outil bloque pendant la prise, programme le lancement client avec `task.delay`, conserve le JSON dans `_G.FaciPlan`, puis lis cette variable après l’enregistrement.
3. Copie le MP4 dans **Bruts/Prises**. Dans **prises.json**, ajoute une entrée `{"file":"Bruts/Prises/prise-001.mp4","plan":{...}}` avec **l’objet JSON exact renvoyé par D.play**. Garde les valeurs de vitesse, rotation et préchauffage de cette prise. Monte une seule prise retenue par plan.
4. Vérifie le fichier vidéo : image après le flash, premier et dernier geste, mise au point des visages. Le rendu rejette une prise trop courte, un trou et un plan en double. Pour un remplacement, archive l’ancien manifeste et donne un nouveau nom à la prise.

## Continuité de tournage « In this town »

Garde le décor réutilisable séparé des objets de l’épisode. Pour une rue nocturne, distingue fenêtres, porches et lampadaires pour pouvoir les déclencher indépendamment. Coupe les ombres sur les lumières d’appoint. Ancre le HumanoidRootPart des rigs, garde la respiration au repos et une légère dérive caméra quand le plan s’y prête. Après réglage, montre le groupe, la rue et un gros plan sans texte. Dans le storyboard, vérifie l’indice aux deux apparitions et retrouve le photogramme où le public comprend le twist. Cadre dès le départ pour les cartes et les sous-titres.
