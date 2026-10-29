"""Verifica fuentes exportadas y genera previews de los NPC para revisión."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
ART = ROOT.parent
ACTORS = {
    "dorna": (ART / "ferruna/dorna_static.png", (28, 32), 27),
    "mara": (ART / "mara/mara_static.png", (32, 48), 34),
    "bixo": (ART / "bixo/bixo_static.png", (32, 40), 32),
    "ena": (ART / "ena/ena_static.png", (32, 48), 36),
    "veyr_rusk": (ART / "rusk/veyr_rusk_static.png", (32, 48), 36),
}


def connected_components(image):
    pixels = {(x, y) for y in range(image.height) for x in range(image.width)
              if image.getpixel((x, y))[3]}
    components = []
    while pixels:
        todo = [pixels.pop()]
        size = 0
        while todo:
            x, y = todo.pop()
            size += 1
            for point in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if point in pixels:
                    pixels.remove(point)
                    todo.append(point)
        components.append(size)
    return sorted(components, reverse=True)


def make_preview(path, frames, fps):
    bg = (53, 61, 63, 255)
    enlarged = []
    for frame in frames:
        canvas = Image.new("RGBA", frame.size, bg)
        canvas.alpha_composite(frame)
        enlarged.append(canvas.convert("RGB").resize((frame.width * 6, frame.height * 6), Image.Resampling.NEAREST))
    enlarged[0].save(path.with_name(path.name + "_6x.gif"), save_all=True,
                     append_images=enlarged[1:], duration=round(1000 / fps), loop=0, disposal=2)
    sheet = Image.new("RGB", (enlarged[0].width * len(enlarged), enlarged[0].height + 20), bg[:3])
    draw = ImageDraw.Draw(sheet)
    for index, frame in enumerate(enlarged):
        sheet.paste(frame, (index * frame.width, 20))
        draw.text((index * frame.width + 4, 2), str(index + 1), fill="white")
    sheet.save(path.with_name(path.name + "_contact.png"))


def main():
    for actor, (source_path, size, split) in ACTORS.items():
        source = Image.open(source_path).convert("RGBA")
        source_colors = {source.getpixel((x, y)) for y in range(source.height) for x in range(source.width)}
        assert source.size == size
        for action, count, fps in [("idle", 4, 6), ("gesture", 5, 8)]:
            name = f"{actor}_{action}"
            directory = ROOT / actor
            frames = [Image.open(directory / "frames" / f"{name}_{i:04}.png").convert("RGBA") for i in range(count)]
            atlas = Image.open(directory / "frames" / f"{name}_spritesheet.png").convert("RGBA")
            assert atlas.size == (size[0] * count, size[1]), name
            assert frames[0].tobytes() == source.tobytes(), name
            assert all(frame.size == size for frame in frames), name
            assert len({frame.tobytes() for frame in frames}) > 1, name
            assert action != "gesture" or frames[-1].tobytes() == source.tobytes(), name
            for i, frame in enumerate(frames):
                assert frame.tobytes() == atlas.crop((size[0] * i, 0, size[0] * (i + 1), size[1])).tobytes(), name
                assert set(frame.getchannel("A").tobytes()) <= {0, 255}, name
                assert {frame.getpixel((x, y)) for y in range(frame.height) for x in range(frame.width)} <= source_colors, name
                assert frame.crop((0, split, *size)).tobytes() == source.crop((0, split, *size)).tobytes(), name
                assert len(connected_components(frame)) == 1, (name, i, connected_components(frame))
            gif = Image.open(directory / "previews" / f"{name}.gif")
            assert gif.n_frames == count, name
            for i in range(count):
                gif.seek(i)
                assert abs(gif.info.get("duration", 0) - 1000 / fps) <= 10, name
            make_preview(directory / "previews" / name, frames, fps)
            print(f"{name}: {count} frames, atlas, paleta, apoyo y silueta conectada verificados")


if __name__ == "__main__":
    main()
