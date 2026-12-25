# Les effets (VFX)

Le moteur joue **52 effets** dans Studio : les 21 de [VFX.lua](../moteur/VFX.lua), de `aura` à `tint`, et les 31 de [PackPlusVFX.lua](../moteur/PackPlusVFX.lua), de `flame` à `heal`. Un plan les demande dans sa liste `vfx`, et le Director les place après les acteurs et la caméra :

```lua
{t = D.W(12, 3), set = "night", cam = {...}, actors = {...},
 vfx = {{kind = "aura", actor = "Hero", col = "#59C8FF"}, {kind = "shake", delay = 0.4}}},
```

Les prises sont filmées à 0,25× puis accélérées : un `ParticleEmitter`, un `TweenService` ou un `task.wait` irait quatre fois trop vite au montage. Ici, chaque effet est calculé d’après le temps du film. Il est donc identique à chaque prise, et `D.apply(t)` peut montrer n’importe quel instant. Le moment de les choisir et de les essayer est [l’étape finition](../.claude/skills/facirobloxskills/fiches/finition.md).

Place créée avant ce pack : ferme Studio, puis `PY outils/place.py --maj "<chemin>/Serie.rbxlx"`. L’outil ajoute `PackPlusVFX` et met `VFX` et `Director` à jour, sans toucher au casting, aux décors ni aux réglages ([détail](Studio.md)).

## Choisir

| Ce que l’histoire demande | Effets |
|---|---|
| Un pouvoir qui monte, une menace | `aura`, `ring`, `eyes`, `levitate`, `circle` |
| Une attaque, une décharge | `orb` puis `beam` ou `bolt`, `slash`, `strike` (la foudre tombe du ciel) |
| Une défense | `shield` |
| Un soin, une bénédiction | `heal`, avec `sparkle` |
| Un choc, une chute, une réception | `burst`, `shockwave`, `dust`, avec `shake` ou `punch` |
| Une explosion | `explode`, avec `shake` et `tint` |
| Apparaître ou disparaître | `teleport`, `dissolve` |
| Une révélation, un personnage mis en valeur | `halo`, `spot`, `glint`, `petalburst`, `sparkle` |
| Un visage à éclairer, la lumière d’un lieu | `fill`, `godray` |
| Une émotion | `glyphs` (cœurs, « ? », « ! »), `gloom`, `punch` sur le visage |
| L’air du lieu | `fall` (neige, pluie, pétales, feuilles, braises, lucioles, poussière…), `haze` (poussière fine et voile dans une pièce) |
| Du feu, de la fumée, de la vapeur | `flame`, `smoke`, `steam`, `incense`, `cold` |
| De l’eau, une boisson | `ripple`, `splash`, `pour` |
| Un ciel de nuit, une fête | `firework`, `skylanterns`, `shootingstar` |
| Une présence, un danger caché | `ghost`, `moths`, `poison`, `frost` |
| Une enquête | `clue`, `link`, `trail` |
| Passer d’un plan à l’autre | `brush` |
| Un souvenir, un danger, un rêve | `tint` |

Les valeurs par défaut sont fortes. Sur un gros plan, commence vers la moitié (`n`, `size`, `bright`), puis monte si l’effet se perd.

## Champs communs

Les durées sont en secondes de film et les distances en studs. `sc` désigne l’échelle de l’acteur (1 par défaut). Sa racine se trouve à `3 * sc` au-dessus des pieds.

| Champ | Si omis | Usage |
|---|---|---|
| `kind` | Requis | Nom exact d’un des effets ci-dessous. |
| `delay` | `0` | Début après le raccord du plan. Le temps propre de l’effet vaut le temps local du plan moins `delay`. |
| `dur` | Durée propre indiquée ci-dessous pour quatorze effets. Sinon, jusqu’à la coupe. | Durée à partir de `delay`. Un effet appartient toujours à son plan. |
| `hold` | Inactif | `true` ignore la durée propre. Une valeur explicite de `dur` reste prioritaire. Pour `shake`, `punch` et `tint`, maintient aussi l’intensité. Pour les autres effets à durée propre, fournir `dur` si leur progression doit atteindre sa fin. |
| `actor` | Aucun | Nom dans `actors`. Le point suit la racine de l’acteur présent dans le plan. |
| `part` | Racine | Nom d’une pièce directement sous le modèle, par exemple `"Head"` ou `"Right Arm"`. Si elle manque, repli sur la racine. Voir les exceptions de `eyes`, `glyphs` et `gloom`. |
| `px`, `py`, `pz` | `0, 0, 0` | Décalage dans les axes de la pièce trouvée, multiplié par `sc`. Sans pièce, ces champs sont ignorés. |
| `dx`, `dy`, `dz` | `0, 0, 0` en position fixe ou sur une pièce | Décalage dans les axes du monde. Sur la racine, seul `dy` est multiplié par `sc`. Sa valeur implicite dépend de l’effet. |
| `at` | Aucun | Point fixe `{x, y, z}` dans le monde, prioritaire sur l’acteur pour le calcul du point. Échelle 1. Pour `fall`, donne directement le centre de la boîte. |
| `col` | Selon le type | Couleur `"#RRGGBB"` ou `Color3`, pour les effets qui lisent ce champ. |

Sur la racine, `dy` vaut `-3` pour `ring`, `shockwave`, `teleport`, `spot`, `dust`, `levitate` et `strike`, `0.8` pour `halo`, `1.6` pour `glyphs`, `1.5` pour `gloom` et `fill`, `-1` pour `poison` et `-2.92` pour `circle` avec `flat = true`. Les autres appels au calcul de point utilisent `0`. `aura` soustrait ensuite `3 * sc` si `actor` est renseigné. Pour placer une aura fixe au sol, utiliser `at` seul.

Un effet repart de zéro à chaque plan. Un `delay` négatif le fait démarrer en avance : avec `delay = -3`, la fumée, les lanternes ou le fantôme sont montrés comme après 3 s. C’est le moyen de les faire continuer d’une coupe à l’autre.

## aura

Des flammes montent autour de l’acteur avec des traînées, un cercle au sol et un contour pour une montée en puissance.

| Champ | Défaut | Rôle |
|---|---|---|
| `col`, `col2` | `"#59C8FF"`, puis `col:Lerp(Color3.new(1, 1, 1), 0.4)` | Couleur extérieure et cœur chaud. |
| `n`, `streaks` | `26`, `10` | Nombre de flammes et de traînées. |
| `h`, `r` | `8`, `1.5` | Hauteur et rayon, multipliés par `sc`. |
| `speed`, `rise`, `k` | `1`, `0.4`, `1` | Vitesse de défilement, temps de montée, facteur de croissance. |
| `ring`, `light`, `outline` | Activés sauf si `false` | Cercle, lumière et contour. Le contour exige un acteur. |
| `bright`, `fill` | `1.5`, `0.82` | Intensité de base de la lumière et transparence du remplissage du contour. |

`vfx = {{kind = "aura", actor = "Hero", col = "#59C8FF"}}`

## halo

Trois disques superposés font une auréole derrière le sujet pour une révélation ou une entrée en scène.

