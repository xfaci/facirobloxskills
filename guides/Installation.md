# Installer son studio avec Claude

Depuis le dossier extrait, lance Claude Code et tape `/facirobloxskills setup`. Claude doit exécuter ce qu’il peut vérifier lui-même, expliquer un seul geste manuel à la fois et enregistrer les résultats dans `Mon studio/Setup.md`.

## 1. Démarrer Claude et installer les programmes

| | Mac | Windows natif |
|---|---|---|
| Claude Code | Avec Homebrew, `brew install --cask claude-code` | Dans PowerShell, `winget install Anthropic.ClaudeCode` |
| Python | Python 3.12 pour macOS, ou `brew install python@3.12` | Python 3.12, ou `winget install Python.Python.3.12` |
| Vidéo | `brew install ffmpeg` ou distribution FFmpeg avec ffprobe | `winget install Gyan.FFmpeg` ou un build Windows contenant ffmpeg et ffprobe, avec son dossier bin dans PATH |
| Applications | Installer Roblox Studio et Obsidian pour macOS | Installer Roblox Studio et Obsidian pour Windows |

Rouvre le terminal après une installation. Vérifie `claude --version`, `ffmpeg -version` et `ffprobe -version`. Sur Mac, vérifie `python3.12 --version`. Sur Windows, vérifie `py -3.12 --version`. Si le gestionnaire de paquets manque, utilise les installateurs officiels. [Claude Code](https://code.claude.com/docs/en/quickstart) · [Python](https://www.python.org/downloads/) · [FFmpeg](https://ffmpeg.org/download.html) · [Roblox Studio](https://create.roblox.com/docs/studio/setup) · [Obsidian](https://obsidian.md/download)

## 2. Créer le vault personnel et l’environnement du kit

Dans le dossier du kit, Claude exécute **`python3.12 setup.py installer`** sur Mac ou **`py -3.12 setup.py installer`** sur Windows. Cela crée `.venv`, installe Pillow et initialise `Mon studio/`. Relancer la commande conserve les fiches existantes. Pour vérifier plus tard, remplace `installer` par `verifier`.

Dans Obsidian, ouvre le sélecteur de coffres, choisis **Ouvrir un dossier comme coffre** et sélectionne précisément **Mon studio**. Ouvre **Accueil**, puis clique sur **Journal** et reviens à l’accueil. Claude note dans **Setup** que tu as pu ouvrir le coffre. Le kit fonctionne avec Obsidian local, sans abonnement ni plugin communautaire. [Créer ou ouvrir un vault](https://help.obsidian.md/vault)

## 3. Connecter le MCP de Roblox Studio

MCP est la connexion qui permet à Claude d’agir dans ton Studio. Ouvre la **place vierge du kit** dans Roblox Studio. Dans l’Assistant de Studio, ouvre **… → Manage MCP Servers**, active **Enable Studio as MCP server**, puis active **Claude Code** dans **Quick connect**. Redémarre Claude dans le dossier du kit et ouvre `/mcp`. Si Quick connect manque, utilise la configuration **stdio** indiquée par ta version de Studio pour ton OS, en conservant les autres serveurs configurés.

Demande à Claude de lister les sessions Studio, de sélectionner cette place, de lire `ReplicatedStorage.Cinematic.Director` et de relever les deux paramètres de capture du guide Studio. Le témoin vert et la lecture du bon module confirment la connexion. Si une autre place apparaît, corrige l’instance ciblée. [Guide officiel Roblox et configurations de secours](https://create.roblox.com/docs/studio/mcp)

## 4. Connecter ElevenLabs et retrouver Adam

Dans le terminal du projet, enregistre le serveur s’il manque :

```sh
claude mcp add --transport http elevenlabs https://api.elevenlabs.io/v1/mcp
```

Ouvre `/mcp` dans Claude Code, choisis ElevenLabs et termine la connexion OAuth dans ton navigateur. Demande à Claude de vérifier les outils du serveur et de retrouver **Adam**, identifiant de référence **pNInz6obpgDQGcFmaJgB**. Si la recherche liste plusieurs Adam, compare l’identifiant et la fiche de la voix. Si le fournisseur retire ou remplace la voix pour ton compte, consigne le résultat et garde la génération en attente. L’accord sur le setup ne commande aucun audio. [MCP ElevenLabs pour Claude Code](https://elevenlabs.io/mcp) · [Référence officielle de la voix Adam](https://elevenlabs.io/docs/eleven-api/guides/how-to/text-to-speech/streaming)

**Pour produire l’audio avec l’outil du kit**, le script Python appelle directement l’API ElevenLabs pour recevoir ensemble l’audio et ses horodatages. OAuth sert à Claude pour le MCP. Au premier enregistrement, crée sur ton compte une clé avec l’accès text-to-speech. Saisis-la dans l’invite masquée de ton terminal personnel ou utilise une variable d’environnement `ELEVENLABS_API_KEY` déjà configurée. Garde-la hors du chat, du vault et du dépôt. [Clés ElevenLabs](https://elevenlabs.io/docs/api-reference/authentication) · [Synthèse avec horodatages](https://elevenlabs.io/docs/api-reference/text-to-speech/convert-with-timestamps)

## 5. Contrôle de fin

Claude inscrit la date, l’OS, l’état de chaque outil, la place ouverte et le résultat de la recherche d’Adam. Si une authentification reste à faire, inscrire le geste précis. L’écriture et le casting peuvent commencer pendant ce temps. Pour démarrer une production, dis à Claude quel univers, quel personnage ou quelle situation tu as envie de filmer.
