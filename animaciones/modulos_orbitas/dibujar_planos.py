#!/usr/bin/env python3
"""Capas atmosféricas originales 640x100 por mundo; requiere Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw
from random import Random

P = Path(__file__).resolve().parent
for layer in ('lejos', 'medio'):
    atlas = Image.new('RGBA', (640, 200))
    d = ImageDraw.Draw(atlas)
    for world in range(2):
        y0 = world * 100
        rng = Random(2031 + world * 10 + (1 if layer == 'medio' else 0))
        if layer == 'lejos':
            color = (255, 231, 197, 55) if world == 0 else (153, 175, 204, 48)
            for x, y, width in [(25, 18, 60), (150, 34, 90), (300, 15, 76), (455, 31, 84), (572, 19, 48)]:
                d.rectangle((x, y0+y, x+width, y0+y+2), fill=color)
                d.rectangle((x+9, y0+y-2, x+width-9, y0+y-1), fill=color)
        elif world == 0:
            # Fragmentos de islas flotantes con arquitectura distante.
            shadow = (145, 105, 99, 75); light = (255, 224, 179, 80)
            for x, y, width in [(45, 76, 43), (220, 69, 55), (395, 78, 38), (535, 67, 50)]:
                d.polygon([(x,y0+y),(x+width,y0+y),(x+width-8,y0+y+5),(x+width//2,y0+y+9),(x+6,y0+y+5)], fill=shadow)
                d.line((x+2,y0+y,x+width-2,y0+y), fill=light)
                d.rectangle((x+width//2-8,y0+y-10,x+width//2+8,y0+y-2), fill=shadow)
                d.polygon([(x+width//2-10,y0+y-10),(x+width//2,y0+y-14),(x+width//2+10,y0+y-10)],fill=light)
                for dx in (-5, 0, 5): d.line((x+width//2+dx,y0+y-8,x+width//2+dx,y0+y-3),fill=light)
        else:
            # Torres y puentes góticos del horizonte nocturno.
            shadow = (30, 35, 58, 85); edge = (162, 166, 181, 55)
            for x, width, height in [(30,35,24),(165,42,32),(320,38,27),(470,44,35),(580,34,23)]:
                d.polygon([(x,y0+96),(x,y0+96-height),(x+width//2,y0+87-height),(x+width,y0+96-height),(x+width,y0+96)],fill=shadow)
                d.line((x,y0+96-height,x+width//2,y0+87-height,x+width,y0+96-height),fill=edge)
                d.line((x+width//2,y0+88-height,x+width//2,y0+81-height),fill=edge)
                for xx in range(x+8, x+width-3, 11):
                    if rng.random() < 0.65: d.rectangle((xx,y0+103-height,xx+2,y0+107-height),fill=(218, 184, 145, 70))
    atlas.save(P / ('plano_' + layer + '_v1.png'))
