```
  ███████╗ █████╗  ██████╗██╗    R O B L O X   S K I L L
  ██╔════╝██╔══██╗██╔════╝██║    ───────────────────────
  █████╗  ███████║██║     ██║    « In this town, … »
  ██╔══╝  ██╔══██║██║     ██║    ton univers, ta règle, ton twist
  ██║     ██║  ██║╚██████╗██║    Adam · Roblox Studio · MP4 9:16
  ╚═╝     ╚═╝  ╚═╝ ╚═════╝╚═╝    FACI ROBLOX SKILL · v1.4.0

  UNIVERS ━━▶ SCRIPT ━━▶ VOIX ━━▶ STUDIO ━━▶ HABILLAGE ━━▶ MP4
```

**Tu choisis un univers. Claude écrit, Adam raconte, Roblox Studio filme, et le kit monte ton short.**

Un jeu vidéo, un anime, un webtoon ou ton propre monde : Claude en tire trois règles **« In this town, … »**. Celle que tu choisis devient une histoire de 40 à 60 secondes, avec un indice visuel, un twist vers 80 % et une dernière réplique jouée par un personnage, qui relance la boucle.

## Qui fait quoi

```
  TOI                             CLAUDE + LE KIT
  ─────────────────────────       ──────────────────────────────────────────
  1  tu donnes un univers   ──▶   3 pitchs « In this town, … »
  2  tu choisis un pitch    ──▶   la bible de la série et le script anglais
  3  tu télécharges l’OST   ──▶   les thèmes triés : quotidien, tension, héros
  4  tu valides le devis    ──▶   la voix d’Adam, montée et minutée au mot
  5  tu valides le casting  ──▶   décor détaillé et éclairé, plans et prises
  6  tu regardes le MP4     ──▶   cartes, sous-titres, musique, export 9:16
```

Rien n’est payé sans ton accord : Claude te montre le texte exact et le prix en crédits donné par ElevenLabs avant chaque enregistrement. La voix passe par le MCP ElevenLabs, sans clé API.

## Démarrer en 3 étapes

