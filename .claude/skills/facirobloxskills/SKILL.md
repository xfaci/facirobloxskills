---
name: facirobloxskills
description: Studio de shorts Roblox « In this town, … ». Vérifie le poste (Python, FFmpeg, Roblox Studio, Obsidian), les connexions MCP Roblox Studio et ElevenLabs et les mises à jour du kit sur GitHub, transforme n’importe quel univers (jeu vidéo, anime, webtoon, film, histoire originale) en série, propose trois pitchs, écrit le script anglais, fait télécharger la bande originale, puis pilote la voix Adam, le décor et la lumière, le tournage dans Studio et le montage MP4 vertical. À utiliser pour un setup, « vérifie mon installation », une mise à jour du kit, un MCP qui ne répond pas, une nouvelle série ou un nouvel univers, une idée de vidéo, un pitch, un épisode, un script, les musiques, la voix, un décor, l’éclairage, le tournage, le montage, la correction d’un rendu ou une reprise.
argument-hint: "[verifier | maj | serie <univers> | pitch | episode | decor | tourner | monter | reprendre]"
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

**Mise à jour du kit.** Le bilan contient le contrôle `maj` (« Kit à jour »), qui compare la version locale à la dernière release GitHub. On te demande « y a-t-il une mise à jour ? » : relance le contrôle local.
- `attention` : annonce-le en tête du bilan avec `version_disponible`, deux ou trois nouveautés tirées de `nouveautes` et le `lien`, puis propose la mise à jour **avant** de produire. Rien sans le oui du créateur.
- Kit cloné (dossier `.git`) : montre d’abord `git status`. S’il a modifié des fichiers du kit, ne les écrase pas : demande-lui quoi en faire. Puis `git pull`.
- Kit téléchargé en ZIP : guide-le. Télécharger le ZIP de la release, l’extraire dans un nouveau dossier, y copier `Mon studio/` (Obsidian fermé), relancer le lanceur depuis ce dossier.
- Les places Studio déjà créées gardent leur ancien moteur. Si la nouveauté touche `moteur/`, propose de reporter `Director.lua` dans le ModuleScript `Director` de chaque place, en Edit, et d’ajouter à la main les nouvelles entrées de `Config.lua` sans toucher à ses réglages. Sauvegarde, puis nouveau Play.
- `inconnu` (hors ligne, GitHub muet) : n’en parle pas.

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

1. **Cadre.** Il faut l’univers, le point de vue (qui vit la règle), le ton (comique, tragique, thriller), le degré de fidélité au canon et la durée visée : 40 à 60 s par défaut, 61 à 70 s si le compte vise la rémunération des vidéos de plus d’une minute. Pose seulement les questions qui manquent, en une fois. Si on te dit « propose », choisis toi-même et annonce tes choix.
2. **Fichiers.** Lance `PY outils/projet.py episode <slug> 1`, avec un slug en minuscules et tirets (`hollow-knight`, `jujutsu-kaisen`). La commande crée la bible `Series/<slug>/Serie.md`, la place `Series/<slug>/Studio/Serie.rbxlx` et le dossier `ep01`.
3. **Bible, avant le script.** Remplis `Serie.md` :
   - la règle du monde et ce que la série révélera d’un épisode à l’autre ;
   - pour chaque personnage, ce qui le rend reconnaissable en R6 à trois mètres : coiffure et couleur, tenue, accessoire signature, visage AltiWyre de repos, couleur de sa carte de nom, registre d’Adam ;
   - deux ou trois lieux réutilisables pour le pilote, et ce que la caméra doit y lire ;
   - un motif récurrent (objet, son ou lumière) qui servira d’indice ;
   - les décisions de fidélité : les noms canon gardés, ce qui est inventé. Écris la narration avec tes mots, sans recopier les dialogues de l’œuvre.
