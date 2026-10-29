"""Comprueba PNG de Pixelorama y genera hojas de revisión; no crea arte jugable."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
PROJECT = ROOT.parents[2]
SPECS = {
    "nucleo": (16, 24), "cargamento": (48, 28),
    "compuerta_inactivo": (48, 64), "compuerta_activo": (48, 64),
    "panel_inactivo": (16, 24), "panel_activo": (16, 24),
    "acceso_inactivo": (16, 24), "acceso_activo": (16, 24),
    "ascensor": (64, 20), "caja": (24, 24), "tuberia": (48, 16),
    "tuberia_codo": (16, 16), "tuberia_t": (16, 16),
    "lampara": (16, 24), "senal": (16, 20), "indicador": (12, 12),
}
PALETTE = {"211c1a", "343938", "555b58", "7c8780", "aeb3a1", "80542e", "ad7538",
           "d5a353", "f0c878", "289d94", "47d4be", "b8f5dc", "6b716b", "bf6548", "794936"}


def read(name):
    return Image.open(ROOT / "frames" / f"ferruna_{name}.png").convert("RGBA")


def paste(canvas, name, pos):
    canvas.alpha_composite(read(name), pos)


def preview_grid():
    names = list(SPECS)
    columns, cell_w, cell_h = 4, 300, 310
    rows = (len(names) + columns - 1) // columns
    img = Image.new("RGBA", (columns * cell_w, rows * cell_h), (39, 47, 52, 255))
    labels = ImageDraw.Draw(img)
    for index, name in enumerate(names):
        x, y = index % columns * cell_w, index // columns * cell_h
        labels.text((x + 8, y + 8), name.replace("_", " "), fill=(240, 200, 120))
        art = read(name)
        art = art.resize((art.width * 4, art.height * 4), Image.Resampling.NEAREST)
        img.alpha_composite(art, (x + 12, y + 32))
    img.convert("RGB").save(ROOT / "previews" / "catalogo_4x.png")


def comparison():
    # Muestras de escala, no mapas jugables ni propuesta cerrada de terreno.
    bg = (35, 44, 48, 255)
    img = Image.new("RGBA", (320, 180), bg)
    draw = ImageDraw.Draw(img)
    draw.text((6, 5), "ESCALA / INTERACCIONES", fill=(210, 190, 155))
    draw.line((4, 149, 315, 149), fill=(106, 113, 108), width=1)
    paste(img, "compuerta_inactivo", (8, 85))
    nico = Image.open(PROJECT / "art/nico/v2/nico_static_v2.png").convert("RGBA")
    guard = Image.open(PROJECT / "art/ferruna/guardia.png").convert("RGBA")
    img.alpha_composite(nico, (67, 101))
    paste(img, "panel_inactivo", (107, 125))
    paste(img, "indicador", (109, 110))
    paste(img, "cargamento", (129, 121))
    paste(img, "nucleo", (182, 125))
    paste(img, "indicador", (184, 110))
    img.alpha_composite(guard, (209, 109))
    paste(img, "acceso_activo", (246, 125))
    paste(img, "senal", (272, 105))
    img.convert("RGB").save(ROOT / "previews" / "muestra_interacciones_320x180.png")
    img.resize((960, 540), Image.Resampling.NEAREST).convert("RGB").save(ROOT / "previews" / "muestra_interacciones_3x.png")

    img = Image.new("RGBA", (320, 180), bg)
    draw = ImageDraw.Draw(img)
    draw.text((6, 5), "ESCALA / DEPOSITO", fill=(210, 190, 155))
    draw.line((4, 149, 315, 149), fill=(106, 113, 108), width=1)
    paste(img, "tuberia", (6, 32))
    paste(img, "tuberia_t", (54, 32))
    paste(img, "tuberia", (70, 32))
    paste(img, "tuberia_codo", (118, 32))
    paste(img, "lampara", (156, 32))
    paste(img, "senal", (184, 36))
    img.alpha_composite(nico, (13, 101))
    paste(img, "caja", (51, 125))
    paste(img, "cargamento", (80, 121))
    paste(img, "ascensor", (138, 147))
    paste(img, "compuerta_activo", (229, 85))
    paste(img, "panel_activo", (282, 125))
    img.convert("RGB").save(ROOT / "previews" / "muestra_deposito_320x180.png")
    img.resize((960, 540), Image.Resampling.NEAREST).convert("RGB").save(ROOT / "previews" / "muestra_deposito_3x.png")


def main():
    for name, size in SPECS.items():
        img = read(name)
        assert img.size == size, name
        assert img.getchannel("A").getbbox() is not None, name
        assert set(img.getchannel("A").tobytes()) <= {0, 255}, name
        assert all((f"{r:02x}{g:02x}{b:02x}" in PALETTE) for y in range(img.height)
                   for x in range(img.width) for r, g, b, a in [img.getpixel((x, y))] if a), name
        print(f"{name}: {size}, transparencia y paleta verificadas")
    for obj in ("compuerta", "panel", "acceso"):
        assert read(obj + "_activo").tobytes() != read(obj + "_inactivo").tobytes(), obj
    assert read("compuerta_activo").getpixel((24, 30))[3] == 0
    assert read("compuerta_inactivo").getpixel((24, 30))[3] == 255
    straight, corner, tee = (read(name) for name in ("tuberia", "tuberia_codo", "tuberia_t"))
    for y in range(16):
        assert straight.getpixel((47, y)) == corner.getpixel((0, y)), ("codo", y)
        assert straight.getpixel((47, y)) == tee.getpixel((0, y)), ("union", y)
        assert straight.getpixel((0, y)) == tee.getpixel((15, y)), ("union", y)
    preview_grid()
    comparison()
    print("Estados, hueco abierto y empalmes horizontales verificados; muestras 320×180 generadas.")


if __name__ == "__main__":
    main()
