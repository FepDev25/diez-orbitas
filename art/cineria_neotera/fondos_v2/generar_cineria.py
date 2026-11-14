"""Tres planos originales de Cineria, editables mediante Pillow y sin fuentes externas."""
from pathlib import Path
import random
from PIL import Image, ImageDraw
P = Path(__file__).parent
SIZE = (1280, 180)

def far():
 im=Image.new('RGBA', SIZE, '#282632'); d=ImageDraw.Draw(im); r=random.Random(47)
 for y,c in [(0,'#282632'),(38,'#383039'),(79,'#4a383d'),(120,'#62474a')]: d.rectangle((0,y,1279,179),fill=c)
 # Polvo y restos encendidos; píxeles nítidos, sin antialias.
 for _ in range(110):
  x,y=r.randrange(1280),r.randrange(15,110); d.point((x,y),fill=r.choice(['#8e6e69','#aa7b6e','#66545a']))
 # Cumbres de ceniza en planos diferenciados.
 for x in range(-90,1400,145):
  peak=r.randrange(58,100)
  d.polygon([(x,159),(x+61,peak),(x+133,159)],fill='#4e3e48')
  d.polygon([(x+61,peak),(x+73,peak+19),(x+65,peak+15),(x+52,peak+30)],fill='#75555a')
 for x in range(-90,1400,110):
  top=r.randrange(94,124)
  d.polygon([(x,160),(x+47,top),(x+110,160)],fill='#654c51')
 return im

def ruins():
 im=Image.new('RGBA', SIZE); d=ImageDraw.Draw(im); r=random.Random(39)
 # Fortaleza erosionada, remates asimétricos y huecos; variación de sección.
 for i,x in enumerate(range(-32,1370,112)):
  h=r.randrange(61,96); width=r.randrange(54,79); top=154-h
  d.polygon([(x,156),(x,top+7),(x+8,top+7),(x+8,top),(x+20,top),(x+20,top+8),(x+width-15,top+8),(x+width-15,top+2),(x+width-4,top+2),(x+width-4,top+14),(x+width,top+14),(x+width,156)],fill='#493a42',outline='#2c2934')
  d.line((x+3,top+10,x+3,151),fill='#805b5a'); d.line((x+width-4,top+17,x+width-4,153),fill='#322b36')
  for y in range(top+24,151,13):
   d.line((x+5,y,x+width-6,y),fill='#5f4850')
   d.line((x+14+(y%3)*6,y,x+14+(y%3)*6,y+5),fill='#57424a')
  for dx in [14,34,53]:
   if dx+8 < width:
    d.rectangle((x+dx,top+20,x+dx+6,top+33),fill='#242b35')
    d.line((x+dx+1,top+21,x+dx+1,top+30),fill='#c28470')
  d.line((x+width-12,top+44,x+width-19,top+52,x+width-13,top+59),fill='#2f2b36')
 # Arcos rotos, tramos de muralla y vigas distantes.
 for x in [115,405,735,1030]:
  d.polygon([(x,155),(x,124),(x+18,108),(x+58,108),(x+75,124),(x+75,155),(x+64,155),(x+64,128),(x+54,119),(x+22,119),(x+11,129),(x+11,155)],fill='#59434a',outline='#322d37')
  d.line((x+5,124,x+20,112,x+52,112),fill='#9a6b64')
 return im

def foreground():
 im=Image.new('RGBA', SIZE); d=ImageDraw.Draw(im)
 # Cables y estandartes rotos ocupan el margen superior, lejos del camino.
 for x in [120,365,610,860,1105]:
  d.line((x-45,29,x+64,37),fill='#241f29')
  d.line((x,30,x,46),fill='#b58a77')
  d.polygon([(x-7,45),(x+8,46),(x+7,68),(x+1,63),(x-5,70)],fill='#6d4549',outline='#322832')
  d.line((x-4,48,x+5,49),fill='#b7806c')
 # Maleza de metal y escombros detrás del borde de suelo, sin tapar actores.
 for x in range(18,1280,71):
  d.polygon([(x,158),(x+4,151),(x+8,156),(x+14,151),(x+20,159)],fill='#302d36')
  d.line((x+4,152,x+7,155),fill='#9c736a')
 return im
for name,fn in [('cielo',far),('ruinas',ruins),('detalle',foreground)]: fn().save(P/f'cineria_{name}_v2.png')