| Champ | Défaut | Rôle |
|---|---|---|
| `col`, `tr` | `"#FFE9A8"`, `0.6` | Teinte des disques extérieurs et transparence du disque blanc central. |
| `r`, `grow` | `2.2`, `0.3` | Taille de base du disque central à l’échelle de l’acteur et temps d’apparition. |
| `back` | `1.3` | Recul du halo dans l’axe du regard de la caméra. |
| `rays`, `spin` | `0`, `0.3` | Nombre de rayons et vitesse angulaire en rad/s. |

`vfx = {{kind = "halo", actor = "Hero", rays = 12}}`

## ring

Deux cercles segmentés tournent en sens opposés aux pieds du sujet pour délimiter une zone de pouvoir.

| Champ | Défaut | Rôle |
|---|---|---|
| `col`, `tr` | `"#59C8FF"`, `0.1` | Couleur et transparence du cercle extérieur. |
| `r`, `w`, `y` | `4`, `0.14`, `0.08` | Rayon extérieur, largeur du trait et hauteur au-dessus du point. |
| `grow`, `spin` | `0.3`, `0.5` | Temps d’ouverture et rotation du cercle extérieur en rad/s. |
| `spokes`, `light` | Activés sauf si `false` | Six rayons et lumière centrale. |

`vfx = {{kind = "ring", actor = "Hero", r = 4}}`

## shockwave

Un anneau s’élargit au sol et s’efface pour marquer une réception ou une décharge.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `col` | `0.6`, `"#FFFFFF"` | Durée de propagation et teinte. |
| `r`, `w` | `12`, `0.5` | Rayon final et largeur initiale. |
| `double` | Inactif | Ajoute un second anneau à 70 % du rayon. |

`vfx = {{kind = "shockwave", actor = "Hero", double = true}}`

## burst

Une étoile d’impact face à la caméra éclate autour d’un noyau blanc pour ponctuer un choc.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `col` | `0.3`, `"#FFF3B0"` | Durée et couleur d’un rayon sur deux. |
| `size`, `n`, `bright` | `4`, `12`, `2.5` | Taille de l’étoile, nombre de rayons et lumière initiale. |

`vfx = {{kind = "burst", actor = "Hero", part = "Head"}}`

## glint

Un reflet étoilé tourne face à l’objectif pour faire briller une lunette ou un bijou.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `col` | `0.4`, `"#FFFFFF"` | Durée et couleur des branches. |
| `size`, `spin`, `toward` | `1.2`, `1.5`, `0.25` | Taille, rotation en rad/s et décalage vers l’objectif. |
| `light` | Activée sauf si `false` | Lumière au point du reflet. |

`vfx = {{kind = "glint", actor = "Hero", part = "Head", px = 0.21, pz = -0.62}}`

## eyes

Deux noyaux blancs auréolés de couleur suivent la tête R6 pour allumer le regard.

| Champ | Défaut | Rôle |
|---|---|---|
| `actor` | Requis | Le modèle doit contenir `Head` et être présent dans le plan. |
| `dx`, `dy`, `dz` | `0.21`, `0.2`, `0.62` | Position dans la tête, multipliée par `sc`. X prend les deux signes, Y monte et Z vaut `-dz`. |
| `col`, `size` | `"#59C8FF"`, `0.17` | Teinte et taille de base de chaque noyau, à l’échelle de la tête. |
| `light` | Activée sauf si `false` | Lumière devant le visage. |

`vfx = {{kind = "eyes", actor = "Hero", col = "#59C8FF"}}`

## orb

Une boule d’énergie pulse entre des étincelles pour charger une attaque dans la main.

| Champ | Défaut | Rôle |
|---|---|---|
| `col`, `core` | `"#59C8FF"`, `"#FFFFFF"` | Couleurs de l’enveloppe et du noyau. |
| `r`, `grow` | `0.8`, `0.25` | Taille de base du noyau multipliée par `sc` et temps de croissance. |
| `sparks`, `bright` | `6`, `1.5` | Nombre d’étincelles et intensité de la lumière. |

`vfx = {{kind = "orb", actor = "Hero", part = "Right Arm", py = -1.2}}`

## beam

Un faisceau à cœur lumineux relie deux points pour montrer la trajectoire d’une attaque.

| Champ | Défaut | Rôle |
|---|---|---|
| `from`, `to` | Tous deux requis | Chaque extrémité accepte `{x, y, z}`, `{at = {x, y, z}}` ou `{actor = ..., part = ...}` avec les décalages communs sur les formes nommées. |
| `col`, `core` | `"#B36BFF"`, `"#FFFFFF"` | Couleurs de l’enveloppe et du cœur. |
| `w`, `grow`, `bright` | `0.8`, `0.15`, `1.5` | Largeur de base, temps pour atteindre la cible et lumière de départ (× 1,3 à l’arrivée). |

`vfx = {{kind = "beam", from = {actor = "Hero", part = "Right Arm", py = -1.2}, to = {actor = "Rival"}}}`

## bolt

Un éclair brisé change de tracé entre deux points pour relier deux acteurs par une décharge.

| Champ | Défaut | Rôle |
|---|---|---|
| `from`, `to` | Tous deux requis | Mêmes formes de point que pour `beam`. |
| `col`, `w`, `seg` | `"#CFE4FF"`, `0.12`, `9` | Teinte autour du trait blanc, largeur du trait et nombre de segments. |
| `hz`, `jitter` | `18`, `0.7` | Tracés par seconde de film et amplitude de déviation. |
| `flicker`, `bright` | Clignotement actif, `2` | `flicker = false` garde chaque tracé visible. `bright` éclaire le milieu. |

`vfx = {{kind = "bolt", from = {actor = "Hero"}, to = {actor = "Rival"}, flicker = false}}`

## teleport

Une colonne se referme aux pieds du sujet pendant qu’un cercle s’étend pour accompagner une apparition ou un départ.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `col` | `0.4`, `"#B9F3FF"` | Durée et teinte. |
| `h`, `r` | `10`, `0.8` | Hauteur et rayon de départ avant ajout du minimum fixe de `0.04`. |
| `bright` | `2` | Intensité initiale de la lumière. La présence de l’acteur se règle dans le plan. |

`vfx = {{kind = "teleport", actor = "Hero"}}`

## spot

Un ruban lumineux relie un projecteur à une tache au sol pour isoler un sujet sur scène.

| Champ | Défaut | Rôle |
|---|---|---|
| `from` | Point visé + `Vector3.new(4, 26, 6)` | Source en coordonnées monde `{x, y, z}`. Sans ce champ, la source accompagne la cible. |
| `col`, `bright` | `"#FFF4D0"`, `1.5` | Couleur et intensité du projecteur. |
| `r`, `w0` | `3.2`, `0.8` | Demi-largeur du faisceau à l’arrivée et largeur au départ. |
| `tr` | `0.72` | Transparence au départ. À l’arrivée, `math.min(1, tr + 0.2)`. |

`vfx = {{kind = "spot", actor = "Hero", r = 3.2}}`

## speedlines

Des traits convergent vers un point du cadre pour accentuer la vitesse ou une réaction.

| Champ | Défaut | Rôle |
|---|---|---|
| `depth`, `sx`, `sy` | `2`, `0`, `0` | Profondeur devant l’objectif en studs et centre dans l’image (de -1 à 1 par axe). |
| `n`, `hz` | `44`, `12` | Nombre de traits et tracés par seconde de film. |
| `col`, `tr`, `inner` | `"#FFFFFF"`, `0.1`, `0.45` | Teinte, transparence et rayon intérieur minimal en fraction de la demi-hauteur du cadre. |

