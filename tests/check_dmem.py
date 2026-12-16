#!/usr/bin/env python3
"""Run Logisim testbench on cpu/miniCPU.circ and verify the 30 expected DMEM words."""

from pathlib import Path
import shutil
import subprocess
import sys


EXPECTED_DMEM = [
    (0x00, "00000029", "addi: 51 + (-10) = 41"),
    (0x04, "ffffffff", "addi: -1"),
    (0x08, "00000400", "addi: imm 0x400"),
    (0x0C, "00000000", "addi: -7 + 7 = 0"),
    (0x10, "fffffeff", "sw: -257"),
    (0x14, "00000011", "sw: 17"),
    (0x18, "fffffffb", "sw: -5"),
    (0x1C, "00000123", "sw: 0x123"),
    (0x20, "00000038", "add: 51 + 5 = 56"),
    (0x24, "00000000", "add: -7 + 7 = 0"),
    (0x28, "0000002e", "sub: 51 - 5 = 46"),
    (0x2C, "fffffff2", "sub: -7 - 7 = -14"),
    (0x30, "00000001", "and: 51 & 5 = 1"),
    (0x34, "00000033", "and: 0xfffffeff & 51"),
    (0x38, "00000003", "andi: 51 & 3 = 3"),
    (0x3C, "000000ff", "andi: 0xfffffeff & 0x0ff"),
    (0x40, "00000037", "or: 51 | 5 = 55"),
    (0x44, "fffffffb", "or: 51 | -7"),
    (0x48, "00000335", "ori: 5 | 0x330"),
    (0x4C, "ffffffff", "ori: 0 | -1"),
    (0x50, "00000001", "slt: -7 < 7"),
    (0x54, "00000000", "slt: 7 < -7"),
    (0x58, "00000001", "slti: -7 < 0"),
    (0x5C, "00000000", "slti: 1 < 0"),
    (0x60, "fffffeff", "lw: from 0x10"),
    (0x64, "fffffffb", "lw: from 0x18"),
    (0x68, "00000001", "bne: taken"),
    (0x6C, "00000000", "bne: not taken"),
    (0x70, "0000010c", "jal: first link address"),
    (0x74, "00000118", "jal: second link address"),
]


def parse_dmem_img(img_path: Path) -> list:
    words = []
    for line in img_path.read_text(encoding="utf-8").splitlines():
        line = line.strip()
        if not line or line.startswith("v3.0") or line.startswith("v2.0") or line.startswith("#"):
            continue
        for token in line.split():
            if "*" in token:
                count_str, val = token.split("*", 1)
                words.extend([val.lower().zfill(8)] * int(count_str))
            else:
                words.append(token.lower().zfill(8))
    return words


def main() -> int:
    repo_root = Path(__file__).resolve().parent.parent
    circ_path = repo_root / "cpu" / "miniCPU.circ"
    img_path = repo_root / "tests" / "dmem.img"

    if len(sys.argv) == 2:
        img_path = Path(sys.argv[1])
    else:
        logisim = shutil.which("logisim-evolution") or shutil.which("logisim-evolution.exe")
        if not logisim:
            print("logisim-evolution not found in PATH. Pass an existing dmem.img as argv[1].", file=sys.stderr)
            return 2
        cmd = [
            logisim,
            "--toplevel-circuit",
            "testbench",
            "--tty",
            "table",
            "--save",
            str(img_path),
            str(circ_path),
        ]
        proc = subprocess.run(cmd, capture_output=True, text=True)
        if proc.returncode != 0 or not img_path.exists():
            print(f"Logisim simulation failed (exit {proc.returncode}):", file=sys.stderr)
            if proc.stderr:
                print(proc.stderr.strip(), file=sys.stderr)
            return 1

    words = parse_dmem_img(img_path)
    passed = 0
    for idx, (addr, expected, desc) in enumerate(EXPECTED_DMEM):
        actual = words[idx] if idx < len(words) else "<missing>"
        if actual == expected:
            passed += 1
        else:
            print(f"[FAIL] 0x{addr:02x} ({desc}): expected {expected}, actual {actual}")

    print(f"\nResult: {passed}/{len(EXPECTED_DMEM)} DMEM words matched.")
    return 0 if passed == len(EXPECTED_DMEM) else 1


if __name__ == "__main__":
    raise SystemExit(main())
