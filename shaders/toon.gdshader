// Cel shading : éclairage arrondi à 3 tons nets (lumière, mi-teinte, ombre), ombres portées nettes.
// L'ombre prend la couleur de la lumière ambiante (bleutée), pas du gris.
// pattern : 0 = couleur de sommet × albedo ; 1 = écorce d'orme (plaques) ; 2 = écorce de pin (fissures) ;
// 3 = terre (granulés) ; 4 = écorce d'érable (lisse, stries) ; 5 = gravier ratissé (lignes, ondes autour des pierres) ;
// 6 = écorce de ginkgo (crêtes et sillons) ; 7 = écorce de genévrier (lanières, étape 31). Étape 27 : motifs revus d'après les descriptions botaniques (docs/ETAPE27.md),
// prototype numpy : check/ecorce2.py. Écorce : UV.x = fraction du tour, UV.y = longueur (m), UV2.x = cellules de 2,5 mm
// sur le tour ; couleur de sommet rgb = teinte, a = part de teinte unie (rameau de l'année, bois mort, sélection).
// Étape 34 : style réaliste (global « realistic ») : éclairage continu, relief de l'écorce et de la terre (bump
// mapping tiré du motif), occlusion d'après la lumière de la simulation, feuilles translucides et sans contour.
shader_type spatial;
render_mode cull_disabled;

#include "res://shaders/anim.gdshaderinc"

uniform int anim = 0;  // 0 : immobile, 1 : bois animé, 2 : feuilles ou aiguilles animées
uniform bool deciduous = true;  // feuilles qui jaunissent en automne
uniform vec3 young_color : source_color = vec3(0.55, 0.47, 0.38);  // rameau de l'année
uniform vec3 dry_color : source_color = vec3(0.85, 0.82, 0.75);    // bois mort
uniform vec3 autumn_color : source_color = vec3(0.82, 0.6, 0.2);

uniform vec4 albedo : source_color = vec4(1.0);
uniform int pattern = 0;
// Étape 35 : écorce en texture (PixelLab traitée par tools/textures.py), style réaliste seulement.
uniform bool use_tex = false;
uniform sampler2D bark_tex : source_color, filter_linear_mipmap, repeat_enable;      // RGB couleur, A rugosité
uniform sampler2D bark_height : hint_default_white, filter_linear_mipmap, repeat_enable;
// Étape 37 : détail des feuilles (orme, érable) ; la texture ne donne que le clair-obscur, la couleur reste
// celle de l'espèce et de la saison.
uniform bool use_leaf_tex = false;
uniform sampler2D leaf_tex : source_color, filter_linear_mipmap, repeat_enable;
const float LEAF_TEX = 0.5;  // une texture couvre la largeur de la feuille (nervure centrale au milieu)
const float TEX_SIZE = 0.012;  // une répétition de la texture couvre 1,2 cm (3 cm : écailles trop grosses)
uniform vec3 tone1 : source_color = vec3(0.56, 0.55, 0.5);
uniform vec3 tone2 : source_color = vec3(0.5, 0.52, 0.42);
uniform vec3 tone3 : source_color = vec3(0.72, 0.5, 0.3);
uniform vec3 fissure : source_color = vec3(0.33, 0.28, 0.24);
uniform vec3 stones[3];
uniform int leaf_shape = -1;  // feuilles : 0 orme, 1 érable, 2 ginkgo ; contour et nervures tracés ici (audit, phase 2)  // gravier : x, z, rayon des pierres (coordonnées du monde)

global uniform bool realistic;
varying vec3 wpos;
varying float v_ao;     // occlusion : lumière reçue à cet endroit d'après la grille d'ombre de la simulation
varying float v_tint;   // hasard propre à chaque feuille
varying float v_leaf;   // 1 : feuille ou aiguille (translucide)
varying float v_spec;   // brillance du reflet
varying float young_k;
varying float dry_k;
varying float autumn_k;

float h(vec2 p, float s) {
	return fract(sin(dot(p, vec2(12.9898, 78.233)) + s) * 43758.5453);
}

