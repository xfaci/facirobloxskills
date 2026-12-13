# Les effets (VFX)

Le module [VFX.lua](../moteur/VFX.lua) joue **21 effets** dans Studio. Un plan les demande dans sa liste `vfx`, et le Director les place après les acteurs et la caméra :

```lua
{t = D.W(12, 3), set = "night", cam = {...}, actors = {...},
 vfx = {{kind = "aura", actor = "Hero", col = "#59C8FF"}, {kind = "shake", delay = 0.4}}},
```

Les prises sont filmées à 0,25× puis accélérées : un `ParticleEmitter`, un `TweenService` ou un `task.wait` irait quatre fois trop vite au montage. Ici, chaque effet est calculé d’après le temps du film. Il est donc identique à chaque prise, et `D.apply(t)` peut montrer n’importe quel instant. Le moment de les choisir et de les essayer est [l’étape finition](../.claude/skills/facirobloxskills/fiches/finition.md).

## Choisir

| Ce que l’histoire demande | Effets |
|---|---|
| Un pouvoir qui monte, une menace | `aura`, `ring`, `eyes`, `levitate` |
| Une attaque, une décharge | `orb` puis `beam` ou `bolt` |
| Un choc, une chute, une réception | `burst`, `shockwave`, `dust`, avec `shake` ou `punch` |
| Apparaître ou disparaître | `teleport` |
| Une révélation, un personnage mis en valeur | `halo`, `spot`, `glint` |
| Une émotion | `glyphs` (cœurs, « ? », « ! »), `gloom`, `punch` sur le visage |
| L’air du lieu | `fall` (neige, pluie, pétales, feuilles, braises, lucioles, poussière…) |
| Un souvenir, un danger, un rêve | `tint` |

Les valeurs par défaut sont fortes. Sur un gros plan, commence vers la moitié (`n`, `size`, `bright`), puis monte si l’effet se perd.

## Champs communs

Les durées sont en secondes de film et les distances en studs. `sc` désigne l’échelle de l’acteur (1 par défaut). Sa racine se trouve à `3 * sc` au-dessus des pieds.

| Champ | Si omis | Usage |
|---|---|---|
| `kind` | Requis | Nom exact d’un des effets ci-dessous. |
| `delay` | `0` | Début après le raccord du plan. Le temps propre de l’effet vaut le temps local du plan moins `delay`. |
| `dur` | Durée propre indiquée ci-dessous pour huit effets. Sinon, jusqu’à la coupe. | Durée à partir de `delay`. Un effet appartient toujours à son plan. |
| `hold` | Inactif | `true` ignore la durée propre. Une valeur explicite de `dur` reste prioritaire. Pour `shake`, `punch` et `tint`, maintient aussi l’intensité. Pour les autres effets à durée propre, fournir `dur` si leur progression doit atteindre sa fin. |
| `actor` | Aucun | Nom dans `actors`. Le point suit la racine de l’acteur présent dans le plan. |
| `part` | Racine | Nom d’une pièce directement sous le modèle, par exemple `"Head"` ou `"Right Arm"`. Si elle manque, repli sur la racine. Voir les exceptions de `eyes`, `glyphs` et `gloom`. |
| `px`, `py`, `pz` | `0, 0, 0` | Décalage dans les axes de la pièce trouvée, multiplié par `sc`. Sans pièce, ces champs sont ignorés. |
| `dx`, `dy`, `dz` | `0, 0, 0` en position fixe ou sur une pièce | Décalage dans les axes du monde. Sur la racine, seul `dy` est multiplié par `sc`. Sa valeur implicite dépend de l’effet. |
| `at` | Aucun | Point fixe `{x, y, z}` dans le monde, prioritaire sur l’acteur pour le calcul du point. Échelle 1. Pour `fall`, donne directement le centre de la boîte. |
| `col` | Selon le type | Couleur `"#RRGGBB"` ou `Color3`, pour les effets qui lisent ce champ. |

Sur la racine, `dy` vaut `-3` pour `ring`, `shockwave`, `teleport`, `spot`, `dust` et `levitate`, `0.8` pour `halo`, `1.6` pour `glyphs` et `1.5` pour `gloom`. Les autres appels au calcul de point utilisent `0`. `aura` soustrait ensuite `3 * sc` si `actor` est renseigné. Pour placer une aura fixe au sol, utiliser `at` seul.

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

## Un effet qui n’existe pas

Le champ `fx = function(lt, t, dur) ... end` d’un plan est appelé à chaque image. Écris-y un geste calculé à partir de `lt` (secondes depuis le début du plan) et de rien d’autre : pas de `task.wait`, pas de particules, pas de `math.random`. Les pièces nécessaires sont posées d’avance dans le décor et seulement déplacées. Remets-les en place dans le plan suivant.
