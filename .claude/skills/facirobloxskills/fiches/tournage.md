# Fiche · Plans et prises

Le détail des commandes est dans [le guide Studio](../../../../guides/Studio.md).

## Une caméra qui bouge

Un épisode dont les plans sont posés comme des photos paraît mou, même avec un bon montage. Décide du mouvement **en même temps** que le cadrage, avec [le guide de la caméra](../../../../guides/Camera.md).

1. **Écris une ligne par plan avant le code** : taille (large, moyen, gros), angle (hauteur des yeux, contre-plongée, plongée), mouvement, et le mot qui le déclenche. Garde-la en commentaire au-dessus du plan.
2. **Le rythme** : au moins deux plans sur trois bougent, jamais plus de deux plans fixes d’affilée, jamais deux fois de suite la même taille et le même angle.
3. **Chaque mouvement raconte** : avancée rapide sur une réaction, avancée lente sur une tension, `track` sur une course, `orbit` sur une révélation, filé entre deux personnages, vertige sur le twist. Un plan fixe se justifie : gag pince-sans-rire, silence, visage neutre.
4. **Mesure** : `_G.FACI_CAMERA()` après `_G.FACI_PREP()`. Corrige les plans signalés, ou dis au créateur pourquoi tu les gardes.

## Plans

`Studio/Shots.lua` avec `D.W(ligne, mot)`, et `Studio/Timing.lua` et `Studio/Lips.lua` produits par le montage voix. Recopie les trois en Edit dans les ModuleScripts, sauvegarde, puis lance un nouveau Play : Roblox garde les modules en cache.

- Laisse au moins 4,05 studs entre deux acteurs côte à côte, ou 1,05 stud en profondeur.
- En 9:16, la largeur du cadre vaut environ 0,3 fois la distance : un gros plan ne couvre qu’environ 2 studs. Ce qui entoure un visage va au-dessus de lui, pas à côté. Un duo se filme de trois quarts, l’un devant l’autre.
- Un accessoire tenu en l’air : `where = "hand_up"` le fait suivre la main droite.
- **Visages** : une expression par plan (`face`), ou plusieurs dans le plan (`faces = {{0.8, "shocked"}}`). La bouche suit la voix et les yeux clignent tout seuls ([guide](../../../../guides/Studio.md#visages-altiwyre)). `talk = false` sur l’acteur qui pense ou qu’on entend sans le voir parler, `blink = false` sur une statue ou un regard fixe voulu. Pour une réplique, évite `evil`, `nervous`, `sleepy`, `smile_closed` et `wide_nervous` : leur bouche ne bouge pas.
- **Lumière du plan** : `keylight = {side = 1}` choisit le côté de la lumière principale, `keylight = false` la coupe ([finition](finition.md)).
- **Effets** : reprends le tableau « Effets » de `Episode.md`, préparé à [la finition](finition.md), dans le champ `vfx` de chaque plan ([réglages](../../../../guides/Effets.md)). Le contrôle automatique ne les voit pas : vérifie toi-même qu’aucun ne couvre un visage.
- **Contrôle automatique.** Colle `outils/studio/controle_plans.luau` dans `execute_luau`, puis `_G.FACI_PREP()` et `_G.FACI_CHECK(1, N)` jusqu’à « propre ». Passe `{0.1, 0.5, 0.9}` en troisième argument pour les gestes rapides. `_G.FACI_CLEAN()` avant de sauvegarder.
- **Relecture.** Relis ensuite toi-même chaque plan au début, au milieu et à la fin : bras devant un visage, caméra dans un corps, chute cachée par un meuble, acteur dans une table. Sur un gros plan de chaque personnage qui parle, joue la réplique (`_G.FACI_JOUE`) : la bonne bouche bouge, et rien ne la cache (col, écharpe, main).
- **⏸ Montre la planche contact des plans en 9:16**, avec la part de plans qui bougent. Une planche ne montre pas un mouvement : propose de jouer les plans à vitesse réelle dans Studio avec `_G.FACI_JOUE(1, N)`.

## Prises

Côté client : `D.preload()` une fois, puis `D.takes(...)`. Pour chaque prise, `D.warm(first, last)`, puis `D.play(2.2, {first, last, hold = 3.2, longHold = 4, speed = 0.25, rotate = true, keepStage = true})` avec la capture vidéo.

- Un seul lieu par prise si possible : après un changement de lieu, Studio met 5 à 6 s à recalculer la lumière, et le plan sort sombre ou brûlé. Sinon, `longHold = 6` : il sert au changement de réglage et quand la caméra saute de plus de 40 studs.
- 22,5 s de capture au plus. Garde le noir puis le flash.
- Arrête la capture avant le `D.warm` de la prise suivante.
- Compare la durée enregistrée à la durée prévue.
- Regarde la première image filmée de chaque plan : un visage gris, des cheveux blancs ou une enseigne vide font refaire la prise.
- Inscris dans `prises.json` le JSON exact renvoyé par `D.play`.

**Un jeu ou un geste à corriger.** Corrige `Shots.lua` en Edit et ne refais que les plans touchés. Donne un nouveau nom à chaque nouvelle prise.
