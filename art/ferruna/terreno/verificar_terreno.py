"""Verifica exports de Pixelorama y genera SOLO catálogos/comparativas.

El dibujo original y las muestras se producen con generar_terreno.gd en Pixelorama.
Requiere Pillow. --roundtrip compara los seis PNG reexportados al reabrir los PXO.
"""
import argparse
import json
import re
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent
NAMES = [
    "Roca sup. izq.", "Roca superficie", "Roca sup. der.", "Roca lateral izq.",
    "Roca relleno A", "Roca lateral der.", "Roca inf. izq.", "Roca inf. der.",
    "Roca inferior", "Roca relleno B", "Roca con veta", "Roca aislada",
    "Cóncava sup. izq.", "Cóncava sup. der.", "Cóncava inf. izq.", "Cóncava inf. der.",
    "Pasarela izq.", "Pasarela centro", "Pasarela der.", "Plataforma corta",
    "Apoyo diagonal \\", "Apoyo vertical", "Apoyo diagonal /", "Rejilla colgante",
    "Pared sup. izq.", "Pared superior", "Pared sup. der.", "Pared izq.",
    "Pared relleno", "Pared der.", "Pared inf. izq.", "Pared inferior",
    "Pared inf. der.", "Viga vertical", "Viga horizontal", "Cruce de vigas",
    "Pie de viga", "Arriostramiento \\", "Arriostramiento /", "Escuadra",
    "Raíl inicio", "Raíl continuo", "Raíl final", "Tope izquierdo",
    "Tope derecho", "Raíl / traviesas", "Palanca izq.", "Palanca der.",
    "Elevador izq.", "Elevador centro", "Elevador der.", "Guía izquierda",
    "Guía derecha", "Carro izquierdo", "Carro derecho", "Cable",
    "Foso izq.", "Foso centro", "Foso der.", "Motor",
    "Polea", "Contrapeso", "Banda advertencia", "Placa de unión",
]
BG = "#171e20"
FONT = ImageFont.truetype("DejaVuSans.ttf", 12)
TITLE = ImageFont.truetype("DejaVuSans.ttf", 19)


def tile(sheet, size, index):
    x, y = index % 8 * size, index // 8 * size
    return sheet.crop((x, y, x + size, y + size))


