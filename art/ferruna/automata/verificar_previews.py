"""Comprueba los exports reales de Pixelorama y genera solo vistas de revisión."""
from pathlib import Path
import math
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent
SOURCE = Image.open(ROOT.parent / "automata_carga.png").convert("RGBA")
PALETTE = set(SOURCE.get_flattened_data())
ENERGY = {(40, 157, 148, 255), (71, 212, 190, 255), (184, 245, 220, 255)}
EDGE = (33, 28, 26, 255)
PADDED = Image.new("RGBA", (48, 40))
PADDED.paste(SOURCE, (12, 8))
MODES = {
    "idle": (4, 6, "Reposo"),
    "move": (4, 10, "Desplazar"),
    "anticipation": (3, 8, "Preparacion"),
    "attack": (5, 12, "Pinza"),
    "recovery": (3, 10, "Recuperar"),
    "hurt": (2, 10, "Dano"),
    "deactivate": (5, 8, "Desactivar"),
}


def preview(frame):
    bg = Image.new("RGBA", frame.size, "#485156")
    bg.alpha_composite(frame)
    return bg.convert("RGB").resize((384, 320), Image.Resampling.NEAREST)


def save_gif(path, frames, rates):
    images = [preview(frame) for frame in frames]
    images[0].save(path, save_all=True, append_images=images[1:], loop=0,
                   duration=[round(100 / fps) * 10 for fps in rates], disposal=2)


def main():
    all_frames = {}
    for mode, (count, fps, label) in MODES.items():
        paths = sorted((ROOT / "frames").glob(f"automata_{mode}_[0-9][0-9][0-9][0-9].png"))
        assert len(paths) == count, (mode, len(paths))
        assert (ROOT / f"automata_{mode}.pxo").stat().st_size > 0
        sheet = Image.open(ROOT / "frames" / f"automata_{mode}_spritesheet.png").convert("RGBA")
        assert sheet.size == (48 * count, 40)
        frames = []
        for i, path in enumerate(paths):
            frame = Image.open(path)
            assert frame.mode == "RGBA" and frame.size == (48, 40)
            assert set(frame.getchannel("A").get_flattened_data()) == {0, 255}
            assert set(frame.get_flattened_data()) <= PALETTE
            assert frame.tobytes() == sheet.crop((48 * i, 0, 48 * (i + 1), 40)).tobytes()
            bounds = frame.getbbox()
            assert bounds[0] > 0 and bounds[1] > 0 and bounds[2] < 48
            assert bounds[3] == 39, (mode, i, bounds)
            assert all(frame.getpixel((x, 39))[3] == 0 for x in range(48))
            assert all(frame.getpixel((x, 38))[3] == 0 or frame.getpixel((x, 38)) == EDGE for x in range(48))
            assert frame.crop((0, 37, 48, 40)).tobytes() == PADDED.crop((0, 37, 48, 40)).tobytes()
            frames.append(frame)
        assert len({f.tobytes() for f in frames}) >= (3 if mode == "idle" else count)
        all_frames[mode] = frames
        cols = min(count, 3)
        contact = Image.new("RGB", (192 * cols, 180 * math.ceil(count / cols)), "#485156")
        draw = ImageDraw.Draw(contact)
        for i, frame in enumerate(frames):
            x, y = (i % cols) * 192, (i // cols) * 180
            scaled = frame.resize((192, 160), Image.Resampling.NEAREST)
            contact.paste(scaled, (x, y), scaled)
            draw.text((x + 5, y + 162), f"{label} {i + 1}", fill="#f0c878")
        contact.save(ROOT / "previews" / f"automata_{mode}_contacto.png")
        save_gif(ROOT / "previews" / f"automata_{mode}.gif", frames, [fps] * count)
        print(f"{mode}: {count} frames RGBA 48x40; paleta, margen, suelo, PXO y atlas verificados.")

    assert all_frames["idle"][0].tobytes() == PADDED.tobytes()
    for mode, index in [("anticipation", 0), ("recovery", 2), ("hurt", 1)]:
        assert all_frames[mode][index].tobytes() == PADDED.tobytes()
    assert all_frames["anticipation"][-1].tobytes() == all_frames["attack"][0].tobytes()
    assert all_frames["attack"][-1].tobytes() == all_frames["recovery"][0].tobytes()
    assert all_frames["deactivate"][0].tobytes() == all_frames["hurt"][0].tobytes()
    assert all_frames["attack"][1].getbbox()[2] > all_frames["attack"][0].getbbox()[2]
    # La mordaza superior baja y la inferior sube al cerrar: no escalar la pinza.
    assert all_frames["attack"][1].getpixel((43, 21)) == (170, 169, 155, 255)
    assert all_frames["attack"][2].getpixel((43, 26)) == (170, 169, 155, 255)
    assert all_frames["attack"][2].getpixel((43, 28)) == (118, 119, 113, 255)
    for frame in all_frames["move"]:
        assert frame.crop((16, 33, 30, 37)).tobytes() != PADDED.crop((16, 33, 30, 37)).tobytes()
    for frame in all_frames["deactivate"][-2:]:
        assert not set(frame.get_flattened_data()) & ENERGY

    combat = all_frames["anticipation"] + all_frames["attack"][1:] + all_frames["recovery"][1:]
    save_gif(ROOT / "previews" / "automata_combate_completo.gif", combat, [8] * 3 + [12] * 4 + [10] * 2)
    print("26 frames comprobados; transiciones exactas, orugas activas y apagado sin energía teal.")


if __name__ == "__main__":
    main()
