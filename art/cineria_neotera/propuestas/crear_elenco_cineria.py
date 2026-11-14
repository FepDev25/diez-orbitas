"""Propuesta original del elenco de Cineria, 3 filas × 4 cuadros 32×48.
La primera fila es la mensajera, la segunda mercenarios y la tercera Caldor.
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUTPUT = Path(__file__).resolve().parents[3] / 'animaciones/assets/cineria_neotera/elenco_cineria_v1.png'
INK = '#282832'

def sprite(role, frame):
    im = Image.new('RGBA', (32, 48)); d = ImageDraw.Draw(im)
    cloth, light, dark, hair, skin = [
        ('#91665c', '#bd8972', '#67484a', '#523d3c', '#d5ab8d'),
        ('#65616a', '#98919a', '#45434e', '#4b4247', '#cba58d'),
        ('#504d5b', '#827784', '#333541', '#50443f', '#cca68d'),
    ][role]
    # Botas ancladas, piernas independientes y pequeños reflejos.
    d.polygon([(10,33),(15,33),(15,44),(14,47),(7,47),(7,44)], fill=dark, outline=INK)
    d.polygon([(18,33),(23,33),(24,44),(23,47),(17,47),(17,44)], fill=dark, outline=INK)
    d.line([(8,45),(13,45)], fill=light); d.line([(18,45),(22,45)], fill=light)
    d.polygon([(10,17),(20,17),(23,20),(24,35),(21,40),(17,39),(16,37),(14,39),(9,38),(8,25)],fill=cloth,outline=INK)
    d.polygon([(11,20),(16,19),(15,35),(11,36)],fill=light)
    d.line([(20,22),(21,35)],fill=dark)
    d.line([(10,32),(22,32)],fill=INK)
    d.rectangle((15,31,17,33),fill='#d8b884')
    # Brazos y manos permanecen conectados; gesto de dos píxeles.
    lift=1 if frame in (1,2) else 0
    d.polygon([(10,20),(7,21),(5,29),(6,34),(9,34),(12,27)],fill=cloth,outline=INK)
    d.polygon([(21,20),(24,21),(27,29-lift),(26,33-lift),(23,33-lift),(20,27)],fill=cloth,outline=INK)
    d.line([(7,23),(6,29)],fill=light)
    d.rectangle((7,32,9,34),fill=skin)
    d.rectangle((24,31-lift,26,33-lift),fill=skin)
    # Silueta de cabeza, pelo y facciones de 1px.
    d.polygon([(10,7),(12,4),(19,4),(22,7),(22,14),(20,18),(13,18),(10,15)],fill=skin,outline=INK)
    d.polygon([(10,8),(10,5),(13,3),(19,3),(22,6),(22,9),(19,8),(16,7),(11,10)],fill=hair,outline=INK)
    d.line([(12,6),(17,5)],fill=light)
    d.point((13,11),fill=INK);d.point((19,11),fill=INK)
    d.line((16,14,18,14),fill='#8e665f')
    if role == 0:
        # Correa y cartera de mensajera.
        d.line([(10,20),(20,30)],fill='#e3bf8e',width=2)
        d.rectangle((18,28,23,34),fill='#644947',outline=INK)
        d.line((19,29,22,29),fill='#deb184')
        d.polygon([(9,7),(11,4),(13,7),(12,15),(9,17)],fill=hair,outline=INK)
    elif role == 1:
        # Hombreras y brazal, silueta de contratista.
        d.polygon([(6,19),(11,18),(12,21),(10,24),(6,23)],fill=light,outline=INK)
        d.polygon([(21,18),(25,19),(26,23),(22,24)],fill=light,outline=INK)
        d.line((11,26,20,26),fill='#c2adb0')
        d.rectangle((4,28,8,31),fill=dark,outline=INK)
    else:
        # Capa y coraza gastada; tres marcas no son su insignia.
        d.polygon([(9,19),(6,22),(6,39),(10,41),(12,35),(12,22)],fill=dark,outline=INK)
        d.line((8,24,8,37),fill='#a39392')
        d.polygon([(12,19),(20,19),(22,23),(20,30),(13,30),(11,23)],fill=cloth,outline=INK)
        d.line((13,21,19,21),fill='#bdb0aa')
        d.line((13,26,19,26),fill='#9c8e90')
    return im

if __name__ == '__main__':
    atlas=Image.new('RGBA',(128,144))
    for role in range(3):
        for frame in range(4): atlas.alpha_composite(sprite(role,frame),(frame*32,role*48))
    atlas.save(OUTPUT)
