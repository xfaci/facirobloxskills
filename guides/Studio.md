# Construire et filmer dans Roblox Studio

## Place, décors et casting

Ouvre `Mon studio/Series/<serie>/Studio/Serie.rbxlx`, créée avec le premier épisode. C’est la place de travail de cette série. Dans Explorer, **ReplicatedStorage → Cinematic** contient **Director**, **Config**, **Faces**, **Timing**, **Shots** et **Backstage**. Le modèle vierge peut être régénéré sous un nouveau nom avec `outils/place.py destination.rbxlx`.

Dans Workspace, construis les volumes utiles au mouvement puis ajoute les détails visibles à la caméra. Conserve dans la bible une référence pour la couleur, les proportions et la silhouette. Dans **Backstage/Cast**, place tes rigs R6 avec tête classique, jointures Motor6D standard, HumanoidRootPart et décal **Head.face**. Nomme les modèles comme les clés de `actors`. Conserve la texture de repos dans l’attribut **DefaultFace** du modèle. Glisse tes modèles d’accessoires dans **Backstage/Props**, définis leur pivot de prise en main et renseigne le nombre de copies dans `Config.models`. Dans `Faces`, associe chaque expression au contenu Roblox autorisé pour cette place.

Avant de filmer, regarde ensemble le visage de près, la silhouette du groupe et le décor en format portrait. Comme point de départ pour deux rigs R6 de taille standard, laisse environ **4,05 studs** côte à côte ou **1,05 stud** de décalage en profondeur. Revois pendant le mouvement les mains, les cheveux, le contact avec la chaise et les objets au bord du cadre.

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
