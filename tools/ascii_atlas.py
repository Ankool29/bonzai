# Planche de caractères du style ASCII (étape 41) : 16 cases de 32 px en ligne, blanc sur transparent.
# Ordre lu par shaders/ascii.gdshader : 0-9 densité (du vide au plein), 10-13 traits - | / \.
# Usage : python3 tools/ascii_atlas.py  (police DejaVu Sans Mono, licence libre)
from PIL import Image, ImageDraw, ImageFont

GLYPHS = " .:+=o08B@" + "-|/\\"
S = 32
font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf", 30)
img = Image.new("RGBA", (S * 16, S), (255, 255, 255, 0))
d = ImageDraw.Draw(img)
for i, g in enumerate(GLYPHS):
    d.text((i * S + S / 2, S / 2), g, font=font, fill=(255, 255, 255, 255), anchor="mm")
img.save("ui/ascii_glyphs.png")
