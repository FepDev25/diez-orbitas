"""Comprobaciones de export y reproducibilidad, sin tocar Pixelorama."""
from pathlib import Path
from hashlib import sha256
import subprocess
import sys
from PIL import Image

p = Path(__file__).resolve().parent
archivos = [p / 'enemigos_v2.png', p / 'jefes_v2.png', p / 'fondos_v2.png']
original = {f: sha256(f.read_bytes()).hexdigest() for f in archivos}
for script in ('dibujar_personajes_v2.py', 'dibujar_fondos_v2.py'):
    subprocess.run([sys.executable, str(p / script)], check=True)
assert all(sha256(f.read_bytes()).hexdigest() == original[f] for f in archivos), 'Export no reproducible'
for archivo, tam, celda in [(archivos[0], (320, 80), (40, 40)), (archivos[1], (640, 96), (80, 48))]:
    im = Image.open(archivo).convert('RGBA')
    assert im.size == tam
    for fila in range(2):
        cuadros = [im.crop((i * celda[0], fila * celda[1], (i+1) * celda[0], (fila+1) * celda[1])) for i in range(8)]
        assert all(c.getpixel((0, 0))[3] == 0 and c.getbbox() for c in cuadros)
        assert len({sha256(c.tobytes()).digest() for c in cuadros}) >= 5, (archivo, fila)
assert Image.open(archivos[2]).size == (960, 320)
print('Arte V2: export reproducible, tamaños, transparencia y variedad de poses OK')
