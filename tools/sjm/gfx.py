"""The game's RLE codec, and NES tile rendering for verifying what it produces.

The decompressor at bank 5 $8217 walks a source block, writing bytes straight to
PPUDATA. It is driven entirely by a source length, not an output length: a helper at
$8254 advances the source pointer and decrements a 16-bit counter, and the moment that
counter hits zero the routine returns, mid-run if need be. ``decompress`` below mirrors
that exactly, including stopping mid-run.

Control byte c:
    c < $80   the next c+1 bytes are literals
    c >= $80  the next byte is repeated 257-c times

Every emitted byte has $08 added to it. Every caller found so far sets $08 to zero
before entering, so the bias is only interesting if a caller turns up that does not.
"""

from __future__ import annotations

import struct
import zlib


def decompress(src: bytes, start: int, length: int, bias: int = 0) -> bytes:
    """Expand ``length`` source bytes starting at ``start``. Returns what reaches PPUDATA."""
    out = bytearray()
    i, remaining = start, length

    def take() -> int | None:
        nonlocal i, remaining
        if remaining <= 0:
            return None
        b = src[i]
        i += 1
        remaining -= 1
        return b

    while True:
        control = take()
        if control is None:
            break
        if control < 0x80:
            for _ in range(control + 1):
                b = take()
                if b is None:
                    return bytes(out)
                out.append((b + bias) & 0xFF)
        else:
            b = take()
            if b is None:
                return bytes(out)
            out.extend([(b + bias) & 0xFF] * (257 - control))
    return bytes(out)


def tiles_to_pixels(chr_data: bytes, columns: int = 16) -> tuple[int, int, list[list[int]]]:
    """Decode 2bpp NES tiles into a grid of 0-3 colour indices."""
    count = len(chr_data) // 16
    rows = (count + columns - 1) // columns
    width, height = columns * 8, rows * 8
    pixels = [[0] * width for _ in range(height)]

    for t in range(count):
        tile = chr_data[t * 16 : t * 16 + 16]
        ox, oy = (t % columns) * 8, (t // columns) * 8
        for y in range(8):
            plane0, plane1 = tile[y], tile[y + 8]
            for x in range(8):
                bit = 7 - x
                pixels[oy + y][ox + x] = ((plane0 >> bit) & 1) | (((plane1 >> bit) & 1) << 1)
    return width, height, pixels


PALETTE = [(0x1A, 0x1A, 0x2E), (0x55, 0x6C, 0x9E), (0xA8, 0xC0, 0xE0), (0xFF, 0xFF, 0xFF)]


def write_png(path, chr_data: bytes, columns: int = 16, scale: int = 2) -> tuple[int, int]:
    """Write a tile sheet as a PNG, with no third-party dependencies."""
    width, height, pixels = tiles_to_pixels(chr_data, columns)

    raw = bytearray()
    for row in pixels:
        for _ in range(scale):
            raw.append(0)  # PNG filter type 0
            for value in row:
                raw.extend(bytes(PALETTE[value]) * scale)

    def chunk(kind: bytes, payload: bytes) -> bytes:
        return (struct.pack(">I", len(payload)) + kind + payload
                + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF))

    header = struct.pack(">IIBBBBB", width * scale, height * scale, 8, 2, 0, 0, 0)
    png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
           + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))
    with open(path, "wb") as fh:
        fh.write(png)
    return width, height
