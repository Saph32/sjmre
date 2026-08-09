# Solar Jetman ROM Map

A byte-by-byte reverse-engineering effort for **Solar Jetman - Hunt for the Golden Warpship (USA)** (NES, Rare/Nintendo, 1990).

The goal is to account for **every single byte** of the ROM image: what it is (code, graphics, music, level data, text, tables, padding), where it lives, and what it does.

## Deliverables

| Output | Path | Audience |
| --- | --- | --- |
| Machine-readable ROM map | `docs/rom.json` | tools, disassemblers, other projects |
| Human-readable ROM map | `docs/index.html` | people |

Both are **generated** from the hand-authored annotations in `annotations/`. Never edit the files in `docs/` by hand.

## The ROM

| Property | Value |
| --- | --- |
| File | `Solar Jetman - Hunt for the Golden Warpship (USA).nes` |
| Size | 262,160 bytes (16-byte iNES header + 262,144 bytes PRG) |
| SHA-1 | `872b91a2f7a2f635061ef43f79e7f7e9f59f5c50` |
| MD5 | `61ea38ff91665cb82d8519d47b1678d9` |
| Mapper | 7 (AxROM / AOROM) |
| PRG ROM | 256 KB — 8 switchable 32 KB banks at `$8000-$FFFF` |
| CHR | none — 8 KB CHR RAM, tiles are uploaded from PRG |

Because AxROM swaps the *entire* `$8000-$FFFF` window, each of the 8 banks ends with its own copy of the
NMI/RESET/IRQ vector triple at `$FFFA-$FFFF`.

## Repository layout

```
annotations/
  rom.json            ROM identity, mapper/bank geometry, memory map
  regions/*.json      the annotations — one file per topic, hand-authored
tools/
  build.py            validates annotations against the ROM, emits docs/
  sjm/                the build library
docs/                 GENERATED output (rom.json + index.html)
```

## Building

```bash
python tools/build.py
```

The build fails loudly if an annotation contradicts the ROM: every region declares a `sha1` of its own
bytes, and every named field may declare its literal `bytes`. That makes the annotations self-verifying —
a wrong offset cannot silently survive.

Useful flags:

- `python tools/build.py --check` — validate only, write nothing (use in CI)
- `python tools/build.py --gaps` — list the largest unannotated stretches, i.e. what to work on next

## Annotation format

Each file in `annotations/regions/` is `{"regions": [ ... ]}`. A region is:

```json
{
  "id": "bank0.vectors",
  "offset": 32778,
  "size": 6,
  "kind": "vectors",
  "name": "Bank 0 interrupt vectors",
  "bank": 0,
  "cpu_addr": 65530,
  "sha1": "...",
  "description": "Markdown-ish prose explaining the region.",
  "fields": [
    { "offset": 0, "size": 2, "name": "NMI", "kind": "pointer",
      "bytes": "e3ff", "description": "..." }
  ]
}
```

`offset` is a file offset (the iNES header counts as bytes 0-15). Field offsets are relative to their
region. `kind` is one of: `header`, `vectors`, `code`, `data`, `pointer_table`, `graphics`, `palette`,
`music`, `sfx`, `level`, `text`, `padding`, `unknown`.

## Roadmap

1. **Container** — iNES header and the 8 vector triples. *(done)*
2. **Entry points** — RESET / NMI / IRQ handlers, the `$8000` jump table each bank opens with, and the
   bank-switching trampoline.
3. **Bank inventory** — for each bank, classify the broad stretches: code vs. data.
4. **Graphics** — CHR RAM upload routines, tile blobs, nametable/attribute data, palettes.
5. **Text** — the character set mapping and every string.
6. **Audio** — the sound engine and its music/SFX data.
7. **Levels** — planet/level geometry, object placement, physics tables.
8. **Closure** — drive unannotated bytes to zero.
