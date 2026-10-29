"""Sincroniza los spritesheets aprobados de Dorna y los NPC del hub."""
from pathlib import Path
import argparse
import shutil
import struct
import sys

sys.dont_write_bytecode = True
from sync_brakk import spriteframes

PROJECT = Path(__file__).resolve().parents[1]
ART = PROJECT.parent / "art" / "npc_ferruna_hub"
ACTORS = {"dorna": (28, 32), "mara": (32, 48), "bixo": (32, 40),
          "ena": (32, 48), "veyr_rusk": (32, 48)}
ANIMATIONS = [("idle", 4, 6, True), ("gesture", 5, 8, False)]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verificar sin escribir archivos")
    args = parser.parse_args()
    for actor, size in ACTORS.items():
        dest = PROJECT / "assets" / actor
        if not args.check:
            dest.mkdir(parents=True, exist_ok=True)
        for name, count, _, _ in ANIMATIONS:
            filename = f"{actor}_{name}_spritesheet.png"
            source = ART / actor / "frames" / filename
            data = source.read_bytes()
            assert data[:8] == b"\x89PNG\r\n\x1a\n"
            assert struct.unpack(">II", data[16:24]) == (size[0] * count, size[1]), source
            target = dest / filename
            if args.check:
                assert target.read_bytes() == data, target
            else:
                shutil.copy2(source, target)
        resource = dest / f"{actor}.tres"
        expected = spriteframes(actor, size, ANIMATIONS)
        if args.check:
            assert resource.read_text() == expected, resource
        else:
            resource.write_text(expected)
        print(f"{actor}: 2 spritesheets y SpriteFrames {'verificados' if args.check else 'sincronizados'}.")


if __name__ == "__main__":
    main()
