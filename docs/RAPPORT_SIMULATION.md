# Rapport : la simulation de croissance et ses réactions aux gestes (30/11/2026)

But : voir où la simulation s'écarte de la réalité, et ce qu'on peut corriger sans perdre en performances.
Mesures : banc d'essai GitHub (`tools/bench.gd`, tableau « croissance » ajouté pour ce rapport), pot de 8 L, sans
taille, graine 1, mesuré en fin d'été. Les temps sont ceux du serveur du banc ; le téléphone est plus lent.

## 1. Comment l'arbre pousse aujourd'hui

| Mécanisme | Ce que fait le code | Fidélité |
|---|---|---|
| Lumière | Grille de cases de 2,5 cm ; chaque bourgeon projette une ombre en pyramide **verticale** vers le bas (Palubicki 2009). Ombre progressive (Beer-Lambert) pour la plupart des espèces. | Bonne pour l'ombre interne ; le soleil vient toujours d'en haut. |
| Vigueur | Lumière captée + réserves, plafonnées par les racines, réparties de la base vers les pointes (Borchert-Honda, part apicale λ ≈ 0,53, acrotonie). | Bonne. |
| Pousses | Par poussée (3 à 4 par an selon l'espèce), un bourgeon part avec une probabilité égale à sa vigueur ; au plus `max_per_flush` (4) entre-nœuds par poussée ; entre-nœud = 0,4 à 1,6 × l'entre-nœud de l'espèce selon la vigueur, plus court au soleil et en été. | Pousses trop courtes (voir §2). |
| Dormance | Un bourgeon latéral qui a passé deux hivers ne part plus seul ; il meurt après `bud_life`. Une coupe proche le réveille. | Bonne. |
| Élagage naturel | Fin d'été : une branche qui capte trop peu de lumière pour sa taille faiblit, sèche au 2e été ; le bois mort fin tombe après un an. | Bonne. |
| Épaississement | Un cerne par an, proportionnel à la lumière portée (Pressler), freiné par un pot plein et une mauvaise santé. | Bonne : 2 à 2,5 mm de diamètre par an en pot de 8 L. |
| Racines | Suivent la couronne, plafonnées par le volume du pot (40 unités par litre) ; perdent la moitié de l'excès quand la couronne est réduite. | Bonne. |
| Santé | Réserves / racines ; dette si un geste est fait réserves vides ; mort après deux hivers épuisés. | Bonne. |

## 2. Mesures de croissance (sans taille, pot de 8 L)

| Espèce | Hauteur à 5 / 10 ans | Ø au pied à 10 ans | Pousses de l'année : moyenne / 9e décile | Entre-nœud moyen |
|---|---|---|---|---|
| Orme | 29 / 64 cm | 24 mm | 2,1 / 3,6 cm | 5,7 mm |
| Pin noir | 28 / 92 cm | 25 mm | 2,4 / 3,7 cm | 9,5 mm |
| Érable | 17 / 33 cm | 24 mm | 1,1 / 2,0 cm | 4,7 mm |
| Ginkgo | 23 / 49 cm | 22 mm | 1,4 / 3,0 cm | 11 mm |
| Genévrier | 24 / 49 cm | 20 mm | 1,3 / 2,2 cm | 2,8 mm |
| Cèdre | 23 / 50 cm | 21 mm | 2,2 / 3,5 cm | 6,2 mm |

Ce que dit la réalité :
- Orme de Chine : un orme en bonne santé sort 5 ou 6 nœuds d'un coup à chaque poussée (Kuromatsu Bonsai) ; un semis
  libre fait une pousse de 8 paires de feuilles avant qu'on la rabatte (Storm the Castle) ; en pleine terre, 30 à
  90 cm de hauteur par saison (Garden Guides).
- Pin noir : jeune, jusqu'à plus d'un mètre par an en pleine terre (Gardener's Path) ; les chandelles d'un jeune
  pin en pot font couramment 5 à 20 cm.
- Le diamètre (2 à 2,5 mm par an en pot) est réaliste pour un arbre qui reste en pot.

**Écart principal : les pousses sont environ 5 à 10 fois trop courtes et toutes pareilles.** Il n'y a pas de
pousse forte (« gourmand », flèche qui s'envole) : le 9e décile ne dépasse pas 4 cm. L'arbre pousse donc déjà
« en bonsaï », sans qu'on ait besoin de le tailler, et la taille de raffinement (rabattre à 2 feuilles une pousse
de 6 à 8) n'a presque rien à faire.

Causes dans le code :
1. `max_per_flush` = 4 entre-nœuds par poussée, même pour un bourgeon très vigoureux.
2. La vigueur est partagée entre beaucoup de bourgeons (presque tous partent) : chacun reçoit peu, donc des
   entre-nœuds courts (le facteur de longueur reste vers 0,4 à 0,6).
3. Pas de pousse « néoformée » : une pousse forte devrait continuer à fabriquer des nœuds tant qu'elle a de la
   vigueur, avec de longs entre-nœuds au milieu.

## 3. Réaction aux gestes

| Geste | Ce que fait le jeu | Réalité | Écart |
|---|---|---|---|
| Taille (ciseaux) | Coût 0,5 × lumière coupée ; les 3 nœuds sous la coupe prennent 3 fois plus de vigueur ; jusqu'à 4 bourgeons réveillés ; plaie qui se referme avec les cernes. | Une coupe réveille les bourgeons proches ; rabattre à 2 ou 3 nœuds une pousse forte. | **Défaut** : une coupe faite en automne ou au début de l'hiver perd son effet, car le « réveil » est remis à zéro au 1er janvier (`_end_of_year`). En vrai, c'est au printemps suivant que la coupe d'automne fait partir les bourgeons. |
| Pincement | Pousse tendre seulement ; les 2 nœuds restants partent 2 à 3 semaines plus tard, pousse courte. Banc : +74 % de pointes, pousse la plus longue 7 → 5 nœuds. | Plus de ramification, pousses suivantes plus courtes. | Correct. Le raccourcissement reste discret parce que les pousses sont déjà courtes (§2). |
| Effeuillage | Fin mai à début juillet, arbre en forme ; nouvelles feuilles 30 % plus petites ; coût lourd en réserves (santé 0,25 au banc). | Nouvelles feuilles de 36 à 60 % plus petites, souvent 50 à 60 % (Buffalo Bonsai Society). | Réduction un peu faible (30 %). |
| Ligature | Pli sur l'entre-nœud choisi et le suivant ; forme prise après quelques semaines de pousse ; le fil mord ensuite. | Pareil. | Correct. |
| Rempotage | Racines coupées = moins de vigueur ; bon moment fin d'hiver ; en pleine pousse, réserves divisées par 2. | Pareil. | Correct. |
| Racines à nu, pierre | Racines fines à l'air qui sèchent, grosses qui restent. | Pareil. | Correct. |
| Lumière / orientation | Soleil vertical, l'arbre pousse pareil de tous les côtés. | Le côté au soleil pousse plus ; les amateurs tournent leurs arbres régulièrement pour une pousse égale (Bonsai Nut, AusBonsai). | Manque : direction du soleil et geste « tourner le pot ». |
| Poids des branches | Une branche garde la direction où elle a poussé. | Les longues branches fines s'inclinent avec le poids des feuilles et de l'âge (surtout érable, cèdre). | Manque (léger). |
| Arrosage, engrais | Absents : la santé ne dépend que de la lumière, des racines et des gestes. | Majeurs pour la vigueur. | Manque (prévu : « soins »). |

## 4. Propositions, de la plus utile à la moins utile

| # | Proposition | Gain de réalisme | Coût en performances | Travail |
|---|---|---|---|---|
| 1 | **Pousses fortes** : une pousse très vigoureuse fait plus de nœuds (jusqu'à 8 à 12 en une poussée, nœuds en plus fabriqués au fil de la poussée) et des entre-nœuds longs au milieu (jusqu'à 2 à 3 fois l'entre-nœud de l'espèce) ; la vigueur va davantage aux bourgeons les mieux placés (moins de bourgeons partent, ceux qui partent poussent plus). | Fort : flèches et gourmands, vraie différence entre pousse forte et rameau court, taille de raffinement utile. | Neutre à positif : on gagne en longueur par des entre-nœuds plus longs et moins de bourgeons partis, pas par plus d'entre-nœuds. À vérifier au banc (objectif : même nombre d'entre-nœuds à 8 ans, ± 20 %). | Moyen |
| 2 | **Coupe d'automne et d'hiver** : garder le réveil des bourgeons jusqu'au printemps suivant (ne le remettre à zéro qu'après les poussées de printemps). | Moyen : la taille d'hiver devient efficace, comme en vrai. | Nul. | Petit |
| 3 | **Soleil incliné et « tourner le pot »** : l'ombre est projetée en biais (soleil au sud, environ 45°), l'arbre pousse davantage vers le sud ; nouveau geste pour tourner le pot d'un quart de tour. | Moyen : dissymétrie réaliste et geste d'entretien courant. | Nul (même projection, décalée). | Petit à moyen |
| 4 | **Effeuillage** : feuilles de la repousse 40 à 50 % plus petites au lieu de 30 %. | Faible. | Nul. | Très petit |
| 5 | **Poids des branches** : en fin d'année, les longues branches fines et peu lignifiées s'inclinent un peu (le fil s'y oppose). | Faible à moyen (port des érables et des cèdres). | Faible (une passe par an). | Moyen |
| 6 | **Soins** (arrosage, engrais) : vigueur et santé modulées ; un engrais fort allonge les entre-nœuds (Bonsai Mirai : trop de force donne de longs entre-nœuds). | Fort pour le jeu. | Nul. | Gros (interface, temps qui passe). |
| 7 | **Variations d'une année à l'autre** (année chaude, année sèche : ± 15 % de vigueur). | Faible. | Nul. | Petit |

## 5. Performances : où passe le temps

| Arbre (8 ans) | Entre-nœuds | Simulation (ms/an) | Dessin (ms) | Sommets |
|---|---|---|---|---|
| Orme | 8 500 | 390 | 1 850 | 750 000 |
| Genévrier | 4 900 | 270 | 800 | 340 000 |
| Érable | 2 300 | 105 | 590 | 295 000 |
| Cèdre | 1 660 | 85 | 490 | 210 000 |

- Le dessin coûte 4 à 5 fois plus que la simulation. Le gain le plus net serait de ne redessiner que les axes qui
  ont changé, au lieu de tout l'arbre à chaque paquet de semaines.
- Les propositions 2, 3, 4 et 7 ne coûtent rien. La 1 peut même alléger l'orme (moins de bourgeons partis), si le
  réglage vise le même nombre d'entre-nœuds.
- La limite de 15 000 entre-nœuds reste nécessaire ; l'orme libre l'approche vers 15 ans.

## 6. Plan proposé
1. Étape 38 : proposition 2 (coupe d'automne) et 4 (effeuillage) : petites, sans risque.
2. Étape 39 : proposition 1 (pousses fortes), réglée au banc espèce par espèce, avec le tableau « croissance »
   comparé aux chiffres réels.
3. Étape 40 : proposition 3 (soleil incliné, tourner le pot).
4. Plus tard : 5 (poids), 6 (soins), 7 (années).

## Sources
- Palubicki et al. 2009, « Self-organizing tree models » ; Borchert & Honda 1984 ; loi de Pressler (modèle déjà
  utilisé, voir les cahiers d'étape).
- Kuromatsu Bonsai, « Chinese Elm Bonsai » ; Storm the Castle, « Chinese elm as bonsai » ; Garden Guides, « Facts
  About the Chinese Elm Tree » ; Bonsai Mirai, « Chinese Elm Bonsai ».
- Gardener's Path, « How to Grow and Care for Japanese Black Pines ».
- Buffalo Bonsai Society, « Defoliation » ; Bonsai4me, défoliation partielle.
- Bonsai Nut et AusBonsai, fils sur la rotation des bonsaïs.
