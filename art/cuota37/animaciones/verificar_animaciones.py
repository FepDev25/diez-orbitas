"""Comprueba los exports de Pixelorama y genera previews sin alterar el arte."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
SOURCE = ROOT.parent / "cuota37_static.png"
SIZE = (64, 32)
OFFSET = (16, 0)
SPECS = {"cruise": (4, 8), "boost": (6, 10)}


def show(name, frames, fps):
    background = (32, 40, 50, 255)
    views = []
    for frame in frames:
        img = Image.new("RGBA", SIZE, background)
        img.alpha_composite(frame)
        views.append(img.convert("RGB").resize((SIZE[0] * 6, SIZE[1] * 6), Image.Resampling.NEAREST))
    target = ROOT / "previews" / f"cuota37_{name}"
    views[0].save(target.with_name(target.name + "_6x.gif"), save_all=True,
                  append_images=views[1:], duration=round(1000 / fps), loop=0, disposal=2)
    sheet = Image.new("RGB", (views[0].width * len(views), views[0].height + 18), background[:3])
    painter = ImageDraw.Draw(sheet)
    for i, view in enumerate(views):
        sheet.paste(view, (i * view.width, 18))
        painter.text((i * view.width + 4, 2), str(i + 1), fill="white")
    sheet.save(target.with_name(target.name + "_contact.png"))


def main():
    source = Image.open(SOURCE).convert("RGBA")
    assert source.size == (48, 32)
    palette = {source.getpixel((x, y)) for y in range(source.height) for x in range(source.width)}
    animations = {}
    for name, (count, fps) in SPECS.items():
        prefix = f"cuota37_{name}"
        frames = [Image.open(ROOT / "frames" / f"{prefix}_{i:04}.png").convert("RGBA") for i in range(count)]
        atlas = Image.open(ROOT / "frames" / f"{prefix}_spritesheet.png").convert("RGBA")
        assert atlas.size == (SIZE[0] * count, SIZE[1]), prefix
        assert len({f.tobytes() for f in frames}) >= 4, prefix
        for y in (12, 23):
            assert len({frame.crop((0, y - 1, 17, y + 2)).tobytes() for frame in frames}) >= 4, (prefix, y)
        for i, frame in enumerate(frames):
            assert frame.size == SIZE
            assert frame.tobytes() == atlas.crop((SIZE[0] * i, 0, SIZE[0] * (i + 1), SIZE[1])).tobytes(), (prefix, i)
            assert set(frame.getchannel("A").tobytes()) <= {0, 255}, (prefix, i)
            assert {frame.getpixel((x, y)) for y in range(SIZE[1]) for x in range(SIZE[0])} <= palette, (prefix, i)
            assert frame.getchannel("A").getbbox()[0] > 0, (prefix, i, "escape recortado")
            # Los píxeles opacos de la nave original nunca cambian ni se desplazan.
            for y in range(source.height):
                for x in range(source.width):
                    pixel = source.getpixel((x, y))
                    if pixel[3]:
                        assert frame.getpixel((x + OFFSET[0], y)) == pixel, (prefix, i, x, y)
            # Ambas estelas alcanzan la tobera, sin un hueco transparente.
            assert all(frame.getpixel((x, y))[3] for x, y in [(17, 12), (18, 12), (16, 23), (17, 23)]), (prefix, i)
        gif = Image.open(ROOT / "previews" / f"{prefix}.gif")
        assert gif.n_frames == count, prefix
        for i in range(count):
            gif.seek(i)
            assert abs(gif.info.get("duration", 0) - 1000 / fps) <= 10, prefix
        animations[name] = frames
        show(name, frames, fps)
        print(f"{prefix}: {count} frames, casco intacto, motores unidos, atlas y transparencia verificados")
    assert animations["cruise"][0].tobytes() == animations["boost"][0].tobytes()
    assert animations["boost"][-1].tobytes() == animations["cruise"][0].tobytes()
    print("Enlaces de vuelo a impulso y regreso exactos")


if __name__ == "__main__":
    main()
