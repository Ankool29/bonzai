#!/usr/bin/env python3
"""Textures du style réaliste (étape 35) : PixelLab -> texture raccordable, sans éclairage, avec relief.

Lancé par Claude, jamais par le jeu. La clé PixelLab est lue dans la variable d'environnement PIXELLAB_KEY :
elle ne doit jamais être écrite dans le dépôt.

    PIXELLAB_KEY=... python3 tools/textures.py                 # toutes les textures
    PIXELLAB_KEY=... python3 tools/textures.py orme pin         # quelques-unes
    python3 tools/textures.py --brut /tmp/brut orme             # retraite une image déjà générée

Sorties dans textures/ : <nom>_couleur.png (RGB = couleur sans éclairage, A = rugosité) et <nom>_relief.png
(hauteur, gris), plus textures_controle.png (planche de contrôle, hors du dépôt).
"""
import argparse, base64, json, os, subprocess, sys
import numpy as np
from PIL import Image
from scipy import ndimage

STYLE = (", seamless tileable texture, flat top-down view, even diffuse lighting, no cast shadows, "
         "realistic fine detail")
# Descriptions tirées des fiches espèces (sources dans species.gd et les cahiers d'étape).
TEXTURES = {
    "orme": "close-up of Chinese elm bark, grey-brown plates flaking off to reveal orange, cinnamon and cream patches",
    "pin": "close-up of Japanese black pine bark, thick dark grey scaly plates separated by deep dark fissures",
    "erable": "close-up of Japanese maple bark, smooth grey-brown with faint green-grey marbling, small pale lenticels",
    "ginkgo": "close-up of ginkgo bark, grey-brown corky interlacing vertical ridges with deep dark furrows",
    "genevrier": "close-up of juniper bark, reddish-brown, peeling in long thin vertical fibrous strips",
    "cedre": "close-up of Atlas cedar bark, dark grey broken into small scaly plates, reddish-brown underneath",
    # Étape 37 : surfaces de feuilles (le shader n'en garde que le détail, pas la couleur). Pas de ginkgo :
    # PixelLab y dessine toujours une nervure centrale, que le ginkgo n'a pas.
    "feuille_orme": "close-up of a Chinese elm leaf surface filling the frame, green blade with dense pinnate veins and slightly puckered texture",
    "feuille_erable": "extreme macro of the blade of a Japanese maple leaf between its veins, no leaf outline, smooth thin green tissue with a fine net of tiny veins and a few thin straight veins",
    "terre": "bonsai soil seen from above, dark brown granular akadama and pumice particles",
    "gravier": "light grey raked gravel of a Japanese garden seen from above, small rounded pebbles",
}
SIZE = 256


def generate(name: str, key: str) -> Image.Image:
    body = json.dumps({"description": TEXTURES[name] + STYLE, "image_size": {"width": SIZE, "height": SIZE},
                       "no_background": False})
    out = subprocess.run(["curl", "-s", "-m", "300", "-X", "POST", "https://api.pixellab.ai/v2/create-image-pixflux",
                          "-H", "Authorization: Bearer " + key, "-H", "Content-Type: application/json", "-d", body],
                         capture_output=True, text=True).stdout
    try:
        data = json.loads(out)["image"]["base64"]
    except (ValueError, KeyError):
        sys.exit(f"{name} : réponse PixelLab inattendue : {out[:300]}")
    path = f"/tmp/{name}_brut.png"
    open(path, "wb").write(base64.b64decode(data))
    return Image.open(path)


