#!/usr/bin/env python3
"""Ciclos originales derivados de PNG existentes: Python 3 + Pillow."""
from pathlib import Path
from PIL import Image

P = Path(__file__).resolve().parent
for name in ('nerea', 'rhel', 'automata', 'esbirro'):
    base = Image.open(P / (name + '.png')).convert('RGBA')
    assert base.size == (48, 56)
    sheet = Image.new('RGBA', (48 * 4, 56))
    for frame, rise in enumerate((0, 1, 1, 0)):
        image = Image.new('RGBA', base.size)
        # El torso asciende 1 px; los pies y la parte baja no se desplazan.
        image.alpha_composite(base.crop((0, 0, 48, 43)), (0, -rise))
        image.alpha_composite(base.crop((0, 42, 48, 56)), (0, 42))
        sheet.alpha_composite(image, (frame * 48, 0))
    sheet.save(P / (name + '_idle_v1.png'))
