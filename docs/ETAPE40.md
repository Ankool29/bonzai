# Étape 40 : soleil de côté, pot tourné automatiquement par défaut

Validé par le joueur.

## Botanique et pratique (sources)
- Le soleil direct vient du côté de l'équateur (du sud en France). Il fait pousser plus vite le côté exposé,
  alors que la lumière diffuse du ciel arrive à peu près de partout (Duchemin et al. 2018, arXiv:1801.00964).
- Phototropisme : l'auxine s'accumule du côté ombragé, qui s'allonge davantage. La pousse se courbe vers la lumière.
  Le phénomène est mesuré aussi sur les tiges ligneuses des arbres (Matsuzaki et al. 2006, Annals of Botany 98:573).
- Un arbre en pot qui ne bouge pas finit avec un arrière faible : rameaux maigres, branches qui meurent faute de
  lumière (Bonsai Nut, « Should you rotate a bonsai to give even light » ; Lew Buller, BCI, « Meanderings of an
  Old Man », arbres non tournés dont l'arrière mourait).
- Les amateurs tournent leurs arbres chaque semaine ou toutes les deux semaines pour une pousse égale (Bonsai Nut,
  « Lighting and leaving »). Certains laissent volontairement une face au soleil pour renforcer ce côté (Bonsai Nut,
  même fil ; Buller met le côté mourant au soleil pour qu'il reparte).
- Hauteur du soleil à midi en France pendant la saison de pousse : 45 à 65° environ. On retient 55°.

## Écart dans le jeu aujourd'hui
- L'ombre tombe toujours à la verticale (pyramide de Palubicki) : l'arbre reçoit le même soleil de tous les côtés.
- Aucune différence entre la face avant et l'arrière ; impossible de renforcer un côté faible par l'exposition.

## Ce qui change
- **Orientation du pot**, gardée dans la sauvegarde de chaque arbre :
  - **auto** (par défaut) : le pot est tourné régulièrement, comme chez un jardinier soigneux. L'ombre reste
    verticale, ce qui revient à moyenner le soleil sur tous les côtés. Rien ne change par rapport à aujourd'hui ;
  - **face au soleil** : avant, gauche, arrière ou droite. Le pot ne tourne plus et le soleil vient de ce côté.
- **Soleil de côté** (seulement si une face est bloquée) :
  - chaque bourgeon projette son ombre en biais, à l'opposé du soleil. La pyramide se décale d'environ 0,7 case
    par case de descente, pour un soleil à 55° ;
  - le côté au soleil est moins ombragé et prend plus de vigueur ;
  - les pousses se tournent d'elles-mêmes vers le soleil, par le gradient de lumière qui existe déjà.
- **Écran** : un bouton « Orientation » fait défiler auto → avant → gauche → arrière → droite. En mode bloqué, le
  soleil de la scène tourne pour éclairer le côté choisi, ce qui montre au joueur d'où vient la lumière. L'arbre
  reste face à la caméra.
- Dans le jardin d'exposition, les arbres ne poussent pas : rien ne change.

## Coût
- Même projection d'ombre, seulement décalée : aucun calcul en plus. Aucun changement dans le dessin.

## Vérification
- Banc, orme et pin, 6 ans :
  - en auto, les résultats doivent rester identiques à avant ;
  - avec la face avant au soleil, il faut plus de bois et de pointes du côté du soleil que de l'autre, et un centre
    de la cime décalé vers le soleil. On mesure ces deux écarts.
- Dessin Python vu de dessus (auto et bloqué) avant d'envoyer.

## Résultats (banc, 6 ans, graine 1, sans taille)
![Pointes vues de dessus](orientation_40.png)

| | Bois avant / arrière (cm³) | Pointes avant / arrière | Centre des pointes (cm vers l'avant) |
|---|---|---|---|
| Orme, auto | 21 / 53 | 216 / 307 | -4,7 |
| Orme, avant au soleil | 50 / 24 | 528 / 102 | +13,2 |
| Pin, auto | 58 / 10 | 89 / 50 | +1,8 |
| Pin, avant au soleil | 55 / 8 | 105 / 21 | +4,6 |

- La cime se décale nettement vers le soleil. L'effet est fort chez l'orme et plus faible chez le pin, plus
  compact et dont l'ombre est moins progressive.
- En auto, le calcul est exactement celui d'avant : décalage nul.

## Limites
- Le soleil ne bouge pas au fil de la journée ni des saisons : une seule direction, à 55°.
- Le côté au soleil ne sèche pas plus vite (pas encore d'arrosage).
