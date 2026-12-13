# Journal des versions

Chaque section devient les notes de sa release GitHub, publiée automatiquement quand on pose le tag `vX.Y.Z`. Garder les nouveautés en tête : le contrôle « Kit à jour » des amis les lit en premier. Remplacer « à publier » par la date avant de poser le tag.

## 1.4.0 — 14 décembre 2026 — étape finition : lumières, détails et effets

### Nouveautés

- **Nouvelle étape « Finition »** : après le décor et avant les plans, Claude repasse sur chaque lieu. Il améliore les lumières cadrage par cadrage, ajoute 100 à 200 pièces là où la caméra regarde et prépare les effets. Il te dit ensuite ce qui a changé.
- **21 effets prêts à tourner** : aura, cercle de pouvoir, éclair, rayon, onde de choc, téléportation, halo, yeux lumineux, cœurs, neige, pluie, pétales, braises, secousse, zoom… Ils suivent les acteurs et gardent la bonne vitesse une fois la prise accélérée.
- **Effets visibles avant le tournage** : Claude peut jouer un effet, une lumière ou un plan à vitesse réelle dans Studio pour te le montrer.
- **Prises plus sûres** : le flash de synchronisation reste blanc même quand le premier plan est teinté.

### Mettre à jour depuis la 1.3

Si tu as cloné le dépôt, `git pull`. Sinon, extrais le nouveau ZIP dans un nouveau dossier et copie ton dossier `Mon studio` dedans. **Le moteur Studio change** : pour avoir les effets dans une place déjà créée, demande à Claude d’y ajouter le module `VFX` et de mettre `Director` à jour. Tes plans, tes décors et ton casting ne bougent pas.

## 1.3.1 — 10 décembre 2026 — nouveautés plus nettes à la mise à jour

### Nouveautés

- **Nouveautés plus nettes** : quand une version sort, le contrôle « Kit à jour » ne lit plus que la liste des nouveautés de la release, sans ses titres. Claude te les résume mieux.

### Mettre à jour depuis la 1.3.0

Si tu as cloné le dépôt, `git pull`. Sinon, extrais le nouveau ZIP dans un nouveau dossier et copie ton dossier `Mon studio` dedans. Le moteur Studio ne change pas.

## 1.3.0 — 10 décembre 2026 — skill allégé, décor sans captures, publication automatique

### Nouveautés

- **Skill allégé** : le skill principal ne garde que le déroulé et les règles. Le décor, la voix, la bande originale, la mise à jour et les pièges sont dans des fiches que Claude ouvre seulement à l’étape concernée. Chaque session consomme moins.
- **Décor sans captures d’écran** : Claude contrôle chaque lieu avec l’audit et une relecture, puis te le présente en quelques lignes. Tu le regardes toi-même dans Studio.
- **Kit vérifié à chaque proposition** : les tests tournent sur chaque pull request, avec la vérification des scripts Luau et des liens de la documentation.
- **Versions publiées automatiquement** : un tag construit le ZIP et la release à partir de ce journal.

### Mettre à jour depuis la 1.2.0

Si tu as cloné le dépôt, `git pull`. Sinon, extrais le nouveau ZIP dans un nouveau dossier et copie ton dossier `Mon studio` dedans. Le moteur Studio ne change pas : tes places restent telles quelles.

## 1.2.0 — 10 décembre 2026 — décors détaillés et éclairés, bande originale, mises à jour

### Nouveautés

- **Décors détaillés et éclairés dès le premier jet** : Claude construit chaque lieu en trois passes (volumes, détails, lumière), l’audite et le capture en 9:16. Il montre une version déjà repassée.
- **La bande originale de ton univers** : tu cherches sur YouTube une playlist de toute l’OST, tu la télécharges avec le téléchargeur de playlists dans `Musiques/`, et Claude trie les thèmes (quotidien, tension, personnages, twist).
- **Mises à jour détectées au lancement** : le bilan compare ton kit à la dernière version publiée, et Claude te guide pour mettre à jour.
- **Prises sans textures qui se chargent à l’image** : `D.preload()`, `D.warm()` et `keepStage` dans le moteur.
- **Contrôle automatique des plans** : il signale les têtes hors cadre, les visages cachés et les corps qui traversent le décor.
- **Réglages de lumière prêts** : `day`, `indoor`, `sunset` et `night`. La place vierge part avec l’éclairage Future, pour que les lampes projettent des ombres.

### Mettre à jour depuis la 1.1.0

Extrais le ZIP dans un nouveau dossier. Ferme Obsidian, copie ton dossier `Mon studio` dedans, puis lance le nouveau lanceur. Tes places Studio gardent leur ancien moteur : demande à Claude de reporter le nouveau `Director` et règle **Lighting → Technology** sur **Future** dans les Properties.

## 1.1.0 — 7 décembre 2026 — In this town, bilan du poste et voix par le MCP ElevenLabs

### Nouveautés

- **Format « In this town, … »** : trois pitchs, bible de série, script anglais de 40 à 60 s avec un twist vers 80 % et une dernière réplique jouée par un personnage.
- **Bilan du poste à chaque lancement** : outils, applications et connexions MCP, avec les étapes prêtes et le prochain geste.
- **La voix passe uniquement par le MCP ElevenLabs**, sans clé API, avec devis et accord avant chaque génération.
- **25 expressions AltiWyre** prêtes dans la place vierge.

### Mettre à jour depuis la 1.0.0

Extrais le ZIP dans un nouveau dossier, copie ton dossier `Mon studio` dedans, puis lance le nouveau lanceur. Le fichier `.env` ne sert plus : supprime-le et connecte ElevenLabs dans Claude avec `/mcp`.

## 1.0.0 — 7 décembre 2026 — premier studio de production

### Nouveautés

- Moteur cinématique R6, place vierge, outils de voix, de rendu et coffre Obsidian.
