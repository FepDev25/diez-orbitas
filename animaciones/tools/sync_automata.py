"""Sincroniza los siete exports aprobados del autómata y genera su SpriteFrames."""
from pathlib import Path
import argparse
import shutil
import struct

PROJECT = Path(__file__).resolve().parents[1]
ART = PROJECT.parent / "art" / "ferruna" / "automata" / "frames"
DEST = PROJECT / "assets" / "automata"
# nombre, frames, FPS, bucle del recurso
ANIMATIONS = [
    ("idle", 4, 6, True),
    ("move", 4, 10, True),
    ("anticipation", 3, 8, False),
    ("attack", 5, 12, False),
    ("recovery", 3, 10, False),
    ("hurt", 2, 10, False),
    ("deactivate", 5, 8, False),
]


def spriteframes():
    steps = 1 + len(ANIMATIONS) + sum(a[1] for a in ANIMATIONS)
    lines = [f'[gd_resource type="SpriteFrames" load_steps={steps} format=3]', ""]
    for index, (name, *_) in enumerate(ANIMATIONS, 1):
        lines += [f'[ext_resource type="Texture2D" path="res://assets/automata/automata_{name}_spritesheet.png" id="{index}_{name}"]']
    lines += [""]
    for index, (name, count, *_) in enumerate(ANIMATIONS, 1):
        for frame in range(count):
            lines += [f'[sub_resource type="AtlasTexture" id="{name.title()}{frame}"]',
                      f'atlas = ExtResource("{index}_{name}")',
                      f'region = Rect2({48 * frame}, 0, 48, 40)', ""]
    entries = []
    for name, count, fps, loop in ANIMATIONS:
        frames = ', '.join(f'{{"duration": 1.0, "texture": SubResource("{name.title()}{i}")}}' for i in range(count))
        entries.append(f'{{\n"frames": [{frames}],\n"loop": {int(loop)},\n"name": &"{name}",\n"speed": {fps}.0\n}}')
    lines += ["[resource]", "animations = [" + ", ".join(entries) + "]", ""]
    return "\n".join(lines)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verificar sin escribir archivos")
    args = parser.parse_args()
    if not args.check:
        DEST.mkdir(parents=True, exist_ok=True)
    for name, count, _, _ in ANIMATIONS:
        filename = f"automata_{name}_spritesheet.png"
        original = ART / filename
        data = original.read_bytes()
        assert data[:8] == b"\x89PNG\r\n\x1a\n"
        assert struct.unpack(">II", data[16:24]) == (48 * count, 40), original
        if args.check:
            assert (DEST / filename).read_bytes() == data, filename
        else:
            shutil.copy2(original, DEST / filename)
    resource = DEST / "automata.tres"
    if args.check:
        assert resource.read_text() == spriteframes(), resource
    else:
        resource.write_text(spriteframes())
    print("Autómata: 7 spritesheets canónicos y SpriteFrames verificados." if args.check
          else "Autómata: 7 spritesheets sincronizados y SpriteFrames generado.")


if __name__ == "__main__":
    main()
