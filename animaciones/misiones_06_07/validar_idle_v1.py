from PIL import Image
from pathlib import Path
p=Path(__file__).with_name('personajes_idle_v1.png')
im=Image.open(p).convert('RGBA')
original=Image.open(p.with_name('personajes_v2.png')).convert('RGBA')
assert im.size==(896,48)
for i in range(7):
 frames=[im.crop(((i*4+j)*32,0,(i*4+j+1)*32,48)) for j in range(4)]
 assert frames[0].tobytes()==original.crop((i*32,0,(i+1)*32,48)).tobytes()
 assert len({f.tobytes() for f in frames})>1
 assert all(f.crop((0,41,32,48)).tobytes()==frames[0].crop((0,41,32,48)).tobytes() for f in frames)
print('Reposos Brevía/Dominio: variación y pies fijos')
