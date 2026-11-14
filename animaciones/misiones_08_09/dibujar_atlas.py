"""Arte original de prototipo, generado por grupos de píxeles y editable en Pixelorama."""
from PIL import Image, ImageDraw
im = Image.new('RGBA', (224, 128))
d = ImageDraw.Draw(im)
# Dos civiles con siluetas diferentes, escala lateral de Nico.
def persona(x, piel, ropa, pelo):
    d.polygon([(x+8,2),(x+16,2),(x+19,6),(x+18,15),(x+20,18),(x+22,29),(x+18,32),(x+18,39),(x+12,39),(x+11,31),(x+9,39),(x+3,39),(x+4,29),(x+2,26),(x+4,18),(x+7,15),(x+6,7)], fill='#202631')
    d.rectangle((x+7,5,x+17,14), fill=piel)
    d.polygon([(x+6,7),(x+7,3),(x+16,3),(x+19,7),(x+17,9),(x+14,7),(x+8,8)], fill=pelo)
    d.rectangle((x+7,16,x+17,28), fill=ropa)
    d.polygon([(x+6,17),(x+3,26),(x+6,28),(x+10,21)], fill=ropa)
    d.rectangle((x+9,18,x+15,19), fill='#c5b99c')
    d.rectangle((x+5,30,x+9,37), fill='#415463')
    d.rectangle((x+13,30,x+17,37), fill='#344550')
    d.point((x+15,9), fill='#202631')
persona(0, '#c39a7a', '#6f9896', '#5a504c')
persona(24, '#d3ae8e', '#bf8057', '#4c3338')
# Dron de ocupación y saqueador con máscara.
d.polygon([(48,135-128),(54,130-128),(65,130-128),(71,135-128),(69,148-128),(65,152-128),(53,152-128),(49,148-128)], fill='#222b36')
d.rectangle((52,7,67,18), fill='#667d83')
d.rectangle((54,9,65,12), fill='#d2a660')
d.rectangle((50,19,54,25), fill='#394753')
d.rectangle((65,19,69,25), fill='#394753')
d.line((52,17,67,17), fill='#acb7a7')
d.polygon([(78,2),(88,2),(92,7),(92,16),(95,19),(94,29),(90,31),(84,28),(79,31),(73,29),(72,20),(76,16),(75,7)], fill='#2a2931')
d.rectangle((78,5,89,14), fill='#927b72')
d.rectangle((77,10,90,13), fill='#d0a36d')
d.rectangle((76,17,91,26), fill='#82604f')
d.line((78,19,89,19), fill='#d6a76b')
d.rectangle((75,26,81,31), fill='#353943')
d.rectangle((87,26,93,31), fill='#353943')
# Dos máquinas, contorno y detalles visibles.
for x, casco, luz in [(96, '#566f78', '#a9d0ca'), (160, '#86614c', '#e9b66f')]:
    d.polygon([(x+3,23),(x+7,10),(x+20,5),(x+48,5),(x+57,11),(x+61,27),(x+55,35),(x+8,35)], fill='#242a31')
    d.polygon([(x+7,22),(x+11,12),(x+22,8),(x+47,8),(x+55,13),(x+58,26),(x+52,29),(x+10,29)], fill=casco)
    d.line((x+12,13,x+47,10), fill='#c1c2ad', width=1)
    d.rectangle((x+24,12,x+43,20), fill='#27343b')
    d.rectangle((x+27,14,x+40,16), fill=luz)
    d.rectangle((x+6,30,x+57,37), fill='#1c242a')
    for a in range(10,55,9): d.rectangle((x+a,32,x+a+5,34), fill='#6c7978')
    d.line((x+5,24,x+1,19), fill='#c6a77d', width=2)
# Échantillons de sol et couvertures.
for x, base, haut in [(0,'#414a51','#8d9290'),(16,'#664d45','#c39675'),(32,'#55646b','#a0aca3'),(48,'#765d50','#d0a27d')]:
    d.rectangle((x,48,x+15,63), fill=base)
    d.line((x,48,x+15,48), fill=haut, width=2)
    for i in (2,9):
        d.line((x+i,53,x+i+4,53), fill=haut)
        d.point((x+i+2,59), fill='#29333a')
# Six vignettes de fond; structures découpées, vitres et silhouettes.
for monde in range(2):
    for zone in range(3):
        x = zone*64; y = 64+monde*32
        ciel = ['#66757d','#3d515d','#4d636a'][zone] if monde == 0 else ['#ad7761','#bc8c70','#77564e'][zone]
        sombre = ['#36434d','#263946','#30414a'][zone] if monde == 0 else ['#70504c','#86625a','#503d3e'][zone]
        clair = '#b4c3bb' if monde == 0 else '#e3bb8f'
        d.rectangle((x,y,x+63,y+31), fill=ciel)
        for j in range(7):
            bx=x+j*10; h=8+(j*7+zone*3)%15
            d.polygon([(bx,y+32),(bx,y+32-h),(bx+6,y+32-h),(bx+6,y+32)], fill=sombre)
            if zone != 1:
                d.point((bx+2,y+34-h), fill=clair)
                d.point((bx+4,y+38-h), fill=clair)
        if zone == 1 and monde == 0:
            d.rectangle((x,y+2,x+63,y+5), fill='#1e303a')
            d.line((x,y+8,x+63,y+8), fill='#9aada7')
            for j in range(4): d.rectangle((x+j*18+3,y+9,x+j*18+4,y+31), fill='#31444a')
        elif zone == 1:
            d.polygon([(x,y+30),(x+13,y+20),(x+18,y+25),(x+28,y+16),(x+36,y+26),(x+48,y+18),(x+63,y+30)], fill='#c7a18b')
            d.line((x+11,y+30,x+18,y+24,x+24,y+30), fill='#f4d3aa')
        elif zone == 2:
            d.rectangle((x+21,y+4,x+43,y+31), fill=sombre)
            d.line((x+22,y+4,x+42,y+4), fill=clair)
            for yy in (9,15,21): d.rectangle((x+25,y+yy,x+39,y+yy+1), fill=clair)
im.save('animaciones/misiones_08_09/atlas.png')
