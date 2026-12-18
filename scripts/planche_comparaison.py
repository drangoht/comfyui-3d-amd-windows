"""Assemble une planche de comparaison : image source + une rangée de 4 vues par moteur.

python planche_comparaison.py source.png sortie.png "Titre1=apercu1.png" "Titre2=apercu2.png" ...
(les aperçus sont les planches 2x2 de apercu_glb.py ; on reprend les 4 vues _0.._3 à côté)
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

source, sortie, *lignes = sys.argv[1:]
T = 320
try:
    police = ImageFont.truetype("arial.ttf", 26)
except OSError:
    police = ImageFont.load_default()
H = T * len(lignes)
W = T * 5 + 200
planche = Image.new("RGB", (W, H), (40, 40, 44))
d = ImageDraw.Draw(planche)
src = Image.open(source).convert("RGB"); src.thumbnail((T, T))
for i, l in enumerate(lignes):
    titre, apercu = l.split("=", 1)
    y = i * T
    d.text((12, y + T // 2 - 14), titre, fill=(235, 235, 235), font=police)
    planche.paste(src, (200 + (T - src.width) // 2, y + (T - src.height) // 2))
    for k in range(4):
        v = Path(apercu.replace(".png", f"_{k}.png"))
        im = Image.open(v).convert("RGB")
        # recadrer sur l'objet (fond uni) pour qu'il remplisse la case
        fond = im.getpixel((2, 2))
        masque = Image.eval(im.convert("L"), lambda p, f=sum(fond) // 3: 255 if abs(p - f) > 6 else 0)
        bb = masque.getbbox()
        if bb:
            cx, cy = (bb[0] + bb[2]) / 2, (bb[1] + bb[3]) / 2
            c = max(bb[2] - bb[0], bb[3] - bb[1]) * 0.58
            im = im.crop((int(cx - c), int(cy - c), int(cx + c), int(cy + c)))
        planche.paste(im.resize((T, T)), (200 + T * (k + 1), y))
planche.save(sortie)
print(sortie)
