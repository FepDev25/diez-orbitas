"""Valida exports reales de Pixelorama y crea vistas de revisión, no sprites."""
from pathlib import Path
import sys
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
BASE = Image.open(ROOT.parent / "nico_static_v2.png").convert("RGBA")
PALETTE = set(BASE.get_flattened_data())
MODES = {"run": (8, 14), "jump": (4, 8), "attack": (5, 12), "dodge": (6, 12), "hurt": (2, 10)}


def verify(mode):
    count, fps = MODES[mode]
    stem = f"nico_{mode}_v2"
    paths = sorted((ROOT / "frames").glob(f"{stem}_[0-9][0-9][0-9][0-9].png"))
    assert len(paths) == count, (mode, len(paths))
    assert (ROOT / f"{stem}.pxo").stat().st_size > 0
    sheet = Image.open(ROOT / "frames" / f"{stem}_spritesheet.png").convert("RGBA")
    assert sheet.size == (32 * count, 48)
    frames = []
    for i, path in enumerate(paths):
        frame = Image.open(path)
        assert frame.mode == "RGBA" and frame.size == (32, 48)
        assert set(frame.getchannel("A").get_flattened_data()) == {0, 255}
        assert set(frame.get_flattened_data()) <= PALETTE
        assert frame.tobytes() == sheet.crop((32 * i, 0, 32 * (i + 1), 48)).tobytes()
        frames.append(frame)
    assert len({f.tobytes() for f in frames}) >= count - 1
    if mode == "run":
        assert frames[3].getbbox()[3] < 48 and frames[7].getbbox()[3] < 48
        assert all(frames[i].getbbox()[3] == 48 for i in [0, 1, 2, 4, 5, 6])
    elif mode == "jump":
        assert [f.getbbox()[3] for f in frames] == [48, 44, 47, 48]
    elif mode == "attack":
        assert frames[0].tobytes() == frames[4].tobytes() == BASE.tobytes()
        assert all(f.crop((0, 30, 32, 48)).tobytes() == BASE.crop((0, 30, 32, 48)).tobytes() for f in frames)
        assert frames[2].getpixel((31, 20)) == (54, 191, 176, 255)
    elif mode == "dodge":
        assert frames[5].tobytes() == BASE.tobytes()
        assert all(f.getbbox()[3] == 48 for f in frames)
        assert frames[2].getbbox()[1] >= 12 and frames[3].getbbox()[1] >= 12
        assert all(f.crop((0, 42, 32, 48)).tobytes() == BASE.crop((0, 42, 32, 48)).tobytes() for f in frames)
        # Rótula iluminada y pliegue interior, no una barra recta de pantalón.
        assert frames[2].getpixel((20, 38)) == (141, 151, 88, 255)
        assert frames[2].getpixel((17, 39)) == (62, 70, 48, 255)
        # En los frames 3/4 las rodillas no deben invadir el torso.
        pants = {(96, 107, 64, 255), (141, 151, 88, 255), (62, 70, 48, 255)}
        for index in [2, 3]:
            assert not any(frames[index].getpixel((x, y)) in pants for y in range(37) for x in range(32))
    elif mode == "hurt":
        assert frames[1].tobytes() == BASE.tobytes()
        assert frames[0].tobytes() != BASE.tobytes()
        assert frames[0].crop((0, 30, 32, 48)).tobytes() == BASE.crop((0, 30, 32, 48)).tobytes()

    previews = []
    contact = Image.new("RGB", (512, ((count + 3) // 4) * 212), "#485156")
    draw = ImageDraw.Draw(contact)
    for i, frame in enumerate(frames):
        bg = Image.new("RGBA", (32, 48), "#485156")
        bg.alpha_composite(frame)
        previews.append(bg.convert("RGB").resize((192, 288), Image.Resampling.NEAREST))
        scaled = frame.resize((128, 192), Image.Resampling.NEAREST)
        x, y = (i % 4) * 128, (i // 4) * 212
        contact.paste(scaled, (x, y), scaled)
        label = f"{mode} {i + 1}"
        if mode == "jump":
            label = ["Impulso", "Ascenso", "Caida", "Aterrizaje"][i]
        draw.text((x + 4, y + 194), label, fill="#f1dfb1")
    contact.save(ROOT / "previews" / f"{stem}_contacto.png")
    duration = round(100 / fps) * 10  # GIF tiene resolución de centésimas.
    previews[0].save(ROOT / "previews" / f"{stem}.gif", save_all=True,
                     append_images=previews[1:], duration=duration, loop=0, disposal=2)
    print(f"{mode}: {count} frames RGBA 32x48, paleta original, spritesheet y fuente PXO verificados.")


for name in sys.argv[1:] or MODES:
    verify(name)
