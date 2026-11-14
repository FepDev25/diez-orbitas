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
    im = Image.new('RGBA', (1280, 180)); d = ImageDraw.Draw(im)
    sky = '#171b38' if night else '#edba82'
    d.rectangle((0,0,1280,179), fill=sky)
    for y in range(0,90,6):
        c = (29+y//7,32+y//8,64+y//5,255) if night else (234,174+y//3,119+y//2,255)
        d.rectangle((0,y,1279,y+5),fill=c)
    if night:
        for _ in range(110):
            x,y=random.randrange(1280),random.randrange(65)
            d.point((x,y),fill='#a9b5d2')
        d.ellipse((160,8,201,49),fill='#e7dfc5'); d.ellipse((170,4,205,44),fill=sky)
        for x in range(-50,1320,90):
            h=30+(x//90%3)*11; col='#292943'
            poly(d,[(x,120),(x,120-h),(x+30,120-h),(x+38,120-h-13),(x+46,120-h),(x+76,120-h),(x+76,120)],col)
            for xx in range(x+8,x+70,16):
                for yy in range(125-h,115,19):
                    rect(d,(xx,yy,xx+5,yy+8),'#735f70');rect(d,(xx+1,yy+1,xx+4,yy+7),'#d5ab76')
        for x in range(0,1280,160):
            poly(d,[(x,145),(x+80,95),(x+160,145)],'#39344c')
            poly(d,[(x+25,145),(x+80,112),(x+135,145)],'#24273d')
    else:
        rect(d,(0,94,1279,159),'#84b9b3')
        for y in (103,116,134,148):
            for x in range((y*9)%50,1280,54): rect(d,(x,y,x+25,y+1),'#bce0ce')
        for x in range(-70,1320,200):
            poly(d,[(x,115),(x+32,75),(x+150,75),(x+183,115)],'#cf9678')
            rect(d,(x+30,75,x+150,79),'#f2d5ac')
            for xx in range(x+38,x+150,25):
                rect(d,(xx,80,xx+10,120),'#e8d5b4');rect(d,(xx+1,80,xx+2,119),'#fff0ce')
                rect(d,(xx-2,78,xx+12,81),'#c38f70')
            poly(d,[(x+20,75),(x+90,44),(x+160,75)],'#b97963')
            poly(d,[(x+35,73),(x+90,52),(x+145,73)],'#f0d2ac')
    # Walkable ground and masonry, with chipped highlights.
    base='#423d51' if night else '#b58f78'; top='#a7a0a7' if night else '#f2e1c4'
    rect(d,(0,160,1279,179),base);rect(d,(0,160,1279,163),top)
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
