"""Verifica arte exportado de Pixelorama y crea vistas/GIF técnicos derivados.

No dibuja el arte original. Requiere Pillow. El GIF simula movimiento de capas;
no constituye integración de Parallax2D en Godot.
"""
import argparse
import json
from pathlib import Path

from PIL import Image, ImageChops, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
REPO = HERE.parents[2]
PARTS = ["atmosfera", "caverna", "industria", "cristales", "marco"]
LABELS = ["Atmósfera / opaca", "Caverna lejana / siluetas", "Industria intermedia / hierro y bronce",
          "Cristales y halo / alfa por bandas", "Marco opcional / no invade la franja jugable"]
VARIANTS = {"mineral": "A / Caverna mineral", "industrial": "B / Mina industrial"}
FONT = ImageFont.truetype("DejaVuSans.ttf", 15)
TITLE = ImageFont.truetype("DejaVuSans.ttf", 20)
BG = "#171e20"


def load(path):
    return Image.open(path).convert("RGBA")


def crop_wrap(image, offset):
    return ImageChops.offset(image, -offset, 0).crop((0, 0, 320, 180))


def checker(width, height):
    result = Image.new("RGBA", (width, height), "#202729")
    draw = ImageDraw.Draw(result)
    for y in range(0, height, 8):
        for x in range(0, width, 8):
            if (x // 8 + y // 8) % 2:
                draw.rectangle((x, y, x + 7, y + 7), fill="#30383a")
    return result


def compose(layers, references, camera=0, parallax=False, foreground=True):
    result = Image.new("RGBA", (320, 180))
    # Cristales de A anclados a la roca; lámparas de B ancladas a industria.
    for index in range(4):
        factor = [0, 1, 2, layers["light_factor"]][index] if parallax else 8
        result.alpha_composite(crop_wrap(layers[PARTS[index]], camera * factor // 8))
    if references is not None:
        result.alpha_composite(references)
    if foreground:
        result.alpha_composite(crop_wrap(layers["marco"], camera // 2 if parallax else camera))
    return result


def check_roundtrip(folder, name, original):
    a = load(original)
    b = load(folder / f"{name}.png")
    assert a.size == b.size and a.tobytes() == b.tobytes(), f"Reapertura distinta: {name}"


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--roundtrip", type=Path)
    args = parser.parse_args()
    for name in ["ferruna_mineral", "ferruna_industrial", "muestra_mineral", "muestra_industrial", "referencias_terreno"]:
        assert (HERE / f"{name}.pxo").stat().st_size > 1000, f"Fuente ausente: {name}"
    references = load(HERE / "previews/referencias_terreno.png")
    assert references.size == (320, 180)
    # Las siluetas opacas de los sprites canónicos se conservan sin reescalar/recolorear.
    for source, x, y in [
        ("art/nico/v2/nico_static_v2.png", 80, 96),
        ("art/ferruna/guardia.png", 216, 104),
        ("art/ferruna/automata_carga.png", 268, 113),
        ("art/ferruna/objetos/frames/ferruna_panel_inactivo.png", 192, 120),
    ]:
        sprite = load(REPO / source)
        for sy in range(sprite.height):
            for sx in range(sprite.width):
                color = sprite.getpixel((sx, sy))
                if color[3] == 255:
                    assert references.getpixel((x + sx, y + sy)) == color, "Referencia alterada"
    comparison = Image.new("RGB", (1280, 430), BG)
    draw = ImageDraw.Draw(comparison)
    for column, (variant, title) in enumerate(VARIANTS.items()):
        layers = {part: load(HERE / "exports" / f"{variant}_{part}.png") for part in PARTS}
        layers["light_factor"] = 1 if variant == "mineral" else 2
        breakdown = Image.new("RGBA", (640, 1090), BG)
        bd = ImageDraw.Draw(breakdown)
        bd.text((10, 8), title + " / cinco capas / APROBADO", font=TITLE, fill="#d5a353")
        for index, part in enumerate(PARTS):
            image = layers[part]
            assert image.size == (640, 180), (variant, part, image.size)
            assert image.getbbox(), f"Capa vacía: {part}"
            assert image.crop((0, 0, 1, 180)).tobytes() == image.crop((639, 0, 640, 180)).tobytes(), f"Empalme: {part}"
            alphas = set(image.getchannel("A").tobytes())
            assert alphas <= ({0, 20, 40, 70, 255} if part == "cristales" else {0, 255}), (part, alphas)
            if part == "atmosfera": assert alphas == {255}
            if part == "marco": assert image.crop((0, 24, 640, 168)).getchannel("A").getbbox() is None
            y = 42 + index * 209
            bd.text((10, y), f"{index + 1}. {LABELS[index]}", font=FONT, fill="#aeb3a1")
            check = checker(640, 180)
            check.alpha_composite(image)
            breakdown.paste(check, (0, y + 24))
            if args.roundtrip:
                check_roundtrip(args.roundtrip, f"{variant}_{part}", HERE / "exports" / f"{variant}_{part}.png")
        breakdown.convert("RGB").save(HERE / "previews" / f"capas_{variant}.png")
        sample = load(HERE / "previews" / f"muestra_{variant}.png")
        assert sample.size == (320, 180)
        assert set(sample.getchannel("A").tobytes()) == {255}
        for y in range(24, 168):
            for x in range(320):
                color = references.getpixel((x, y))
                if color[3] == 255:
                    assert sample.getpixel((x, y)) == color, "Fondo o marco altera referencia opaca"
        # El marco no puede cubrir referencias opacas ni la superficie de terreno.
        frame = crop_wrap(layers["marco"], 0)
        assert frame.crop((0, 24, 320, 168)).getchannel("A").getbbox() is None
        # Pillow y Image.blend_rect de Godot redondean alfa de forma distinta (1 unidad).
        expected = compose(layers, references)
        diff = ImageChops.difference(expected, sample)
        assert max(high for low, high in diff.getextrema()) <= 2, f"Composición inesperada: {variant}"
        sample.resize((960, 540), Image.Resampling.NEAREST).save(HERE / "previews" / f"muestra_{variant}_3x.png")
        sample_without_frame = compose(layers, references, foreground=False)
        sample_without_frame.save(HERE / "previews" / f"sin_marco_{variant}.png")
        draw.text((column * 640 + 12, 9), title + (" / MINA aprobada" if variant == "mineral" else " / DEPÓSITO aprobado"), font=TITLE, fill="#d5a353")
        comparison.paste(sample.resize((640, 360), Image.Resampling.NEAREST).convert("RGB"), (column * 640, 42))
        draw.text((column * 640 + 12, 408), "320×180 ampliado 2× / terreno y sprites aprobados a 1×", font=FONT, fill="#aeb3a1")
        # Banda que cruza la unión 639->0, sin líneas guía que escondan la junta.
        seam = compose(layers, None, camera=480, foreground=False)
        seam.resize((960, 540), Image.Resampling.NEAREST).save(HERE / "previews" / f"empalme_{variant}_3x.png")
        # Ida y vuelta; desplazamientos enteros y sin interpolación. Referencias fijas.
        frames = [compose(layers, references, camera=camera, parallax=True).convert("RGB")
                  for camera in list(range(0, 97, 8)) + list(range(88, 0, -8))]
        # Una paleta común evita parpadeos entre frames; es una vista derivada, no asset.
        strip = Image.new("RGB", (320, 180 * len(frames)))
        for index, image in enumerate(frames): strip.paste(image, (0, index * 180))
        palette = strip.quantize(colors=256, method=Image.Quantize.MEDIANCUT)
        frames = [image.quantize(palette=palette, dither=Image.Dither.NONE).resize((640, 360), Image.Resampling.NEAREST) for image in frames]
        frames[0].save(HERE / "previews" / f"parallax_{variant}.gif", save_all=True,
                       append_images=frames[1:], duration=100, loop=0, disposal=2, optimize=False)
        with Image.open(HERE / "previews" / f"parallax_{variant}.gif") as gif:
            assert gif.n_frames == 24 and gif.size == (640, 360)
            assert gif.info["duration"] == 100 and gif.info["loop"] == 0
        if args.roundtrip:
            check_roundtrip(args.roundtrip, f"{variant}_compuesto", HERE / "exports" / f"{variant}_compuesto.png")
            check_roundtrip(args.roundtrip, f"muestra_{variant}", HERE / "previews" / f"muestra_{variant}.png")
    if args.roundtrip:
        check_roundtrip(args.roundtrip, "referencias_terreno", HERE / "previews/referencias_terreno.png")
    comparison.save(HERE / "previews/comparativa.png")
    manifest = {
        "status": "Ambas aprobadas e integradas en Godot: A mina, B depósito",
        "assignments": {"mina": "mineral", "deposito": "industrial"},
        "godot_scene": "res://scenes/terreno_ferruna.tscn",
        "parallax_default_enabled": False,
        "canvas": [640, 180], "viewport_reference": [320, 180], "tile_grid_unchanged": [16, 16],
        "variants": list(VARIANTS), "layers_bottom_to_top": PARTS,
        "parallax_factors": {"atmosfera": 0, "caverna": 0.125, "industria": 0.25,
                                  "cristales_mineral": 0.125, "cristales_industrial": 0.25, "marco": 0.5},
        "foreground_clear_band_y": [24, 168],
        "light_alpha_levels": [0, 20, 40, 70, 255],
    }
    (HERE / "fondos.json").write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n")
    print("OK: 2 propuestas, 10 capas, 5 fuentes PXO, alfa, repetición, marco libre y referencias intactas." +
          (" Reapertura: 15 PNG idénticos píxel a píxel." if args.roundtrip else ""))


if __name__ == "__main__":
    main()