1. **[Télécharge le kit](https://github.com/xfaci/facirobloxskills/releases/latest)** et extrais tout le ZIP.
2. **Double-clique** sur `Setup-Mac.command` (Mac) ou sur `Setup-Windows.cmd` (Windows).
3. **Suis Claude.** Le lanceur a vérifié ton ordinateur. Claude te guide un geste à la fois pour ce qui manque, puis te demande quel univers filmer.

Il te faut seulement **Claude Code** et **Python 3.10+**. Le reste, le lanceur l’installe ou te dit où cliquer. Pour revenir le lendemain, rouvre le même lanceur.

## Ce que tu vois au lancement

Le lanceur vérifie tout ton poste : la version du kit face à la dernière release GitHub, les outils de montage, Whisper pour minuter la voix, Roblox Studio et son pont MCP, Obsidian, connexions MCP Roblox et ElevenLabs. Aucune clé API à copier : ElevenLabs se connecte par ton compte. Tu sais tout de suite ce que tu peux faire et quel est le prochain geste.

```
━━ POSTE ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ✔  Python 3.10+         Python 3.12.8
  ✔  Claude Code + skill  2.1.30 (Claude Code) · terminal
  ✔  Kit à jour           v1.4.0, la dernière version publiée
  ✔  FFmpeg + FFprobe     ffmpeg version 7.1
  ✔  Pillow + Montserrat  Environnement .venv du kit
  ✔  Whisper (minutage)   faster-whisper et son modèle présents

━━ CONNEXIONS MCP ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ✔  MCP Roblox Studio    Roblox_Studio : connecté
  ✖  MCP ElevenLabs       elevenlabs : connexion au compte à faire
     └▶ Dans Claude, tape /mcp, choisis elevenlabs puis Authenticate.

━━ PRÊT POUR ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ✔ écrire    ✖ voix    ✔ tournage    ✔ montage

━━ PROCHAIN GESTE ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
  ▶ Dans Claude, tape /mcp, choisis elevenlabs puis Authenticate.
```

`✔` prêt · `!` conseillé · `?` à confirmer dans Claude · `✖` bloquant pour l’étape indiquée. Tu peux écrire une histoire même si tout le reste manque encore.

## Ton premier épisode

Dans Claude, ouvert dans le dossier du kit :

> /facirobloxskills Je veux un In this town dans Hollow Knight. Propose-moi trois pitchs.

Le kit comprend le moteur R6, **25 expressions du facepack AltiWyre**, **21 effets** (aura, éclair, téléportation, neige, pétales…), la voix **Adam**, les **title cards** animées et les sous-titres mot à mot en **Montserrat ExtraBold**. L’export est un MP4 **1080 × 1920, 30 images/s**.

## Les commandes

Claude les lance pour toi. Tu peux aussi les taper depuis le dossier du kit. Sur Windows, remplace `python3` par `py -3` et `.venv/bin/python` par `.venv\Scripts\python.exe`.

| Commande | Ce qu’elle fait |
|---|---|
| `python3 outils/verifier.py` | Bilan du poste et des connexions. |
| `.venv/bin/python outils/projet.py episode <serie> 1` | Crée la série, sa place Studio et l’épisode 1 dans ton coffre. |
| `.venv/bin/python outils/voix.py devis <episode>` | Prépare le texte exact de chaque prise et compte ses caractères. |
| `.venv/bin/python outils/voix.py importer <episode> A <lien>` | Range la prise générée par le MCP ElevenLabs. |
| `.venv/bin/python outils/voix.py monter <episode>` | Retrouve chaque mot avec Whisper, monte la voix et écrit le minutage pour Studio. |
| `.venv/bin/python outils/rendu.py <episode> 1` | Rend `Rendus/v01/film.mp4`. Avec 2, 3… pour les versions suivantes. |
| `outils/studio/audit_decor.luau` | Dans Studio, par Claude : audite un décor (détails, matières, lampes, écritures), avant et après la finition. |
| `outils/studio/controle_plans.luau` | Dans Studio, par Claude : signale les têtes hors cadre, visages cachés et corps qui traversent le décor, et joue un plan ou un effet pour te le montrer. |

Chaque commande affiche son étape dans la chaîne de production :

```
  ██ FACI ROBLOX SKILL ██  VOIX › devis
  ○ univers ─ ○ script ─ ● VOIX ─ ○ studio ─ ○ habillage ─ ○ mp4
```

## Se repérer

| Tu veux… | Ouvre… |
|---|---|
| Installer un outil ou réparer une connexion | [Installation guidée, Windows et Mac](guides/Installation.md) |
| Transformer un univers en short | [Écriture et rythme](guides/Histoires.md) |
| Construire ton casting, le décor et les plans | [Le moteur Roblox Studio](guides/Studio.md) |
| Ajouter un effet à un plan | [Les 21 effets et leurs réglages](guides/Effets.md) |
| Produire la voix, les cartes, le son et le MP4 | [Production et formats des fichiers](guides/Production.md) |
| Voir les consignes que suit Claude | [Le skill facirobloxskills](.claude/skills/facirobloxskills/SKILL.md) et [ses fiches par étape](.claude/skills/facirobloxskills/fiches/) |
| Adapter les outils | [Moteur](moteur/) · [Outils](outils/) · [Modèles du coffre](modeles/) · [Journal des versions](CHANGELOG.md) |

**Tes fichiers.** Le lanceur crée `Mon studio/`, ton coffre Obsidian : fiches, places Studio, bruts et versions. Ce dossier reste sur ton ordinateur, hors de Git. Pour changer d’ordinateur, copie `Mon studio/`.

**Une nouvelle version ?** Le lanceur te le dit au démarrage, et Claude te guide pour la mise à jour.

**Tu as déjà la v1 ?** Extrais le nouveau ZIP dans un autre dossier. Ferme Obsidian, copie ton dossier `Mon studio` dans le nouveau kit, puis ouvre cette copie comme coffre. Si tu as cloné le dépôt, un `git pull` suffit. Pour une place déjà décorée, demande à Claude de mettre à jour uniquement les expressions du casting avec [la procédure Studio](guides/Studio.md#visages-altiwyre).

## Vérifier le kit lui-même

`tests/controle.py` crée un coffre temporaire, chiffre, importe et monte des prises de test, monte deux plans et vérifie les cartes dans l’image du MP4. `tests/verification.py` contrôle le bilan du poste avec un faux `claude`. `tests/lancement.py` lance le vrai lanceur. Tous fonctionnent hors ligne et tournent sur macOS et Windows dans l’onglet **Actions** du dépôt. `tests/depot.py` vérifie les liens de la documentation, le guide des effets, la version et le journal des versions, et `selene` relit les scripts Luau. Ces contrôles tournent sur chaque pull request.

**Publier une version.** Mets la version dans `outils/banniere.py` et la bannière du README, date sa section dans [CHANGELOG.md](CHANGELOG.md) (nouveautés en tête), fusionne dans `main`, puis pose le tag : `git tag v1.3.0 && git push origin v1.3.0`. Le flux **Publier une version** vérifie la version, construit le ZIP avec `git archive` et crée la release. Le contrôle « Kit à jour » des amis la voit aussitôt.

Montserrat est livrée avec sa [licence OFL](assets/OFL.txt). Le facepack est celui d’[AltiWyre](https://create.roblox.com/store/asset/6557969904/AltiWyres-Face-Pack) : demande à son auteur avant toute monétisation.
