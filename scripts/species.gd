class_name Species
## Fiches espèces : chaque clé remplace la variable du même nom dans TreeSim.

const ELM := {
	"name": "Orme de Chine",
	# Doc (UF/IFAS ST-652, UConn, Flora of North America) : feuilles alternes, simples, dentées, base oblique,
	# limbe 2-6 cm (réduit à ~2 cm en bonsaï), pétiole 2-6 mm ; rameaux de l'année gris-brun, fins ;
	# écorce desquamée en plaques marbrées gris, olive, beige, orangé ; automne jaune à rouge-violet.
	# rameaux fins gris-brun ; écorce : voir le mode « lacebark » du shader
	"bark_colors": [Color(0.55, 0.53, 0.48), Color(0.5, 0.52, 0.44), Color(0.66, 0.45, 0.3), Color(0.3, 0.25, 0.21)],
	"foliage_size": 0.02,
	# Pousses de l'année (étape 11) : 3 feuilles déjà formées dans le bourgeon, plus selon la vigueur (jusqu'à 8),
	# entre-nœuds courts (5 à 15 mm), feuilles plus grandes vers le bout, croissance en zigzag (sympodiale).
	"internode": 0.010,
	"alpha": 0.96,         # étape 39 : la vigueur va aux bourgeons qui partent ; 1,6 donnait 60 % d'entre-nœuds en plus
	"ad": 0.6,              # dominance apicale (décurrent, étape 39)
	"syl": 3.0,
	"apical": 0.5,
	"max_per_flush": 8,
	"preformed": 3,
	"spur_len": 0.5,
	"leaf_area": 0.5,
	"sympodial": true,
	"branch_angle": deg_to_rad(45.0),
	"phyllotaxy": deg_to_rad(180.0),  # alterne distique
	"w_light": 0.35,
	"w_up": 0.06,
	"jitter": 0.06,
	"shed_ratio": 0.04,
	"bud_life": 52 * 8,
	"backbud_chance": 0.6,
	"capacity": 15000,
	"max_sprouts": 4,
	# Racines (étape 23a) — orme : 7 racines primaires, secteurs marqués.
	"root_n": 7,
	"root_tap": 0,
	"root_dip": 8.0,
	"root_branch": 0.35,
	"root_mix": 0.25,
	"flushes": {14: 1.0, 22: 0.7, 30: 0.4},  # printemps, début et fin d'été, de plus en plus faibles
	"leaf_shape": 0,
	"young_color": Color(0.55, 0.47, 0.38),
	"autumn_color": Color(0.82, 0.6, 0.2),
	"opposite": false,
	"fork": false,
	"bud_color": Color(0.42, 0.28, 0.18),
	"bud_size": 0.001,
	"light_exp": true,
	"whorl": 0,          # bourgeon latéral à chaque nœud
	"leaf_years": 0,     # caduc
	"heal": 1.0,          # vitesse de fermeture des plaies
	"fall_span": 4.0,     # semaines sur lesquelles tombent les feuilles
	"leaf_colors": [Color(0.24, 0.38, 0.16), Color(0.2, 0.33, 0.15)],  # vert foncé brillant (UF/IFAS)
	"spur_years": 5.0,    # âge max des rameaux courts qui portent une rosette
}

