---
name: facirobloxskills
description: Studio de shorts Roblox « In this town, … ». Vérifie le poste (Python, FFmpeg, Roblox Studio, Obsidian) et les connexions MCP Roblox Studio et ElevenLabs, transforme n’importe quel univers (jeu vidéo, anime, webtoon, film, histoire originale) en série, propose trois pitchs, écrit le script anglais puis pilote la voix Adam, le tournage dans Studio et le montage MP4 vertical. À utiliser pour un setup, « vérifie mon installation », un MCP qui ne répond pas, une nouvelle série ou un nouvel univers, une idée de vidéo, un pitch, un épisode, un script, la voix, le tournage, le montage, la correction d’un rendu ou une reprise.
argument-hint: "[verifier | serie <univers> | pitch | episode | tourner | monter | reprendre]"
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
5. **Le coffre est la mémoire.** Ouvre `Mon studio/Accueil.md` en début de session. Mets-le à jour en fin de session (voir « Fin de session »).
6. **Aucun secret dans le chat.** ElevenLabs se connecte par le MCP, avec la connexion au compte dans le navigateur : aucune clé API n’est nécessaire. Ne demande jamais de clé ni de mot de passe.

## 1 · Vérifier le poste

**Quand.** Au premier message d’une session, et à chaque fois qu’on te dit « vérifie », « setup » ou qu’un outil échoue. Si le message d’ouverture contient déjà le bilan du lanceur, ne relance pas le contrôle local. Passe directement aux connexions.

**Contrôle local.** Lance `SYS outils/verifier.py --json --sans-mcp`. Lis `etapes` (ce qui est prêt) et `prochain_geste`. Pour écrire le bilan dans le coffre, ajoute `--noter`.

**Connexions MCP, depuis la session.** Le script ne voit que la configuration. Ici, tu vois les outils réellement chargés.

