**Format par défaut de toute nouvelle vidéo : « In this town, … ».** Ouvre le skill [facirobloxskills](.claude/skills/facirobloxskills/SKILL.md) pour toute demande de setup, de vérification, d’univers, de pitch, d’épisode, de tournage ou de montage, même si la personne donne seulement le nom d’un jeu ou d’un anime.

Travaille en français avec la personne. Les répliques des vidéos sont en anglais.

**Début de session.** Si le message d’ouverture ne contient pas déjà le bilan du lanceur, lance `python3 outils/verifier.py --json --sans-mcp` (Windows : `py -3 outils/verifier.py --json --sans-mcp`). Confirme ensuite dans la session les MCP dont l’étape demandée a besoin (section 1 du skill). Puis ouvre `Mon studio/Accueil.md` et la fiche concernée.

Garde les épisodes, décors, sons et décisions de cette personne dans son coffre `Mon studio/`. Ne remplace jamais une version livrée. Le tournage se fait dans la place Studio de sa série. La voix passe uniquement par le MCP ElevenLabs, sans clé API : ne demande jamais de clé ni de mot de passe dans le chat. Aucune génération ElevenLabs sans un oui explicite après le devis, et jamais de second appel pour réessayer.
