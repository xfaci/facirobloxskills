# Du premier épisode au MP4

Toutes les commandes se lancent à la racine du kit. Dans les exemples, **PY** représente `.venv/bin/python` sur Mac et `.venv\Scripts\python.exe` sur Windows. **EP** représente le chemin entre guillemets de l’épisode, par exemple `"Mon studio/Series/ma-serie/ep01"`. Claude remplace ces deux repères dans les commandes.

## 1. Créer le dossier et écrire

Exécute `PY outils/projet.py episode ma-serie 1`. Le dossier de série contient la bible et sa place Studio, le dossier d’épisode contient sa fiche, le découpage, les bruts, l’audio et les rendus. La commande peut être relancée sur le même numéro. Écris avec [la méthode narrative](Histoires.md).

Dans `script.json`, remplis la liste `lines` dans l’ordre. Chaque entrée contient `who` (rôle) et `text` (anglais exactement prononcé). Tu peux préciser `display` pour afficher l’orthographe d’un nom avec le même nombre de mots, `tempo` pour un débit de ligne, `pause` en secondes après la réplique, et `avant` ou `apres` pour conserver davantage de son autour des mots. Les intentions de jeu restent dans la fiche. Pour ajuster la prise, `settings` accepte les paramètres de voix du modèle ElevenLabs, par exemple `stability` et `similarity_boost`.

## 2. Enregistrer et monter Adam

- **Préparer** avec `PY outils/voix.py devis EP`. Claude montre le texte exact, le total des caractères nouveaux et le coût estimé au tarif du modèle de ce compte, reprises comprises. Le créateur accepte le texte et le budget.
- **Enregistrer** avec `PY outils/voix.py generer EP --accord`. L’outil appelle Adam en multilingual v2 et conserve chaque prise brute avec audio encodé et alignement caractère dans **Bruts/Voix**. Il réutilise une prise identique sur relance. Un fichier **.pending** indique un appel au résultat incertain : vérifier l’historique ElevenLabs avant de réessayer et récupérer la prise si possible.
- **Monter** avec `PY outils/voix.py monter EP`. L’outil coupe autour des mots, applique le tempo de ligne (×1,15 par défaut), égalise la ligne puis filtre et accélère la bande à ×1,3. Il recale les mots et exporte **Audio/voice.wav**, **Audio/timing.json** et **Studio/Timing.lua**. Écoute les attaques, les fins de syllabes et les pauses. Pour un raccord réutilisant le brut, ajuste la pause ou les marges et relance uniquement le montage. Écoute la voix finale avant d’envoyer Timing dans Studio.

Relever le coût réel sur le compte si la réponse API ne l’indique pas. Si tu as déjà des voix montées et des repères fiables, tu peux fournir directement ces trois fichiers. Dans `timing.json`, `duration` correspond au WAV, `lines` contient les lignes dans l’ordre et `words` contient pour chacune `text`, `start`, `end` en secondes du film.

## 3. Construire, répéter et tourner

[Le guide du moteur](Studio.md) accompagne le casting R6, les décors, les changements d’expression et les prises. Pour chaque coupe importante, consigne dans le découpage la ligne, le mot et le résultat recherché. Renseigne **prises.json** avec les fichiers effectivement retenus.

## 4. Monter cartes, sous-titres, musique et sons

Édite `habillage.json`. Les quatre champs sont `keywords`, `cards`, `audio` et `end_card`.

| Champ | Contenu |
|---|---|
| keywords | Liste de mots à afficher en rouge #EC1C24, sans ponctuation. Les autres mots sont blancs, en Montserrat ExtraBold avec contour noir et ombre, autour de 64 % de la hauteur. |
| cards | Chaque carte possède name, tag, color (couleur hexadécimale), line et word (indices à partir de 1). Le bandeau du nom et celui du rôle entrent par la gauche avec un décalage. Durée de lecture par défaut 1,8 s. Éloigne les cartes des visages et de la fin de la vidéo. |
| audio | Une entrée par musique ou bruitage. Donne file (chemin relatif à EP), gain_db, line et word ou at (seconde absolue). Champs facultatifs : source (départ dans le fichier), offset (décalage de l’attaque), duration, fade_in et fade_out, en secondes. Choisis le motif du point de vue et ménage un silence à la rupture. |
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

## 5. Rendre, contrôler et reprendre

Exécute `PY outils/rendu.py EP 1` pour **Rendus/v01/film.mp4**. Pour une retouche, utilise 2, puis 3. L’outil détecte le flash, enlève le préchauffage, remet la prise à la vitesse du film, additionne les images sur la chronologie cumulative, mixe vers **−14 LUFS / −1,5 dBTP** et incruste les cartes et sous-titres. Il joint au MP4 le manifeste et les réglages de cette version.

Regarde le MP4 vertical, écoute-le au casque puis sur téléphone. Vérifie les mots rouges, les noms propres, les cartes, les mains et les transitions. Mesure le mix final avec `ffmpeg -i film.mp4 -af ebur128=peak=true -f null -` et lis les valeurs intégrées et la crête. L’inspection technique et la décision du créateur sont deux états distincts dans la fiche. Relie le rendu dans Obsidian par un lien relatif, par exemple `[MP4 v01](Rendus/v01/film.mp4)`, puis actualise l’accueil et le journal.

| Symptôme | Premier contrôle |
|---|---|
| Ciel seul / avatar dans le cadre | Vérifie StreamingEnabled et CharacterAutoLoads dans la place d’édition, sauvegarde et relance Play. |
| Plan inchangé après correction | Relis le module de la bonne place en Edit et redémarre Play pour vider le cache. |
| Flash absent | Regarde le début du brut, le cadrage de la caméra et le moment de démarrage de l’enregistrement. |
| Dernier mot tronqué | Écoute le brut, augmente la marge apres, remonte la voix et mets à jour le timing et les prises affectées. |
| Décalage après une retouche | Vérifie ensemble voice.wav, timing.json, Timing.lua, le découpage et le manifeste de cette version. |
