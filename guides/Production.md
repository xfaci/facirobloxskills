# Du premier épisode au MP4

Toutes les commandes se lancent à la racine du kit. Dans les exemples, **PY** représente `.venv/bin/python` sur Mac et `.venv\Scripts\python.exe` sur Windows. **EP** représente le chemin entre guillemets de l’épisode, par exemple `"Mon studio/Series/ma-serie/ep01"`. Claude remplace ces deux repères dans les commandes.

## 1. Créer le dossier et écrire

Exécute `PY outils/projet.py episode ma-serie 1`. Le dossier de série contient la bible et sa place Studio, le dossier d’épisode contient sa fiche, le découpage, les bruts, l’audio et les rendus. La commande peut être relancée sur le même numéro. Écris avec [la méthode narrative](Histoires.md).

Dans `script.json`, remplis la liste `lines` dans l’ordre. Chaque entrée contient `who` (rôle) et `text` (l’anglais exactement prononcé, sans crochets). Champs facultatifs :

| Champ | Rôle |
|---|---|
| `jeu` | Indication de jeu eleven_v4, placée entre crochets devant la ligne : `deadpan, flat`, `whispers`, `excited, epic movie trailer voice`, `high voice` pour un rôle féminin. Elle décrit la façon de dire, pas l’action, et vaut jusqu’à la suivante. |
| `prise` | Lettre de la prise (A par défaut). Une lettre par rôle garde la même voix à chaque personnage. Au-delà d’environ 900 caractères, coupe une prise en deux à une coupure naturelle. Une ligne à refaire seule passe dans une nouvelle lettre. |
| `display` | Orthographe à l’écran, avec le même nombre de mots que `text`, quand `text` porte une prononciation (IPA entre barres obliques pour eleven_v4). |
| `tempo` | Débit de la ligne au montage, ×1,15 par défaut. |
| `pause` | Silence après la ligne, en secondes : 0,10 par défaut, 0,22 avant la dernière réplique. |
| `avant`, `apres` | Marge de son gardée autour des mots, 0,06 et 0,12 s par défaut. |
| `bouche` | `false` pour une pensée ou une voix hors champ : personne ne bouge les lèvres sur cette ligne. |
| `pitch`, `echo` | Hauteur en demi-tons et écho. La dernière ligne reçoit par défaut +5 demi-tons et un écho 55/110 ms. Pour un autre rôle masculin, essaie `pitch` 1.5. |

```json
{"lines": [
  {"who": "Adam", "jeu": "deadpan, flat", "text": "In this town, nobody ever leaves the bakery."},
  {"who": "Adam", "text": "Except on Tuesdays."},
  {"who": "Baker", "jeu": "whispers", "text": "It's Tuesday."}
]}
```

## 2. Enregistrer et monter Adam

La voix passe uniquement par le MCP ElevenLabs, avec Adam (`pNInz6obpgDQGcFmaJgB`) en `eleven_v4`. Une prise contient plusieurs lignes, une par réplique : Adam garde ainsi le même souffle d’une phrase à l’autre.

1. **Devis.** `PY outils/voix.py devis EP` écrit le texte exact de chaque prise dans **Bruts/Voix/prise-A.txt** et compte ses caractères. Une prise déjà importée avec le même texte est signalée : il n’y a rien à payer.
2. **Prix exact.** Claude lit le solde (`account_get_usage`), puis demande le prix de chaque prise à `creative_generate_speech` avec `estimate_only: true`. Le créateur valide le texte et le prix.
3. **Génération.** Après ce oui, Claude crée un flow pour l’épisode et lance une génération par prise, avec le contenu exact de `prise-A.txt`. Il ne relance jamais un appel pour réessayer : chaque appel est facturé.
4. **Import.** Claude récupère le lien du fichier avec `creative_get_generations` (gratuit), puis lance `PY outils/voix.py importer EP A "<lien>" --flux <flow_id> --generation <id>`. L’outil range **Bruts/Voix/prise-A.mp3** avec sa fiche. Une prise remplacée est gardée sous `prise-A-ancienne-1.mp3`. Si le lien a expiré, `creative_get_generations` en donne un nouveau.
5. **Montage.** `PY outils/voix.py monter EP`. Whisper retrouve chaque mot de la prise sur ton ordinateur, puis l’outil coupe autour des mots, applique le tempo de ligne, égalise, puis filtre et accélère la bande à ×1,3. Il exporte **Audio/voice.wav**, **Audio/timing.json** et **Studio/Timing.lua**. Les mots que Whisper n’a pas reconnus sont placés entre leurs voisins. En dessous de 60 % de mots retrouvés, l’outil refuse : la prise ne correspond pas au script.