`vfx = {{kind = "speedlines", sy = 0.2, dur = 0.4}}`

## fall

Des éléments traversent une boîte pour simuler de la neige, une pluie de billets ou des braises qui remontent, au rythme du temps global du film.

| Champ | Défaut | Rôle |
|---|---|---|
| `preset` | `"snow"` | Choisir un des noms du tableau suivant. |
| `box`, `at` | `{9, 12, 8}`, centre calculé | Largeur X, hauteur Y, profondeur Z. `at = {x, y, z}` fixe le centre dans le monde. |
| `dist` | `box[3] / 2 + 1.5` | Sans `at`, partir de `cam.from` et avancer de `dist` vers `cam.look`. |
| `n`, `near` | `120`, `2.5` | Nombre d’éléments et distance minimale à l’objectif pour les afficher. |
| `speed`, `sway` | Valeurs du preset | Vitesse verticale (positive vers le bas) et amplitude du balancement. |
| `wind`, `size` | `{0, 0}`, `1` | Dérive X/Z au cours de la chute et multiplicateur de la taille du preset. |
| `col`, `tr` | Palette alternée et transparence du preset | `col` impose une couleur. `fireflies` recalcule la transparence à chaque image, même si `tr` est fourni. |
| `neon` | Inactif comme option | `true` force le néon. Les sphères et la pluie sont déjà en néon. Les autres éléments utilisent `SmoothPlastic`. |

| `preset` | Motif | `speed` | `sway` | Transparence par défaut |
|---|---|---:|---:|---|
| `snow` | Flocons | 1.6 | 0.5 | 0.15 |
| `sakura` | Fleurs de cerisier | 1.4 | 0.9 | 0 |
| `petals` | Pétales rouges | 1.3 | 0.8 | 0 |
| `leaves` | Feuilles d’automne | 1.8 | 1.1 | 0 |
| `confetti` | Confettis multicolores | 2.4 | 0.6 | 0 |
| `money` | Billets | 2.0 | 0.9 | 0 |
| `rain` | Traits de pluie | 26 | 0 | 0.45 |
| `embers` | Braises | -1.6 | 0.6 | 0 |
| `fireflies` | Lucioles | -0.15 | 1.6 | Oscille selon le temps du film et l’indice de la luciole |
| `dust` | Poussières en suspension | 0.12 | 0.5 | 0.4 |
| `bubbles` | Bulles | -1.0 | 0.5 | 0.6 |

`vfx = {{kind = "fall", preset = "sakura", wind = {1, 0}}}`

## glyphs

Des signes montent au-dessus de la tête ou gravitent autour du visage pour montrer une émotion.

| Champ | Défaut | Rôle |
|---|---|---|
| `root`, `part`, `py` | `root` inactif. Avec `actor` seul, `part = "Head"` et `py = 1.1`. | `root = true` supprime le choix automatique de la tête. Avec une pièce explicite, `py` revient à `0` si omis. |
| `text`, `col`, `stroke` | `"♥"`, `"#FF5C8A"`, `"#FFFFFF"` | Signe ou liste non vide de signes, couleur du texte et du contour. |
| `n`, `size` | `5`, `0.6` | Nombre de signes et taille de base multipliée par `sc`. |
| `float`, `spread` | Flottement inactif. `0.9` en montée ou `1.6` avec `float = true`. | Disposition et étalement. |
| `life`, `rise` | `1.4`, `1.6` | Durée du cycle et hauteur parcourue en mode ascendant. |

`vfx = {{kind = "glyphs", actor = "Rival", text = {"?", "!"}}}`

## gloom

Des traits sombres pendent au-dessus du visage et une ombre colore l’acteur pour marquer l’abattement.

| Champ | Défaut | Rôle |
|---|---|---|
| `root`, `part`, `py` | `root` inactif. Avec `actor` seul, `part = "Head"` et `py = 1.0`. | Même choix de repère que `glyphs`. |
| `col`, `n`, `w` | `"#2B2440"`, `9`, `1.3` | Teinte, nombre de traits et demi-largeur à l’échelle de l’acteur. |
| `cast` | Actif sauf si `false` | Applique aussi la teinte au modèle de l’acteur. |

`vfx = {{kind = "gloom", actor = "Rival"}}`

## dust

Des bouffées de poussière s’écartent et se dissipent au sol pour marquer une glissade ou une réception.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `col` | `0.7`, `"#CDBFA8"` | Durée et teinte du nuage. |
| `n`, `r`, `size` | `12`, `3`, `1` | Nombre de bouffées, rayon de dispersion et multiplicateur de taille. |

`vfx = {{kind = "dust", actor = "Hero", r = 3}}`

## levitate

Des blocs montent puis tournent autour des pieds du sujet pour signaler un pouvoir psychique.

| Champ | Défaut | Rôle |
|---|---|---|
| `col`, `neon` | `"#8B8F98"`, inactif | Blocs en `Slate` ou en `Neon` avec `neon = true`. |
| `n`, `r`, `h` | `8`, `3`, `3.5` | Nombre de débris, rayon de base et hauteur de base. |
| `rise`, `spin`, `size` | `0.8`, `0.25`, `1` | Temps de montée, rotation orbitale en rad/s et multiplicateur de taille. |

`vfx = {{kind = "levitate", actor = "Rival", h = 3.5}}`

## shake

La caméra oscille sur ses axes locaux X et Y pour faire ressentir une secousse.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `amp` | `0.4`, `0.25` | Durée et amplitude initiale en studs. |
| `hz`, `hold` | `31`, inactif | Les sinusoïdes utilisent `x * hz` et `x * hz * 1.37 + 1.3`, avec `x` en secondes. `hold = true` conserve l’amplitude. |

`vfx = {{kind = "shake", amp = 0.25}}`

## punch

Le champ de vision change d’un coup puis revient vers sa valeur de départ pour souligner un impact.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `zoom` | `0.3`, `-0.14` | Durée et variation initiale du champ de vision. `-0.14` le réduit de 14 %. |
| `hold` | Inactif | Maintient le zoom. Sinon, la variation décroît selon le carré du temps restant normalisé. |

`vfx = {{kind = "punch", zoom = -0.14}}`

## tint

Une teinte se mêle à l’étalonnage du plan pour colorer un souvenir ou une réaction, si `Lighting.ColorCorrection` existe.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `col`, `k` | `0.25`, `"#FFFFFF"`, `0.7` | Durée, teinte cible et poids initial du mélange. |
| `bright`, `contrast`, `sat` | `0`, `0`, `0` | Ajouts de luminosité, contraste et saturation, pondérés par le poids courant. |
| `hold` | Inactif | Maintient ce poids. Sinon, il décroît linéairement. |

`vfx = {{kind = "tint", col = "#CFE4FF", sat = -0.3, hold = true}}`

## flame

Une flamme vacille sur une mèche, une torche ou un brasero et éclaire ce qui l’entoure. Le point est la base de la flamme.

