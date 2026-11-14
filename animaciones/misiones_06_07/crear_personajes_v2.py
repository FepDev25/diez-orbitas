"""Atlas original reproducible, siete celdas 32×48, PNG RGBA."""
from pathlib import Path
from PIL import Image, ImageDraw
im = Image.new('RGBA', (224, 48))
d = ImageDraw.Draw(im)
ink = '#202631'
palettes = [('#66515a','#a589a7','#d0b5c5','#e5bd98'), ('#564438','#ae694a','#d89464','#dcb092'), ('#374652','#638997','#a6bfbb','#efbb62'), ('#303c47','#576f7b','#82939a','#cba88e'), ('#343c48','#766c53','#b3a172','#d6ae8f'), ('#3c4549','#5f8783','#95b0a1','#dbb59a'), ('#4d4540','#8e765c','#bba07a','#d9b095')]
for i, (dark, mid, light, skin) in enumerate(palettes):
    o = i * 32
    def poly(points, c): d.polygon([(o+x,y) for x,y in points], fill=c)
    def rect(x1,y1,x2,y2,c): d.rectangle((o+x1,y1,o+x2,y2), fill=c)
    # Separación de piernas y pies hacia la derecha, outline de un píxel.
    poly([(10,34),(21,34),(22,41),(24,42),(25,46),(17,46),(16,40),(14,40),(14,46),(7,46),(7,43),(9,41)], ink)
    rect(10,35,14,41,dark); rect(17,35,21,41,dark)
    rect(8,43,14,45,mid); rect(17,43,24,45,mid)
    rect(9,43,13,43,light); rect(18,43,23,43,light)
    # Torso y brazo escalonados, sombra inferior y luz superior izquierda.
    poly([(10,19),(21,19),(24,21),(26,29),(24,34),(22,34),(23,39),(9,39),(9,34),(6,33),(7,23)], ink)
    poly([(10,20),(20,20),(22,22),(22,35),(21,38),(10,38),(10,34),(7,32),(8,23)], mid)
    rect(10,21,12,31,light); rect(10,35,21,37,dark)
    poly([(21,22),(23,22),(25,30),(23,33),(21,32)],dark)
    rect(22,31,24,33,skin); rect(11,30,20,31,dark)
    # Cabeza lateral con nariz, cabello/casco y ojo orientados a la derecha.
    poly([(11,5),(20,5),(22,7),(22,11),(24,13),(23,15),(22,15),(22,18),(19,20),(11,19),(9,15),(9,8)], ink)
    poly([(11,8),(20,8),(21,10),(21,12),(23,13),(21,15),(21,17),(19,18),(12,18),(10,15),(10,9)], skin)
    rect(11,10,12,15,'#f0d1ae'); rect(19,12,20,13,ink); rect(17,17,20,17,'#a96f67')
    poly([(10,6),(12,4),(20,4),(22,6),(22,10),(20,10),(19,8),(12,9),(10,12)],dark)
    rect(12,5,19,5,light)
    if i == 0: # Sela: pelo gris, abrigo largo y bastón
        rect(11,5,20,7,'#d3c8b7'); rect(9,8,11,16,'#a39998')
        rect(10,32,21,38,mid); rect(26,25,27,45,ink); rect(26,25,26,44,'#c4a47c'); rect(24,24,27,25,'#d9bb89')
    elif i == 1: # Miro: cartera y chaleco
        rect(14,21,18,27,light); rect(14,29,20,31,'#e6c28c')
        rect(23,27,29,36,ink); rect(24,28,28,35,'#d5b47c'); rect(25,30,27,30,dark)
    elif i == 2: # custodio: armadura, visor y núcleo
        rect(10,6,23,19,ink); rect(11,7,22,18,dark); rect(12,9,21,11,'#87cbd5')
        rect(12,9,16,9,'#d4f1e4'); rect(12,22,20,32,dark); rect(14,24,19,29,ink); rect(15,25,18,28,'#f4ce74')
    elif i == 3: # guardia: visera angular y coraza
        poly([(9,6),(11,3),(21,3),(24,7),(24,10),(9,10)], ink); rect(11,5,21,7,mid); rect(18,8,24,9,'#cfb876')
        rect(12,22,20,27,dark); rect(13,23,19,23,light)
    elif i == 4: # Hadrik: gorra y hombreras propias
        poly([(9,5),(11,2),(21,2),(24,6),(24,9),(9,9)], ink); rect(11,4,21,6,mid); rect(16,5,18,5,'#e5cc82')
        rect(7,20,12,23,'#d5bd7d'); rect(20,20,24,23,'#d5bd7d'); rect(14,25,20,26,'#c9b16f')
    elif i == 5: # Lía: pelo largo y copia del archivo
        rect(9,9,11,20,dark); rect(10,8,12,14,light)
        rect(23,26,29,34,ink); rect(24,27,28,33,'#e8d5ad'); rect(25,29,27,29,'#8c8d78')
    else: # operador clandestino: auricular y radio
        rect(9,8,10,15,'#a2c6bd'); rect(9,9,9,13,'#d8ead0')
        rect(4,25,9,32,ink); rect(5,26,8,31,'#6a9ba2'); rect(6,27,7,27,'#e7cb7c')
im.save(Path(__file__).with_name('personajes_v2.png'))
