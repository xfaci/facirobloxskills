# Fiche · Nouvelle série, pitchs et script

## Nouvelle série dans un autre univers

1. **Cadre.** Il faut l’univers, le point de vue (qui vit la règle), le ton (comique, tragique, thriller), le degré de fidélité au canon et la durée visée : 40 à 60 s par défaut, 62 à 68 s si le compte vise la rémunération des vidéos de plus d’une minute. Pose seulement les questions qui manquent, en une fois. Si on te dit « propose », choisis toi-même et annonce tes choix.
2. **Fichiers.** `PY outils/projet.py episode <slug> 1`, avec un slug en minuscules et tirets (`hollow-knight`, `jujutsu-kaisen`). La commande crée la bible `Series/<slug>/Serie.md`, la place `Series/<slug>/Studio/Serie.rbxlx`, les dossiers `Musiques/` et `Studio/decors/`, et le dossier `ep01`.
3. **Bible, avant le script.** Remplis `Serie.md` :
   - la règle du monde et ce que la série révélera d’un épisode à l’autre ;
   - pour chaque personnage, ce qui le rend reconnaissable en R6 à trois mètres : coiffure et couleur, tenue, accessoire signature, visage AltiWyre de repos, couleur de sa carte de nom, registre d’Adam ;
   - deux ou trois lieux réutilisables pour le pilote, et ce que la caméra doit y lire ;
   - un motif récurrent (objet, son ou lumière) qui servira d’indice ;
   - les décisions de fidélité : les noms canon gardés, ce qui est inventé. Écris la narration avec tes mots, sans recopier les dialogues de l’œuvre.
4. **⏸ La bande originale**, à télécharger par le créateur : suis [la fiche musiques](musiques.md). Les pitchs et le script avancent pendant ce temps.
5. Enchaîne sur les pitchs.

## Trois pitchs

Dès que l’univers est connu, chacun sous cette forme :

```
Pitch A · <titre court>
Ligne 1 : "In this town, …"
Preuve à l’image : <l’action qui montre la règle sans explication>
Indice qui revient : <objet, geste ou son vu au début puis revu au twist>
Twist (vers 80 %) : <ce que le spectateur comprend, et le mot qui le déclenche>
Dernière réplique : <personnage> — "…"
```

Le twist est écrit en clair pour le créateur. Le spectateur, lui, le découvre à l’image. Laisse choisir, ou combiner.

## Le script retenu

Il suit [la recette In this town](../../../../guides/Histoires.md) :

- 40–60 s, 20–28 lignes courtes. Pour un compte rémunéré : **62 à 68 s** et 30 à 36 lignes, au-dessus de la minute avec une marge, sans traîner. L’accroche tient dans les deux premières secondes.
- **L’idée tient dans la première ligne.** Quelqu’un qui ne connaît pas l’univers comprend dès « In this town, … » la règle et ce que le héros y risque. Aucune allusion réservée aux fans : un nom propre arrive avec ce qu’il est (« Mira, the baker »).
- **Le narrateur fait le pont entre les scènes.** Chaque fois que le lieu ou le moment change, une ligne d’Adam dit où l’on est et ce qui a changé. Le spectateur ne devine jamais un saut.
- **Trois voix au plus** : le narrateur et deux personnages. Les autres agissent sans parler.
- **Des phrases entières**, courtes, avec leur sujet et leur verbe. Pas de style télégraphique, pas de réplique qui ne se comprend qu’avec la précédente.
- Adam narre à la troisième personne, sur un ton grave, rapide et sérieux.
- Chaque réplique a une action visible, lisible sans le son.
- Deux ou trois essais, et chacun coûte plus cher au héros que le précédent.
- La révélation tombe vers 80 %, sur un mot précis. Ce mot donne la coupe, la réaction et le drop musical.
- **La dernière réplique est celle qu’on retient** : courte, dite par un personnage, assez nette pour être citée en commentaire. Lis-la puis la ligne 1 : la boucle doit prendre un sens nouveau. On coupe net après le dernier mot.

**Avant de livrer, relis le script comme quelqu’un qui n’a jamais vu l’univers**, sans les images : sait-on à chaque ligne qui parle, où l’on est et ce que veut le héros ? Chaque « non » se corrige par une ligne du narrateur ou par une phrase plus complète, pas par une note au créateur.

Livre-le en tableau : `# | Qui | Jeu | Texte anglais dit | Affiché (si différent) | Mot de coupe | Image (cadrage, action) | Visage | Son`. Marque le mot du twist et la dernière réplique. Une exception de durée ou de point de vue voulue par le créateur se note dans la fiche.

Ensuite, remplis `EP/script.json` ([format](../../../../guides/Production.md#1-créer-le-dossier-et-écrire)). Chaque ligne a `who` et `text`, avec en option :
- `jeu`, l’indication eleven_v4 entre crochets, **la même à chaque retour d’un rôle** : `[deadpan, flat]`, `[whispers]`, `[excited, epic movie trailer voice]`, `[high voice]` pour un rôle féminin. Elle décrit comment la ligne est dite, pas ce que fait le personnage, et vaut jusqu’à la suivante.
- `prise` (A, B…) : une lettre par rôle dès qu’un rôle a plus de deux ou trois répliques, pour que sa voix reste la même ([la voix](voix.md#une-voix-qui-reste-la-même)). Au-delà d’environ 900 caractères, coupe une prise en deux à une coupure naturelle.
- `display` : l’orthographe à l’écran quand `text` porte une prononciation (IPA entre barres obliques pour eleven_v4).

Puis enchaîne sur [la voix](voix.md).