| Champ | Défaut | Rôle |
|---|---|---|
| `s` | `1` | Taille. `1` donne une flamme de bougie haute de 0,5 stud. Au-dessus de `1.5`, c’est un feu fait de langues qui montent (`4` pour un brasero). |
| `col`, `col2` | `"#FF8A2A"`, puis `col:Lerp(Color3.new(1, 1, 1), 0.55)` | Couleur de la flamme et de son cœur. |
| `cols`, `every` | Aucune, `0.8` | Liste de couleurs que le feu prend tour à tour et secondes passées sur chacune. |
| `out`, `smoke` | Aucun, `"#B9B4AE"` | Seconde où la flamme est soufflée. Un filet de fumée de cette couleur monte à sa place. |
| `n`, `rise` | `18`, `0.15` | Nombre de langues du grand feu et temps d’allumage. |
| `light`, `bright`, `range` | Activée sauf si `false`, `0.4` (`0.9` pour un grand feu), `7 + 3 * s` | Lumière de la flamme, intensité et portée. |

`vfx = {{kind = "flame", at = {2, 3.2, 1}}}`

## smoke

Une colonne de fumée monte, s’élargit et pâlit au-dessus d’un feu, d’une cheminée ou de ruines.

| Champ | Défaut | Rôle |
|---|---|---|
| `h`, `w` | `8`, `1.2` | Hauteur de la colonne et largeur à la base. |
| `col`, `col2` | `"#4A4542"`, `"#A39D98"` | Couleur à la base et au sommet. |
| `n`, `tr` | `36`, `0.68` | Nombre de bouffées et transparence à la base. |
| `speed`, `wind` | `0.28`, `0.8` | Part de la hauteur montée par seconde et dérive vers +X au sommet, en studs. |
| `full` | Colonne déjà formée | `false` la fait partir de la base : elle met environ 3 s à se former. |

`vfx = {{kind = "smoke", at = {-6, 0.5, -12}, h = 14, w = 3}}`

## steam

De la vapeur blanche monte en volutes au-dessus d’un bol, d’une casserole ou d’un bain.

| Champ | Défaut | Rôle |
|---|---|---|
| `w`, `d` | `0.6`, puis `w` | Largeur et profondeur de la surface d’où part la vapeur, multipliées par `sc`. Au-delà de 3 studs, les volutes laissent place à de grosses bouffées rondes (bain, source chaude). |
| `h` | `2` | Hauteur atteinte, multipliée par `sc`. |
| `n` | `4` volutes ou `40` bouffées | Quantité. |
| `speed`, `tr` | `0.3` et `0.72`, ou `0.12` et `0.86` pour un bain | Vitesse de montée et transparence au plus dense. |
| `col` | `"#F4F8FA"` | Teinte. Une couleur vive convient à une potion. |

`vfx = {{kind = "steam", at = {1.2, 3.4, 0.5}, w = 0.3, h = 1.2}}`

## cold

Une vapeur froide tombe et s’étale avec quelques éclats de givre, autour d’un bloc de glace, d’une chambre froide ou d’un personnage glaçant.

| Champ | Défaut | Rôle |
|---|---|---|
| `r`, `h` | `1.2`, `1.4` | Étalement et hauteur de chute, multipliés par `sc`. |
| `n`, `col` | `14`, `"#DDF1FF"` | Nombre de nappes et teinte. |

`vfx = {{kind = "cold", actor = "Rival"}}`

## incense

Un ruban de fumée fin ondule en montant, pour un bâton d’encens, une cigarette ou une tasse chaude.

| Champ | Défaut | Rôle |
|---|---|---|
| `h`, `amp` | `3.5`, `0.35` | Hauteur du ruban et ampleur des ondulations au sommet. |
| `th`, `col` | `0.05`, `"#D9D6E4"` | Épaisseur à la base (le triple au sommet) et teinte. |

`vfx = {{kind = "incense", at = {1.5, 3.1, 2}}}`

## explode

Une explosion : éclair blanc, boule de feu qui tourne à la fumée, planches projetées, anneau au sol et lumière. Le point est le centre de la boule de feu.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur` | `1.8` | Durée. Les planches retombent toujours à la même vitesse. |
| `r`, `col` | `10`, `"#FF7A1E"` | Rayon de la boule de feu et couleur des flammes. |
| `n`, `planks` | `34`, `16` | Nombre de boules de feu et de planches. `planks = 0` donne une explosion sans débris. |

`vfx = {{kind = "explode", at = {0, 3, -10}, r = 8}}`

## firework

Une fusée monte du point puis éclate en une sphère d’étincelles qui retombent.

| Champ | Défaut | Rôle |
|---|---|---|
| `h`, `r` | `60`, `18` | Hauteur de l’éclatement au-dessus du point (elle varie de 15 % d’un tir à l’autre) et rayon de la gerbe. |
| `col`, `col2` | `"#FF5A4A"`, `"#FFD25A"` | Couleur de la gerbe et de son cœur. Elles s’échangent à chaque tir. |
| `cols` | Aucune | Liste de couleurs qui remplace `col` et `col2`, une par tir. |
| `n` | `46` | Nombre d’étincelles. |
| `up`, `life` | `0.7`, `1.6` | Durée de la montée et durée de la gerbe. |
| `every`, `spread` | Un seul tir, `0` | `every = 2.5` relance une fusée toutes les 2,5 s, à un endroit tiré au sort dans une zone large de `spread` studs. |
| `light` | Activée sauf si `false` | Lueur de la gerbe sur le décor. |

`vfx = {{kind = "firework", at = {0, 0, -90}, h = 45, r = 14, every = 2.5, spread = 50}}`

## skylanterns

Des lanternes de papier montent lentement dans la nuit, chacune avec sa flamme.

| Champ | Défaut | Rôle |
|---|---|---|
| `size` | `{60, 40}` | Largeur X et profondeur Z de la zone, centrée sur le point. |
| `h`, `n` | `50`, `26` | Hauteur parcourue au-dessus du point et nombre de lanternes. |
| `s`, `speed` | `1`, `0.035` | Taille (une lanterne mesure 1,5 stud de haut) et part de la hauteur montée par seconde. |
| `col` | `"#E8752E"` | Couleur du papier. |

`vfx = {{kind = "skylanterns", at = {0, 2, -40}}}`

## shootingstar

Une étoile filante traverse le ciel avec sa traînée.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur` | `0.7` | Durée de la traversée. |
| `from`, `to` | Haut du cadre, de la gauche vers la droite | Départ et arrivée `{x, y, z}` dans le monde. Sans eux, l’étoile suit le cadre de la caméra. |
| `depth` | `200` | Sans `from` ni `to`, distance devant l’objectif en studs. Un décor plus proche cache l’étoile. |
| `th`, `col` | `0.6`, `"#EAF2FF"` | Épaisseur de la traînée et teinte. |

`vfx = {{kind = "shootingstar", delay = 0.5}}`

## godray

Des rais de soleil descendent d’une fenêtre vers le sol, avec des poussières qui flottent dedans. Ils se voient mais n’éclairent rien : ajoute un `fill` à l’arrivée pour éclairer un visage.

| Champ | Défaut | Rôle |
|---|---|---|
| `from`, `to` | Tous deux requis | Points `{x, y, z}` dans le monde : la fenêtre et l’endroit touché au sol. |
| `w`, `n` | `5`, `4` | Largeur de la rangée et nombre de rais. |
| `col`, `tr` | `"#FFEBC0"`, `0.8` | Teinte et transparence. Vers `0.9`, les rais se devinent à peine. |
| `rise`, `motes` | `0.3`, `18` | Temps d’apparition et nombre de poussières (`0` pour aucune). |

