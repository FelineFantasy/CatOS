#!/usr/bin/env python3
"""Assemble CatOS and validate the boot signature and image layout."""

import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    with tempfile.TemporaryDirectory() as tmp:
        boot = Path(tmp) / "boot.bin"
        kernel = Path(tmp) / "kernel.bin"

        for source, output in ((ROOT / "src/boot.asm", boot), (ROOT / "src/kernel.asm", kernel)):
            subprocess.run(["nasm", "-f", "bin", str(source), "-o", str(output)], check=True)

        boot_bytes = boot.read_bytes()
        kernel_bytes = kernel.read_bytes()

        if len(boot_bytes) != 512:
            print(f"boot.bin must be 512 bytes, got {len(boot_bytes)}", file=sys.stderr)
            return 1

        if boot_bytes[-2:] != b"\x55\xAA":
            print("boot.bin is missing the 0xAA55 boot signature", file=sys.stderr)
            return 1

        if len(kernel_bytes) != 2048:
            print(f"kernel.bin must be 2048 bytes, got {len(kernel_bytes)}", file=sys.stderr)
            return 1

        image = ROOT / "os.img"
        if image.exists():
            data = image.read_bytes()
            if data[:512] != boot_bytes or data[512:2560] != kernel_bytes:
                print("os.img does not start with the current boot.bin + kernel.bin", file=sys.stderr)
                return 1

    print("image checks passed")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
