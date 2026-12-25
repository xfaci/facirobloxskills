# Fiche · Vérifier le poste et mettre à jour le kit

**Quand.** Au premier message d’une session, et chaque fois qu’on te dit « vérifie », « setup » ou qu’un outil échoue. Si le message d’ouverture contient déjà le bilan du lanceur, ne relance pas le contrôle local : passe aux connexions.

**Contrôle local.** `SYS outils/verifier.py --json --sans-mcp`. Lis `etapes` (ce qui est prêt) et `prochain_geste`. Pour écrire le bilan dans le coffre, ajoute `--noter`.

## Mise à jour du kit

Le bilan contient le contrôle `maj` (« Kit à jour »), qui compare la version locale à la dernière release GitHub. À la question « y a-t-il une mise à jour ? », relance le contrôle local.

- `attention` : annonce-le en tête du bilan avec `version_disponible`, deux ou trois nouveautés tirées de `nouveautes` et le `lien`, puis propose la mise à jour **avant** de produire. Rien sans le oui du créateur.
- Kit cloné (dossier `.git`) : montre d’abord `git status`. S’il a modifié des fichiers du kit, ne les écrase pas : demande-lui quoi en faire. Puis `git pull`.
- Kit téléchargé en ZIP : guide-le. Télécharger le ZIP de la release, l’extraire dans un nouveau dossier, y copier `Mon studio/` (Obsidian fermé), relancer le lanceur depuis ce dossier.
- Les places Studio déjà créées gardent leur ancien moteur. Si la nouveauté touche `moteur/`, propose de mettre à jour chaque place : Studio fermé, `PY outils/place.py --maj "Mon studio/Series/<serie>/Studio/Serie.rbxlx"`. L’outil remplace `Director`, `VFX`, `Talk`, `Mouths` et les packs d’effets, ajoute les modules qui manquent, ne touche ni à `Config`, `Faces`, `Shots`, `Timing`, `Lips`, ni au casting, ni aux décors, et garde une copie de l’ancienne place à côté. Les nouvelles entrées de `Config.lua` (réglages `sun`, `dusk`, `moon`, `room`, `roles`) se recopient à la main, sans toucher aux réglages de la série. Rouvre la place, lance un Play d’essai.
- `inconnu` (hors ligne, GitHub muet) : n’en parle pas.

## Connexions MCP, depuis la session

Le script ne voit que la configuration. Ici, tu vois les outils réellement chargés.

| Connexion | Comment la confirmer, gratuitement | Si elle manque |
|---|---|---|
| Roblox Studio | Les outils `mcp__Roblox_Studio__*` existent. Appelle `list_roblox_studios`, puis `get_studio_state` sur la place de la série. En Edit, lis avec `execute_luau` : `game.Players.CharacterAutoLoads`, `workspace.StreamingEnabled` et la présence de `ReplicatedStorage.Cinematic.Director`. Corrige les deux réglages, puis sauvegarde. | Studio doit être ouvert. [Installation § Roblox](../../../../guides/Installation.md#connecter-roblox-studio). Ne fais rien dans une autre place que celle de la série. |
| ElevenLabs | Les outils ElevenLabs existent (`creative_generate_speech`…), soit d’un serveur `elevenlabs`, soit du connecteur claude.ai ElevenLabs. Lis le solde avec `account_get_usage`. Cherche Adam avec `creative_list_voices` et compare l’identifiant. | `claude mcp add --transport http elevenlabs https://api.elevenlabs.io/v1/mcp`, puis `/mcp` → elevenlabs → Authenticate. [Installation § ElevenLabs](../../../../guides/Installation.md#connecter-elevenlabs) |

## Ce que chaque étape demande

Ne bloque jamais l’écriture pour un outil qui ne sert que plus tard.

| Étape | Il faut |
|---|---|
| Bible, pitchs, script, devis voix | Claude seulement |
| Enregistrer la voix | MCP ElevenLabs connecté |
| Monter la voix | FFmpeg + FFprobe, Whisper dans `.venv` (le modèle, environ 1,6 Go, se télécharge au premier montage) |
| Rendre le MP4 | FFmpeg + FFprobe, Pillow + Montserrat dans `.venv` |
| Casting, décor, finition, plans, prises | Roblox Studio ouvert + MCP Roblox connecté |
| Bruitages ou musique générés | MCP ElevenLabs, après devis accepté |

**Rends compte en trois lignes** : ce qui est prêt, ce qui bloque quelle étape, et **un seul** geste à faire maintenant. Attends que le créateur l’ait fait avant de donner le suivant. Note dans `Mon studio/Setup.md`, sous « Contrôles dans Claude », la date, la place Studio vue et l’identifiant d’Adam trouvé.