`vfx = {{kind = "godray", from = {-8, 12, -3}, to = {0, 0, 1}, w = 5}}`

## fill

Une lampe invisible éclaire un visage ou un coin du décor. Rien n’apparaît à l’image, seulement sa lumière. Elle suit l’acteur et ne projette pas d’ombre.

| Champ | Défaut | Rôle |
|---|---|---|
| `col` | `"#FFE2BC"` | Couleur de la lumière : chaude pour une bougie ou un soir, `"#BFD6FF"` pour la nuit. |
| `bright`, `range` | `2`, `14` | Intensité et portée en studs. Sur un gros plan, commence vers `0.8`. |
| `toward` | `3` avec un acteur, `0` avec `at` | Avance la lampe vers l’objectif, en studs : elle se place devant le visage que la caméra regarde. |
| `dy` | `1.5` sur la racine | Hauteur de la tête. Avec `part = "Head"`, règle plutôt `px`, `py`, `pz`. |

`vfx = {{kind = "fill", actor = "Hero", bright = 1.2, range = 10}}`

## ripple

Des cercles s’élargissent sur l’eau et s’effacent. Pose le point à la surface.

| Champ | Défaut | Rôle |
|---|---|---|
| `r`, `n` | `2.5`, `3` | Rayon atteint et nombre de cercles visibles en même temps. |
| `every`, `col` | `1.6`, `"#EAFBFF"` | Secondes qu’un cercle met à s’élargir et teinte. |

`vfx = {{kind = "ripple", at = {0, 0.1, 4}}}`

## splash

Des gouttes jaillissent et retombent autour d’un cercle qui s’élargit, pour une chute dans l’eau ou un verre renversé.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `col` | `0.8`, `"#CFEFFA"` | Durée et teinte. |
| `r`, `h`, `n` | `1.6`, `2.6`, `20` | Largeur de la gerbe, hauteur des gouttes et nombre de gouttes. |

`vfx = {{kind = "splash", at = {0, 0.1, 4}, delay = 0.3}}`

## pour

Un filet de liquide coule d’un point vers un autre plus bas, avec des gouttelettes à l’arrivée.

| Champ | Défaut | Rôle |
|---|---|---|
| `from`, `to` | Tous deux requis | Mêmes formes de point que pour `beam` : le bec de la théière, puis la tasse. |
| `col`, `th` | `"#C98A3E"`, `0.12` | Couleur du liquide (ici du thé) et épaisseur du filet. |

`vfx = {{kind = "pour", from = {1.5, 4.2, 2}, to = {1.6, 3.1, 2}}}`

## petalburst

Des pétales jaillissent d’un point dans le plan de l’image puis retombent, pour une entrée remarquée ou un coup de foudre.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `col` | `1.4`, `"#F58FB8"` | Durée et couleur. Un pétale sur quatre reste blanc. |
| `r`, `n` | `5`, `40` | Rayon de la gerbe multiplié par `sc` et nombre de pétales. |

`vfx = {{kind = "petalburst", actor = "Hero"}}`

## ghost

Un fantôme blanc flotte : une silhouette de voiles aux longs cheveux sombres, dessinée sans acteur. Le point est le sol sous lui. Il mesure environ 5,5 studs.

| Champ | Défaut | Rôle |
|---|---|---|
| `s`, `yaw` | `1`, `0` | Taille et orientation en degrés, comme le `yaw` d’un acteur. |
| `sway`, `tr` | `0.4`, `0.35` | Balancement de côté en studs et transparence. Il apparaît en 0,6 s. |
| `col`, `hair` | `"#F2F6FF"`, `"#2A2F45"` | Couleur des voiles et des cheveux. |
| `dance` | Inactif | `true` : il tourne sur lui-même, les bras levés. |
| `light` | Activée sauf si `false` | Lueur froide autour de lui. |

`vfx = {{kind = "ghost", at = {0, 0, -6}, yaw = 180, tr = 0.2}}`

## moths

Des papillons de nuit pâles tournent autour d’un point en battant des ailes.

| Champ | Défaut | Rôle |
|---|---|---|
| `n`, `r`, `s` | `18`, `3`, `1` | Nombre de papillons, rayon du vol multiplié par `sc` et taille. |
| `col` | `"#7E9C92"` | Couleur des ailes. |
| `gather`, `gatherDur` | Inactif, `2.2` | `gather = true` : ils arrivent de loin et se rassemblent en `gatherDur` secondes. |
| `light`, `lcol` | Activée sauf si `false`, `"#DDF3E4"` | Lueur douce au centre et sa couleur. |

`vfx = {{kind = "moths", actor = "Hero", n = 12, r = 4}}`

## poison

Des bulles violettes montent et éclatent dans une brume légère, pour un poison, une potion ou un plat raté.

| Champ | Défaut | Rôle |
|---|---|---|
| `r`, `h` | `0.8`, `3` | Rayon et hauteur, multipliés par `sc`. |
| `n`, `col` | `16`, `"#8E4AC9"` | Nombre de bulles et teinte. Une bulle sur quatre tire vers le vert. |
| `skull` | Inactif | `true` : une tête de mort flotte au-dessus. |
| `dy` | `-1` sur la racine | Les bulles partent de la taille de l’acteur. |

`vfx = {{kind = "poison", at = {1.5, 3.2, 2}, r = 0.6, h = 1.5, skull = true}}`

## frost

Des fleurs de givre poussent l’une après l’autre sur une surface. Pose le point sur cette surface.

| Champ | Défaut | Rôle |
|---|---|---|
| `wall` | À plat au sol | `true` dresse les fleurs face à l’objectif, pour une vitre ou un mur. |
| `r`, `n` | `2`, `9` | Rayon de la zone et nombre de fleurs. Une fleur naît toutes les 0,07 s. |
| `s`, `col` | `1`, `"#E6F6FF"` | Taille et teinte. |

`vfx = {{kind = "frost", at = {0, 0.05, 4}, r = 2}}`

## clue

Un cercle se resserre sur un indice, face à l’objectif, puis pulse. Un mot peut s’afficher au-dessus.

| Champ | Défaut | Rôle |
|---|---|---|
| `r`, `col`, `th` | `0.8`, `"#FFD45A"`, `1` | Rayon final, couleur et épaisseur du trait. |
| `label`, `ls` | Aucun, `0.7` | Texte affiché après 0,2 s et hauteur des lettres en studs. |

`vfx = {{kind = "clue", at = {1.2, 3.4, -2}, label = "BLOOD?"}}`

## link

Des fils se tendent d’un point au suivant, pour relier les indices d’une enquête ou deux personnages.

| Champ | Défaut | Rôle |
|---|---|---|
| `pts` | Requis | Liste de points. Chacun est `{x, y, z}` ou `{actor = ..., part = ...}` avec les décalages communs. |
| `each` | `0.25` | Secondes pour tendre chaque fil. |
| `col`, `th`, `s` | `"#E23B3B"`, `0.06`, `1` | Couleur, épaisseur du fil et taille des nœuds. |

`vfx = {{kind = "link", pts = {{-2, 5, -3}, {0.5, 6.2, -3}, {2.4, 4.8, -3}}}}`

