# Étape 33 : cèdre, la suite (cônes, pointe, rosettes plus légères)

Validé par le joueur le 29/11/2026 (« colle à ce que la botanique dit »). Fait.

## Botanique (sources)
- Pointe : chez l'Atlas, la flèche est raide et dressée, le bout des branches ne retombe pas (Oregon State,
  Landscape Plants) ; tout au plus la pousse de tête est un peu courbée à son extrémité (MSU, d'après Silba et
  Vidakovic). La flèche qui pique du nez est un caractère du cèdre de l'Himalaya (deodara), pas de l'Atlas.
- Arbre monoïque : cônes mâles et femelles sur le même arbre, sur des branches différentes (Journal of
  Arboriculture 2000).
- Cônes mâles : chatons dressés, cylindriques, jaunes, de 3 à 5 cm, au bout des rameaux courts, surtout dans le bas
  de la couronne ; ils apparaissent en fin d'été, lâchent leur pollen à l'automne et tombent avant l'hiver
  (Oregon State ; UCC ; Virginia Tech ; Trees and Shrubs Online ; Garden Guides).
- Cônes femelles : dressés sur le dessus des branches, dans le haut de la couronne, en tonnelet de 5 à 8 cm,
  vert-violacé puis brun ; ils mûrissent en deux ans et se désagrègent sur l'arbre pour libérer les graines
  (RHS ; Oregon State ; Virginia Tech ; UCC ; Wikipédia).
- Âge des premiers cônes : je n'ai pas trouvé de source fiable pour l'Atlas. Choix de jeu : à partir de 20 ans,
  si l'arbre est en bonne santé.

## Ce qui change dans le jeu
- Pointe : flèche dressée, sans courbure (Oregon State : flèche raide, bouts de branches qui ne retombent pas).
- Cônes, à partir de 20 ans et d'une bonne santé :
  - mâles : sur une partie des rameaux courts du bas de la couronne, de la fin d'été (semaine 33) à leur chute
    après le pollen (semaine 44) ;
  - femelles : sur quelques rameaux courts du haut de la couronne, dessus de branche ; vert-violacé la 1re année,
    brun la 2e, puis ils se désagrègent (il reste l'axe quelques semaines) ;
  - coût : chaque cône prend un peu des réserves de l'arbre (une année chargée de cônes pousse moins). Couper le
    rameau qui porte un cône le supprime.
- Rosettes plus légères : une seule lame par aiguille au lieu de deux croisées (moitié moins de sommets).

## Vérification
- Banc : cèdre de 25 ans (nombre de cônes, coût sur la pousse), sommets avant / après sur les rosettes.
- Dessin Python d'une branche avec cônes avant d'envoyer.

## Résultats (banc)
- Cèdre de 24 ans (graine 1) : 86 cm, 12 000 entre-nœuds, santé 1,5. De 21 à 24 ans : 108 à 157 chatons mâles et
  15 à 27 cônes femelles par an. Leur coût (au plus 15 % de la lumière de l'année) est pris sur les réserves.
- Réglages : d'abord 15 % des rameaux courts du bas en chatons et 3 % du haut en cônes femelles, ce qui faisait
  près de 500 chatons et vidait les réserves ; ramenés à 4 % et 0,8 %.
- Sommets : rosettes de 14 lames simples et aiguilles isolées à une lame. Cèdre de 8 ans : 348 000 → 207 000
  sommets. À 24 ans : 1,5 million (le bois de 12 000 entre-nœuds pèse lourd, comme pour toutes les espèces).
- Dessin de vérification : `docs/cones_verif.png` (chatons jaunes dans le bas, cônes de 1re et 2e année dans le
  haut, axes des cônes désagrégés).
