# Fiche · Pièges déjà rencontrés

| Symptôme | Remède |
|---|---|
| La prise ne montre que le ciel | `Workspace.StreamingEnabled = false`, sauvegarde, refais la prise. |
| L’avatar du créateur est dans le champ | `Players.CharacterAutoLoads = false`. S’il est déjà là, retire-le côté serveur. |
| Une modification du module n’a aucun effet | Cache de `require` : arrête Play, vérifie la source en Edit, relance Play. |
| La prise est plus courte que prévu | Studio coupe vers 30 s ou écrit moins : refais une prise plus courte. |
| Le flash est introuvable | Caméra dans un objet, ou enregistrement lancé trop tard. Dégage la caméra et regarde le début du brut. |
| Le visage est pixelisé au début d’un plan | Texture rechargée après la coupe : contrôle à +0,4 s, puis reprise ciblée. |
| Visage en gros pixels et chemise floue quand l’expression change | `Director` d’avant la 1.5 : il changeait le décalque sur la tête. Mets le moteur à jour (`PY outils/place.py --maj`, Studio fermé). |
| La bouche ne bouge pas | `Lips` pas recopié dans Studio, rig qui ne porte pas le nom du rôle (`Config.roles`), expression sans bouche animée, `DefaultFace` hors de `Faces`, ou place sans les modules `Talk` et `Mouths` : mets le moteur à jour. |
| La bouche bouge sur une pensée ou une voix hors champ | `"bouche": false` sur la ligne du script puis remontage, ou `talk = false` sur l’acteur dans le plan. |
| Un rond de couleur se voit autour de la bouche ou des yeux | La pastille prend la couleur de la tête : tête R6 classique, d’une seule couleur, sans texture ni maquillage peint. Sinon `talk = false`. |
| Couleur de peau ou de vêtement animée pendant un plan : textures floues | Roblox recompose le personnage à chaque image. Garde une teinte fixe dans le plan et change-la à la coupe. |
| Deux corps se traversent pendant un mouvement | Les poses fixes ne suffisent pas. Vérifie la trajectoire, étage les acteurs en profondeur, refais les plans concernés. |
| La voix aiguë grésille | Filtre avant et après le changement de hauteur. |
| Le dernier mot est coupé | Augmente la marge `apres` de la ligne, remonte la voix et mets à jour le timing. |
| Fin d’un cri ou d’un « t » final rognée | Whisper finit les mots criés trop tôt. Écoute chaque coupure, puis augmente `apres` sur ces lignes. |
| Le décor paraît vide ou plat à l’image | Refais [la finition](finition.md) sur ce cadrage : cinq endroits à habiller, trois lumières par visage, des zones claires et sombres. Lance l’audit. |
| Les plans paraissent figés ou mous | `_G.FACI_CAMERA()` mesure ce qui bouge. Donne un mouvement aux plans signalés : `dolly`, `orbit`, `track`… ([caméra](../../../../guides/Camera.md)). |
| Un mouvement de caméra écrit ne se voit pas | Réglage inconnu, `dur` ou `ease` seuls (ils ne font rien bouger), arrivée trop proche du départ, ou `Director` d’avant la 1.5. `_G.FACI_CAMERA()` le signale. |
| Un effet va beaucoup trop vite dans le film | ParticleEmitter, Tween ou script joué en temps réel pendant une prise à 0,25×. Utilise un effet de [VFX.lua](../../../../guides/Effets.md). |
| Un effet demandé n’apparaît pas | Nom de `kind` inconnu (avertissement dans la sortie de Studio), ou place sans le module qui le porte (`VFX`, `PackPlusVFX`) : mets le moteur à jour avec `PY outils/place.py --maj`, Studio fermé. |
| Un effet brûle ou cache le visage | Baisse `bright`, `n` ou `size`, ou vise `part = "Torso"`. |
| Plan sombre ou brûlé juste après un changement de lieu | La lumière met 5 à 6 s à se poser après un grand saut de caméra : un lieu par prise, ou `longHold = 6`. |
| Un décor jugé trop sombre devient brûlé une fois filmé | Tu l’as réglé sur l’image d’arrivée. Pose la caméra, attends 7 s, puis règle. |
| Une capture montre le décor sans ses lampes | `screen_capture` avec une position de caméra en paramètre : place la caméra de Studio, attends quelques secondes, capture sans paramètre. |
| Une lampe reste allumée ou éteinte dans les plans suivants | `Director` d’avant la 1.5. Depuis, chaque plan repart de l’état enregistré dans la place, puis applique `lights` du réglage et du plan. |
| La place reste sombre ou teintée après un aperçu | `_G.FACI_CLEAN()` (ou `D.reset()`) avant de sauvegarder : il remet la lumière, les lampes et les fenêtres de la place. |
| Fenêtres allumées en plein jour | Étiquette `Glow` sur les vitres, et `glow` seulement dans les réglages du soir et de la nuit. |
| Hachures sur une chemise en gros plan | Ombres d’un projecteur proche : coupe `Shadows` sur les lumières d’appoint. Les projecteurs `key` et `rim` n’en ont pas. |
| Chemise blanche grise à contre-jour, dehors | Lumière principale trop faible : `key` vers 1,1 dans le réglage du lieu. |
| Un motif clignote sur un meuble ou un mur | Deux faces de couleurs différentes au même niveau. Décale l’une de 0,05 à 0,07 stud, et regarde une prise à taille réelle : sur une planche réduite, le défaut passe pour un motif. |
| Texte ou objet transparent invisible derrière une vitre | Le matériau `Glass` les cache : SmoothPlastic à 0,75 de transparence. |
| L’horizon est bleu nuit derrière un plan de jour | Grade `day` sur ce lieu. |
| Les visages sont brûlés ou l’image délavée | Ambiant plus sombre, lampes autour de 0,5 avec ombres, Bloom plus bas. |
| La scène de nuit est presque noire | Ajoute les sources du lieu, une contre-lumière et un débouchage faible près des acteurs. Juge sur le gros plan. |
| Un néon ou un fantôme vire au blanc | Transparency vers 0,68, ou Bloom plus bas sur ces plans. |
| Enseigne ou affiche vide sur la première image d’un plan | Le texte d’un SurfaceGui se dessine après la première image : `D.preload()`, `D.warm(...)`, puis `keepStage = true`. |
| Visage gris ou vêtements qui se chargent pendant une prise | Même remède : préchargement, puis prise sans reconstruire la scène. Refais la prise. |
| Un visage sort du cadre ou se cache derrière l’autre | En 9:16, la largeur couvre environ 0,3 fois la distance. Duo de trois quarts, l’un devant l’autre, et `_G.FACI_CHECK`. |
| Un accessoire « tenu » flotte loin de la main | `where = "hand_up"` le fait suivre la main droite. |
| Une boucle d’oreille ou un ras-du-cou est mal placé | Créoles en `HatAccessory`, ras-du-cou séparé en `NeckAccessory`. |
| `screen_capture` renvoie la même image | Cache : décale la caméra de quelques centièmes de stud. En Play, il ne montre pas la caméra du client : passe par une courte prise. |
| Le son semble coupé, vide ou « pauvre » | `PY outils/son.py EP` liste les trous et les plans sans bruitage. Musique sur presque tout le film, fond d’ambiance du lieu, deux à trois bruitages par plan ([montage](montage.md)). |
| La voix d’un personnage change d’une réplique à l’autre | `PY outils/voix.py hauteur EP` montre lesquelles. Une seule indication de jeu par rôle, une prise par rôle, puis une nouvelle prise pour les répliques qui s’écartent ([voix](voix.md)). |
| Une réplique sonne comme un robot | Elle a été étirée ou ramenée à la bonne hauteur par logiciel (`tempo` loin de 1,15, `pitch` posé sur une seule ligne). Retire la correction : autre lecture dans la prise, ou nouvelle prise. |
| Les sous-titres défilent trop vite pour être lus | `"subtitles": "groups"` dans `habillage.json` : deux à quatre mots à la fois, avec la ponctuation. |
| Un défaut vu par le créateur dans le MP4 (corps traversé, caméra bouchée) | La planche du rendu n’a pas été regardée en entier : `PY outils/planche.py EP N`, trois images par plan, avant chaque envoi. |
| `Lighting.Technology` illisible ou impossible à changer | Aucun script, MCP compris, n’y a accès. Le créateur le règle sur Future dans les Properties de Lighting. |