## trail

Des marques apparaissent une à une le long d’un chemin au sol : points, pattes ou pas.

| Champ | Défaut | Rôle |
|---|---|---|
| `pts` | Requis | Au moins deux points `{x, y, z}` posés au ras du sol. |
| `shape` | `"dot"` | `"dot"` pour des points, `"paw"` pour des pattes, `"foot"` pour des pas. Pattes et pas alternent gauche et droite. |
| `n`, `every` | `12`, `0.08` | Nombre de marques et secondes entre deux apparitions. |
| `col`, `s`, `tr` | `"#6A4A36"`, `1`, `0.1` | Couleur, taille et transparence. |
| `neon` | Inactif | `true` : des marques lumineuses. |

`vfx = {{kind = "trail", pts = {{-3, 0.05, 6}, {0, 0.05, 4}, {3, 0.05, 6}}, shape = "paw"}}`

## circle

Un cercle magique se dessine en tournant : deux bords, une bande de runes, une étoile et une roue centrale.

| Champ | Défaut | Rôle |
|---|---|---|
| `flat`, `to`, `dir` | Face à l’objectif | `flat = true` couche le cercle au sol, sous l’acteur. `to` (un point comme pour `beam`) le tourne vers une cible, `dir = {x, y, z}` vers une direction. |
| `r`, `sides` | `2.2`, `6` | Rayon multiplié par `sc` et étoile du centre : `6` hexagramme, `5` pentagramme, `4` ou `3`. |
| `col`, `col2`, `tr` | `"#DCEBFF"`, puis `col:Lerp(Color3.new(1, 1, 1), 0.6)`, `0.05` | Couleur des bords, couleur des runes et de l’étoile, transparence. |
| `spin`, `grow`, `fade` | `0.7`, `0.3`, `0.25` | Rotation en rad/s, temps d’ouverture et, si `dur` est donné, temps de fermeture avant la fin. |
| `ahead` | `0` | Avance le cercle le long de son axe, multipliée par `sc`. |
| `stack`, `gap` | `1`, `0.9` | Nombre de cercles en file, de plus en plus petits, et écart entre eux. |
| `lite` | Inactif | `true` : dessin allégé, pour un petit cercle ou plusieurs à la fois. |
| `light`, `bright` | Activée sauf si `false`, `1.2` | Lumière du cercle. |

`vfx = {{kind = "circle", actor = "Hero", flat = true, r = 4}}`

## slash

Le croissant qu’une lame laisse dans l’air, pour une épée, une hache ou des griffes.

| Champ | Défaut | Rôle |
|---|---|---|
| `to`, `dir`, `flat` | Face à l’objectif | Orientation, comme pour `circle`. |
| `r`, `sweep`, `w` | `4`, `150`, `0.55` | Rayon multiplié par `sc`, ouverture de l’arc en degrés et largeur au milieu. |
| `angle` | `35` | Inclinaison de la coupe en degrés. |
| `life`, `cut` | `0.4`, `0.1` | Durée d’une coupe et temps pour la tracer. |
| `count`, `every` | `1`, `0.09` | Nombre de coupes à la suite, chacune sous son angle, et secondes entre deux. |
| `toward` | `0.4` | Décalage vers l’objectif, ou vers la cible avec `to`. |
| `col`, `light` | `"#BFDCFF"`, activée sauf si `false` | Halo autour du trait blanc et éclair de lumière. |

`vfx = {{kind = "slash", actor = "Rival", part = "Torso", delay = 0.2}}`

## shield

Un mur d’hexagones s’ouvre depuis son centre devant le sujet et s’illumine quand un coup le frappe.

| Champ | Défaut | Rôle |
|---|---|---|
| `to`, `dir`, `flat` | Face à l’objectif | `to` tourne le mur vers la menace. `dir` et `flat` comme pour `circle`. |
| `r`, `cell` | `4.5`, `0.8` | Rayon du mur et taille d’un hexagone, multipliés par `sc`. |
| `ahead`, `curve` | `2.2`, `0.035` | Distance devant le sujet et bombé du mur. |
| `grow`, `lag` | `0.35`, `0` | Temps d’ouverture et retard avant qu’il s’ouvre. |
| `hits` | Aucun | Instants où un coup frappe, en secondes depuis le début de l’effet : `{0.4, 0.9}`. `{t = 1.3, u = 0.4, v = -0.2}` choisit l’endroit sur le mur, de -1 à 1. |
| `col`, `light` | `"#8FD0FF"`, activée sauf si `false` | Teinte et lumière. Avec `dur`, le mur s’efface pendant le dernier quart de seconde. |

`vfx = {{kind = "shield", actor = "Hero", to = {actor = "Rival"}, hits = {0.6, 1.1}}}`

## dissolve

Un corps part en poussière depuis les pieds : des éclats sombres et des braises s’en détachent pendant qu’une ombre le recouvre. L’acteur reste là jusqu’à la coupe : retire-le des `actors` du plan suivant.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur`, `life` | Jusqu’à la coupe, `2` | Avec `dur`, la disparition dure `dur`. Sinon elle prend `life` secondes, puis l’ombre tient jusqu’à la coupe. |
| `n` | `110` | Nombre d’éclats. |
| `col`, `glow` | `"#1A0F24"`, `"#9A4CFF"` | Couleur de l’ombre et des éclats, couleur des braises et du contour. |
| `wind` | `{0.8, 0}` | Dérive X et Z des éclats. |
| `shade`, `light` | Activées sauf si `false` | Ombre sur le modèle (elle exige un acteur) et lueur. |

`vfx = {{kind = "dissolve", actor = "Rival", dur = 2}}`

## sparkle

Des étoiles à quatre branches s’allument et s’éteignent tout autour du sujet, chacune à un nouvel endroit, pour une entrée éblouissante, un coup de foudre ou un objet tout propre. Sur un gros plan, resserre `box` sur le visage et divise `size` par deux.

| Champ | Défaut | Rôle |
|---|---|---|
| `box` | `{4.5, 6, 3}` | Largeur X, hauteur Y et profondeur Z de la zone où naissent les étoiles, centrée sur le point et multipliée par `sc`. |
| `n`, `size` | `14`, `0.5` | Nombre d’étoiles et taille, multipliée par `sc`. Un peu moins de la moitié brillent en même temps. |
| `life` | `0.55` | Secondes pendant lesquelles une étoile brille. Elle revient ailleurs un peu plus tard. |
| `col` | `"#FFFFFF"` | Couleur des branches. Le cœur reste blanc. |
| `sweep`, `sweepAt`, `sweepDur` | Inactif, `0.2`, `0.7` | `sweep = true` : un reflet en biais traverse la zone de gauche à droite. Il part à `sweepAt` secondes et dure `sweepDur`. |
| `light`, `bright` | Activée sauf si `false`, `0.8` | Lueur au centre et son intensité. Avec `dur`, tout s’éteint pendant le dernier quart de seconde. |

`vfx = {{kind = "sparkle", actor = "Hero", col = "#FFE9A0"}}`

## brush

Un coup de pinceau traverse toute l’image et la couvre un instant, pour passer d’un plan à l’autre : un autre lieu, un autre moment. L’image est entièrement couverte au milieu de sa durée. Coupe à cet instant : la première moitié finit un plan, la seconde ouvre le suivant.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur` | `0.5` | Durée du passage. L’image est couverte de 43 % à 55 % de cette durée. |
| `delay` | `0` | Fin d’un plan : sa durée moins la moitié de `dur`. Début du plan suivant : `-0.25`, soit la moitié de `dur` en négatif. |
| `col` | `"#14110F"` | Couleur de l’encre. |
| `dir` | `1` | `1` : de gauche à droite. `-1` : de droite à gauche. Garde le même sens dans les deux plans. |
| `neon` | Inactif | `true` : la couleur ne dépend plus de la lumière du lieu. À mettre pour un trait clair ou vif. |

