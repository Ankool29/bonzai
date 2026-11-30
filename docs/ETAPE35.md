# Étape 35 : textures PixelLab avec relief, pour le style réaliste

Validé par le joueur le 30/11/2026. Fait, à essayer sur le téléphone.

## Constat
- Le joueur aime le rendu des textures PixelLab (essai sur l'orme et le pin), mais telles quelles elles ne se
  raccordent pas et portent leur propre éclairage (ombres dessinées), qui serait faux sous le soleil du jeu.
- Des outils gratuits font « image → relief + couleur » (NormalMap-Online dans le navigateur, Materialize,
  AwesomeBump, GenPBR) : mais à la main, texture par texture, et pas pensés pour le téléphone.

## Outil : `tools/textures.py` (lancé par Claude, jamais par le jeu)
Pour chaque texture, d'une seule commande :
1. Génération PixelLab (256 × 256) ; la clé est lue hors du dépôt, jamais écrite dedans.
2. Raccord : les bords sont fondus avec l'image décalée d'une demi-largeur, pour qu'elle se répète sans couture.
3. Couleur sans éclairage (« albédo ») : l'éclairage dessiné (grandes zones claires et sombres) est retiré en
   divisant par une version très floue de l'image ; les ombres profondes sont éclaircies.
4. Relief : hauteur tirée de la luminosité de l'image d'origine (creux = sombre), sans les grandes variations.
5. Normales : pente de la hauteur (filtre de Sobel), format OpenGL attendu par Godot.
6. Rugosité : écorce mate, un peu moins dans les creux humides.
7. Planche de contrôle (couleur, relief, normales, rendu sous deux éclairages) envoyée au joueur avant intégration.

## Textures
- Écorces : orme, pin, érable, ginkgo, genévrier, cèdre (descriptions tirées des fiches espèces, déjà sourcées).
- Terre du pot et gravier du jardin.

## Dans le jeu
- Style réaliste seulement : l'écorce prend la texture de son espèce (couleur + normales + rugosité) à la place du
  motif calculé ; le motif reste pour le style dessiné.
- Bois de l'année : couleur lisse comme aujourd'hui, la texture apparaît avec l'épaisseur.
- Répétition autour du tronc : nombre entier de répétitions selon la circonférence (comme les motifs), donc pas de
  couture ; le long du tronc, à l'échelle réelle.
- Poids : 8 textures × 3 images de 256 × 256 ≈ 1,5 Mo.

## Vérification
- Planche de contrôle Python avant intégration ; banc (scripts) ; essai sur le téléphone.

## Réalisation
- `tools/textures.py` : génération PixelLab (clé dans `PIXELLAB_KEY`, jamais dans le dépôt), raccord, couleur sans
  éclairage, relief, rugosité, planche de contrôle (colonnes : image PixelLab, couleur répétée deux fois, relief,
  rendu sous deux lumières rasantes).
- Relief : pas de carte de normales ; le shader tire la pente de la hauteur par dérivées d'écran (comme pour les
  motifs à l'étape 34), ce qui évite d'ajouter des tangentes aux maillages. Deux fichiers par écorce :
  `<nom>_couleur.png` (A = rugosité) et `<nom>_relief.png`.
- Terre et gravier : PixelLab a rendu des surfaces presque unies, sans intérêt ; on garde les motifs calculés.
- Écorces : les 6 espèces, choisies par espèce comme les motifs (marche aussi avec les anciennes sauvegardes).
  Une répétition couvre 3 cm ; les rameaux de moins de 3 mm de tour restent lisses, la texture arrive jusqu'à 1 cm.