def catalog(sheet, size):
    cell_w, cell_h = 152, 118
    image = Image.new("RGB", (cell_w * 8, 52 + cell_h * 8), BG)
    draw = ImageDraw.Draw(image)
    status = "APROBADO E INTEGRADO" if size == 16 else "ALTERNATIVA HISTÓRICA NO ELEGIDA"
    draw.text((16, 10), f"FERRUNA / {size}×{size} / 64 piezas / {status}", font=TITLE, fill="#d5a353")
    for index, name in enumerate(NAMES):
        x, y = index % 8 * cell_w, 52 + index // 8 * cell_h
        draw.rectangle((x + 5, y + 3, x + cell_w - 5, y + cell_h - 5), outline="#343938")
        # Mismo aumento 2x para conservar la comparación de tamaño físico.
        sprite = tile(sheet, size, index).resize((size * 2, size * 2), Image.Resampling.NEAREST)
        for yy in range(y + 11, y + 79, 8):
            for xx in range(x + 42, x + 110, 8):
                draw.rectangle((xx, yy, xx + 7, yy + 7), fill="#252d2e" if (xx // 8 + yy // 8) % 2 else "#202729")
        image.paste(sprite, (x + (cell_w - size * 2) // 2, y + 12), sprite)
        draw.text((x + 9, y + 85), f"{index:02d}  {name}", font=FONT, fill="#aeb3a1")
    image.save(ROOT / "previews" / f"catalogo_{size}.png")


def assembly(sheet, size):
    """Parches de continuidad sin rejilla superpuesta que esconda las juntas."""
    image = Image.new("RGBA", (size * 16, size * 10), "#202729")

    def put(index, x, y):
        image.alpha_composite(tile(sheet, size, index), (x * size, y * size))

    # Bloque cerrado 4x3 y relleno alternado; prueba de las cuatro esquinas exteriores.
    for y, row in enumerate([[0, 1, 1, 2], [3, 4, 9, 5], [6, 8, 8, 7]]):
        for x, index in enumerate(row):
            put(index, x, y)
    # Pared 3x3 y vigas ensambladas.
    for y in range(3):
        for x in range(3):
            put(24 + y * 3 + x, x + 5, y)
    for x, index in enumerate([16, 17, 17, 18]):
        put(index, x + 9, 0)
    for y in range(8, size * 3, size):
        for x in [9, 12]:
            image.alpha_composite(tile(sheet, size, 33), (x * size, y))
    for x, index in enumerate([40, 41, 41, 41, 42]):
        put(index, x, 4)
    for y in range(4, 9):
        put(51, 6, y)
        put(52, 9, y)
    for x, index in enumerate([48, 49, 49, 50]):
        put(index, x + 6, 7)
    for y in range(4, 7):
        put(55, 7, y)
    put(60, 7, 3)
    # Concavidades alrededor de una cavidad transparente de 2x2.
    for y in range(5, 9):
        for x in range(4):
            if x in [1, 2] and y in [6, 7]:
                continue
            index = 4
            if y == 5: index = [0, 8, 8, 2][x]
            if y == 8: index = [6, 1, 1, 7][x]
            if x == 0 and y in [6, 7]: index = 5
            if x == 3 and y in [6, 7]: index = 3
            if (x, y) in [(0, 5), (3, 5), (0, 8), (3, 8)]:
                index = {(0, 5): 15, (3, 5): 14, (0, 8): 13, (3, 8): 12}[(x, y)]
            put(index, x, y)
    image.save(ROOT / "previews" / f"empalmes_{size}.png")
    image.resize((image.width * 2, image.height * 2), Image.Resampling.NEAREST).save(ROOT / "previews" / f"empalmes_{size}_2x.png")


def compare():
    image = Image.new("RGB", (1280, 820), BG)
    draw = ImageDraw.Draw(image)
    for column, size in enumerate([16, 32]):
        x = column * 640
        draw.text((x + 16, 12), f"{'A' if size == 16 else 'B'} / módulo {size}×{size} / personajes a igual escala", font=TITLE, fill="#d5a353")
        for row, kind in enumerate(["mina", "deposito"]):
            y = 52 + row * 390
            sample = Image.open(ROOT / "previews" / f"muestra_{kind}_{size}.png").convert("RGB")
            image.paste(sample.resize((640, 360), Image.Resampling.NEAREST), (x, y))
            draw.text((x + 16, y + 364), f"{kind.upper()} / 320×180 ampliado 2× / sin fondo artístico", font=FONT, fill="#aeb3a1")
    image.save(ROOT / "previews" / "comparativa_rejillas.png")


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--roundtrip", type=Path)
    args = parser.parse_args()
    manifest = {"status": "16×16 aprobado e integrado; 32×32 histórico no elegido",
                "selected_tile_size": 16, "columns": 8, "rows": 8, "tiles": []}
    assert len(NAMES) == 64
    palette = {tuple(bytes.fromhex(color)) + (255,) for color in re.findall(
        r'Color\("([0-9a-f]{6})"\)', (ROOT / "generar_terreno.gd").read_text()
    )}
    for index, name in enumerate(NAMES):
        manifest["tiles"].append({"id": index, "name": name, "atlas_cell": [index % 8, index // 8]})
    for size in [16, 32]:
        sheet = Image.open(ROOT / "exports" / f"ferruna_{size}.png").convert("RGBA")
        assert sheet.size == (size * 8, size * 8)
        assert set(sheet.getchannel("A").tobytes()) <= {0, 255}, "Alfa no binario"
        assert all(tuple(pixel) in palette for pixel in zip(*[iter(sheet.tobytes())] * 4)
                   if pixel[3]), "Color fuera de la paleta"
        for index in range(64):
            sprite = tile(sheet, size, index)
            assert sprite.getbbox(), f"Celda vacía: {index}"
            if index < 16:
                assert sprite.getchannel("A").getextrema() == (255, 255)
        # Rodadura y cubiertas con continuidad exacta en la línea pisable.
        for ids, y in [([16, 17, 18], 1), ([48, 49, 50], 1), ([40, 41, 42], 4)]:
            reference = tile(sheet, size, ids[1]).getpixel((size // 2, y))
            for index in ids:
                for x in range(2, size - 2):
                    assert tile(sheet, size, index).getpixel((x, y)) == reference
        catalog(sheet, size)
        assembly(sheet, size)
        for kind in ["mina", "deposito"]:
            sample = Image.open(ROOT / "previews" / f"muestra_{kind}_{size}.png")
            assert sample.size == (320, 180)
            # Los píxeles opacos de Nico y los dos enemigos conservan la escala original.
            for source, x, y in [
                (ROOT.parents[1] / "nico/v2/nico_static_v2.png", 88, 96),
                (ROOT.parent / "guardia.png", 220, 104),
                (ROOT.parent / "automata_carga.png", 264, 112),
            ]:
                sprite = Image.open(source).convert("RGBA")
                for sy in range(sprite.height):
                    for sx in range(sprite.width):
                        pixel = sprite.getpixel((sx, sy))
                        if pixel[3] == 255:
                            assert sample.getpixel((x + sx, y + sy)) == pixel, "Sprite alterado"
            sample.resize((960, 540), Image.Resampling.NEAREST).save(ROOT / "previews" / f"muestra_{kind}_{size}_3x.png")
        if args.roundtrip:
            for name, original in [(f"ferruna_{size}", ROOT / "exports" / f"ferruna_{size}.png")] + [
                (f"muestra_{kind}_{size}", ROOT / "previews" / f"muestra_{kind}_{size}.png") for kind in ["mina", "deposito"]
            ]:
                a = Image.open(original).convert("RGBA")
                b = Image.open(args.roundtrip / f"{name}.png").convert("RGBA")
                assert a.size == b.size and a.tobytes() == b.tobytes(), f"Roundtrip distinto: {name}"
    # B no es A agrandado: ambos tienen detalles de un píxel nativo.
    a = Image.open(ROOT / "exports" / "ferruna_16.png")
    b = Image.open(ROOT / "exports" / "ferruna_32.png")
    assert a.resize(b.size, Image.Resampling.NEAREST).tobytes() != b.tobytes()
    (ROOT / "catalogo.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
    compare()
    print("OK: 2 atlas, 128 celdas no vacías, alfa, superficies, 4 muestras y catálogos." +
          (" Seis PXO reabiertos: exports idénticos píxel a píxel." if args.roundtrip else ""))


if __name__ == "__main__":
    main()
