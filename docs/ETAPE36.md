# Étape 36 : irrégularités du tronc et grosses coupes

Validé par le joueur le 30/11/2026. Fait, à essayer sur le téléphone.

## Constat
- Tronc : section à 12 faces (anguleux sur un tronc épais) ; irrégularités faites de sinus réguliers, qui se voient
  comme une torsade répétée ; côtes sous les branches seulement.
- Coupes : deux disques plats posés sur le bois (bourrelet brun, bois clair), qui ne suivent pas la courbure du
  tronc, ne prennent ni l'écorce ni sa texture, et se referment en rétrécissant comme un rond.

## Ce que disent l'arboriculture et le bonsaï (sources)
- Le cal naît du cambium vivant au bord de la plaie et avance vers le centre, plus vite sur les côtés qu'en haut et
  en bas (MSU 1972 ; Mississippi State Extension P2729 ; Neely, Journal of Arboriculture). La plaie se referme donc
  en œil vertical, puis en fente.
- La taille de la plaie compte, sa forme peu ; la largeur surtout (MSU Extension P2729).
- La pince concave laisse une plaie plus haute que large et légèrement creuse : les bords roulent par-dessus et la
  comblent, la cicatrice finit à fleur du tronc (Tinyroots, Lee Valley, Bonsai Plaza, Bonsai Nut). Une coupe plate ou
  bombée laisse un renflement en cicatrisant ; un chicot laisse une bosse (Bonsai Nut ; Bonsai Tonight).
- Le bois à nu sèche en surface : clair à la coupe, il grisaille en un an ou deux (Neely ; CODIT, Shigo).
- Un cal mal parti se relance en rafraîchissant le bord (Bonsai Tonight) : hors de cette étape.

## 36a : un tronc moins régulier
- Plus de faces sur le bois épais : 12 → 18 au-delà de 4 mm de rayon, 24 au-delà de 8 mm.
- Les sinus réguliers sont remplacés par un bruit irrégulier (bosses et creux qui ne se répètent pas), plus marqué
  avec l'âge et l'épaisseur.
- Col de branche : un léger renflement autour de la base de chaque branche épaisse, sur le tronc (en plus des
  côtes qui existent sous les branches).
- Pied du tronc : les grosses racines qui affleurent prolongent des côtes sur le bas du tronc, qui s'effacent en
  montant.

## 36b : des coupes qui font partie du tronc
- La plaie n'est plus un disque posé : elle est creusée dans les anneaux du tronc eux-mêmes.
  - Forme en ovale vertical (1,3 fois plus haute que large), comme la plaie de pince concave.
  - Fond : bois clair à la coupe, qui grisaille en 2 ans ; creux pour une coupe concave, à fleur pour une coupe
    plate.
  - Bord : un bourrelet d'écorce (même couleur, même texture que le tronc) qui roule vers le centre ; il avance
    surtout par les côtés : l'ovale devient une fente verticale avant de se fermer.
  - Après fermeture : coupe concave, plus rien ou presque ; coupe plate, une légère bosse verticale qui reste.
- Coupe en bout d'axe (tronc ou branche étêtés) : la face de coupe suit le bout du bois, avec le même bourrelet
  d'écorce qui roule sur le bord et avance vers le centre.
- La simulation ne change pas (même vitesse de fermeture, mêmes règles concave / plate).

## Vérification
- Banc : temps de dessin et sommets avant / après (plus de faces sur le bois épais).
- Dessin Python d'un tronçon de tronc avec une plaie à quatre âges (fraîche, à moitié, fente, fermée), en coupe
  concave et plate, avant d'envoyer.

## Résultats
- Banc : scripts sans erreur. Orme de 8 ans : 740 000 → 748 000 sommets (+1 %), dessin 1,89 → 1,81 s (le bruit
  ne sert que sur le bois de plus de 1,5 mm ; les sinus calculés partout sont retirés).
- Simulation : seulement deux champs notés (semaine de la coupe, bosse d'une coupe plate refermée).
- Dessin de la plaie à quatre âges, concave et plate (mêmes formules que le jeu) : `docs/plaies_36.png`. Dans le
  jeu, la plaie est dessinée avec les sommets du tronc (24 faces sur un tronc de 13 mm, soit 1,7 mm par face) :
  plus anguleuse que sur ce dessin.
- Une coupe de la flèche sur une branche latérale (la branche devient le tronc) n'est dessinée que si l'axe tourne
  assez (plus de 12° environ) ; sinon la plaie ne se voit pas.
