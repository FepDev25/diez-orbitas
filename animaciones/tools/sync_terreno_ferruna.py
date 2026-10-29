"""Copia el atlas 16x16 aprobado y genera su TileSet técnico reproducible."""
import argparse
from pathlib import Path
import struct

PROJECT = Path(__file__).resolve().parents[1]
ART = PROJECT.parent / "art/ferruna/terreno/exports/ferruna_16.png"
DEST = PROJECT / "assets/ferruna_terreno"


def resource():
    lines = [
        '[gd_resource type="TileSet" load_steps=3 format=3]', '',
        '[ext_resource type="Texture2D" path="res://assets/ferruna_terreno/ferruna_16.png" id="1"]', '',
        '[sub_resource type="TileSetAtlasSource" id="Atlas"]',
        'texture = ExtResource("1")', 'texture_region_size = Vector2i(16, 16)',
    ]
    for index in range(64):
        key = f"{index % 8}:{index // 8}/0"
        lines.append(f"{key} = 0")
        # Colisiones de prueba explícitas, NO inferidas de la caja del PNG.
        height = 16 if index < 16 or 56 <= index <= 58 else 8 if 16 <= index <= 19 else 10 if 48 <= index <= 50 else 0
        if height:
            lines.append(f"{key}/physics_layer_0/polygon_0/points = PackedVector2Array(-8, -8, 8, -8, 8, {height - 8}, -8, {height - 8})")
    lines += ['', '[resource]', 'tile_size = Vector2i(16, 16)',
              'physics_layer_0/collision_layer = 1', 'physics_layer_0/collision_mask = 1',
              'sources/0 = SubResource("Atlas")', '']
    return '\n'.join(lines).encode()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    png = ART.read_bytes()
    assert png[:8] == b"\x89PNG\r\n\x1a\n"
    assert struct.unpack(">II", png[16:24]) == (128, 128)
    for name, data in [("ferruna_16.png", png), ("ferruna_16.tres", resource())]:
        target = DEST / name
        if args.check:
            assert target.read_bytes() == data, f"Desincronizado: {target}"
        else:
            DEST.mkdir(parents=True, exist_ok=True)
            target.write_bytes(data)
    print("Terreno 16×16: atlas exacto y TileSet de 64 celdas " + ("verificados." if args.check else "sincronizados."))


if __name__ == "__main__":
    main()
