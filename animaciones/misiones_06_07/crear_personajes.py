"""Genera el atlas original, editable además como personajes.pxo."""
from PIL import Image, ImageDraw
from pathlib import Path

im = Image.new('RGBA', (224, 48))
d = ImageDraw.Draw(im)
# Sela, Miro, custodio, guardia, Hadrik, Lía y operador.
colors = [('#7b554d','#a88cba','#eac49c'),('#604936','#b7774b','#ddb58c'),
          ('#45535b','#789aaa','#e9ae62'),('#343c47','#64717a','#cfb397'),
          ('#373d48','#917b54','#d7b795'),('#4b4c50','#6c908c','#d9b396'),
          ('#534a41','#967658','#ddb99b')]
for i, (dark, coat, skin) in enumerate(colors):
    o = i * 32
    def r(box, c):
        x1,y1,x2,y2=box
        d.rectangle((o+x1,y1,o+x2,y2), fill=c)
    ink='#202832'
    r((10,37,14,46),ink); r((18,37,22,46),ink)
    r((8,42,14,46),dark); r((18,42,24,46),dark)
    r((9,20,23,39),ink); r((10,21,22,37),coat)
    r((7,22,10,33),dark); r((22,22,25,33),dark)
    r((11,6,21,19),ink); r((12,8,20,18),skin)
    r((10,5,22,10),dark); r((19,12,20,13),ink)
    r((11,21,13,32),'#d9c294')
    if i == 0: # pelo plateado y bastón
        r((10,5,22,8),'#c9c2b2'); r((26,25,27,46),'#bd9a71')
    if i == 1: # cartera de registros
        r((23,26,28,35),'#d9c294'); r((24,28,27,29),ink)
    if i == 2: # núcleo y visor del custodio
        r((10,6,22,15),dark); r((12,9,20,11),'#8fd3e2'); r((14,25,19,30),'#f0c566')
    if i == 3: r((9,5,23,8),'#b9a26b')
    if i == 4: # galones y uniforme de mando
        r((10,22,22,24),'#d1b76b'); r((14,27,19,28),'#d1b76b')
    if i == 5: r((9,6,13,18),dark); r((22,25,27,33),'#e2cfaa')
    if i == 6: r((10,4,22,7),'#a7aba0'); r((5,21,8,29),'#779ca4')
im.save(Path(__file__).with_name('personajes.png'))
