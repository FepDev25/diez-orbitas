"""Sincroniza exports aprobados y genera el SpriteFrames estático de Nico V2."""
from pathlib import Path
import argparse
import shutil
import struct

PROJECT = Path(__file__).resolve().parents[1]
ART = PROJECT.parent / "art" / "nico" / "v2"
DEST = PROJECT / "assets" / "nico_v2"
# nombre, frames, FPS, bucle de recurso, carpeta fuente
ANIMATIONS = [
    ("idle", 4, 6, True, ART / "frames"),
    ("walk", 8, 10, True, ART / "frames"),
    ("run", 8, 14, True, ART / "gameplay" / "frames"),
    ("jump", 4, 8, False, ART / "gameplay" / "frames"),
    ("attack", 5, 12, False, ART / "gameplay" / "frames"),
    ("dodge", 6, 12, False, ART / "gameplay" / "frames"),
    ("hurt", 2, 10, False, ART / "gameplay" / "frames"),
]


def spriteframes():
    steps = 1 + len(ANIMATIONS) + sum(a[1] for a in ANIMATIONS)
    lines = [f'[gd_resource type="SpriteFrames" load_steps={steps} format=3]', ""]
    for index, (name, *_) in enumerate(ANIMATIONS, 1):
        lines += [f'[ext_resource type="Texture2D" path="res://assets/nico_v2/nico_{name}_v2_spritesheet.png" id="{index}_{name}"]']
    lines += [""]
    for index, (name, count, *_) in enumerate(ANIMATIONS, 1):
        for frame in range(count):
            lines += [f'[sub_resource type="AtlasTexture" id="{name.title()}{frame}"]',
                      f'atlas = ExtResource("{index}_{name}")',
                      f'region = Rect2({32 * frame}, 0, 32, 48)', ""]
    entries = []
    for name, count, fps, loop, _ in ANIMATIONS:
        frames = ', '.join(f'{{"duration": 1.0, "texture": SubResource("{name.title()}{i}")}}' for i in range(count))
        entries.append(f'{{\n"frames": [{frames}],\n"loop": {int(loop)},\n"name": &"{name}",\n"speed": {fps}.0\n}}')
    lines += ["[resource]", "animations = [" + ", ".join(entries) + "]", ""]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verificar sin escribir archivos")
    args = parser.parse_args()
    for name, count, _, _, source in ANIMATIONS:
        filename = f"nico_{name}_v2_spritesheet.png"
        original = source / filename
        data = original.read_bytes()
        assert data[:8] == b"\x89PNG\r\n\x1a\n"
        assert struct.unpack(">II", data[16:24]) == (32 * count, 48), original
        if args.check:
            assert (DEST / filename).read_bytes() == data, filename
        else:
            shutil.copy2(original, DEST / filename)
    resource = DEST / "nico_v2.tres"
    if args.check:
        assert resource.read_text() == spriteframes(), resource
    else:
        resource.write_text(spriteframes())
    print("Nico V2: 7 spritesheets canónicos y SpriteFrames verificados." if args.check
          else "Nico V2: 7 spritesheets sincronizados y SpriteFrames generado.")


if __name__ == "__main__":
    main()
