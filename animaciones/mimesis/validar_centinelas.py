from PIL import Image
from pathlib import Path
p=Path(__file__).with_name('centinelas_v1.png')
im=Image.open(p).convert('RGBA')
assert im.size==(432,96)
for row in range(2):
 frames=[im.crop((i*48,row*48,(i+1)*48,(row+1)*48)) for i in range(5)]
 assert all(f.getbbox() for f in frames)
 assert len({f.tobytes() for f in frames})>=4
 assert all(f.crop((0,43,48,48)).tobytes()==frames[0].crop((0,43,48,48)).tobytes() for f in frames)
 walking=[im.crop((i*48,row*48,(i+1)*48,(row+1)*48)) for i in range(5,9)]
 assert len({f.tobytes() for f in walking})>=3
 assert all(f.getchannel('A').crop((0,46,48,47)).getbbox() for f in walking)
print('Centinelas: estados distintos, anclaje fijo y alfa')
