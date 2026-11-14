"""Detalles reproducibles sobre los fondos originales, sin cambiar su geometría."""
from pathlib import Path
from PIL import Image, ImageDraw
P = Path(__file__).parent

def brevia(im):
 d = ImageDraw.Draw(im)
 # Nubes en bandas, con contraste bajo para no competir con el HUD.
 for x,y in [(20,52),(114,34),(358,45),(517,27),(674,51),(903,30)]:
  d.rectangle((x+5,y,x+30,y+2), fill='#69758a'); d.rectangle((x,y+3,x+36,y+4), fill='#626e84')
 # Sombras y reflejos en el reloj monumental.
 d.line((251,27,251,146), fill='#c29b8a'); d.line((310,27,310,146), fill='#51485d', width=2)
 for x,y in [(280,44),(298,62),(280,81),(262,62)]: d.rectangle((x-1,y-1,x+1,y+1),fill='#8d7073')
 # Toldos, productos y mostradores de los puestos.
 for i in range(7):
  x=30+i*125
  d.line((x+2,103,x+56,103),fill='#ecc0a0'); d.line((x+2,104,x+56,104),fill='#8b656c')
  for j,c in enumerate(['#e6c99d','#b3c3b4','#dc9f82','#e2cb9f']):
   xx=x+11+j*9
   d.line((xx,115,xx+4,115),fill='#f4d8ad'); d.rectangle((xx,124,xx+5,126),fill=c)
  d.line((x+7,137,x+51,137),fill='#d2b5a0'); d.line((x+7,138,x+51,138),fill='#494552')
 # Separaciones y fichas iluminadas en el archivo.
 for x in range(812,935,24):
  d.line((x,49,x,125),fill='#bd9b88')
  for y in range(55,120,11): d.point((x+3,y+1),fill='#f2d3a8')
 return im

def dominio(im):
 d=ImageDraw.Draw(im)
 # Cables entre torres y pilotos de vigilancia, sin símbolos históricos.
 for x in [76,268,455]:
  d.line((x+5,27,x+5,143),fill='#8c8778'); d.line((x+57,27,x+57,143),fill='#303942',width=2)
  d.line((x+12,33,x+12,126),fill='#77786e')
  d.rectangle((x+19,48,x+43,88),outline='#2c343b')
  d.rectangle((x+24,54,x+39,80),outline='#c1a76c')
  d.line((x+28,68,x+35,68),fill='#c1a76c')
 for x in range(0,765,120):
  d.line((x,131,x+109,131),fill='#c2ab7d'); d.line((x,138,x+109,138),fill='#30373d')
  for dx in [32,70,98]: d.rectangle((x+dx,133,x+dx+3,135),fill='#d0b985')
 # Archivo central: guías, separación de cajones y pilotos.
 d.line((777,30,777,142),fill='#a19b85'); d.line((945,30,945,142),fill='#30383e')
 for x in range(797,929,20):
  d.line((x,46,x,125),fill='#a2a08c')
  for y in range(52,120,12):
   d.line((x+2,y+7,x+12,y+7),fill='#373e40')
   d.rectangle((x+8,y+2,x+10,y+3),fill='#ead294')
 return im

for name, fn in [('brevia',brevia),('dominio',dominio)]:
 original = Image.open(P / ('paisaje_' + name + '.png')).convert('RGBA')
 fn(original).save(P / ('paisaje_' + name + '_v2.png'))
