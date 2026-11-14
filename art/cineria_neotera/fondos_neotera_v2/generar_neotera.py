"""Tres planos originales y reproducibles de Neotera, sin muestras externas."""
from pathlib import Path
from PIL import Image, ImageDraw
import random
P = Path(__file__).parent
SIZE = (1280,180)

def cielo():
 im=Image.new('RGBA',SIZE,'#132632'); d=ImageDraw.Draw(im); r=random.Random(81)
 for y,c in [(0,'#132632'),(35,'#1b3541'),(75,'#264751'),(115,'#355b62')]: d.rectangle((0,y,1279,179),fill=c)
 for _ in range(75):
  x,y=r.randrange(1280),r.randrange(12,105); d.point((x,y),fill=r.choice(['#6a9999','#518083','#b2c8b0']))
 # Distrito industrial lejano, con antenas y ventanas de bajo contraste.
 for x in range(-20,1360,56):
  w=r.randrange(30,47); top=r.randrange(42,102)
  d.rectangle((x,top,x+w,160), fill='#294d55')
  d.line((x+3,top+4,x+3,150), fill='#416f73')
  if x%3==0: d.line((x+w//2,top-10,x+w//2,top),fill='#729a93')
  for yy in range(top+11,145,16):
   for xx in range(x+8,x+w-4,12): d.rectangle((xx,yy,xx+3,yy+3),fill='#668c88')
 return im

def industria():
 im=Image.new('RGBA',SIZE); d=ImageDraw.Draw(im); r=random.Random(113)
 # Naves con estructura escalonada, circuitos y maquinaria distante.
 for i,x in enumerate(range(-30,1370,148)):
  top=r.randrange(72,100); width=r.randrange(106,126)
  d.polygon([(x,159),(x,top+14),(x+13,top+14),(x+13,top),(x+width-15,top),(x+width-15,top+8),(x+width,top+8),(x+width,159)],fill='#294750',outline='#142d38')
  d.line((x+15,top+2,x+width-18,top+2),fill='#6a9a98')
  d.line((x+5,top+18,x+5,153),fill='#4b7478')
  for dx in [18,52,86]:
   if dx+22 < width:
    d.rectangle((x+dx,top+20,x+dx+21,top+51),fill='#18343e',outline='#527c7e')
    d.line((x+dx+3,top+25,x+dx+17,top+25),fill='#8cb4a6')
    d.line((x+dx+3,top+30,x+dx+12,top+30),fill='#527f80')
    d.rectangle((x+dx+4,top+39,x+dx+8,top+42),fill='#d69d70')
  for y in [top+60,top+72,top+84]:
   if y < 155: d.line((x+9,y,x+width-9,y),fill='#365b63')
 # Tubería troncal de proceso y soportes.
 d.rectangle((0,136,1279,142),fill='#183741')
 d.line((0,137,1279,137),fill='#6f9994')
 for x in range(20,1280,72):
  d.rectangle((x,134,x+4,144),fill='#527679'); d.point((x+2,136),fill='#d4b385')
 return im

def detalle():
 im=Image.new('RGBA',SIZE); d=ImageDraw.Draw(im)
 # Pasarela industrial y cables suspendidos, sin cubrir texto del HUD.
 for x in range(-50,1350,160):
  d.line((x,32,x+155,38),fill='#152c37')
  d.line((x+49,34,x+49,53),fill='#426f74')
  d.rectangle((x+43,53,x+55,58),fill='#1c4149',outline='#6b9390')
  d.line((x+46,55,x+52,55),fill='#c8b78a')
 for x in range(35,1280,165):
  # Brazos automatizados de fondo: no son enemigos ni obstáculos.
  d.line((x,148,x,121,x+13,111,x+20,114),fill='#152e39',width=4)
  d.line((x,147,x,122,x+13,112,x+19,115),fill='#608b89',width=1)
  d.rectangle((x+18,112,x+22,117),fill='#93b6a6')
 return im
for name, fn in [('cielo',cielo),('industria',industria),('detalle',detalle)]: fn().save(P/f'neotera_{name}_v2.png')
