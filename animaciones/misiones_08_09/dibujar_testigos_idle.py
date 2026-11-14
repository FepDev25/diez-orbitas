#!/usr/bin/env python3
"""Ciclo de respiración discreto de Ada/Tera; Pillow, sin desplazar pies."""
from pathlib import Path
from PIL import Image

path = Path(__file__).resolve().parent
source = Image.open(path / 'testigos_v2.png').convert('RGBA')
assert source.size == (48, 40)
sheet = Image.new('RGBA', (96, 80))
for world in range(2):
    pose = source.crop((world * 24, 0, world * 24 + 24, 40))
    # El bordado de luz se desplaza un píxel al inspirar. El perímetro,
    # cabeza, brazos y pies no cambian; cada frame sigue siendo editable.
    for frame in range(4):
        image = pose.copy()
        if frame in (1, 2):
            base = image.getpixel((12, 22))
            bright = image.getpixel((12, 21))
            image.putpixel((12, 21), base)
            image.putpixel((12, 20), bright)
            if frame == 2:
                image.putpixel((13, 21), base)
                image.putpixel((13, 20), bright)
        sheet.alpha_composite(image, (frame * 24, world * 40))
sheet.save(path / 'testigos_idle.png')
