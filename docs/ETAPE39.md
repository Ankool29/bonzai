# Étape 39 : pousses fortes (rapport du 30/11, proposition 1)

Validé par le joueur le 30/11/2026 (« on passe à l'étape 39 »). Fait, réglage à juger en jeu.

## Changements (`tree_sim.gd`, `_allocate` et `_shoot`)
- `dominance` : la vigueur est répartie entre l'axe et la branche latérale selon (part de chacun)^dominance au lieu
  d'une proportion simple : les branches les mieux placées en reçoivent davantage. 1,2 par défaut ; érable 1,3 ;
  pin 1,1 ; genévrier 1 (pousse lente et régulière).
- `neo` : une pousse très vigoureuse peut faire jusqu'à 1,5 × `max_per_flush` nœuds par poussée.
- `len_max` : entre-nœud le plus long porté de 1,6 à 2,4 fois l'entre-nœud de l'espèce.

## Réglage au banc (6 espèces, 3 réglages : γ 1 / 1,2 / 1,3)
- γ 1,3 partout doublait les entre-nœuds de l'érable et du cèdre ; le pin montait à 3 m en 10 ans (pot de 8 L).
- Retenu : γ 1,2 (érable 1,3, pin 1,1, genévrier 1), néo 1,5, entre-nœud max 2,4.

## Résultats (pot de 8 L, sans taille, graine 1)
| Espèce | Hauteur à 10 ans (avant → après) | Plus longue pousse de la 5e année (avant → après) | Entre-nœuds à 8 ans | Sommets à 8 ans |
|---|---|---|---|---|
| Orme | 64 → 89 cm | 9,7 → 12,7 cm | 8 500 → 8 900 | 750 k → 825 k |
| Érable | 33 → 91 cm | 7,1 → 21,6 cm | 2 300 → 5 500 | 295 k → 770 k |
| Pin | 92 → 168 cm | 8,8 → (chandelles 9e décile 6 cm à 10 ans) | 710 → 740 | 86 k |
| Cèdre | 50 → 139 cm | 5,5 → 19,8 cm | 1 660 → 3 600 | 210 k → 420 k |
| Ginkgo | 49 → 63 cm | 7,3 → 7,8 cm | 940 → 1 170 | 134 k → 168 k |
| Genévrier | inchangé | inchangé | inchangé | inchangé |

## Ce qui reste
- La flèche et les branches de tête poussent maintenant comme sur un arbre libre en pot (forte dominance du haut),
  mais la plupart des pousses restent courtes (9e décile toujours vers 4 cm sur l'orme) : en pot, la vigueur se
  partage entre trop de bourgeons qui partent. Piste suivante : moins de bourgeons faibles qui débourrent.
- Érable et cèdre : deux fois plus d'entre-nœuds et de sommets à 8 ans (restent sous l'orme).
