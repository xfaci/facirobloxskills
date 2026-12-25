# Fiche · Habillage et rendu

Le format des fichiers est dans [Production](../../../../guides/Production.md#4-monter-cartes-sous-titres-musique-et-sons).

## Habillage

`EP/habillage.json` : sous-titres, mots clés rouges, cartes, musique et bruitages.

- **Sous-titres** : `"subtitles": "groups"` affiche deux à quatre mots à la fois, avec leur ponctuation. C’est plus lisible que le mot à mot, et c’est ce que les plateformes appellent des sous-titres clairs. Les mots clés restent rouges. Sans ce champ, un mot à la fois.

- **Musique** : entrées `"type": "music"`, fichier `../Musiques/<morceau>` de la bande originale. Si `Musiques/` est vide, rappelle au créateur [l’étape de la playlist](musiques.md) avant de monter.
- Le thème du personnage dont on partage le point de vue entre sur un mot précis. Le drop musical tombe sur le mot du twist.
- **Un son sans trou**, en trois couches : de la **musique** sur presque tout le film (90 % au moins), un **fond d’ambiance** du lieu sous chaque scène (pièce, rue, vent, foule), et **deux à trois bruitages par plan** : pas, tissu, porte, objet posé, souffle, impact. Chaque geste visible s’entend.
- Un gag muet tient environ deux secondes, avec son bruitage joué jusqu’au bout. Le seul silence permis est celui qu’on a écrit, juste avant le twist.
- `PY outils/son.py EP` mesure le résultat avant le rendu : part du film sous musique, trous (avec la réplique où ils tombent), plans sans bruitage. Corrige `habillage.json` et relance jusqu’à « Aucun trou ».
- Note la provenance de chaque son. Un son à générer passe par un devis ([la voix](voix.md)).

## Rendu

`PY outils/rendu.py EP N` → `Rendus/vNN/film.mp4`. Une nouvelle version chaque fois, jamais d’écrasement.

Contrôle, **avant d’envoyer quoi que ce soit au créateur** :

1. `PY outils/planche.py EP N` écrit `Rendus/vNN/planche-1.jpg`… : trois images par plan (début, milieu, fin), numérotées. Regarde-les **toutes**. Tu cherches un corps traversé, une caméra bouchée ou dans un mur, un visage caché, une texture pas encore chargée, une carte ou un sous-titre sur un visage, deux plans de suite au même cadrage. Un défaut trouvé se corrige avant l’envoi ([tournage](tournage.md)), il ne s’annonce pas au créateur comme une réserve.
2. Mesure `ebur128` (−14 LUFS, −1,5 dBTP), dernier mot écouté jusqu’au bout, puis la boucle vers la ligne 1.

**⏸ Présente le MP4 en séparant ce que tu as vu, écouté et mesuré.** Une fois le MP4 validé, passe à [la publication](publier.md).

## Corriger un rendu

- **Texte, sous-titres, cartes ou son** : modifie `habillage.json`, puis rends une nouvelle version, sans nouvelle prise.
- **Jeu ou geste** : voir [la fiche tournage](tournage.md).
- **Une réplique** : voir [la fiche voix](voix.md).
