"""Cuatro poses de reposo para el atlas V2; los pies permanecen fijos."""
from pathlib import Path
from PIL import Image
p = Path(__file__).resolve().parent
source = Image.open(p / 'personajes_v2.png').convert('RGBA')
out = Image.new('RGBA', (32 * 7 * 4, 48))
for character in range(7):
    original = source.crop((character * 32, 0, (character + 1) * 32, 48))
    for frame, rise in enumerate((0, 1, 1, 0)):
        cell = Image.new('RGBA', (32, 48))
        cell.paste(original.crop((0, 39, 32, 48)), (0, 39))
        upper = original.crop((0, 0, 32, 40))
        cell.paste(upper, (0, -rise), upper)
        out.paste(cell, ((character * 4 + frame) * 32, 0))
out.save(p / 'personajes_idle_v1.png')
