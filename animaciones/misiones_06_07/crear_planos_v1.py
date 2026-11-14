"""Planos atmosféricos originales para Brevía y Dominio, PNG RGBA reproducibles."""
from pathlib import Path
from PIL import Image, ImageDraw
p = Path(__file__).resolve().parent
far = Image.new('RGBA', (640, 200))
mid = Image.new('RGBA', (640, 200))
for world in range(2):
    y = world * 100
    d = ImageDraw.Draw(far)
    color = (226, 204, 185, 32) if world == 0 else (179, 176, 151, 28)
    for x, w, h in [(18, 64, 7), (133, 92, 5), (272, 76, 6), (420, 100, 5), (565, 56, 6)]:
        d.rectangle((x, y + 28 + (x % 17), x + w, y + 28 + (x % 17) + h), fill=color)
        d.rectangle((x + 10, y + 25 + (x % 17), x + w - 14, y + 28 + (x % 17)), fill=color)
    d = ImageDraw.Draw(mid)
    color = (177, 164, 160, 38) if world == 0 else (171, 158, 120, 32)
    for x, w, h in [(12, 52, 20), (112, 42, 26), (224, 58, 18), (330, 48, 27), (450, 55, 21), (560, 47, 24)]:
        d.polygon([(x, y + 94), (x, y + 94 - h), (x + w//2, y + 88 - h), (x + w, y + 94 - h), (x + w, y + 94)], fill=color)
far.save(p / 'plano_lejano_v1.png')
mid.save(p / 'plano_medio_v1.png')