def seamless(a: np.ndarray) -> np.ndarray:
    """Fond l'image avec elle-même décalée d'une demi-largeur, d'abord en largeur puis en hauteur : les bords
    deviennent raccordables, et la couture de l'image décalée tombe au milieu, là où l'originale est seule.
    (Un seul poids en croix laissait la couture visible au milieu, près des bords haut et bas.)"""
    n = a.shape[0]
    w = (1.0 - np.abs(np.linspace(-1.0, 1.0, n))) ** 0.5  # 1 au centre, 0 sur les bords
    wx = w[None, :, None] if a.ndim == 3 else w[None, :]
    wy = w[:, None, None] if a.ndim == 3 else w[:, None]
    a = a * wx + np.roll(a, n // 2, axis=1) * (1.0 - wx)
    return a * wy + np.roll(a, n // 2, axis=0) * (1.0 - wy)


def process(img: Image.Image):
    rgb = np.asarray(img.convert("RGB"), dtype=np.float64) / 255.0
    rgb = seamless(rgb)
    lum = rgb.mean(axis=2)
    n = lum.shape[0]
    # éclairage dessiné = grandes variations de luminosité : on les retire
    low = ndimage.gaussian_filter(lum, n / 6.0, mode="wrap")
    alb = rgb / (low / low.mean())[..., None]
    # ombres dessinées : on éclaircit les zones très sombres sans écraser les fissures
    m = alb.mean()
    alb = m + (alb - m) * 0.85
    alb = np.clip(alb + 0.12 * np.clip(0.25 - alb.mean(axis=2, keepdims=True), 0.0, None), 0.0, 1.0)
    # relief : les creux sont sombres ; sans les grandes variations (déjà retirées de la couleur)
    hgt = lum - ndimage.gaussian_filter(lum, n / 8.0, mode="wrap")
    hgt = ndimage.gaussian_filter(hgt, 0.7, mode="wrap")
    hgt = (hgt - hgt.min()) / max(hgt.max() - hgt.min(), 1e-6)
    rough = np.clip(0.92 - 0.15 * (1.0 - hgt), 0.0, 1.0)  # creux un peu moins mats
    return alb, hgt, rough


def shade(alb, hgt, light):
    """Rendu de contrôle : la texture éclairée par une lumière rasante (relief en Sobel)."""
    gx = ndimage.sobel(hgt, axis=1, mode="wrap")
    gy = ndimage.sobel(hgt, axis=0, mode="wrap")
    nrm = np.dstack([-gx * 2.0, gy * 2.0, np.ones_like(hgt)])
    nrm /= np.linalg.norm(nrm, axis=2, keepdims=True)
    l = np.array(light, dtype=np.float64)
    l /= np.linalg.norm(l)
    d = np.clip((nrm * l).sum(axis=2), 0.0, 1.0)
    return np.clip(alb * (0.3 + 0.8 * d)[..., None], 0.0, 1.0)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("noms", nargs="*", default=list(TEXTURES))
    ap.add_argument("--brut", help="dossier d'images déjà générées (<nom>.png) : pas d'appel à PixelLab")
    ap.add_argument("--sortie", default=os.path.join(os.path.dirname(__file__), "..", "textures"))
    a = ap.parse_args()
    key = os.environ.get("PIXELLAB_KEY", "")
    if not a.brut and not key:
        sys.exit("PIXELLAB_KEY manque (variable d'environnement, jamais dans le dépôt).")
    os.makedirs(a.sortie, exist_ok=True)
    rows = []
    for name in a.noms:
        img = Image.open(os.path.join(a.brut, name + ".png")) if a.brut else generate(name, key)
        alb, hgt, rough = process(img)
        rgba = np.dstack([alb, rough])
        Image.fromarray((rgba * 255).astype(np.uint8), "RGBA").save(os.path.join(a.sortie, name + "_couleur.png"))
        Image.fromarray((hgt * 255).astype(np.uint8), "L").save(os.path.join(a.sortie, name + "_relief.png"))
        raw = np.asarray(img.convert("RGB").resize((SIZE, SIZE)), dtype=np.float64) / 255.0
        tiled = np.tile(alb, (1, 2, 1))  # deux répétitions côte à côte : les coutures se verraient
        rows.append(np.hstack([raw, tiled, np.dstack([hgt] * 3), shade(alb, hgt, (-1, 1, 0.6)), shade(alb, hgt, (1, -1, 0.6))]))
        print(name, "ok")
    sheet = np.vstack(rows)
    Image.fromarray((sheet * 255).astype(np.uint8)).save("/tmp/textures_controle.png")
    print("planche : /tmp/textures_controle.png")


if __name__ == "__main__":
    main()