## Pin noir du Japon : une poussée par an (chandelle), bourgeons en couronne au bout de la pousse,
## forte dominance apicale, aiguilles 3 ans, presque pas de rebourgeonnage sur le vieux bois.
const PINE := {
	"name": "Pin noir du Japon",
	# Doc (étape 12) : Gymnosperm Database, Conifer Society, Wikipédia, Annals of Botany 2004 (bourgeon du pin),
	# Bonsai Tonight (mekiri, types de bourgeons, rebourgeonnage), Björn Bjorholm. Chandelle préformée : base
	# d'écailles nue, paires d'aiguilles (7-12 cm, 3-4 ans), couronne de bourgeons au bout ; poussée d'été si
	# très vigoureux ; mekiri : 0 à 5 bourgeons 2-4 semaines après, pousses et aiguilles plus courtes.
	# plaques gris foncé, fissures profondes brun-rouge
	"bark_colors": [Color(0.38, 0.33, 0.31), Color(0.45, 0.4, 0.37), Color(0.4, 0.34, 0.3), Color(0.36, 0.18, 0.12)],
	"internode": 0.02,
	"alpha": 1.6,
	"ad": 0.1,              # dominance apicale (excurrent ; couronnes de bourgeons au printemps suivant, étape 39)
	"syl": 99.0,
	"apical": 0.62,
	"max_per_flush": 5,
	"branch_angle": deg_to_rad(70.0),
	"phyllotaxy": deg_to_rad(137.5),  # spirale
	"w_light": 0.2,
	"w_up": 0.1,
	"jitter": 0.05,
	"shed_ratio": 0.06,  # aime la lumière
	"bud_life": 52 * 3,  # les bourgeons latents meurent avec les aiguilles
	"backbud_chance": 0.5,  # bourgeons d'aiguilles, en saison (voir prune)
	"capacity": 15000,
	"max_sprouts": 0,
	# Racines (étape 23a) — pin : pivot et 4 latérales, peu ramifiées.
	"root_n": 4,
	"root_tap": 1,
	"root_dip": 12.0,
	"root_branch": 0.25,
	"root_mix": 0.4,
	"flushes": {16: 1.0, 27: 0.3},
	"preformed": 0,
	"spur_len": 0.8,
	"leaf_area": 1.0,
	"sympodial": false,
	"leaf_shape": 0,
	"young_color": Color(0.55, 0.47, 0.38),
	"autumn_color": Color(0.82, 0.6, 0.2),
	"opposite": false,
	"fork": false,
	"bud_color": Color(0.86, 0.83, 0.76),
	"bud_size": 0.006,
	"light_exp": false,
	"whorl": 4,
	"leaf_years": 3,
	"heal": 1.0,          # vitesse de fermeture des plaies
	"fall_span": 4.0,     # semaines sur lesquelles tombent les feuilles
	"leaf_colors": [Color(0.24, 0.38, 0.16), Color(0.2, 0.33, 0.15)],  # inutilisé (aiguilles)
	"spur_years": 5.0,    # âge max des rameaux courts qui portent une rosette
}


const MAPLE := {
	"name": "Érable du Japon",
	# Doc (étape 13) : Virginia Tech Dendrology, UConn Plant Database, NC State Extension, Utah State Extension,
	# bonsai4me, Bonsai Tonight (pinçage, entre-nœuds, effeuillage), forums UBC et Houzz (paires alternées).
	# Feuilles et bourgeons opposés, paires tournées d'un quart de tour ; pas de vrai bourgeon terminal :
	# fourche au bout des rameaux ; pousse de printemps : une paire serrée puis de longs entre-nœuds ;
	# limbe palmé de 5 à 7 lobes dentés, long pétiole ; jeunes rameaux verts à rouges, écorce lisse gris clair.
	"bark_colors": [Color(0.58, 0.58, 0.55), Color(0.62, 0.62, 0.58), Color(0.55, 0.56, 0.5), Color(0.42, 0.42, 0.4)],
	"foliage_size": 0.035,
	"leaf_shape": 1,
	"young_color": Color(0.6, 0.25, 0.2),
	"autumn_color": Color(0.85, 0.2, 0.1),
	"internode": 0.02,
	"alpha": 1.28,         # étape 39 : 1,6 × 0,8 (même raison que l'orme)
	"ad": 0.6,              # dominance apicale (décurrent, étape 39)
	"syl": 3.0,
	"apical": 0.5,         # dominance du haut réduite (étape 18) : houppier plus étalé
	"max_per_flush": 4,    # paires de feuilles
	"preformed": 0,
	"spur_len": 0.4,
	"leaf_area": 0.5,      # deux bourgeons par nœud
	"sympodial": false,
	"opposite": true,
	"fork": true,
	"branch_angle": deg_to_rad(50.0),
	"phyllotaxy": deg_to_rad(90.0),  # opposées décussées
	"w_light": 0.35,
	"w_up": 0.08,
	"jitter": 0.06,
	"shed_ratio": 0.04,
	"bud_life": 52 * 4,
	"backbud_chance": 0.5,
	"capacity": 15000,
	"max_sprouts": 2,
	# Racines (étape 23a) — érable : nombreuses racines superficielles, système intégré.
	"root_n": 9,
	"root_tap": 0,
	"root_dip": 5.0,
	"root_branch": 0.45,
	"root_mix": 0.6,
	"flushes": {14: 1.0, 24: 0.5},
	"bud_color": Color(0.62, 0.16, 0.12),
	"bud_size": 0.0013,
	"light_exp": true,
	"whorl": 0,
	"leaf_years": 0,
	"heal": 1.0,          # vitesse de fermeture des plaies
	"fall_span": 4.0,     # semaines sur lesquelles tombent les feuilles
	"leaf_colors": [Color(0.3, 0.46, 0.18), Color(0.26, 0.4, 0.16)],  # vert tendre
	"spur_years": 5.0,    # âge max des rameaux courts qui portent une rosette
}

