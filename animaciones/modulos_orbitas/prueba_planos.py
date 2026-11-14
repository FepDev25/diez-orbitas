#!/usr/bin/env python3
from pathlib import Path
from hashlib import sha256
import subprocess
import sys
from PIL import Image
p = Path(__file__).resolve().parent
paths = [p / ('plano_' + name + '_v1.png') for name in ('lejos', 'medio')]
hashes = [sha256(path.read_bytes()).digest() for path in paths]
subprocess.run([sys.executable, str(p / 'dibujar_planos.py')], check=True)
assert hashes == [sha256(path.read_bytes()).digest() for path in paths]
for path in paths:
    image = Image.open(path).convert('RGBA')
    assert image.size == (640, 200)
    for y in (0, 100):
        alpha = image.crop((0, y, 640, y + 100)).getchannel('A')
        assert alpha.getbbox() is not None and alpha.getextrema()[1] <= 85
print('Planos: exportación reproducible, dimensiones, alfa y ambos mundos')
