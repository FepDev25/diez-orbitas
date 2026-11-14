"""Arte pixel original de Mímesis, reproducible y editable; requiere Pillow.

Las capas se conservan como instrucciones de dibujo, no como proyecto Pixelorama.
"""
from pathlib import Path
from PIL import Image, ImageDraw
import random

HERE = Path(__file__).resolve().parent
W, H = 320, 180

def escenas(nombre):
    rng = random.Random({'sendero': 8, 'ruinas': 16, 'santuario': 31}[nombre])
    im = Image.new('RGBA', (W, H), '#18283a')
    d = ImageDraw.Draw(im)
    # Cielo estratificado y bruma: sin degradados ni antialias.
    for y, color in [(0, '#18283a'), (36, '#20374b'), (74, '#29465a'), (108, '#38596a')]:
        d.rectangle((0, y, W, 143), fill=color)
    for _ in range(65):
        x, y = rng.randrange(W), rng.randrange(14, 116)
        d.point((x, y), fill=rng.choice(['#729c9e', '#496d79', '#a0bab1']))
    # Silueta lejana irregular de la selva mineral.
    puntos = [(0, 144)]
    for x in range(0, 345, 16):
        puntos.append((x, rng.randrange(74, 110)))
    puntos += [(320, 144)]
    d.polygon(puntos, fill='#263c4b')
    for x in range(-10, 340, 34):
        top = rng.randrange(55, 98)
        d.polygon([(x, 143), (x+7, top), (x+14, 143)], fill='#304f59')
        d.line([(x+7, top+3), (x+9, 126)], fill='#527983')
    if nombre == 'sendero':
        for x, top in [(-11, 44), (58, 67), (196, 54), (284, 38)]:
            d.polygon([(x, 144), (x+9, top+14), (x+17, top), (x+22, 144)], fill='#263948', outline='#10222f')
            for j in range(3):
                yy = top + 17 + j*18
                d.polygon([(x+14, yy+12), (x-6+j*4, yy-5), (x+13, yy+2)], fill='#416a70', outline='#172d39')
                d.line([(x+12, yy+4), (x-1+j*4, yy-2)], fill='#83b3ae')
        d.polygon([(122, 145), (135, 111), (143, 101), (149, 145)], fill='#567f83', outline='#1a303c')
        d.line([(143, 103), (138, 138)], fill='#b0d4c5')
    elif nombre == 'ruinas':
        for x, h in [(22, 72), (79, 55), (213, 69), (275, 53)]:
            d.rectangle((x, h, x+22, 143), fill='#4a5961', outline='#202e3b', width=2)
            d.rectangle((x-3, h-5, x+25, h+4), fill='#66767a', outline='#23343f')
            d.line((x+5, h+12, x+5, 139), fill='#899394')
            for yy in range(h+22, 140, 19):
                d.line((x+2, yy, x+20, yy), fill='#344954')
            d.line((x+18, h+12, x+12, h+25, x+18, h+30), fill='#263b43')
        d.polygon([(100, 144), (100, 104), (115, 85), (153, 85), (168, 104), (168, 144), (155,144), (155,106), (148,99), (120,99), (113,106), (113,144)], fill='#42565c', outline='#1a2d38')
        d.line((114, 105, 121, 96, 147, 96), fill='#81928e', width=2)
    else:
        # Dos pilares y el archivo central dominan el santuario.
        d.polygon([(74,144),(74,72),(91,48),(229,48),(246,72),(246,144),(230,144),(230,78),(217,62),(103,62),(90,78),(90,144)], fill='#49535e', outline='#182937')
        d.line((78,73, 94,52, 226,52, 242,73), fill='#a0b3ae', width=2)
        for x in [78, 230]:
            for yy in range(84, 140, 12):
                d.line((x, yy, x+11, yy), fill='#293c48')
        d.polygon([(133,140), (133,84), (160,67), (187,84), (187,140)], fill='#1d3643', outline='#88b9ae')
        d.polygon([(146,124),(146,91),(160,81),(174,91),(174,124),(160,133)], fill='#53898c', outline='#b8d6bd')
        d.line((160,84,160,130), fill='#d4e7ce')
        for dx in [-7,0,7]:
            d.line((160+dx, 99, 160+dx-3, 111), fill='#d5e5cd')
    # Suelo común de piedras con bordes y fisuras, manteniendo el eje de pies en y=144.
    d.rectangle((0, 144, 319, 179), fill='#283d49')
    d.line((0,144,319,144), fill='#a1bfaf', width=2)
    for row in range(2):
        yy = 149 + row*15
        for xx in range(-12 + (row % 2)*13, 330, 27):
            d.rectangle((xx, yy, xx+24, yy+12), fill=rng.choice(['#344d57','#3a535a','#304852']), outline='#243944')
            d.line((xx+2,yy+2,xx+20,yy+2), fill='#526c6c')
    im.save(HERE / (nombre + '.png'))

def iril():
    im = Image.new('RGBA', (32, 48))
    d = ImageDraw.Draw(im)
    outline = '#172b37'
    d.polygon([(9,46),(9,35),(7,27),(10,19),(11,13),(9,8),(12,3),(18,2),(22,7),(21,13),(24,19),(26,32),(24,46)], fill='#547e80', outline=outline)
    d.polygon([(10,43),(11,29),(15,24),(18,24),(22,30),(23,43)], fill='#9ac2b0', outline=outline)
    d.polygon([(12,9),(13,5),(18,4),(21,8),(19,16),(13,16)], fill='#b5d4bd', outline=outline)
    d.line((13,10,15,10), fill='#283d48')
    d.line((18,10,20,10), fill='#283d48')
    d.line((16,12,17,14), fill='#577e7d')
    d.polygon([(10,19),(6,27),(8,34),(11,32),(12,25)], fill='#7aa49c', outline=outline)
    d.polygon([(21,19),(25,25),(27,32),(24,33),(20,26)], fill='#7aa49c', outline=outline)
    d.line((14,26,14,40), fill='#cbe0c8')
    d.line((19,27,20,40), fill='#557d7d')
    d.rectangle((10,44,15,47), fill='#253e49')
    d.rectangle((18,44,23,47), fill='#253e49')
    im.save(HERE / 'iril.png')

for n in ['sendero','ruinas','santuario']:
    escenas(n)
iril()
