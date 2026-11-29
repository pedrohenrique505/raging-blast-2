#!/usr/bin/env python3
"""Extract files from a Dragon Ball: Raging Blast 2 (Xbox 360) ISO image.

Supports raw XISO (offset 0x0), XGD2 Redump ISOs (offset 0x0FD90000),
and XGD3 Redump ISOs (offset 0x02080000).
"""

from __future__ import annotations

import argparse
import os
import struct
import sys
from pathlib import Path

XDVDFS_MAGIC = b"MICROSOFT*XBOX*MEDIA"
SECTOR_SIZE = 2048
CANDIDATE_OFFSETS = (
    ("Raw XISO", 0x00000000),
    ("XGD2", 0x0FD90000),
    ("XGD3", 0x02080000),
    ("XGD1", 0x18300000),
)


def detect_partition_offset(f) -> tuple[str, int]:
    for label, offset in CANDIDATE_OFFSETS:
        f.seek(offset + 32 * SECTOR_SIZE)
        if f.read(len(XDVDFS_MAGIC)) == XDVDFS_MAGIC:
            return label, offset
    raise ValueError("Could not find XDVDFS magic (MICROSOFT*XBOX*MEDIA) in ISO")


def iter_entries(f, base_offset: int, sector: int, size: int, prefix: str = ""):
    if size == 0:
        return
    f.seek(base_offset + sector * SECTOR_SIZE)
    data = f.read(size)

    def walk(node_offset: int):
        if node_offset == 0xFFFF or node_offset * 4 >= len(data):
            return
        pos = node_offset * 4
        left, right, fsec, fsize, attr, namelen = struct.unpack_from("<HHIIBB", data, pos)
        name = data[pos + 14 : pos + 14 + namelen].decode("latin1")
        if left:
            yield from walk(left)
        rel_path = f"{prefix}/{name}" if prefix else name
        is_dir = bool(attr & 0x10)
        yield (rel_path, is_dir, fsec, fsize)
        if is_dir:
            yield from iter_entries(f, base_offset, fsec, fsize, rel_path)
        if right:
            yield from walk(right)

    yield from walk(0)


def extract_file(f, base_offset: int, sector: int, size: int, dst: Path) -> None:
    dst.parent.mkdir(parents=True, exist_ok=True)
    f.seek(base_offset + sector * SECTOR_SIZE)
    remaining = size
    chunk_size = 4 * 1024 * 1024
    with open(dst, "wb") as out:
        while remaining > 0:
            chunk = f.read(min(chunk_size, remaining))
            if not chunk:
                raise EOFError(f"Unexpected EOF while writing {dst}")
            out.write(chunk)
            remaining -= len(chunk)


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract Xbox 360 XDVDFS ISO contents.")
    parser.add_argument("iso", type=Path, help="Path to the Xbox 360 ISO file")
    parser.add_argument(
        "-o",
        "--output",
        type=Path,
        default=Path("game"),
        help="Destination directory (default: ./game)",
    )
    parser.add_argument(
        "--only-xex",
        action="store_true",
        help="Extract only .xex executables (fast, for reverse engineering setup)",
    )
    parser.add_argument(
        "--list",
        action="store_true",
        help="List ISO contents without extracting",
    )
    args = parser.parse_args()

    if not args.iso.is_file():
        print(f"Error: ISO not found: {args.iso}", file=sys.stderr)
        return 1

    with open(args.iso, "rb") as f:
        label, base_offset = detect_partition_offset(f)
        f.seek(base_offset + 32 * SECTOR_SIZE)
        hdr = f.read(SECTOR_SIZE)
        root_sector, root_size = struct.unpack_from("<II", hdr, 20)
        print(f"Detected {label} partition at 0x{base_offset:08X} (root sector={root_sector}, size={root_size})")

        extracted = 0
        for rel_path, is_dir, fsec, fsize in iter_entries(f, base_offset, root_sector, root_size):
            if args.list:
                kind = "DIR " if is_dir else "FILE"
                print(f"{kind} {fsize:12d}  {rel_path}")
                continue
            if is_dir:
                continue
            if args.only_xex and not rel_path.lower().endswith(".xex"):
                continue
            dst = args.output / rel_path
            print(f"Extracting {rel_path} ({fsize:,} bytes) -> {dst}")
            extract_file(f, base_offset, fsec, fsize, dst)
            extracted += 1

    if not args.list:
        print(f"Done. Extracted {extracted} file(s) into {args.output}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
