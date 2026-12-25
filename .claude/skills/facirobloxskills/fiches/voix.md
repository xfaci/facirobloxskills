# Fiche · La voix, par le MCP ElevenLabs

1. `PY outils/voix.py devis EP` écrit le texte exact de chaque prise dans `Bruts/Voix/prise-A.txt` (puis B…) et compte les caractères.
2. Lis le solde avec `account_get_usage`. Pour chaque prise, demande le prix exact à `creative_generate_speech` avec `estimate_only: true`, `model_id: "eleven_v4"`, `voice_id: "pNInz6obpgDQGcFmaJgB"` et pour `prompt` le contenu exact de `prise-A.txt`. **⏸ Montre le texte, le prix et le solde. Attends le oui.**
3. Après le oui, crée un flow pour l’épisode avec `creative_create_flow`, et note son `flow_id` dans la fiche. Puis, pour chaque prise, appelle `creative_generate_speech` avec les mêmes paramètres, ce `flow_id` et `generations_count: 1`. **Un seul appel par prise.** Ne relance jamais pour réessayer : chaque appel est facturé.
4. Sans vue qui suit la génération, interroge `creative_get_flow_run_status` jusqu’à ce que la prise soit terminée. Récupère ensuite son `full_res_url` avec `creative_get_generations`, qui ne coûte rien.
5. `PY outils/voix.py importer EP A "<full_res_url>" --flux <flow_id> --generation <generation_id>`. Le lien va entre guillemets. Une prise existante est gardée sous `prise-A-ancienne-1.mp3`.
6. `PY outils/voix.py monter EP`. Whisper retrouve chaque mot sur ce PC, puis l’outil coupe, traite (×1,15, bande ×1,3, filtres) et exporte `Audio/voice.wav`, `Audio/timing.json`, `Studio/Timing.lua` et `Studio/Lips.lua` (les bouches calées sur la voix : [guide](../../../../guides/Studio.md#visages-altiwyre)). En dessous de 60 % de mots retrouvés, il refuse : la prise ne correspond pas au script.
7. `PY outils/voix.py hauteur EP` mesure la hauteur de chaque réplique, rôle par rôle. Une réplique signalée (plus de 2,5 demi-tons d’écart avec son rôle) s’écoute en premier : voir « Une voix qui reste la même ».
8. **⏸ Fais écouter** `Audio/voice.wav` : les fins de mots, le silence avant le twist, chaque ligne présente. Whisper finit trop tôt les mots criés et les « t » finaux : écoute chaque coupure et augmente `apres` sur ces lignes. Note dans le journal le `flow_id` et les crédits réellement dépensés.

## Une voix qui reste la même

Un personnage dont la voix change d’une réplique à l’autre sort le spectateur du film. Trois règles, à décider **avant** le devis :

- **Une seule indication de jeu par rôle**, notée dans la bible et reprise mot pour mot à chaque retour du rôle. `[deadpan, flat]` pour le narrateur reste `[deadpan, flat]` du début à la fin ; une émotion s’ajoute derrière (`[deadpan, flat, whispers]`), elle ne remplace pas la base.
- **Une prise par rôle** dès qu’un rôle a plus de deux ou trois répliques : la même lettre `prise` sur toutes ses lignes (A le narrateur, B et C les personnages). Adam dit alors tout le rôle d’un seul souffle. Le nombre de caractères, donc le prix, ne change pas.
- **Aucune correction par logiciel.** `pitch` et `tempo` dessinent un rôle, avec la même valeur sur toutes ses lignes. Ils ne servent jamais à rattraper une réplique sortie trop haute, trop basse ou trop lente : étirer ou ramener une ligne à la bonne hauteur donne une voix de robot, que le spectateur entend tout de suite.

Après le montage, `voix.py hauteur` montre les répliques qui s’écartent. Pour chacune : écoute-la, cherche une autre lecture dans la prise (marges, autre passage), sinon refais-la dans une nouvelle lettre de prise, avec devis et accord. Une réplique courte ou criée peut être signalée à tort : c’est l’oreille qui tranche.

**Bruitages.** Même chemin : devis par `estimate_only`, accord, génération, puis `creative_get_generations`. Pour une ambiance en boucle, fixe `duration_seconds` : sans elle, le son ne dure qu’une à deux secondes. Le fichier se range dans le dossier `Audio/` de l’épisode.

**Une réplique à refaire.** Cherche d’abord dans la prise existante : marges `avant`/`apres`, `pause`, puis remontage. Sinon, mets les lignes à refaire dans une nouvelle lettre de prise (C), puis devis, accord, génération et import. Le reste de l’épisode garde ses prises.

**Qui bouge les lèvres.** Le rig qui porte le nom du rôle (`who`). Une pensée, une voix hors champ ou un narrateur visible à l’image qui ne parle pas : `"bouche": false` sur la ligne, à décider **avant** de monter la voix. Après chaque remontage, recopie `Timing.lua` **et** `Lips.lua` dans Studio.
