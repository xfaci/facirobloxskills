# Fiche · Habillage et rendu

Le format des fichiers est dans [Production](../../../../guides/Production.md#4-monter-cartes-sous-titres-musique-et-sons).

## Habillage

`EP/habillage.json` : mots clés rouges, cartes, musique et bruitages.

- **Musique** : entrées `"type": "music"`, fichier `../Musiques/<morceau>` de la bande originale. Si `Musiques/` est vide, rappelle au créateur [l’étape de la playlist](musiques.md) avant de monter.
- Le thème du personnage dont on partage le point de vue entre sur un mot précis. Le drop musical tombe sur le mot du twist.
- Un bruitage marquant toutes les 7 à 10 s, sur un geste ou un indice.
- Jamais plus d’une demi-seconde de silence total : glisse une ambiance discrète.
- Note la provenance de chaque son. Un son à générer passe par un devis ([la voix](voix.md)).

## Rendu

`PY outils/rendu.py EP N` → `Rendus/vNN/film.mp4`. Une nouvelle version chaque fois, jamais d’écrasement.

Contrôle : planche à 2 images/s, mesure `ebur128` (−14 LUFS, −1,5 dBTP), dernier mot écouté jusqu’au bout, puis la boucle vers la ligne 1. **⏸ Présente le MP4 en séparant ce que tu as vu, écouté et mesuré.**

## Corriger un rendu

- **Texte, sous-titres, cartes ou son** : modifie `habillage.json`, puis rends une nouvelle version, sans nouvelle prise.
- **Jeu ou geste** : voir [la fiche tournage](tournage.md).
- **Une réplique** : voir [la fiche voix](voix.md).
