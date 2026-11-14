"""Verifica reproducción, transparencia y tamaños de los planos atmosféricos."""
from hashlib import sha256
from pathlib import Path
import subprocess
import sys
from PIL import Image
p = Path(__file__).resolve().parent
files = [p / 'plano_lejano_v1.png', p / 'plano_medio_v1.png']
before = [sha256(f.read_bytes()).digest() for f in files]
subprocess.run([sys.executable, str(p / 'crear_planos_v1.py')], check=True)
assert before == [sha256(f.read_bytes()).digest() for f in files]
for path in files:
    im = Image.open(path).convert('RGBA')
    assert im.size == (640, 200)
    assert im.getpixel((0, 0))[3] == 0
    assert im.crop((0, 95, 640, 100)).getbbox() is None
    assert im.crop((0, 195, 640, 200)).getbbox() is None
print('Planos Brevía/Dominio: reproducción y transparencia comprobadas')
