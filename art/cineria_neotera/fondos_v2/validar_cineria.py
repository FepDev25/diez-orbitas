"""Comprueba reproducción, transparencias y copias del fondo de Cineria."""
from pathlib import Path
from PIL import Image
import hashlib
import subprocess
import sys
p = Path(__file__).parent
root = p.parents[2]
assets = root / 'animaciones/assets/cineria_neotera/fondos_v2'
paths = [p / f'cineria_{name}_v2.png' for name in ('cielo', 'ruinas', 'detalle')]
def hashes(): return [hashlib.sha256(f.read_bytes()).digest() for f in paths]
before = hashes()
subprocess.run([sys.executable, str(p / 'generar_cineria.py')], check=True)
assert hashes() == before
for i, path in enumerate(paths):
 im = Image.open(path).convert('RGBA')
 assert im.size == (1280, 180)
 assert im.getchannel('A').getextrema() == ((255,255) if i == 0 else (0,255))
 assert path.read_bytes() == (assets / path.name).read_bytes()
print('Cineria: tres capas reproducibles y copias idénticas')
