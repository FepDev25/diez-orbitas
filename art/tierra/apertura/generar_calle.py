"""Genera arte original por capas y un proyecto Pixelorama v1.2 editable.

El contenedor PXO parte de la estructura del fondo industrial del proyecto;
no modifica ni reutiliza sus píxeles.
"""
from io import BytesIO
from pathlib import Path
import json
import zipfile
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[3]
HERE = Path(__file__).resolve().parent
TEMPLATE = ROOT / "art/ferruna/fondos/ferruna_industrial.pxo"
layers = [Image.new("RGBA", (320, 180)) for _ in range(3)]
base, street, detail = [ImageDraw.Draw(layer) for layer in layers]

base.rectangle((0, 0, 319, 179), fill="#202d3b")
base.rectangle((0, 0, 319, 33), fill="#334455")
base.rectangle((0, 34, 319, 131), fill="#49515b")
base.rectangle((0, 132, 319, 179), fill="#303741")
base.rectangle((0, 132, 319, 134), fill="#b19a79")
for x in range(0, 320, 32):
    base.rectangle((x, 4, x + 24, 33), fill="#293b49")
    for y in range(8, 31, 8):
        base.rectangle((x + 4, y, x + 6, y + 2), fill="#837b69")
        base.rectangle((x + 14, y, x + 16, y + 2), fill="#677474")
    base.line((x, 136, x + 29, 136), fill="#5e6362")

for box, color in [
    ((5, 38, 111, 132), "#192832"), ((8, 40, 109, 129), "#786e60"),
    ((11, 43, 106, 60), "#403f41"), ((13, 45, 104, 57), "#a58561"),
    ((13, 63, 104, 128), "#202d35"), ((16, 66, 101, 125), "#6c8988"),
    ((20, 70, 53, 121), "#3c626a"), ((58, 70, 97, 121), "#385b64"),
    ((22, 72, 23, 115), "#91aaa2"), ((62, 72, 63, 109), "#81a39e"),
    ((56, 66, 57, 125), "#222d35"), ((14, 125, 102, 128), "#a08c70"),
    ((5, 130, 112, 132), "#171f29"), ((117, 35, 169, 129), "#3b444b"),
    ((121, 38, 165, 127), "#52595b"), ((125, 42, 161, 123), "#424f54"),
    ((175, 24, 309, 73), "#192832"), ((178, 27, 306, 70), "#a58c6c"),
    ((181, 30, 303, 67), "#274c59"), ((183, 32, 301, 33), "#71a59c"),
    ((204, 77, 299, 131), "#192832"), ((207, 79, 296, 128), "#867963"),
    ((211, 82, 292, 112), "#274d57"), ((213, 84, 290, 85), "#78a79e"),
    ((214, 116, 289, 118), "#bea27a"), ((213, 120, 290, 126), "#323e45"),
    ((250, 127, 254, 131), "#b1a17e"),
]:
    street.rectangle(box, fill=color)
for y in range(49, 120, 14):
    street.line((126, y, 160, y), fill="#64706e")
for x in range(15, 100, 9):
    detail.line((x, 62, x + 4, 62), fill="#d1b58b")
for x in range(8, 107, 24):
    detail.rectangle((x, 41, x + 1, 126), fill="#c0a989")
    detail.line((x + 2, 41, x + 2, 126), fill="#493f3c")
for y in range(42, 125, 12):
    detail.rectangle((119, y, 121, y + 1), fill="#b29b7d")
    detail.rectangle((166, y, 168, y + 1), fill="#252e35")
for box, color in [
    ((131, 94, 154, 123), "#283b42"), ((134, 97, 151, 117), "#77968c"),
    ((137, 100, 148, 101), "#c8c7a2"), ((139, 105, 146, 113), "#d1b888"),
    ((138, 120, 148, 121), "#111f29"), ((199, 73, 203, 130), "#242f37"),
    ((200, 74, 201, 130), "#8f836b"), ((306, 73, 309, 130), "#242f37"),
    ((218, 122, 220, 123), "#e0b36e"), ((225, 122, 227, 123), "#78b3a4"),
    ((232, 122, 234, 123), "#c67d65"),
]:
    detail.rectangle(box, fill=color)
for x in range(184, 300, 8):
    detail.line((x, 34, x + 2, 34), fill="#426b71")
for x in range(0, 320, 19):
    y = 137 + (x * 7 % 23)
    detail.line((x, y, x + 3, y), fill="#69706a")

composite = Image.new("RGBA", (320, 180))
for layer in layers:
    composite = Image.alpha_composite(composite, layer)
composite.save(HERE / "calle_tierra.png")

with zipfile.ZipFile(TEMPLATE) as template:
    data = json.loads(template.read("data.json"))
    mimetype = template.read("mimetype")
data.update(size_x=320, size_y=180, symmetry_points=[319.0, 179.0],
            tile_mode_x_basis_x=320, current_layer=2)
data["layers"] = data["layers"][:3]
data["frames"][0]["cels"] = data["frames"][0]["cels"][:3]
for item, name in zip(data["layers"], ("Atmósfera", "Arquitectura", "Detalles")):
    item["name"] = name
    item["metadata"] = {}
data["export_profile"] = {}
preview = BytesIO()
composite.save(preview, format="PNG")
with zipfile.ZipFile(HERE / "calle_tierra.pxo", "w", zipfile.ZIP_DEFLATED) as archive:
    archive.writestr("data.json", json.dumps(data, ensure_ascii=False))
    archive.writestr("mimetype", mimetype)
    archive.writestr("preview.png", preview.getvalue())
    for index, image in enumerate(layers, 1):
        archive.writestr(f"image_data/frames/1/layer_{index}", image.tobytes())
        archive.writestr(f"image_data/frames/1/indices_layer_{index}", b"0")
