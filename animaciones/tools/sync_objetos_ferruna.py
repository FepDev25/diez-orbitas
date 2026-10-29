"""Sincroniza diseños aprobados de objetos de Ferruna para el visor visual."""
from pathlib import Path
import argparse
import shutil
import struct

PROJECT = Path(__file__).resolve().parents[1]
ART = PROJECT.parent / "art" / "ferruna" / "objetos" / "frames"
DEST = PROJECT / "assets" / "ferruna_objetos"
SPECS = {
    "nucleo": (16, 24), "cargamento": (48, 28), "caja": (24, 24),
    "compuerta_inactivo": (48, 64), "compuerta_activo": (48, 64),
    "panel_inactivo": (16, 24), "panel_activo": (16, 24),
    "acceso_inactivo": (16, 24), "acceso_activo": (16, 24),
    "ascensor": (64, 20), "lampara": (16, 24), "senal": (16, 20),
    "indicador": (12, 12), "tuberia": (48, 16),
    "tuberia_codo": (16, 16), "tuberia_t": (16, 16),
}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true", help="Verificar sin escribir archivos")
    args = parser.parse_args()
    if not args.check:
        DEST.mkdir(parents=True, exist_ok=True)
    for name, size in SPECS.items():
        filename = f"ferruna_{name}.png"
        source = ART / filename
        data = source.read_bytes()
        assert data[:8] == b"\x89PNG\r\n\x1a\n"
        assert struct.unpack(">II", data[16:24]) == size, source
        target = DEST / filename
        if args.check:
            assert target.read_bytes() == data, target
        else:
            shutil.copy2(source, target)
    print(f"Objetos de Ferruna: {len(SPECS)} PNG {'verificados' if args.check else 'sincronizados'}.")


if __name__ == "__main__":
    main()