6. **Hauteur.** `PY outils/voix.py hauteur EP` mesure chaque réplique sur la voix montée et la compare à la hauteur médiane de son rôle. Au-delà de 2,5 demi-tons d’écart (`--marge` pour changer), la réplique est signalée : écoute-la, puis choisis une autre lecture ou une nouvelle prise. Le décalage demandé par `pitch` ne compte pas comme un écart.

**La même voix pour chaque rôle.** Une seule indication de jeu par rôle, reprise mot pour mot. Dès qu’un rôle a plus de deux ou trois répliques, donne la même lettre `prise` à toutes ses lignes : il est enregistré d’un seul souffle, pour le même prix. `pitch` et `tempo` se règlent pour tout un rôle, jamais pour rattraper une réplique : c’est ce qui donne une voix de robot.

Si le texte d’une prise change après l’import, le montage refuse : refais le devis et une nouvelle prise. Pour une ligne mal coupée, ajuste d’abord `avant`, `apres` ou `pause` et relance seulement le montage. Écoute les attaques, les fins de syllabes et la pause qui précède le twist avant d’envoyer Timing dans Studio. Note dans la fiche le `flow_id` et les crédits réellement dépensés.

Si tu as déjà des voix montées et des repères fiables, tu peux fournir directement ces trois fichiers. Dans `timing.json`, `duration` correspond au WAV, `lines` contient les lignes dans l’ordre et `words` contient pour chacune `text`, `start`, `end` en secondes du film.

## 3. Construire, répéter et tourner

[Le guide du moteur](Studio.md) accompagne le casting R6, les décors, les changements d’expression et les prises. Pour chaque coupe importante, consigne dans le découpage la ligne, le mot et le résultat recherché. Renseigne **prises.json** avec les fichiers effectivement retenus.

## 4. Monter cartes, sous-titres, musique et sons

Édite `habillage.json`. Ses champs sont `keywords`, `cards`, `audio`, `end_card` et, si tu le veux, `subtitles`.

| Champ | Contenu |
|---|---|
| keywords | Liste de mots à afficher en rouge #EC1C24, sans ponctuation. Les autres mots sont blancs, en Montserrat ExtraBold avec contour noir et ombre, autour de 64 % de la hauteur. |
| cards | Chaque carte possède name, tag, color (couleur hexadécimale), line et word (indices à partir de 1). Le bandeau du nom et celui du rôle entrent par la gauche avec un décalage. Durée de lecture par défaut 1,8 s. Éloigne les cartes des visages et de la fin de la vidéo. |
| audio | Une entrée par musique ou bruitage. Donne file (chemin relatif à EP), gain_db, line et word ou at (seconde absolue). Champs facultatifs : source (départ dans le fichier), offset (décalage de l’attaque), duration, fade_in et fade_out, en secondes. Choisis le motif du point de vue et ménage un silence à la rupture. |
| subtitles | `"groups"` : deux à quatre mots à la fois, avec leur ponctuation, sur une ou deux rangées, à 68 % de la hauteur et à l’écart des boutons de droite. Un groupe ne passe jamais d’une phrase à l’autre. `"words"` ou rien : un mot à la fois, à 64 %. Les mots clés sont rouges dans les deux cas. |
| end_card | Laisser vide pour la boucle immédiate. Pour un carton en deux lignes, séparer par un trait vertical, par exemple FOLLOW FOR&#124;PART 2. Prévoir un silence final dans pause de la dernière ligne pour sa lecture. |

Formes d’entrées à adapter au récit :

