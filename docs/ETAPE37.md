# Étape 37 : feuilles en texture, assorties aux écorces (style réaliste)

Validé par le joueur le 30/11/2026. Fait, à essayer sur le téléphone.

## Principe
- Même chaîne que les écorces (étape 35) : `tools/textures.py` génère avec PixelLab une surface de feuille en
  gros plan (limbe et nervures fines), la rend raccordable, retire l'éclairage dessiné et en tire un relief.
- La forme des feuilles ne change pas (contour calculé par espèce) : la texture habille l'intérieur, posée dans le
  repère de la feuille (axe de la nervure principale), donc les nervures suivent la feuille.
- La texture ne donne que le détail (clair-obscur des nervures, grain du limbe, petites taches), pas la couleur :
  la couleur reste celle de l'espèce et de la saison (vert tendre au printemps, jaunissement d'une feuille
  faible, couleurs d'automne), comme aujourd'hui.
- Style réaliste seulement ; le style dessiné garde ses feuilles actuelles.

## Textures
- Orme : limbe vert à nervures pennées serrées, surface un peu gaufrée.
- Érable : limbe fin et lisse, nervures palmées très fines.
- Ginkgo : limbe en éventail à nervures parallèles qui se dédoublent (pas de nervure principale).
- Pin, cèdre, genévrier : aiguilles et écailles trop fines pour une texture (quelques pixels à l'écran) ; ils
  gardent leur dessin, hors de cette étape.

## Dans le shader
- Détail = luminosité de la texture rapportée à sa moyenne, qui module la couleur de la feuille.
- Relief léger tiré de la texture (nervures en creux sur le dessus), comme l'écorce.
- Nervure principale de l'orme et de l'érable : gardée (tracée par le shader), la texture fait le reste.
- Taille : la texture couvre environ une demi-feuille, répétée sur la longueur.

## Vérification
- Planche de contrôle (texture, détail seul, feuille d'orme / d'érable / de ginkgo dessinée avec le détail) avant
  intégration ; banc ; essai sur le téléphone.

## Réalisation
- Orme et érable seulement. Ginkgo : PixelLab dessine toujours une nervure centrale (trois essais), que le ginkgo
  n'a pas ; il garde ses nervures en éventail tracées par le shader.
- Érable : premier essai refusé (feuilles entières sur fond sombre) ; retenu : gros plan du limbe entre les
  nervures.
- Seul le clair-obscur sert (luminosité rapportée à la moyenne, entre 0,55 et 1,45), plus un relief léger : pas de
  fichier de relief pour les feuilles.
- Raccord des textures corrigé dans `tools/textures.py` : le fondu se fait en largeur puis en hauteur. L'ancien
  fondu en croix laissait la couture de l'image décalée au milieu, près des bords haut et bas (visible sur l'érable).
  Les six écorces ont été retraitées avec ce raccord (mêmes images PixelLab).
- Dessin : `docs/feuilles_37.png` (orme et érable, sans et avec le détail).