4. **⏸ La bande originale, à télécharger par le créateur.** Elle donne aux shorts le son de l’univers : sans elle, l’habillage sonne générique.
   1. **La playlist.** Demande-lui de chercher sur YouTube une **playlist qui contient toute la bande originale** de l’œuvre (OST de l’anime, du jeu, du film ou du webtoon animé). Donne-lui les recherches à taper, par exemple `<œuvre> OST full playlist`, `<œuvre> original soundtrack` ou le titre exact de l’album s’il le connaît, avec le nom du compositeur. Ce qu’il vérifie : une playlist plutôt qu’une seule vidéo d’une heure, des pistes séparées avec leur titre, un nombre de pistes proche de l’album. S’il existe plusieurs saisons ou plusieurs albums, il prend toutes les playlists.
   2. **Le téléchargement.** Il ouvre [le téléchargeur de playlists YouTube](https://media.ytmp3.gg/tools/youtube-playlist-downloader/mkehhz), colle le lien de la playlist, choisit le MP3 et télécharge toutes les pistes. Il ferme les publicités et n’installe rien de ce que le site propose (extension, notifications, application).
   3. **Le rangement.** Il dépose les MP3 dans `Series/<slug>/Musiques/`, sans les renommer. Tu ne télécharges rien toi-même et tu n’ouvres pas le site.
   4. **Le tri, par toi.** Liste le dossier avec la durée de chaque piste (`ffprobe`). D’après les titres et ce que tu sais de l’œuvre, repère le thème du quotidien, celui de la tension ou du mystère, les thèmes des personnages principaux et un morceau fort pour le twist. Pour départager deux pistes, monte une planche d’écoute : dix secondes de chacune à la suite, avec un bip entre elles, dans `Musiques/ecoute.mp3`, et fais-la écouter.
   5. **La bible.** Dans sa section « Musiques », note le lien de la playlist, le nombre de pistes, la date, puis pour chaque morceau retenu son fichier, son titre et son usage. Une bande originale peut être réclamée par son éditeur sur YouTube ou TikTok : préviens le créateur s’il monétise.

   Les pitchs et le script avancent pendant ce temps : seul l’habillage a besoin des musiques. Si la playlist reste introuvable, il prend des morceaux du même style et tu notes leur provenance.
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

- 40–60 s, 20–28 lignes courtes (61–70 s et 28–34 lignes pour un compte rémunéré, voir le cadre). L’accroche tient dans les deux premières secondes.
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
| 2 | Casting, décor et lumière | MCP Roblox, dans la place de la série. Décor : section « Le décor et la lumière » ci-dessous | Pour chaque personnage, compare deux ou trois tenues du catalogue sur une planche, puis teste la gagnante sur le rig à côté de ses partenaires. Rig R6, tête classique, décal `face`, attribut `DefaultFace`. Créoles en `HatAccessory`, ras-du-cou en `NeckAccessory`. Pour chaque lieu : volumes, détails, lumière, audit, captures, corrections. **Montre le groupe, un gros plan sous la lumière du décor, et chaque décor en 9:16 (large, moyen, gros plan) déjà repassé.** |
| 3 | Plans | `Studio/Shots.lua` avec `D.W(ligne, mot)`, et `Studio/Timing.lua` produit par le montage voix | Recopie-les en Edit dans les ModuleScripts, sauvegarde, puis lance un nouveau Play (Roblox garde les modules en cache). Laisse au moins 4,05 studs entre deux acteurs côte à côte, ou 1,05 stud en profondeur. En 9:16, un gros plan ne couvre qu’environ 2 studs de large : ce qui entoure un visage va au-dessus de lui, pas à côté, et un duo se filme de trois quarts, l’un devant l’autre. Colle `outils/studio/controle_plans.luau` dans `execute_luau`, puis `_G.FACI_PREP()` et `_G.FACI_CHECK(1, N)` jusqu’à « propre » ; `_G.FACI_CLEAN()` avant de sauvegarder. Relis ensuite toi-même chaque plan au début, au milieu et à la fin : bras devant un visage, caméra dans un corps, chute cachée par un meuble, acteur dans une table. **Montre la planche contact des plans en 9:16.** |
| 4 | Prises | Côté client : `D.preload()` une fois, `D.takes(...)`, puis pour chaque prise `D.warm(first, last)` et `D.play(2.2, {first, last, hold = 3.2, longHold = 4, speed = 0.25, rotate = true, keepStage = true})` avec la capture vidéo | 22,5 s de capture au plus. Garde le noir puis le flash. Arrête la capture avant le `D.warm` de la prise suivante. Compare la durée enregistrée à la durée prévue. Regarde la première image filmée de chaque plan : un visage gris, des cheveux blancs ou une enseigne vide font refaire la prise. Inscris dans `prises.json` le JSON exact renvoyé par `D.play`. |
| 5 | Habillage | `EP/habillage.json` : mots clés rouges, cartes, musique (`"type": "music"`, fichier `../Musiques/<morceau>` de la bande originale téléchargée à la section 2), bruitages | Si `Musiques/` est vide, rappelle l’étape de la playlist au créateur avant de monter. Le thème du personnage dont on partage le point de vue, entré sur un mot précis. Un bruitage marquant toutes les 7 à 10 s. Le drop musical sur le mot du twist. Jamais plus d’une demi-seconde de silence total : glisse une ambiance discrète. Note la provenance de chaque son. Un son à générer passe par un devis. |
| 6 | Rendu | `PY outils/rendu.py EP N` → `Rendus/vNN/film.mp4` | Planche à 2 images/s, mesure `ebur128` (−14 LUFS, −1,5 dBTP), dernier mot écouté jusqu’au bout, puis la boucle vers la ligne 1. **Présente le MP4 en séparant ce que tu as vu, écouté et mesuré.** |

### La voix, par le MCP ElevenLabs

1. `PY outils/voix.py devis EP` écrit le texte exact de chaque prise dans `Bruts/Voix/prise-A.txt` (puis B…) et compte les caractères.
2. Lis le solde avec `account_get_usage`. Pour chaque prise, demande le prix exact à `creative_generate_speech` avec `estimate_only: true`, `model_id: "eleven_v4"`, `voice_id: "pNInz6obpgDQGcFmaJgB"` et pour `prompt` le contenu exact de `prise-A.txt`. **⏸ Montre le texte, le prix et le solde. Attends le oui.**
3. Après le oui, crée un flow pour l’épisode avec `creative_create_flow`, et note son `flow_id` dans la fiche. Puis, pour chaque prise, appelle `creative_generate_speech` avec les mêmes paramètres, ce `flow_id` et `generations_count: 1`. **Un seul appel par prise.** Ne relance jamais pour réessayer : chaque appel est facturé.
4. Sans vue qui suit la génération, interroge `creative_get_flow_run_status` jusqu’à ce que la prise soit terminée. Récupère ensuite son `full_res_url` avec `creative_get_generations`, qui ne coûte rien.
5. `PY outils/voix.py importer EP A "<full_res_url>" --flux <flow_id> --generation <generation_id>`. Le lien va entre guillemets. Une prise existante est gardée sous `prise-A-ancienne-1.mp3`.
6. `PY outils/voix.py monter EP`. Whisper retrouve chaque mot sur ce PC, puis l’outil coupe, traite (×1,15, bande ×1,3, filtres) et exporte `Audio/voice.wav`, `Audio/timing.json` et `Studio/Timing.lua`. En dessous de 60 % de mots retrouvés, il refuse : la prise ne correspond pas au script.
7. **⏸ Fais écouter.** Note dans le journal le `flow_id` et les crédits réellement dépensés.

Les bruitages suivent le même chemin. Pour une ambiance en boucle, fixe `duration_seconds` : sans elle, le son ne dure qu’une à deux secondes. Le devis passe par `estimate_only`, puis la génération, puis `creative_get_generations`. Le fichier se range dans le dossier `Audio/` de l’épisode.

### Le décor et la lumière, en trois passes

Les amis qui ont testé la v1.1 ont tous dû repasser leurs décors pour les détails et la lumière. **Ce que tu montres au créateur est déjà cette deuxième passe** : construis, audite, capture, corrige, puis montre.

Avant de bâtir, relis dans la bible ce que la caméra doit lire dans le lieu et liste les plans du script qui s’y passent, avec leur cadrage. Range le décor dans `Workspace.Decors.<Nom>` et écris-le aussi dans `Series/<slug>/Studio/decors/<Nom>.luau`, pour pouvoir le reconstruire. Note-le dans la section « Décors » de la bible.

**Passe 1 · Les volumes.** Sol, murs, meubles que les acteurs touchent, accessoires que les mains atteignent.
- Au moins 11,5 studs libres au-dessus d’un acteur debout et 4 studs derrière les acteurs pour reculer la caméra. Sinon, un mur amovible : `hide = {"Decors.Classe.MurFond"}` dans le plan le rend invisible.
- Avant de bâtir, liste les pièces de la zone avec `workspace:GetPartBoundsInBox` : aucun décor voisin ne doit dépasser dans le nouveau.

**Passe 2 · Les détails, là où la caméra regarde.** Le cadre 9:16 est haut et étroit : il montre beaucoup de mur, de plafond et de sol.
- **Le lieu se reconnaît en une seconde, sans le son** : enseigne, plaque, logo, affiches, écritures lisibles (SurfaceGui, `PixelsPerStud` 80, `LightInfluence` 1), et au moins un objet signature de l’univers tiré de la bible.
- **Trois échelles d’objets** : gros meubles ; objets moyens (distributeurs, casiers, climatiseurs, poubelles, étagères) ; petit désordre (canettes, cartons, papiers, câbles, bouteilles). Un petit coin de ruelle crédible compte déjà environ 120 pièces.
- **Matières et teintes** : aucune grande surface en Plastic ou SmoothPlastic uni. Concrete, Brick, WoodPlanks, Metal, DiamondPlate, Fabric, Glass. Casse un mur uni avec une plinthe, une bande de couleur, des taches, des tuyaux.
- **La verticale** : plafond, néons, câbles, gaines, enseignes et affiches au-dessus des têtes ; au sol, marquages, tapis, flaques, grilles.
- **Jamais de vide** derrière une fenêtre, une porte ou au bout d’une rue : une cour, une façade, des immeubles, des collines. En extérieur, l’horizon est complet et le sol ne s’arrête pas dans le cadre.
- **La profondeur** : dans les plans larges, un objet proche de la caméra au premier plan, les acteurs au milieu, un fond détaillé.
- Pour un objet complexe (véhicule, statue, machine), cherche un modèle du Creator Store (`search_asset`, puis `insert_asset`) et supprime tous les scripts qu’il contient, ou génère-le (`generate_mesh`). Note sa source dans la bible.

**Passe 3 · La lumière.** Le lieu est éclairé par ses propres sources, pas par l’ambiant.
- `Lighting.Technology` doit valoir **Future**, sinon les lampes ne font pas d’ombres. Les places créées par le kit l’ont déjà. Aucun script ne peut le lire ni le changer : dans une place plus ancienne, demande au créateur de le régler dans les Properties de Lighting.
- Un réglage par lieu dans `Config.sets` (`clock`, `bright`, `amb`, `out`, `grade`), appelé par `set = "…"` dans chaque plan. Pars de `day`, `indoor`, `sunset` ou `night`. Le Director crée ColorCorrection, Bloom et Atmosphere s’ils manquent.
- **Intérieur** : ambiant sombre (vers `#34302E`), ce sont les lampes, ombres actives, qui dessinent les visages. Des plafonniers à Brightness 1,5 brûlaient tout un gymnase ; 0,45 suffisait.
- **Chaque source visible est une vraie source** : un tube Neon avec une PointLight (Range 18, Brightness 1,1, Shadows), une fenêtre avec une SurfaceLight (Brightness 1,6, Range 12, Angle 110), un lampadaire avec une SpotLight vers le sol.
- **Les visages des gros plans** : une lumière principale de côté, une contre-lumière derrière l’acteur qui détache ses cheveux du fond, et un débouchage faible (PointLight sans ombre) si l’autre moitié du visage tombe dans le noir. La nuit, l’image reste lisible : une ruelle presque noire a dû être rééclairée.
- **La couleur** : une teinte dominante par lieu et un accent (néon, écran, couchant). Un contraste chaud et froid entre l’intérieur et l’extérieur.
- **Le Neon** : opaque, il vire au blanc avec le Bloom et déborde sur les bords du cadre. Pour un halo ou un fantôme, Transparency vers 0,68.
- **Le jour en extérieur** : grade `day`. Une atmosphère au decay sombre noircit l’horizon des plans de jour.
- Allume ou éteins une lampe plan par plan : `lights = {["Decors.Rue.Lampadaire3"] = false}`.

**Le contrôle, avant de montrer.**
1. Colle `outils/studio/audit_decor.luau` dans `execute_luau`, puis `return _G.FACI_AUDIT("Decors.<Nom>")`. Traite chaque alerte, ou dis au créateur pourquoi tu la gardes.
2. Avec `outils/studio/controle_plans.luau` : `_G.FACI_PREP()`, puis `_G.FACI_D.apply(t)` à un instant d’un plan large, d’un plan moyen et d’un gros plan du lieu, et `screen_capture` à chaque fois. Le cadre 9:16 est la bande verticale centrale de la capture, large de 9/16 de sa hauteur : juge seulement cette bande. `_G.FACI_CLEAN()` à la fin.
3. Juge chaque capture : le lieu se reconnaît-il sans le son ? Une surface uniforme couvre-t-elle plus d’un quart du cadre ? Voit-on du vide derrière une fenêtre ou en haut du cadre ? Le visage est-il lisible, avec une ombre d’un côté ? Y a-t-il un accent de couleur ? Corrige, puis recapture.
4. Une capture identique à la précédente vient du cache de `screen_capture` : décale la caméra de quelques centièmes de stud. Des cheveux blancs ou un acteur gris en Edit : les textures ne sont pas chargées, refais la capture avant de corriger quoi que ce soit.
5. **⏸ Montre les trois captures repassées** et dis ce que la deuxième passe a changé.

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
| Fin d’un cri ou d’un « t » final rognée | Whisper finit les mots criés trop tôt. Écoute chaque coupure, puis augmente `apres` sur ces lignes. |
| Le décor paraît vide ou plat à l’image | Refais les passes 2 et 3 : trois échelles d’objets, matières, verticale, lampes du lieu. Lance l’audit. |
| L’horizon est bleu nuit derrière un plan de jour | Grade `day` sur ce lieu. |
| Les visages sont brûlés ou l’image délavée | Ambiant plus sombre, lampes autour de 0,5 avec ombres, Bloom plus bas. |
| La scène de nuit est presque noire | Ajoute les sources du lieu, une contre-lumière et un débouchage faible près des acteurs. Juge sur le gros plan. |
| Un néon ou un fantôme vire au blanc | Transparency vers 0,68, ou Bloom plus bas sur ces plans. |
| Enseigne ou affiche vide sur la première image d’un plan | Le texte d’un SurfaceGui se dessine après la première image : `D.preload()`, `D.warm(...)`, puis `keepStage = true`. |
| Visage gris ou vêtements qui se chargent pendant une prise | Même remède : préchargement, puis prise sans reconstruire la scène. Refais la prise. |
| Un visage sort du cadre ou se cache derrière l’autre | En 9:16, la largeur couvre environ 0,3 fois la distance. Duo de trois quarts, l’un devant l’autre, et `_G.FACI_CHECK`. |
| Un accessoire « tenu » flotte loin de la main | `where = "hand_up"` le fait suivre la main droite. |
| Une boucle d’oreille ou un ras-du-cou est mal placé | Créoles en `HatAccessory`, ras-du-cou séparé en `NeckAccessory`. |
| `screen_capture` renvoie la même image | Cache : décale la caméra de quelques centièmes de stud. En Play, il ne montre pas la caméra du client : passe par une courte prise. |
| Le son semble coupé sur un temps muet | Ni voix ni musique : glisse une ambiance discrète, jamais de silence total de plus de 0,5 s. |

## 6 · Reprendre ou corriger

- **Reprendre.** Accueil → fiche de l’épisode → dernier rendu. Avant de tourner, compare la place Studio aux copies locales de `Shots.lua` et `Timing.lua`.
- **Texte, sous-titres, cartes ou son.** Modifie `habillage.json`, puis rends une nouvelle version. Sans nouvelle prise.
- **Jeu ou geste.** Corrige `Shots.lua` en Edit et ne refais que les plans touchés. Donne un nouveau nom à chaque nouvelle prise.
- **Une réplique.** Cherche d’abord dans la prise existante : marges `avant`/`apres`, `pause`, puis remontage. Sinon, mets les lignes à refaire dans une nouvelle lettre de prise (C), puis devis, accord, génération et import. Le reste de l’épisode garde ses prises.

## Fin de session

- **Fiche de l’épisode** : le fichier produit et sa version, le contrôle réellement fait (vu, écouté, mesuré), la décision du créateur et le prochain geste précis (plan, mot, version).
- **Accueil** : la ligne de la série.
- **Journal** : une entrée datée, avec les crédits dépensés.
- **Bible** : une décision qui vaut pour toute la série y est aussi inscrite, comme chaque décor (chemin, script, réglage de lumière) et chaque musique retenue.