// Bruit de valeur lissé, périodique en x (période per) pour ne pas faire de couture autour du tronc.
float vn(vec2 p, float per, float s) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float x0 = mod(i.x, per);
	float x1 = mod(i.x + 1.0, per);
	return mix(mix(h(vec2(x0, i.y), s), h(vec2(x1, i.y), s), f.x),
			mix(h(vec2(x0, i.y + 1.0), s), h(vec2(x1, i.y + 1.0), s), f.x), f.y);
}

// Cellules de Voronoï, périodiques en x (le tour du tronc) : (distance au centre, écart au bord, hasard de la cellule).
vec3 voro(vec2 p, float per, float sd) {
	vec2 ip = floor(p);
	vec2 fp = fract(p);
	float d1 = 9.0;
	float d2 = 9.0;
	float id = 0.0;
	for (int j = -1; j <= 1; j++) {
		for (int i = -1; i <= 1; i++) {
			vec2 g = vec2(float(i), float(j));
			vec2 c = ip + g;
			c.x = mod(c.x, per);
			vec2 r = g + vec2(h(c, sd), h(c, sd + 5.0)) * 0.8 + 0.1 - fp;
			float d = dot(r, r);
			if (d < d1) {
				d2 = d1;
				d1 = d;
				id = h(c, sd + 9.0);
			} else if (d < d2) {
				d2 = d;
			}
		}
	}
	return vec3(sqrt(d1), sqrt(d2) - sqrt(d1), id);
}

