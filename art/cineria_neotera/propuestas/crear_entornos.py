"""Fondos originales 320×180 para el prototipo; no modifica fuentes Pixelorama."""
from pathlib import Path
import random
from PIL import Image, ImageDraw

out = Path(__file__).resolve().parents[3] / 'animaciones/assets/cineria_neotera'
W,H = 320,180

def cineria():
    rng=random.Random(407)
    im=Image.new('RGBA',(W,H),'#292833'); d=ImageDraw.Draw(im)
    d.rectangle((0,42,W,89), fill='#3c3039')
    d.polygon([(0,91),(22,72),(43,82),(71,57),(96,79),(120,62),(147,79),(177,51),(204,75),(236,59),(267,78),(295,66),(320,91),(320,160),(0,160)],fill='#514049')
    d.polygon([(0,112),(31,90),(55,103),(82,80),(115,105),(145,85),(174,104),(203,84),(233,102),(262,83),(291,100),(320,112),(320,160),(0,160)],fill='#674b4d')
    d.line([(0,112),(31,90),(55,103),(82,80),(115,105),(145,85),(174,104),(203,84),(233,102),(262,83),(291,100),(320,112)],fill='#9a6f65')
    for x,w,h in [(8,34,60),(57,27,47),(103,39,69),(162,29,50),(206,36,64),(263,38,52)]:
        y=151-h
        d.polygon([(x,151),(x,y+7),(x+5,y+7),(x+5,y),(x+w-4,y),(x+w-4,y+7),(x+w,y+7),(x+w,151)],fill='#3b3339')
        d.line([(x+2,y+8),(x+w-3,y+8)],fill='#80615c')
        for xx in range(x+7,x+w-4,11):
            d.rectangle((xx,y+17,xx+3,y+23),fill='#bd806c')
            d.line((xx+1,y+18,xx+1,y+21),fill='#ebbd8e')
        d.line((x+2,147,x+w-2,147),fill='#755754')
        d.line([(x+3,y+29),(x+6,y+32),(x+4,y+35),(x+9,y+39)],fill='#a27b6c')
        d.line((x+3,y+11,x+3,y+26),fill='#ab8170')
    for x in [43, 94, 149, 195, 250, 307]:
        d.polygon([(x-7,151),(x-4,146),(x,149),(x+4,145),(x+8,151)],fill='#4a393d')
        d.line((x-3,149,x,148),fill='#a07465')
    for x in [0,79,151,239,319]:
        d.line((x,128,x+14,128),fill='#9b7064'); d.line((x+6,125,x+6,131),fill='#4a3a3d')
    for _ in range(120):
        x=rng.randrange(W); y=rng.randrange(6,138)
        d.point((x,y),fill=rng.choice(['#96716a','#b78a75','#6b5355']))
    return im

def neotera():
    rng=random.Random(509)
    im=Image.new('RGBA',(W,H),'#142a3b');d=ImageDraw.Draw(im)
    for y,c in [(38,'#183446'),(75,'#1b3a4a'),(110,'#204654')]: d.rectangle((0,y,W,159),fill=c)
    for x in range(0,W,40):
        h=rng.randrange(40,80); y=145-h
        d.rectangle((x,y,x+28,145),fill='#284a58')
        d.line((x+4,y,x+24,y),fill='#568481')
        d.line((x+14,y,x+14,y-8),fill='#668f87')
        for wy in range(y+9,137,12):
            d.rectangle((x+5,wy,x+9,wy+2),fill='#679b98'); d.rectangle((x+17,wy,x+21,wy+2),fill='#b28e72')
    # Pasarela, tuberías y módulos industriales por delante de la ciudad.
    d.rectangle((0,132,319,151),fill='#213d4a')
    d.line((0,132,319,132),fill='#75a49d');d.line((0,135,319,135),fill='#426b70')
    for x in range(0,320,32):
        d.line((x,137,x,150),fill='#52797a')
        d.line((x+2,140,x+28,140),fill='#172f3d')
        d.rectangle((x+11,145,x+20,147),fill='#c79b6c')
    for x in [24,104,184,264]:
        d.rectangle((x,104,x+14,130),fill='#304f5c',outline='#81a9a0')
        d.line((x+3,108,x+11,108),fill='#e3b87e')
        d.line((x+7,105,x+7,126),fill='#79c4b5')
    for x in [50,130,210,290]:
        d.line([(x,131),(x,117),(x+4,113),(x+13,113),(x+17,109),(x+17,98)],fill='#142d3a',width=3)
        d.line([(x,130),(x,117),(x+4,113),(x+13,113)],fill='#7ba59e')
        d.rectangle((x+14,97,x+20,101),fill='#c79b6c',outline='#182f3a')
    for _ in range(65):
        x=rng.randrange(W); y=rng.randrange(5,65)
        d.point((x,y),fill=rng.choice(['#739a9a','#d5aa7e','#497783']))
    return im

if __name__ == '__main__':
    cineria().save(out / 'cineria_entorno_v1.png')
    neotera().save(out / 'neotera_entorno_v1.png')
