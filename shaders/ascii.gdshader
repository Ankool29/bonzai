// Style ASCII (étape 41) : filtre plein écran posé sur la scène. Chaque cellule devient un caractère
// de la couleur de la scène : un trait - | / \ s'il y a une ligne ou un bord, sinon un caractère de densité.
// Planche : ui/ascii_glyphs.png (tools/ascii_atlas.py), 16 cases : 0-9 densité, 10-13 traits - | / \.
shader_type canvas_item;

uniform sampler2D screen : hint_screen_texture, filter_nearest;
uniform sampler2D glyphs : filter_linear_mipmap;
uniform float cell = 16.0;   // taille d'une cellule en pixels d'écran
uniform float edge = 0.18;   // écart de luminosité à partir duquel on dessine un trait

float lum(vec3 c) { return dot(c, vec3(0.3, 0.59, 0.11)); }

void fragment() {
	vec2 px = SCREEN_UV / SCREEN_PIXEL_SIZE;
	vec2 c0 = (floor(px / cell) + 0.5) * cell;  // centre de la cellule
	// 3 × 3 échantillons dans la cellule : s[0] en haut à gauche … s[8] en bas à droite
	float s[9];
	vec3 col = vec3(0.0);
	for (int i = 0; i < 9; i++) {
		vec2 o = vec2(float(i % 3 - 1), float(i / 3 - 1)) * cell / 3.0;
		vec3 t = texture(screen, (c0 + o) * SCREEN_PIXEL_SIZE).rgb;
		col += t;
		s[i] = lum(t);
	}
	col /= 9.0;
	// Le long d'une ligne ou d'un bord, la luminosité change peu : la paire la plus calme donne le trait.
	vec4 d = vec4(
		abs(s[3] - s[4]) + abs(s[5] - s[4]),   // -
		abs(s[1] - s[4]) + abs(s[7] - s[4]),   // |
		abs(s[2] - s[4]) + abs(s[6] - s[4]),   // /
		abs(s[0] - s[4]) + abs(s[8] - s[4]));  // \ (anti-slash)
	float lo = min(min(d.x, d.y), min(d.z, d.w));
	float hi = max(max(d.x, d.y), max(d.z, d.w));
	int g = int(sqrt(clamp(lum(col), 0.0, 0.999)) * 10.0);  // racine : les tons moyens restent denses sur fond noir
	if (hi - lo > edge && lum(col) > 0.03) {
		g = lo == d.x ? 10 : lo == d.y ? 11 : lo == d.z ? 12 : 13;
	}
	vec2 f = fract(px / cell);
	float a = texture(glyphs, vec2((float(g) + f.x) / 16.0, f.y)).a;
	float m = max(max(col.r, col.g), max(col.b, 0.001));
	vec3 fg = col / m * 0.9;  // teinte pleine : c'est le caractère qui porte la luminosité
	COLOR = vec4(fg * a + col * 0.15, 1.0);  // fond : légère lueur de la couleur de la cellule
}
