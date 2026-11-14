"""Fondos originales 960×180; capas también guardadas en Pixelorama."""
from PIL import Image, ImageDraw
from pathlib import Path
import random
P = Path(__file__).parent

def brevia():
    im=Image.new('RGBA',(960,180),'#535e78'); d=ImageDraw.Draw(im); rng=random.Random(6)
    for y in range(0,148,4):
        col=(82+y//9,91+y//12,119+y//18,255); d.rectangle((0,y,959,y+3),fill=col)
    for i in range(22):
        x=i*48+rng.randrange(-8,9); h=rng.randrange(28,68)
        d.rectangle((x,148-h,x+35,148), fill='#626d79')
        d.polygon([(x-3,148-h),(x+16,138-h),(x+38,148-h)],fill='#788185')
        for yy in range(158-h,140,12):
            for xx in range(x+5,x+34,9): d.rectangle((xx,yy,xx+3,yy+5),fill='#cba889')
    # Reloj monumental y su estructura escalonada.
    d.rectangle((245,31,316,147), fill='#67586a'); d.rectangle((251,25,310,147),fill='#917878')
    d.polygon([(250,25),(280,9),(311,25)],fill='#c99b83')
    d.ellipse((257,40,303,86),fill='#362f45'); d.ellipse((260,43,300,83),fill='#eed1a2')
    d.ellipse((276,59,284,67),fill='#67586a'); d.line((280,63,280,48),fill='#67586a',width=2); d.line((280,63,293,68),fill='#67586a',width=2)
    for x in [265,280,295]: d.rectangle((x-1,89,x+1,132),fill='#d3ad91')
    # Mercado, pasarelas y archivo, diferenciados en el recorrido.
    for i in range(7):
        x=30+i*125
        d.rectangle((x,103,x+58,147),fill='#6e6978'); d.polygon([(x-3,103),(x+12,93),(x+48,93),(x+62,103)], fill='#c98c77')
        d.rectangle((x+8,110,x+49,136),fill='#403e4f')
        for j in range(4):
            d.rectangle((x+11+j*9,115,x+16+j*9,126),fill=['#dec69e','#b1b7a7','#d0937b','#e5cb9f'][j])
        d.line((x,139,x+58,139),fill='#a7958c',width=2)
    d.rectangle((794,32,951,147),fill='#5d5366'); d.rectangle((802,40,943,143),fill='#786776')
    for x in range(812,935,24):
        d.rectangle((x,49,x+17,125),fill='#423e50')
        for y in range(55,120,11):
            for j in range(3): d.rectangle((x+2+j*5,y,x+5+j*5,y+7),fill=['#caa98d','#aab4ac','#cf917b'][(j+y)//3%3])
    d.rectangle((0,148,959,179),fill='#514956'); d.line((0,148,959,148),fill='#d6ad8c',width=2)
    for x in range(0,960,24): d.line((x,159,x+12,159),fill='#75606a'); d.line((x+10,171,x+20,171),fill='#75606a')
    return im

def dominio():
    im=Image.new('RGBA',(960,180),'#303540'); d=ImageDraw.Draw(im); rng=random.Random(7)
    for y in range(0,148,4): d.rectangle((0,y,959,y+3),fill=(48+y//18,53+y//19,64+y//25,255))
    for i in range(24):
        x=i*44; top=rng.randrange(18,66)
        d.rectangle((x,top,x+36,148),fill='#464a52'); d.rectangle((x+3,top+4,x+32,148),fill='#52565b')
        for yy in range(top+11,142,11):
            for xx in range(x+7,x+30,8): d.rectangle((xx,yy,xx+2,yy+3),fill='#77756a')
    # Arquitectura autoritaria sin símbolos históricos.
    for x in [76,268,455]:
        d.rectangle((x,20,x+62,147),fill='#3d414a'); d.rectangle((x+5,26,x+57,143),fill='#66645f')
        d.polygon([(x-5,25),(x+31,12),(x+67,25)],fill='#848070')
        for dx in [10,25,40]: d.rectangle((x+dx,32,x+dx+8,128),fill='#474b51')
        d.rectangle((x+20,48,x+43,88),fill='#9d8555'); d.rectangle((x+24,53,x+39,81),fill='#615e54')
        d.line((x+27,62,x+36,62),fill='#d1b875',width=2)
    # Conductos de servicio; el archivo aparece al final.
    for x in range(0,765,120):
        d.rectangle((x,132,x+110,137),fill='#8c7d62'); d.rectangle((x+12,128,x+18,141),fill='#4a5055')
    d.rectangle((770,22,953,147),fill='#3b4148'); d.rectangle((777,29,946,142),fill='#66655f')
    d.rectangle((789,40,935,130),fill='#30383e')
    for x in range(797,929,20):
        d.rectangle((x,46,x+14,125),fill='#77766b')
        for y in range(52,120,12): d.rectangle((x+2,y,x+12,y+6),fill='#c1ad78')
    d.rectangle((0,148,959,179),fill='#393d43'); d.line((0,148,959,148),fill='#a59779',width=2)
    for x in range(0,960,32): d.line((x,161,x+19,161),fill='#62615b'); d.line((x+9,173,x+27,173),fill='#62615b')
    return im

for name, fn in [('paisaje_brevia',brevia),('paisaje_dominio',dominio)]:
    # Nunca sobrescribir los PNG de producción: Brevía se ajustó en Pixelorama.
    fn().save(P/(name+'_borrador.png'))