void vertex() {
	young_k = 0.0;
	dry_k = 0.0;
	autumn_k = 0.0;
	v_ao = 1.0;
	v_tint = 0.5;
	v_leaf = 0.0;
	if (anim == 1) {
		float shown;
		VERTEX = anim_wood(VERTEX, CUSTOM0, CUSTOM1, CUSTOM2, shown);
		young_k = 1.0 - clamp((anim_time - CUSTOM0.x) / 52.0, 0.0, 1.0);
		dry_k = (CUSTOM0.w >= 0.0 && anim_time >= CUSTOM0.w) ? 1.0 : 0.0;
		v_ao = CUSTOM3.x > 0.0 ? CUSTOM3.x : 1.0;
	} else if (anim == 2) {
		v_ao = CUSTOM1.w > 0.0 ? CUSTOM1.w : 1.0;
		v_tint = h(floor(CUSTOM1.xz * 4000.0) + floor(CUSTOM1.y * 4000.0), 1.0);
		v_leaf = 1.0;
		VERTEX = anim_leaf(VERTEX, CUSTOM0, CUSTOM1, CUSTOM2);
		if (deciduous) {
			autumn_k = clamp((mod(anim_time, 52.0) - 40.0) / 5.0, 0.0, 1.0);  // jaunit en octobre
		}
	}
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 c = albedo.rgb * COLOR.rgb;
	float tex_h = -1.0;    // hauteur lue dans la texture (-1 : pas de texture)
	float tex_r = 0.9;     // rugosité lue dans la texture
	float leaf_h = -1.0;   // détail de feuille lu dans la texture (-1 : pas de texture)
	if (pattern == 1 || pattern == 2 || pattern == 4 || pattern == 6 || pattern == 7) {
		vec3 b = tone1;
		if (pattern == 1) {
			// orme de Chine : plaques grises irrégulières qui s'exfolient en révélant du cannelle, de l'orangé, du crème,
			// plus clair au centre, bord sombre du lambeau qui se décolle (UF/IFAS ST-652, Boone County Arboretum)
			float per = max(floor(UV2.x / 3.0), 1.0);
			vec2 p = vec2(UV.x * per + 0.7 * (vn(vec2(UV.x * per, UV.y / 0.02), per, 7.0) - 0.5),
					UV.y / 0.012 + 0.9 * (vn(vec2(UV.x * per, UV.y / 0.03), per, 8.0) - 0.5));
			vec3 v = voro(p, per, 1.0);
			if (per >= 2.0) {
				if (v.z < 0.66) {
					b = mix(tone1, tone2, h(vec2(v.z, 0.0), 2.0) * 0.5) * (v.y < 0.03 ? 0.8 : 1.0);
				} else {
					b = (v.z < 0.85 ? tone3 : mix(tone3, vec3(0.86, 0.8, 0.66), 0.5)) * (1.1 - 0.35 * v.x);
					if (v.y < 0.05) {
						b = mix(b, fissure, 0.6);
					}
				}
			}
		} else if (pattern == 2) {
			// pin noir : gris sur les jeunes branches ; puis plaques allongées faites de petites écailles, gris foncé
			// à gris-violet, fissures longitudinales brun-rouge qui se creusent avec l'âge (Conifer Society, Wikipédia)
			float per = max(floor(UV2.x / 5.0), 1.0);
			float px = UV.x * per + 0.3 * (vn(vec2(UV.x * per, UV.y / 0.04), per, 3.0) - 0.5);
			vec3 v = voro(vec2(px, UV.y / 0.05), per, 2.0);
			vec3 sc = voro(vec2(px * 3.0, UV.y / 0.012), per * 3.0, 5.0);
			if (UV2.x >= 8.0) {
				float w = 0.03 + 0.12 * clamp((per - 1.0) / 4.0, 0.0, 1.0);
				b = mix(tone1, tone2, v.z) * (0.9 + 0.15 * vn(vec2(UV.x * per * 6.0, UV.y / 0.006), per * 6.0, 9.0));
				if (sc.y < 0.035) {
					b *= 0.8;
				}
				if (v.y < w) {
					b = v.y < w * 0.4 ? fissure * 0.7 : fissure;
				}
			} else {
				b = tone1 * (sc.y < 0.03 ? 0.88 : 1.05);
			}
		} else if (pattern == 4) {
			// érable : lisse, gris clair, marbrures discrètes, fines stries claires interrompues, petites lenticelles
			// (Virginia Tech Dendrology, NC State)
			float n = max(floor(UV2.x * 0.6), 1.0);
			b = mix(tone1, tone3, clamp((vn(vec2(UV.x * n, UV.y / 0.02), n, 3.0) - 0.55) / 0.2, 0.0, 1.0) * 0.6);
			float col = floor(UV.x * UV2.x * 1.5);
			float k = h(vec2(col, 0.0), 3.0);
			if (k > 0.85 && fract(UV.y / 0.03 + k * 7.0) < 0.6) {
				b = tone2;
			}
			if (h(vec2(floor(UV.x * UV2.x * 3.0), floor(UV.y / 0.0025)), 11.0) < 0.012) {
				b *= 0.86;
			}
		} else if (pattern == 7) {
			// genévrier : rameau brun-rouge lisse ; puis fissures en long et fines lanières gris-brun qui se
			// détachent, brun-rouge là où elles sont tombées (Gymnosperm Database, NC State, Virginia Tech)
			float per = max(floor(UV2.x / 1.5), 1.0);
			if (UV2.x >= 6.0) {
				float px = UV.x * per + 0.5 * (vn(vec2(UV.x * per, UV.y / 0.04), per, 4.0) - 0.5);
				float col = mod(floor(px), per);
				float f = fract(px);
				float id = h(vec2(col, 0.0), 7.0);
				float k = h(vec2(col, floor(UV.y / (0.015 + 0.03 * id) + id * 5.0)), 3.0);
				b = mix(tone1, tone2, k) * (0.92 + 0.12 * vn(vec2(UV.x * per * 4.0, UV.y / 0.004), per * 4.0, 2.0));
				if (k > 0.78) {
					b = tone3;  // lanière tombée : dessous brun-rouge
				}
				if (f < 0.1 || f > 0.93) {
					b = fissure;
				}
			} else {
				b = tone3 * (h(vec2(floor(UV.x * UV2.x * 3.0), floor(UV.y / 0.01)), 5.0) > 0.85 ? 0.85 : 1.0);
			}
		} else {
			// ginkgo : rameau gris-brun clair, lisse et finement strié ; tronc à crêtes verticales entrecroisées,
			// sillons qui se creusent avec l'âge (Virginia Tech Dendrology, College of DuPage)
			float per = max(floor(UV2.x / 2.5), 1.0);
			if (UV2.x >= 20.0) {
				float px = UV.x * per + 0.45 * (vn(vec2(UV.x * per, UV.y / 0.05), per, 6.0) - 0.5);
				vec3 v = voro(vec2(px, UV.y / 0.03), per, 6.0);
				float w = 0.02 + 0.08 * clamp((per - 8.0) / 8.0, 0.0, 1.0);
				b = mix(tone2, tone1, clamp(v.y * 4.0, 0.0, 1.0));
				if (v.y < w) {
					b = v.y < w * 0.5 ? fissure * 0.75 : fissure;
				}
			} else if (h(vec2(floor(UV.x * UV2.x * 3.0), 0.0), 4.0) > 0.8) {
				b = tone2;
			}
		}
		if (realistic && use_tex) {
			// nombre entier de répétitions autour du bois (pas de couture), à l'échelle réelle le long du bois ;
			// les rameaux fins gardent le bois lisse calculé
			float circ = UV2.x * 0.0025;
			float reps = max(round(circ / TEX_SIZE), 1.0);
			vec2 tuv = vec2(UV.x * reps, UV.y / (circ / reps));
			vec4 tc = texture(bark_tex, tuv);
			float k = smoothstep(4.0, 12.0, UV2.x);
			b = mix(b, tc.rgb, k);
			tex_h = mix(0.5, texture(bark_height, tuv).r, k);
			tex_r = tc.a;
		}
		b = mix(b, young_color, young_k * 0.35);
		b = mix(b, dry_color, dry_k * 0.7);
		c = mix(b, COLOR.rgb, COLOR.a);
	} else if (pattern == 3) {
		float k = h(floor(wpos.xz / 0.004), 4.0);
		c = albedo.rgb * (k < 0.3 ? 1.25 : (k < 0.6 ? 1.0 : 0.8));
	} else if (pattern == 5) {
		float d = 9.0;
		for (int i = 0; i < 3; i++) {
			d = min(d, length(wpos.xz - stones[i].xy) - stones[i].z);
		}
		float l = d < 0.36 ? d / 0.08 : wpos.z / 0.08;  // ondes concentriques près des pierres, sinon lignes droites
		c = albedo.rgb * (fract(l) < 0.22 ? 0.86 : 1.0) * (h(floor(wpos.xz / 0.02), 2.0) < 0.2 ? 0.95 : 1.0);
	}
	c = mix(c, autumn_color, autumn_k * 0.85);
	if (leaf_shape >= 0 && UV.x > 0.0) {
		// UV.x : 0 au centre du limbe, 1 au bord ; UV2 : position dans le plan de la feuille, base du limbe en 0,
		// unité = longueur de la feuille, x le long de la nervure centrale, y sur le côté.
		vec2 q = UV2;
		bool vein = false;
		if (leaf_shape == 0) {
			// orme : nervure centrale, 5 paires de nervures secondaires obliques vers le bord
			float k = (q.x - abs(q.y) * 0.6) / (0.85 / 6.0);
			vein = (abs(q.y) < 0.012 && q.x < 0.95) || (abs(q.y) > 0.01 && abs(k - round(k)) < 0.06 && round(k) >= 1.0 && round(k) <= 5.0);
		} else {
			float a = atan(q.y, q.x);
			float r = length(q);
			if (leaf_shape == 1) {
				// érable : une nervure par lobe (5 ou 7, dans l'alpha de la couleur), depuis la base du limbe
				float lobes = round(COLOR.a * 10.0);
				float spread = radians(lobes > 6.0 ? 105.0 : 95.0);
				float gap = spread * 2.0 / (lobes - 1.0);
				float i = clamp(round((a + spread) / gap), 0.0, lobes - 1.0);
				vein = abs(a - (-spread + gap * i)) * r < 0.006 && r < 0.27;
			} else {
				// ginkgo : fines nervures en éventail, à peine plus sombres
				vein = abs(fract(a / 0.14 + 0.5) - 0.5) * 0.14 * r < 0.0035 && r > 0.04;
			}
		}
		if (realistic) {
			if (use_leaf_tex) {
				vec2 tuv = vec2(q.y / LEAF_TEX + 0.5, q.x / LEAF_TEX);
				float avg = dot(textureLod(leaf_tex, vec2(0.5), 10.0).rgb, vec3(0.333));  // moyenne (dernier mipmap)
				leaf_h = clamp(dot(texture(leaf_tex, tuv).rgb, vec3(0.333)) / max(avg, 0.01), 0.55, 1.45);
				c *= leaf_h;
			}
			if (vein) {
				c = mix(c, c * 1.15 + vec3(0.03, 0.03, 0.0), 0.6);  // nervures fines, plus claires
			}
		} else {
			if (vein) {
				c *= leaf_shape == 2 ? 0.88 : 0.75;
			}
			if (UV.x > 0.95) {
				c = vec3(0.08, 0.14, 0.06);  // contour fin à l'encre
			}
		}
	}
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	v_spec = 0.0;
	if (realistic) {
		bool bark = pattern == 1 || pattern == 2 || pattern == 4 || pattern == 6 || pattern == 7;
		if (v_leaf > 0.5) {
			c *= 0.9 + 0.2 * v_tint;  // chaque feuille un peu différente
			c = mix(c, c * vec3(1.08, 1.04, 0.85), v_tint * 0.4);
			v_spec = leaf_shape == 1 ? 0.15 : (leaf_shape == 2 ? 0.5 : 0.35);
			ROUGHNESS = leaf_shape == 1 ? 0.8 : 0.5;
			if (leaf_h >= 0.0) {
				// relief léger du limbe : nervures en creux (même calcul que l'écorce)
				float hh = leaf_h * 0.00015;
				vec3 dpdx = dFdx(VERTEX);
				vec3 dpdy = dFdy(VERTEX);
				vec3 r1 = cross(dpdy, NORMAL);
				vec3 r2 = cross(NORMAL, dpdx);
				float det = dot(dpdx, r1);
				NORMAL = normalize(abs(det) * NORMAL - sign(det) * (dFdx(hh) * r1 + dFdy(hh) * r2));
			}
		} else if (bark || pattern == 3 || pattern == 5) {
			// relief tiré du motif : les parties sombres (fissures, sillons) sont en creux (Mikkelsen 2010)
			float depth = bark ? 0.0006 * (1.0 - young_k) : 0.0015;
			float hh = (tex_h >= 0.0 ? tex_h : dot(c, vec3(0.333))) * depth;
			vec3 dpdx = dFdx(VERTEX);
			vec3 dpdy = dFdy(VERTEX);
			vec3 r1 = cross(dpdy, NORMAL);
			vec3 r2 = cross(NORMAL, dpdx);
			float det = dot(dpdx, r1);
			vec3 grad = sign(det) * (dFdx(hh) * r1 + dFdy(hh) * r2);
			NORMAL = normalize(abs(det) * NORMAL - grad);
			v_spec = bark ? 0.25 * young_k : 0.0;  // le bois jeune brille un peu, la vieille écorce est mate
			ROUGHNESS = bark ? mix(tex_h >= 0.0 ? tex_r : 0.9, 0.6, young_k) : 1.0;
		} else {
			v_spec = 0.2;  // pot, pierre
			ROUGHNESS = 0.7;
		}
		AO = v_ao;
	} else {
		SPECULAR = 0.0;  // pas de reflet du ciel en cel shading
	}
	ALBEDO = c;
}

