# Étape 39 (refaite) : dominance apicale et contrôle apical, par espèce

En attente de validation par le joueur. La première version (PR #77) renforçait le contrôle apical de presque toutes
les espèces sans recherche préalable : c'était l'inverse de la réalité pour l'orme et l'érable. Elle est remplacée.

## Botanique (sources)
- Deux mécanismes distincts :
  - **dominance apicale** : la pointe d'une pousse empêche ses bourgeons latéraux de démarrer (Cline 1997,
    « Concepts and terminology of apical dominance ») ;
  - **contrôle apical** : les pousses du dessus freinent la croissance des branches déjà parties ; si on les coupe,
    la branche grandit et se redresse (Wilson 2000, American Journal of Botany 87:601).
  - La séparation en deux phases (démarrage des bourgeons, puis croissance sous contrôle apical) est reprise par
    Cline et Harrington 2007 (Canadian Journal of Forest Research 37:74).
- Port de l'arbre (Journal of Arboriculture 6(4):105 ; Brown, McAlpine et Kormanik 1967) :
  - **excurrent** (la plupart des conifères : pin, cèdre) : dominance apicale **faible** (un rameau latéral à presque
    chaque nœud de la pousse de l'année) mais contrôle apical **fort** : la flèche domine, silhouette conique ;
  - **décurrent** (la plupart des feuillus : orme, érable) : dominance apicale **forte** (peu ou pas de rameaux
    latéraux sur la pousse de l'année) mais contrôle apical **faible** : les branches concurrencent la flèche, cime
    ronde. Tous les arbres commencent excurrents et la plupart deviennent décurrents en vieillissant (Alabama
    Extension FOR-2163).
  - Attention : certains textes de vulgarisation appellent « dominance apicale » ce qui est le contrôle apical
    (Iowa State) ; on suit ici la terminologie de Cline et de Wilson.
- Ramification **proleptique** : chez la plupart des espèces tempérées, les bourgeons latéraux ne partent pas
  l'année où ils se forment ; ils passent l'hiver et partent au printemps suivant (Wu et Hinckley 2001, cité par
  Cline et Dong-Il 2002, Annals of Botany ; orme : bourgeons proleptiques, Ulmus procera, thèse Massey). Les
  rameaux **sylleptiques** (partis la même saison) sont l'exception, sur les jeunes arbres et les pousses très
  vigoureuses ; ils ont un premier entre-nœud long (CIRAD, GreenLab).
- Plusieurs poussées dans l'année chez les jeunes arbres : c'est surtout la **pointe** qui repousse (Cline et
  Harrington 2007).

## Écart dans le jeu aujourd'hui
- Les bourgeons latéraux nés au printemps partent dès les poussées d'été de la même année (ramification sylleptique
  quasi systématique) : trop de pointes, vigueur dispersée, pousses courtes (9e décile vers 4 cm sur l'orme).
- Un seul réglage (part apicale λ) pour toutes les espèces : pas de différence excurrent / décurrent.

## Ce qui change
1. **Bourgeons proleptiques** : un bourgeon latéral né dans l'année ne part pas avant le printemps suivant, sauf
   sur une pousse très vigoureuse (vigueur au-dessus d'un seuil par espèce) : rameau sylleptique, premier
   entre-nœud long. Les poussées d'été font surtout repousser les pointes. Le pincement, la coupe et l'effeuillage
   lèvent cette règle sur les bourgeons qu'ils réveillent (comme aujourd'hui).
2. **Dominance apicale par espèce** (`ad`) : au printemps, la probabilité qu'un bourgeon latéral d'un an parte
   diminue avec la force de la dominance ; les bourgeons du haut de la pousse partent d'abord (acrotonie, déjà
   présente). Forte : orme, érable, ginkgo. Faible : pin (déjà réglé par les couronnes), cèdre, genévrier.
3. **Contrôle apical par espèce** (`ac`, part de vigueur gardée par la flèche et les pousses du haut) : fort pour
   le pin et le cèdre (silhouette conique) ; faible pour l'orme, l'érable, le ginkgo (cime ronde), qui deviennent
   d'autant plus étalés qu'ils vieillissent.
4. La première version (`dominance`, `neo`, `len_max`) est retirée sauf l'entre-nœud plus long des pousses très
   vigoureuses, s'il reste utile après le réglage.

## Vérification
- Banc, 6 espèces : nombre de pointes, part des rameaux sylleptiques, longueur des pousses (moyenne, 9e décile,
  plus longue), hauteur et largeur (rapport largeur / hauteur : conique pour le pin et le cèdre, ronde pour l'orme
  et l'érable), entre-nœuds et sommets à 8 ans (objectif : pas plus qu'avant).
- Cible pour l'orme libre en pot de 8 L : pousses fortes de 5 à 8 nœuds (Kuromatsu Bonsai), 9e décile au-delà de
  10 cm, cime plus large que haute en vieillissant.
- Dessin Python de la silhouette de chaque espèce à 8 ans avant d'envoyer.

## Résultats (banc, 8 ans, graine 1, sans taille)
![Silhouettes à 8 ans](silhouettes_39.png)

| Espèce | Entre-nœuds | Haut. / larg. (cm) | Sommets |
|---|---|---|---|
| Orme | 7 758 | 61 / 82 | 965 k (avant 750 k) |
| Pin | 2 491 | 154 / 61 | 261 k |
| Érable | 2 399 | 45 / 35 | 314 k (avant 295 k) |
| Ginkgo | 1 317 | 75 / 57 | 178 k |
| Genévrier | 3 733 | 37 / 28 | 235 k |
| Cèdre | 2 542 | 42 / 29 | 255 k |

- Pin et cèdre coniques, orme plus large que haut : conforme.
- Pousses de l'orme en 5e année : moyenne 4,0 cm, 9e décile 7,8 cm (avant 3,6), plus longue 16,3 cm, 19 nœuds au plus.

## Limites
- Cible du 9e décile (> 10 cm) pas atteinte : 7,8 cm.
- Orme +29 % de sommets à 8 ans : plus de rameaux à dessiner.
- Érable encore peu étalé (45 × 35 cm).
- Vigueur de l'orme (×0,6) et de l'érable (×0,8) baissée pour garder le nombre d'entre-nœuds raisonnable.