`vfx = {{kind = "brush", delay = D.W(13) - D.W(12, 3) - 0.25}}` dans un plan qui commence à `D.W(12, 3)` et finit à `D.W(13)`, puis `vfx = {{kind = "brush", delay = -0.25}}` dans le plan suivant.

Le trait passe à 1,2 stud de l’objectif : rien ne doit se trouver plus près. Il couvre le cadre vertical de la vidéo. Dans un essai en Edit, où la caméra reste droite, il ne couvre donc que le centre de l’écran.

## haze

Une poussière fine flotte dans l’air d’une pièce et un voile léger pâlit le fond, pour un grenier, un atelier, une salle enfumée ou un matin de brume. Le point est le centre de la boîte : donne-le avec `at`, car sur un acteur toute la poussière le suivrait. Le voile est fort par défaut : pour une brume à peine visible, commence à `k = 0.4`.

| Champ | Défaut | Rôle |
|---|---|---|
| `size` | `{16, 9, 12}` | Largeur X, hauteur Y et profondeur Z de la boîte, centrée sur le point. |
| `n` | `60` | Nombre de poussières. Elles dérivent et descendent très lentement. |
| `k` | `1` | Densité de 0 à 1 : part des poussières visibles et force du voile. |
| `k2`, `dur2` | Aucun, `2` | Avec `k2`, la densité passe de `k` (`0.2` si omis) à `k2` en `dur2` secondes : l’air se charge peu à peu. |
| `veils`, `tr` | `7`, `0.925` | Nombre de voiles tendus face à l’objectif, l’un derrière l’autre dans la profondeur de la boîte, et transparence de chacun quand `k` vaut 1. Plus le décor est loin, plus il pâlit. `veils = 0` : la poussière seule. |
| `col` | `"#FFF6EC"` | Teinte de la poussière et du voile, un blanc chaud. Gris pour une fumée, jaune pâle pour du sable ou de la farine. |

`vfx = {{kind = "haze", at = {0, 5, 0}, size = {16, 9, 12}, k = 0.6}}`

## strike

La foudre tombe du ciel sur un point ou sur un acteur : un éclair brisé et ses branches, puis une colonne qui reste dans l’œil, un éclat et des arcs au sol, un éclair de lumière sur le décor. Ajoute `shake` et `tint` au même `delay` : la recette est plus bas.

| Champ | Défaut | Rôle |
|---|---|---|
| `dur` | `0.8` | Durée totale, de l’éclair à la fin de la lueur. |
| `dy` | `-3` sur la racine | La foudre frappe aux pieds de l’acteur. Avec `at`, donne le point touché. |
| `h` | `70` | Hauteur d’où part l’éclair, en studs. Son sommet doit sortir du cadre. |
| `lean`, `lean2` | `6`, `-4` | Décalage du sommet en X et en Z, en studs : l’éclair tombe de biais. `0` et `0` : il tombe droit. |
| `w`, `jitter` | `0.3`, `3.2` | Épaisseur du trait blanc et ampleur des zigzags et des branches, en studs. |
| `flash`, `hz` | `0.28`, `24` | Secondes pendant lesquelles l’éclair se redessine et tracés par seconde de film. Ensuite, il reste une colonne droite qui s’efface. |
| `size`, `reach` | `5`, `10` | Taille de l’éclat au sol et distance que parcourent les arcs autour du point. |
| `col` | `"#CFE0FF"` | Teinte autour du trait blanc. |
| `light`, `bright` | Activée sauf si `false`, `4` | Éclair de lumière sur le décor, jusqu’à 45 studs. |

`vfx = {{kind = "strike", actor = "Rival", delay = 0.3}}`

## heal

Une lumière douce soigne ou bénit un personnage : un rai descend sur lui, deux cercles tournent à ses pieds, des grains de lumière montent, son corps luit et quelques étoiles scintillent. Elle tient jusqu’à la coupe. Avec `dur`, elle s’efface pendant les 0,4 dernières secondes. Sur un acteur, elle part de ses pieds. Avec `at`, donne un point au sol.

| Champ | Défaut | Rôle |
|---|---|---|
| `col` | `"#BFFFD0"` | Vert tendre d’un soin. `"#FFE9A8"` donne une lumière sacrée. |
| `r`, `grow` | `2.6`, `0.5` | Rayon des cercles et de la zone des grains, multiplié par `sc`, et temps d’apparition. |
| `n`, `rise` | `30`, `7` | Nombre de grains de lumière et hauteur qu’ils montent, multipliée par `sc`. |
| `stars` | `6` | Nombre d’étoiles qui scintillent devant le corps. `0` pour aucune. |
| `pillar`, `h`, `tr` | Actif sauf si `false`, `26`, `0.55` | Rai de lumière venu d’en haut, hauteur de son départ au-dessus du sol et transparence. |
| `w0`, `w1` | `2.2`, `4.6` | Largeur du rai en haut et aux pieds, multipliée par `sc`. |
| `outline`, `light`, `bright` | Activés sauf si `false`, `2.2` | Contour lumineux du modèle (il exige un acteur), lueur sur le décor et son intensité. |

`vfx = {{kind = "heal", actor = "Hero", dur = 2.5}}`

## Recettes

Chaque bloc s’applique à un seul plan. Les acteurs nommés figurent dans son `actors`.

**Montée en puissance.** Le grand cercle remplace celui de l’aura. La secousse arrive quand les flammes ont grandi.

```lua
vfx = {
    {kind = "aura", actor = "Hero", col = "#59C8FF", ring = false},
    {kind = "ring", actor = "Hero", col = "#59C8FF"},
    {kind = "shake", delay = 0.4, amp = 0.25},
}
```

**Impact.** L’étoile, le zoom et l’onde partent au même instant.

```lua
vfx = {
    {kind = "burst", actor = "Rival", part = "Torso", delay = 0.2},
    {kind = "punch", delay = 0.2},
    {kind = "shockwave", actor = "Rival", delay = 0.2, double = true},
}
```

**Arrivée par téléportation.** L’acteur entre dans `actors` à la coupe. La colonne se referme sur lui, puis un reflet passe sur son visage.

```lua
vfx = {
    {kind = "teleport", actor = "Hero"},
    {kind = "glint", actor = "Hero", part = "Head", pz = -0.62, delay = 0.25},
}
```

**Abattement.** La teinte froide tient tout le plan, les traits sombres suivent la tête.

```lua
vfx = {
    {kind = "gloom", actor = "Rival"},
    {kind = "tint", col = "#BFD6F2", sat = -0.3, hold = true},
}
```

**Le lieu respire.** La chute suit le temps du film : mets la même ligne dans tous les plans de la scène, elle continue d’une coupe à l’autre.