| Connexion | Comment la confirmer, gratuitement | Si elle manque |
|---|---|---|
| Roblox Studio | Les outils `mcp__Roblox_Studio__*` existent. Appelle `list_roblox_studios`, puis `get_studio_state` sur la place de la série. En Edit, lis avec `execute_luau` : `game.Players.CharacterAutoLoads`, `workspace.StreamingEnabled` et la présence de `ReplicatedStorage.Cinematic.Director`. Corrige les deux réglages, puis sauvegarde. | Studio doit être ouvert. [Installation § Roblox](../../../guides/Installation.md#connecter-roblox-studio). Ne fais rien dans une autre place que celle de la série. |
| ElevenLabs | Les outils ElevenLabs existent (`creative_generate_speech`…), soit d’un serveur `elevenlabs`, soit du connecteur claude.ai ElevenLabs. Lis le solde avec `account_get_usage`. Cherche Adam avec `creative_list_voices` et compare l’identifiant. | `claude mcp add --transport http elevenlabs https://api.elevenlabs.io/v1/mcp`, puis `/mcp` → elevenlabs → Authenticate. [Installation § ElevenLabs](../../../guides/Installation.md#connecter-elevenlabs) |

**Ce que chaque étape demande.** Ne bloque jamais l’écriture pour un outil qui ne sert que plus tard.

| Étape | Il faut |
|---|---|
| Bible, pitchs, script, devis voix | Claude seulement |
| Enregistrer la voix | MCP ElevenLabs connecté |
| Monter la voix | FFmpeg + FFprobe, Whisper dans `.venv` (le modèle, environ 1,6 Go, se télécharge au premier montage) |
| Rendre le MP4 | FFmpeg + FFprobe, Pillow + Montserrat dans `.venv` |
| Casting, décor, plans, prises | Roblox Studio ouvert + MCP Roblox connecté |
| Bruitages ou musique générés | MCP ElevenLabs, après devis accepté |

**Rends compte en trois lignes** : ce qui est prêt, ce qui bloque quelle étape, et **un seul** geste à faire maintenant. Attends que le créateur l’ait fait avant de donner le suivant. Note dans `Mon studio/Setup.md`, sous « Contrôles dans Claude », la date, la place Studio vue et l’identifiant d’Adam trouvé.

## 2 · Nouvelle série dans un autre univers

1. **Cadre.** Il faut l’univers, le point de vue (qui vit la règle), le ton (comique, tragique, thriller) et le degré de fidélité au canon. Pose seulement les questions qui manquent, en une fois. Si on te dit « propose », choisis toi-même et annonce tes choix.
2. **Fichiers.** Lance `PY outils/projet.py episode <slug> 1`, avec un slug en minuscules et tirets (`hollow-knight`, `jujutsu-kaisen`). La commande crée la bible `Series/<slug>/Serie.md`, la place `Series/<slug>/Studio/Serie.rbxlx` et le dossier `ep01`.
3. **Bible, avant le script.** Remplis `Serie.md` :
   - la règle du monde et ce que la série révélera d’un épisode à l’autre ;
   - pour chaque personnage, ce qui le rend reconnaissable en R6 à trois mètres : coiffure et couleur, tenue, accessoire signature, visage AltiWyre de repos, couleur de sa carte de nom, registre d’Adam ;
   - deux ou trois lieux réutilisables pour le pilote, et ce que la caméra doit y lire ;
   - un motif récurrent (objet, son ou lumière) qui servira d’indice ;
   - les décisions de fidélité : les noms canon gardés, ce qui est inventé. Écris la narration avec tes mots, sans recopier les dialogues de l’œuvre.
4. **⏸ Musiques de l’univers, à chercher par le créateur.** Demande-lui de trouver les musiques de l’anime, du jeu ou de l’univers choisi : la bande originale, ou à défaut des morceaux du même style. Donne-lui une courte liste de ce qu’il faut chercher, avec les titres que tu connais :
   - un thème du quotidien pour l’installation ;
   - un thème de tension ou de mystère pour l’escalade ;
   - le thème d’un personnage pour son entrée ou pour le twist.

   Il dépose les fichiers MP3 ou WAV dans `Series/<slug>/Musiques/`. Ne télécharge aucune musique toi-même. Note chaque morceau dans la bible : titre, œuvre, usage prévu et provenance. Les pitchs et le script peuvent avancer en attendant : seul l’habillage en a besoin.
5. Enchaîne sur les pitchs.

## 3 · Pitchs et script

**Trois pitchs**, dès que l’univers est connu, chacun sous cette forme :

```
Pitch A · <titre court>
Ligne 1 : "In this town, …"
Preuve à l’image : <l’action qui montre la règle sans explication>
Indice qui revient : <objet, geste ou son vu au début puis revu au twist>
Twist (vers 80 %) : <ce que le spectateur comprend, et le mot qui le déclenche>
Dernière réplique : <personnage> — "…"
```

Le twist est écrit en clair pour le créateur. Le spectateur, lui, le découvre à l’image. Laisse choisir, ou combiner.

**Le script retenu** suit [la recette In this town](../../../guides/Histoires.md) :

- 40–60 s, 20–28 lignes courtes. L’accroche tient dans les deux premières secondes.
- Adam narre à la troisième personne, sur un ton grave, rapide et sérieux.
- Chaque réplique a une action visible, lisible sans le son.
- Deux ou trois essais, et chacun coûte plus cher au héros que le précédent.
- La révélation tombe vers 80 %, sur un mot précis. Ce mot donne la coupe, la réaction et le drop musical.
- La dernière réplique appartient à un personnage. Lis-la puis la ligne 1 : la boucle doit prendre un sens nouveau. On coupe net après le dernier mot.

Livre-le en tableau : `# | Qui | Jeu | Texte anglais dit | Affiché (si différent) | Mot de coupe | Image (cadrage, action) | Visage | Son`. Marque le mot du twist et la dernière réplique. Une exception de durée ou de point de vue voulue par le créateur se note dans la fiche.

Ensuite, remplis `EP/script.json` ([format](../../../guides/Production.md#1-créer-le-dossier-et-écrire)). Chaque ligne a `who` et `text`, avec en option :
- `jeu`, l’indication eleven_v4 entre crochets : `[deadpan, flat]`, `[whispers]`, `[excited, epic movie trailer voice]`, `[high voice]` pour un rôle féminin. Elle décrit comment la ligne est dite, pas ce que fait le personnage, et vaut jusqu’à la suivante.
- `prise` (A, B…) : au-delà d’environ 900 caractères, coupe en deux prises à une coupure naturelle.
- `display` : l’orthographe à l’écran quand `text` porte une prononciation (IPA entre barres obliques pour eleven_v4).

Puis enchaîne sur la voix (section 4).

## 4 · Fabriquer

Chaque étape s’arrête sur un point de contrôle montré au créateur. Le détail des commandes est dans [Production](../../../guides/Production.md) et [Studio](../../../guides/Studio.md).

| # | Étape | Commande ou outil | Point de contrôle |
|---|---|---|---|
| 1 | Voix | MCP ElevenLabs, puis `voix.py`. Détail juste en dessous. | Fais écouter `Audio/voice.wav`. Vérifie les fins de mots, le silence avant le twist et que chaque ligne est là. |
| 2 | Casting et décor | MCP Roblox, dans la place de la série | Pour chaque personnage, compare deux ou trois tenues du catalogue sur une planche, puis teste la gagnante sur le rig à côté de ses partenaires. Rig R6, tête classique, décal `face`, attribut `DefaultFace`. Pour le décor, construis d’abord les volumes utiles au mouvement, puis les détails vus par la caméra. **Montre le groupe, un gros plan et le décor en 9:16.** |
| 3 | Plans | `Studio/Shots.lua` avec `D.W(ligne, mot)`, et `Studio/Timing.lua` produit par le montage voix | Recopie-les en Edit dans les ModuleScripts, sauvegarde, puis lance un nouveau Play (Roblox garde les modules en cache). Laisse au moins 4,05 studs entre deux acteurs côte à côte, ou 1,05 stud en profondeur. Teste le début, le milieu et la fin de chaque geste pour repérer les corps qui se traversent. **Montre la planche contact des plans en 9:16.** |
| 4 | Prises | `D.takes(...)`, puis `D.play(2.2, {first, last, hold = 3.2, longHold = 4, speed = 0.25, rotate = true})` avec la capture vidéo | 22,5 s de capture au plus. Garde le noir puis le flash. Compare la durée enregistrée à la durée prévue. Inscris dans `prises.json` le JSON exact renvoyé par `D.play`. |
| 5 | Habillage | `EP/habillage.json` : mots clés rouges, cartes, musique (`"type": "music"`, fichier `../Musiques/<morceau>` trouvé par le créateur à la section 2), bruitages | Si `Musiques/` est vide, rappelle cette étape au créateur avant de monter. Un bruitage marquant toutes les 7 à 10 s. Le drop musical sur le mot du twist. Note la provenance de chaque son. Un son à générer passe par un devis. |
| 6 | Rendu | `PY outils/rendu.py EP N` → `Rendus/vNN/film.mp4` | Planche à 2 images/s, mesure `ebur128` (−14 LUFS, −1,5 dBTP), dernier mot écouté jusqu’au bout, puis la boucle vers la ligne 1. **Présente le MP4 en séparant ce que tu as vu, écouté et mesuré.** |

### La voix, par le MCP ElevenLabs

1. `PY outils/voix.py devis EP` écrit le texte exact de chaque prise dans `Bruts/Voix/prise-A.txt` (puis B…) et compte les caractères.
2. Lis le solde avec `account_get_usage`. Pour chaque prise, demande le prix exact à `creative_generate_speech` avec `estimate_only: true`, `model_id: "eleven_v4"`, `voice_id: "pNInz6obpgDQGcFmaJgB"` et pour `prompt` le contenu exact de `prise-A.txt`. **⏸ Montre le texte, le prix et le solde. Attends le oui.**
3. Après le oui, crée un flow pour l’épisode avec `creative_create_flow`, et note son `flow_id` dans la fiche. Puis, pour chaque prise, appelle `creative_generate_speech` avec les mêmes paramètres, ce `flow_id` et `generations_count: 1`. **Un seul appel par prise.** Ne relance jamais pour réessayer : chaque appel est facturé.
4. Sans vue qui suit la génération, interroge `creative_get_flow_run_status` jusqu’à ce que la prise soit terminée. Récupère ensuite son `full_res_url` avec `creative_get_generations`, qui ne coûte rien.
5. `PY outils/voix.py importer EP A "<full_res_url>" --flux <flow_id> --generation <generation_id>`. Le lien va entre guillemets. Une prise existante est gardée sous `prise-A-ancienne-1.mp3`.
6. `PY outils/voix.py monter EP`. Whisper retrouve chaque mot sur ce PC, puis l’outil coupe, traite (×1,15, bande ×1,3, filtres) et exporte `Audio/voice.wav`, `Audio/timing.json` et `Studio/Timing.lua`. En dessous de 60 % de mots retrouvés, il refuse : la prise ne correspond pas au script.
7. **⏸ Fais écouter.** Note dans le journal le `flow_id` et les crédits réellement dépensés.

Les bruitages suivent le même chemin. Le devis passe par `estimate_only`, puis la génération, puis `creative_get_generations`. Le fichier se range dans le dossier `Audio/` de l’épisode.

## 5 · Pièges déjà rencontrés

| Symptôme | Remède |
|---|---|
| La prise ne montre que le ciel | `Workspace.StreamingEnabled = false`, sauvegarde, refais la prise. |
| L’avatar du créateur est dans le champ | `Players.CharacterAutoLoads = false`. S’il est déjà là, retire-le côté serveur. |
| Une modification du module n’a aucun effet | Cache de `require` : arrête Play, vérifie la source en Edit, relance Play. |
| La prise est plus courte que prévu | Studio coupe vers 30 s ou écrit moins : refais une prise plus courte. |
| Le flash est introuvable | Caméra dans un objet, ou enregistrement lancé trop tard. Dégage la caméra et regarde le début du brut. |
| Le visage est pixelisé au début d’un plan | Texture rechargée après la coupe : contrôle à +0,4 s, puis reprise ciblée. |
| Deux corps se traversent pendant un mouvement | Les poses fixes ne suffisent pas. Vérifie la trajectoire, étage les acteurs en profondeur, refais les plans concernés. |
| La voix aiguë grésille | Filtre avant et après le changement de hauteur. |
| Le dernier mot est coupé | Augmente la marge `apres` de la ligne, remonte la voix et mets à jour le timing. |

## 6 · Reprendre ou corriger

- **Reprendre.** Accueil → fiche de l’épisode → dernier rendu. Avant de tourner, compare la place Studio aux copies locales de `Shots.lua` et `Timing.lua`.
- **Texte, sous-titres, cartes ou son.** Modifie `habillage.json`, puis rends une nouvelle version. Sans nouvelle prise.
- **Jeu ou geste.** Corrige `Shots.lua` en Edit et ne refais que les plans touchés. Donne un nouveau nom à chaque nouvelle prise.
- **Une réplique.** Cherche d’abord dans la prise existante : marges `avant`/`apres`, `pause`, puis remontage. Sinon, mets les lignes à refaire dans une nouvelle lettre de prise (C), puis devis, accord, génération et import. Le reste de l’épisode garde ses prises.

## Fin de session

- **Fiche de l’épisode** : le fichier produit et sa version, le contrôle réellement fait (vu, écouté, mesuré), la décision du créateur et le prochain geste précis (plan, mot, version).
- **Accueil** : la ligne de la série.
- **Journal** : une entrée datée, avec les crédits dépensés.
- **Bible** : une décision qui vaut pour toute la série y est aussi inscrite.
