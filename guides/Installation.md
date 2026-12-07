# Installer et vérifier son poste

**Les deux prérequis : Claude Code et Python 3.10 ou plus.** Tout le reste, le lanceur le prépare ou te dit quoi faire.

| Il faut | Sert à | Si ça manque |
|---|---|---|
| Claude Code, dans le terminal ou dans l’onglet Code de l’app Claude | Tout | [Installer Claude Code](https://claude.com/product/claude-code) |
| Python 3.10+ | Lanceur et outils | [python.org](https://www.python.org/downloads/). Sur Windows, coche **Add to PATH**. |
| FFmpeg et FFprobe, version complète (libx264, loudnorm…) | Voix montée et MP4 | Mac : `brew install ffmpeg` · Windows : `winget install Gyan.FFmpeg`, puis rouvre le terminal |
| Pillow et la police Montserrat | Cartes et sous-titres | Le lanceur les installe dans `.venv` |
| Whisper (faster-whisper) | Retrouver chaque mot dans la voix pour le montage et les coupes | Le lanceur l’installe dans `.venv`. Son modèle, environ 1,6 Go, se télécharge au premier montage de voix. |
| Roblox Studio et son pont MCP | Casting, décor, tournage | [Installer Studio](https://create.roblox.com/docs/studio/setup), puis la section [Roblox](#connecter-roblox-studio) |
| Obsidian (conseillé) | Lire et tenir son coffre | [obsidian.md](https://obsidian.md/download) |
| Compte ElevenLabs et son MCP | Voix d’Adam | La section [ElevenLabs](#connecter-elevenlabs) |

## Lancer

Double-clique sur **Setup-Mac.command** ou sur **Setup-Windows.cmd**. Le lanceur :

1. crée ton coffre `Mon studio/` et installe Pillow et Whisper dans `.venv` (seulement la première fois, quelques minutes) ;
2. ajoute dans `.mcp.json` les serveurs Roblox Studio et ElevenLabs qui manquent à ta configuration Claude ;
3. **vérifie le poste** et affiche le bilan ;
4. écrit ce bilan dans `Mon studio/Setup.md` ;
5. ouvre Claude avec ce bilan. Claude confirme alors les connexions et te guide un geste à la fois.

Si tu utilises l’app Claude plutôt que le terminal, le lanceur s’arrête après le bilan. Ouvre l’app, onglet **Code**, choisis le dossier du kit et tape `/facirobloxskills verifier`.

**Si le double-clic échoue**, ouvre un terminal dans le dossier du kit et lance `python3 setup.py demarrer` (Mac) ou `py -3 setup.py demarrer` (Windows).

## Lire le bilan

```
python3 outils/verifier.py              # Windows : py -3 outils/verifier.py
```

| Marque | Sens |
|---|---|
| `[OK]` | Prêt. |
| `[!!]` | Conseillé. Rien n’est bloqué pour l’instant. |
| `[??]` | Visible dans la configuration, à confirmer dans Claude. |
| `[--]` | Bloquant pour l’étape indiquée dans « Prêt pour ». |

Options : `--json` pour Claude, `--sans-mcp` pour ne pas interroger `claude mcp list` (plus rapide), `--noter` pour mettre à jour `Mon studio/Setup.md`. On peut écrire une histoire et préparer le devis de la voix même si tout le reste manque encore.

## Ouvrir le coffre dans Obsidian

Dans Obsidian, choisis **Ouvrir un dossier comme coffre** et sélectionne précisément **Mon studio**, dans le dossier du kit. Le bilan passe alors à `[OK]`. Aucun plugin ni abonnement n’est nécessaire. [Aide Obsidian](https://help.obsidian.md/vault)

## Connecter Roblox Studio

MCP est la connexion qui permet à Claude d’agir dans ton Studio.

1. Ouvre Roblox Studio et la place de ta série. Pour un premier essai, ouvre `Studio-vierge.rbxlx`.
2. Dans l’Assistant de Studio, ouvre **… → Manage MCP Servers** et active **Enable Studio as MCP server**.
3. Le lanceur a déjà déclaré le pont dans `.mcp.json`. Au premier lancement de Claude dans ce dossier, **accepte les serveurs du projet** quand il le demande. Sinon, utilise **Quick connect → Claude Code** dans la même fenêtre de Studio.
4. Dans Claude, tape `/mcp` : **Roblox_Studio** doit être connecté.

Demande ensuite à Claude : « vérifie Studio ». Il liste les instances ouvertes, sélectionne ta place, lit `ReplicatedStorage.Cinematic.Director` et contrôle `CharacterAutoLoads` et `StreamingEnabled`. Si une autre place répond, ferme-la ou indique la bonne.

Configuration manuelle, si Quick connect n’existe pas dans ta version : sur Mac, commande `/Applications/RobloxStudio.app/Contents/MacOS/StudioMCP`. Sur Windows, commande `cmd.exe` avec les arguments `/c %LOCALAPPDATA%\Roblox\mcp.bat`. [Guide officiel Roblox](https://create.roblox.com/docs/studio/mcp)

**Avec l’app Claude** : un serveur déclaré dans les réglages de l’app (`claude_desktop_config.json`) marche dans l’onglet Code de l’app. Pour l’avoir aussi dans le terminal, lance `claude mcp add-from-claude-desktop`.

## Connecter ElevenLabs

Toute la voix passe par le MCP ElevenLabs : Claude y chiffre chaque prise, la génère après ton accord, puis récupère le fichier. Aucune clé API n’est nécessaire, la connexion se fait avec ton compte dans le navigateur. Le MCP sert aussi aux bruitages.

Le lanceur déclare le serveur dans le projet. S’il manque :

```sh
claude mcp add --transport http elevenlabs https://api.elevenlabs.io/v1/mcp
```

1. Dans Claude, tape `/mcp`, choisis **elevenlabs**, puis **Authenticate**, et termine la connexion dans ton navigateur. Le connecteur ElevenLabs de claude.ai convient aussi.
2. Demande à Claude « vérifie ElevenLabs ». Il lit ton solde de crédits et retrouve **Adam**, dont l’identifiant doit être `pNInz6obpgDQGcFmaJgB`. Ces lectures ne coûtent rien.

Si Adam disparaît de ton compte, note-le dans `Setup.md` et n’enregistre rien en attendant. Sur le plan gratuit, ElevenLabs demande de le citer et interdit l’usage commercial : vérifie ton plan avant de monétiser. [MCP ElevenLabs](https://elevenlabs.io/docs/eleven-api/resources/mcp-server)

**Le minutage au mot** se fait sur ton ordinateur. Après l’import d’une prise, `voix.py monter` fait tourner Whisper pour retrouver où tombe chaque mot. Au premier montage, il télécharge son modèle (environ 1,6 Go) dans `.modeles/`, hors de Git. Sur un ordinateur modeste, la variable `FACI_WHISPER=small` choisit un modèle plus léger, un peu moins précis.

## Contrôle de fin

Relance le lanceur : chaque ligne doit être `[OK]`, sauf Obsidian, qui peut rester `[!!]`. Dans Claude, demande « vérifie mes connexions ». Il note dans `Mon studio/Setup.md` la place Studio vue, l’identifiant d’Adam trouvé et tes crédits restants. Pour commencer, donne-lui l’univers, le personnage ou la situation que tu veux filmer.
