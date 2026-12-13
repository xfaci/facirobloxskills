# Fiche · Plans et prises

Le détail des commandes est dans [le guide Studio](../../../../guides/Studio.md).

## Plans

`Studio/Shots.lua` avec `D.W(ligne, mot)`, et `Studio/Timing.lua` produit par le montage voix. Recopie-les en Edit dans les ModuleScripts, sauvegarde, puis lance un nouveau Play : Roblox garde les modules en cache.

- Laisse au moins 4,05 studs entre deux acteurs côte à côte, ou 1,05 stud en profondeur.
- En 9:16, la largeur du cadre vaut environ 0,3 fois la distance : un gros plan ne couvre qu’environ 2 studs. Ce qui entoure un visage va au-dessus de lui, pas à côté. Un duo se filme de trois quarts, l’un devant l’autre.
- Un accessoire tenu en l’air : `where = "hand_up"` le fait suivre la main droite.
- **Effets** : reprends le tableau « Effets » de `Episode.md`, préparé à [la finition](finition.md), dans le champ `vfx` de chaque plan ([réglages](../../../../guides/Effets.md)). Le contrôle automatique ne les voit pas : vérifie toi-même qu’aucun ne couvre un visage.
- **Contrôle automatique.** Colle `outils/studio/controle_plans.luau` dans `execute_luau`, puis `_G.FACI_PREP()` et `_G.FACI_CHECK(1, N)` jusqu’à « propre ». Passe `{0.1, 0.5, 0.9}` en troisième argument pour les gestes rapides. `_G.FACI_CLEAN()` avant de sauvegarder.
- **Relecture.** Relis ensuite toi-même chaque plan au début, au milieu et à la fin : bras devant un visage, caméra dans un corps, chute cachée par un meuble, acteur dans une table.
- **⏸ Montre la planche contact des plans en 9:16.** Pour un plan avec effet ou geste rapide, `_G.FACI_JOUE(n)` le joue à vitesse réelle dans Studio.

## Prises

Côté client : `D.preload()` une fois, puis `D.takes(...)`. Pour chaque prise, `D.warm(first, last)`, puis `D.play(2.2, {first, last, hold = 3.2, longHold = 4, speed = 0.25, rotate = true, keepStage = true})` avec la capture vidéo.

- Un seul lieu par prise si possible : après un changement de lieu, Studio met 4 à 5 s à recalculer la lumière, et le plan sort sombre ou brûlé. Sinon, `longHold = 5`.
- 22,5 s de capture au plus. Garde le noir puis le flash.
- Arrête la capture avant le `D.warm` de la prise suivante.
- Compare la durée enregistrée à la durée prévue.
- Regarde la première image filmée de chaque plan : un visage gris, des cheveux blancs ou une enseigne vide font refaire la prise.
- Inscris dans `prises.json` le JSON exact renvoyé par `D.play`.

**Un jeu ou un geste à corriger.** Corrige `Shots.lua` en Edit et ne refais que les plans touchés. Donne un nouveau nom à chaque nouvelle prise.
