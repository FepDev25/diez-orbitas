"""Comprueba exports de Pixelorama y prepara previews sin tocar las fuentes."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
SPECS = {
    "brakk_talk": (4, 6, (28, 32)),
    "brakk_capture": (4, 6, (28, 32)),
    "perforadora_idle": (4, 6, (96, 64)),
    "perforadora_running": (4, 8, (96, 64)),
    "perforadora_anticipation": (4, 8, (96, 64)),
    "perforadora_charge": (4, 12, (96, 64)),
    "perforadora_recovery": (4, 8, (96, 64)),
    "perforadora_exposed": (4, 6, (96, 64)),
    "perforadora_deactivate": (5, 6, (96, 64)),
}


def load(name, index):
    return Image.open(ROOT / "frames" / f"{name}_{index:04}.png").convert("RGBA")


def preview(name, frames, fps):
    bg = (53, 61, 63, 255)
    images = []
    for frame in frames:
        canvas = Image.new("RGBA", frame.size, bg)
        canvas.alpha_composite(frame)
        images.append(canvas.convert("RGB").resize((frame.width * 4, frame.height * 4), Image.Resampling.NEAREST))
    images[0].save(ROOT / "previews" / f"{name}_4x.gif", save_all=True,
                   append_images=images[1:], duration=round(1000 / fps), loop=0, disposal=2)
    if name == "perforadora_idle":
        large = [image.resize((frame.width * 6, frame.height * 6), Image.Resampling.NEAREST)
                 for image, frame in zip(images, frames)]
        large[0].save(ROOT / "previews" / f"{name}_6x.gif", save_all=True,
                      append_images=large[1:], duration=round(1000 / fps), loop=0, disposal=2)
    sheet = Image.new("RGB", (images[0].width * len(images), images[0].height + 18), bg[:3])
    draw = ImageDraw.Draw(sheet)
    for i, image in enumerate(images):
        sheet.paste(image, (i * image.width, 18))
        draw.text((i * image.width + 4, 2), str(i + 1), fill="white")
    sheet.save(ROOT / "previews" / f"{name}_contact.png")


def main():
    for name, (count, fps, size) in SPECS.items():
        frames = [load(name, i) for i in range(count)]
        atlas = Image.open(ROOT / "frames" / f"{name}_spritesheet.png").convert("RGBA")
        assert atlas.size == (size[0] * count, size[1]), name
        assert all(f.size == size for f in frames), name
        assert all(atlas.crop((i * size[0], 0, (i + 1) * size[0], size[1])).tobytes() == f.tobytes()
                   for i, f in enumerate(frames)), name
        assert all(set(f.getchannel("A").tobytes()) <= {0, 255} for f in frames), name
        assert len({f.tobytes() for f in frames}) > 1, name
        assert all(f.crop((0, size[1] - 3, *size)).tobytes() ==
                   frames[0].crop((0, size[1] - 3, *size)).tobytes() for f in frames), name
        gif = Image.open(ROOT / "previews" / f"{name}.gif")
        assert gif.n_frames == count, name
        for i in range(count):
            gif.seek(i)
            assert abs(gif.info.get("duration", 0) - 1000 / fps) <= 10, name
        preview(name, frames, fps)
        print(f"{name}: {count} frames, {size}, atlas y apoyo verificados")
    assert load("perforadora_anticipation", 3).tobytes() == load("perforadora_charge", 0).tobytes()
    assert load("perforadora_charge", 3).tobytes() == load("perforadora_recovery", 0).tobytes()
    original = Image.open(ROOT.parent / "perforadora.png").convert("RGBA")
    assert load("perforadora_recovery", 3).tobytes() == original.tobytes()
    phases = {
        "perforadora_idle": [0, 1, 2, 3],
        "perforadora_running": [0, 1, 2, 3],
        "perforadora_anticipation": [0, 1, 2, 3],
        "perforadora_charge": [3, 1, 2, 3],
        "perforadora_recovery": [3, 2, 1, 0],
        "perforadora_exposed": [0, 1, 2, 3],
        "perforadora_deactivate": [0, 1, 2, 3, 0],
    }
    belt_colors = {(110, 106, 102, 255), (143, 139, 134, 255)}
    for name, frame_phases in phases.items():
        for index, phase in enumerate(frame_phases):
            frame = load(name, index)
            for y, direction in [(48, -1), (59, 1)]:
                changes = 0
                for x in range(8, 79):
                    base = original.getpixel((x, y))
                    shifted = original.getpixel((8 + (x - 8 + direction * phase) % 71, y))
                    expected = shifted if base in belt_colors and shifted in belt_colors else base
                    assert frame.getpixel((x, y)) == expected, (name, index, x, y)
                    changes += expected != base
                assert changes > 0 if phase else changes == 0, (name, index, y)
    for index, hand_y in [(1, 20), (2, 22), (3, 24)]:
        frame = load("brakk_capture", index)
        assert all(frame.getpixel((x, y))[3] == 0 for x in range(24, 28) for y in range(9, 17))
        assert all(frame.getpixel((23, y))[3] for y in range(18, hand_y + 2)), index
    deactivated = load("perforadora_deactivate", 4)
    assert all(not (g > r * 1.3 and b > r * 1.2 and g > 80)
               for y in range(deactivated.height) for x in range(deactivated.width)
               for r, g, b, a in [deactivated.getpixel((x, y))] if a)
    print("Transiciones de embestida y apagado verificadas")


if __name__ == "__main__":
    main()
