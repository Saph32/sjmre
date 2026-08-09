#!/usr/bin/env python3
"""Build the Solar Jetman ROM map: validate the annotations, then emit docs/."""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.model import AnnotationError, load
from sjm.render import render, render_json

ROOT = Path(__file__).resolve().parent.parent


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--check", action="store_true", help="validate only, write nothing")
    ap.add_argument("--gaps", action="store_true", help="list the largest undocumented stretches")
    args = ap.parse_args()

    try:
        rm = load(ROOT)
    except AnnotationError as exc:
        print(f"error: {exc}", file=sys.stderr)
        return 1

    pct = 100 * rm.covered / rm.meta["size"]
    print(f"{len(rm.regions)} regions, {rm.covered:,} / {rm.meta['size']:,} bytes documented ({pct:.3f}%)")

    if args.gaps:
        print(f"\n{len(rm.gaps)} undocumented stretches, largest first:")
        for gap in sorted(rm.gaps, key=lambda g: -g["size"])[:20]:
            where = f"bank {gap['bank']} ${gap['cpu_addr']:04X}" if gap["bank"] is not None else "header"
            print(f"  0x{gap['offset']:06X}-0x{gap['end'] - 1:06X}  {gap['size']:>7,} B  {where}")

    if not args.check:
        out = ROOT / "docs"
        out.mkdir(exist_ok=True)
        (out / "rom.json").write_text(render_json(rm), encoding="utf-8")
        (out / "index.html").write_text(render(rm), encoding="utf-8")
        print(f"wrote {out / 'rom.json'}\nwrote {out / 'index.html'}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
