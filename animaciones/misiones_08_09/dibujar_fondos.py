"""Seis fondos originales en resolución nativa de juego; atlas 3x2."""
from PIL import Image, ImageDraw
import random
im=Image.new('RGB',(960,320)); d=ImageDraw.Draw(im)
for world in range(2):
 for zone in range(3):
  random.seed(100+world*10+zone)
  x0=zone*320; y0=world*160
  sky=(79,100,108) if not world else (159,109,88)
  far=(56,76,84) if not world else (114,81,73)
  near=(42,59,66) if not world else (78,58,55)
  line=(139,159,153) if not world else (207,162,126)
  d.rectangle((x0,y0,x0+319,y0+159),fill=sky)
  if zone==1 and world==0:
   d.rectangle((x0,y0+15,x0+319,y0+159),fill=(43,62,69))
   for y in range(25,160,16): d.line((x0,y0+y,x0+319,y0+y), fill=(53,75,80))
   for x in range(0,320,64):
    d.rectangle((x0+x,y0+25,x0+x+8,y0+159),fill=near)
    d.line((x0+x+8,y0+25,x0+x+8,y0+159),fill=line)
   d.rectangle((x0,y0+18,x0+319,y0+23),fill=near)
   for x in range(20,320,64):
    d.rectangle((x0+x,y0+33,x0+x+30,y0+38),fill=(98,128,128))
    d.line((x0+x+3,y0+34,x0+x+26,y0+34),fill=(171,190,173))
  elif zone==1:
   d.polygon([(x0,y0+133),(x0+48,y0+98),(x0+90,y0+125),(x0+150,y0+82),(x0+200,y0+120),(x0+260,y0+91),(x0+319,y0+129),(x0+319,y0+159),(x0,y0+159)], fill=far)
   for x in range(0,320,26):
    h=random.randrange(8,25); d.line((x0+x,y0+151,x0+x+8,y0+151-h,x0+x+14,y0+151),fill=line,width=2)
    d.line((x0+x+8,y0+151-h,x0+x+9,y0+149), fill=(224,184,151))
  else:
   for layer in range(2):
    x=-10
    while x<320:
     w=random.randrange(18,47); h=random.randrange(25,100) if layer else random.randrange(35,120)
     col=far if layer==0 else near
     d.rectangle((x0+x,y0+160-h,x0+x+w,y0+159),fill=col)
     d.line((x0+x,y0+160-h,x0+x+w,y0+160-h),fill=line if layer else near)
     if layer:
      for yy in range(160-h+8,152,12):
       for xx in range(x+5,x+w-3,9):
        if random.random()<0.4: d.rectangle((x0+xx,y0+yy,x0+xx+2,y0+yy+4),fill=line)
     x+=w+random.randrange(3,14)
   if zone==2:
    d.rectangle((x0+123,y0+23,x0+214,y0+159),fill=near)
    d.line((x0+125,y0+25,x0+212,y0+25),fill=line,width=2)
    for y in range(40,135,24):
     d.rectangle((x0+133,y0+y,x0+204,y0+y+7),fill=far)
     d.line((x0+134,y0+y,x0+202,y0+y),fill=line)
    for x in (130,208): d.line((x0+x,y0+27,x0+x,y0+158),fill=line)
im.save('animaciones/misiones_08_09/fondos.png')
