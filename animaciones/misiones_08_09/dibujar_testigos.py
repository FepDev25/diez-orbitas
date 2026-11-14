#!/usr/bin/env python3
"""Ada y Tera: dos celdas 24x40 transparentes, regenerables con Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw

out = Image.new('RGBA', (48, 40))
for world in range(2):
    im = Image.new('RGBA', (24, 40)); d = ImageDraw.Draw(im)
    ink = '#202932'
    skin = '#c59b80' if world == 0 else '#d3a385'
    face_light = '#ecc6a1' if world == 0 else '#f0c69c'
    hair = '#51484a' if world == 0 else '#48353a'
    coat = '#668d88' if world == 0 else '#a56c50'
    light = '#a7beb0' if world == 0 else '#dbab7b'
    shade = '#476e70' if world == 0 else '#795042'
    # Perímetro continuo, zapatos asentados en y39.
    d.polygon([(8,2),(15,2),(18,5),(18,13),(16,15),(19,17),(21,20),
               (22,27),(20,29),(18,28),(18,34),(20,37),(19,39),(12,39),
               (11,32),(10,32),(9,39),(2,39),(2,37),(4,34),(5,28),
               (3,29),(1,27),(2,20),(5,17),(8,15),(6,13),(6,6)],fill=ink)
    # Piernas, suelas y luces; el espacio oscuro las separa.
    d.polygon([(5,28),(10,28),(9,36),(8,37),(3,37)], fill='#485a60')
    d.polygon([(12,28),(17,28),(18,36),(19,37),(13,37)], fill='#354b54')
    d.line((3,38,8,38), fill='#a5a69a'); d.line((13,38,19,38), fill='#9a9e95')
    # Chaqueta, mangas y cinturón en grupos de píxeles.
    d.polygon([(8,16),(11,17),(15,16),(18,18),(19,27),(17,30),(5,30),(4,27),(5,19)], fill=coat)
    d.polygon([(6,18),(8,18),(7,25),(5,27),(3,26)], fill=light)
    d.polygon([(16,17),(18,18),(20,26),(19,27),(17,25)], fill=shade)
    d.polygon([(9,18),(11,20),(15,17),(16,27),(8,27)], fill=shade)
    d.line((8,19,9,25), fill=light); d.line((12,21,15,21), fill=light)
    d.rectangle((5,27,18,28), fill='#a18767' if world == 0 else '#d0a177')
    d.rectangle((11,27,13,28), fill='#ead4a2')
    # Cuello, cabeza sombreada y pelo; rostro orientado hacia Nico.
    d.rectangle((9,14,14,17), fill=skin)
    d.rectangle((8,5,16,13), fill=skin)
    d.line((8,7,8,11), fill=face_light)
    d.line((15,8,16,11), fill='#9a7469')
    d.point((10,9), fill=ink); d.line((9,12,11,12), fill='#9a7469')
    d.polygon([(6,8),(7,4),(9,3),(15,3),(17,5),(17,8),(14,7),(11,6),(8,8)], fill=hair)
    if world == 0:
        # Ada lleva un brazal de servicio y un colgante claro.
        d.rectangle((4,23,6,24), fill='#e1ca8a')
        d.point((11,23), fill='#d9e7d4')
        d.line((8,4,13,4), fill='#81756a')
    else:
        # Tera protege boca y cuello con pañuelo contra la tormenta.
        d.polygon([(7,12),(15,12),(17,15),(15,18),(9,17),(7,15)],fill='#d6b18c')
        d.line((8,13,14,13), fill='#f1d1a5')
        d.rectangle((15,20,17,24), fill='#e0b782')
        d.line((8,4,13,4), fill='#986c58')
    out.alpha_composite(im, (world*24, 0))
out.save(Path(__file__).resolve().parent / 'testigos_v2.png')