## Ginkgo : pousses longues aux feuilles espacées, rameaux courts (rosettes) très durables, pousse lente,
## couronne ouverte, feuilles en éventail jaune vif en automne, tombées en quelques jours.
const GINKGO := {
	"name": "Ginkgo biloba",
	# Doc (étape 25) : Critchfield 1970 (Bot. Gaz., USDA) et Leigh et al. 2011 (New Phytologist) : rameaux courts
	# aux entre-nœuds minimes, feuilles préformées en éventail ; pousses longues aux feuilles bilobées.
	# Conifer Society : rameaux courts dès le bois de 2 ans, 1-2 cm en plusieurs années, jaune vif à l'automne,
	# chute en 1 à 15 jours. EBSCO : rosettes chaque année pendant des années puis allongement possible.
	# UF/IFAS ST-273 : pousse lente, couronne ouverte. Bonsai Nut : rabattage sévère possible, repart sur le
	# tronc et rejette du pied ; Phoenix Bonsai : les cicatrices ne se referment pas. Prototype : check/gink.py.
	"bark_colors": [Color(0.6, 0.56, 0.5), Color(0.52, 0.48, 0.43), Color(0.55, 0.5, 0.44), Color(0.33, 0.28, 0.24)],
	"foliage_size": 0.03,
	"internode": 0.025,    # pousse longue : feuilles espacées
	"alpha": 1.4,          # pousse lente (environ la moitié de la hauteur de l'orme à 6 ans, au portage)
	"ad": 0.6,              # dominance apicale (décurrent en vieillissant, étape 39)
	"syl": 3.0,
	"apical": 0.55,
	"max_per_flush": 4,
	"preformed": 0,
	"spur_len": 0.3,       # rameau court : presque pas d'allongement
	"leaf_area": 0.5,
	"sympodial": false,
	"branch_angle": deg_to_rad(50.0),
	"phyllotaxy": deg_to_rad(137.5),  # alterne spiralée
	"w_light": 0.25,
	"w_up": 0.12,          # jeune arbre élancé
	"jitter": 0.08,        # branches un peu erratiques
	"shed_ratio": 0.04,
	"bud_life": 52 * 10,
	"backbud_chance": 0.6,
	"capacity": 15000,
	"max_sprouts": 6,      # rejette volontiers après une taille sévère, jusqu'au pied
	# Racines (étape 23a) — ginkgo : racines profondes, pivotantes.
	"root_n": 5,
	"root_tap": 1,
	"root_dip": 10.0,
	"root_branch": 0.3,
	"root_mix": 0.4,
	"flushes": {15: 1.0, 22: 0.25},  # une vraie poussée au printemps, à peine une reprise en été
	"leaf_shape": 2,
	"young_color": Color(0.5, 0.45, 0.38),
	"autumn_color": Color(0.95, 0.8, 0.15),
	"opposite": false,
	"fork": false,
	"bud_color": Color(0.45, 0.36, 0.26),
	"bud_size": 0.0015,
	"light_exp": true,
	"whorl": 0,
	"leaf_years": 0,
	"heal": 0.15,          # plaies qui ne se referment presque pas
	"fall_span": 1.0,      # chute en quelques jours
	"leaf_colors": [Color(0.42, 0.56, 0.2), Color(0.36, 0.5, 0.18)],  # vert clair vif dessus comme dessous (Virginia Tech)
	"spur_years": 12.0,    # rosettes pendant de nombreuses années
}

