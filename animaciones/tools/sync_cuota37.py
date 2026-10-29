"""Sincroniza los spritesheets aprobados de vuelo e impulso de La Cuota 37."""
from pathlib import Path
import argparse
import shutil
import struct
import sys

sys.dont_write_bytecode = True
from sync_brakk import spriteframes

PROJECT = Path(__file__).resolve().parents[1]
ART = PROJECT.parent / "art" / "cuota37" / "animaciones" / "frames"
DEST = PROJECT / "assets" / "cuota37"
SIZE = (64, 32)
ANIMATIONS = [("cruise", 4, 8, True), ("boost", 6, 10, False)]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verificar sin escribir archivos")
    args = parser.parse_args()
    if not args.check:
        DEST.mkdir(parents=True, exist_ok=True)
    for name, count, _, _ in ANIMATIONS:
        filename = f"cuota37_{name}_spritesheet.png"
        source = ART / filename
        data = source.read_bytes()
        assert data[:8] == b"\x89PNG\r\n\x1a\n"
        assert struct.unpack(">II", data[16:24]) == (SIZE[0] * count, SIZE[1]), source
        target = DEST / filename
        if args.check:
            assert target.read_bytes() == data, target
        else:
            shutil.copy2(source, target)
    resource = DEST / "cuota37.tres"
    expected = spriteframes("cuota37", SIZE, ANIMATIONS)
    if args.check:
        assert resource.read_text() == expected, resource
    else:
        resource.write_text(expected)
    print(f"Cuota 37: 2 spritesheets y SpriteFrames {'verificados' if args.check else 'sincronizados'}.")


if __name__ == "__main__":
    main()
