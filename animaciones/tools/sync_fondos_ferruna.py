"""Copia exactamente las diez capas aprobadas: A mina, B depósito."""
import argparse
from pathlib import Path
import struct

PROJECT = Path(__file__).resolve().parents[1]
SOURCE = PROJECT.parent / "art/ferruna/fondos/exports"
DEST = PROJECT / "assets/ferruna_fondos"
PARTS = ["atmosfera", "caverna", "industria", "cristales", "marco"]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    for variant in ["mineral", "industrial"]:
        for part in PARTS:
            name = f"{variant}_{part}.png"
            data = (SOURCE / name).read_bytes()
            assert data[:8] == b"\x89PNG\r\n\x1a\n"
            assert struct.unpack(">II", data[16:24]) == (640, 180)
            if args.check:
                assert (DEST / name).read_bytes() == data, name
            else:
                DEST.mkdir(parents=True, exist_ok=True)
                (DEST / name).write_bytes(data)
    print("Fondos Ferruna: diez capas " + ("verificadas." if args.check else "sincronizadas."))


if __name__ == "__main__":
    main()
