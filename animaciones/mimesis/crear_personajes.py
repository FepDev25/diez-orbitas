"""Dos ciclos originales a 32×48; fuente reproducible con Pillow.

Capas lógicas editables en funciones separadas. Los pies no cambian de posición.
Ejecutar desde cualquier carpeta: python3 animaciones/mimesis/crear_personajes.py
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT = Path(__file__).resolve().parent
O = '#182c37'

def base_pies(d, color, luz):
    d.polygon([(9, 39), (15, 39), (15, 45), (13, 47), (7, 47), (7, 45)], fill=color, outline=O)
    d.polygon([(18, 39), (23, 39), (24, 45), (23, 47), (17, 47), (17, 45)], fill=color, outline=O)
    d.line([(9, 45), (13, 45)], fill=luz)
    d.line([(19, 45), (22, 45)], fill=luz)

def iril(f):
    im = Image.new('RGBA', (32, 48)); d = ImageDraw.Draw(im)
    base_pies(d, '#35555c', '#779a96')
    # Túnica de archivero, tela superpuesta y colgante de memoria.
    d.polygon([(12,17),(20,17),(23,20),(25,29),(24,44),(19,44),(16,41),(13,44),(8,44),(8,30),(10,21)], fill='#638d87', outline=O)
    d.polygon([(12,22),(16,20),(19,23),(21,40),(17,42),(13,40)], fill='#afd1b6', outline='#426967')
    d.line([(12,25),(11,38)], fill='#d1e4ca')
    d.line([(21,27),(22,39)], fill='#3b6667')
    # Brazos separados del cuerpo; pequeño gesto de respiración, pies inmóviles.
    d.polygon([(10,20),(7,22),(5,30),(7,34),(10,33),(12,26)], fill='#7da69a', outline=O)
    d.polygon([(21,20),(24,22),(27,30-f//2),(25,33-f//2),(22,30),(20,25)], fill='#7da69a', outline=O)
    d.rectangle((14, 23, 18, 26), fill='#375d64', outline=O)
    d.point((16,24), fill='#e6e8ba' if f in (1,2) else '#9fc8b2')
    # Cabeza y crestas, sin rasgos humanos reciclados.
    d.polygon([(10,8),(11,4),(15,2),(20,3),(22,7),(21,14),(19,18),(13,18),(10,14)], fill='#9ec8af', outline=O)
    d.polygon([(11,7),(13,4),(18,4),(20,6),(18,8),(12,9)], fill='#c1dec1')
    d.line([(11,11),(13,11)], fill='#203e47')
    d.line([(18,11),(20,11)], fill='#203e47')
    d.point((13,10), fill='#e5eecf'); d.point((19,10), fill='#e5eecf')
    d.line([(15,13),(16,15),(18,14)], fill='#5a8982')
    return im

def veyr(f):
    im = Image.new('RGBA', (32, 48)); d = ImageDraw.Draw(im)
    base_pies(d, '#34374c', '#72728a')
    # Capa asimétrica y banda distintiva; paleta vinculada a los registros.
    d.polygon([(11,17),(20,17),(24,21),(27,35),(24,44),(19,42),(15,44),(7,43),(6,34),(9,21)], fill='#424653', outline=O)
    d.polygon([(12,20),(19,20),(21,38),(17,42),(11,39)], fill='#685d6a', outline='#343b49')
    d.line([(10,23),(9,35)], fill='#a69698')
    d.polygon([(8,22),(5,28),(5,34),(8,35),(11,29),(12,24)], fill='#596577', outline=O)
    d.polygon([(22,21),(25,24),(27,30-f//2),(24,32-f//2),(21,27),(19,24)], fill='#596577', outline=O)
    # La marca de tres cortes no representa a toda su especie.
    for x in (14,16,18):
        d.line([(x,26),(x-1,29)], fill='#d1ad93' if f in (1,2) else '#a67d79')
    d.polygon([(9,8),(10,4),(14,2),(20,3),(23,7),(22,14),(19,18),(12,17),(9,14)], fill='#607b7e', outline=O)
    d.polygon([(11,7),(13,4),(18,4),(21,7),(19,9),(12,9)], fill='#8eaaa2')
    d.line([(11,11),(14,11)], fill='#d8b2a5')
    d.line([(18,11),(21,11)], fill='#d8b2a5')
    d.line([(14,14),(17,15),(19,14)], fill='#2c4851')
    d.line([(10,9),(12,9)], fill='#c5d2bd')
    return im

def guardar(nombre, funcion):
    sheet = Image.new('RGBA', (128, 48))
    for f in range(4): sheet.alpha_composite(funcion(f), (32*f, 0))
    sheet.save(OUT / (nombre + '_idle.png'))

if __name__ == '__main__':
    guardar('iril', iril)
    guardar('veyr', veyr)
