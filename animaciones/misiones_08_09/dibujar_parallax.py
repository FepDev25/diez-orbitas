#!/usr/bin/env python3
"""Dos planos atmosféricos originales, 640×110 por mundo. Requiere Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw
from random import Random

p = Path(__file__).resolve().parent
for name in ('lejos', 'medio'):
    im = Image.new('RGBA', (640, 220))
    d = ImageDraw.Draw(im)
    for world in range(2):
        y0 = world * 110
        rng = Random(812 + world * 17 + (3 if name == 'medio' else 0))
        if name == 'lejos':
            # Bandas atmosféricas discretas, fuera de la zona de colisiones.
            color = (174, 201, 194, 43) if world == 0 else (250, 205, 159, 42)
            for x, y, w in [(18,18,62),(160,31,89),(310,15,75),(470,30,96),(575,14,38)]:
                d.rectangle((x,y0+y,x+w,y0+y+2),fill=color)
                d.rectangle((x+8,y0+y-2,x+w-9,y0+y-1),fill=color)
            for x in range(35, 640, 85):
                yy = y0 + rng.randrange(36, 55)
                d.line((x,yy,x+18,yy), fill=color)
        else:
            # Siluetas lejanas: antenas de ocupación o pilares erosionados.
            color = (26, 46, 54, 65) if world == 0 else (80, 54, 53, 65)
            edge = (172, 202, 191, 65) if world == 0 else (246, 202, 158, 65)
            for x in (38, 155, 285, 420, 555):
                x += rng.randrange(-8, 9)
                if world == 0:
                    height = rng.randrange(20, 39)
                    d.rectangle((x,y0+91-height,x+11,y0+93),fill=color)
                    d.line((x+5,y0+91-height,x+5,y0+83-height),fill=edge)
                    d.line((x+2,y0+92-height,x+9,y0+92-height),fill=edge)
                else:
                    height = rng.randrange(15, 33)
                    d.polygon([(x,y0+95),(x+4,y0+95-height),(x+9,y0+91-height),(x+15,y0+95)],fill=color)
                    d.line((x+4,y0+95-height,x+9,y0+91-height),fill=edge)
    im.save(p / ('parallax_' + name + '_v1.png'))
