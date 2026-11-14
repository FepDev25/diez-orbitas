"""Añade identidad narrativa sobre el atlas previo, sin editar fuentes Pixelorama."""
from pathlib import Path
from PIL import Image, ImageDraw
p = Path(__file__).resolve().parent
im = Image.open(p / 'fondos.png').convert('RGB')
d = ImageDraw.Draw(im)
# Tierra: autopista rota con cables caídos y avisos del ocupante.
d.polygon([(0,76),(100,76),(120,81),(120,88),(0,88)],fill='#374e56')
d.polygon([(0,76),(100,76),(110,79),(0,79)],fill='#9aaca3')
d.line((0,88,113,88,119,94),fill='#263841',width=2)
for x in (24,64,98):
 d.line((x,89,x,112),fill='#536970',width=2)
d.line((115,87,118,101,130,106),fill='#b3afa0')
d.line((116,88,125,96,128,105),fill='#273940')
d.rectangle((265,40,284,72),fill='#344d55')
d.polygon([(265,40),(274,35),(284,40),(280,45),(268,45)],fill='#a0b7aa')
d.rectangle((272,48,277,62),fill='#7cc5c2')
d.line((274,63,274,71),fill='#d7c68f')
# Metro: andén, señalética y conductores cortados.
d.rectangle((346,61,408,77),fill='#24363e')
d.rectangle((349,64,405,74),fill='#637f7f')
d.line((354,69,375,69),fill='#c7d4c2',width=2)
d.line((379,69,399,69),fill='#c7d4c2')
for x in (440,492,549,604):
 d.line((x,24,x,47,x+4,54,x+4,59),fill='#91a99f')
 d.line((x+3,24,x+3,46,x+8,49),fill='#b0a785')
# Torre: placas y mástil de vigilancia ajenos a la arquitectura humana.
d.polygon([(887,15),(896,20),(898,58),(889,66),(881,57),(881,21)],fill='#203b43')
d.polygon([(887,19),(893,23),(894,52),(888,59),(884,53),(884,23)],fill='#688c88')
d.rectangle((886,31,892,34),fill='#e0b26e')
d.line((890,66,890,90),fill='#253f46',width=2)
# Brasa: estación averiada, antena y depósito con señal de oxígeno.
d.line((68,281,69,192,82,182),fill='#4f3c3c',width=3)
d.line((69,192,80,194),fill='#d5a783')
d.arc((72,177,91,194),180,305,fill='#e9be91',width=2)
d.polygon([(149,300),(149,264),(157,255),(180,255),(187,264),(187,300)],fill='#594340')
d.rectangle((154,263,182,284),fill='#a37461')
d.rectangle((159,267,177,274),fill='#e6b586')
d.line((154,287,183,287),fill='#d1a37e')
# Cristales de silicato, corte irregular y reflejos en el desierto.
for x, y, h in [(339,304,25),(374,309,16),(428,304,32),(493,309,21),(563,306,26),(614,309,19)]:
 d.polygon([(x,y),(x+8,y-h),(x+14,y),(x+7,y-4)],fill='#e3bba0')
 d.line((x+8,y-h,x+7,y-5),fill='#f7d5ac')
 d.line((x+2,y,x+8,y-h),fill='#a77d6c')
# Depósito: tanque exterior y cables de emergencia.
d.rounded_rectangle((923,241,952,309),radius=7,fill='#4d3937')
d.rounded_rectangle((927,245,948,304),radius=5,fill='#aa7860')
d.rectangle((928,266,947,273),fill='#e3b484')
d.line((932,250,932,300),fill='#e4b58b')
d.line((925,256,910,256,910,279),fill='#483a38',width=2)
im.save(p / 'fondos_v2.png')
