# Étape 41 : style ASCII (essai)

Validé par le joueur. Idée venue d'un reel @ascii.lab (poisson-clown et anémone en caractères).

## Principe
- Troisième style, sur le bouton « Style » : dessiné → réaliste → ASCII fin → ASCII moyen → ASCII gros → dessiné.
  Gardé dans `user://reglages.cfg` (clé `ascii` : taille des cellules, 0 = sans).
- La scène cel shading ne change pas. Un filtre plein écran (`shaders/ascii.gdshader`) la transforme en
  caractères : pousse animée, caméra et jardin d'exposition passent en ASCII sans autre code.
- Les boutons restent au-dessus du filtre, nets.

## Le filtre
- Cellules de 6, 8 ou 12 px (base 720 px de large, multipliées par l'échelle de l'écran).
- 9 échantillons par cellule. Le long d'une ligne ou d'un bord la luminosité change peu : la paire
  d'échantillons la plus calme donne le trait `- | / \`. Sinon, caractère de densité ` .:+=o08B@`
  selon la racine de la luminosité (tons moyens denses sur fond noir).
- Couleur de la scène en teinte pleine, fond noir, légère lueur de la couleur de la cellule.
- Planche de caractères : `ui/ascii_glyphs.png`, générée par `tools/ascii_atlas.py` (DejaVu Sans Mono, libre).

## Vérification
`docs/ascii_41.png` : orme et pin de l'étape 39 passés dans une copie numpy du filtre (cellule 8).
