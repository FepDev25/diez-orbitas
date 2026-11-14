"""Capas originales para Mímesis; conserva los PNG anteriores y el eje y=144."""
from pathlib import Path
from PIL import Image, ImageDraw
P = Path(__file__).parent
SIZE = (320, 180)

def crystal(d, x, y, w, h):
    d.polygon([(x,y+h),(x+w//4,y+5),(x+w//2,y),(x+w-1,y+h-4)], fill='#41616a', outline='#1c3541')
    d.line([(x+w//2,y+2),(x+w//3,y+h-5)], fill='#85aea9')
    d.line([(x+w//2+2,y+7),(x+w-4,y+h-10)], fill='#5d8c8c')

def shard(d, x, y):
    d.polygon([(x,y+8),(x+3,y+1),(x+7,y),(x+10,y+7),(x+7,y+12)], fill='#527f82', outline='#294b56')
    d.line((x+6,y+2,x+4,y+9), fill='#aad1be')

def build(name):
    far=Image.new('RGBA', SIZE); d=ImageDraw.Draw(far)
    # Bloques flotantes: memoria mineral suspendida, no estrellas genéricas.
    for x,y in [(33,25),(100,38),(184,23),(251,35),(291,20)]:
        shard(d,x,y)
        d.line((x+4,y+16,x+4,y+23), fill='#426773')
    if name == 'sendero':
        for x,y,w,h in [(15,99,21,37),(157,98,24,45),(257,99,19,39)]: crystal(d,x,y,w,h)
        for x,y in [(46,116),(173,121),(242,116),(304,119)]:
            d.line((x,y,x+10,y+5,x+15,y+3),fill='#709b96')
            d.line((x+3,y+7,x+8,y+9),fill='#4e777a')
    elif name == 'ruinas':
        # Placas de memoria inclinadas entre columnas rotas.
        for x,y in [(49,90),(177,93),(247,99)]:
            d.polygon([(x,y+27),(x+2,y+4),(x+14,y),(x+12,y+27)],fill='#284853',outline='#789b96')
            for j in range(3): d.line((x+4,y+8+j*5,x+10,y+6+j*5),fill='#79a5a0')
        d.line((118,89,149,89,158,100),fill='#b5c9b4')
        for x in [28,85,219,281]:
            d.line((x,75,x+10,75), fill='#b4c3b4')
            d.line((x+3,81,x+3,129), fill='#738e8b')
    else:
        # Archivo: paneles con registros y canal luminoso que conduce al prisma.
        for x in [40,252]:
            d.polygon([(x,127),(x+2,92),(x+18,82),(x+20,127)],fill='#294f58',outline='#779f9b')
            for j in range(4):
                yy=98+j*6
                d.line((x+5,yy,x+15,yy-3),fill='#8cbab0')
        for y in [72,77,82]:
            d.line((102,y,123,y),fill='#6c9793'); d.line((197,y,218,y),fill='#6c9793')
        d.line((136,137,151,128),fill='#8fbcb0')
        d.line((184,137,169,128),fill='#8fbcb0')
        d.rectangle((153,91,167,120),outline='#d0e7cf')
        d.line((156,94,156,116),fill='#d0e7cf')
    # Una segunda capa separada para motas y fragmentos reflectantes.
    accents=Image.new('RGBA', SIZE); a=ImageDraw.Draw(accents)
    for x,y in [(18,61),(73,32),(119,58),(203,44),(268,62),(309,44)]:
        a.point((x,y),fill='#c3ded0'); a.line((x-2,y,x+2,y),fill='#8cb8ae'); a.point((x,y-1),fill='#d0e6d6')
    for layer in (far, accents): ImageDraw.Draw(layer).rectangle((0,144,319,179), fill=(0,0,0,0))
    for suffix, layer in [('detalle',far),('brillos',accents)]: layer.save(P/f'{name}_{suffix}_v2.png')
    base=Image.open(P/f'{name}.png').convert('RGBA')
    Image.alpha_composite(Image.alpha_composite(base,far),accents).save(P/f'{name}_v2.png')
for scene in ('sendero','ruinas','santuario'): build(scene)
