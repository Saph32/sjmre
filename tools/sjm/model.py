"""Load, validate and derive the Solar Jetman ROM map.

The annotations under ``annotations/`` are the source of truth for everything a human
asserted about the ROM. This module's job is to make sure none of those assertions
contradict the actual ROM image, and to derive the facts that follow mechanically
(CPU addresses, coverage, gaps) rather than having them hand-maintained.
"""

from __future__ import annotations

import hashlib
import json
from dataclasses import dataclass, field
from pathlib import Path

KINDS = [
    "header",
    "vectors",
    "code",
    "data",
    "pointer_table",
    "graphics",
    "nametable",
    "attributes",
    "palette",
    "music",
    "sfx",
    "level",
    "text",
    "padding",
    "unknown",
]


class AnnotationError(Exception):
    """An annotation contradicts the ROM, or contradicts another annotation."""


@dataclass
class RomMap:
    meta: dict
    rom: bytes
    regions: list[dict]
    gaps: list[dict] = field(default_factory=list)
    symbols: list[dict] = field(default_factory=list)
    dispatch: list[dict] = field(default_factory=list)

    @property
    def covered(self) -> int:
        return sum(r["size"] for r in self.regions)


def _sha1(data: bytes) -> str:
    return hashlib.sha1(data).hexdigest()


def load(root: Path, exclude: set[str] | None = None) -> RomMap:
    """Load the annotations. ``exclude`` skips region files by name, which is how the
    generators avoid seeing their own previous output as already-claimed ground."""
    exclude = exclude or set()
    meta = json.loads((root / "annotations" / "rom.json").read_text(encoding="utf-8"))
    rom = (root / meta["file"]).read_bytes()

    if len(rom) != meta["size"]:
        raise AnnotationError(f"ROM is {len(rom)} bytes, annotations expect {meta['size']}")
    if _sha1(rom) != meta["sha1"]:
        raise AnnotationError(f"ROM SHA-1 is {_sha1(rom)}, annotations expect {meta['sha1']}")

    regions: list[dict] = []
    for path in sorted((root / "annotations" / "regions").glob("*.json")):
        if path.name in exclude:
            continue
        doc = json.loads(path.read_text(encoding="utf-8"))
        for region in doc["regions"]:
            region["source"] = path.name
            regions.append(_check_region(region, rom, meta))

    regions.sort(key=lambda r: r["offset"])
    _check_disjoint(regions)

    # The RAM map. Was annotations/symbols.json until the Data Crystal map was merged in.
    sym_path = root / "annotations" / "ram.json"
    symbols = json.loads(sym_path.read_text(encoding="utf-8"))["symbols"] if sym_path.exists() else []
    symbols.sort(key=lambda s: s["addr"])

    disp_path = root / "annotations" / "dispatch.json"
    dispatch = json.loads(disp_path.read_text(encoding="utf-8"))["tables"] if disp_path.exists() else []

    return RomMap(
        meta=meta,
        rom=rom,
        regions=regions,
        gaps=_find_gaps(regions, meta),
        symbols=symbols,
        dispatch=dispatch,
    )


def read_dispatch(bank, table: dict) -> list[int]:
    """Resolve a hand-recorded jump table to its target addresses.

    Split tables (``stride`` 1) keep low and high bytes in separate arrays; interleaved
    ones (``stride`` 2) store whole pointers. Every target must land inside the bank and
    decode as a legal instruction, which is what stops a mis-read table from quietly
    poisoning the trace with nonsense entry points.
    """
    targets = []
    for i in range(table["first"], table["first"] + table["count"]):
        lo = bank.data[table["lo"] - 0x8000 + i * table["stride"]]
        hi = bank.data[table["hi"] - 0x8000 + i * table["stride"]]
        addr = lo | (hi << 8)
        if addr < 0x8000 or bank.at(addr).illegal:
            raise AnnotationError(
                f"{table['id']}: entry {i} is ${addr:04X}, which is not valid code in this bank"
            )
        targets.append(addr)
    return targets


