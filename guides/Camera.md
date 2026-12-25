# La caméra

Une caméra vivante tient le spectateur : elle avance sur une menace, suit une course, tourne autour d’une révélation. Chaque plan donne ses réglages dans `cam`, et le [Director](../moteur/Director.lua) calcule le mouvement d’après le temps du film. Il garde donc la bonne vitesse une fois la prise à 0,25× accélérée, et il est identique à chaque prise.

```lua
{t = D.W(6, 4), set = "night", actors = {...},
 cam = {from = {0, 5, 10}, look = {0, 4, 0}, fov = 50, dolly = 0.2, dur = 0.3}},
```

**Le rythme à viser.** Au moins deux plans sur trois bougent, jamais plus de deux plans fixes d’affilée, et deux plans qui se suivent n’ont ni la même taille ni le même angle. Un plan fixe reste un choix : un visage neutre après une énormité, un silence, un gag pince-sans-rire.

## Choisir

| Ce que le plan raconte | Mouvement | Valeurs de départ |
|---|---|---|
| Une réaction, un mot fort | Avancée rapide, puis le cadre tient | `dolly = 0.18, dur = 0.25` |
| Une tension qui monte, une menace | Avancée lente sur tout le plan | `dolly = 0.15, ease = "linear"` |
| La solitude, l’ampleur, la chute d’un gag | Recul | `dolly = -0.3` |
| Un personnage mis en valeur, un pouvoir | Orbite, de préférence en contre-plongée | `orbit = 25` |
| Une course, une marche | La caméra accompagne | `track = "Hero"` |
| Quelqu’un passe, entre ou s’enfuit | La caméra reste sur place et le suit du regard | `follow = "Hero"` |
| Découvrir un lieu, révéler un objet | Trajet et regard qui glissent | `to = {...}, lookTo = {...}` |
| « Pendant ce temps », passer d’un personnage à l’autre | Filé qui cache la coupe | `whipOut = 40`, puis `whip = 40` au plan suivant |
| Le monde bascule, le twist | Effet vertige | `dolly = 0.4, vertigo = true` |
| Le malaise, la folie, le danger | Cadre penché | `roll = 8`, ou `rollTo = 12` |
| Un choc, un coup | Secousse ou coup de zoom | `vfx = {{kind = "shake"}}` ou `punch` ([effets](Effets.md)) |
| L’urgence, la panique | Caméra à l’épaule plus nerveuse | `handheld = 2.5` |

## Les réglages

| Champ | Défaut | Ce qu’il fait |
|---|---:|---|
| `from`, `look` | obligatoires | Place de la caméra et point regardé, en studs. |
| `fov` | `50` | Focale verticale en degrés. Petite : visage serré, fond proche. Grande : espace, énergie. |
| `to`, `lookTo` | aucun | Arrivée de la caméra et du regard. |
| `fovTo` | aucun | Focale d’arrivée. |
| `dolly` | aucun | Part de la distance parcourue vers `look` : `0.2` avance de 20 %, `-0.2` recule de 20 %. |
| `orbit` | aucun | Degrés parcourus autour de `look`. Positif : la caméra part vers sa droite. |
| `track` | aucun | Nom d’un acteur : caméra et regard se déplacent avec lui. |
| `follow` | aucun | Nom d’un acteur : seul le regard se déplace avec lui. |
| `vertigo` | `false` | Avec `dolly` ou `to` : la focale compense, le personnage garde sa taille et le fond s’étire. |
| `roll`, `rollTo` | `0` | Penche la caméra, en degrés, et inclinaison d’arrivée. |
| `whip` | aucun | Le plan commence par un filé de tant de degrés, en 0,18 s. Positif : la caméra tourne vers la gauche. |
| `whipOut` | aucun | Le plan finit par un filé, en 0,12 s. Même signe que le `whip` du plan suivant pour que le geste continue. |
| `dur` | tout le plan | Durée du mouvement. Ensuite, le cadre tient. |
| `delay` | `0` | Le mouvement attend tant de secondes. |
| `ease` | `"smooth"` | `"smooth"` démarre et finit en douceur, `"out"` part vite (défaut avec `dur`), `"in"` accélère, `"linear"` garde la même vitesse. |
| `handheld` | `1` | Force du léger flottement à l’épaule. |
| `still` | `false` | Caméra sur pied, sans flottement. |

`dolly`, `orbit`, `track`, `fovTo` et `rollTo` se combinent dans le même plan. `dur`, `delay` et `ease` règlent le mouvement, ils ne font rien bouger à eux seuls.

## Recettes

```lua
-- Le héros se révèle : contre-plongée, la caméra tourne et se rapproche
cam = {from = {3, 1.6, 7}, look = {0, 4.4, 0}, fov = 48, orbit = 28, dolly = 0.12}

-- Réaction : le cadre saute sur le visage, puis tient
cam = {from = {0.6, 4.8, 6.5}, look = {0, 4.6, 0}, fov = 42, dolly = 0.2, dur = 0.22}

-- Course vue de côté, caméra nerveuse
cam = {from = {-8, 4, 9}, look = {-8, 3.6, 0}, fov = 55, track = "Hero", handheld = 2}

-- D’un personnage à l’autre, la coupe cachée dans le filé
cam = {from = {-4, 5, 8}, look = {-4, 4.4, 0}, whipOut = 40}   -- plan 8
cam = {from = {5, 5, 8}, look = {5, 4.4, 0}, whip = 40}        -- plan 9

-- Twist : le décor s’éloigne, le visage reste
cam = {from = {0, 4.8, 11}, look = {0, 4.6, 0}, fov = 40, dolly = 0.45, vertigo = true}
```

## Bien doser

- **Le visage d’abord.** L’expression se lit avant le mouvement. Sur un gros plan, reste sous `dolly = 0.25` et `orbit = 20`.
- **Le mouvement part d’un mot.** Cale le plan, ou `delay`, sur le mot qui le justifie.
- **Un seul mouvement fort à la fois.** Vertige, filé et cadre penché : un ou deux de chaque par épisode, gardés pour les moments qui comptent.
- **Varie la taille et l’angle.** Large, moyen, gros plan ; hauteur des yeux, contre-plongée pour la force, plongée pour la faiblesse.
- **Le 9:16 est étroit.** Sa largeur vaut environ 0,3 fois la distance. Un acteur qui marche sort vite du cadre sans `track` ni `follow`.
- **Le trajet est libre.** Aucun meuble, mur ou acteur entre le départ et l’arrivée. Masque un mur gênant avec `hide`.

## Contrôler

En Edit, avec [controle_plans.luau](../outils/studio/controle_plans.luau), après `_G.FACI_PREP()` :

- `_G.FACI_CAMERA()` mesure ce qui bouge vraiment à l’image : part de plans en mouvement, troisième plan fixe d’affilée, cadrage répété d’un plan au suivant, réglage inconnu ou sans effet.
- `_G.FACI_CHECK(1, N)` regarde aussi le milieu des plans en mouvement : tête hors du cadre, caméra dans un objet.
- `_G.FACI_JOUE(4, 6)` joue les plans à vitesse réelle dans Studio.

Une place créée avant la version 1.5 ne connaît que `to`, `lookTo`, `fov` et `still` : mets `Director` à jour, en Edit, puis sauvegarde.
