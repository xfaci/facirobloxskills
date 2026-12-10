# Fiche · Pièges déjà rencontrés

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
| Le décor paraît vide ou plat à l’image | Refais les passes 2 et 3 de [la fiche décor](decor.md) : trois échelles d’objets, matières, verticale, lampes du lieu. Lance l’audit. |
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
| `Lighting.Technology` illisible ou impossible à changer | Aucun script, MCP compris, n’y a accès. Le créateur le règle sur Future dans les Properties de Lighting. |
