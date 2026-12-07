# facirobloxskills

Crée des **histoires animées verticales dans Roblox Studio** avec Claude Code. Pars d’un jeu vidéo, d’un anime ou d’un univers original. Tu choisis ce que le spectateur doit ressentir. Claude t’aide à écrire les répliques, préparer les personnages, tourner les plans et monter le short.

Le format conserve **Adam** pour la narration et les rôles, les **title cards** animées à deux bandeaux, les sous-titres mot à mot en **Montserrat ExtraBold** et un export **MP4 1080 × 1920 à 30 images/s**. La place de départ est vierge pour accueillir ton univers.

## Commencer sur Windows ou Mac

1. Sur GitHub, clique sur **Code → Download ZIP**. Extrais **tout** le ZIP dans un dossier que tu vas garder. Les utilisateurs de Git peuvent aussi cloner le dépôt.
2. Installe **Claude Code** si tu ne l’as pas encore et connecte-toi avec ton propre compte. [Démarrage officiel de Claude Code](https://code.claude.com/docs/en/quickstart)
3. Ouvre **Setup-Windows.cmd** ou **Setup-Mac.command**. Si ton système ne lance pas le fichier par double-clic, ouvre un terminal dans le dossier du kit et tape `claude`, puis **`/facirobloxskills setup`**.
4. Suis Claude pour installer les outils, connecter **Roblox Studio** et **ElevenLabs**, puis ouvrir **Mon studio** dans **Obsidian**. Le diagnostic utilise des vérifications locales et des lectures de compte. Les crédits voix interviennent lorsque tu acceptes le texte d’un épisode.

## Créer ta première histoire

Dans le même dossier, ouvre Claude Code et écris par exemple :

> /facirobloxskills Je veux raconter une quête secondaire du point de vue du marchand. Aide-moi à choisir ce que le spectateur découvre à la fin.

Tu peux aussi partir d’un personnage d’anime, d’un mystère inventé ou d’une situation réelle. Après le choix de l’idée, Claude crée ta fiche de série et ton épisode. Tu retrouves dans Obsidian le script, le découpage, le dernier rendu et la décision à prendre.

## Se repérer

| Tu veux… | Ouvre… |
|---|---|
| Installer les outils ou réparer une connexion | [Installation guidée, Windows et Mac](guides/Installation.md) |
| Transformer un univers en short | [Écriture et rythme](guides/Histoires.md) |
| Construire ton casting, le décor et les plans | [Le moteur Roblox Studio](guides/Studio.md) |
| Produire la voix, les cartes, le son et le MP4 | [Production et formats des fichiers](guides/Production.md) |
| Voir les consignes utilisées par Claude | [Le skill facirobloxskills](.claude/skills/facirobloxskills/SKILL.md) |
| Adapter les outils | [Sources du moteur](moteur/) · [Outils de production](outils/) · [Modèles du vault](modeles/) |

**Tes fichiers de travail.** Le setup crée `Mon studio/` sur ta machine. Ce dossier contient tes fiches, places, bruts et versions. Il est exclu de Git. Pour passer sur un autre ordinateur, copie aussi ce dossier. Montserrat est livré avec sa [licence OFL](assets/OFL.txt).

## Vérifier sa copie

Avec le Python de l’environnement du kit, exécute `tests/controle.py`. Le contrôle crée un vault temporaire, traite des signaux audio, monte deux plans et vérifie les cartes dans l’image du MP4. Il fonctionne hors ligne avec FFmpeg et Pillow installés. Les mêmes contrôles tournent sur macOS et Windows dans l’onglet **Actions** du dépôt.
