"""Sprites originales reproducibles. Atlas por filas: Tierra, Brasa.
Cada columna es una pose; celdas de enemigos 40x40, jefes 80x48.
Requiere Pillow; no modifica proyectos Pixelorama existentes.
"""
from pathlib import Path
from PIL import Image, ImageDraw

RAIZ = Path(__file__).resolve().parent
enemigos = Image.new('RGBA', (40 * 8, 40 * 2))
jefes = Image.new('RGBA', (80 * 8, 48 * 2))

for mundo in range(2):
 for frame in range(8):
  im = Image.new('RGBA', (40, 40)); d = ImageDraw.Draw(im)
  tinta = '#202832'; claro = '#c7d3c2' if mundo == 0 else '#f4cc97'
  if mundo == 0:
   # Dron ocupante: blindaje alado y óptica de búsqueda, partes móviles.
   bob = [0, -1, -2, -1, 0, 1, 0, 1][frame]
   a = 3 if frame == 5 else 0
   d.ellipse((5,32,35,36), fill='#29343d')
   d.polygon([(3,17+bob),(8,12+bob),(11,7+bob),(25,7+bob),(32,11+bob),(36,18+bob),(32,25+bob),(26,29+bob),(11,29+bob),(6,25+bob)], fill=tinta)
   d.polygon([(7,16+bob),(12,9+bob),(25,9+bob),(31,14+bob),(32,22+bob),(25,26+bob),(12,26+bob),(7,22+bob)], fill='#6e8c8b')
   d.line((10,15+bob,15,11+bob,24,11+bob), fill='#c2d3c6')
   d.polygon([(9,17+bob),(17,14+bob),(23,16+bob),(23,21+bob),(16,23+bob),(9,21+bob)], fill='#293e45')
   d.rectangle((10,17+bob,17,19+bob), fill='#e8bd72' if frame != 4 else '#ff6851')
   d.line((24,15+bob,30,17+bob), fill=claro)
   d.rectangle((9,26+bob,13,30+bob),fill='#3f5b62')
   d.rectangle((26,26+bob,30,30+bob),fill='#3f5b62')
   d.polygon([(7,21+bob),(2-a,23+bob),(3-a,26+bob),(11,25+bob)],fill='#b0936e')
   if frame == 5: d.line((1,25+bob,0,28+bob),fill='#ffd88c')
  else:
   # Saqueador: máscara, capucha, mochila de oxígeno y piernas articuladas.
   step = [0,1,2,1,0,2,0,0][frame]
   d.polygon([(14,3),(25,3),(29,8),(28,16),(32,19),(34,29),(31,32),(28,30),(27,38),(21,39),(19,31),(17,39),(10,39),(11,30),(8,28),(9,20),(13,16),(11,9)], fill=tinta)
   d.polygon([(13,7),(16,4),(24,4),(27,8),(27,15),(14,15)],fill='#8f6756')
   d.rectangle((13,10,27,13),fill='#d0ac7c')
   d.line((15,10,23,10),fill='#ffe3a1')
   d.rectangle((24,8,28,13),fill='#514a43')
   d.polygon([(12,17),(17,15),(25,16),(29,19),(30,28),(13,29),(10,24)],fill='#986e55')
   d.line((13,18,24,17),fill='#d2a783')
   d.rectangle((26,18,32,27),fill='#586765')
   d.line((28,19,30,25),fill='#a9c2af')
   d.polygon([(12,19),(8,20),(6 if frame == 5 else 8,25),(11,27),(16,22)],fill='#b58b6b')
   d.line((7 if frame == 5 else 9,25,4 if frame == 5 else 7,25), fill=claro, width=2)
   d.polygon([(12,29),(18,29),(18-step,36),(16-step,38),(10-step,38)],fill='#48565b')
   d.polygon([(21,29),(27,29),(28+step,36),(30+step,38),(23+step,38)],fill='#35444c')
   d.line((10-step,38,16-step,38),fill='#b8ab92')
   d.line((23+step,38,30+step,38),fill='#b8ab92')
  if frame == 7:
   d.line((3,4,7,8),fill='#fff2d0'); d.line((6,3,4,9),fill='#fff2d0')
  enemigos.alpha_composite(im, (frame*40, mundo*40))

  im = Image.new('RGBA', (80,48)); d = ImageDraw.Draw(im)
  oscuro = '#1c2830'; base = '#526e78' if mundo == 0 else '#895a43'; luz = '#c8e0cf' if mundo == 0 else '#f0bb7c'
  d.ellipse((9,42,74,47),fill='#273039')
  # Orugas; desplazamiento de eslabones preserva el ancla inferior.
  d.rounded_rectangle((12,35,70,45), radius=4, fill=oscuro)
  d.line((16,36,66,36),fill='#9bada1' if mundo == 0 else '#bb8b69')
  for x in range(16-(frame%2)*3,68,9): d.rectangle((x,39,x+4,41),fill='#71827d' if mundo == 0 else '#b08669')
  if mundo == 0:
   # Camión blindado con cabina asimétrica y parrilla inferior.
   d.polygon([(10,34),(14,19),(25,14),(48,10),(62,13),(69,20),(71,35)],fill=oscuro)
   d.polygon([(14,32),(18,20),(27,17),(48,13),(59,16),(66,21),(67,32)],fill=base)
   d.line((18,20,29,16,48,14,59,16),fill=luz)
   d.polygon([(32,18),(48,16),(56,19),(56,25),(32,25)],fill='#263d49')
   d.line((35,19,47,18),fill='#a3d4d0',width=2)
   d.line((17,28,65,28),fill='#324d57')
   d.rectangle((19,29,27,32),fill='#d9aa62')
   d.rectangle((57,28,65,32),fill='#738f8c')
   # Antena del ocupante y portacarga.
   d.line((55,14,57,6,62,5),fill='#253c46',width=2)
   d.rectangle((61,4,64,6),fill='#dbb477')
   d.rectangle((20,15,26,17),fill='#c0a581')
  else:
   # Recolector con depósito, cabina protegida y pluma.
   d.polygon([(12,35),(15,22),(21,16),(36,15),(40,9),(55,9),(61,15),(68,22),(70,35)],fill=oscuro)
   d.polygon([(16,32),(19,22),(23,19),(39,18),(43,12),(54,12),(58,18),(65,23),(66,32)],fill=base)
   d.line((20,22,24,19,40,18,44,12,54,12),fill=luz)
   d.rectangle((42,16,55,23),fill='#3b4241')
   d.line((44,18,53,18),fill='#f4bc6c',width=2)
   d.rounded_rectangle((21,21,32,30),radius=2,fill='#c4a178')
   d.line((22,22,30,22),fill='#f6d3a0')
   d.line((23,26,29,26),fill='#735949')
   d.line((30,17,30,10,36,6,44,6),fill='#343c3b',width=2)
   d.line((31,10,36,7,44,7),fill='#c29d76')
   d.rectangle((60,25,66,30),fill='#d5a46b')
  # Brazos en poses concretas: retirada, aviso, ataque y recuperación.
  extension = 13 if frame == 5 else 7 if frame in (2,3,4) else 3
  d.line((18,27,18-extension,30),fill=oscuro,width=4)
  d.line((18,26,18-extension,29),fill='#d0b68f',width=2)
  d.polygon([(18-extension,27),(14-extension,29),(15-extension,33),(19-extension,31)],fill='#dfa96b')
  if frame == 7:
   d.line((44,19,51,22),fill='#1b2426',width=2)
  if frame == 6:
   d.line((12,19,18,13),fill='#fff3c5'); d.line((14,14,18,20),fill='#fff3c5')
  jefes.alpha_composite(im, (frame*80, mundo*48))

enemigos.save(RAIZ / 'enemigos_v2.png')
jefes.save(RAIZ / 'jefes_v2.png')
