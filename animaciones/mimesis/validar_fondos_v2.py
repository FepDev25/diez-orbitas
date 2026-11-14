"""Reproducción exacta, capas RGBA y suelo original sin cambios."""
from pathlib import Path
from PIL import Image
import hashlib
import subprocess
import sys
p = Path(__file__).parent
files = [p / f'{zone}_{suffix}_v2.png' for zone in ('sendero','ruinas','santuario') for suffix in ('detalle','brillos')]
files += [p / f'{zone}_v2.png' for zone in ('sendero','ruinas','santuario')]
def hashes(): return [hashlib.sha256(path.read_bytes()).digest() for path in files]
before = hashes()
subprocess.run([sys.executable, str(p / 'crear_fondos_v2.py')], check=True)
assert hashes() == before
for zone in ('sendero','ruinas','santuario'):
    base = Image.open(p / f'{zone}.png').convert('RGBA')
    result = Image.open(p / f'{zone}_v2.png').convert('RGBA')
    assert base.size == result.size == (320,180)
    assert base.crop((0,144,320,180)).tobytes() == result.crop((0,144,320,180)).tobytes()
    for suffix in ('detalle','brillos'):
        layer = Image.open(p / f'{zone}_{suffix}_v2.png').convert('RGBA')
        assert layer.size == (320,180) and layer.getchannel('A').getextrema() == (0,255)
print('Fondos Mímesis: reproducción, capas, tamaño y suelo comprobados')
