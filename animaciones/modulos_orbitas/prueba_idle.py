#!/usr/bin/env python3
"""Comprueba anclajes, variedad y reproducción idéntica de los ciclos."""
from pathlib import Path
from hashlib import sha256
import subprocess
import sys
from PIL import Image

p = Path(__file__).resolve().parent
names = ('nerea', 'rhel', 'automata', 'esbirro')
paths = [p / (name + '_idle_v1.png') for name in names]
before = [sha256(path.read_bytes()).digest() for path in paths]
subprocess.run([sys.executable, str(p / 'dibujar_idle.py')], check=True)
assert before == [sha256(path.read_bytes()).digest() for path in paths]
for path in paths:
    sheet = Image.open(path).convert('RGBA')
    assert sheet.size == (192, 56)
    frames = [sheet.crop((i*48, 0, (i+1)*48, 56)) for i in range(4)]
    assert frames[0].tobytes() != frames[1].tobytes()
    assert frames[0].tobytes() == frames[3].tobytes()
    assert len({frame.crop((0,42,48,56)).tobytes() for frame in frames}) == 1
print('Idle: 4 ciclos reproducibles, poses distintas y pies fijos')
