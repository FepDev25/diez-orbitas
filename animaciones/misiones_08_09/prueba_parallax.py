#!/usr/bin/env python3
from pathlib import Path
from hashlib import sha256
import subprocess
import sys
from PIL import Image
p = Path(__file__).resolve().parent
paths = [p / ('parallax_' + layer + '_v1.png') for layer in ('lejos', 'medio')]
hashes = [sha256(path.read_bytes()).digest() for path in paths]
subprocess.run([sys.executable, str(p / 'dibujar_parallax.py')], check=True)
assert hashes == [sha256(path.read_bytes()).digest() for path in paths]
for path in paths:
    im = Image.open(path).convert('RGBA')
    assert im.size == (640, 220)
    for y in (0, 110):
        alpha = im.crop((0, y, 640, y + 110)).getchannel('A')
        assert alpha.getbbox() and alpha.crop((0, 100, 640, 110)).getbbox() is None
        assert alpha.getextrema()[1] <= 65
print('Planos: exportación reproducible, 2 mundos y banda baja transparente')
