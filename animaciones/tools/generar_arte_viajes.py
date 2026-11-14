#!/usr/bin/env python3
"""Arte original editable: ejecuta desde cualquier carpeta con Pillow instalado."""
from pathlib import Path
from PIL import Image, ImageDraw
import random

DEST = Path(__file__).resolve().parents[1] / "assets" / "viajes_contratos"
DEST.mkdir(parents=True, exist_ok=True)

# Paletas y marcas individuales de cada mundo, dentro de una silueta común.
palettes = [
    ("#2e3950", "#528a9c", "#8bc2bf", "#e1cc9d"),
    ("#25243d", "#544663", "#88718d", "#d7c1bd"),
    ("#302934", "#694443", "#ac6a55", "#ddb18a"),
    ("#183140", "#286070", "#54a5ae", "#b1e2d4"),
    ("#263c42", "#597e73", "#a5c190", "#e4dca6"),
    ("#38332c", "#76684c", "#b9a267", "#e5d19a"),
    ("#253740", "#536e6b", "#87a29a", "#d4c7a4"),
    ("#3d292e", "#81514c", "#bf7959", "#e4b288"),
    ("#292f49", "#5b6a89", "#a0aec3", "#e1d8cd"),
]
planets = Image.new("RGBA", (288, 288))
for n, colors in enumerate(palettes):
    dark, shade, mid, light = colors
    im = Image.new("RGBA", (96, 96))
    d = ImageDraw.Draw(im)
    # Todo el contorno es pixelado y sin antialias, luz superior izquierda.
    d.ellipse((6, 6, 89, 89), fill=dark)
    d.ellipse((9, 8, 86, 85), fill=shade)
    d.ellipse((10, 9, 78, 73), fill=mid)
    d.arc((12, 11, 81, 78), 190, 285, fill=light, width=2)
    rng = random.Random(471 + n)
    mask = Image.new("1", (96, 96))
    ImageDraw.Draw(mask).ellipse((10, 9, 86, 85), fill=1)
    marks = Image.new("RGBA", (96, 96))
    m = ImageDraw.Draw(marks)
    if n == 0:  # islas y mares luminosos
        for x, y in [(22, 29), (48, 17), (54, 48), (27, 60)]:
            m.polygon([(x, y), (x + 12, y - 3), (x + 19, y + 1), (x + 14, y + 5), (x + 3, y + 6)], fill=light)
    elif n == 1:  # ciudad nocturna
        for x in range(14, 84, 7):
            y = 30 + rng.randrange(0, 28)
            m.rectangle((x, y, x + 3, y + 15), fill=dark)
            m.point((x + 1, y + 3), fill=light)
            m.point((x + 2, y + 8), fill=light)
    elif n in (2, 7):  # ceniza o continentes fracturados
        for _ in range(11):
            x, y = rng.randrange(10, 80), rng.randrange(13, 80)
            m.line([(x, y), (x + 7, y + 3), (x + 4, y + 8), (x + 13, y + 12)], fill=light if n == 7 else dark, width=2)
    elif n == 3:  # circuitos urbanos
        for y in range(20, 75, 9):
            m.line([(12, y), (37, y), (42, y - 4), (76, y - 4)], fill=light, width=1)
            m.rectangle((43, y - 5, 46, y - 2), fill=light)
    elif n == 4:  # reloj, sin símbolos militares
        m.arc((25, 23, 66, 64), 0, 360, fill=light, width=2)
        m.line([(46, 29), (46, 44), (56, 50)], fill=light, width=2)
    elif n == 5:  # franjas de megaciudad y vigilancia
        for y in range(25, 72, 10):
            m.rectangle((13, y, 83, y + 3), fill=dark)
            for x in range(17, 80, 9):
                m.rectangle((x, y, x + 3, y + 1), fill=light)
    elif n == 6:  # masas continentales y luces de ocupación
        for x, y in [(20, 21), (50, 25), (30, 49), (61, 55)]:
            m.polygon([(x, y), (x + 15, y - 4), (x + 20, y + 5), (x + 10, y + 12), (x - 2, y + 8)], fill=shade)
            m.rectangle((x + 7, y + 3, x + 8, y + 4), fill=light)
    else:  # facetas reflectantes
        for x, y in [(24, 25), (52, 18), (40, 48), (67, 49)]:
            m.polygon([(x, y + 10), (x + 7, y), (x + 15, y + 12), (x + 7, y + 18)], fill=light)
            m.line([(x + 7, y), (x + 7, y + 18)], fill=shade)
    im.paste(marks, (0, 0), Image.composite(marks.getchannel("A"), Image.new("L", (96, 96)), mask))
    planets.alpha_composite(im, ((n % 3) * 96, (n // 3) * 96))
planets.save(DEST / "planetas.png")

# Atlas de 4 celdas 32x24: pirata, interceptor, nave emboscada, chatarra.
atlas = Image.new("RGBA", (128, 24))
for i, (outline, body, shine, window) in enumerate([
    ("#332731", "#a34d4b", "#ea9a70", "#f2d89c"),
    ("#252e46", "#687591", "#c0cad1", "#8fe0df"),
    ("#302a34", "#67545c", "#ad8c7c", "#eaaf84"),
    ("#25343b", "#61777a", "#a9b5a6", "#e7c982"),
]):
    im = Image.new("RGBA", (32, 24))
    d = ImageDraw.Draw(im)
    if i < 3:
        d.polygon([(2, 12), (8, 8), (11, 4), (24, 2), (21, 8), (29, 10), (29, 14), (21, 16), (24, 22), (11, 20), (8, 16)], fill=outline)
        d.polygon([(4, 12), (12, 9), (13, 6), (21, 4), (19, 9), (27, 11), (27, 13), (19, 15), (21, 20), (13, 18), (12, 15)], fill=body)
        d.line([(7, 11), (15, 8), (20, 7)], fill=shine, width=2)
        d.rectangle((13, 11, 18, 12), fill=window)
        d.rectangle((27, 11, 30, 12), fill=shine)
        if i == 0:
            d.rectangle((8, 15, 11, 16), fill=window)
        elif i == 1:
            d.line([(19, 4), (15, 9), (18, 11)], fill=window)
    else:
        d.polygon([(3, 9), (10, 8), (11, 2), (15, 2), (16, 7), (27, 6), (28, 11), (25, 15), (19, 15), (18, 21), (14, 21), (13, 16), (4, 17)], fill=outline)
        d.rectangle((5, 10, 25, 14), fill=body)
        d.rectangle((12, 4, 14, 18), fill=shine)
        d.rectangle((19, 9, 22, 11), fill=window)
    atlas.alpha_composite(im, (i * 32, 0))
atlas.save(DEST / "encuentros.png")
print("Generados:", DEST)
