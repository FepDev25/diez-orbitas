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
    im=Image.new('RGBA',(48,56)); d=ImageDraw.Draw(im)
    o='#242033'; skin='#e4b49a'; shade='#b67c72'; light='#f6d4af'
    if kind=='nerea':
        poly(d,[(15,19),(12,25),(13,48),(8,54),(38,54),(32,46),(34,24),(28,19)],o)
        poly(d,[(17,21),(14,47),(12,52),(34,52),(30,44),(31,22)],'#e4ded0')
        poly(d,[(17,24),(19,42),(27,48),(30,24)],'#65a49f');rect(d,(15,40,32,42),'#c1975a')
        hair='#433544'
    elif kind in ('rhel', 'talos'):
        poly(d,[(15,19),(10,25),(12,47),(10,54),(38,54),(35,25),(29,19)],o)
        poly(d,[(16,21),(13,50),(34,50),(31,21)],'#9db4b0')
        poly(d,[(19,22),(20,48),(27,48),(29,22)],'#344955');rect(d,(14,36,33,38),'#c5a16c')
        hair='#4e5964'; skin='#b9bec0';shade='#858e9d';light='#e1dfd7'
        if kind == 'talos':
            hair='#60483c'; skin='#d5a27d'; shade='#9f6d56'; light='#f1d1a1'
    elif kind in ('vespera', 'esbirro'):
        poly(d,[(15,18),(8,25),(6,49),(3,53),(42,53),(37,27),(30,18)],o)
        poly(d,[(15,21),(10,46),(7,51),(38,51),(33,23),(29,20)],'#682d51')
        poly(d,[(19,20),(15,40),(25,51),(30,22)],'#a24e6e')
        rect(d,(15,33,32,35),'#d5b070');hair='#312638';skin='#c9bdc7';shade='#8c8196';light='#ece0d6'
        if kind == 'esbirro':
            poly(d,[(15,21),(10,46),(7,51),(38,51),(33,23),(29,20)],'#46526a')
            poly(d,[(19,20),(15,40),(25,51),(30,22)],'#637087')
            rect(d,(15,33,32,35),'#9a8a86')
    else:
        poly(d,[(14,21),(8,25),(7,49),(12,51),(13,55),(21,55),(23,43),(27,55),(36,55),(37,50),(41,48),(39,25),(31,21)],o)
        poly(d,[(14,23),(10,27),(11,45),(16,48),(18,52),(21,51),(22,37),(27,37),(29,52),(34,52),(33,46),(38,44),(36,27),(31,23)],'#a96f4d')
        rect(d,(15,25,33,36),'#d4ac68');rect(d,(17,27,30,29),'#f2d39b')
        rect(d,(12,39,19,48),'#70504d');rect(d,(29,39,36,48),'#70504d')
        hair='#8d5d48';skin='#ab8669';shade='#72584f';light='#efd297'
    # outlined head, hair and single-pixel features
    rect(d,(17,5,30,21),o);rect(d,(18,7,29,19),skin)
    poly(d,[(17,8),(17,5),(20,3),(28,3),(31,7),(31,10),(27,8),(23,9),(19,8)],hair)
    rect(d,(19,10,20,15),light);rect(d,(28,12,29,16),shade);rect(d,(25,12,26,12),o);rect(d,(25,17,28,17),shade)
    if kind=='automata':
        rect(d,(16,5,31,11),'#b77c50');rect(d,(18,8,29,10),'#e8cc7e');rect(d,(22,11,28,13),'#69d6ce')
    if kind=='vespera': rect(d,(17,4,19,21),hair);rect(d,(29,5,32,23),hair)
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
