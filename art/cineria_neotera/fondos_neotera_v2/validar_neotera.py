"""Comprueba reproducción, transparencias y copias de los planos de Neotera."""
from pathlib import Path
from PIL import Image
import hashlib
import subprocess
import sys
p = Path(__file__).parent
root = p.parents[2]
assets = root / 'animaciones/assets/cineria_neotera/fondos_neotera_v2'
paths = [p / f'neotera_{name}_v2.png' for name in ('cielo', 'industria', 'detalle')]
def hashes(): return [hashlib.sha256(f.read_bytes()).digest() for f in paths]
before = hashes()
subprocess.run([sys.executable, str(p / 'generar_neotera.py')], check=True)
assert hashes() == before
for i, path in enumerate(paths):
 im = Image.open(path).convert('RGBA')
 assert im.size == (1280, 180)
 assert im.getchannel('A').getextrema() == ((255,255) if i == 0 else (0,255))
 assert path.read_bytes() == (assets / path.name).read_bytes()
 # La cámara cubre x=0…960; el plano desplazado sigue cubriendo sus bordes.
 for scroll in range(641):
  offset = round(scroll * (0.30, 0.15, 0.05)[i])
  assert offset <= scroll and offset + im.width >= scroll + 320
print('Neotera: tres capas reproducibles y copias idénticas')
