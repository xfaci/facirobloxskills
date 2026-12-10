# Fiche · La voix, par le MCP ElevenLabs

1. `PY outils/voix.py devis EP` écrit le texte exact de chaque prise dans `Bruts/Voix/prise-A.txt` (puis B…) et compte les caractères.
2. Lis le solde avec `account_get_usage`. Pour chaque prise, demande le prix exact à `creative_generate_speech` avec `estimate_only: true`, `model_id: "eleven_v4"`, `voice_id: "pNInz6obpgDQGcFmaJgB"` et pour `prompt` le contenu exact de `prise-A.txt`. **⏸ Montre le texte, le prix et le solde. Attends le oui.**
3. Après le oui, crée un flow pour l’épisode avec `creative_create_flow`, et note son `flow_id` dans la fiche. Puis, pour chaque prise, appelle `creative_generate_speech` avec les mêmes paramètres, ce `flow_id` et `generations_count: 1`. **Un seul appel par prise.** Ne relance jamais pour réessayer : chaque appel est facturé.
4. Sans vue qui suit la génération, interroge `creative_get_flow_run_status` jusqu’à ce que la prise soit terminée. Récupère ensuite son `full_res_url` avec `creative_get_generations`, qui ne coûte rien.
5. `PY outils/voix.py importer EP A "<full_res_url>" --flux <flow_id> --generation <generation_id>`. Le lien va entre guillemets. Une prise existante est gardée sous `prise-A-ancienne-1.mp3`.
6. `PY outils/voix.py monter EP`. Whisper retrouve chaque mot sur ce PC, puis l’outil coupe, traite (×1,15, bande ×1,3, filtres) et exporte `Audio/voice.wav`, `Audio/timing.json` et `Studio/Timing.lua`. En dessous de 60 % de mots retrouvés, il refuse : la prise ne correspond pas au script.
7. **⏸ Fais écouter** `Audio/voice.wav` : les fins de mots, le silence avant le twist, chaque ligne présente. Whisper finit trop tôt les mots criés et les « t » finaux : écoute chaque coupure et augmente `apres` sur ces lignes. Note dans le journal le `flow_id` et les crédits réellement dépensés.

**Bruitages.** Même chemin : devis par `estimate_only`, accord, génération, puis `creative_get_generations`. Pour une ambiance en boucle, fixe `duration_seconds` : sans elle, le son ne dure qu’une à deux secondes. Le fichier se range dans le dossier `Audio/` de l’épisode.

**Une réplique à refaire.** Cherche d’abord dans la prise existante : marges `avant`/`apres`, `pause`, puis remontage. Sinon, mets les lignes à refaire dans une nouvelle lettre de prise (C), puis devis, accord, génération et import. Le reste de l’épisode garde ses prises.
