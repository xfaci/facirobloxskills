# Fiche · Finition : lumière, détails et effets

Cette étape suit le décor et précède les plans. **Elle ne se saute jamais** : un premier décor est toujours trop vide et trop plat, et un effet inventé pendant le tournage se voit. Fais les trois passes dans l’ordre, dans chaque lieu de l’épisode. Pour un lieu déjà fini dans un épisode précédent, ne reprends que les nouveaux cadrages et les effets.

**Point de départ.** Lance `_G.FACI_AUDIT("Decors.<Nom>")` ([audit](decor.md#le-contrôle)) et note les chiffres : pièces, couleurs, lampes, lampes avec ombres, écritures. Relis le script et liste les cadrages prévus dans ce lieu, avec le mouvement de caméra de chacun ([guide](../../../../guides/Camera.md)) : c’est eux que tu améliores, pas le décor vu d’en haut. Une orbite ou un travelling montre plus de décor qu’un plan fixe.

## Passe 1 · Améliorer la lumière

Prends les cadrages un par un, avec l’endroit où l’acteur se tient.

- **Une image de référence** : pour un univers existant, ouvre une image officielle de la scène et reprends sa lumière (direction, teinte, contraste). Une description écrite ne suffit pas.
- **L’ambiance du lieu** : dehors, `sun`, `dusk` ou `moon`, avec `lat` pour tourner le soleil vers la façade filmée et `glow` pour les fenêtres allumées ; dedans, ambiant sombre et lampes du lieu ([réglages](../../../../guides/Studio.md)).
- **Trois lumières par visage** : une principale de côté, une contre-lumière derrière qui détache les cheveux, un débouchage faible sans ombre. Le plus sûr : donne `key` et `rim` au réglage du lieu, le Director les pose à chaque plan sur ce que la caméra regarde. Choisis le côté de la principale d’après la source visible du lieu (`keylight = {side = 1}`), et la couleur de la contre-lumière d’après l’accent du lieu (néon, couchant, écran). Lampes de la pièce vers 40 % quand ces projecteurs sont allumés.
- **Un visage noir à contre-jour** : l’effet `fill`, une lampe invisible accrochée à l’acteur ([effets](../../../../guides/Effets.md)).
- **Lampe d’appoint** : si un visage reste brun ou gris, pose une PointLight sans ombre sur une pièce invisible, éteinte par défaut (`Decors.Salle.Appoint1`), et allume-la avec `lights`, dans les plans qui en ont besoin ou dans le réglage du lieu. Chaque plan repart de l’état enregistré dans la place.
- **Des zones** : une flaque claire où l’action se passe, des coins plus sombres autour, un fond qui n’a ni la même force ni la même teinte que les acteurs. Un lieu éclairé partout pareil est plat.
- **Une ambiance par moment de l’histoire** : en plus du réglage normal du lieu, prépare dans `Config.sets` celui du twist ou de la scène la plus tendue (plus sombre, plus froid, une seule source), et le mot sur lequel il tombe.
- **Attends avant de juger** : après un saut de caméra, la lumière met 5 à 6 s à se poser. Pose la caméra, attends 7 s, regarde. Un lieu jugé trop sombre à l’arrivée est souvent brûlé.
- **La force**, mesurée sur nos décors. Au-dessus, l’image brûle :

| Source | Brightness |
|---|---|
| Lampe ou plafonnier d’une pièce | 0,3 à 0,55 |
| Lampadaire, néon dehors la nuit | 1 |
| Projecteur, fenêtre en plein jour | 1,5 |

## Passe 2 · Construire plus en détail

Vise **100 à 200 pièces de plus par lieu**, toutes dans le champ d’un cadrage prévu. Deux de nos décors, repassés de cette façon, en ont reçu 111 et 183.

Pour chaque cadrage, ajoute quelque chose à ces cinq endroits : **devant** l’acteur, **à côté** de lui, **derrière** lui, **au-dessus** de sa tête, **au sol**. Puis :

- **Les bords** : plinthes, cadres de portes et de fenêtres, joints, poignées, interrupteurs, prises, câbles, tuyaux. Un mur ne touche jamais le sol sans rien entre les deux.
- **L’usure** : taches, coins abîmés, affiches un peu de travers, dalles et planches de teintes voisines. Tourne les objets de quelques degrés : rien n’est aligné au cordeau.
- **La vie** : ce que quelqu’un vient de laisser (sac, tasse, veste sur une chaise, cahier ouvert). Choisis des objets qui disent à qui appartient le lieu.
- **L’histoire** : l’indice du twist est visible, à sa place, dès sa première apparition.
- **Les écritures**, en anglais, lisibles en une seconde. Une vitre en `Glass` cache les textes et les pièces transparentes placés derrière elle : utilise un SmoothPlastic à 0,75 de transparence.

Garde libres les trajets des acteurs, ceux de la caméra et les 4 studs derrière elle. Reporte chaque ajout dans `Studio/decors/<Nom>.luau`.

## Passe 3 · Préparer les effets

Le kit joue 52 effets dans Studio : aura, éclair, onde de choc, téléportation, halo, neige, pétales, braises, cœurs, secousse, flamme, fumée, vapeur, brume d’une pièce, explosion, feu d’artifice, rayons de lumière, givre, fantôme, cercle magique, coup d’épée, bouclier, foudre, soin, scintillement d’une entrée, coup de pinceau entre deux plans… [Le guide des effets](../../../../guides/Effets.md) donne la liste, les réglages et des recettes.

0. **Fidèle à l’œuvre** : pour un pouvoir ou un effet connu, regarde une image officielle avant de choisir la forme et la couleur. Si aucun effet du kit ne lui ressemble, écris celui de la série dans un module `Pack<Serie>VFX` ([guide](../../../../guides/Effets.md#les-effets-de-ta-série)).
1. **Relis le script ligne par ligne** et remplis le tableau « Effets » de `Episode.md` (crée-le s’il manque) : ligne et mot, effet, acteur ou lieu, couleur, ce qu’il raconte, bruitage qui l’accompagne. Chaque effet a son bruitage, choisi pour cet univers et rangé sous le même nom. Un effet montre un pouvoir, un choc, une émotion ou l’air du lieu. S’il ne raconte rien, il saute.
2. **Dose.** Un seul effet fort à la fois, et le plus fort est gardé pour le twist. Une couleur par pouvoir ou par personnage, notée dans la bible. Un `fall` discret (poussière, pluie, pétales) fait vivre un lieu à lui seul.
3. **Protège les visages.** L’expression passe avant l’effet. Les rayons plein cadre et l’étoile d’impact sur un visage en gros plan ont été refusés chez nous : un `punch` ou un zoom sur l’expression marche mieux.
4. **Essaie chaque effet** dans son lieu, en Edit, avec [controle_plans.luau](../../../../outils/studio/controle_plans.luau), avant même d’avoir écrit les plans. Remplace l’acteur, les positions et le réglage par ceux du lieu :
   ```lua
   return _G.FACI_ESSAI({set = "indoor", cam = {from = {0, 5, 13}, look = {0, 4, 0}, fov = 50},
       actors = {Hero = {at = {0, 0, 0}, yaw = 180}}, vfx = {{kind = "teleport", actor = "Hero"}}}, 2)
   ```
   Beaucoup d’effets apportent leur propre lampe : si le visage brûle, baisse `bright`. Note les valeurs retenues dans le tableau, puis `_G.FACI_CLEAN()`.
5. **Jamais de ParticleEmitter, de Tween ou de script d’effet** venu d’un pack : les prises sont filmées à 0,25× puis accélérées, ils iraient quatre fois trop vite. Pour la fumée d’un accessoire, règle `TimeScale` de l’émetteur sur 0,25, la vitesse de la prise.

Place créée avant cette version : Studio fermé, `PY outils/place.py --maj "<chemin>/Serie.rbxlx"` met le moteur à jour (effets, lumières, bouches) sans toucher au casting, aux décors ni aux réglages.

## Le contrôle

Relance l’audit. Il n’a plus d’alerte, ou tu sais dire pourquoi tu la gardes, et les chiffres ont monté. Inscris la finition dans la section « Décors » de la bible.

**⏸ Présente la finition** en trois lignes, sans capture d’écran :
- **Lumière** : ce qui a changé, cadrage par cadrage, et l’ambiance du twist.
- **Détails** : pièces avant → après, et les objets qui racontent quelque chose.
- **Effets** : la liste, avec la ligne du script et la couleur.

Propose-lui de regarder dans Studio : tu lances `_G.FACI_ESSAI(...)` pour l’effet de son choix. Attends son avis avant d’écrire [les plans](tournage.md).
