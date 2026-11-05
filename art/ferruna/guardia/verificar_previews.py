"""Valida los exports de Pixelorama y genera previews, sin dibujar sprites."""
from pathlib import Path
import math
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
SOURCE = Image.open(ROOT.parent / "guardia.png").convert("RGBA")
PALETTE = set(SOURCE.get_flattened_data())
PADDED = Image.new("RGBA", (80, 48))
PADDED.paste(SOURCE, (24, 8))
EDGE = (26, 18, 16, 255)
MODES = {
    "idle": (4, 6, "Idle"),
    "walk": (8, 8, "Caminar"),
    "anticipation": (3, 8, "Preparacion"),
    "attack": (4, 12, "Estocada"),
    "recovery": (3, 10, "Recuperacion"),
    "hurt": (2, 10, "Dano"),
    "defeat": (8, 8, "Desarme"),
}


def preview(frame, scale=6):
    bg = Image.new("RGBA", frame.size, "#485156")
    bg.alpha_composite(frame)
    return bg.convert("RGB").resize((80 * scale, 48 * scale), Image.Resampling.NEAREST)


def save_gif(path, frames, fps):
    images = [preview(f) for f in frames]
    durations = [round(100 / f) * 10 for f in fps]
    images[0].save(path, save_all=True, append_images=images[1:],
                   duration=durations, loop=0, disposal=2)


def main():
    all_frames = {}
    for mode, (count, fps, label) in MODES.items():
        paths = sorted((ROOT / "frames").glob(f"guardia_{mode}_[0-9][0-9][0-9][0-9].png"))
        assert len(paths) == count, (mode, len(paths))
        assert (ROOT / f"guardia_{mode}.pxo").stat().st_size > 0
        sheet = Image.open(ROOT / "frames" / f"guardia_{mode}_spritesheet.png").convert("RGBA")
        assert sheet.size == (80 * count, 48)
        frames = []
        for i, path in enumerate(paths):
            frame = Image.open(path)
            assert frame.mode == "RGBA" and frame.size == (80, 48)
            assert set(frame.getchannel("A").get_flattened_data()) == {0, 255}
            assert set(frame.get_flattened_data()) <= PALETTE
            assert frame.tobytes() == sheet.crop((80 * i, 0, 80 * (i + 1), 48)).tobytes()
            bounds = frame.getbbox()
            assert 0 < bounds[0] and bounds[2] < 80 and bounds[1] > 0
            assert bounds[3] == 48, (mode, i, bounds)
            if mode != "defeat" or i < 5:
                assert all(frame.getpixel((x, 47))[3] == 0 or frame.getpixel((x, 47)) == EDGE for x in range(80))
            frames.append(frame)
        assert len({f.tobytes() for f in frames}) >= (3 if mode == "idle" else count)
        all_frames[mode] = frames
        cols = min(count, 3)
        contact = Image.new("RGB", (240 * cols, 166 * math.ceil(count / cols)), "#485156")
        draw = ImageDraw.Draw(contact)
        for i, frame in enumerate(frames):
            x, y = (i % cols) * 240, (i // cols) * 166
            scaled = frame.resize((240, 144), Image.Resampling.NEAREST)
            contact.paste(scaled, (x, y), scaled)
            draw.text((x + 6, y + 147), f"{label} {i + 1}", fill="#f2cd6e")
        contact.save(ROOT / "previews" / f"guardia_{mode}_contacto.png")
        save_gif(ROOT / "previews" / f"guardia_{mode}.gif", frames, [fps] * count)
        print(f"{mode}: {count} frames RGBA 80x48, paleta original, suelo, margen de lanza, PXO y atlas correctos.")

    assert all_frames["idle"][0].tobytes() == PADDED.tobytes()
    for mode, index in [("anticipation", 0), ("recovery", 2), ("hurt", 1)]:
        assert all_frames[mode][index].tobytes() == PADDED.tobytes(), (mode, "retorno al diseno aprobado")
    assert all_frames["anticipation"][-1].tobytes() == all_frames["attack"][0].tobytes()
    assert all_frames["attack"][-1].tobytes() == all_frames["recovery"][0].tobytes()
    assert all_frames["defeat"][0].tobytes() == all_frames["hurt"][0].tobytes()
    assert all_frames["attack"][1].getpixel((77, 28)) == (168, 164, 158, 255)
    assert all_frames["attack"][1].getbbox()[2] > all_frames["attack"][0].getbbox()[2]
    assert all_frames["defeat"][-1].getbbox()[1] > all_frames["idle"][0].getbbox()[1]

    # Solo preview: concatenar sin repetir las poses de enlace ya idénticas.
    combat = all_frames["anticipation"] + all_frames["attack"][1:] + all_frames["recovery"][1:]
    rates = [8] * 3 + [12] * 3 + [10] * 2
    save_gif(ROOT / "previews" / "guardia_combate_completo.gif", combat, rates)
    print("32 frames verificados. Estático intacto y transiciones preparación/ataque/recuperación exactas.")


if __name__ == "__main__":
    main()