```lua
vfx = {{kind = "fall", preset = "dust", n = 60}}
```

**Explosion.** La secousse et l’éclair de couleur partent avec elle. Garde le visage qui réagit pour le plan suivant.

```lua
vfx = {
    {kind = "explode", at = {0, 3, -10}, r = 8, delay = 0.3},
    {kind = "shake", delay = 0.3, amp = 0.4, dur = 0.6},
    {kind = "tint", delay = 0.3, col = "#FFD9A0", bright = 0.15, dur = 0.4},
}
```

**Visage à la bougie.** La flamme éclaire peu. La lampe invisible, de la même couleur, fait le vrai travail sur le visage.

```lua
vfx = {
    {kind = "flame", at = {1.2, 3.4, 1}},
    {kind = "fill", actor = "Hero", col = "#FFC98A", bright = 1, range = 9},
}
```

**Nuit de fête.** Les lanternes et le feu d’artifice repartent de zéro à chaque plan. Dans le plan suivant, `delay = -4` sur ces deux lignes les reprend 4 s plus loin.

```lua
vfx = {
    {kind = "skylanterns", at = {0, 2, -40}},
    {kind = "firework", at = {0, 0, -90}, h = 45, r = 14, every = 2.5, spread = 50},
    {kind = "fill", actor = "Hero", col = "#FFC98A", bright = 0.9},
}
```

**Foudre.** L’image tremble et blanchit à l’instant où l’éclair touche le sol. Garde le visage qui réagit pour le plan suivant.

```lua
vfx = {
    {kind = "strike", actor = "Rival", delay = 0.3},
    {kind = "shake", delay = 0.3, amp = 0.22},
    {kind = "tint", delay = 0.3, col = "#FFFFFF", k = 0.45, bright = 0.12, dur = 0.2},
}
```

**Soin.** La lumière verte enveloppe le blessé et des étoiles de la même teinte s’allument sur lui. Avec le même `dur`, les deux s’éteignent ensemble.

```lua
vfx = {
    {kind = "heal", actor = "Hero", dur = 2.5},
    {kind = "sparkle", actor = "Hero", col = "#DFFFE6", box = {2.4, 4.5, 2.4}, n = 10, size = 0.4, light = false, dur = 2.5},
}
```

## Les effets de ta série

Un pouvoir ou un gag propre à ta série mérite son effet à lui. Écris-le dans un pack : un ModuleScript nommé `Pack<Serie>VFX`, par exemple `PackMaSerieVFX`, posé dans **ReplicatedStorage → Cinematic** à côté de **Director**. Au démarrage, le Director charge tous les modules de ce dossier dont le nom commence par `Pack` et finit par `VFX`. [PackPlusVFX.lua](../moteur/PackPlusVFX.lua) est écrit de cette façon : sers-t’en de modèle.

```lua
return function(D)
    local VFX = require(script.Parent.VFX)
    local a = VFX.api

    -- des étincelles qui s’écartent d’un point en tournant. r, n, col
    VFX.FX.sparkring = function(e, x, c, d)
        local p, sc = a.where(e, c, 1.5); if not p then return end
        local k = a.clamp01(x / d)   -- 0 au début de l’effet, 1 à la fin
        local col, n = a.C(e.col, "#FFD45A"), e.n or 12
        local r = (e.r or 2) * sc * a.easeOut(k * 2)
        for i = 1, n do
            local an = i * math.pi * 2 / n + x * 3
            local y = (a.H(i) - 0.5) * 0.6   -- hasard stable : le même à chaque prise
            a.put("Orb", CFrame.new(p + Vector3.new(math.cos(an) * r, y, math.sin(an) * r)), Vector3.one * (0.3 * (1 - k)), col, k)
        end
        a.light(p, col, 1.5 * (1 - k), 10)
    end
    VFX.LIFE.sparkring = 0.8
end
```

Dans un plan : `vfx = {{kind = "sparkring", actor = "Hero"}}`.

Un effet est une fonction `(e, x, c, d)`. `e` est la ligne écrite dans le plan, `x` le nombre de secondes depuis le début de l’effet, `d` sa durée (`math.huge` s’il tient jusqu’à la coupe) et `c` le contexte du plan. Les règles :

- **Tout se calcule depuis le temps.** Utilise `x`, ou `c.t` (le temps du film) pour un mouvement qui continue d’un plan à l’autre. Pas de `task.wait`, d’`os.clock`, de `TweenService`, de `ParticleEmitter` ni de `math.random`. `a.H(i, k)` donne un nombre entre 0 et 1, toujours le même pour les mêmes `i` et `k`.
- **Des pièces prêtées.** `a.put(forme, cframe, taille, couleur, transparence, matière)` pose une pièce pour cette image. Les formes sont `"Block"`, `"Cyl"` (un cylindre dont l’axe est X), `"Orb"` (une sphère qui s’étire) et `"Wedge"`. La matière est le néon si tu ne dis rien, ou `a.SMOOTH`. `a.light(position, couleur, intensité, portée)` pose une lampe et `a.ring(centre, rayon, largeur, segments, couleur, transparence)` un cercle au sol. Ne crée et ne détruis aucune instance dans l’effet : une pièce qui n’est pas redemandée à l’image suivante est rangée toute seule.
- **Le point.** `a.where(e, c, dy)` lit `actor`, `part`, `at` et les décalages communs. Il renvoie la position et l’échelle de l’acteur, ou rien si l’acteur n’est pas dans le plan.
- **Le cadre.** `c.fwd`, `c.right` et `c.up` sont les axes de l’image finale, `c.cf` la position de la caméra, `c.hw` et `c.hh` la demi-largeur et la demi-hauteur du cadre par stud de profondeur. `a.C` lit une couleur `"#RRGGBB"`, `a.V` un point `{x, y, z}`.
- **Un nom libre**, en lettres minuscules. S’il existe déjà dans ce guide, ton effet prend la place de l’autre.
- **Une durée propre** dans `VFX.LIFE` pour un effet qui a une fin. Sans elle, il dure jusqu’à la coupe.

Essaie-le en Edit, avant d’écrire les plans. Colle [controle_plans.luau](../outils/studio/controle_plans.luau) dans `execute_luau`, puis joue 2 s d’un plan libre :

```lua
return _G.FACI_ESSAI({set = "indoor", cam = {from = {0, 5, 13}, look = {0, 4, 0}, fov = 50},
    actors = {Hero = {at = {0, 0, 0}, yaw = 180}}, vfx = {{kind = "sparkring", actor = "Hero"}}}, 2)
```

`_G.FACI_D.apply(0.4)` fige ensuite l’instant 0,4 s pour le regarder de près. Un nom inconnu écrit `VFX: unknown kind` dans la sortie. Une erreur dans le pack écrit `VFX pack` suivi de son nom. Termine par `_G.FACI_CLEAN()` et garde une copie du module dans le dossier `Studio` de ta série.

Pour un geste qui ne sert qu’une fois, le champ `fx = function(lt, t, dur) ... end` d’un plan suffit. Il est appelé à chaque image : calcule le geste à partir de `lt` (secondes depuis le début du plan) et de rien d’autre. Les pièces nécessaires sont posées d’avance dans le décor et seulement déplacées. Remets-les en place dans le plan suivant.
