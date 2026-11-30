# Étape 34 : essai d'un style très réaliste

Validé par le joueur le 30/11/2026. Fait, à essayer sur le téléphone.

## Principe
- C'est un essai : un bouton « Style » passe du style actuel (cel shading, contours) au style réaliste et
  inversement, à tout moment ; le choix est gardé dans `user://`. Rien n'est retiré du style actuel.
- Mêmes maillages et mêmes motifs d'écorce par espèce (`toon.gdshader`), mais éclairés autrement : pas de nouveau
  calcul de l'arbre, coût surtout dans le shader et les ombres.
- Limites du moteur de rendu « Mobile » de Godot (celui du projet) : pas d'occlusion ambiante d'écran (SSAO), ni
  d'éclairage global. On les remplace par des astuces ci-dessous.

## Ce qui change en style réaliste
- Lumière : éclairage continu (plus de paliers), ombres portées douces aussi en mode travail, ciel procédural qui
  donne la lumière ambiante (bleutée à l'ombre, chaude au soleil), rendu « filmique » (tonemap AgX) et léger halo
  sur les zones très claires.
- Occlusion : l'intérieur du houppier est assombri d'après la grille d'ombre que la simulation calcule déjà (la
  lumière reçue par chaque entre-nœud), passée au dessin. Gratuit, et fidèle à ce que voit l'arbre.
- Écorce : relief tiré du motif (fissures et plaques en creux, crêtes en relief) par « bump mapping » dans le
  shader ; petite brillance sur le bois jeune, mate sur la vieille écorce.
- Feuilles : plus de contour noir ; nervures fines et claires ; légère variation de teinte d'une feuille à
  l'autre ; lumière qui traverse la feuille vue à contre-jour ; reflet doux sur la cuticule (plus marqué sur le
  ginkgo et les aiguilles de pin et de cèdre, mat sur l'érable).
- Contours noirs retirés partout (arbre, pot, pierre).
- Terre, gravier, pot : relief et brillance réalistes (terre mate, émail du pot légèrement brillant).
- Jardin d'exposition : même lumière, ombres plus longues.

## Vérification
- Pas de Godot ici : je ne peux pas voir le rendu. Je vérifie le shader à la relecture et au banc (qui compile les
  scripts mais pas les shaders), puis c'est ton essai sur le téléphone qui décide.
- Mesure dans les infos (comme maintenant) : si les ombres en mode travail font chauffer le téléphone, un
  réglage les coupe.

## Après l'essai
- Si le style te plaît, on le garde (et on décide si le style actuel reste en option) ; sinon on retire le bouton.

## Réalisation
- Réglage global de shader `realistic` (project.godot, `[shader_globals]`), changé par le bouton « Style » de
  l'onglet du temps et gardé dans `user://reglages.cfg`.
- `toon.gdshader` : `light()` continu (enveloppe douce pour les feuilles, translucidité à contre-jour, reflet de
  Blinn), relief par dérivées d'écran sur l'écorce (0,6 mm, nul sur le bois de l'année), la terre et le gravier,
  occlusion `AO`, teinte propre à chaque feuille, nervures claires et sans contour.
- Occlusion : `TreeMesh._ao` lit la grille d'ombre de la simulation (0,35 au cœur du houppier, 1 en plein soleil) :
  CUSTOM3 du bois (un nombre par sommet), CUSTOM1.w des feuilles et des aiguilles.
- `outline.gdshader` : contour réduit à rien en style réaliste.
- Environnement : ciel procédural (lumière ambiante et reflets), tonemap AgX, léger halo, soleil plus fort et
  chaud, ombres à bord doux, ombres aussi en mode travail.
- Banc : scripts sans erreur, mêmes sommets qu'avant. Les shaders ne sont pas compilés par le banc (sans écran).
