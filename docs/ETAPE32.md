# Étape 32 : cèdre de l'Atlas (Cedrus atlantica)

Validé par le joueur le 29/11/2026. Fait.

## Botanique (sources)
- Rameaux de deux sortes : les rameaux longs font la charpente des branches, les rameaux courts (« spurs »)
  portent l'essentiel des aiguilles (Wikipédia, Cedrus ; Trees and Shrubs Online).
- Aiguilles de 1 à 3,5 cm, raides, à 3-4 faces, vert terne à bleu-vert glauque : isolées et en spirale sur la pousse
  longue de l'année, en rosettes de 15 à 45 au bout des rameaux courts (Wikipédia ; RHS ; Gymnosperm Database ;
  van den Berk : 20 à 40, 2 à 2,5 cm).
- Une seule poussée par an chez l'Atlas : la deuxième poussée (polycyclisme) y est rare, contrairement au cèdre du
  Liban (Sabatier, Baradat, Barthélémy, INRA ; CIRAD AMAP). Les pousses des branches poussent moins longtemps et
  moins vite que celles du tronc ; des rameaux anticipés n'apparaissent que sur le tronc et les grosses branches
  (Sabatier et Barthélémy, Annals of Botany 1999).
- Port : conique jeune, puis branches maîtresses montantes qui s'étalent à l'horizontale, en plateaux ; pointe du
  tronc souple et penchée (Trees and Shrubs Online ; NC State ; Virginia Tech ; Gymnosperm Database).
- Écorce lisse et grise pendant des années, puis fissurée en petites plaques qui s'écaillent, brun-rouge dessous,
  gris foncé à l'air (Virginia Tech ; Gymnosperm Database ; van den Berk ; Britannica).
- Bonsaï : on pince les pousses tendres ; rabattre une branche sur un rameau latéral fait pousser les rameaux
  courts voisins, lentement ; peu de repousse sur le vieux bois nu ; les plaies cicatrisent très lentement, éviter
  les grosses coupes (Bonsai Clubs International ; AusBonsai ; Bonsai Nut).

## Ce qui change dans le jeu
- Fiche `Species.CEDAR` : bourgeons isolés en spirale, une poussée par an (semaine 17), branches très ouvertes et
  peu attirées vers le haut (plateaux), aiguilles vivant 4 ans sur les rameaux longs, rameaux courts actifs 8 ans,
  repousse rare sur le bois nu, cicatrisation lente, racine pivot.
- Dessin (`leaf_shape` 4) :
  - pousse longue de l'année : aiguilles isolées en spirale ;
  - rameaux courts : sur le bois de 1 à 8 ans, chaque bourgeon latéral qui dort porte une rosette d'une vingtaine
    d'aiguilles bleu-vert, qui sort au printemps ;
  - écorce : motif à plaques du pin, en gris, brun-rouge dans les écailles.
- Taille : comme les autres résineux. Pincer une pousse tendre fait partir les rameaux courts voisins ; couper
  sous les rameaux courts (bois nu de plus de 8 ans) ne fait presque rien repartir.

## Vérification
- Banc : mesures par espèce (pousse, temps de calcul, sommets), robustesse sur 4 graines.
- Export d'un cèdre de 6 ans et dessin Python avant d'envoyer : port en plateaux, rosettes sur les rameaux courts.

## Hors de cette étape
- Pointe penchée du tronc, cônes.

## Résultats (banc)
- 6 ans en été, 4 graines : 807 à 1023 entre-nœuds, 25 à 29 cm de haut, 16 à 24 cm de large, 226 à 264 rameaux
  courts, santé 1,1 à 1,2.
- 8 ans : 1660 entre-nœuds, 0,04 s de simulation par an, 0,3 s de dessin, 350 000 sommets (les rosettes pèsent
  lourd : 240 sommets chacune).
- Aiguilles dessinées à 1,5 cm (2 à 2,5 cm en nature, plus courtes en pot).
- Port encore conique à 6 ans, comme un jeune cèdre ; les plateaux viendront avec l'âge et la taille.
- Dessin de vérification : `docs/cedre_verif.png`.
