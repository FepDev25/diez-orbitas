"""Sincroniza únicamente los spritesheets aprobados de Brakk y la perforadora."""
from pathlib import Path
import argparse
import shutil
import struct

PROJECT = Path(__file__).resolve().parents[1]
ART = PROJECT.parent / "art" / "brakk" / "animaciones" / "frames"
ACTORS = {
    "brakk": ((28, 32), [
        ("idle", 4, 6, True), ("talk", 4, 6, True), ("capture", 4, 6, False),
    ]),
    "perforadora": ((96, 64), [
        ("idle", 4, 6, True), ("running", 4, 8, True),
        ("anticipation", 4, 8, False), ("charge", 4, 12, False),
        ("recovery", 4, 8, False), ("exposed", 4, 6, True),
        ("deactivate", 5, 6, False),
    ]),
}


def source_name(actor, name):
    # La primera exportación histórica tiene el sufijo duplicado en su nombre canónico.
    return "brakk_idle_spritesheet_spritesheet.png" if (actor, name) == ("brakk", "idle") else f"{actor}_{name}_spritesheet.png"


def spriteframes(actor, size, animations):
    width, height = size
    steps = 1 + len(animations) + sum(a[1] for a in animations)
    lines = [f'[gd_resource type="SpriteFrames" load_steps={steps} format=3]', ""]
    for index, (name, *_) in enumerate(animations, 1):
        lines.append(f'[ext_resource type="Texture2D" path="res://assets/{actor}/{actor}_{name}_spritesheet.png" id="{index}_{name}"]')
    lines.append("")
    for index, (name, count, *_) in enumerate(animations, 1):
        for frame in range(count):
            lines += [f'[sub_resource type="AtlasTexture" id="{name.title()}{frame}"]',
                      f'atlas = ExtResource("{index}_{name}")',
                      f'region = Rect2({width * frame}, 0, {width}, {height})', ""]
    entries = []
    for name, count, fps, loop in animations:
        frames = ', '.join(f'{{"duration": 1.0, "texture": SubResource("{name.title()}{i}")}}' for i in range(count))
        entries.append(f'{{\n"frames": [{frames}],\n"loop": {int(loop)},\n"name": &"{name}",\n"speed": {fps}.0\n}}')
    return "\n".join(lines + ["[resource]", "animations = [" + ", ".join(entries) + "]", ""])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verificar sin escribir archivos")
    args = parser.parse_args()
    for actor, (size, animations) in ACTORS.items():
        dest = PROJECT / "assets" / actor
        if not args.check:
            dest.mkdir(parents=True, exist_ok=True)
        for name, count, _, _ in animations:
            source = ART / source_name(actor, name)
            data = source.read_bytes()
            assert data[:8] == b"\x89PNG\r\n\x1a\n"
            assert struct.unpack(">II", data[16:24]) == (size[0] * count, size[1]), source
            target = dest / f"{actor}_{name}_spritesheet.png"
            if args.check:
                assert target.read_bytes() == data, target
            else:
                shutil.copy2(source, target)
        resource = dest / f"{actor}.tres"
        expected = spriteframes(actor, size, animations)
        if args.check:
            assert resource.read_text() == expected, resource
        else:
            resource.write_text(expected)
        print(f"{actor}: {len(animations)} spritesheets y SpriteFrames {'verificados' if args.check else 'sincronizados'}.")


if __name__ == "__main__":
    main()
