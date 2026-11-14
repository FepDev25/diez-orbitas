"""Propuesta de exoesqueleto para Vox. Conserva el sprite base y el anclaje.
Genera un atlas RGBA de 4 cuadros sin alterar los recursos originales.
"""
from pathlib import Path
from PIL import Image, ImageDraw

root = Path(__file__).resolve().parents[3]
base = Image.open(root / 'animaciones/assets/cineria_neotera/personajes_v0.png').convert('RGBA').crop((160, 0, 192, 48))
atlas = Image.new('RGBA', (128, 48))
for frame in range(4):
    image = base.copy()
    d = ImageDraw.Draw(image)
    # Blindaje articulado, pies y rostro del sprite base intactos.
    d.polygon([(1, 17), (6, 14), (9, 17), (8, 30), (5, 34), (1, 30)], fill='#284752', outline='#182b37')
    d.polygon([(23, 17), (26, 14), (30, 17), (30, 30), (26, 34), (23, 30)], fill='#284752', outline='#182b37')
    d.line([(3, 18), (6, 17), (6, 27)], fill='#7db4ae')
    d.line([(25, 17), (28, 18), (28, 27)], fill='#7db4ae')
    d.rectangle((10, 22, 21, 33), fill='#345765', outline='#182b37')
    d.line([(11, 23), (20, 23)], fill='#86beb2')
    d.rectangle((14, 26, 17, 29), fill=('#edc66d' if frame in (1, 2) else '#759f9d'))
    d.line([(11, 36), (12, 39)], fill='#86beb2')
    d.line([(20, 36), (19, 39)], fill='#86beb2')
    atlas.alpha_composite(image, (frame * 32, 0))
atlas.save(root / 'animaciones/assets/cineria_neotera/vox_exoesqueleto.png')
