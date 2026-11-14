"""Dos centinelas originales para Mímesis; poses y caminar, 48×48."""
from pathlib import Path
from PIL import Image, ImageDraw
im = Image.new('RGBA', (432, 96))
for row in range(2):
 for frame in range(9):
  tile = Image.new('RGBA', (48, 48)); d = ImageDraw.Draw(tile)
  ink = '#192c37'; shade = '#354d58' if row == 0 else '#355c60'
  mid = '#61727a' if row == 0 else '#63928a'; light = '#a5b8b1' if row == 0 else '#a6d5ba'
  glow = '#e4c68b' if row == 0 else '#a4e8cd'
  # En las poses fijas ambos pies conservan el anclaje; al caminar alternan
  # zancada manteniendo al menos un apoyo sobre la misma fila de suelo.
  if frame < 5:
   d.polygon([(15,31),(30,31),(31,41),(35,43),(35,46),(26,46),(24,41),(21,41),(20,46),(11,46),(11,43),(14,41)],fill=ink)
   d.rectangle((15,33,20,42),fill=shade); d.rectangle((26,33,30,42),fill=shade)
   d.line((12,44,19,44),fill=light); d.line((27,44,34,44),fill=light)
  else:
   stride = [-4, 0, 4, 0][frame - 5]
   d.polygon([(15,31),(21,31),(20 + stride,41),(22 + stride,43),(22 + stride,46),(13 + stride,46),(13 + stride,43)],fill=ink)
   d.polygon([(25,31),(30,31),(31 - stride,41),(35 - stride,43),(35 - stride,46),(26 - stride,46),(25 - stride,42)],fill=ink)
   d.line((14 + stride,44,21 + stride,44),fill=light)
   d.line((27 - stride,44,34 - stride,44),fill=light)
  lift = -1 if frame in (1, 6, 8) else 0
  def rect(box, color):
   x1,y1,x2,y2=box; d.rectangle((x1,y1+lift,x2,y2+lift),fill=color)
  def poly(points,color): d.polygon([(x,y+lift) for x,y in points],fill=color)
  if row == 0:
   # Mercenario con capucha y abrigo de segmentos.
   poly([(14,18),(30,18),(34,22),(36,36),(29,39),(14,39),(10,36),(12,23)],ink)
   poly([(15,20),(29,20),(32,23),(33,35),(28,37),(15,37),(12,35),(14,23)],mid)
   rect((15,21,17,34),light); rect((16,34,29,36),shade)
   poly([(14,8),(17,4),(28,4),(32,8),(32,19),(27,22),(16,21),(12,17),(12,11)],ink)
   poly([(16,9),(18,6),(27,6),(30,9),(30,18),(27,20),(17,20),(14,17),(14,11)],shade)
   rect((17,12,29,15),glow); rect((17,12,22,12),light)
  else:
   # Guardián de vidrio con núcleo facetado y hombros anchos.
   poly([(11,21),(15,18),(30,18),(35,21),(34,36),(30,39),(14,39),(10,36)],ink)
   poly([(13,22),(16,20),(29,20),(33,22),(32,35),(29,37),(15,37),(12,35)],mid)
   poly([(20,23),(25,21),(29,26),(25,33),(20,31),(18,27)],ink)
   poly([(21,24),(25,23),(27,26),(25,30),(21,29),(20,27)],glow)
   poly([(15,8),(18,4),(28,4),(31,8),(31,17),(28,20),(17,20),(14,17),(14,10)],ink)
   poly([(17,9),(19,6),(27,6),(29,9),(29,16),(27,18),(18,18),(16,16)],mid)
   rect((18,11,28,13),glow); rect((18,11,22,11),light)
  # Preparación/ataque extienden el brazo hacia delante; recuperación lo recoge.
  end = [33,34,37,43,32,33,31,34,31][frame]
  poly([(29,22),(33,22),(end,27),(end,30),(31,29)],ink)
  d.line((31,24+lift,end-1,28+lift),fill=light,width=2)
  if frame == 2: rect((35,20,37,22),glow)
  if frame == 3: d.line((end-1,27+lift,46,27+lift),fill=glow,width=2)
  im.alpha_composite(tile,(frame*48,row*48))
im.save(Path(__file__).with_name('centinelas_v1.png'))
