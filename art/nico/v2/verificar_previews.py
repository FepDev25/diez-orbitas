"""Comprueba los PNG exportados de Pixelorama y genera previews, sin tocar los sprites."""
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
BASE = Image.open(ROOT / "nico_static_v2.png").convert("RGBA")
PALETTE = set(BASE.get_flattened_data())

for name, count, fps in [("idle", 4, 6), ("walk", 8, 10)]:
    stem = f"nico_{name}_v2"
    paths = sorted((ROOT / "frames").glob(f"{stem}_[0-9][0-9][0-9][0-9].png"))
    assert len(paths) == count
    assert (ROOT / f"{stem}.pxo").stat().st_size > 0
    frames = [Image.open(path).convert("RGBA") for path in paths]
    sheet = Image.open(ROOT / "frames" / f"{stem}_spritesheet.png").convert("RGBA")
    assert sheet.size == (32 * count, 48)
    for index, frame in enumerate(frames):
        assert frame.size == (32, 48)
        assert set(frame.getchannel("A").get_flattened_data()) == {0, 255}
        assert set(frame.get_flattened_data()) <= PALETTE
        assert frame.tobytes() == sheet.crop((32 * index, 0, 32 * (index + 1), 48)).tobytes()
        if name == "idle":
            assert frame.crop((0, 30, 32, 48)).tobytes() == BASE.crop((0, 30, 32, 48)).tobytes()
        else:
            assert frame.getchannel("A").getbbox()[3] == 48  # suelo fijo, outline en y47
    assert len({frame.tobytes() for frame in frames}) >= (3 if name == "idle" else 8)
    if name == "idle":
        assert frames[0].tobytes() == BASE.tobytes()

    previews = []
    for frame in frames:
        bg = Image.new("RGBA", (32, 48), "#485156")
        bg.alpha_composite(frame)
        previews.append(bg.convert("RGB").resize((192, 288), Image.Resampling.NEAREST))
    # GIF solo de revisión: su temporización está limitada a centésimas.
    durations = [170, 160, 170, 170] if name == "idle" else [100] * count
    previews[0].save(ROOT / "previews" / f"{stem}.gif", save_all=True,
                     append_images=previews[1:], duration=durations, loop=0, disposal=2)
    contact = Image.new("RGB", (4 * 128, ((count + 3) // 4) * 212), "#485156")
    draw = ImageDraw.Draw(contact)
    for index, frame in enumerate(frames):
        x, y = (index % 4) * 128, (index // 4) * 212
        scaled = frame.resize((128, 192), Image.Resampling.NEAREST)
        contact.paste(scaled, (x, y), scaled)
        draw.text((x + 4, y + 194), f"{name} {index + 1}", fill="#f1dfb1")
    contact.save(ROOT / "previews" / f"{stem}_contacto.png")
    print(f"{name}: {count} frames RGBA 32x48, {fps} FPS; paleta y spritesheet correctos.")

print("Idle: pies y anclaje fijos. Walk: suelo constante y 8 poses diferentes.")
