"""Comprueba tamaño, transparencia y reproducción exacta de los fondos V2."""
from pathlib import Path
from PIL import Image
import hashlib
import subprocess
import sys
p = Path(__file__).parent
names = [p / f'paisaje_{world}_v2.png' for world in ('brevia', 'dominio')]
before = [hashlib.sha256(f.read_bytes()).digest() for f in names]
subprocess.run([sys.executable, str(p / 'crear_paisajes_v2.py')], check=True)
assert before == [hashlib.sha256(f.read_bytes()).digest() for f in names]
for world, target in zip(('brevia', 'dominio'), names):
    original = Image.open(p / f'paisaje_{world}.png').convert('RGBA')
    result = Image.open(target).convert('RGBA')
    assert original.size == result.size == (960, 180)
    assert original.getchannel('A').tobytes() == result.getchannel('A').tobytes()
print('Fondos V2: reproducción, dimensiones y alfa comprobados')