## Genévrier de Chine, Shimpaku (étape 31, docs/ETAPE31.md).
const JUNIPER := {
	"name": "Genévrier Shimpaku",
	# Doc : Ruhr-Universität Bochum (Cupressaceae), University of Illinois, Gymnosperm Database : écailles de 1-3 mm
	# en paires croisées sur 4 rangs, rameau-cordon de 1 mm ; aiguilles juvéniles 4-12 mm, par trois, écartées,
	# deux bandes pâles. Virginia Tech : rameau vert plusieurs années puis brun. UNH : pousse toute la saison.
	# Extension (Penn State, Gardener's Path) : rien ne repart du bois nu. Bonsai Bark, Shohin Europe, Bjorholm :
	# couper aux ciseaux, ne pas pincer, pas plus de 30 % du feuillage. Écorce brun-rouge en lanières (NC State).
	"bark_colors": [Color(0.5, 0.4, 0.34), Color(0.44, 0.33, 0.27), Color(0.62, 0.33, 0.2), Color(0.24, 0.16, 0.12)],
	"foliage_size": 0.008,  # cordons d'écailles
	"internode": 0.008,
	"alpha": 1.4,
	"ad": 0.1,              # dominance apicale (pousse continue, rameaux de l'année, étape 39)
	"syl": 0.0,
	"apical": 0.55,
	"max_per_flush": 4,
	"preformed": 2,
	"spur_len": 0.6,
	"leaf_area": 0.5,
	"sympodial": false,
	"branch_angle": deg_to_rad(45.0),
	"phyllotaxy": deg_to_rad(90.0),  # paires croisées
	"w_light": 0.3,
	"w_up": 0.08,
	"jitter": 0.08,
	"shed_ratio": 0.05,     # l'intérieur à l'ombre brunit
	"bud_life": 52 * 4,     # les bourgeons meurent avec les écailles : rien sur le bois nu
	"backbud_chance": 0.3,
	"capacity": 15000,
	"max_sprouts": 0,
	# Racines : fasciculées, nombreuses et fines.
	"root_n": 6,
	"root_tap": 0,
	"root_dip": 8.0,
	"root_branch": 0.4,
	"root_mix": 0.3,
	"flushes": {14: 1.0, 19: 0.6, 24: 0.5, 30: 0.4},  # pousse continue jusqu'au bilan de fin d'été
	"leaf_shape": 3,
	"young_color": Color(0.36, 0.5, 0.24),
	"autumn_color": Color(0.82, 0.6, 0.2),
	"opposite": true,
	"fork": false,
	"bud_color": Color(0.36, 0.5, 0.24),
	"bud_size": 0.0006,
	"light_exp": true,      # ombre progressive : en tout-ou-rien, les coussins serrés s'étouffaient (banc, étape 31)
	"whorl": 0,
	"leaf_years": 4,
	"heal": 0.6,
	"fall_span": 4.0,
	"leaf_colors": [Color(0.45, 0.62, 0.25), Color(0.2, 0.36, 0.18)],  # pousse de l'année vert vif, puis vert sombre
	"spur_years": 5.0,
}

## Cèdre de l'Atlas (étape 32, docs/ETAPE32.md).
const CEDAR := {
	"name": "Cèdre de l'Atlas",
	# Doc : Wikipédia (Cedrus), Trees and Shrubs Online, RHS, Gymnosperm Database, van den Berk : rameaux longs
	# (charpente, aiguilles isolées en spirale) et rameaux courts (rosettes de 20 à 40 aiguilles de 2-2,5 cm).
	# Sabatier, Baradat, Barthélémy (INRA) : une seule poussée par an chez l'Atlas. Branches qui s'étalent en
	# plateaux. Écorce lisse et grise, puis petites plaques, brun-rouge dessous (Virginia Tech, Britannica).
	# Bonsaï (BCI, AusBonsai, Bonsai Nut) : pincer les pousses tendres, peu de repousse sur le vieux bois,
	# cicatrisation très lente.
	"bark_colors": [Color(0.46, 0.45, 0.44), Color(0.38, 0.37, 0.37), Color(0.5, 0.32, 0.24), Color(0.2, 0.19, 0.19)],
	"foliage_size": 0.015,  # aiguilles (2-2,5 cm en nature, plus courtes en pot)
	"internode": 0.01,
	"alpha": 1.6,
	"ad": 0.2,              # dominance apicale (excurrent, étape 39)
	"syl": 3.0,
	"apical": 0.6,
	"max_per_flush": 6,
	"preformed": 3,
	"spur_len": 0.5,
	"leaf_area": 0.5,
	"sympodial": false,
	"branch_angle": deg_to_rad(65.0),  # branches très ouvertes
	"phyllotaxy": deg_to_rad(137.5),
	"w_light": 0.3,
	"w_up": 0.05,            # peu attirées vers le haut : plateaux
	"jitter": 0.06,
	"shed_ratio": 0.04,
	"bud_life": 52 * 8,      # rameaux courts actifs 8 ans, puis bois nu
	"backbud_chance": 0.2,   # repousse difficile
	"capacity": 15000,
	"max_sprouts": 0,
	# Racines : pivot puis traçantes.
	"root_n": 5,
	"root_tap": 1,
	"root_dip": 14.0,
	"root_branch": 0.35,
	"root_mix": 0.4,
	"flushes": {17: 1.0},    # une seule poussée (polycyclisme rare chez l'Atlas)
	"leaf_shape": 4,
	"young_color": Color(0.55, 0.53, 0.45),
	"autumn_color": Color(0.82, 0.6, 0.2),
	"opposite": false,
	"fork": false,
	"bud_color": Color(0.5, 0.38, 0.26),
	"bud_size": 0.001,
	"light_exp": true,
	"whorl": 0,
	"leaf_years": 4,         # aiguilles isolées des rameaux longs
	"heal": 0.4,             # cicatrisation très lente
	"fall_span": 4.0,
	"spur_years": 8.0,
	"leaf_colors": [Color(0.36, 0.52, 0.5), Color(0.3, 0.45, 0.43)],  # bleu-vert glauque
}

const ALL := [ELM, PINE, MAPLE, GINKGO, JUNIPER, CEDAR]