void light() {
	float ndl = dot(NORMAL, LIGHT);
	if (realistic) {
		float occ = mix(1.0, v_ao, 0.6);  // l'intérieur du houppier reçoit moins de soleil
		float wrap = v_leaf > 0.5 ? 0.25 : 0.0;
		DIFFUSE_LIGHT += clamp((ndl + wrap) / (1.0 + wrap), 0.0, 1.0) * ATTENUATION * occ * LIGHT_COLOR / PI;
		if (v_leaf > 0.5) {
			// lumière qui traverse la feuille vue à contre-jour, teintée jaune-vert
			DIFFUSE_LIGHT += clamp(-ndl, 0.0, 1.0) * 0.35 * ATTENUATION * occ * LIGHT_COLOR * vec3(1.0, 1.05, 0.7) / PI;
		}
		vec3 hv = normalize(LIGHT + VIEW);
		SPECULAR_LIGHT += pow(max(dot(NORMAL, hv), 0.0), 40.0) * v_spec * ATTENUATION * occ * LIGHT_COLOR * 0.5;
	} else {
		float lit = ndl > 0.3 ? 1.0 : (ndl > 0.0 ? 0.55 : 0.0);
		lit *= ATTENUATION > 0.5 ? 1.0 : 0.0;  // ombre portée : tout ou rien
		DIFFUSE_LIGHT += lit * LIGHT_COLOR / PI;
	}
}