```json
{
  "keywords": [],
  "cards": [{"name": "NOM DU PERSONNAGE", "tag": "SON RÔLE", "color": "#7D54AA", "line": 1, "word": 1}],
  "audio": [{"file": "Audio/entree-carte.wav", "gain_db": -14, "line": 1, "word": 1, "offset": 0}],
  "end_card": ""
}
```

Utilise les fichiers audio du créateur et indique leur provenance dans la fiche. Ouvre l’image avec les deux bandeaux et les sous-titres simultanés. Place le bruit de carte sur son entrée. Écoute le dialogue sur la musique, puis la jonction dernière syllabe → premier mot.

**Mix « In this town ».** Ajoute `"type": "music"` aux entrées musicales. Commence avec un gain de −14 dB, puis équilibre à l’écoute pour placer le lit environ 14 dB sous la voix. Le moteur baisse ce lit de 7 dB sur les mots (attaque 20 ms, retour 250 ms). Place le drop musical sur le mot du twist. Garde la musique sous la dernière réplique et termine par un fondu court via `fade_out`. Les SFX et les anciennes pistes sans type gardent leur gain.

**Un son sans trou.** Trois couches : de la musique sur 90 % du film au moins, un fond d’ambiance du lieu sous chaque scène, et deux à trois bruitages par plan, un par geste visible. Avant de rendre, `PY outils/son.py EP` refait le mixage sans la voix et donne la part du film sous musique, les passages de 0,4 s ou plus où l’accompagnement tombe à plus de 26 dB sous la voix (`--seuil` pour changer), avec la réplique concernée, et les plans sans bruitage. Tant que l’épisode n’est pas tourné, il compte par réplique.

## 5. Rendre, contrôler et reprendre

Exécute `PY outils/rendu.py EP 1` pour **Rendus/v01/film.mp4**. Pour une retouche, utilise 2, puis 3. L’outil détecte le flash, enlève le préchauffage, remet la prise à la vitesse du film, additionne les images sur la chronologie cumulative, mixe vers **−14 LUFS / −1,5 dBTP** et incruste les cartes et sous-titres. Il joint au MP4 le manifeste et les réglages de cette version.

`PY outils/planche.py EP 1` écrit `Rendus/v01/planche-1.jpg`, puis 2, 3… : trois images par plan (début, milieu, fin), douze plans par planche, chacune avec le numéro de son plan. Regarde-les toutes avant d’envoyer le film : corps traversé, caméra bouchée, visage caché, texture pas encore chargée, texte sur un visage. Revois chaque défaut en mouvement et note plan, mot et correction. Regarde le MP4 vertical, écoute-le au casque puis sur téléphone. Vérifie les mots rouges, les noms propres, les cartes, les mains et les transitions. Mesure le mix final avec `ffmpeg -i film.mp4 -af ebur128=peak=true -f null -` et lis les valeurs intégrées et la crête. L’inspection technique et la décision du créateur sont deux états distincts dans la fiche. Relie le rendu dans Obsidian par un lien relatif, par exemple `[MP4 v01](Rendus/v01/film.mp4)`, puis actualise l’accueil et le journal.

| Symptôme | Premier contrôle |
|---|---|
| Ciel seul / avatar dans le cadre | Vérifie StreamingEnabled et CharacterAutoLoads dans la place d’édition, sauvegarde et relance Play. |
| Plan inchangé après correction | Relis le module de la bonne place en Edit et redémarre Play pour vider le cache. |
| Flash absent | Regarde le début du brut, le cadrage de la caméra et le moment de démarrage de l’enregistrement. |
| Dernier mot tronqué | Écoute le brut, augmente la marge apres, remonte la voix et mets à jour le timing et les prises affectées. |
| Voix qui change d’une réplique à l’autre | `voix.py hauteur`, puis une prise par rôle et une nouvelle prise pour les répliques signalées. |
| Passage vide à l’oreille | `son.py` : ajoute une ambiance ou un bruitage dans chaque trou, prolonge la musique. |
| Décalage après une retouche | Vérifie ensemble voice.wav, timing.json, Timing.lua, le découpage et le manifeste de cette version. |
