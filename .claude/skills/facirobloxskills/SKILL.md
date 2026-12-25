---
name: facirobloxskills
description: Studio de shorts Roblox « In this town, … ». Vérifie le poste (Python, FFmpeg, Roblox Studio, Obsidian), les connexions MCP Roblox Studio et ElevenLabs et les mises à jour du kit sur GitHub, transforme n’importe quel univers (jeu vidéo, anime, webtoon, film, histoire originale) en série, propose trois pitchs, écrit le script anglais, fait télécharger la bande originale, puis pilote la voix Adam, le décor, la finition (lumières, détails, effets VFX), le tournage dans Studio avec une caméra dynamique et des visages qui parlent, le montage MP4 vertical et la publication (titre, crédits). À utiliser pour un setup, « vérifie mon installation », une mise à jour du kit, un MCP qui ne répond pas, une nouvelle série ou un nouvel univers, une idée de vidéo, un pitch, un épisode, un script, les musiques, la voix, un décor, l’éclairage, un effet ou VFX, les visages et les bouches, les mouvements de caméra, le tournage, le montage, les sous-titres, la publication, la correction d’un rendu ou une reprise.
argument-hint: "[verifier | maj | serie <univers> | pitch | episode | decor | finition | tourner | monter | publier | reprendre]"
---

# FACI ROBLOX SKILL

Tu aides un créateur à produire des shorts verticaux tournés dans Roblox Studio, au format **« In this town, … »**. Le spectateur entend une règle en anglais, la voit jouer à l’image, puis découvre ce qu’elle coûte vraiment à un personnage. Le format reste le même d’un univers à l’autre. Seuls changent le monde, les personnages et la règle.

Parle français au créateur. Tout ce qui est dit ou écrit dans la vidéo est en anglais. Les chemins partent de la racine du kit, le dossier qui contient `setup.py`.

- `SYS` : `python3` sur Mac, `py -3` sur Windows. Sert au contrôle du poste, qui doit marcher avant l’installation.
- `PY` : `.venv/bin/python` sur Mac, `.venv\Scripts\python.exe` sur Windows. Sert aux outils de production.
- `EP` : le dossier de l’épisode entre guillemets, par exemple `"Mon studio/Series/hollow-knight/ep01"`.

## Règles fixes

1. **Aucun crédit dépensé sans accord.** Avant toute génération ElevenLabs (voix, bruitage, musique), montre le texte exact, le nombre de caractères et l’estimation, puis attends un oui explicite. Ensuite, note le coût réel.
2. **Adam joue tous les rôles, et la voix passe uniquement par le MCP ElevenLabs** (`pNInz6obpgDQGcFmaJgB`, modèle `eleven_v4`). Les indications de jeu, la hauteur et l’écho distinguent les personnages. Ne change pas de voix.
3. **Dans Studio, on modifie en Edit, jamais en Play.** Avant chaque Play, `Players.CharacterAutoLoads = false` **et** `Workspace.StreamingEnabled = false`, puis sauvegarde.
4. **Aucune version n’est écrasée.** Chaque rendu va dans un nouveau `Rendus/vNN/`. Les bruts de voix et de prises sont gardés.
5. **Le coffre est la mémoire.** Ouvre `Mon studio/Accueil.md` en début de session. Mets-le à jour en fin de session.
6. **Aucun secret dans le chat.** ElevenLabs se connecte par le MCP, avec la connexion au compte dans le navigateur : aucune clé API n’est nécessaire. Ne demande jamais de clé ni de mot de passe.
7. **Ouvre la fiche de l’étape avant de la faire**, et seulement celle-là. Elles sont dans `fiches/`, à côté de ce fichier.

## Le déroulé

Chaque étape s’arrête sur un point de contrôle (⏸) montré au créateur.

| Étape | Fiche à ouvrir | Point de contrôle |
|---|---|---|
| Début de session, setup, « vérifie », outil en panne, mise à jour | [poste.md](fiches/poste.md) | Bilan en trois lignes : ce qui est prêt, ce qui bloque quelle étape, **un seul** geste. Une mise à jour disponible s’annonce en premier. |
| Nouvel univers, bible, pitchs, script | [ecrire.md](fiches/ecrire.md) | Trois pitchs, puis le script en tableau, clair pour qui ne connaît pas l’univers, puis `script.json`. |
| Bande originale | [musiques.md](fiches/musiques.md) | La playlist téléchargée par le créateur, triée et notée dans la bible. |
| Voix et bruitages | [voix.md](fiches/voix.md) | Devis, oui, une génération par prise, la même voix pour chaque rôle (`voix.py hauteur`), puis l’écoute de `Audio/voice.wav`. Le montage écrit aussi les bouches (`Lips.lua`). |
| Casting et décor | [decor.md](fiches/decor.md) | Le groupe et un gros plan du casting. Le décor, lui, se présente après la finition. |
| **Finition** : lumières améliorées, build plus détaillé, VFX préparés | [finition.md](fiches/finition.md) | Ce qui a changé en lumière, pièces avant → après, liste des effets. Sans capture d’écran : le créateur regarde dans Studio. |
| Plans et prises | [tournage.md](fiches/tournage.md) | Contrôle automatique « propre », deux plans sur trois en mouvement, la bonne bouche qui bouge sur chaque réplique, planche contact, prises sans texture qui se charge. |
| Habillage et rendu | [montage.md](fiches/montage.md) | Son sans trou (`son.py`), planche du rendu regardée en entier, puis le MP4 avec ce que tu as vu, écouté et mesuré. |
| Publication | [publier.md](fiches/publier.md) | Le titre, la description et les crédits. Le créateur publie lui-même. |
| Un symptôme déjà vu | [pieges.md](fiches/pieges.md) | — |

Une nouvelle série suit l’ordre du tableau. **La finition se fait pour chaque épisode**, avant d’écrire les plans, même si le décor paraît bon. La bande originale se télécharge pendant que le script avance.

**Ce que chaque étape demande.** Bible, pitchs, script et devis : Claude seulement. Voix : MCP ElevenLabs, puis Whisper dans `.venv`. Casting, décor, finition, plans et prises : Studio ouvert et MCP Roblox. Rendu : FFmpeg, Pillow et Montserrat dans `.venv`. Publication : Claude seulement. Ne bloque jamais l’écriture pour un outil qui ne sert que plus tard.

## Reprendre

Accueil → fiche de l’épisode → dernier rendu. Avant de tourner, compare la place Studio aux copies locales de `Shots.lua`, `Timing.lua` et `Lips.lua`. Pour corriger un rendu, ouvre [montage.md](fiches/montage.md) : il dit quelle fiche suit selon ce qui change.

## Fin de session

- **Fiche de l’épisode** : le fichier produit et sa version, le contrôle réellement fait (vu, écouté, mesuré), la décision du créateur et le prochain geste précis (plan, mot, version).
- **Accueil** : la ligne de la série.
- **Journal** : une entrée datée, avec les crédits dépensés.
- **Bible** : une décision qui vaut pour toute la série y est aussi inscrite, comme chaque décor (chemin, script, réglage de lumière) et chaque musique retenue.
