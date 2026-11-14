#!/usr/bin/env python3
"""Arte original reproducible para Omi-4 y dron: Pillow; celdas 32x48."""
from pathlib import Path
from PIL import Image, ImageDraw

out = Path(__file__).resolve().parents[1] / 'assets' / 'cineria_neotera'
for name in ('omi_4', 'dron_neotera'):
    sheet = Image.new('RGBA', (128, 48))
    for frame in range(4):
        im = Image.new('RGBA', (32, 48)); d = ImageDraw.Draw(im)
        ink = '#20313b'
        if name == 'omi_4':
            # Silueta fija y pies a y47; brillo de visor y luz de estado animados.
            d.polygon([(10,4),(21,4),(25,7),(25,17),(23,20),(26,22),(28,28),(28,37),(25,39),(24,44),(26,46),(25,47),(18,47),(17,39),(15,39),(14,47),(7,47),(6,46),(8,43),(7,39),(4,37),(4,28),(6,22),(9,20),(7,17),(7,8)],fill=ink)
            d.polygon([(10,6),(21,6),(23,8),(23,17),(21,19),(11,19),(9,17),(9,8)],fill='#789d9d')
            d.line((10,8,21,8),fill='#d5e3c6')
            d.rectangle((10,11,22,16),fill='#284957')
            d.rectangle((12,12,15,13),fill='#b3f2da' if frame in (0,3) else '#75d9d2')
            d.rectangle((18,12,21,13),fill='#b3f2da' if frame in (0,3) else '#75d9d2')
            d.line((12,18,20,18),fill='#d0c391')
            d.polygon([(10,21),(21,21),(24,24),(23,36),(9,36),(8,24)],fill='#83aeb0')
            d.line((10,23,20,23),fill='#d8e2ca')
            d.rectangle((12,26,20,32),fill='#416e78')
            d.rectangle((14,28,18,30),fill='#e7c878' if frame in (1,2) else '#a4d5bd')
            d.rectangle((10,34,22,35),fill='#d8bc80')
            d.polygon([(7,23),(5,26),(5,34),(7,36),(9,34),(9,26)],fill='#668c91')
            d.polygon([(24,23),(26,26),(27,34),(25,36),(23,34),(23,26)],fill='#557b84')
            d.line((6,26,6,32),fill='#c8d8be')
            d.rectangle((9,38,14,44),fill='#54757a');d.rectangle((18,38,23,44),fill='#45666e')
            d.rectangle((8,45,14,46),fill='#b4c7b4');d.rectangle((18,45,24,46),fill='#94b2ab')
            d.line((16,4,16,1),fill=ink);d.point((16,1),fill='#f0cc78')
        else:
            # Carcasa flotante compacta: ancla y lienzo estables; rotor/óptica animados.
            d.polygon([(4,13),(7,9),(12,7),(20,7),(25,9),(28,13),(29,20),(26,25),(22,28),(10,28),(6,25),(3,20)],fill=ink)
            d.polygon([(6,14),(9,10),(13,9),(20,9),(24,11),(26,14),(27,20),(24,24),(21,26),(11,26),(8,24),(5,20)],fill='#617e8e')
            d.line((8,13,12,10,20,10,24,12),fill='#c4d3c1')
            d.polygon([(8,16),(12,14),(21,14),(24,16),(24,21),(21,23),(12,23),(8,21)],fill='#263e4c')
            d.rectangle((11,17,21,19),fill='#e79564' if frame in (1,2) else '#83d1ca')
            d.line((12,17,19,17),fill='#ffe2a7' if frame in (1,2) else '#c6eee0')
            d.rectangle((9,25,13,28),fill='#405e6c');d.rectangle((19,25,23,28),fill='#405e6c')
            d.line((4,21,1,24,3,26,8,24),fill='#b49b79',width=2)
            d.line((27,21,30,24,28,26,24,24),fill='#87a5a6',width=2)
            # Rotor alterna destellos en las hélices, sin cambiar la silueta exterior.
            d.line((8,6,24,6),fill=ink); d.line((11 if frame % 2 else 8,5,21 if frame % 2 else 24,5),fill='#b8d2c7')
            d.line((16,6,16,8),fill='#b3c8b9')
            d.rectangle((13,30,19,31),fill='#78c6c2' if frame in (0,3) else '#cce5ca')
        sheet.alpha_composite(im, (frame * 32, 0))
    sheet.save(out / (name + '_idle_v1.png'))
