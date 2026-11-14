#!/usr/bin/env python3
"""Arte original reproducible: ejecutar con Python 3 y Pillow."""
from PIL import Image, ImageDraw
from pathlib import Path
import random
P = Path(__file__).parent
random.seed(7302)

def poly(d, pts, fill, outline=None): d.polygon(pts, fill=fill, outline=outline)
def rect(d, xy, fill): d.rectangle(xy, fill=fill)

def background(night):
    # Fondo completo de 1280x180, sin alterar la banda de suelo jugable.
    # Motivos distribuidos de forma determinista, no módulos idénticos.
    im = Image.new('RGBA', (1280, 180)); d = ImageDraw.Draw(im)
    rng = random.Random(405 if night else 204)
    for y in range(160):
        t = y / 159
        if night:
            c = (int(20+19*t), int(26+16*t), int(54+22*t), 255)
        else:
            c = (int(232+10*t), int(166+32*t), int(119+32*t), 255)
        d.line((0,y,1279,y), fill=c)
    if night:
        for _ in range(135):
            x,y = rng.randrange(1280), rng.randrange(70)
            d.point((x,y), fill=rng.choice(['#8d99b5','#bdc4d2','#e0d4bd']))
        d.ellipse((157,8,198,49), fill='#ede1c5')
        d.ellipse((168,3,202,42), fill='#191f3a')
        # Edificios lejanos de altura variada; luces sobrias no compiten con enemigos.
        x = -12
        while x < 1280:
            w = rng.randrange(35,70); h = rng.randrange(24,54); roof = 127-h
            rect(d,(x,roof,x+w,129),'#34354e')
            if rng.random() < .55:
                poly(d,[(x-3,roof),(x+w//2,roof-rng.randrange(8,17)),(x+w+3,roof)],'#34354e')
            for xx in range(x+8,x+w-4,13):
                for yy in range(roof+8,124,15):
                    if rng.random() < .58: rect(d,(xx,yy,xx+3,yy+5),'#8a7884')
            x += w + rng.randrange(6,20)
        # Cubiertas, chimeneas y antenas a distintas distancias.
        for x,w,h in [(0,150,28),(145,185,39),(330,135,23),(470,210,35),(688,150,27),(850,180,42),(1030,140,24),(1170,165,33)]:
            poly(d,[(x,151),(x+w//2,151-h),(x+w,151)],'#292c45')
            d.line((x,151,x+w//2,151-h,x+w,151),fill='#565169',width=2)
            cx=x+w//2+12
            rect(d,(cx,151-h-14,cx+9,151-h+6),'#292c45')
            rect(d,(cx-2,151-h-15,cx+11,151-h-13),'#5e566c')
        for x in (255,735,1090):
            d.line((x,67,x,100),fill='#716781',width=1)
            d.line((x-6,75,x+6,75),fill='#716781',width=1)
    else:
        # Lejos, islas escalonadas y velas contra el mar.
        poly(d,[(0,102),(75,90),(148,96),(215,85),(291,98),(355,89),(433,102),(1280,102),(1280,160),(0,160)],'#9cbab0')
        rect(d,(0,109,1279,159),'#81b1ab')
        for x in (84,405,894,1175):
            poly(d,[(x,124),(x+13,124),(x+4,128)],'#557f81')
            poly(d,[(x+4,123),(x+4,110),(x+13,122)],'#f5dfb7')
        for y in (115,127,139,151):
            for x in range((y*9)%46,1280,61): rect(d,(x,y,x+21,y),'#b6d7c2')
        # Conjunto arquitectónico variado: pórticos, torre, ruinas y estandartes.
        for x,w,h,cols in [(0,135,45,4),(175,180,56,5),(425,122,38,3),(585,180,50,5),(825,145,43,4),(1035,190,57,5)]:
            y=118-h
            rect(d,(x+8,y+12,x+w-8,119),'#bc8c79')
            poly(d,[(x,y+13),(x+w//2,y-5),(x+w,y+13)],'#a96e5e')
            poly(d,[(x+12,y+11),(x+w//2,y),(x+w-12,y+11)],'#e9c69f')
            rect(d,(x+4,y+12,x+w-4,y+15),'#f6dbb1')
            for j in range(cols):
                cx=x+16+j*(w-32)//max(1,cols-1)
                rect(d,(cx,y+17,cx+7,117),'#ead5b4')
                rect(d,(cx+1,y+18,cx+2,116),'#fff0d0')
                rect(d,(cx-2,y+16,cx+9,y+18),'#b97d68')
            rect(d,(x+5,117,x+w-5,119),'#d5aa8b')
        # A few foreground pennants identify places without hiding the playfield.
        for x in (360,806,1240):
            rect(d,(x,74,x+1,119),'#977562')
            poly(d,[(x+2,76),(x+15,79),(x+11,89),(x+2,87)],'#c66c5b')
            rect(d,(x+3,77,x+10,78),'#f3bf85')
    base='#423d51' if night else '#b58f78'; top='#a7a0a7' if night else '#f2e1c4'
    rect(d,(0,160,1279,179),base); rect(d,(0,160,1279,163),top)
    for x in range(0,1280,32):
        rect(d,(x,165,x+30,165),'#27283d' if night else '#82695d')
        rect(d,(x+15,166,x+15,179),'#353244' if night else '#947565')
        rect(d,(x+2,166,x+9,166),'#716779' if night else '#d7bca1')
    im.save(P/('fondo_nocturna.png' if night else 'fondo_heliade.png'))

def character(name, kind):
    # Lienzo/anclaje histórico intacto: 48x56, pies en y=55.
    im = Image.new('RGBA', (48,56)); d = ImageDraw.Draw(im)
    o = '#252633'
    if kind == 'automata':
        # Máquina compacta: máscara, hombros articulados y patas de metal.
        poly(d,[(17,9),(30,9),(34,13),(34,20),(38,23),(40,40),(36,43),(37,53),(32,55),(26,55),(24,47),(22,55),(15,55),(11,52),(12,43),(8,40),(10,24),(14,21),(14,13)],o)
        rect(d,(17,12,30,20),'#9e7257'); rect(d,(18,13,29,15),'#dfb87d')
        rect(d,(18,17,29,19),'#405c60'); rect(d,(20,17,27,18),'#8bd9c6')
        poly(d,[(15,22),(32,22),(35,28),(33,40),(15,40),(13,28)],'#b37b56')
        rect(d,(16,25,31,26),'#efca86'); rect(d,(18,29,29,35),'#d3a66d')
        rect(d,(20,30,27,31),'#f2d294');rect(d,(21,33,26,34),'#51787a')
        poly(d,[(12,25),(9,28),(9,38),(13,40),(16,36),(15,27)],'#8c664f')
        poly(d,[(33,26),(37,28),(39,38),(36,40),(32,36)],'#8c664f')
        rect(d,(14,42,21,50),'#806050'); rect(d,(27,42,34,50),'#806050')
        rect(d,(13,51,21,53),'#ba9069'); rect(d,(27,51,35,53),'#ba9069')
        rect(d,(13,28,14,32),'#f0c787'); rect(d,(34,29,35,32),'#d2ab79')
    else:
        skin, shade, light = ('#d7a98e','#a8786b','#f3cfab')
        hair = '#453746'
        if kind in ('rhel','esbirro','vespera'):
            skin,shade,light = ('#c7b9bb','#8c8191','#ead7ce')
        if kind == 'talos': skin,shade,light = ('#d4a17d','#996b58','#f1cc9f')
        if kind == 'rhel': hair = '#56616b'
        if kind == 'talos': hair = '#64483e'
        if kind in ('vespera','esbirro'): hair = '#332a3b'
        # Common connected silhouette, with separated arms, coat and shoes.
        poly(d,[(18,7),(21,5),(28,5),(31,8),(31,18),(29,20),(33,22),(36,25),(38,38),(36,41),(33,40),(34,49),(37,53),(36,55),(27,55),(25,46),(23,46),(21,55),(12,55),(11,53),(14,49),(15,40),(12,41),(10,39),(12,26),(15,23),(19,20),(17,17),(17,10)],o)
        # Legs stay anchored, divided by the dark silhouette.
        rect(d,(15,43,21,51),'#504653'); rect(d,(27,43,32,51),'#504653')
        rect(d,(13,52,21,53),'#80675e'); rect(d,(27,52,35,53),'#80675e')
        if kind == 'nerea':
            # Pale linen mantle over a teal utility garment.
            poly(d,[(17,22),(21,21),(25,23),(30,21),(33,25),(32,44),(16,44),(15,26)],'#b9c8b5')
            poly(d,[(19,22),(23,25),(28,22),(29,41),(19,41)],'#4f8f8d')
            poly(d,[(16,23),(20,23),(18,35),(15,39),(13,38)],'#e4d9c3')
            poly(d,[(30,22),(33,24),(36,37),(34,39),(31,34)],'#d9cfba')
            rect(d,(19,26,20,35),'#9cc6b2');rect(d,(16,39,32,41),'#a47c57')
            rect(d,(23,39,26,41),'#edd39c');rect(d,(27,32,29,35),'#315e64')
        elif kind in ('rhel','talos'):
            poly(d,[(17,22),(21,21),(25,23),(29,21),(33,24),(33,43),(15,43),(15,25)],'#667d80')
            poly(d,[(19,23),(23,25),(28,22),(30,39),(18,39)],'#354f5a')
            poly(d,[(16,24),(19,24),(17,37),(14,39),(12,38)],'#98aaa2')
            poly(d,[(30,23),(33,24),(36,37),(34,39),(31,35)],'#839995')
            rect(d,(19,27,28,28),'#b5c4b0');rect(d,(17,39,32,41),'#ae8a61')
            rect(d,(23,39,26,41),'#ebcf96');rect(d,(26,31,29,34),'#88b6a8')
        else:
            # Long coat, asymmetric shoulder and small collar for Véspera.
            cloak = '#722f50' if kind == 'vespera' else '#465369'
            mid = '#a25069' if kind == 'vespera' else '#69788c'
            poly(d,[(17,21),(22,21),(25,23),(30,21),(34,24),(37,45),(40,53),(30,53),(25,47),(22,53),(9,53),(13,44),(14,25)],cloak)
            poly(d,[(18,23),(23,25),(28,22),(30,38),(25,47),(19,42)],mid)
            poly(d,[(15,24),(19,24),(17,36),(13,39),(11,38)],'#695166' if kind == 'vespera' else '#8490a0')
            poly(d,[(30,23),(33,24),(36,37),(34,39),(31,35)],mid)
            rect(d,(16,39,32,41),'#c19a6e'); rect(d,(23,39,26,41),'#e9ce9b')
            rect(d,(20,28,21,35),'#cc8490' if kind == 'vespera' else '#a5b4ba')
        # Face is smaller than the former square head and shaded in clusters.
        rect(d,(19,9,29,18),skin); rect(d,(19,10,20,15),light)
        rect(d,(28,12,29,16),shade); rect(d,(24,13,25,13),o)
        rect(d,(25,17,27,17),shade)
        poly(d,[(18,11),(18,8),(21,6),(28,6),(30,8),(30,11),(27,9),(23,10),(20,9),(19,12)],hair)
        if kind == 'vespera':
            rect(d,(17,10,18,20),hair); rect(d,(29,10,31,20),hair)
            rect(d,(22,6,27,6),'#bf8e72')
        elif kind == 'nerea':
            rect(d,(18,10,18,17),hair); rect(d,(28,8,30,10),'#796050')
        elif kind == 'rhel':
            rect(d,(19,7,28,8),'#84939a')
        elif kind == 'talos':
            rect(d,(20,6,28,7),'#b99362')
    im.save(P/(name+'.png'))

def boss():
    im=Image.new('RGBA',(96,72));d=ImageDraw.Draw(im);o='#312b3c'
    # A copper colossus with visibly jointed limbs, bright articulation and small Talos on top.
    poly(d,[(24,26),(14,30),(8,49),(14,54),(23,39),(24,57),(18,69),(34,69),(39,52),(55,52),(61,69),(78,69),(70,55),(71,39),(80,54),(87,49),(81,30),(71,25),(62,16),(33,16)],o)
    poly(d,[(27,27),(17,32),(11,47),(15,49),(25,35),(28,56),(22,66),(31,66),(37,48),(58,48),(64,66),(73,66),(67,55),(68,35),(81,49),(84,47),(77,32),(67,27),(60,19),(35,19)],'#aa7257')
    rect(d,(32,26,63,45),'#ce9d6d');rect(d,(35,28,60,31),'#f0d099')
    for x,y in [(25,32),(67,32),(37,48),(58,48)]:
        d.ellipse((x-4,y-4,x+4,y+4),fill='#4b4b53');d.ellipse((x-2,y-2,x+2,y+2),fill='#7fe0cc')
    rect(d,(36,17,59,22),'#edc987');rect(d,(40,9,55,17),o);rect(d,(42,10,53,15),'#8ed7c9')
    rect(d,(44,1,52,8),o);rect(d,(45,2,51,7),'#d9b395')
    im.save(P/'coloso.png')

background(False); background(True)
for name in ('nerea','rhel','vespera','automata','talos','esbirro'): character(name,name)
boss()