def _check_region(region: dict, rom: bytes, meta: dict) -> dict:
    rid = region.get("id")
    if not rid:
        raise AnnotationError(f"region in {region['source']} has no id")

    def bad(msg: str) -> AnnotationError:
        return AnnotationError(f"{rid} ({region['source']}): {msg}")

    offset, size = region["offset"], region["size"]
    if size <= 0:
        raise bad("size must be positive")
    if offset < 0 or offset + size > len(rom):
        raise bad(f"[0x{offset:X},0x{offset + size:X}) falls outside the ROM")
    if region["kind"] not in KINDS:
        raise bad(f"unknown kind {region['kind']!r}; expected one of {', '.join(KINDS)}")

    actual = _sha1(rom[offset : offset + size])
    if region.get("sha1") != actual:
        raise bad(f"declared sha1 {region.get('sha1')} but the bytes hash to {actual}")

    # A graphics region must say how to read its bytes. The site used to default to the RLE
    # codec, and a raw block run through the decompressor comes out as plausible noise rather
    # than as an error - so an omission here is invisible on the page and looks like a find
    # that did not quite work. It has cost this project twice. Say it, or the build stops.
    if region["kind"] == "graphics" and "codec" not in region:
        raise bad("a graphics region must declare a codec; use a raw_* name if it is not compressed")

    region["end"] = offset + size
    region["bank"] = _derive_bank(region, meta, bad)
    region["cpu_addr"] = _derive_cpu_addr(region, meta, bad)
    region["fields"] = [_check_field(f, region, rom, bad) for f in region.get("fields", [])]
    return region


def _derive_bank(region: dict, meta: dict, bad) -> int | None:
    """Which 32 KB PRG bank a region lives in, cross-checked against any declared value."""
    actual = None
    for bank in meta["banks"]:
        if bank["offset"] <= region["offset"] < bank["offset"] + bank["size"]:
            if region["end"] > bank["offset"] + bank["size"]:
                raise bad("region straddles a bank boundary")
            actual = bank["index"]
            break
    declared = region.get("bank")
    if declared is not None and declared != actual:
        raise bad(f"declared bank {declared} but offset 0x{region['offset']:X} is in bank {actual}")
    return actual


def _derive_cpu_addr(region: dict, meta: dict, bad) -> int | None:
    if region["bank"] is None:
        return None
    bank = meta["banks"][region["bank"]]
    actual = 0x8000 + (region["offset"] - bank["offset"])
    declared = region.get("cpu_addr")
    if declared is not None and declared != actual:
        raise bad(f"declared cpu_addr ${declared:04X} but the mapping puts it at ${actual:04X}")
    return actual


def _check_field(fld: dict, region: dict, rom: bytes, bad) -> dict:
    name = fld.get("name", "?")
    if fld["offset"] < 0 or fld["offset"] + fld["size"] > region["size"]:
        raise bad(f"field {name} does not fit inside the region")

    start = region["offset"] + fld["offset"]
    actual = rom[start : start + fld["size"]]
    declared = fld.get("bytes")
    if declared is not None and bytes.fromhex(declared) != actual:
        raise bad(f"field {name} declares bytes {declared} but the ROM has {actual.hex()}")

    fld["bytes"] = actual.hex()
    fld["file_offset"] = start
    if region["cpu_addr"] is not None:
        fld["cpu_addr"] = region["cpu_addr"] + fld["offset"]
    return fld


def _check_disjoint(regions: list[dict]) -> None:
    seen: dict[str, dict] = {}
    for region in regions:
        if region["id"] in seen:
            raise AnnotationError(f"duplicate region id {region['id']}")
        seen[region["id"]] = region
    for a, b in zip(regions, regions[1:]):
        if b["offset"] < a["end"]:
            raise AnnotationError(
                f"{a['id']} [0x{a['offset']:X},0x{a['end']:X}) overlaps "
                f"{b['id']} [0x{b['offset']:X},0x{b['end']:X})"
            )


def _find_gaps(regions: list[dict], meta: dict) -> list[dict]:
    """Every stretch of ROM nobody has claimed yet, split at bank boundaries."""
    edges = [meta["header_size"]] + [b["offset"] + b["size"] for b in meta["banks"]]
    gaps, cursor = [], 0
    for region in regions + [{"offset": meta["size"], "end": meta["size"]}]:
        while cursor < region["offset"]:
            stop = min(region["offset"], *[e for e in edges if e > cursor])
            gaps.append({"offset": cursor, "size": stop - cursor, "end": stop})
            cursor = stop
        cursor = max(cursor, region["end"])

    for gap in gaps:
        gap["bank"] = next(
            (b["index"] for b in meta["banks"] if b["offset"] <= gap["offset"] < b["offset"] + b["size"]),
            None,
        )
        if gap["bank"] is not None:
            gap["cpu_addr"] = 0x8000 + (gap["offset"] - meta["banks"][gap["bank"]]["offset"])
    return gaps
