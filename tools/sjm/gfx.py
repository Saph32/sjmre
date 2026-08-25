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

import base64
import io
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


def pixels_to_png(pixels: list[list[int]], scale: int = 2) -> bytes:
    """Encode a grid of 0-3 colour indices as a PNG, with no third-party dependencies."""
    width, height = len(pixels[0]), len(pixels)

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
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
            + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))


def pixels_png_uri(pixels: list[list[int]], scale: int = 2) -> str:
    """A pixel grid as a data: URI, so pages stay self-contained."""
    return "data:image/png;base64," + base64.b64encode(pixels_to_png(pixels, scale)).decode()


def png_bytes(chr_data: bytes, columns: int = 16, scale: int = 2) -> bytes:
    """Encode a tile sheet as a PNG, with no third-party dependencies."""
    _, _, pixels = tiles_to_pixels(chr_data, columns)
    return pixels_to_png(pixels, scale)


def write_png(path, chr_data: bytes, columns: int = 16, scale: int = 2) -> tuple[int, int]:
    """Write a tile sheet to disk. Returns the unscaled pixel dimensions."""
    width, height, _ = tiles_to_pixels(chr_data, columns)
    with open(path, "wb") as fh:
        fh.write(png_bytes(chr_data, columns, scale))
    return width, height


def png_data_uri(chr_data: bytes, columns: int = 16, scale: int = 2) -> str:
    """A tile sheet as a data: URI, so pages stay self-contained."""
    return "data:image/png;base64," + base64.b64encode(
        png_bytes(chr_data, columns, scale)).decode()


def rgb_rows_to_png(rows: list[list[tuple[int, int, int]]], scale: int = 2) -> bytes:
    """Encode a grid of explicit RGB triples. For blocks whose own palette is known, so
    they can be drawn in the colours the PPU would actually produce rather than in the
    placeholder greys the tile sheets use."""
    height, width = len(rows), len(rows[0])

    raw = bytearray()
    for row in rows:
        for _ in range(scale):
            raw.append(0)
            for rgb in row:
                raw.extend(bytes(rgb) * scale)

    def chunk(kind: bytes, payload: bytes) -> bytes:
        return (struct.pack(">I", len(payload)) + kind + payload
                + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF))

    header = struct.pack(">IIBBBBB", width * scale, height * scale, 8, 2, 0, 0, 0)
    return (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
            + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))


def rgba_png_uri(rows: list[list], scale: int = 2) -> str:
    """A grid of ``(r, g, b)`` triples and ``None`` as a transparent PNG, as a data: URI.

    Sprites need this rather than ``rgb_png_uri``: colour 0 of a sprite tile is not a colour
    at all, it is the pixel the PPU does not draw. Filling it with the backdrop would be a
    claim about what is behind the enemy, and there is nothing behind it here.
    """
    height, width = len(rows), len(rows[0])

    raw = bytearray()
    for row in rows:
        for _ in range(scale):
            raw.append(0)  # PNG filter type 0
            for cell in row:
                px = b"\x00\x00\x00\x00" if cell is None else bytes(cell) + b"\xff"
                raw.extend(px * scale)

    def chunk(kind: bytes, payload: bytes) -> bytes:
        return (struct.pack(">I", len(payload)) + kind + payload
                + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF))

    header = struct.pack(">IIBBBBB", width * scale, height * scale, 8, 6, 0, 0, 0)
    png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", header)
           + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))
    return "data:image/png;base64," + base64.b64encode(png).decode()


def indexed_png(rows: list[bytearray], palette: list[tuple[int, int, int]]) -> bytes:
    """Encode a grid of palette indices as a 4-bit indexed PNG.

    A planet map is 16 colours at most - four background palettes of four - so storing one
    nibble per pixel rather than three bytes is what makes a 5,888 x 6,272 surface fit in
    half a megabyte instead of thirty. Indices must be 0-15 and the palette at most 16 long.
    """
    height, width = len(rows), len(rows[0])
    if len(palette) > 16:
        raise ValueError("an indexed PNG here holds at most 16 colours")

    raw = bytearray()
    for row in rows:
        raw.append(0)  # PNG filter type 0
        raw.extend(bytes((row[i] << 4) | (row[i + 1] if i + 1 < width else 0)
                         for i in range(0, width, 2)))

    def chunk(kind: bytes, payload: bytes) -> bytes:
        return (struct.pack(">I", len(payload)) + kind + payload
                + struct.pack(">I", zlib.crc32(kind + payload) & 0xFFFFFFFF))

    plte = b"".join(bytes(c) for c in palette)
    header = struct.pack(">IIBBBBB", width, height, 4, 3, 0, 0, 0)
    magic = bytes([0x89]) + b"PNG" + bytes([0x0D, 0x0A, 0x1A, 0x0A])
    return (magic + chunk(b"IHDR", header) + chunk(b"PLTE", plte)
            + chunk(b"IDAT", zlib.compress(bytes(raw), 9)) + chunk(b"IEND", b""))


def indexed_png_uri(rows, palette) -> str:
    """An indexed pixel grid as a data: URI, so pages stay self-contained."""
    return "data:image/png;base64," + base64.b64encode(indexed_png(rows, palette)).decode()


def rgb_png_uri(rows, scale: int = 2) -> str:
    """An RGB pixel grid as a data: URI."""
    return "data:image/png;base64," + base64.b64encode(rgb_rows_to_png(rows, scale)).decode()
