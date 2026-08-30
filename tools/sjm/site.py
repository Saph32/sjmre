"""Build the documentation site.

The site is deliberately split by the question a reader arrives with:

    index.html      what is this, and how far along is it
    journey.html    how it was worked out (built separately)
    bankN.html      every documented byte of one bank
    code.html       what is executable, and how that was established
    text.html       the strings, and the encoding they use
    graphics.html   the tile data, decompressed and drawn
    objects.html    every object id and type, and the tables that say what each does
    enemies.html    the things that shoot back: the roster, drawn and named
    planets.html    the thirteen planets, and the screen that introduces each one
    mapN.html       one planet's whole surface and its warpship-piece cave
    warpzones.html  the two hub rooms, and where each of their exits leads
    cyberzones.html the thirteen bonus rooms, which are one room recoloured
    minigame.html   the vertical scroller behind a vanishing wormhole
    demo.html       the title-screen demo, and the waypoints it flies
    sound.html      the sound engine, its songs and its effects
    equipment.html  what each item does, and the byte in the engine that decides it
    password.html   the 12-letter password format
    ram.html        the RAM map, with attribution

Every page is self-contained: no external CSS, fonts or images.
"""

from __future__ import annotations

import html
import json

from .approach import Approach
from .disasm import Bank
from .enemies import Enemies, FAMILIES, UNPLACED, screen_kind, screen_label
from .gfx import (decompress, indexed_png_uri, pixels_png_uri, png_data_uri,
                  rgb_png_uri, rgba_png_uri)
from .demo import BIT_MEANING, BUTTONS, Demo, ROUTE_END, SEARCH_KEYS
from .endgame import (COPY_FIRST_TILE, COPY_LAST_TILE, Endgame, ROCK_SPRITES,
                      SCREEN as ENDGAME_SCREEN)
from .maps import ITEM_NAMES, MapDevice, PlanetMap
from .minigame import Minigame
from .model import KINDS, RomMap
from .text import decode as decode_text
from .track import COMMANDS, REST, TERMINATORS, note_name, usage, walk, walk_effect
from . import text as textmod

KIND_COLORS = {
    "header": "#8b5cf6", "vectors": "#ec4899", "code": "#3b82f6", "data": "#14b8a6",
    "pointer_table": "#06b6d4", "graphics": "#22c55e", "nametable": "#10b981",
    "attributes": "#4ade80", "palette": "#84cc16", "music": "#f59e0b", "sfx": "#fb923c",
    "level": "#ef4444", "text": "#eab308", "padding": "#64748b", "unknown": "#2a2f3a",
}

NAV = [
    ("index.html", "Overview"),
    ("journey.html", "The journey"),
    ("code.html", "Code"),
    ("text.html", "Text"),
    ("graphics.html", "Graphics"),
    ("sound.html", "Sound"),
    ("objects.html", "Objects"),
    ("enemies.html", "Enemies"),
    ("planets.html", "Planets"),
    ("shop.html", "Trading post"),
    ("equipment.html", "Equipment"),
    ("password.html", "Password"),
    ("ram.html", "RAM map"),
]

# The 16 letters a password is written in, one per nibble value. Verified against the
# copy in the ROM at bank 1 $98E1 rather than trusted from the generator.
PASSWORD_ALPHABET = "BDGHKLMNPQRTVWXZ"

# What each of the twelve nibbles carries. From Shawn M. Crawford's generator.
PASSWORD_FIELDS = [
    ("lives", "0-15"), ("score", "units"), ("level", "high 4 bits"),
    ("checksum A", ""), ("score", "hundreds"), ("score", "tens"),
    ("score", "thousands"), ("score", "ten-thousands"),
    ("level + map", "level low 2 bits &lt;&lt; 2, map type in bits 0-1"),
    ("checksum B", ""), ("equipment", "pod bits 2-3, shields bit 1, thrusters bit 0"),
    ("score", "hundred-thousands"),
]

CSS = """
:root{--bg:#0d1117;--panel:#161b22;--line:#272e3a;--fg:#e6edf3;--dim:#8b949e;
      --accent:#58a6ff;--warm:#f0b849;--good:#3fb950;--code:#0b0f16}
@media (prefers-color-scheme: light){
  :root{--bg:#fbfcfd;--panel:#fff;--line:#dde3ea;--fg:#1c2128;--dim:#5b6672;
        --accent:#0969da;--warm:#9a6700;--good:#1a7f37;--code:#f4f6f8}}
:root[data-theme="dark"]{--bg:#0d1117;--panel:#161b22;--line:#272e3a;--fg:#e6edf3;
      --dim:#8b949e;--accent:#58a6ff;--warm:#f0b849;--good:#3fb950;--code:#0b0f16}
:root[data-theme="light"]{--bg:#fbfcfd;--panel:#fff;--line:#dde3ea;--fg:#1c2128;
      --dim:#5b6672;--accent:#0969da;--warm:#9a6700;--good:#1a7f37;--code:#f4f6f8}
*{box-sizing:border-box}
body{margin:0;background:var(--bg);color:var(--fg);
     font:16px/1.65 -apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif}
.wrap{max-width:1040px;margin:0 auto;padding:0 1.25rem 6rem}
nav{border-bottom:1px solid var(--line);margin-bottom:2.5rem;position:sticky;top:0;
    background:var(--bg);z-index:5}
nav .inner{max-width:1040px;margin:0 auto;padding:0 1.25rem;display:flex;gap:.25rem;
           flex-wrap:wrap;align-items:center}
nav a{display:block;padding:.85rem .7rem;color:var(--dim);text-decoration:none;
      font-size:.9rem;border-bottom:2px solid transparent}
nav a:hover{color:var(--fg)}
nav a.on{color:var(--fg);border-bottom-color:var(--accent)}
nav .sep{flex:1}
h1{font-size:2.1rem;margin:2.5rem 0 .35rem;letter-spacing:-.025em}
.lede{color:var(--dim);margin:0 0 2rem;font-size:1.05rem}
h2{font-size:1.3rem;margin:3rem 0 1rem;padding-bottom:.4rem;border-bottom:1px solid var(--line)}
h3{font-size:1.05rem;margin:2rem 0 .6rem}
p{margin:0 0 1rem}
code{font-family:ui-monospace,SFMono-Regular,Consolas,monospace;font-size:.88em;
     background:var(--code);padding:.1em .35em;border-radius:4px}
pre{background:var(--code);border:1px solid var(--line);border-radius:9px;padding:.9rem 1rem;
    overflow-x:auto;font:12.5px/1.5 ui-monospace,Consolas,monospace;margin:0 0 1rem}
pre code{background:none;padding:0}
table{width:100%;border-collapse:collapse;font-size:14px}
th,td{text-align:left;padding:.45rem .6rem;border-bottom:1px solid var(--line);vertical-align:top}
th{color:var(--dim);font-weight:600;font-size:.78rem;letter-spacing:.05em;text-transform:uppercase}
td.n,.mono{font-family:ui-monospace,Consolas,monospace;font-variant-numeric:tabular-nums}
/* A row carrying an independently confirmed value, as opposed to one that is only consistent. */
tr.hit td{background:color-mix(in srgb,var(--good) 12%,transparent)}
tr.hit td:last-child{color:var(--good);font-weight:600}
a{color:var(--accent)}
.stats{display:flex;flex-wrap:wrap;gap:2.5rem;padding:1.4rem 0;border-top:1px solid var(--line);
       border-bottom:1px solid var(--line);margin-bottom:2rem}
.stats b{display:block;font-size:1.8rem;letter-spacing:-.02em;font-variant-numeric:tabular-nums}
.stats span{color:var(--dim);font-size:.78rem;letter-spacing:.06em;text-transform:uppercase}
.bar{display:flex;height:11px;border-radius:6px;overflow:hidden;background:var(--line);margin:.5rem 0}
.bar>i{display:block}
.legend{display:flex;flex-wrap:wrap;gap:.4rem 1.1rem;font-size:12.5px;color:var(--dim)}
.legend span::before{content:"";display:inline-block;width:9px;height:9px;border-radius:2px;
                     margin-right:.4rem;background:var(--c)}
.cards{display:grid;grid-template-columns:repeat(auto-fill,minmax(220px,1fr));gap:.9rem}
.card{display:block;background:var(--panel);border:1px solid var(--line);border-radius:11px;
      padding:1rem 1.1rem;text-decoration:none;color:inherit}
.card:hover{border-color:var(--accent)}
.card b{display:block;font-size:1rem;margin-bottom:.15rem}
.card .m{color:var(--dim);font-size:.83rem}
.card .pc{float:right;font-variant-numeric:tabular-nums;color:var(--good);font-weight:600}
.panel{background:var(--panel);border:1px solid var(--line);border-radius:11px;padding:1rem 1.25rem;
       margin:0 0 1.25rem}
.map{overflow-x:auto}
.map svg{display:block;min-width:600px}
.map text{fill:var(--dim);font:11px ui-monospace,monospace}
.region{background:var(--panel);border:1px solid var(--line);border-left:4px solid var(--c);
        border-radius:9px;padding:.9rem 1.1rem;margin:0 0 .8rem;scroll-margin-top:4rem}
.region h3{margin:0;font-size:1rem}
.meta{color:var(--dim);font-size:12.5px;margin:.25rem 0 .6rem}
.meta b{color:var(--fg)}
.tag{display:inline-block;padding:.05rem .45rem;border-radius:4px;font-size:11px;background:var(--c);
     color:#0d1117;font-weight:700;text-transform:uppercase;letter-spacing:.03em}
.strings{background:var(--panel);border:1px solid var(--line);border-radius:9px;padding:.9rem 1.1rem;
         font:13px/1.7 ui-monospace,Consolas,monospace;white-space:pre-wrap;margin:0 0 .5rem}
.cap{color:var(--dim);font-size:.83rem;margin:0 0 1.5rem}
.note{border-left:3px solid var(--warm);background:var(--panel);border-radius:0 9px 9px 0;
      padding:.85rem 1.1rem;margin:1.25rem 0}
.note > b:first-child{color:var(--warm);display:block;font-size:.75rem;letter-spacing:.09em;text-transform:uppercase;
        margin-bottom:.3rem}
.note p:last-child{margin:0}
.trkpair{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:1.25rem;margin-bottom:1.5rem}
.trkpair > table{margin:0}
table.trk td{font-size:13px}
table.trk tr.cmd{color:var(--warm)}
.cmdd{color:var(--dim);font-size:12px;font-weight:400;line-height:1.5;margin-top:.15rem;max-width:60ch}
table.cmds td{vertical-align:top}
table.cmds td.n{white-space:nowrap}
.never{color:var(--dim);font-style:italic}
.tiles{display:grid;grid-template-columns:repeat(auto-fill,minmax(190px,1fr));gap:1rem}
.tiles figure{margin:0}
.tiles img{width:100%;height:auto;display:block;border:1px solid var(--line);border-radius:8px;
           image-rendering:pixelated;background:#1a1a2e}
.tiles figcaption{color:var(--dim);font-size:12px;margin-top:.4rem}
/* The uncompressed blocks get their own column: the strips are wide and their captions long. */
.rawtiles{grid-template-columns:repeat(auto-fill,minmax(360px,1fr))}
/* Sprite scenes are drawn at a fixed 2x and must stay there. The .tiles img rule stretches an
   image to its column, which on a full-width column blew a 128px logo up to the page width. */
.scenes{grid-template-columns:repeat(auto-fill,minmax(320px,1fr));align-items:start}
.scenes img{width:auto;max-width:100%}
.msgrid{display:flex;flex-wrap:wrap;gap:4px 8px;align-items:flex-end;margin:0 0 1.5rem}
.msgrid figure{margin:0;text-align:center}
.msgrid img{display:block;margin:0 auto;image-rendering:pixelated;background:#1a1a2e;
            border:1px solid var(--line);border-radius:4px}
.msgrid figcaption{color:var(--dim);font:10px ui-monospace,Consolas,monospace;margin-top:2px}
.rawsheet{display:flex;flex-wrap:wrap;align-items:center;gap:.75rem}
.rawsheet img{width:auto;max-width:100%}
/* The font sheet stands alone rather than in a .tiles grid, so it carries its own rules.
   It must not be stretched: the glyphs are 8 pixels wide and any non-integer scale smears
   them, which on a font is the difference between reading it and guessing at it. */
.fontsheet{margin:1rem 0}
.fontsheet img{display:block;width:auto;max-width:100%;image-rendering:pixelated;
               background:#1a1a2e;border:1px solid var(--line);border-radius:8px}
.fontsheet figcaption{color:var(--dim);font-size:12px;margin-top:.4rem}
.animbox{flex:none;text-align:center;color:var(--dim);font-size:11px}
.animbox>div{border:1px solid var(--line);border-radius:8px;margin-bottom:.3rem;
             background-color:#1a1a2e}
/* Shop item pictures. Nine tiles drawn 3x3, so every one of these is square and they only read
   as a set when they stay the same size - the .tiles rules stretch to the column and would give
   the fourteen of them fourteen different scales. */
.items{display:flex;flex-wrap:wrap;gap:1rem;margin:0 0 1.5rem}
.items figure{margin:0;width:96px;text-align:center}
.items img{display:block;image-rendering:pixelated;background:#1a1a2e;border:1px solid var(--line);
           border-radius:6px;width:96px;height:96px}
.items figcaption{color:var(--dim);font-size:11px;line-height:1.35;margin-top:.35rem}
.items figcaption b{color:var(--fg);font-weight:600}
/* One shop's shelf in the order the strip shows it. */
.itemstrip{display:flex;flex-wrap:wrap;gap:.5rem;margin:0 0 1.25rem}
.itemstrip img{image-rendering:pixelated;background:#1a1a2e;border:1px solid var(--line);
               border-radius:6px;width:72px;height:72px}
/* The planet information screens. A frame is 256x240 and must stay at a whole-number scale
   or the starfield turns to mush, so the grid sizes to the image rather than the other way. */
.frames{display:flex;flex-wrap:wrap;gap:1.25rem;margin:0 0 1.5rem}
.frames figure{margin:0;text-align:center}
.frames img{display:block;image-rendering:pixelated;border:1px solid var(--line);
            border-radius:8px;width:256px;height:240px}
.frames figcaption{color:var(--dim);font-size:11px;line-height:1.4;margin-top:.4rem}
.frames figcaption b{color:var(--fg);font-weight:600}
.bigframe{margin:0 0 1.5rem}
.bigframe img{display:block;image-rendering:pixelated;border:1px solid var(--line);
              border-radius:8px;width:100%;max-width:512px}
.bigframe figcaption{color:var(--dim);font-size:12px;margin-top:.5rem;max-width:52rem}
/* Globes sit in the stats table, so they must be exactly one size whatever the row height. */
table img.globe{display:block;image-rendering:pixelated;width:60px;height:60px;border-radius:6px}
/* Planet maps. The image is the ROM's own pixels, so never smooth it; the markers are
   positioned in per-cent of the map so they stay put at any zoom. */
.mapbox{position:relative;overflow:auto;background:#000;border:1px solid var(--line);
        border-radius:11px;max-height:78vh;resize:vertical}
.mapbox .inner{position:relative;display:inline-block;line-height:0}
.mapbox img{display:block;image-rendering:pixelated}
.mapbox .mk{position:absolute;width:14px;height:14px;margin:-7px 0 0 -7px;border-radius:50%;
            border:2px solid #000;box-shadow:0 0 0 1px #fff9}
.mapbox .mk.pod{border-radius:3px;background:#fff;width:16px;height:16px;margin:-8px 0 0 -8px}
.mapzoom{display:flex;gap:.5rem;align-items:center;margin:.6rem 0 1rem;flex-wrap:wrap}
.mapzoom button{font:inherit;font-size:.85rem;padding:.25rem .7rem;border-radius:7px;
                border:1px solid var(--line);background:var(--panel);color:var(--fg);cursor:pointer}
.mapzoom button[aria-pressed=true]{border-color:var(--accent);color:var(--accent)}
.key{display:flex;flex-wrap:wrap;gap:.35rem .9rem;font-size:.85rem;color:var(--dim);margin:0 0 1.4rem}
.key span{display:flex;align-items:center;gap:.35rem}
.key i{width:11px;height:11px;border-radius:50%;display:block;border:1px solid #0006}
.warn{color:var(--warm);font-weight:600}
/* Thumbnails are averaged down at build time, so let the browser smooth them rather
   than point-sample the way a 1:1 map wants. */
img.thumb{image-rendering:auto;border-radius:7px;width:192px;max-width:100%}
table.placements td.dot i{width:11px;height:11px;border-radius:50%;display:block;
                          border:1px solid #0006}
table.placements tr.oob{background:color-mix(in srgb,var(--warm) 12%,transparent)}
table.placements tr.oob td{border-color:color-mix(in srgb,var(--warm) 30%,var(--line))}
.callout{background:color-mix(in srgb,var(--warm) 10%,var(--panel));
         border:1px solid color-mix(in srgb,var(--warm) 35%,var(--line));
         border-left-width:4px;border-radius:9px;padding:.85rem 1.1rem;margin:0 0 1.4rem}
.callout b{color:var(--warm)}
.pal{display:flex;flex-wrap:wrap;gap:2px;margin:0 0 1rem}
.pal i{width:22px;height:22px;border-radius:3px;display:block}
.pal b{width:10px;display:block}
/* One enemy. The art column is fixed so that a 17x8 dome and a 40x62 spider sit in the same
   grid without either being scaled - these are the ROM's own pixels and stretching them to a
   column width would be inventing sub-pixels the PPU never drew. */
.foe{background:var(--panel);border:1px solid var(--line);border-radius:11px;
     padding:1.1rem 1.25rem;margin:0 0 1.1rem;scroll-margin-top:4rem}
.foe > h3{margin:0 0 .1rem;font-size:1.15rem}
.foe .coined{font-size:.7rem;letter-spacing:.07em;text-transform:uppercase;color:var(--warm);
             border:1px solid color-mix(in srgb,var(--warm) 40%,var(--line));border-radius:4px;
             padding:.05rem .4rem;margin-left:.5rem;vertical-align:.18em;font-weight:600}
.foe .manualname{color:var(--dim);border-color:var(--line)}
.foe .split{display:grid;grid-template-columns:minmax(0,1fr);gap:1.1rem;margin-top:.8rem}
@media(min-width:760px){.foe .split{grid-template-columns:270px minmax(0,1fr)}}
.foeart{display:flex;flex-wrap:wrap;gap:.5rem;align-items:flex-end;align-content:flex-start}
.foeart figure{margin:0;text-align:center}
.foeart img{display:block;image-rendering:pixelated;border:1px solid var(--line);
            border-radius:6px;background:color-mix(in srgb,var(--fg) 6%,transparent)}
.foeart figcaption{color:var(--dim);font:10px ui-monospace,Consolas,monospace;margin-top:2px}
.foeart .nodraw{color:var(--dim);font-size:.82rem;line-height:1.5}
.foe dl{display:grid;grid-template-columns:auto 1fr;gap:.15rem .8rem;margin:0 0 .9rem;
        font-size:.86rem}
.foe dt{color:var(--dim);font-size:.72rem;letter-spacing:.05em;text-transform:uppercase;
        padding-top:.22rem}
.foe dd{margin:0;font-family:ui-monospace,Consolas,monospace}
.foe dd.plain{font-family:inherit}
.foe p{font-size:.92rem}
.foe p:last-child{margin-bottom:0}
.hp{display:inline-flex;align-items:center;gap:.45rem}
.hp i{display:block;height:8px;border-radius:4px;background:var(--good);min-width:3px}
.where{display:flex;flex-wrap:wrap;gap:.3rem;margin:.2rem 0 0}
.where span{font-size:.78rem;border:1px solid var(--line);border-radius:5px;padding:.05rem .45rem;
            color:var(--dim);white-space:nowrap}
.where span.planet{border-color:color-mix(in srgb,var(--good) 45%,var(--line))}
.where span.cave{border-color:color-mix(in srgb,var(--accent) 45%,var(--line))}
.where span.warp,.where span.cyberzone{border-color:color-mix(in srgb,var(--warm) 45%,var(--line))}
.where span.off{opacity:.6;text-decoration:line-through;text-decoration-thickness:1px}
.where b{color:var(--fg);font-weight:600;font-variant-numeric:tabular-nums}
/* A wide table scrolls inside its own box rather than pushing the page sideways. The enemy
   tables run to eight columns and a phone is 375 pixels. */
.scrollx{overflow-x:auto;margin:0 0 1rem}
.scrollx > table{margin:0}
footer{margin-top:4rem;padding-top:1.25rem;border-top:1px solid var(--line);color:var(--dim);
       font-size:.83rem}
"""


def h(x) -> str:
    return html.escape(str(x))


def size(n: int) -> str:
    return f"{n:,} B" if n < 1024 else f"{n / 1024:,.1f} KiB"


def page(title: str, active: str, body: str) -> str:
    nav = "".join(
        f"<a href='{href}' class='{'on' if href == active else ''}'>{h(label)}</a>"
        for href, label in NAV)
    return (
        "<!doctype html><html lang='en'><head><meta charset='utf-8'>"
        "<meta name='viewport' content='width=device-width,initial-scale=1'>"
        f"<title>{h(title)}</title><style>{CSS}</style></head><body>"
        f"<nav><div class='inner'>{nav}<span class='sep'></span>"
        "<a href='rom.json'>rom.json</a></div></nav>"
        f"<div class='wrap'>{body}"
        "<footer>Generated by <code>tools/build.py</code> from the annotations in "
        "<code>annotations/</code>. Do not edit these pages by hand. Solar Jetman &mdash; Hunt for "
        "the Golden Warpship is &copy;&nbsp;1990 Rare Ltd; this project documents a ROM image and "
        "redistributes none of it.</footer></div></body></html>")


def bank_progress(rm: RomMap) -> list[dict]:
    out = []
    for meta in rm.meta["banks"]:
        i = meta["index"]
        gap = sum(g["size"] for g in rm.gaps if g["bank"] == i)
        out.append({"index": i, "done": 32768 - gap, "pct": 100 * (32768 - gap) / 32768})
    return out


# --------------------------------------------------------------------------- index

def build_index(rm: RomMap) -> str:
    pct = 100 * rm.covered / rm.meta["size"]
    by_kind: dict[str, int] = {}
    for r in rm.regions:
        by_kind[r["kind"]] = by_kind.get(r["kind"], 0) + r["size"]
    unknown = rm.meta["size"] - rm.covered

    segs = "".join(
        f"<i style='width:{100 * n / rm.meta['size']:.4f}%;background:{KIND_COLORS[k]}' "
        f"title='{k}: {size(n)}'></i>"
        for k, n in sorted(by_kind.items(), key=lambda kv: -kv[1]))
    segs += f"<i style='width:{100 * unknown / rm.meta['size']:.4f}%;background:{KIND_COLORS['unknown']}'></i>"
    legend = "".join(
        f"<span style='--c:{KIND_COLORS[k]}'>{k.replace('_', ' ')} &mdash; {size(by_kind[k])}</span>"
        for k in KINDS if k in by_kind)
    legend += f"<span style='--c:{KIND_COLORS['unknown']}'>undocumented &mdash; {size(unknown)}</span>"

    cards = "".join(
        f"<a class='card' href='bank{b['index']}.html'>"
        f"<b>Bank {b['index']} <span class='pc'>{b['pct']:.0f}%</span></b>"
        f"<div class='bar'><i style='width:{b['pct']:.1f}%;background:var(--good)'></i></div>"
        f"<span class='m'>{b['done']:,} of 32,768 bytes</span></a>"
        for b in bank_progress(rm))

    topics = "".join(
        f"<a class='card' href='{href}'><b>{h(title)}</b><span class='m'>{h(blurb)}</span></a>"
        for href, title, blurb in [
            ("journey.html", "The journey",
             "How the ROM was worked out, in the order it happened."),
            ("code.html", "Code",
             f"{size(by_kind.get('code', 0))} proved executable, and how."),
            ("text.html", "Text",
             "The strings, and the encoding that had to be established first."),
            ("graphics.html", "Graphics",
             "The RLE codec, and every tile block decompressed and drawn."),
            ("sound.html", "Sound",
             "34 songs, 35 effects, and the engine that plays them."),
            ("enemies.html", "Enemies",
             "Fifty-two object types, drawn in their own colours and named here, because the "
             "ROM names none of them."),
            ("planets.html", "Planets",
             "Thirteen worlds, the screen that introduces each one, and a full map of every surface."),
            ("password.html", "Password",
             "Twelve letters, four bits each, and two check digits."),
            ("ram.html", "RAM map",
             "What the game keeps in its 2 KB of work RAM."),
            ("rom.json", "rom.json",
             "The whole map, machine-readable."),
        ])

    return page("Solar Jetman ROM map", "index.html", f"""
<h1>{h(rm.meta['title'])}</h1>
<p class='lede'>A byte-by-byte reverse engineering of the NES ROM. The goal is to account for every
one of its {rm.meta['size']:,} bytes &mdash; what each is, where it lives, and what it does.</p>
<div class='stats'>
  <div><b>{pct:.1f}%</b><span>documented</span></div>
  <div><b>{len(rm.regions)}</b><span>regions</span></div>
  <div><b>{rm.covered:,}</b><span>bytes accounted for</span></div>
  <div><b>{len(rm.gaps)}</b><span>stretches left</span></div>
</div>
<div class='bar'>{segs}</div>
<div class='legend'>{legend}</div>

<h2>The cartridge</h2>
<table>
<tr><th>File</th><td class='n'>{h(rm.meta['file'])}</td></tr>
<tr><th>Size</th><td class='n'>{rm.meta['size']:,} bytes</td></tr>
<tr><th>SHA-1</th><td class='n'>{h(rm.meta['sha1'])}</td></tr>
<tr><th>Mapper</th><td>{rm.meta['mapper']['number']} &mdash; {h(rm.meta['mapper']['name'])}</td></tr>
<tr><th>PRG ROM</th><td>{size(rm.meta['prg_size'])} in 8 switchable 32 KB banks at
    <code>$8000-$FFFF</code></td></tr>
<tr><th>CHR</th><td>none &mdash; {size(rm.meta['mapper']['chr_ram'])} of CHR RAM, so every tile is
    uploaded from PRG at runtime</td></tr>
</table>
<div class='note'><b>Why the map looks the way it does</b>
<p>AxROM swaps the entire <code>$8000-$FFFF</code> window, so each bank carries its own interrupt
vectors and a shared 128-byte tail at <code>$FF88</code>, and each opens with a jump table at
<code>$8000</code> that is the only way in from another bank. Those two conventions explain most of
the structure you will see on the bank pages.</p></div>

<h2>Read more</h2>
<div class='cards'>{topics}</div>

<h2>By bank</h2>
<div class='cards'>{cards}</div>""")


# ---------------------------------------------------------------------------- bank

def build_bank(rm: RomMap, index: int) -> str:
    meta = rm.meta["banks"][index]
    regions = [r for r in rm.regions if r["bank"] == index]
    gaps = [g for g in rm.gaps if g["bank"] == index]
    done = 32768 - sum(g["size"] for g in gaps)

    by_kind: dict[str, int] = {}
    for r in regions:
        by_kind[r["kind"]] = by_kind.get(r["kind"], 0) + r["size"]

    strip = _strip(regions, meta["offset"], meta["size"])
    rows = "".join(
        f"<tr><td class='n'>${g['cpu_addr']:04X}-${g['cpu_addr'] + g['size'] - 1:04X}</td>"
        f"<td class='n'>0x{g['offset']:06X}</td><td class='n'>{g['size']:,}</td></tr>"
        for g in sorted(gaps, key=lambda g: -g["size"])[:12])
    legend = "".join(
        f"<span style='--c:{KIND_COLORS[k]}'>{k.replace('_', ' ')} &mdash; {size(by_kind[k])}</span>"
        for k in KINDS if k in by_kind)

    return page(f"Bank {index} - Solar Jetman ROM map", "", f"""
<h1>Bank {index}</h1>
<p class='lede'>File 0x{meta['offset']:06X}&ndash;0x{meta['offset'] + meta['size'] - 1:06X},
mapped at <code>$8000-$FFFF</code> when selected.</p>
<div class='stats'>
  <div><b>{100 * done / 32768:.1f}%</b><span>documented</span></div>
  <div><b>{done:,}</b><span>of 32,768 bytes</span></div>
  <div><b>{len(regions)}</b><span>regions</span></div>
  <div><b>{len(gaps)}</b><span>stretches left</span></div>
</div>
<div class='panel map'>{strip}</div>
<div class='legend' style='margin-bottom:1rem'>{legend}</div>
<p class='cap'>The bank drawn to scale, low addresses at the left. Click a slice to jump to it.</p>
{"<h2>Largest undocumented stretches</h2><table><tr><th>CPU</th><th>File</th><th>Bytes</th></tr>"
 + rows + "</table>" if gaps else "<div class='note'><b>Complete</b><p>Every byte of this bank is "
 "documented.</p></div>"}
<h2>Regions</h2>
{_regions(regions)}
<p style='margin-top:2rem'><a href='index.html'>&larr; Back to the overview</a></p>""")


def _strip(regions, base: int, length: int) -> str:
    w, hgt, lx = 940, 26, 0
    svg = [f"<svg viewBox='0 0 {w} {hgt}' role='img'>",
           f"<rect x='0' y='0' width='{w}' height='{hgt}' rx='3' fill='{KIND_COLORS['unknown']}'/>"]
    for r in regions:
        x = w * (r["offset"] - base) / length
        rw = max(1.2, w * r["size"] / length)
        x = min(x, w - rw)
        svg.append(
            f"<a href='#{h(r['id'])}'><rect x='{x:.2f}' y='0' width='{rw:.2f}' height='{hgt}' "
            f"fill='{KIND_COLORS[r['kind']]}'><title>{h(r['name'])} ({size(r['size'])})</title>"
            "</rect></a>")
    svg.append("</svg>")
    return "".join(svg)


def _regions(regions) -> str:
    out = []
    for r in regions:
        color = KIND_COLORS[r["kind"]]
        loc = f"<b>0x{r['offset']:06X}</b>-0x{r['end'] - 1:06X}"
        if r["cpu_addr"] is not None:
            loc += f" &middot; CPU <b>${r['cpu_addr']:04X}</b>-${r['cpu_addr'] + r['size'] - 1:04X}"
        out.append(
            f"<section class='region' id='{h(r['id'])}' style='--c:{color}'>"
            f"<h3>{h(r['name'])} <span class='tag'>{h(r['kind'].replace('_', ' '))}</span></h3>"
            f"<div class='meta mono'>{loc} &middot; {size(r['size'])} &middot; "
            f"<code>{h(r['id'])}</code></div><p>{h(r['description'])}</p>")
        if r.get("fields"):
            shown = r["fields"][:48]
            body = "".join(
                f"<tr><td class='n'>0x{f['file_offset']:06X}</td>"
                f"<td class='n'>{('$%04X' % f['cpu_addr']) if f.get('cpu_addr') is not None else '&mdash;'}</td>"
                f"<td class='n'>{h(f['name'])}</td>"
                f"<td class='n' style='color:var(--accent)'>{h(_bytes(f['bytes']))}</td>"
                f"<td>{h(f['description'])}</td></tr>" for f in shown)
            more = (f"<tr><td colspan='5' class='n' style='color:var(--dim)'>"
                    f"&hellip; and {len(r['fields']) - len(shown)} more, all in "
                    f"<a href='rom.json'>rom.json</a></td></tr>"
                    if len(r["fields"]) > len(shown) else "")
            out.append("<table><tr><th>Offset</th><th>Address</th><th>Field</th><th>Bytes</th>"
                       "<th></th></tr>" + body + more + "</table>")
        out.append("</section>")
    return "".join(out)


def _bytes(hexstr: str, limit: int = 16) -> str:
    pairs = [hexstr[i : i + 2] for i in range(0, len(hexstr), 2)]
    return " ".join(pairs[:limit]) + (" ..." if len(pairs) > limit else "")


# ---------------------------------------------------------------------------- code

def build_code(rm: RomMap) -> str:
    code = [r for r in rm.regions if r["kind"] == "code"]
    tables = [r for r in rm.regions if r["kind"] == "pointer_table"]
    total = sum(r["size"] for r in code)

    rows = []
    for meta in rm.meta["banks"]:
        i = meta["index"]
        runs = [r for r in code if r["bank"] == i]
        n = sum(r["size"] for r in runs)
        entry = next((r for r in rm.regions if r["id"] == f"bank{i}.entry_table"), None)
        entries = len(entry["fields"]) if entry else 0
        rows.append(
            f"<tr><td class='n'><a href='bank{i}.html'>bank {i}</a></td><td class='n'>{n:,}</td>"
            f"<td><div class='bar'><i style='width:{100 * n / 32768:.1f}%;background:"
            f"{KIND_COLORS['code']}'></i></div></td><td class='n'>{100 * n / 32768:.1f}%</td>"
            f"<td class='n'>{len(runs)}</td><td class='n'>{entries}</td></tr>")

    disp = "".join(
        f"<tr><td class='n'><a href='bank{t['bank']}.html#{h(t['id'])}'>${t['cpu_addr']:04X}</a></td>"
        f"<td class='n'>bank {t['bank']}</td><td class='n'>{len(t.get('fields', []))}</td>"
        f"<td>{h(t['description'][:150])}&hellip;</td></tr>"
        for t in tables if "dispatch" in t["id"])

    biggest = sorted(code, key=lambda r: -r["size"])[:12]
    big = "".join(
        f"<tr><td class='n'><a href='bank{r['bank']}.html#{h(r['id'])}'>${r['cpu_addr']:04X}</a></td>"
        f"<td class='n'>bank {r['bank']}</td><td class='n'>{r['size']:,}</td></tr>"
        for r in biggest)

    return page("Code - Solar Jetman ROM map", "code.html", f"""
<h1>Code</h1>
<p class='lede'>{total:,} bytes proved executable by following control flow from every documented
entry point.</p>
<div class='stats'>
  <div><b>{100 * total / rm.meta['prg_size']:.1f}%</b><span>of PRG is code</span></div>
  <div><b>{len(code)}</b><span>contiguous runs</span></div>
  <div><b>116</b><span>cross-bank entry points</span></div>
  <div><b>0</b><span>illegal opcodes</span></div>
</div>
<h2>How it was established</h2>
<p>Every bank opens with a jump table at <code>$8000</code>, and those entries plus the shared tail
routines and the bank's own IRQ handler are the complete set of places the CPU can start executing.
From each, the tracer decodes forward, takes both sides of every branch, walks into every
<code>JSR</code>, and stops at <code>RTS</code>, <code>RTI</code> and indirect jumps.</p>
<div class='note'><b>The honesty check</b>
<p>Data decoded as instructions produces undefined opcodes almost immediately. Across every byte the
trace claimed, not one appeared. A run is only recorded as code if it decodes cleanly from end to
end, so a trace that went wrong loses the run rather than mislabelling it &mdash; and no run is
currently dropped.</p></div>
<h2>By bank</h2>
<table><tr><th>Bank</th><th>Code</th><th></th><th></th><th>Runs</th><th>Entry points</th></tr>
{"".join(rows)}</table>
<h2>Jump tables</h2>
<p>The trace stops at <code>JMP ($0010)</code>. The game dispatches through split pointer tables
&mdash; one array of low bytes, then one of high bytes &mdash; which no static trace can follow.
Five were resolved by hand and fed back in; every target is checked to land inside the bank and
decode as a legal instruction. One is recorded as unresolved rather than guessed.</p>
<table><tr><th>Address</th><th>Bank</th><th>Entries</th><th></th></tr>{disp}</table>
<h2>Largest runs</h2>
<table><tr><th>Address</th><th>Bank</th><th>Bytes</th></tr>{big}</table>""")


# ---------------------------------------------------------------------------- text

def build_text(rm: RomMap, root) -> str:
    blocks = textmod.load_blocks(root, rm.meta)
    body = []
    for b in blocks:
        decoded = textmod.decode(rm.rom, b["offset"], b["length"], b.get("raw_gaps", False))
        body.append(
            f"<h3>{h(b['name'])}</h3>"
            f"<p class='meta mono'>bank {b['bank']} &middot; <b>${b['cpu_addr']:04X}</b> &middot; "
            f"file 0x{b['offset']:06X} &middot; {b['length']:,} bytes</p>"
            f"<p>{h(b['description'])}</p>"
            f"<div class='strings'>{h(decoded)}</div>")

    punct = "".join(
        f"<tr><td class='n'>{h(code)}</td><td class='n'>{h(glyph)}</td><td>{h(note)}</td></tr>"
        for code, (glyph, note) in textmod.PUNCTUATION.items())

    shop = _shop(rm)
    cargo = _cargo(rm)

    return page("Text - Solar Jetman ROM map", "text.html", f"""
<h1>Text</h1>
<p class='lede'>The game stores plain ASCII &mdash; which was established rather than assumed.</p>
<h2>Finding the encoding</h2>
<p>A NES font is a run of consecutive tiles, so a game's letters are consecutive codes starting
wherever the font sits in the pattern table. <code>A</code> is as likely to be <code>$0A</code> as
<code>$41</code>. So all 256 possible bases were tried, the whole ROM translated under each, and the
results scored against an English word list.</p>
<table><tr><th>Base for 'A'</th><th>Word hits</th><th>Distinct</th><th>Sample</th></tr>
<tr><td class='n'>$41</td><td class='n'>93</td><td class='n'>35</td>
<td>YOU, RARE, GOLDEN, WARPSHIP, JETMAN</td></tr>
<tr><td class='n'>$F1</td><td class='n'>39</td><td class='n'>3</td><td>NOT, NOW, ONE</td></tr>
<tr><td class='n'>$03</td><td class='n'>13</td><td class='n'>1</td><td>JET</td></tr>
<tr><td class='n'>$EE</td><td class='n'>6</td><td class='n'>2</td><td>TWO, FOR</td></tr></table>
<p>Base <code>$41</code> wins by a wide margin. The runners-up matter too: they show what the noise
floor looks like, which is what makes the winner meaningful rather than merely first.</p>
<h2>Control codes</h2>
<table><tr><th>Code</th><th>Meaning</th></tr>
<tr><td class='n'>$FE col row</td><td>start a line at that screen position</td></tr>
<tr><td class='n'>$FB $FC $FF</td><td>end a line</td></tr>
<tr><td class='n'>$00</td><td>a word gap in a message; inside a name, the point where it breaks
across lines</td></tr></table>
<h3>Remapped punctuation</h3>
<p>Letters and digits are ASCII, but the font puts several punctuation glyphs elsewhere. These were
first read off strings whose real wording is not in doubt &mdash; <code>: 1990 RARE LTD]</code>
is the copyright line, <code>TRADEWEST^INC]</code> is TRADEWEST, INC. The text below is shown with
these applied.</p>
<p>They are now read off the font instead, which was found at bank 2 <code>$DBB6</code>: 44 glyphs of
seven rows each, one bit per pixel, covering codes <code>$41</code>&ndash;<code>$60</code> and then
<code>$30</code>&ndash;<code>$3B</code>. Four of the five guesses were right. <code>;</code> was not:
it is the last glyph, a small T and M side by side, so the title screen says SOLAR JETMAN with a
trademark sign rather than a dash.</p>
<table><tr><th>Stored</th><th>Shows as</th><th></th></tr>{punct}</table>
{shop}
{cargo}
<h2>The blocks</h2>
<div class='note'><b>Not yet annotated</b>
<p>None of the blocks below is recorded as a region yet: no pointer table has been found for any of
them, so while several abut traced code at one end &mdash; which pins that edge exactly &mdash; the
other edge is still provisional. They are catalogued rather than claimed. Two blocks have left this
list because their splitters were found: the bank 1 message table, which has a split pointer table at
<code>$9C72</code>/<code>$9CA6</code> and now lists all 52 entries on
<a href='bank1.html'>the bank 1 page</a>, and the shop inventory above. <b>Cargo names are the block
still unsplit</b> &mdash; and since both of the solved ones kept their splitter immediately after the
stream, that is where to look.</p>
</div>
{"".join(body)}""")


def _cargo(rm: RomMap) -> str:
    """The seventeen cargo names, sliced by the offset table that splits them.

    The stream carries no separators - $00 is a line break inside a name, never between
    two - so this was readable but undividable until the offsets at $9F22 turned up. They
    are rendered here rather than typed, so the page cannot drift from the ROM.
    """
    bank = rm.rom[rm.meta["banks"][0]["offset"] :][:32768]

    def at(a):
        return bank[a - 0x8000]

    offs = [at(0x9F22 + i) for i in range(18)]
    rows = []
    for i in range(17):
        start, end = offs[i], offs[i + 1]
        name = "".join(" " if at(0x9F34 + k) == textmod.GAP else chr(at(0x9F34 + k))
                       for k in range(start, end))
        rows.append(f"<tr><td class='n'>{i}</td><td>{h(name)}</td>"
                    f"<td class='n'>{start}</td><td class='n'>{end - start}</td></tr>")
    digits = "".join(chr(at(0x9F12 + i)) for i in range(16))

    return f"""<h2>The cargo manifest</h2>
<p>Seventeen names, run together at <code>$9F34</code> with nothing between them, split by the eighteen
offsets at <code>$9F22</code>. This table is sliced out of the ROM by the build rather than typed.</p>
<table><tr><th>#</th><th>Name</th><th>Offset</th><th>Bytes</th></tr>{"".join(rows)}</table>
<div class='note'><b>Why the split is certain</b>
<p>Eighteen offsets for seventeen names, because the reader takes the length as the difference between
neighbours: <code>$A052</code> does <code>LDA $9F23,X / SEC / SBC $9F22,X</code>, one base above the
other. The last offset is {offs[-1]}, and the stream runs exactly {offs[-1]} bytes to the start of the
next claimed region &mdash; so the eighteenth entry bounds the last name and nothing is left over. Every
one of the seventeen slices is then an English phrase, which arbitrary boundaries do not produce.</p>
<p>This block sat here for a long time described as needing a length table before it could be divided.
It was also recorded as 207 bytes; it is {offs[-1]}, and the old figure cut the last name short.</p></div>
<p>Beside them sits <code>$9F12</code>, sixteen digit characters &mdash; <code>{h(digits)}</code>
&mdash; indexed by a nibble. <code>$A0CF</code> reads it three times, from <code>$5A</code>,
<code>$5B</code> and <code>$5C</code>, into three consecutive bytes of the print buffer. It is not the
identity and the digits repeat, so three arbitrary RAM bytes come out as a plausible number rather than
a legible one.</p>"""


def _shop(rm: RomMap) -> str:
    """The sixteen equipment names, their lengths and their prices, read out of the ROM."""
    bank = rm.rom[rm.meta["banks"][1]["offset"] :][:32768]

    def at(a):
        return bank[a - 0x8000]

    rows, pos = [], 0x959A
    for i in range(16):
        length = at(0x96A7 + i)
        # $00 is the word gap, not a space - the names hold no $20 anywhere. Rendering the
        # raw byte drops the gaps silently in HTML, which is how this table first read
        # HOMINGMISSILES.
        name = "".join(" " if at(pos + k) == textmod.GAP else chr(at(pos + k))
                       for k in range(length))
        pos += length
        # The reader's bases are one below each array because the index starts at 1.
        price = (at(0x96F6 + i + 1) | (at(0x9706 + i + 1) << 8)) * 10
        pinned = " class='hit'"
        rows.append(f"<tr{pinned}><td class='n'>{i + 1}</td><td>{h(name)}</td>"
                    f"<td class='n'>{length}</td><td class='n'>${price:,}</td></tr>")
    total = pos - 0x959A

    return f"""<h2>The shop inventory</h2>
<p>Sixteen items, and the whole of it is in bank 1: the names run together at <code>$959A</code>, the
lengths that split them at <code>$96A7</code>, and the prices at <code>$96F7</code>. The table below is
read out of those three blocks rather than typed &mdash; the names are sliced by the stored lengths and
the prices are the stored values times ten, which is what the reader at <code>$972B</code> does to
them.</p>
<table><tr><th>#</th><th>Name</th><th>Bytes</th><th>Price</th></tr>{"".join(rows)}</table>
<p class='cap'>Every row is pinned now. What the shop does with all of this &mdash; which planets have
one, what each stocks, where the pictures are and what buying and equipping do &mdash; is on
<a href='shop.html'>the trading post page</a>.</p>
<div class='note'><b>What the splitter proves, and what it does not</b>
<p>The name stream carries no separators at all, so for a long time it could be read but not divided.
The sixteen bytes at <code>$96A7</code> divide it: they sum to {total}, which is the exact distance from
<code>$959A</code> to <code>$96A7</code> itself, and slicing by them yields sixteen well-formed names
with no stray spaces at either end. The stream and the table bound each other, which is why both are
annotated regions now.</p>
<p><b>The prices used to be the weaker claim, and are not any more.</b> Sixteen round decimal amounts in
a row is not something arbitrary bytes do, and entries 15 and 16 land on $10,000 and $25,000 at exactly
the two positions the name list puts the two purchasable pods &mdash; the same two figures a community
walkthrough gives. That is what made it a price table. The middle fourteen still do not match that
walkthrough, and this page used to offer two readings of the disagreement: the walkthrough has the
prices on the wrong names, or the index is not the item number. The second is closed. <b>The name is
looked up from the same byte as the price</b> &mdash; <code>$9717</code> reads <code>$014A,Y</code> and
so does <code>$9519</code>, and both then apply the same <code>INY / INY</code> in a pod shop, at
<code>$971D</code> and <code>$9525</code>. One byte, two lookups, the same shift, so the pairing above
is the game's own. See <a href='shop.html'>the trading post page</a>.</p></div>"""


# ------------------------------------------------------------------------ graphics


def _tiles(rm: RomMap, region: dict) -> bytes:
    """A region's tile bytes, decoded the way the routine that uploads them decodes them.

    Every codec in this ROM whose name starts with "rle" is the same RLE; the rest are
    straight copies. Running a raw block through the decompressor produces plausible-looking
    noise rather than an error, which is exactly how it went unnoticed - the graphics page
    drew 29 uncompressed blocks as garbage and nothing complained. It happened a second time
    when bank 2's raw CHR blocks were claimed without a codec field and took the "rle"
    default, so the default is the trap rather than the omission. Codecs starting with
    "font7" are the 1bpp text font, which is not tile-shaped at all until $94B8 expands it.
    """
    bank = rm.rom[rm.meta["banks"][region["bank"]] ["offset"] :][:32768]
    start = region["cpu_addr"] - 0x8000
    codec = str(region.get("codec", "rle"))
    if codec.startswith("rle"):
        return decompress(bank, start, region["size"])
    if codec.startswith("font7"):
        return _font7(bank[start : start + region["size"]])
    return bank[start : start + region["size"]]


def _font7(src: bytes) -> bytes:
    """Expand the 1bpp font into CHR exactly as bank 2's uploader at $94B8 does it.

    Per glyph: a zero byte, the seven stored rows, then eight more zeros. That is a blank
    top row above a seven-row glyph in plane 0, and an empty plane 1 - so every pixel that
    is set comes out as colour 1. The seven-byte step is the uploader's own $04 += 7.
    """
    out = bytearray()
    for g in range(len(src) // 7):
        out.append(0)
        out += src[g * 7 : g * 7 + 7]
        out += bytes(8)
    return bytes(out)


def build_graphics(rm: RomMap, root) -> str:
    spec_path = root / "annotations" / "graphics.json"
    spec = json.loads(spec_path.read_text(encoding="utf-8")) if spec_path.exists() else {}
    gfx = [r for r in rm.regions if r["kind"] in ("graphics", "nametable", "attributes")]
    total = sum(r["size"] for r in gfx)

    sheets = []
    for r in sorted((x for x in gfx if x["kind"] == "graphics"), key=lambda r: -r["size"]):
        out = _tiles(rm, r)
        tiles = len(out) // 16
        if not tiles:
            continue
        sheets.append(
            f"<figure><img alt='Tiles from ${r['cpu_addr']:04X}' "
            f"src='{png_data_uri(out[: tiles * 16], 16, 2)}'>"
            f"<figcaption><a href='bank{r['bank']}.html#{h(r['id'])}'>"
            f"bank {r['bank']} ${r['cpu_addr']:04X}</a> &middot; {r['size']:,} B &rarr; "
            f"{tiles} tiles</figcaption></figure>")

    tsets = "".join(
        f"<tr><td class='n'><a href='bank{t['bank']}.html#{h(t['id'])}'>${t['lo']:04X}</a></td>"
        f"<td class='n'>{('PPU $%04X' % t['dest']) if 'dest' in t else 'set by caller'}</td>"
        f"<td class='n'>{t['codec']}</td>"
        f"<td class='n'>{t['count']}</td><td>{h(t['description'][:120])}&hellip;</td></tr>"
        for t in spec.get("table_sets", []))

    codecs = "".join(
        f"<h3>{h(name.upper())} &mdash; ${c['routine']:04X}</h3><p>{h(c['description'])}</p>"
        for name, c in spec.get("codecs", {}).items())

    # Blocks whose subject is known, drawn larger and named.
    named = []
    for item in spec.get("identified", []):
        r = next((x for x in gfx if x["id"] == item["id"]), None)
        if not r:
            continue
        out = _tiles(rm, r)
        tiles = len(out) // 16
        named.append(
            f"<figure><img alt='{h(item['label'])}' src='{png_data_uri(out[: tiles * 16], 8, 3)}'>"
            f"<figcaption><b style='color:var(--fg)'>{h(item['label'])}</b><br>{h(item['note'])}<br>"
            f"<a href='bank{r['bank']}.html#{h(r['id'])}'>bank {r['bank']} ${r['cpu_addr']:04X}</a>"
            f" &middot; {r['size']:,} B &rarr; {tiles} tiles</figcaption></figure>")

    # Tile blocks that are not compressed, so they are drawn from the ROM bytes as they lie.
    # A block with an index table gets that table's own entries turned into the frame order,
    # which keeps the animation on the page honest: it is the sequence the ROM plays.
    raw = []
    for item in spec.get("raw_sheets", []):
        r = next((x for x in rm.regions if x["id"] == item["id"]), None)
        if not r:
            continue
        data = rm.rom[r["offset"] : r["end"]]
        tiles = len(data) // 16
        cols = item.get("columns", 16)
        scale = item.get("scale", 3)
        strip = (f"<img alt='{h(item['label'])}' src='{png_data_uri(data, cols, scale)}'>")

        anim = ""
        idx = item.get("index_table")
        if idx:
            src = next((x for x in rm.regions if x["bank"] == idx["bank"]
                        and x["cpu_addr"] == idx["addr"]), None)
            if src:
                order = [b // 16 for b in rm.rom[src["offset"] : src["offset"] + idx["count"]]]
                # One frame per step, walked by shifting the strip under a one-tile window.
                steps = "".join(
                    f"{i * 100 / len(order):.4f}%{{background-position:-{f * 8 * scale}px 0}}"
                    for i, f in enumerate(order))
                name = f"anim{r['offset']}"
                anim = (
                    f"<style>@keyframes {name}{{{steps}}}"
                    f".{name}{{width:{8 * scale}px;height:{8 * scale}px;"
                    f"background-image:url({png_data_uri(data, tiles, scale)});"
                    f"image-rendering:pixelated;"
                    f"animation:{name} 1.6s steps(1,end) infinite}}</style>"
                    f"<div class='animbox'><div class='{name}'></div>"
                    f"{len(order)} steps<br>of ${idx['addr']:04X}</div>")

        raw.append(
            f"<figure><div class='rawsheet'>{strip}{anim}</div>"
            f"<figcaption><b style='color:var(--fg)'>{h(item['label'])}</b><br>{h(item['note'])}<br>"
            f"<a href='bank{r['bank']}.html#{h(r['id'])}'>bank {r['bank']} ${r['cpu_addr']:04X}</a>"
            f" &middot; {r['size']:,} B &rarr; {tiles} tiles, uncompressed</figcaption></figure>")

    uncompressed = ""
    if raw:
        uncompressed = (
            "<h2>Blocks that are not compressed</h2>"
            f"<p>{h(spec.get('raw_sheets_note', ''))}</p>"
            f"<div class='tiles rawtiles'>{''.join(raw)}</div>")

    # --- metasprites: composed against the pattern table the game actually builds ----
    # A record is a count byte then count entries of signed dx, signed dy, tile,
    # attribute, and the tile numbers index the sprite pattern table at PPU $0000. That
    # table is not any one block in the ROM: bank 1's loader at $98F1 assembles it from
    # a dozen sources. Replaying that loader gives the real sheet, so the pod draws as
    # the pod rather than as whatever planet tiles happened to occupy those slots.
    b1 = rm.rom[rm.meta["banks"][1]["offset"] :][:32768]

    def _loader_imms(code, addr, window=10):
        # Immediates in the few instructions directly before addr. Read by walking
        # forwards from a little earlier, since 6502 code cannot be walked backwards.
        got, a = {}, addr - window
        while a < addr:
            insn = code.at(a)
            if a + insn.size > addr:
                break
            if insn.mode == "imm" and insn.mnemonic in ("LDA", "LDX", "LDY"):
                got[insn.mnemonic] = insn.operand
            a += insn.size or 1
        return got

    def chr_ram(player_base=0xCBC5, player_tiles=64):
        # Replay $98F1's uploads into a 4 KB pattern table. Every source and count is
        # read from the ROM rather than transcribed: each is an LDA/LDY/LDX immediate
        # triple before its JSR $9AE3. The one exception is $99D7, whose pointer is
        # computed as $FB92 plus 96 times an index taken from $D1.
        table = bytearray(0x1000)
        # Which tiles this loader actually fills. A record naming a tile outside them is not
        # being drawn from the game's sheet at all - it is being drawn from bytes nothing
        # wrote - and that is worth knowing rather than showing.
        filled = set([0])                            # $98F5 blanks tile 0
        code = Bank(b1)

        def put(ppu, src, count):
            for t in range(count):
                dst, off = ppu + t * 16, src - 0x8000 + t * 16
                if dst + 16 <= len(table):
                    table[dst : dst + 16] = b1[off : off + 16]
                    filled.add(dst // 16)

        put(0x0010, player_base, player_tiles)   # $98F5 blanks tile 0 first
        ppu = 0x0010 + player_tiles * 16
        a = 0x9937
        while a < 0x9A00:
            insn = code.at(a)
            if insn.mnemonic == "JSR" and insn.operand == 0x9B01:
                st = _loader_imms(code, a)
                if "LDX" in st and "LDY" in st:
                    ppu = ((st["LDX"] << 8) | st["LDY"]) & 0x0FFF
            elif insn.mnemonic == "JSR" and insn.operand == 0x9AE3:
                st = _loader_imms(code, a)
                if {"LDA", "LDY", "LDX"} <= set(st):
                    put(ppu, st["LDA"] | (st["LDY"] << 8), st["LDX"])
                    ppu += st["LDX"] * 16
                else:
                    put(ppu, 0xFB92, 6)
                    ppu += 6 * 16
            a += insn.size or 1
        return bytes(table), filled

    # Two sheets, because pattern table 0 is written by two different loaders and no
    # single snapshot suits every record. Which one each group of records is drawn
    # against is chosen by what those records actually index, measured here rather than
    # assumed: the low-slot table leans on tiles $F9-$FE, which only bank 1's loader
    # fills, and the other two lean on $00-$07, which a planet's sprite set fills.
    planet_chr = decompress(rm.rom[rm.meta["banks"][5]["offset"] :][:32768],
                            0xA5EC - 0x8000, 3072)
    player_chr, player_filled = chr_ram()

    # Two low-slot records draw against a sheet some OTHER screen's loader builds, and both
    # are established by a traced far call rather than by matching pixels. Bank 0 $83F0 and
    # $D086 far-call bank 6 entry 3 - $859A, which decompresses $D7C3 to CHR $0C00 - in the
    # instructions before they give object slot $0B sprite $9D; and bank 0 $C1AB far-calls
    # bank 6 entry $12, the cyberzone splash, which puts $D12D at CHR $0000, having set
    # sprite $9E at $C19E. Drawn, the first reads FEDERATION OF SPACE LOONIES and the second
    # CYBERZONE / COLLECT 10 GEMS / BEFORE TIME CATCHES UP, which is the pixels agreeing with
    # the call graph rather than standing in for it.
    b6 = rm.rom[rm.meta["banks"][6]["offset"] :][:32768]

    def _sheet_at(src: int, length: int, first_tile: int) -> bytes:
        table = bytearray(0x1000)
        blob = decompress(b6, src - 0x8000, length)
        at = first_tile * 16
        table[at : at + len(blob)] = blob[: 0x1000 - at]
        return bytes(table)

    MS_SHEET_OVERRIDE = {
        0x9D: ("the Space Loonies logo bank 6 $859A decompresses from $D7C3 to CHR $0C00",
               _sheet_at(0xD7C3, 0x0312, 0xC0)),
        0x9E: ("the cyberzone splash sprites bank 6 $85AE decompresses from $D12D to CHR $0000",
               _sheet_at(0xD12D, 0x01D0, 0x00)),
    }

    def sprite_tile(sheet, n, hflip, vflip):
        if n * 16 + 16 > len(sheet):
            return [[0] * 8 for _ in range(8)]
        o = n * 16
        px = [[((sheet[o + y] >> (7 - x)) & 1)
               | (((sheet[o + 8 + y] >> (7 - x)) & 1) << 1)
               for x in range(8)] for y in range(8)]
        if hflip:
            px = [row[::-1] for row in px]
        if vflip:
            px = px[::-1]
        return px

    def metasprite(ptr, sheet):
        """Compose one record into a pixel grid, or None for a pointer outside the block."""
        if not 0xABCF <= ptr < 0xC88C:
            return None
        n = b1[ptr - 0x8000]
        if n == 0:  # the 3-byte shorthand: one sprite, no offsets
            entries = [(0, 0, b1[ptr - 0x8000 + 1], b1[ptr - 0x8000 + 2])]
        else:
            entries = []
            for i in range(n):
                dx, dy, tl, at = b1[ptr - 0x8000 + 1 + 4 * i : ptr - 0x8000 + 5 + 4 * i]
                entries.append((dx - 256 if dx > 127 else dx,
                                dy - 256 if dy > 127 else dy, tl, at))
        x0 = min(e[0] for e in entries)
        y0 = min(e[1] for e in entries)
        grid = [[0] * (max(e[0] for e in entries) - x0 + 8)
                for _ in range(max(e[1] for e in entries) - y0 + 8)]
        for dx, dy, tl, at in entries:
            px = sprite_tile(sheet, tl, at & 0x40, at & 0x80)
            for y in range(8):
                for x in range(8):
                    if px[y][x]:
                        grid[dy - y0 + y][dx - x0 + x] = px[y][x]
        return grid

    # A record's tile numbers are relative to the block that object's graphics were uploaded
    # to, and $8F80 adds the base the screen loader recorded - so each sprite ID is drawn
    # against its own block laid at tile 0, which is what the base makes it.
    #
    # THE TWO KEYED TABLES ARE NOT ONE TABLE. The loader reads two length-prefixed runs per
    # screen and looks the first up in $CAB4 and the second in $CB13 ($C953 swaps them), then
    # files a $CAB4 hit into $05CF/$05DF and anything else into $05EF/$05F7 ($C90D). At draw
    # time $8D83 picks the array pair on `CPY #$0F` against the OBJECT SLOT, and $8E73 picks
    # the metasprite pointer table on the same test. So $CAB4 pairs with $A899 and $CB13 pairs
    # with $AA1B, and nineteen sprite IDs appear in both with different sources. Merging them -
    # which this page did - hands low-slot records an enemy's tiles.
    def keyed(tbl_lo, tbl_hi):
        blocks, sheet = [], {}
        for a in range(tbl_lo, tbl_hi, 5):
            r = b1[a - 0x8000 : a - 0x8000 + 5]
            blocks.append((r[0], r[1], r[2] | (r[3] << 8), r[4]))
        for first, last, src, count in blocks:
            table = bytearray(0x1000)
            table[: count * 16] = b1[src - 0x8000 : src - 0x8000 + count * 16]
            for sid in range(first, last):
                sheet.setdefault(sid, bytes(table))
        return blocks, sheet

    high_blocks, high_sheet = keyed(0xCAB4, 0xCB13)
    low_blocks, low_sheet = keyed(0xCB13, 0xCB45)
    object_blocks = high_blocks + low_blocks

    def ms_split(lo, hi, n):
        return [b1[lo - 0x8000 + i] | (b1[hi - 0x8000 + i] << 8) for i in range(n)]

    # $96-$99 name tiles $A6-$AC, $AD-$B6, $B7-$C0 and $C1-$CB - exactly contiguous, no gap and
    # no overlap, 38 tiles, each laid out in the same four rows and every entry on palette 2.
    # Four records tiling one run like that are four quarters of one picture, and no upload to
    # tile $A6 has been found in any bank, so its sheet is not established. $99 alone happens to
    # name tiles $98F1 does fill, which would let it through the coverage test below and draw a
    # quarter of a picture out of unrelated bytes; the run is kept together instead. $9F is tile
    # $A6, the first tile of the same run.
    MS_ONE_PICTURE = {0x96, 0x97, 0x98, 0x99, 0x9F}

    def _all_filled(sid: int) -> bool:
        """Does $98F1 fill every tile this low-slot record names?

        Necessary, not sufficient. A record whose tiles the loader never writes is certainly
        not being drawn from the game's own sheet; one whose tiles it does write may still
        belong to some other screen, and $96-$99 are the case in point - they pass this test
        on $99 alone and none of the four is the game screen's.
        """
        ptr = b1[0xAA1B - 0x8000 + sid] | (b1[0xAAF5 - 0x8000 + sid] << 8)
        if not 0xA54C <= ptr < 0xC88C:
            return False
        n = b1[ptr - 0x8000]
        tiles = ([b1[ptr - 0x8000 + 1]] if n == 0
                 else [b1[ptr - 0x8000 + 3 + 4 * i] for i in range(n)])
        return sid not in MS_ONE_PICTURE and all(t in player_filled for t in tiles)

    ms_groups = []
    for label, note, ptrs, sheet_for in [
        ("Enemies", "the table at $A899, read for object slots $0F and up, each record "
         "drawn against the tile block its own sprite ID maps to in the keyed table at "
         "$CAB4. These records hold tile numbers relative to that block, not indices into "
         "any fixed sheet, which is why every attempt to match them against one failed. "
         "See GAME.md section 7",
         ms_split(0xA899, 0xA95A, 0xC1), lambda sid: high_sheet.get(sid)),
        ("The pod's own slots", "the table at $AA1B, read for slots below $0F. Three sources, "
         "in that order: the record's own block in the keyed table at $CB13 where one covers "
         "the sprite ID - which is how the shield, the booster and the navigator come out as "
         "themselves - then the two IDs whose screen is established below, then the pattern "
         "table bank 1's loader at $98F1 builds, for records whose tiles that loader really "
         "writes. The early records are the pod breaking up - hull fragments flung outwards, "
         "which is why they read as scattered arcs rather than as a craft. Identified by the "
         "project owner",
         ms_split(0xAA1B, 0xAAF5, 0xDA),
         lambda sid: (low_sheet.get(sid)
                      or (MS_SHEET_OVERRIDE[sid][1] if sid in MS_SHEET_OVERRIDE else None)
                      or (player_chr if _all_filled(sid) else None))),
        ("The reversed set", "the table at $A859, indexed backwards from $20, drawn against "
         "the planet sprite set", ms_split(0xA859, 0xA879, 32), lambda sid: planet_chr),
    ]:
        figs, blank, nosheet = [], 0, 0
        for sid, ptr in enumerate(ptrs):
            sheet = sheet_for(sid)
            if sheet is None:
                # Nothing establishes what this record's tile numbers count from, so there is
                # nothing honest to draw it against. Counted, not drawn.
                if metasprite(ptr, b"") is not None or 0xA54C <= ptr < 0xC88C:
                    nosheet += 1
                continue
            grid = metasprite(ptr, sheet)
            if grid is None:
                continue
            # A record whose tiles are all outside what this sheet loads composes to
            # nothing; showing an empty box would only pretend to draw it.
            if not any(v for row in grid for v in row):
                blank += 1
                continue
            figs.append(f"<figure><img alt='sprite ${sid:02X}' "
                        f"src='{pixels_png_uri(grid, 2)}'>"
                        f"<figcaption>${sid:02X}</figcaption></figure>")
        ms_groups.append(
            f"<h3>{h(label)}</h3><p class='cap'>{len(figs)} shapes drawn &mdash; {h(note)}. "
            f"{blank} more records reference only tiles this sheet does not load, and are "
            f"skipped rather than drawn empty"
            + (f"; {nosheet} are withheld because nothing establishes what their tile numbers "
               f"count from" if nosheet else "")
            + f".</p><div class='msgrid'>{''.join(figs)}</div>")

    # Which block each sprite-ID range draws from, one table at a time - because they ARE two
    # tables. Each is checked against its own metasprite pointer table: a range whose records
    # name exactly as many distinct tiles as its block holds, numbered from zero, is a range
    # read the right way round. Under the merged model that came out 21 of 29; keeping the
    # pairs together gives 28, and the one exception is the $B9 = 0 absolute-tile case.
    def range_section(title, blocks, ms_base, ms_hi, note):
        exact, rows = 0, []
        for first, last, src, count in sorted(blocks):
            used = set()
            for sid in range(first, last):
                ptr = b1[ms_base - 0x8000 + sid] | (b1[ms_hi - 0x8000 + sid] << 8)
                n = b1[ptr - 0x8000] if 0xA000 <= ptr < 0xC88C else None
                if n is None:
                    continue
                if n == 0:
                    used.add(b1[ptr - 0x8000 + 1])
                else:
                    used.update(b1[ptr - 0x8000 + 3 + 4 * i] for i in range(n))
            fit = bool(used) and max(used) < count and len(used) == count
            exact += fit
            rows.append(
                f"<tr class='{'hit' if fit else ''}'>"
                f"<td class='n'>${first:02X}&ndash;${last - 1:02X}</td>"
                f"<td class='n'>{last - first}</td>"
                f"<td class='n'><a href='bank1.html#bank1.gfx_{src:04X}'>${src:04X}</a></td>"
                f"<td class='n'>{count}</td><td class='n'>{len(used)}</td>"
                f"<td class='n'>{'yes' if fit else '&mdash;'}</td></tr>")
        return (f"<h4>{h(title)}</h4><p class='cap'>{note} "
                f"<b>{exact} of {len(rows)}</b> ranges name exactly as many distinct tiles as "
                f"their block holds, numbered from zero.</p>"
                "<table><tr><th>Sprite IDs</th><th>IDs</th><th>Block</th><th>Tiles</th>"
                f"<th>Distinct used</th><th>Exact</th></tr>{''.join(rows)}</table>"), exact

    hi_html, hi_exact = range_section(
        "$CAB4 — filed into $05CF/$05DF, for object slots $0F and up", high_blocks,
        0xA899, 0xA95A, "Checked against the metasprite pointer table at $A899.")
    lo_html, lo_exact = range_section(
        "$CB13 — filed into $05EF/$05F7, for object slots below $0F", low_blocks,
        0xAA1B, 0xAAF5, "Checked against the metasprite pointer table at $AA1B.")
    range_table = (
        "<h3>Which block each sprite ID draws from</h3>"
        "<p class='cap'>The 29 keyed records the screen loader reads, split the way it reads "
        "them. The two key bytes of a record are the ends of a sprite-ID range and they chain, "
        "one record's second byte being the next record's first.</p>"
        + hi_html + lo_html
        + "<div class='note'><b>Correction: these are two tables, not two halves of one</b>"
        "<p>This page used to merge them and check every range against $A899. Nothing searches "
        "one table and then the other: the loader reads <b>two</b> length-prefixed runs per "
        "screen, looks the first up in $CAB4 and the second in $CB13 (it swaps them at $C953), "
        "and files a $CAB4 hit into $05CF/$05DF and anything else into $05EF/$05F7 at $C90D. At "
        "draw time $8D83 chooses the array pair with <code>CPY #$0F</code> on the "
        "<b>object slot</b>, and $8E73 chooses the metasprite pointer table with the same test. "
        "Nineteen sprite IDs appear in both keyed tables with different sources, so the merge "
        "quietly gave low-slot objects an enemy's tiles &mdash; which is what the shield item "
        f"on the <a href='equipment.html'>Equipment page</a> was. Read as pairs, {hi_exact + lo_exact} "
        "of the 29 ranges account for their block exactly; merged, it was 21, and the eight "
        "failures were explained away.</p></div>"
        "<div class='note'><b>One record each, no sharing</b>"
        f"<p>The {len(high_sheet)} sprite IDs the $CAB4 ranges cover have "
        f"{len({b1[0xA899 - 0x8000 + s] | (b1[0xA95A - 0x8000 + s] << 8) for s in high_sheet})} "
        "distinct metasprite records between them &mdash; every ID has its own shape, and none is "
        "reused for a second object. What <em>is</em> shared is the tile block: those IDs draw from "
        f"{len(high_blocks)} blocks, so the five ball-enemy variants at $7E&ndash;$82, for instance, "
        "are five separate records reading one 18-tile block at $ED95. The other kind of reuse is the "
        "horizontal flip, which the renderer does arithmetically by negating the X offsets &mdash; so a "
        "shape that faces both ways is still stored once.</p></div>")

    metasprites = (
        "<h2>Metasprites</h2>"
        "<p>Objects bigger than one hardware sprite are stored in bank 1 as "
        "<a href='bank1.html#bank1.tbl_ABCF'>metasprite records</a> &mdash; a count, then that many "
        "entries of signed X offset, signed Y offset, tile and attribute. Composing each record from "
        "its own bytes draws every shape in the game, captioned with the sprite ID that selects it. "
        "Horizontal flip is arithmetic - the renderer negates the X offsets - so each shape is stored "
        "once and faces one way.</p>"
        "<p class='cap'>The records store tile numbers, not pixels, so drawing one means knowing what "
        "those numbers count from. For an enemy they count from zero within that object's own "
        "uploaded block: bank 1's screen loader at $C88C records each sprite-ID range's base tile, "
        "$8D83 looks it up into $B9, and $8F80 adds it on the way to OAM. Each of those records is "
        "drawn below against its own block. Where no range covers the ID, $B9 stays zero and the "
        "numbers are absolute &mdash; and then <b>there is no single sheet to draw them against</b>. "
        "Pattern table 0 is whatever the current screen's loaders left there: bank 5 fills it with a "
        "planet's sprite set, bank 1's $98F1 overwrites the first 65 tiles with the pod and patches a "
        "dozen more slots, the screen loader lays that screen's own blocks from tile $41 upward, and "
        "other screens replace the lot. A record belonging to one screen drawn against another's "
        "sheet composes real pixels into nothing recognisable, so this page draws an absolute-tile "
        "record only where something establishes which sheet it means. The greys are colour indices, "
        "not game colours.</p>"
        "<div class='note'><b>Correction: two records were drawn against the wrong sheet, and 52 "
        "against one that is only a guess</b>"
        "<p>Reported by the project owner. The low-slot group used to draw every record with no keyed "
        "block against the sheet $98F1 builds, as though that were <i>the</i> sprite sheet. Two of "
        "them have a sheet that is established by a traced far call, and they are the two most "
        "obviously wrong when it is ignored:</p>"
        "<table><tr><th>ID</th><th>Sheet</th><th>What establishes it</th><th>Drawn, it reads</th></tr>"
        "<tr><td class='n'>$9D</td><td class='n'>bank 6 $D7C3, 62 tiles, CHR $0C00</td>"
        "<td>bank 0 $83F0 and $D086 far-call bank 6 entry 3 &mdash; $859A, whose own annotation "
        "already said the tiles land where <q>the metasprite record at bank 1 $BE47 expects them</q> "
        "&mdash; in the instructions before they give object slot $0B sprite $9D</td>"
        "<td>FEDERATION OF SPACE LOONIES</td></tr>"
        "<tr><td class='n'>$9E</td><td class='n'>bank 6 $D12D, CHR $0000</td>"
        "<td>bank 0 $C19E sets sprite $9E and $C1AB far-calls bank 6 entry $12, the cyberzone "
        "splash</td><td>CYBERZONE / COLLECT 10 GEMS / BEFORE TIME CATCHES UP</td></tr></table>"
        "<p>The lettering agreeing with the call graph is corroboration, not the argument. For the "
        "remaining absolute-tile records the test is weaker and is stated as such: a record is drawn "
        "only if $98F1 fills <i>every</i> tile it names, which is necessary and not sufficient. 52 "
        "are withheld under it. $96&ndash;$99 are the case that shows why it is not sufficient "
        "&mdash; they name tiles $A6&ndash;$AC, $AD&ndash;$B6, $B7&ndash;$C0 and $C1&ndash;$CB, "
        "exactly contiguous with no gap and no overlap, all on palette 2 and all laid out in the same "
        "four rows, so they are four quarters of one 38-tile picture. No upload to tile $A6 has been "
        "found in any bank. $99 alone would pass the coverage test and draw a quarter of that picture "
        "out of unrelated bytes, so the run is withheld together. <b>Finding what uploads tile $A6 is "
        "the open question here.</b></p></div>"
        + "".join(ms_groups) + range_table)

    # --- nametable animations: tile numbers drawn against their own bank's tiles ----
    nt_blocks = []
    for item in spec.get("nametable_sheets", []):
        r = next((x for x in rm.regions if x["id"] == item["id"]), None)
        if not r:
            continue
        # An animation may change tile set part way through, so each segment of frames
        # names its own source. Frames outside every segment are not drawn.
        segs = []
        for seg in item["tile_segments"]:
            segs.append((seg["first"], seg["last"],
                         decompress(rm.rom[rm.meta["banks"][seg["bank"]]["offset"] :][:32768],
                                    seg["addr"] - 0x8000, seg["length"]),
                         seg["addr"]))
        nums = rm.rom[r["offset"] : r["end"]]
        w, hgt, nframes = item["width"], item["height"], item["frames"]

        # The block's own attributes and palette, so the frames can be drawn in the
        # colours the PPU would produce rather than in the placeholder greys.
        att, pal = item.get("attributes"), item.get("palette")
        attr_bank = rm.rom[rm.meta["banks"][att["bank"]]["offset"] :][:32768] if att else None
        pal_bank = rm.rom[rm.meta["banks"][pal["bank"]]["offset"] :][:32768] if pal else None
        bgpal = None
        if pal:
            raw = pal_bank[pal["addr"] - 0x8000 : pal["addr"] - 0x8000 + 32]
            # The set is copied into the palette buffer starting at first_index, which
            # mirrors PPU $3F00; $3F00 itself is written elsewhere, so black stands in.
            slots = [0x0F] * 32
            for k, v in enumerate(raw):
                if pal["first_index"] + k < 32:
                    slots[pal["first_index"] + k] = v
            bgpal = [[slots[0]] + slots[p * 4 + 1 : p * 4 + 4] for p in range(4)]

        def frame_attrs(f):
            grid = [[3] * w for _ in range(hgt + 1)]
            if not att:
                return grid
            for row in range(att["rows_per_frame"]):
                base = att["addr"] - 0x8000 + (f * att["rows_per_frame"] + row) * 4
                for bi, byte in enumerate(attr_bank[base : base + 4]):
                    for quad, (dy, dx) in enumerate(((0, 0), (0, 2), (2, 0), (2, 2))):
                        v = (byte >> (quad * 2)) & 3
                        for yy in range(2):
                            for xx in range(2):
                                ty, tx = row * 4 + dy + yy, bi * 4 + dx + xx
                                if ty < len(grid) and tx < w:
                                    grid[ty][tx] = v
            return grid

        figs = []
        for f in range(nframes):
            tiles = next((t for lo, hi, t, _ in segs if lo <= f <= hi), None)
            src_addr = next((a for lo, hi, _, a in segs if lo <= f <= hi), None)
            if tiles is None:
                continue
            A = frame_attrs(f)
            px = [[0] * (w * 8) for _ in range(hgt * 8)]
            for i in range(w * hgt):
                t = nums[f * w * hgt + i]
                o = t * 16
                if o + 16 > len(tiles):
                    continue
                cx, cy = (i % w) * 8, (i // w) * 8
                entry = bgpal[A[i // w][i % w]] if bgpal else None
                for y in range(8):
                    for x in range(8):
                        v = (((tiles[o + y] >> (7 - x)) & 1)
                             | (((tiles[o + 8 + y] >> (7 - x)) & 1) << 1))
                        px[cy + y][cx + x] = (
                            tuple(int(NES_RGB[entry[v] & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
                            if entry else v)
            uri = rgb_png_uri(px, 2) if bgpal else pixels_png_uri(px, 2)
            figs.append(f"<figure><img alt='frame {f}' src='{uri}'>"
                        f"<figcaption>{f}<br><span style='opacity:.6'>"
                        f"${src_addr:04X}</span></figcaption></figure>")
        nt_blocks.append(
            f"<h3>{h(item['label'])}</h3><p class='cap'>{h(item['note'])}</p>"
            f"<div class='msgrid'>{''.join(figs)}</div>")
    nametables = ("<h2>Drawn out of background tiles</h2>" + "".join(nt_blocks)) if nt_blocks else ""

    # --- whole screens: nametable, attributes, tiles and palette composed together ----
    screen_blocks = []
    for item in spec.get("screens", []):
        def blk(key):
            # One block can supply both the nametable and the attributes: decoding past
            # the end of $2000's 960 bytes lands in the attribute table at $23C0, so a
            # spec entry may name the same block twice with a skip.
            b = item[key]
            data = rm.rom[rm.meta["banks"][b["bank"]]["offset"] :][:32768]
            out = decompress(data, b["addr"] - 0x8000, b["length"], b.get("bias", 0))
            if "second" in b:   # a pattern table filled by two uploads at different addresses
                extra = decompress(data, b["second"]["addr"] - 0x8000, b["second"]["length"])
                buf = bytearray(0x1000)
                buf[: len(out)] = out[:0x1000]
                at = b["second"]["at"]
                buf[at : at + len(extra)] = extra[: 0x1000 - at]
                return bytes(buf)
            return out[b["skip"]:] if "skip" in b else out
        nt, at, tl = blk("nametable"), blk("attributes"), blk("tiles")
        # A screen may switch the background pattern table part way down, on a sprite 0
        # hit. Rows from split_row use the second table.
        tl_below = blk("tiles_below") if "tiles_below" in item else None
        split_row = item.get("split_row", 99)
        # A screen whose palette has not been traced is drawn in the placeholder greys
        # rather than in a colour scheme nobody has established.
        pb = item.get("palette")
        bgp = None
        if pb:
            raw = rm.rom[rm.meta["banks"][pb["bank"]]["offset"] :][:32768]
            raw = raw[pb["addr"] - 0x8000 : pb["addr"] - 0x8000 + 32]
            slots = [0x0F] * 32
            for k, v in enumerate(raw):
                if pb["first_index"] + k < 32:
                    slots[pb["first_index"] + k] = v
            bgp = [[slots[0]] + slots[p * 4 + 1 : p * 4 + 4] for p in range(4)]
        rows_shown = item.get("rows", 30)

        px = [[(0, 0, 0) if bgp else 0] * (32 * 8) for _ in range(rows_shown * 8)]
        for i in range(min(rows_shown * 32, len(nt))):
            t, tx, ty = nt[i], i % 32, i // 32
            o = t * 16
            cell = at[(ty // 4) * 8 + (tx // 4)] if (ty // 4) * 8 + (tx // 4) < len(at) else 0
            quad = ((ty % 4) // 2) * 2 + ((tx % 4) // 2)
            entry = bgp[(cell >> (quad * 2)) & 3] if bgp else None
            sheet = tl_below if (tl_below is not None and ty >= split_row) else tl
            for y in range(8):
                for x in range(8):
                    v = 0 if o + 16 > len(sheet) else (((sheet[o + y] >> (7 - x)) & 1)
                                                       | (((sheet[o + 8 + y] >> (7 - x)) & 1) << 1))
                    px[ty * 8 + y][tx * 8 + x] = (tuple(
                        int(NES_RGB[entry[v] & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
                        if bgp else v)
        uri = rgb_png_uri(px, 2) if bgp else pixels_png_uri(px, 2)
        screen_blocks.append(
            f"<figure><img alt='{h(item['label'])}' src='{uri}' style='width:100%'>"
            f"<figcaption><b style='color:var(--fg)'>{h(item['label'])}</b><br>"
            f"{h(item['note'])}</figcaption></figure>")
    screens = ("<h2>A screen, put back together</h2>" + "".join(screen_blocks)) if screen_blocks else ""

    # --- the planet landing screens, driven by bank 5's four parallel tables ---------
    # --- a shape drawn entirely from sprites, with its own CHR upload ---------------
    sprite_scenes = []
    for item in spec.get("sprite_scenes", []):
        rec, tl, pb = item["record"], item["tiles"], item.get("palette")
        rbank = rm.rom[rm.meta["banks"][rec["bank"]]["offset"] :][:32768]
        chr_ = bytearray(0x1000)
        # A scene's tiles are usually a compressed block; some are stored as they lie.
        tsrc = rm.rom[rm.meta["banks"][tl["bank"]]["offset"] :][:32768]
        blob = (tsrc[tl["addr"] - 0x8000 : tl["addr"] - 0x8000 + tl["length"]]
                if tl.get("codec") == "raw"
                else decompress(tsrc, tl["addr"] - 0x8000, tl["length"]))
        chr_[tl["at"] : tl["at"] + len(blob)] = blob[: 0x1000 - tl["at"]]

        # A scene whose palette has not been traced is drawn in the placeholder greys
        # rather than in a colour scheme nobody has established.
        sp = None
        if pb:
            praw = rm.rom[rm.meta["banks"][pb["bank"]]["offset"] :][:32768]
            pi = pb["set"]
            psrc = praw[0xF71E - 0x8000 + pi * 2] | (praw[0xF71F - 0x8000 + pi * 2] << 8)
            pdest, plen = praw[0xF756 - 0x8000 + pi], praw[0xF772 - 0x8000 + pi]
            slots = [0x0F] * 32
            for k, v in enumerate(praw[psrc - 0x8000 : psrc - 0x8000 + plen]):
                if pdest + k < 32:
                    slots[pdest + k] = v
            sp = [[slots[0]] + [slots[0x11 + q * 4 + k] for k in range(3)] for q in range(4)]

        # One scene may be several objects placed at the same position - the words of GAME
        # OVER are two, each carrying alternating letters - so a record is a list.
        ids = rec["sprite_id"]
        ents = []
        for sid in (ids if isinstance(ids, list) else [ids]):
            ptr = (rbank[rec["table_lo"] - 0x8000 + sid]
                   | (rbank[rec["table_hi"] - 0x8000 + sid] << 8))
            for k in range(rbank[ptr - 0x8000]):
                dx, dy, tn, at = rbank[ptr - 0x8000 + 1 + 4 * k : ptr - 0x8000 + 5 + 4 * k]
                ents.append((dx - 256 if dx > 127 else dx,
                             dy - 256 if dy > 127 else dy, tn, at))
        x0 = min(e[0] for e in ents); y0 = min(e[1] for e in ents)
        w = max(e[0] for e in ents) - x0 + 8
        hh = max(e[1] for e in ents) - y0 + 8
        back = tuple(int(NES_RGB[slots[0] & 0x3F][k:k + 2], 16) for k in (0, 2, 4)) if sp else 0
        px = [[back] * w for _ in range(hh)]
        for dx, dy, tn, at in ents:
            o, entry = tn * 16, sp[at & 3] if sp else None
            for y in range(8):
                for x in range(8):
                    v = ((chr_[o + y] >> (7 - x)) & 1) | (((chr_[o + 8 + y] >> (7 - x)) & 1) << 1)
                    if v:
                        px[dy - y0 + y][dx - x0 + x] = (tuple(
                            int(NES_RGB[entry[v] & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
                            if sp else v)
        uri = rgb_png_uri(px, 2) if sp else pixels_png_uri(px, 2)
        sprite_scenes.append(
            f"<figure><img alt='{h(item['label'])}' src='{uri}'>"
            f"<figcaption><b style='color:var(--fg)'>{h(item['label'])}</b><br>{h(item['note'])}<br>"
            f"{len(ents)} hardware sprites &middot; {w}&times;{hh} pixels"
            f"{'' if sp else ' &middot; palette not traced, drawn in placeholder greys'}"
            f"</figcaption></figure>")
    sprites_section = (("<h2>Drawn entirely from sprites</h2>"
                        f"<div class='tiles scenes'>{''.join(sprite_scenes)}</div>")
                       if sprite_scenes else "")

    planets = ""
    ps = spec.get("planet_screens")
    if ps:
        t, fb = ps["tables"], ps["fallback"]
        pbank = rm.rom[rm.meta["banks"][t["bank"]]["offset"] :][:32768]
        fbank = rm.rom[rm.meta["banks"][fb["bank"]]["offset"] :][:32768]

        def slot_entry(base, i):
            o = base - 0x8000
            return (pbank[o + i] | (pbank[o + 7 + i] << 8),
                    pbank[o + 14 + i] | (pbank[o + 21 + i] << 8))

        figs = []
        for i in range(t["count"]):
            nsrc, _ = slot_entry(t["nametable"], i)
            asrc, _ = slot_entry(t["attributes"], i)
            if nsrc in (0x0000, 0xFFFF):
                continue                       # slot 3 is empty
            nt = pbank[nsrc - 0x8000 : nsrc - 0x8000 + 960]
            at = pbank[asrc - 0x8000 : asrc - 0x8000 + 64]
            pair = []   # not 'sheets': that name is the tile-sheet figures list above
            for key, fbk in (("pt1", fb["pt1"]), ("pt0", fb["pt0"])):
                src, ln = slot_entry(t[key], i)
                pair.append(decompress(fbank, fbk["addr"] - 0x8000, fbk["length"])
                            if src == 0xFFFF else decompress(pbank, src - 0x8000, ln))
            above, below = pair
            pal_i = ps["palette_base"] + i
            praw = rm.rom[rm.meta["banks"][0]["offset"] :][:32768]
            psrc = praw[0xF71E - 0x8000 + pal_i * 2] | (praw[0xF71F - 0x8000 + pal_i * 2] << 8)
            pdest, plen = praw[0xF756 - 0x8000 + pal_i], praw[0xF772 - 0x8000 + pal_i]
            slots = [0x0F] * 32
            for k, v in enumerate(praw[psrc - 0x8000 : psrc - 0x8000 + plen]):
                if pdest + k < 32:
                    slots[pdest + k] = v
            bgp = [[slots[0]] + slots[p * 4 + 1 : p * 4 + 4] for p in range(4)]

            px = [[(0, 0, 0)] * (32 * 8) for _ in range(30 * 8)]
            for n in range(960):
                tn, tx, ty = nt[n], n % 32, n // 32
                sheet = below if ty >= ps["split_row"] else above
                o = tn * 16
                cell = at[(ty // 4) * 8 + (tx // 4)]
                quad = ((ty % 4) // 2) * 2 + ((tx % 4) // 2)
                entry = bgp[(cell >> (quad * 2)) & 3]
                for y in range(8):
                    for x in range(8):
                        v = 0 if o + 16 > len(sheet) else (((sheet[o + y] >> (7 - x)) & 1)
                                                           | (((sheet[o + 8 + y] >> (7 - x)) & 1) << 1))
                        px[ty * 8 + y][tx * 8 + x] = tuple(
                            int(NES_RGB[entry[v] & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
            figs.append(f"<figure><img alt='graphics set {i}' src='{rgb_png_uri(px, 1)}'>"
                        f"<figcaption>set {i} &middot; palette ${pal_i:02X}</figcaption></figure>")
        planets = ("<h2>The planet landing screens</h2>"
                   f"<p class='cap'>{h(ps['note'])}</p>"
                   f"<div class='tiles' style='grid-template-columns:repeat(auto-fill,minmax(270px,1fr))'>"
                   f"{''.join(figs)}</div>")



    pal_regions = [r for r in rm.regions if r["kind"] == "palette"]
    palettes = ""
    if pal_regions:
        blocks = "".join(
            f"<h3>{h(r['name'])} &mdash; bank {r['bank']} "
            f"<a href='bank{r['bank']}.html#{h(r['id'])}'>${r['cpu_addr']:04X}</a>, {r['size']} bytes</h3>"
            # The bank 0 table is stored as three-colour triples; the others group in
            # fours. Take the grouping from whichever divides the block.
            + palette_swatches(rm.rom[r["offset"] : r["end"]],
                               3 if r["size"] % 4 else 4)
            for r in pal_regions)
        palettes = (
            "<h2>Palettes</h2>"
            "<p>The NES has no colour values in the usual sense: a byte selects one of 64 entries the "
            "PPU generates itself, so palette data is a run of indices no greater than <code>$3F</code>. "
            "Nothing else in this ROM looks like that, which is how these blocks were found &mdash; "
            "though what confirms them is the destination, since every one is copied into the palette "
            "buffer at <code>$0076</code> rather than sent to the PPU directly.</p>"
            "<p class='cap'>Grouped by whichever of three or four divides the block - the bank 0 table is "
            "stored as three-colour triples because the fourth is the shared background, the others in "
            "fours. The grouping is a display choice; the bytes are a flat run. The "
            "colours are an approximation: the 2C02 emits an NTSC signal, not RGB, so any table like "
            "this is one interpretation of it.</p>"
            + blocks)

    identified = ""
    if named:
        identified = (
            "<h2>Blocks we can name</h2>"
            f"<p>{h(spec.get('identified_note', ''))}</p>"
            f"<div class='tiles'>{''.join(named)}</div>")

    # The font gets its own section: it is the one block on this page whose encoding is not
    # tile-shaped, so drawing it beside the tile sheets without saying so would be a lie by
    # layout. Its glyph order is listed too, because that is what the picture establishes.
    font = ""
    fspec = spec.get("font")
    if fspec:
        fr = next((x for x in rm.regions if x["id"] == fspec["id"]), None)
        if fr:
            glyphs = _font7(rm.rom[fr["offset"] : fr["end"]])
            rows = "".join(
                f"<tr><td class='n'>{h(e['glyphs'])}</td><td class='n'>{h(e['codes'])}</td>"
                f"<td>{h(e['what'])}</td></tr>" for e in fspec.get("order", []))
            font = (
                f"<h2>{h(fspec['label'])}</h2>"
                f"<p>{h(fspec['note'])}</p>"
                f"<figure class='fontsheet'><img alt='{h(fspec['label'])}' "
                f"src='{png_data_uri(glyphs, fspec.get('columns', 22), fspec.get('scale', 3))}'>"
                f"<figcaption><a href='bank{fr['bank']}.html#{h(fr['id'])}'>bank {fr['bank']} "
                f"${fr['cpu_addr']:04X}</a> &middot; {fr['size']:,} B &rarr; "
                f"{len(glyphs) // 16} glyphs, 1bpp, seven rows each</figcaption></figure>"
                f"<table><tr><th>Glyphs</th><th>Codes</th><th></th></tr>{rows}</table>")

    return page("Graphics - Solar Jetman ROM map", "graphics.html", f"""
<h1>Graphics</h1>
<p class='lede'>The cartridge has no character ROM, so every tile is uploaded from program ROM at
runtime. {total:,} bytes of it are documented.</p>
<div class='stats'>
  <div><b>{len(gfx)}</b><span>blocks</span></div>
  <div><b>{size(total)}</b><span>documented</span></div>
  <div><b>{len(sheets)}</b><span>tile sheets drawn</span></div>
  <div><b>100%</b><span>of bank 5</span></div>
</div>
<h2>The codecs</h2>
{codecs}
<div class='note'><b>How the codec was confirmed</b>
<p>Three ways, independently. Rendering the output as tiles is unambiguous: the wrong variants
produce noise, this one produces recognisable ships and terrain. Four of the seven blocks decode to
an exact multiple of 16 bytes &mdash; whole tiles. And the blocks tile bank 5's
<code>$828A-$FA20</code> end to end with no gaps at all.</p></div>
{identified}
{font}
{uncompressed}
{metasprites}
{nametables}
{screens}
{planets}
{sprites_section}
{palettes}
<h2>Loader tables</h2>
<p>Bank 5's first entry loads one complete planet, choosing every block by the planet index in
<code>$05FF</code>. Each table set is four parallel arrays: source low, source high, length low,
length high. A source high byte of <code>$FF</code> means the block is not in this bank and the
loader far-calls bank 7 instead.</p>
<table><tr><th>Table</th><th>Destination</th><th>Codec</th><th>Slots</th><th></th></tr>
{tsets}</table>
<h2>Every tile block, decompressed</h2>
<p class='cap'>Drawn straight out of the ROM by this build. Colours are arbitrary &mdash; the NES
palette is chosen at runtime and is not part of the tile data.</p>
<div class='tiles'>{"".join(sheets)}</div>""")


# --------------------------------------------------------------------------- sound

def build_sound(rm: RomMap, root) -> str:
    path = root / "annotations" / "sound.json"
    if not path.exists():
        return page("Sound - Solar Jetman ROM map", "sound.html", "<h1>Sound</h1><p>Not yet mapped.</p>")
    spec = json.loads(path.read_text(encoding="utf-8"))

    bank = spec["data"]["bank"]
    base = rm.meta["banks"][bank]["offset"]
    data = rm.rom[base : base + 32768]
    tracks = {r["cpu_addr"]: r for r in rm.regions if r["kind"] == "music"}

    tables = {t["id"]: t for t in spec["tables"]}
    song_t = tables["bank4.song_table"]
    sfx_t = tables["bank4.sfx_table"]
    tempo_t = tables["bank4.song_tempo"]

    n = song_t["count"]
    songs = [data[song_t["addr"] - 0x8000 + i] | (data[song_t["addr"] - 0x8000 + n + i] << 8)
             for i in range(n)]
    sfx = [data[sfx_t["addr"] - 0x8000 + 2 * i] | (data[sfx_t["addr"] - 0x8000 + 2 * i + 1] << 8)
           for i in range(sfx_t["count"])]
    tempo = [data[tempo_t["addr"] - 0x8000 + i] for i in range(tempo_t["count"])]

    def cell(addr: int) -> str:
        r = tracks.get(addr)
        if not r:
            return f"<td class='n' style='color:var(--dim)'>${addr:04X}</td>"
        return (f"<td class='n'><a href='bank{bank}.html#{h(r['id'])}'>${addr:04X}</a>"
                f"<span style='color:var(--dim)'> {r['size']}</span></td>")

    rows = []
    for s in range(len(songs) // 4):
        four = songs[s * 4 : s * 4 + 4]
        total = sum(tracks[a]["size"] for a in set(four) if a in tracks)
        silent = " <span style='color:var(--dim)'>(silence)</span>" if len(set(four)) == 1 else ""
        rows.append(f"<tr><td class='n'>{s}{silent}</td><td class='n'>{tempo[s]}</td>"
                    + "".join(cell(a) for a in four)
                    + f"<td class='n'>{total:,}</td></tr>")

    sfx_rows = "".join(
        f"<tr><td class='n'>{i}</td>" + cell(a)
        + f"<td>{'not sound data - a RAM address' if a < 0x8000 else ''}</td></tr>"
        for i, a in enumerate(sfx))

    total_music = sum(r["size"] for r in tracks.values())

    def render(start: int, limit: int) -> str:
        """Show a track the way the sequencer reads it. Stops at a terminator or ``limit`` events."""
        out, addr, sticky, n = [], start, 0, 0
        while n < limit:
            byte = data[addr - 0x8000]
            if byte >= REST:
                dur = None
                addr += 1
                if sticky == 0:
                    dur = data[addr - 0x8000]
                    addr += 1
                length = str(dur) if dur is not None else f"{sticky} (sticky)"
                out.append(f"<tr><td class='n'>${byte:02X}</td><td>{h(note_name(byte))}</td>"
                           f"<td class='n'>{length}</td></tr>")
                n += 1
                continue
            count, name = COMMANDS[byte].operands, COMMANDS[byte].name
            ops = " ".join(f"${data[addr - 0x8000 + 1 + i]:02X}" for i in range(count))
            if byte == 6:
                sticky = data[addr - 0x8000 + 1]
            elif byte == 7:
                sticky = 0
            out.append(f"<tr class='cmd'><td class='n'>${byte:02X}</td><td>{h(name)}</td>"
                       f"<td class='n'>{ops}</td></tr>")
            addr += 1 + count
            n += 1
            if byte in TERMINATORS:
                break
        return ("<table class='trk'><tr><th>Byte</th><th>Event</th><th>Length / operands</th></tr>"
                + "".join(out) + "</table>")

    # Usage counts come out of the same parse the build validates with, so the table cannot
    # claim a command is unused while the parser is meeting it.
    read = lambda a: data[a - 0x8000]
    music_lo, music_hi = spec["data"]["start"], spec["data"]["end"]
    song_heads = sorted({a for a in songs if music_lo <= a < music_hi})
    music_use = usage(read, walk(read, song_heads, music_lo, music_hi))
    effect_use = {c: 0 for c in COMMANDS}
    for start in sorted({a for a in sfx if music_lo <= a < music_hi}):
        end = min([t for t in sorted(set(songs) | set(sfx)) if t > start] + [music_hi])
        for c, n in usage(read, walk_effect(read, start, end)).items():
            effect_use[c] += n

    def used(i: int) -> str:
        m, e = music_use[i], effect_use[i]
        if not m and not e:
            return "<span class='never'>never</span>"
        bits = []
        if m:
            bits.append(f"{m:,} in music")
        if e:
            bits.append(f"{e} in effects")
        return " · ".join(bits)

    cmd_rows = "".join(
        f"<tr><td class='n'>{i}</td>"
        f"<td><b>{h(c.name)}</b><div class='cmdd'>{h(c.detail)}</div></td>"
        f"<td class='n'>{c.operands}{'' if not c.args else '<div class=cmdd>' + h(c.args) + '</div>'}</td>"
        f"<td class='n'>${c.handler:04X}</td><td class='n'>{used(i)}</td></tr>"
        for i, c in sorted(COMMANDS.items()))

    return page("Sound - Solar Jetman ROM map", "sound.html", f"""
<h1>Sound</h1>
<p class='lede'>Bank 4 is the sound engine, and the only bank in the cartridge that writes the APU's
channel registers.</p>
<div class='stats'>
  <div><b>{len(songs) // 4}</b><span>songs</span></div>
  <div><b>4</b><span>tracks each</span></div>
  <div><b>{len(sfx)}</b><span>sound effects</span></div>
  <div><b>{size(total_music)}</b><span>of track data</span></div>
</div>
<h2>How it runs</h2>
<p>The shared NMI stub switches to bank 4 and calls its entry 5 once a frame. That routine adds the
current song's tempo byte to an accumulator in <code>$F8</code> &mdash; so the tempo is a rate, not a
delay &mdash; and then walks the four APU channels with <code>X</code> stepping 0, 4, 8, 12, servicing
a music track if that channel has one and a sound effect if it has one of those too. Counting the
frame and running the sound is the entire per-frame job of the NMI; everything else in the game
happens in the main loop.</p>
<p>Starting a song is entry 6: it takes a song number, reads that song's tempo, multiplies the number
by four and pulls four consecutive pointers &mdash; one per channel &mdash; out of a split table.
Starting a sound effect is entries 7, 8, 9 and 10, which are all the <em>same routine</em> entered
with <code>X</code> preset to 0, 4, 8 or 12. The caller picks which APU channel the effect lands on by
choosing which entry point to call.</p>
<div class='note'><b>Why 34 songs</b>
<p>Three independent counts agree. The tempo table runs from <code>$A320</code> to <code>$A341</code>
and the routine that reads it begins at <code>$A342</code>, so it holds exactly 34 bytes. The pointer
table has 136 entries, and 136 divided by 4 is 34. And the song number is multiplied by four before
indexing, which is where the 4 comes from. None of the three was derived from the others.</p></div>
<h2>The tables</h2>
<table><tr><th>Address</th><th>What</th><th>Shape</th></tr>
<tr><td class='n'>$A320</td><td>song tempo</td><td class='n'>34 &times; 1 byte</td></tr>
<tr><td class='n'>$A8C1</td><td>sound effect pointers</td><td class='n'>35 &times; 2, interleaved</td></tr>
<tr><td class='n'>$A907</td><td>song track pointers</td><td class='n'>136 split: lows, then highs at $A98F</td></tr>
</table>
<p>The 166 distinct targets of those two pointer tables tile <code>$AA17</code> to <code>$FE4B</code>
with no gaps, and the last one ends exactly where bank 4's own IRQ handler begins. That is what lets
every byte of the 22 KB be attributed to a named track.</p>
<h2>The track format</h2>
<p>A music event byte splits on bit 7. <b>Bytes <code>$80</code>&ndash;<code>$FF</code> are notes.</b>
The channel's transpose is added, then the value minus <code>$80</code> indexes a 61-entry period
table at <code>$A847</code>: entry 0 is period zero &mdash; the rest &mdash; and entries 1 to 60 are
<b>C2 to B6</b>, five octaves of equal temperament. The tuning is not a guess: entry 34 is period 253,
which on the NTSC APU is 440.40&nbsp;Hz. A note is normally followed by a one-byte duration in steps,
but command 6 sets a <i>sticky</i> length after which notes carry no duration byte at all.</p>
<p><b>Bytes <code>$00</code>&ndash;<code>$7F</code> are commands</b>, dispatched through the 23-entry
jump table at <code>$A663</code>. Command 4 is a call with a repeat count and command 5 ends the called
block, which is how song structure is stored &mdash; a track head is usually nothing but a handful of
calls and a stop.</p>
<table class='cmds'><tr><th>#</th><th>Command</th><th>Operands</th><th>Handler</th><th>Used</th></tr>{cmd_rows}</table>
<p class='cap'>Operand counts are read off each handler to its end, and the usage column is counted by the same parse this build validates with &mdash; so nothing here can call a command unused while the parser is meeting it. Nine of the 23 never appear in a music track. They are the &ldquo;off&rdquo; and &ldquo;set absolute&rdquo; halves of pairs whose &ldquo;on&rdquo; and &ldquo;delta&rdquo; halves are used: tempo is only ever adjusted, never set, and transpose only by delta or across all four channels at once. Command 13 is never reached by its own byte either &mdash; every envelope in the data arrives through command 22, which falls into command 13's handler.</p>
<div class='note'><b>A correction</b>
<p>Commands 10 and 11 were first published here the other way round, as slide down and slide up. They
share the operand reader at <code>$A780</code> and differ only in that command 10 negates the step
&mdash; and the step is added to the note <i>period</i>, where a larger number is a <i>lower</i> pitch.
So the one that negates is the one that raises the pitch. Every slide operand in the data is positive,
so nothing in the data was disguising it: the mistake was reading the sign and not following the value
to the register it lands in.</p></div>
<p>The noise channel never uses the period table: the sequencer loads the entry and throws it away,
deriving <code>$400E</code> arithmetically from the note number instead. That is why noise is the only
channel with note bytes above <code>$BC</code> &mdash; the three pitched channels top out at
<code>$B9</code>, <code>$B8</code> and <code>$AE</code>, all inside the table.</p>
<p>Sound effects share the command dispatcher but not the event encoding: a three-byte header, then
steps of two bytes holding a volume nibble and a <b>raw 11-bit period</b>, ending on <code>$00</code>.
Effects are pitched directly and never touch the note table.</p>
<h2>How an effect takes a channel, and how the music comes back</h2>
<p><b>A sound effect never interrupts the music.</b> It takes the channel's <i>output</i> away and gives
it back, and the sequencer runs straight through underneath without missing a step. Two things make that
work.</p>
<p><b>Each channel's four APU registers have two shadow copies</b> &mdash; the music's at
<code>$0658,X</code> and the effect's at <code>$0668,X</code>, a second bank sitting <code>$10</code>
above the first. The sequencer only ever writes its own shadow, and <code>$A543</code> is the only thing
that copies a shadow to <code>$4000,X</code>. So an effect physically cannot disturb the music's register
state.</p>
<p><b>The effect number <code>$0648,X</code> is the single flag everything keys off.</b> While it is
non-zero:</p>
<table><tr><th>Site</th><th>What it does</th></tr>
<tr><td class='n'>$A397</td><td>services the effect's tick</td></tr>
<tr><td class='n'>$A38F</td><td>still services the music's tick &mdash; the track keeps advancing,
durations keep counting, notes keep being read, vibrato and slides keep updating the shadow</td></tr>
<tr><td class='n'>$A411</td><td>skips the APU write after a note</td></tr>
<tr><td class='n'>$A53D</td><td>returns before the per-frame APU write</td></tr></table>
<p>So the music plays on silently. When the effect's <code>$00</code> byte arrives, <code>$A5EE</code>
clears <code>$0648,X</code> and jumps to <code>$A543</code>, which pushes the music's shadow to the
hardware in <b>one full write</b> &mdash; sweep included and <code>$4003</code> forced, so the length
counter is re-armed. <b>The music resumes mid-note and in the right place, because it was never anywhere
else.</b> If no track is running on that channel, <code>$10</code> goes to <code>$4000,X</code> instead
and it falls silent.</p>
<p>Starting an effect also zeroes <code>$0698,X</code>, the music's vibrato depth, so vibrato does not
keep walking the shadow period while the effect owns the channel. Pitch slides are <i>not</i> cleared, an
asymmetry the code does not explain. And there is <b>no priority scheme</b>: <code>$A58E</code> compares
the requested number with the one playing and returns if they match &mdash; so asking for the sound
already playing will not restart it &mdash; and otherwise the new effect simply takes over.</p>
<h2>How an effect gets requested</h2>
<p>Almost nothing far-calls the sound engine directly. Callers post into <b>two request slots in zero
page</b>, <code>$F3</code>/<code>$F4</code> and <code>$F5</code>/<code>$F6</code>, each holding a bank 4
entry offset that picks the APU channel and an effect number. Bank 0 <code>$F40D</code> <b>drains one
slot per frame</b>, alternating on bit 0 of the frame counter and clearing the slot as it goes &mdash; a
two-deep queue emptying at one request a frame.</p>
<p>That routine is called from the top of a mode's per-frame body, at nineteen sites, several of them the
resume points the vblank handlers jump to. So <b>the sequencer runs in the NMI but the requests are
drained by the main loop.</b> Bit 7 of <code>$050F</code> suppresses the far call, and the hold counter
<code>$F7</code> throws away everything posted while it runs. 89 sites across five banks write those
slots; only two skip the queue and far-call an entry themselves, and both still test
<code>$050F</code>.</p>
<div class='note'><b>The effect number is not the table index</b>
<p><code>$A596</code> masks bit 0 off and uses the result as a <i>byte</i> offset into the interleaved
35-entry table, so the index is the number shifted right one. Every number the ROM posts is even, and the
largest, <code>$44</code>, is exactly twice 34 &mdash; the last entry &mdash; which pins the count of 35
from the caller side as well as from the table.</p>
<p>A first pass reported two requests with bit 0 set. Both were false: bank 0 <code>$9179</code> computes
its effect number as <code>$0C</code> doubled plus <code>$1E</code>, and the constant tracker had carried
a stale immediate across into it. Requiring the literal to sit in the instruction <i>immediately</i>
before the store removes both.</p></div>
<div class='note'><b>How this was checked</b>
<p>Walking the 133 song track heads and following every call and jump covers <b>all 21,042 music bytes
with no gaps, no overlaps, and no byte reaching two different roles</b>, and the 33 effect blocks each
parse to their exact last byte. This build re-runs that check and refuses to write anything if it stops
being exact.</p>
<p>The first attempt failed, and the reason is the useful part. Command 22's handler at
<code>$A7B4</code> has no terminator &mdash; it falls through into command 13's. Read off the jump
table it looks like it takes no operands; it takes three. Operand counts have to come from reading each
handler to its end.</p></div>
<h2>Song 1, square 1 &mdash; the title theme</h2>
<p class='cap'>The track head at <code>$AED0</code>, left, is the whole structure of the part: five
calls and a stop. Right is the pattern at <code>$AEE5</code> that the last of them plays.</p>
<div class='trkpair'>{render(0xAED0, 8)}{render(0xAEE5, 26)}</div>
<h2>Songs</h2>
<p class='cap'>Each row is one song: its tempo byte, its four channel tracks with their sizes, and the
total. Song 0 points all four channels at the same address, so it is silence.</p>
<table><tr><th>Song</th><th>Tempo</th><th>Square 1</th><th>Square 2</th><th>Triangle</th>
<th>Noise</th><th>Bytes</th></tr>{''.join(rows)}</table>
<h2>Sound effects</h2>
<table><tr><th>Effect</th><th>Track</th><th></th></tr>{sfx_rows}</table>""")


# The 2C02's 64 colours, as an approximation - the real chip generates an NTSC signal
# rather than RGB, so any table like this is one interpretation of it.
NES_RGB = [
    "7C7C7C","0000FC","0000BC","4428BC","940084","A80020","A81000","881400",
    "503000","007800","006800","005800","004058","000000","000000","000000",
    "BCBCBC","0078F8","0058F8","6844FC","D800CC","E40058","F83800","E45C10",
    "AC7C00","00B800","00A800","00A844","008888","000000","000000","000000",
    "F8F8F8","3CBCFC","6888FC","9878F8","F878F8","F85898","F87858","FCA044",
    "F8B800","B8F818","58D854","58F898","00E8D8","787878","000000","000000",
    "FCFCFC","A4E4FC","B8B8F8","D8B8F8","F8B8F8","F8A4C0","F0D0B0","FCE0A8",
    "F8D878","D8F878","B8F8B8","B8F8D8","00FCFC","F8D8F8","000000","000000",
]


def palette_swatches(data: bytes, per_row: int = 4) -> str:
    """Draw ROM colour indices as the colours they actually name."""
    cells = []
    for i, byte in enumerate(data):
        rgb = NES_RGB[byte & 0x3F]
        edge = ";outline:1px solid var(--line);outline-offset:-1px" if byte in (0x0D, 0x1D) else ""
        cells.append(f"<i title='${byte:02X}' style='background:#{rgb}{edge}'></i>"
                     + ("<b></b>" if (i + 1) % per_row == 0 else ""))
    return "<div class='pal'>" + "".join(cells) + "</div>"


# ----------------------------------------------------------------------------- ram

SOURCE_LABEL = {
    "datacrystal": ("Data Crystal", "var(--warm)"),
    "this project": ("read here", "var(--accent)"),
    "both": ("both agree", "var(--good)"),
}
GROUP_TITLE = [
    ("zp", "Zero page", "The bytes the game reaches for most, and the ones the password encoder reads."),
    ("obj", "Local objects", "Fifteen parallel arrays of 31 slots each, on a $1F stride. Position is 24 bits per axis - fraction, low, high - with a separate sign flag per velocity."),
    ("persist", "Persistent objects", "Objects whose state survives leaving a screen. 26 slots."),
    ("page1", "Page 1 - the stack page", ""),
    ("other", "Elsewhere", ""),
]


def build_ram(rm: RomMap, root) -> str:
    path = root / "annotations" / "ram.json"
    if not path.exists():
        return page("RAM map - Solar Jetman ROM map", "ram.html", "<h1>RAM map</h1><p>None yet.</p>")
    spec = json.loads(path.read_text(encoding="utf-8"))
    syms = spec["symbols"]
    credit = spec.get("credit", {})

    counts = {}
    for e in syms:
        counts[e.get("source", "this project")] = counts.get(e.get("source", "this project"), 0) + 1

    def rows(group):
        out = []
        for e in sorted((x for x in syms if x.get("group", "other") == group), key=lambda x: x["addr"]):
            end = e["addr"] + e["size"] - 1
            span = (f"${e['addr']:04X}" if e["size"] == 1
                    else f"${e['addr']:04X}-${end:04X}")
            label, colour = SOURCE_LABEL.get(e.get("source", "this project"), ("?", "var(--dim)"))
            out.append(f"<tr><td class='n'>{span}</td><td class='n'>{h(e['name'])}</td>"
                       f"<td class='n' style='color:{colour}'>{label}</td>"
                       f"<td>{h(e['description'])}</td></tr>")
        return "".join(out)

    sections = ""
    for key, title, blurb in GROUP_TITLE:
        body = rows(key)
        if not body:
            continue
        sections += (f"<h2>{title}</h2>" + (f"<p>{blurb}</p>" if blurb else "")
                     + "<table><tr><th>Address</th><th>Name</th><th>Source</th><th></th></tr>"
                     + body + "</table>")

    disc = "".join(
        f"<p><b class='mono'>${d['addr']:04X}</b> &mdash; {h(d['note'])}</p>"
        for d in spec.get("discrepancies", []))

    return page("RAM map - Solar Jetman ROM map", "ram.html", f"""
<h1>RAM map</h1>
<p class='lede'>What the game keeps in its 2 KB of work RAM.</p>
<div class='stats'>
  <div><b>{len(syms)}</b><span>entries</span></div>
  <div><b>{counts.get('datacrystal', 0)}</b><span>from Data Crystal</span></div>
  <div><b>{counts.get('this project', 0)}</b><span>read here</span></div>
  <div><b>{counts.get('both', 0)}</b><span>both agree</span></div>
</div>
<div class='note'><b>Credit</b>
<p>The zero page, local object, persistent object and miscellaneous tables are transcribed from
<a href='{h(credit.get("url", ""))}'>{h(credit.get("name", "Data Crystal"))}</a>. Entries marked
<b style='color:var(--accent)'>read here</b> were established from the code in this project; entries
marked <b style='color:var(--good)'>both agree</b> appear in both, and the description says what each
side contributed &mdash; including where this project's earlier reading was wrong and has been
corrected.</p></div>
{sections}
{("<div class='note'><b>The stack shares its page</b><p>" + h(spec["page1_note"]) + "</p></div>")
 if spec.get("page1_note") else ""}
{("<h2>A discrepancy carried as published</h2>" + disc) if disc else ""}""")


# ------------------------------------------------------------------------ trading post

# Where each piece of the trading post lives. Only entries whose mechanism is traced end to
# end belong here; anything merely consistent goes in the prose with its status.
SHOP_PARTS = [
    ("Screen tiles", "bank 2 <code>$D79C</code> BUY / <code>$DA02</code> EQUIP",
     "Two RLE blocks, one call site, chosen by <code>BIT $63</code> at <code>$90F6</code>."),
    ("Item pictures", "bank 2 <code>$DD40</code> + <code>$E400</code>/<code>$E520</code>",
     "126 tiles, uploaded twice by <code>$90CD</code> &mdash; PPU <code>$1600</code> for the strip, "
     "PPU <code>$0800</code> for the big one."),
    ("YOU OWN / OF THEM / FIRE A TO SELECT / FIRE B TO EXIT", "bank 1 message 2, <code>$9D16</code>",
     "One message with <code>$FE col row</code> codes between the lines."),
    ("Logo and IN YOUR ACCOUNT", "bank 1 message 3, <code>$9CDA</code>",
     "Tiles <code>$01</code>&ndash;<code>$18</code> in a 7-wide block at rows 2&ndash;5, then two "
     "lines of text. Requested only on the BUY screen, at <code>$8DE2</code>."),
    ("The item name, centred", "bank 1 <code>$942F</code>",
     "Sliced out of the run-together stream and copied into the row buffer at <code>$0102</code> "
     "behind (32 &minus; length) &divide; 2 blanks."),
    ("The price, five digits", "bank 0 <code>$96A7</code>",
     "Double height at <code>$222D</code> and <code>$224D</code>, from the digits at "
     "<code>$017E</code> through the tile tables at <code>$9693</code>/<code>$969D</code>."),
    ("The account, six digits", "bank 0 <code>$96E0</code>", "The same routine with a sign test."),
    ("The YOU OWN digit", "bank 0 <code>$DC40</code>",
     "Two tiles into <code>$0147</code>/<code>$0148</code>, drawn by the vblank handler at "
     "<code>$B84E</code>."),
]

SHOP_SLOTS = [
    ("1&ndash;6", "the six weapons", "$D1", "a code from the table at $96B7",
     "$94C4 stores it; $94AF turns it back into an item through $96C1"),
    ("7&ndash;8", "the two bullet packs", "$050E", "the inventory index less five",
     "$94A3 subtracts the five, $948F adds it back"),
    ("9&ndash;16", "shields, engines, devices, pods", "$D3", "the raw inventory index",
     "$9485 stores X straight in"),
]


def _shop_rom(rm: RomMap) -> dict:
    """Read the trading post out of the ROM: names, prices, stock lists, pictures.

    Everything this page states about *which* items and *which* shops is derived here by
    running the ROM's own arithmetic, not by transcribing a table. The two loops that matter
    are the system number at bank 0 $8771 and the stock walk at $8D1C, and both are copied
    instruction for instruction below - including the detail that the walk stops when X goes
    negative rather than at the end of list X, which is what makes the stock cumulative.
    """
    b0 = rm.rom[rm.meta["banks"][0]["offset"] :][:32768]
    b1 = rm.rom[rm.meta["banks"][1]["offset"] :][:32768]
    b2 = rm.rom[rm.meta["banks"][2]["offset"] :][:32768]

    names, prices, pos = [], [], 0x959A
    for i in range(16):
        length = b1[0x96A7 + i - 0x8000]
        names.append("".join(" " if b1[pos + k - 0x8000] == textmod.GAP
                             else chr(b1[pos + k - 0x8000]) for k in range(length)))
        pos += length
        # Both arrays are read one below their base because the index starts at 1.
        prices.append((b1[0x96F6 + i + 1 - 0x8000] | (b1[0x9706 + i + 1 - 0x8000] << 8)) * 10)

    # The four zero-terminated lists at $8CEE, split on their terminators.
    lists, cur = [], []
    for byte in b0[0x8CEE - 0x8000 : 0x8D00 - 0x8000]:
        if byte:
            cur.append(byte)
        else:
            lists.append(cur)
            cur = []

    def system_of(mapid: int) -> int:
        """$8771: subtract three until it borrows or hits zero, counting the successes."""
        y, a = 0, mapid
        while True:
            a -= 3
            if a < 0:
                return y
            y += 1
            if a == 0:
                return y

    def shelf_of(mapid: int) -> list[int]:
        """$8D1C, with nothing owned, then the pod rewrite the name and price lookups apply."""
        x, on = system_of(mapid), set()
        for group in lists:
            on.update(group)
            x -= 1
            if x < 0:
                break
        pod = mapid & 3 == 3
        return [(n + 2 if pod and n >= 13 else n) for n in sorted(on)]

    # A picture is nine tiles; the sheet is twelve items then two that depend on the shop.
    sheet = b2[0xDD40 - 0x8000 : 0xDD40 - 0x8000 + 108 * 16]
    tail = {"map": b2[0xE400 - 0x8000 : 0xE400 - 0x8000 + 18 * 16],
            "pod": b2[0xE520 - 0x8000 : 0xE520 - 0x8000 + 18 * 16]}

    def picture(item: int, variant: str = "map") -> bytes:
        """Item n's nine tiles, addressed the way the ROM addresses them: by stock number.

        The picture is the one place a pod shop does NOT use the rewritten item number. The
        rewrite is stock 13 -> item 15 and stock 14 -> item 16, applied at $9525 for the name
        and $971D for the price only; $918A and $DBCF go on using the raw byte out of $014A.
        So the inverse here is item - 2, and getting it wrong by one is not a subtle bug in
        the output - it silently slides every pod down a slot, which is how this shipped once
        with the Nippon pod drawn as DOUBLE STRENGTH THRUSTERS.
        """
        stock = item - 2 if item >= 15 else item
        if stock >= 13:
            return tail[variant][(stock - 13) * 144 : (stock - 12) * 144]
        return sheet[(stock - 1) * 144 : stock * 144]

    shops = [{"planet": m + 1, "mapid": m, "system": system_of(m), "shelf": shelf_of(m),
              "pod": m & 3 == 3}
             for m in range(13) if m & 1]

    return {"names": names, "prices": prices, "lists": lists, "shops": shops,
            "picture": picture, "stream": pos - 0x959A}


def build_shop(rm: RomMap) -> str:
    """The trading post, end to end. Read out of the ROM by _shop_rom rather than typed."""
    d = _shop_rom(rm)
    names, prices, picture = d["names"], d["prices"], d["picture"]

    def figure(item: int, variant: str = "map", scale: int = 4) -> str:
        return (f"<figure><img alt='{h(names[item - 1])}' "
                f"src='{png_data_uri(picture(item, variant), 3, scale)}'>"
                f"<figcaption>{item}<br><b>{h(names[item - 1])}</b><br>${prices[item - 1]:,}"
                f"</figcaption></figure>")

    gallery = "".join(figure(i) for i in range(1, 15))
    pods = "".join(figure(i, "pod") for i in (15, 16))

    items = "".join(
        f"<tr><td class='n'>{i + 1}</td><td>{h(names[i])}</td><td class='n'>{len(names[i])}</td>"
        f"<td class='n'>${prices[i]:,}</td></tr>" for i in range(16))

    systems = ["ZANDOR", "FROBOF", "MUGRIM", "SHOBAS", "XEXORM"]
    groups = "".join(
        f"<tr><td class='n'>{n}</td><td>{h(systems[n])}</td><td>"
        + ", ".join(f"{v}&nbsp;{h(names[v - 1])}" for v in group) + "</td></tr>"
        for n, group in enumerate(d["lists"]))

    shops = "".join(
        f"<tr><td class='n'>{s['planet']}</td><td class='n'>${s['mapid']:02X}</td>"
        f"<td class='n'>{s['system']}</td><td class='n'>{len(s['shelf'])}</td>"
        f"<td>{', '.join(str(n) for n in s['shelf'])}</td>"
        f"<td>{'yes' if s['pod'] else ''}</td></tr>" for s in d["shops"])

    strips = "".join(
        f"<h3>Planet {s['planet']} &mdash; {len(s['shelf'])} on the shelf</h3>"
        "<div class='itemstrip'>"
        + "".join(f"<img alt='{h(names[n - 1])}' title='{h(names[n - 1])}' "
                  f"src='{png_data_uri(picture(n, 'pod' if s['pod'] else 'map'), 3, 3)}'>"
                  for n in s["shelf"])
        + "</div>" for s in d["shops"])

    parts = "".join(f"<tr><td>{what}</td><td class='mono'>{where}</td><td>{note}</td></tr>"
                    for what, where, note in SHOP_PARTS)
    slots = "".join(
        f"<tr><td class='n'>{a}</td><td>{b}</td><td class='n'>{h(c)}</td><td>{h(e)}</td>"
        f"<td>{h(f)}</td></tr>" for a, b, c, e, f in SHOP_SLOTS)

    return page("The trading post - Solar Jetman ROM map", "shop.html", f"""
<h1>The trading post</h1>
<p class='lede'>Sixteen things to buy, fourteen pictures, six shops and no two of them stocking the
same shelf. All of it is traced, and everything on this page is read out of the ROM rather than
transcribed.</p>
<div class='stats'>
  <div><b>16</b><span>items</span></div>
  <div><b>14</b><span>pictures</span></div>
  <div><b>6</b><span>shops</span></div>
  <div><b>9</b><span>tiles a picture</span></div>
  <div><b>4</b><span>stock lists</span></div>
</div>

<h2>The item pictures</h2>
<p>These are bank 2 <code>$DD40</code>, 108 tiles, followed by <code>$E400</code>, 18 more. Nine tiles
an item, drawn 3&times;3. The blocks had been claimed by extent since bank 2's CHR uploaders were
found, with nothing said about what they showed.</p>
<div class='items'>{gallery}</div>
<p>Nothing above is identified by eye. Both routines that draw a picture &mdash; bank 2
<code>$918A</code> for the background copy and bank 0 <code>$DBCF</code> for the sprite copy &mdash;
put the item number in <code>$04</code> and 9 in <code>$05</code>, far-call bank 7's multiply at
<code>$8BF5</code>, and add <code>$57</code> or <code>$77</code>. Item 1 therefore lands on background
tile <code>$60</code> and sprite tile <code>$80</code>, which is exactly where <code>$90CD</code>'s two
uploads start: PPU <code>$1600</code> and PPU <code>$0800</code>. Fourteen pictures at nine tiles is
126, and fourteen is also how many item numbers the four stock lists hold.</p>
<p>The pictures do corroborate it, which is worth having but is not what the claim rests on: 5 STAR
BULLETS is a starburst, 6 MULTI WARHEAD MISSILES is a cluster of small warheads, 7 TITANIUM BULLET
PACK is a crate.</p>

<h3>The last two slots change shop to shop</h3>
<p>In a pod shop the 18-tile tail comes from <code>$E520</code> instead, and the same two slots hold
this:</p>
<div class='items'>{pods}</div>
<p>The switch is <code>LDA $3B / AND #$03 / CMP #$03</code> at <code>$90AF</code> &mdash; planets 4, 8
and 12 &mdash; and it is the same test that rewrites stock numbers 13 and 14 as items 15 and 16 for
the name at bank 1 <code>$9525</code> and for the price at <code>$971D</code>. Two hand instruments
against two spacecraft in the same two slots is what settles which is which.</p>
<div class='note'><b>Not the pods you fly</b>
<p>Bank 4's <code>$959C</code>, <code>$96E1</code> and <code>$983B</code> are also pod pictures, and
they are 23 tiles each and show the craft you are flying. These are nine tiles and go in a shop
box.</p></div>

<h2>Where the shops are</h2>
<p>Bank 0 <code>$898B</code> is three instructions: <code>LDA $3B / LSR A / BCC</code>. An odd planet
index goes to the shop setup at <code>$8D00</code>, an even one carries on. <code>$3B</code> is the
planet less one, so the shops follow the even-numbered planets.</p>
<p>What each one stocks comes from the four zero-terminated lists at <code>$8CEE</code>, walked by
<code>$8D1C</code> with X starting at <code>$EA</code> &mdash; the <b>star system</b> number, the same
byte <code>$9826</code> prints as the digit in SYSTEM&nbsp;n. The walk stops when X goes negative
rather than at the end of list X, so the shelf is cumulative and each system unlocks one more list.</p>
<table><tr><th>List</th><th>Unlocked in</th><th>Items</th></tr>{groups}</table>
<table><tr><th>Shop after planet</th><th>$3B</th><th>System</th><th>On the shelf</th>
<th>Items, in strip order</th><th>Pods</th></tr>{shops}</table>
<p class='cap'>The fifth column is the shelf as the player meets it. In a pod shop <code>$014A</code>
itself still holds 13 and 14; 15 and 16 are what the name and price lookups make of them.</p>
<p>Two details fall out of how the shelf is built. Each number is stored into <code>$0149</code>
indexed by <i>its own value</i>, which makes it a set rather than a sequence, so <code>$8D70</code>'s
compaction always leaves it in ascending item order however the lists happen to be written. And items
15 and 16 appear in no list at all &mdash; they are numbers 13 and 14 reread. The shelf is filtered
against what the player already owns as well: 13 goes once either mapping device is owned, 14 once the
super one is, and a Jetpod once <code>$DC</code> says you have it.</p>

<h2>Every shelf, drawn</h2>
<p>The same walk, rendered. This is what the strip of boxes holds at each shop, left to right.</p>
{strips}

<h2>The sixteen items</h2>
<p>Names sliced out of the run-together stream at bank 1 <code>$959A</code> by the sixteen lengths at
<code>$96A7</code>, which sum to {d['stream']} &mdash; the exact size of the stream. Prices are the
stored values times ten, which is what the reader at <code>$972B</code> does to them (it doubles into
<code>$04</code>/<code>$05</code>, shifts that left twice more into a copy, and adds the two).</p>
<table><tr><th>#</th><th>Name</th><th>Bytes</th><th>Price</th></tr>{items}</table>
<div class='note'><b>The pairing, corrected from a Lead</b>
<p>This project long carried the name-to-price pairing as confirmed for the two pods and a lead for the
other fourteen, because a community walkthrough disagrees about the middle and because
<code>$9717</code> does not use the item number directly &mdash; it reads it out of <code>$014A</code>
and adds 2 to any value of 13 or more in a pod shop.</p>
<p>That is closed now, and by the plainest possible argument: <b>the name is looked up from the same
byte</b>. <code>$9717</code> reads <code>$014A,Y</code> for the price, <code>$9519</code> reads the
same <code>$014A,Y</code> for the name, and both then apply the same adjustment &mdash;
<code>CPY #$0D / INY / INY</code> at <code>$971D</code>, <code>CPY #$0C / INY / INY</code> at
<code>$9525</code>. One byte, two lookups, the same shift; the name and the price cannot come apart.
The walkthrough has the middle prices on the wrong names. Independently, a screenshot of the shop
supplied by the project owner shows HOMING MISSILES priced 00400, and entry 1 is 40 &times; 10.</p>
</div>

<h2>What is on the screen, and where each piece comes from</h2>
<table><tr><th>What</th><th>Where</th><th></th></tr>{parts}</table>
<p><code>$63</code> is the screen selector: bit 7 set is BUY, clear is EQUIP, written at
<code>$8DA5</code>. It is also what settles the open question in bank 2's <code>$D79C</code>
annotation &mdash; the two RLE blocks that one call site chooses between are the two versions of this
screen.</p>
<h3>Scrolling</h3>
<p><code>$AC</code> is &plusmn;2 pixels a frame and <code>$AB</code> accumulates it. A box is 64 pixels
wide, so a move takes 32 frames and <code>$8E39</code> ends it when <code>$AB &amp; $3F</code> returns
to zero. The cursor <code>$AA</code> steps when the strip has travelled a whole box rather than when
the button goes down, and <code>$8EA8</code> refuses a fresh press while a move is running, so presses
cannot queue. Only three pictures are stamped into the nametable at setup, by <code>$9177</code>, eight
columns apart; <code>$DC67</code> draws the rest a column at a time as they scroll in.</p>

<h2>Buying</h2>
<p><code>$94CC</code> checks the money, then refuses on three grounds: <b>nine</b> of a consumable
(<code>CMP #$09 / BCS</code>), <b>one</b> of a mapping device, or a pod the player already has. On
success it raises <code>$AD</code> and bank 0's <code>$DB3E</code> counts the price out of the account
&mdash; the most significant non-zero digit of <code>$017E</code> decremented once every eighth frame,
one power of ten off the balance each time &mdash; and when nothing is left it credits the item with
<code>INC $05FF,X</code>, or writes the pod into <code>$DC</code>'s low two bits. Nothing can be bought
twice, because <code>$AD</code> makes both the A button and the whole input path skip.</p>

<h2>Equipping</h2>
<p>The EQUIP screen builds its shelf from the player's own inventory instead: <code>$8CA1</code> walks
the first twelve slots of <code>$0600</code> and appends the item number of every non-zero count. The
mapping devices and the pods are outside those twelve on purpose &mdash; nothing equips them.</p>
<p>Selecting moves the count out of <code>$0600</code> into one of three slots, so what is in use is
out of stock, which is why the YOU OWN figure drops by one when you select something. The split is by
item number and each slot encodes it differently:</p>
<table><tr><th>Items</th><th></th><th>Slot</th><th>Held as</th><th>Where</th></tr>{slots}</table>
<p><code>$96CA</code> unwinds all three when the equip screen opens, which is the clearest statement in
the ROM of what each encoding is.</p>
<div class='note'><b>A mapping three tables agree on and no code can reach</b>
<p><code>$96B7[9]</code> is 3, <code>$96C1[3]</code> is 10, and bank 2's <code>$9057</code> &mdash; the
table that picks which of these same pictures goes on the status bar &mdash; is 9. All three say weapon
code 3 means MOMENTUM KILLER, item 10. Nothing produces it: <code>CPX #$06</code> at <code>$9469</code>
sends item 10 to the <code>$D3</code> slot, so <code>$94C4</code> is never reached with that index.</p>
<p>Three tables in two banks agreeing on a mapping the code excludes reads like an item that changed
equipment slots late in development. That is a story and not a finding, and it is not claimed here.
What <i>is</i> claimed is that the searches came back empty: every writer of <code>$D1</code> in the
256 KB &mdash; <code>$8480</code>, <code>$9247</code>, <code>$93D3</code>, <code>$C781</code>,
<code>$94C7</code>, <code>$96F4</code> &mdash; and the table at <code>$844C</code> that
<code>$8480</code> reads, which holds codes 1, 8 and 6.</p></div>""")


# ------------------------------------------------------------------------ equipment

# Bank 0's three parallel nine-entry arrays, all read with the weapon code in $D1 as the
# index: $CDA4 stores the first into the new object's type, $CDAA the second into its sprite
# id, and $CE89 subtracts the third from the weapon-energy high byte $C9. Nine entries is what
# the gap holds and the three fill it exactly, $CE97 to $CEB2 where code resumes.
WEAPON_TYPE, WEAPON_SPRITE, WEAPON_COST = 0xCE97, 0xCEA0, 0xCEA9
ITEM_TO_CODE, CODE_TO_ITEM = 0x96B7, 0x96C1   # bank 1, 10 and 9 entries
POD_REPEAT = 0xBE39                           # bank 0, 3 entries, indexed by $DC AND $03

# What each weapon code actually does, read at the address named and nowhere else. The
# projectile weapons all reach $CDA0, which refuses to spawn above object slot 6 - so at most
# four of anything can be in the air - and then $CDFD gives the new object the pod's own
# velocity plus a launch impulse.
WEAPON_NOTES = {
    1: ("Steers. Bank 7 <code>$C28D</code> picks a target slot into <code>$0393</code>, copies "
        "its position into <code>$0C</code>&ndash;<code>$0F</code>, calls the angle routine at "
        "<code>$C1FA</code> and turns toward the answer. <code>$CDB0</code> gives it a life of "
        "<code>$C0</code>, ticked down two frames in four by <code>$C395</code>."),
    2: ("A switch, not a projectile. <code>$CD93</code> does <code>LDA $D2 / EOR #$80 / "
        "STA $D2</code>, and <code>$BEC3</code> then spends <code>$10</code> of weapon energy "
        "every frame it stays on and turns it off when the meter empties. Bank 0 "
        "<code>$C89A</code> and bank 7 <code>$C80A</code> both test that bit and take a "
        "different gravity path. It is the only item in the shop whose cost is per second "
        "rather than per shot, which is why its own <code>$CEA9</code> entry is never read."),
    4: ("The only weapon that is not an object at all. <code>$CD7E</code> catches code 4 before "
        "the spawn path and far-calls bank 1 entry <code>$36</code>, then hard-codes "
        "<code>LDY #$03</code> for the cost &mdash; so a smart bomb is charged row&nbsp;3 of "
        "<code>$CEA9</code>, <code>$80</code>, which is more than half a full meter."),
    5: ("Dropped, not fired. <code>$CDED</code> zeroes all four velocity bytes before the launch "
        "add, so it stays where it was let go. Bank 7 <code>$C3BC</code> steps its sprite up "
        "from <code>$3D</code> every 32 frames and detonates at <code>$42</code> &mdash; five "
        "steps, about two and a half seconds."),
    6: ("Bank 7 hands types <code>$0F</code> and <code>$14</code> to the same handler, so a "
        "multi warhead steers exactly like a homing missile. What differs is the fuse: "
        "<code>$C389</code> tests <code>CMP #$14</code> and ticks its life down two frames in "
        "sixteen instead of two in four, so it lasts four times as long &mdash; and it costs "
        "four times as much energy."),
    8: ("Splits. Bank 7 <code>$C402</code> looks for a free slot in 3&ndash;6 every frame and "
        "copies itself into it, spending one of its <code>$18</code> lives each time. "
        "<code>$CDC5</code> also gives it a shorter life than the missiles and shifts the "
        "inherited velocity down two more places, so it is slower and sprays."),
}

# Items 9-12. The index is what $D3 holds - the inventory index, one less than the item number -
# and every one of these is a bare CMP or CPY against that index somewhere in the engine.
ENHANCERS = [
    (9, 8, [
        ("bank 2 <code>$9015</code>", "<code>CMP #$08</code>",
         "halves the wall-impact damage a second time, so a shielded hit costs a quarter"),
        ("bank 1 <code>$822A</code>", "<code>SBC #$08</code>",
         "returns zero, and both callers <code>BEQ</code> past the knockback &mdash; a collision "
         "no longer adds half the other object's velocity to yours"),
        ("bank 0 <code>$CA09</code>", "<code>CPY #$08</code>",
         "one more <code>LSR</code> on the frame counter, so the shell drawn around the pod "
         "cycles at half speed"),
    ]),
    (10, 9, [
        ("bank 0 <code>$C84A</code>", "<code>CMP #$09</code>",
         "every frame the B button is <i>not</i> held, <code>$BA50</code> and <code>$BAC9</code> "
         "take <code>$20</code> off the X and Y velocity magnitudes, floored at zero"),
    ]),
    (11, 10, [
        ("bank 7 <code>$8673</code>", "<code>CMP #$0A</code>",
         "thrust costs 1 unit of fuel a frame instead of 2, and 8 instead of 16 while boosting"),
    ]),
    (12, 11, [
        ("bank 7 <code>$86E8</code>", "<code>CPY #$0B</code>",
         "skips one of the two halvings the thrust vector otherwise takes"),
        ("bank 7 <code>$86F3</code>", "<code>CPY #$0B</code>",
         "and then doubles it &mdash; so thrust is &times;4 normally and &times;2 while boosting"),
    ]),
]

# Every routine this page rests on, grouped the way the page is, so a reader can go from a
# claim to the instructions behind it without searching the bank pages.
EQUIP_CODE = [
    ("Shop", 1, 0x94CC, "Buy", "Refuses at nine of a consumable, at one of a mapping device, "
     "and at a pod <code>$DC</code> already allows."),
    ("Shop", 0, 0xDB3E, "The till, and the credit",
     "Counts the price out a decimal place at a time, then <code>INC $05FF,X</code> &mdash; or, "
     "for a pod, <code>$DC = ($DC &amp; $C0) | (stock &minus; 12)</code> at <code>$DB7D</code>, "
     "which is what keeps the shield and booster bits when the pod changes."),
    ("Shop", 1, 0x945D, "Equip", "<code>LDA $014A,Y / TAX / DEX</code> makes X the inventory "
     "index, then <code>CPX #$06</code> and <code>CPX #$08</code> split it three ways."),
    ("Shop", 1, 0x96CA, "Unequip all three",
     "Puts <code>$D3</code>, <code>$050E</code> and <code>$D1</code> back into "
     "<code>$0600</code> when the EQUIP screen opens. The clearest statement in the ROM of what "
     "each slot's encoding is."),
    ("Shop", 0, 0x8CA1, "Build the EQUIP shelf",
     "Walks the first <b>twelve</b> inventory slots only, which is why nothing equips a mapping "
     "device or a pod."),
    ("Weapons", 0, 0xCF01, "May the special weapon fire?",
     "Select held, <code>$D1</code> non-zero, and <code>$C8</code>/<code>$C9</code> non-zero. "
     "Returns the answer in the carry."),
    ("Weapons", 0, 0xCC79, "Fire",
     "Finds a free object slot in 3&ndash;10, posts the sound, then splits on whether "
     "<code>$CF01</code> said yes."),
    ("Weapons", 0, 0xCDA0, "Spawn the special weapon",
     "<code>CPX #$07 / BCS</code> &mdash; slots 3 to 6 only &mdash; then type, sprite and launch "
     "velocity from the weapon code."),
    ("Weapons", 0, 0xCE86, "Charge the meter",
     "<code>LDA $C9 / SBC $CEA9,Y</code>, and zero the whole pair if it borrows."),
    ("Weapons", 0, 0xBEC3, "Anti gravity's drain", "<code>$10</code> off <code>$C8</code> a "
     "frame while <code>$D2</code> bit 7 is set."),
    ("Weapons", 2, 0x905D, "The status-bar weapon icon",
     "Turns the code into a picture number through <code>$9055</code>, multiplies by "
     "<code>$90</code> and uploads nine tiles of the shop's own item sheet to CHR "
     "<code>$1C30</code>."),
    ("Weapons", 1, 0x999B, "The other weapon icon",
     "Six six-tile records at <code>$FB92</code>, to CHR <code>$0EF0</code>."),
    ("Bullets", 0, 0xCD51, "Make an ordinary bullet",
     "Type <code>$08</code>, sprite <code>$37</code>, and health <code>$050E + 1</code>."),
    ("Bullets", 7, 0xAE4C, "Redraw it",
     "Sprite <code>$37</code> becomes <code>$62</code> with either pack and <code>$63</code> "
     "with the second."),
    ("Shields", 0, 0xC810, "Up and Down",
     "Bit 3 of <code>$19</code> lowers them; bit 2 raises them, but only past "
     "<code>BIT $DC / BPL</code>."),
    ("Shields", 0, 0xC9D4, "What they cost", "One unit of fuel a frame."),
    ("Shields", 1, 0x83CC, "Contact damage",
     "Picks <code>$00</code>, <code>$08</code>, <code>$20</code>, <code>$40</code> or <i>all of "
     "it</i> from the shield state and the type's flag bits 5&ndash;4."),
    ("Shields", 2, 0x8FEE, "Wall damage",
     "Scales the pod's own speed by &frac14;, &frac12; or &times;4 and takes it off the fuel."),
    ("Shields", 0, 0xA385, "No tow while shielded",
     "<code>BIT $65 / BMI</code> at the head of the pick-up test, and again at "
     "<code>$A448</code>."),
    ("Thrust", 7, 0x866B, "Thrust",
     "Fuel cost, then the vector: <code>$61</code> and <code>$62</code> from the sixteen-way "
     "magnitude table at <code>$8856</code>, shifted by the two thruster upgrades."),
    ("Thrust", 0, 0xCBEE, "The flame, and its sound",
     "<code>BIT $DC / BVC</code> then <code>$18 &amp; $20</code>: boosting runs an eight-frame "
     "animation instead of a two-frame one."),
    ("Map", 0, 0x921B, "Select opens the map",
     "Only below screen 13, and only if either flag is set."),
    ("Map", 0, 0xDEF4, "Enter the map screen",
     "Builds the tiles, far-calls bank 6 for the frame, loads palette set 8, fills the window, "
     "then installs vblank handler <code>$B740</code> and resumes at <code>$9263</code>."),
    ("Map", 0, 0xDD1A, "Build the map's tiles from the terrain",
     "One 8 &times; 8 tile per layout chunk, one pixel per metatile. Plane 0 is the collision "
     "class from bank 2 <code>$F6EC</code>, plane 1 is that XOR &ldquo;metatile is not "
     "blank&rdquo;. Also sets <code>$AA</code>, the lowest chunk index, and <code>$A0</code>."),
    ("Map", 0, 0xDCF5, "The two far-read helpers",
     "Copied into <code>$0596</code> and <code>$05A9</code>, one byte from bank 3 and one from "
     "bank 2 with the latch put back."),
    ("Map", 0, 0xE112, "One row of the window",
     "Sixteen cells to sixteen tile numbers, <code>cell &minus; $AA + 1</code>, with 0, 1 and 2 "
     "coming out blank."),
    ("Map", 0, 0xDFEB, "Draw the markers",
     "Three passes over <code>$0C</code>: the pod, then every persistent object, then the "
     "mothership marker. <code>$E0C0</code> parks the middle pass off-screen with Y "
     "<code>$F8</code> unless <code>$060D</code> is set."),
    ("Map", 0, 0x9263, "The map's frame loop",
     "Start leaves; otherwise it steps the two marker palettes from <code>$92AC</code> and "
     "<code>$92B4</code> and waits for the next vblank."),
    ("Pods", 1, 0x94ED, "The purchase gate",
     "<code>AND $DC</code> against 3 for the Nippon and 2 for the Italian, so you may trade up "
     "but not down."),
    ("Pods", 4, 0x9535, "Shop picture", "One of three 23-tile blocks."),
    ("Pods", 1, 0x991A, "In-game tiles", "One of three 64-tile blocks, uploaded 64 at a time."),
    ("Pods", 0, 0xBE73, "Auto-repeat", "<code>$BE39</code> indexed by <code>$DC AND $03</code>."),
    ("Found", 0, 0x9A93, "Store at the mothership",
     "Mode 1. Bank 7 <code>$C526</code> sets the mode when a towed object reaches the ship."),
    ("Found", 0, 0x9B62, "The credit dispatch",
     "<code>CMP #$03</code>, <code>#$04</code>, <code>#$06</code> &mdash; the three permanent "
     "upgrades &mdash; before the cargo, crystal and points arms."),
    ("Password", 1, 0x97F3, "Pack the equipment nibble",
     "Three <code>ROL</code>s and a <code>ROR</code> turn <code>$DC</code>'s "
     "<code>s b - - - - p p</code> into the password's <code>p p s b</code>."),
    ("Password", 1, 0x98A1, "Unpack it", "The same shuffle backwards, into <code>$98B5</code>."),
]

# Sprite id per found-on-a-planet item, from bank 2's preset table at $86B1.
FOUND_ITEMS = {
    0x03: ("SHIELDS", 7, "$DC bit 7"),
    0x04: ("BOOSTERS", 8, "$DC bit 6"),
    0x06: ("NAVIGATORS", 9, "$060C"),
}


def _equipment_rom(rm: RomMap) -> dict:
    """Read the equipment tables out of the ROM. Nothing on the page is typed twice."""
    def bank(n):
        off = rm.meta["banks"][n]["offset"]
        return rm.rom[off:off + 0x8000]

    b0, b1, b2 = bank(0), bank(1), bank(2)

    def rd(b, addr, n):
        return b[addr - 0x8000:addr - 0x8000 + n]

    shop = _shop_rom(rm)
    return {
        "names": shop["names"], "prices": shop["prices"], "picture": shop["picture"],
        "to_code": list(rd(b1, ITEM_TO_CODE, 10)),
        "to_item": list(rd(b1, CODE_TO_ITEM, 9)),
        "wtype": list(rd(b0, WEAPON_TYPE, 9)),
        "wsprite": list(rd(b0, WEAPON_SPRITE, 9)),
        "wcost": list(rd(b0, WEAPON_COST, 9)),
        "repeat": list(rd(b0, POD_REPEAT, 3)),
        "preset": list(rd(b2, ITEM_PRESET_SPRITE, 28)),
    }


def _message(rm: RomMap, n: int) -> str:
    """Message n, decoded. The number indexes the split table at bank 1 $9C72 directly."""
    base = rm.meta["banks"][1]["offset"]
    b1 = rm.rom[base:base + 0x8000]
    addr = b1[0x9C72 - 0x8000 + n] | (b1[0x9CA6 - 0x8000 + n] << 8)
    off = base + addr - 0x8000
    end = off
    while rm.rom[end] != 0xFF:
        end += 1
    return decode_text(rm.rom, off, end - off + 1)


def build_equipment(rm: RomMap, pm) -> str:
    """Everything the pod can carry, and the code that decides what carrying it means."""
    d = _equipment_rom(rm)
    names, prices = d["names"], d["prices"]
    en = Enemies(rm)

    def item_pic(n: int, scale: int = 3) -> str:
        variant = "pod" if n >= 15 else "map"
        return (f"<img alt='{h(names[n - 1])}' title='{h(names[n - 1])}' "
                f"src='{png_data_uri(d['picture'](n, variant), 3, scale)}'>")

    def sprite(sid: int, screen: int = 0, scale: int = 3) -> str:
        """One sprite, drawn with the LOW-slot tables.

        Everything on this page - the three pickups, the projectiles, the shield effect - is an
        object in a slot below $0F, and bank 1 $8D83 and $8E73 both pick their tables on
        `CPY #$0F`. Drawing one of these with the default (enemy) tables is what this page
        shipped once, and it produced a real shape out of real tiles belonging to something
        else.
        """
        cells = en.sprite_cells(sid, low=True)
        if cells is None:
            return ""
        w, hh, rows = cells
        pal = en.sprite_palette(screen)
        rgb = [None if c == 0 else
               tuple(int(NES_RGB[pal[c] & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
               for c in range(16)]
        uri = rgba_png_uri([[rgb[c] for c in row] for row in rows], scale)
        return f"<img alt='sprite ${sid:02X}' src='{uri}'>"

    # --- the three things you find rather than buy ----------------------------------
    found = []
    for screen in range(42):
        for it in pm.items(screen):
            if it["id"] in FOUND_ITEMS:
                label, msg, credits = FOUND_ITEMS[it["id"]]
                found.append(dict(it, screen=screen, planet=screen + 1, msg=msg,
                                  label=label, credits=credits,
                                  sid=d["preset"][it["id"]]))
    found.sort(key=lambda f: (f["screen"], f["id"]))

    found_rows = "".join(
        "<tr><td class='n'>$%02X</td><td>%s</td><td class='n'>%d</td><td class='n'>$%04X</td>"
        "<td class='n'>%d, %d</td><td class='n'>$%02X</td><td class='n'>%s</td>"
        "<td class='n'>%d</td></tr>"
        % (f["id"], h(ITEM_NAMES[f["id"]]), f["planet"], f["addr"], f["x"], f["y"],
           f["sid"], h(f["credits"]), f["msg"]) for f in found)

    found_cards = "".join(
        "<figure>%s<figcaption>planet %d<br><b>%s</b><br>sprite $%02X</figcaption></figure>"
        % (sprite(f["sid"], f["screen"], 3), f["planet"], h(f["label"]), f["sid"])
        for f in found)

    messages = "".join(
        "<div class='strings'>%s</div>" % h(_message(rm, f["msg"])) for f in found)

    # --- weapons --------------------------------------------------------------------
    wrows = []
    for item in range(1, 7):
        code = d["to_code"][item - 1]
        t, s, c = d["wtype"][code], d["wsprite"][code], d["wcost"][code]
        shots = "%d" % (0xE0 // c) if c else "&mdash;"
        if item == 3:              # smart bombs are charged through a hard-coded index 3
            c = d["wcost"][3]
            shots = "%d" % (0xE0 // c)
        if item == 2:              # anti gravity is charged per frame, not per shot
            c, shots = 0x10, "per frame"
        wrows.append(
            "<tr><td class='n'>%d</td><td>%s</td><td class='n'>%d</td>"
            "<td class='n'>%s</td><td class='n'>%s</td><td class='n'>$%02X</td>"
            "<td class='n'>%s</td><td class='n'>$%s</td></tr>"
            % (item, h(names[item - 1]), code,
               "&mdash;" if s == 0 else "$%02X" % t, "&mdash;" if s == 0 else "$%02X" % s,
               c, shots, format(prices[item - 1], ",")))
    wrows = "".join(wrows)

    wnotes = "".join(
        "<tr><td class='n'>%d</td><td>%s</td><td>%s</td></tr>"
        % (i, h(names[i - 1]), WEAPON_NOTES[d["to_code"][i - 1]]) for i in range(1, 7))

    # The nine sprite ids the weapons and the shield effect use are covered by NO keyed range
    # in either table, so $8D83 leaves the base at zero and their tile numbers are absolute
    # indices into whatever the player CHR loader last uploaded. There is no single ROM block
    # to draw them from, so this page does not draw them and says why.
    undrawn = [sid for sid in (0x27, 0x3D, 0x37, 0x62, 0x63, 0x69, 0x6A, 0x6B, 0x6C)
               if en.block_of(sid, low=True) is None]

    # --- pod enhancers ---------------------------------------------------------------
    ench = "".join(
        "<tr><td class='n'>%d</td><td>%s<div style='margin-top:.4rem'>%s</div></td>"
        "<td class='n'>%d</td><td>%s</td></tr>"
        % (item, h(names[item - 1]), item_pic(item, 2), idx,
           "".join("<div style='margin-bottom:.35rem'>%s &mdash; %s<br>%s</div>"
                   % (where, test, what) for where, test, what in tests))
        for item, idx, tests in ENHANCERS)

    pods = "".join(
        "<tr><td class='n'>%d</td><td>%s</td><td>%s</td><td class='n'>%s</td>"
        "<td class='n'>%d</td></tr>"
        % (n, ("<i>the one you start with, unnamed in the game</i>" if n == 0
               else h(names[n + 13])),
           "" if n == 0 else item_pic(n + 14, 2),
           "&mdash;" if n == 0 else "$" + format(prices[n + 13], ","), d["repeat"][n])
        for n in range(3))

    code_rows = "".join(
        "<tr><td>%s</td><td class='n'>%d</td><td class='n'>%s</td><td>%s</td><td>%s</td></tr>"
        % (h(group), bnk, _region_link(rm, bnk, addr), h(what), note)
        for group, bnk, addr, what, note in EQUIP_CODE)

    undrawn_list = ", ".join("$%02X" % n for n in undrawn)

    # --- the mapping device ----------------------------------------------------------
    # Rebuilt out of the ROM by sjm.maps.MapDevice, which is bank 0 $DD1A and $DEF4 in Python.
    md = MapDevice(rm, pm)
    map_pal = [tuple(int(NES_RGB[c & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
               for c in (0x0F, 0x3C, 0x2C, 0x1C)]
    map_survey = [md.survey(s) for s in range(13)]

    def map_pic(s: int, scale: int = 2) -> str:
        rows = md.picture(s)
        big = [bytearray(v for v in r for _ in range(scale)) for r in rows for _ in range(scale)]
        return indexed_png_uri(big, map_pal)

    def map_win(s: int, scale: int = 2) -> str:
        rows = md.window(s)[0]
        big = [bytearray(v for v in r for _ in range(scale)) for r in rows for _ in range(scale)]
        return indexed_png_uri(big, map_pal)

    map_rows = "".join(
        "<tr><td class='n'>%d</td><td class='n'>%d &times; %d</td>"
        "<td class='n'>%d&ndash;%d</td><td class='n'>%d</td><td class='n'>$%02X</td>"
        "<td class='n'>%s</td></tr>"
        % (s["planet"], s["cols"], s["rows"], s["chunk_lo"], s["chunk_hi"], s["tiles_built"],
           s["panel_base"], ("&mdash;" if not s["overwritten"]
                             else "<b>%d</b>" % s["overwritten"]))
        for s in map_survey)

    map_gallery = "".join(
        "<figure><img alt='Planet %d as the mapping device draws it' src='%s'>"
        "<figcaption>Planet %d &mdash; %d &times; %d cells</figcaption></figure>"
        % (s["planet"], map_pic(s["screen"], 1), s["planet"], s["cols"], s["rows"])
        for s in map_survey)

    map_win_planet1 = map_win(0, 2)

    body = f"""
<h1>Equipment</h1>
<p class='lede'>Sixteen things to buy, two more that exist only as objects lying on a planet, and
one byte of permanent upgrades that survives a password. This page is about what each of them
<i>does</i> &mdash; the comparison, in which bank, that turns an inventory slot into a change in
how the pod flies. <a href='shop.html'>The trading post</a> covers where you buy them.</p>

<div class='stats'>
  <div><b>16</b><span>buyable</span></div>
  <div><b>3</b><span>found on a planet</span></div>
  <div><b>3</b><span>equipped slots</span></div>
  <div><b>6</b><span>weapon codes reachable</span></div>
  <div><b>2</b><span>meters on the bar</span></div>
</div>

<h2>Where equipment lives</h2>
<p>Owning something and having it in use are different bytes. <code>$0600</code> is a sixteen-byte
inventory, one count per item, and equipping <i>moves</i> a count out of it into one of three
slots &mdash; which is why the YOU OWN figure in the shop drops by one when you select something.
The three slots encode the item three different ways, and the two upgrades you cannot buy are not
in the inventory at all.</p>
<div class='scrollx'><table>
<thead><tr><th>Address</th><th>Holds</th><th>Encoding</th><th>Written by</th><th>Read by</th></tr>
</thead><tbody>
<tr><td class='n'>$0600</td><td>how many of each of the sixteen you own</td>
<td>one byte per item, indexed by item number &minus; 1</td>
<td class='n'>$DB87, $9BB4</td><td class='n'>$8CC7, $9464, $8D5A</td></tr>
<tr><td class='n'>$D1</td><td>the equipped weapon, items 1&ndash;6</td>
<td>a <b>code</b> 1&ndash;8 from the table at <code>$96B7</code>, not an item number</td>
<td class='n'>$94C7</td><td class='n'>$CF01, $CD8E, $C89E, b2 $905D, b1 $999B, b7 $C80E</td></tr>
<tr><td class='n'>$050E</td><td>the equipped bullet pack, items 7&ndash;8</td>
<td>the inventory index less five, so 0, 1 or 2</td>
<td class='n'>$94A5</td><td class='n'>$CD5B, b7 $AE4C</td></tr>
<tr><td class='n'>$D3</td><td>the equipped pod enhancer, items 9&ndash;12</td>
<td>the raw inventory index, 8&ndash;11</td>
<td class='n'>$9485</td><td class='n'>$C848, $CA07, b1 $8227, b2 $9013, b7 $8671, b7 $86D8</td></tr>
<tr><td class='n'>$060C / $060D</td><td>the two mapping devices</td>
<td>flags. They are also inventory slots 13 and 14, which is why buying item 13 sets one</td>
<td class='n'>$DB87, $9BB4, b1 $98C0/$98C7</td><td class='n'>$8D5A, $9227, $E0C0, b1 $97D2</td></tr>
<tr><td class='n'>$DC</td><td>shields, boosters and which pod</td>
<td>bit 7 shields, bit 6 boosters, bits 1&ndash;0 the pod</td>
<td class='n'>$9B75, $9B8C, $DB83, b1 $98B5</td>
<td class='n'>$C825, $CBEE, b7 $8677, b1 $8BA4, b4 $9535, $BE73</td></tr>
<tr><td class='n'>$65</td><td>shields raised <i>right now</i></td><td>bit 7</td>
<td class='n'>$C82F up, $C73A down</td><td class='n'>$C9D4, b1 $83CC, b2 $8FFC, $A385, $A448</td></tr>
<tr><td class='n'>$C8/$C9</td><td>special-weapon energy</td>
<td>sixteen bits, ceiling <code>$E000</code></td>
<td class='n'>$CE86, $BEC3, $A2A3, b1 $8512</td><td class='n'>$CF01, $9913</td></tr>
<tr><td class='n'>$D2</td><td>ANTI GRAVITY switched on</td>
<td>bit 7 only; the rest of the byte is the bonus-run award</td>
<td class='n'>$CD93</td><td class='n'>$BEBF, $C89A, b7 $C80A</td></tr>
</tbody></table></div>
<p>Two of those rows are corrections this page makes to the <a href='ram.html'>RAM map</a>; both
are set out at the bottom.</p>

<h2>The three roads in</h2>
<p>Equipment reaches the player three ways, and only one of them is the shop.</p>
<table><tr><th>How</th><th>What it can deliver</th><th>Where</th></tr>
<tr><td>Bought</td><td>all sixteen items, subject to the shelf</td>
<td>bank 1 <code>$94CC</code> accepts, bank 0 <code>$DB3E</code> credits</td></tr>
<tr><td>Towed to the mothership</td><td>shields, boosters, the navigator</td>
<td>bank 0 <code>$9B62</code>, from mode 1</td></tr>
<tr><td>Typed in</td><td>the pod, shields, boosters and which mapping device &mdash; nothing
else</td><td>bank 1 <code>$98B5</code>, <code>$98C0</code>, <code>$98C7</code></td></tr></table>
<p>Nothing else survives a password. The missiles, the bombs, the bullet packs and the four pod
enhancers all live in <code>$0600</code>, and <code>$0600</code> has no representation in twelve
letters.</p>

<h2>Found on a planet, not bought</h2>
<p>Three of the twenty-eight object ids are equipment lying on the ground, and each occurs
<b>exactly once in the whole ROM</b> &mdash; three placements out of 451.</p>
<div class='foeart' style='margin-bottom:1.25rem'>{found_cards}</div>
<div class='note'><b>Correction: these three were published drawn from the wrong tables</b>
<p>The first version of this page drew all three with the tables the <a href='enemies.html'>enemy
roster</a> uses, and got three other objects &mdash; the shield came out as an enemy metasprite.
Reported by the project owner, with a savestate.</p>
<p><b>There are two of everything, and the slot picks.</b> Bank 1 <code>$8D83</code> opens
<code>CPY #$0F</code> and looks the block's base tile up in <code>$05EF</code>/<code>$05F7</code>
below that and <code>$05CF</code>/<code>$05DF</code> at or above it; <code>$8E73</code> does the
same test again to choose between the metasprite pointer tables at <code>$AA1B</code>/<code>$AAF5</code>
and <code>$A899</code>/<code>$A95A</code>. The screen loader fills the two the same way: it reads
<b>two</b> length-prefixed runs per screen and looks the first up in the keyed table at
<code>$CAB4</code> and the second in the one at <code>$CB13</code>, swapping tables at
<code>$C953</code> and choosing the destination array at <code>$C90F</code>. Nineteen sprite ids
appear in both keyed tables with different sources, and <code>$59</code> is one of them.</p>
<p>Items sit in low slots &mdash; the shield is slot 11 in the savestate &mdash; so both lookups
should take the low half. It is now checked against the hardware rather than argued: sprite
<code>$59</code> resolves to record <code>$B055</code> and block <code>$E3B5</code>, four tiles,
and those four tiles are <b>byte for byte</b> the live CHR at <code>$0840</code>. Rebuilding the
seven OAM entries from the ROM and the savestate's scroll reproduces the seven the hardware had,
exactly, position, tile and attribute. The bad reading pointed at record <code>$B417</code> and a
thirty-tile enemy block.</p>
<p><b>A third check, from a direction that has nothing to do with this page.</b> GAME.md &sect;7
counts, for every one of the loader's 29 keyed ranges, whether the records in that range use
exactly as many distinct tiles as the block holds, numbered from zero. Under the old model that
came out <b>21 of 29</b>, and the eight failures were explained away. Re-running it with each
keyed table read against its own metasprite pointer table gives <b>28 of 29</b> &mdash; 18 of 19
in <code>$CAB4</code> and all 10 in <code>$CB13</code> &mdash; and the one exception,
<code>$BF</code>&ndash;<code>$C1</code>, is the <code>$B9</code>&nbsp;=&nbsp;0 absolute-tile case
the model already predicts. A survey that needed three excuses for a third of its cases was the
model being wrong, not the data.</p>
<p><b>What made it survive review.</b> The wrong pair is not a decoding failure &mdash; it is a
real record composed from real tiles, so it draws a coherent object, and the only thing wrong
with it is that it is a different one. The disassembly already carried the rule, in the comment
on bank 1 <code>$8E5E</code>: <q>objects <code>$0F</code> and up index <code>$A899</code>/<code>$A95A</code>
with their sprite ID, lower slots use <code>$AA1B</code>/<code>$AAF5</code></q>. Nothing was
missing; it had not been read against the module that needed it.</p></div>
<div class='scrollx'><table>
<thead><tr><th>Id</th><th>Item</th><th>Planet</th><th>Record</th><th>At</th><th>Sprite</th>
<th>Credits</th><th>Message</th></tr></thead><tbody>{found_rows}</tbody></table></div>
<p>Picking one up is not enough. The credit happens in <b>mode 1</b>, bank 0 <code>$9A93</code>,
which bank 7 <code>$C526</code> enters when a towed object reaches the mothership &mdash; and
bank 7 <code>$C517</code> excludes ids <code>$01</code>, <code>$0B</code> and <code>$11</code>
from that, so an extra life, a fuel tank and a warp are consumed some other way. Everything else
goes through the dispatch at <code>$9B62</code>, and its first three arms are these:</p>
<pre><code>$9B6F  CMP #$03 / BNE      $9B86  CMP #$04 / BNE      $9BAE  CMP #$06 / BNE
       LDA #$80                   LDA #$40                   LDA #$01
       ORA $DC                    ORA $DC                    STA $060C
       STA $DC                    STA $DC                    JSR $D85B
       JSR $D85B                  JSR $D85B                  LDA #$09
       LDA #$07                   LDA #$08                   JSR $9A34
       JSR $9A34                  JSR $9A34</code></pre>
<p>Three near-identical arms, and the difference between them is the whole finding: the first two
set a bit in <code>$DC</code> and the third writes an inventory slot. The messages they then show
are numbers 7, 8 and 9, and the text is what the game calls each one:</p>
{messages}
<div class='note'><b>The navigator is the mapping device</b>
<p><code>$9BB4</code> writes <code>$060C</code>, which is the flag buying stock number 13 sets
&mdash; the shop reaches the inventory as <code>$05FF,X</code> with X the item number, so
<code>INC $05FF,X</code> with X = 13 lands on the same byte. The thing on planet 2 and MAPPING
DEVICE on the shelf are one upgrade reached two ways, and the shelf filter at <code>$8D5A</code>
knows it: number 13 disappears from the shop once either flag is set. It is the <i>Super</i>
Mapping Device at <code>$060D</code> that has no ground copy anywhere in the 42 screens.</p></div>

<h2>Shields</h2>
<p>Shields are a held state, and the tow beam is what they displace. Bank 0 <code>$C810</code>
reads the newly-pressed byte <code>$19</code>: bit 3 (Up) calls <code>$C735</code>, which clears
<code>$65</code> and blanks object slot 2; bit 2 (Down) writes <code>$80</code> into
<code>$65</code>, but only past <code>BIT $DC / BPL</code> &mdash; before the planet 1 shield has
been delivered the button does nothing at all.</p>
<p>Raising them also creates an object. <code>$C9EC</code> copies the pod's four position bytes
into <b>slot 2</b> every frame, <code>$CA16</code> gives that slot type <code>$0C</code>, and
<code>$CA07</code> steps its sprite through <code>$69</code>&ndash;<code>$6C</code> &mdash; at half
rate if SUPER SHIELDS is equipped. <code>$C742</code> clears the type again when they come
down.</p>
<p>Those four records say what the effect is without anyone having to name it, and without
drawing it. Read from the low-slot table at <code>$AA1B</code>/<code>$AAF5</code> they are
<code>$AF87</code>, <code>$AF98</code>, <code>$AFA9</code> and <code>$AFBA</code>, and each is
<b>symmetric about the origin</b>: two tiles above the pod's centre and two below, at
&plusmn;3 in the first frame and opening to &plusmn;6 by the fourth, with a fifth tile appearing
from frame two to fill the widening middle. It is a shell that expands away from the pod.</p>
<p class='cap'>Not drawn here, and the reason is the same mechanism as the correction above.
No keyed range in either table covers <code>$69</code>&ndash;<code>$6C</code>, so
<code>$8D83</code> leaves the base tile at zero and the record's tile numbers are absolute
indices into whatever the player's CHR loader last uploaded. There is no one ROM block to draw
them from. The same is true of the weapon projectiles and the ordinary bullet.</p>
<p>Shields cost one unit of fuel a frame (<code>$C9D8</code>), and they change three
things.</p>

<h3>1. Contact with an enemy &mdash; bank 1 <code>$83CC</code></h3>
<p>The amount comes off <code>$C7</code>, the <i>high</i> byte of the fuel pair, so one unit here
is 256 and a full tank is <code>$E0</code>. Y holds the colliding type's behaviour-flag byte from
<code>$87F8</code>/<code>$881D</code>, and the branch reads out loud as: with shields up, no
damage bit means no damage; with shields down, any damage bit means all of it.</p>
<table><tr><th>Flag bits 5&ndash;4</th><th>Shields up</th><th>Shields down</th></tr>
<tr><td class='n'>neither set</td><td class='n'>nothing</td>
<td class='n'>$40 &mdash; 29% of a tank</td></tr>
<tr><td class='n'>bit 4 set</td><td class='n'>$20</td><td class='n'><b>fuel to zero</b></td></tr>
<tr><td class='n'>bit 5 only</td><td class='n'>$08</td><td class='n'><b>fuel to zero</b></td></tr>
</table>

<h3>2. Hitting the terrain &mdash; bank 2 <code>$8FEE</code></h3>
<p>Here the damage is the pod's own speed: all three callers form the sum of the two velocity
magnitudes, shift it up and hand it over in <code>$04</code>/<code>$05</code>. What the shield
does is scale it.</p>
<table><tr><th>State</th><th>Multiplier</th><th>Then</th></tr>
<tr><td>shields down</td><td class='n'>&times;4</td>
<td>48 frames of invulnerability at <code>$99</code>, and the pod flashes</td></tr>
<tr><td>shields up</td><td class='n'>&divide;2</td><td>no invulnerability window at all</td></tr>
<tr><td>shields up, SUPER SHIELDS equipped</td><td class='n'>&divide;4</td><td></td></tr></table>
<p>Between the worst case and the best that is a factor of sixteen.</p>

<h3>3. You cannot pick anything up</h3>
<p><code>$A385</code> and <code>$A441</code> both open with <code>BIT $65 / BMI</code> and give
up. The manual's rule that lowering the shields is how you grab things is one instruction, in two
places.</p>

<h2>Weapons &mdash; items 1 to 6</h2>
<p>The weapon is not stored as an item number. <code>$94C4</code> looks it up in the ten-entry
table at bank 1 <code>$96B7</code> and stores a <b>code</b> in <code>$D1</code>;
<code>$96C1</code> is the inverse. The code is then the index into three parallel nine-entry
arrays in bank 0 that sit end to end in one 27-byte block:</p>
<div class='scrollx'><table>
<thead><tr><th>#</th><th>Item</th><th>Code</th><th>Object type<br><code>$CE97</code></th>
<th>Sprite<br><code>$CEA0</code></th><th>Energy<br><code>$CEA9</code></th>
<th>Shots on a full meter</th><th>Price</th></tr></thead><tbody>{wrows}</tbody></table></div>
<p>Firing one is <code>$CF01</code>: <b>Select held</b>, a weapon in <code>$D1</code>, and the
energy pair <code>$C8</code>/<code>$C9</code> not empty. Without Select the same button makes an
ordinary bullet. The projectile weapons then go through <code>$CDA0</code>, which refuses above
object slot 6 &mdash; four in the air at once, at most &mdash; and <code>$CDFD</code>, which adds
the pod's own velocity to the launch impulse, so a missile fired while running away is slower.</p>
<p class='cap'>The sprite column names the id <code>$CEA0</code> stores, not a picture. None of
these ids &mdash; <code>{undrawn_list}</code> &mdash; is covered by a keyed range in either tile
table, so their tile numbers are absolute rather than relative to a block, and this page has no
honest way to draw them from the ROM alone. Saying so is the point: the first version of this
page drew several of them from a block chosen by the wrong rule.</p>
<div class='scrollx'><table><thead><tr><th>#</th><th>Item</th><th>What the handler does</th></tr>
</thead><tbody>{wnotes}</tbody></table></div>
<div class='note'><b>Row 3 of those arrays is used after all</b>
<p>The <a href='shop.html'>trading post</a> page records that <code>$96B7[9]</code>,
<code>$96C1[3]</code> and bank 2's <code>$9057</code> all define weapon code 3 as MOMENTUM KILLER
and that nothing can produce it. That still stands for <code>$D1</code>. But row 3 of
<code>$CEA9</code> is not dead: SMART BOMBS takes its cost through a hard-coded
<code>LDY #$03</code> at <code>$CD89</code> rather than through its own code 4, so
<code>$CEA9[3] = $80</code> is the smart bomb's price in energy and <code>$CEA9[4] = $10</code> is
what is never read. The two facts do not resolve each other; they are recorded together because a
reader who finds one will go looking for the other.</p></div>

<h3>The energy meter</h3>
<p><code>$C8</code>/<code>$C9</code> is the second bar on the status bar. <code>$F1F3</code>
starts it at <code>$E000</code>, the same as the fuel tank; <code>$CE86</code> charges a weapon
against it; bank 0 <code>$A2A3</code> and bank 1 <code>$8512</code> both add <code>$1F</code> to
the high byte on a kill and clamp at <code>$E0</code>; and <code>$9913</code> draws it at PPU
<code>$20C2</code> from <code>$C9</code> directly, four rows below where <code>$9907</code> draws
the fuel bar from the eased copy at <code>$05CE</code>.</p>
<p>Both bars are the same routine. <code>$991C</code> walks fourteen tiles subtracting
<code>$10</code> a time, and <code>$9947</code>/<code>$994E</code> handle the partial one by
<b>rewriting the tile itself</b> &mdash; it takes one of the eight bytes at <code>$9973</code>
(<code>00 80 C0 E0 E0 E8 EC EE</code>) and pushes it to CHR <code>$1FA0</code> or
<code>$1FB0</code>, eight rows of it, every frame. Which is why a savestate's pattern table
differs from the ROM's in exactly two tiles, and this project once had to explain those two
tiles away.</p>

<h2>Bullet packs &mdash; items 7 and 8</h2>
<p>The ordinary shot: the button without Select. <code>$050E</code> is the only equipment slot
whose value is used as a number rather than as a selector. <code>$CD5B</code> is
<code>LDA $050E / CLC / ADC #$01 / STA $0441,X</code>, so the pack sets how many hits the bullet
survives before it is spent.</p>
<table><tr><th>Item</th><th><code>$050E</code></th><th>Bullet health</th><th>Sprite</th>
<th>Price</th></tr>
<tr><td><i>none</i></td><td class='n'>0</td><td class='n'>1</td><td class='n'>$37</td>
<td class='n'>&mdash;</td></tr>
<tr><td>7 {h(names[6])}</td><td class='n'>1</td><td class='n'>2</td><td class='n'>$62</td>
<td class='n'>${prices[6]:,}</td></tr>
<tr><td>8 {h(names[7])}</td><td class='n'>2</td><td class='n'>3</td><td class='n'>$63</td>
<td class='n'>${prices[7]:,}</td></tr></table>
<p>Bank 7 <code>$AE4C</code> does the redraw, and it is worth reading because it is the one place
the two packs are told apart by eye: sprite <code>$37</code> becomes <code>$62</code> for either
pack, and only <code>$62</code> becomes <code>$63</code> when <code>$050E</code> is 2. Those three
ids are in the same position as the projectiles above &mdash; no keyed range covers them, so they
are not drawn here.</p>

<h2>Pod enhancers &mdash; items 9 to 12</h2>
<p>These four share one slot, so <b>only one can be equipped at a time</b>, and each is a single
comparison against the raw inventory index in <code>$D3</code>. There is no table: the index is
compared against a literal wherever the effect belongs.</p>
<div class='scrollx'><table><thead><tr><th>#</th><th>Item</th><th><code>$D3</code></th>
<th>Where it is tested, and what it does there</th></tr></thead><tbody>{ench}</tbody></table>
</div>
<div class='note'><b>One of them needs an upgrade you have to find first, and one does not</b>
<p>SUPER SHIELDS only reaches the wall-damage path through <code>BIT $65 / BMI</code>, and
<code>$65</code> can only be set if <code>$DC</code> bit 7 is set &mdash; so it does nothing at
all until the shield on planet 1 has been delivered. DOUBLE STRENGTH THRUSTERS is not gated the
same way: <code>$86E8</code> sits on the <i>un</i>-boosted path, so it quadruples ordinary thrust
whether or not you have the boosters, and doubles the boosted thrust on top if you do.</p></div>

<h2>Mapping devices &mdash; items 13 and 14</h2>
<p>Neither is equipped; both are flags other code tests directly. <b>Select</b> opens the map:
<code>$921B</code>, in the in-game frame body, is <code>LDA $19 / AND #$20</code> &mdash; the
<i>newly-pressed</i> byte &mdash; then <code>$3B &lt; 13</code>, so it works on a planet but not in a
cave, then <code>LDA $060C / ORA $060D / BEQ</code>. The map's own loop at <code>$9263</code> leaves on
<code>$19 &amp; $10</code>, which is Start. Select in, Start out.</p>
<div class='note'><b>Which collides with the modifier, and this page does not resolve it</b>
<p>Select <i>held</i> is what <code>$CF01</code> and bank 7 <code>$867B</code> test for the special
weapon and the thrust boost. Both read <code>$18</code>; the map reads <code>$19</code>. Since
<code>$19</code> is <code>(new EOR old) AND new</code>, the <i>first</i> frame of any Select press
satisfies the map test as well &mdash; so on a planet, once you own a mapping device, reaching for
Select+B appears to open the map before the boost can happen, and Select only works as a modifier
while it is already down. That follows from the two instructions and has not been checked against the
running game, so it is written down as a consequence rather than as a finding.</p></div>

<h3>The map is not stored anywhere &mdash; it is drawn from the terrain when you press Select</h3>
<p>There is no minimap data in the 256 KB. <code>$DEF4</code> is the whole entry sequence and its
second call, <code>$DD1A</code>, <b>builds the map's CHR out of the planet's own layout</b>. The
scale falls out of the terrain format: a planet is a grid of 128&nbsp;&times;&nbsp;128-pixel cells,
each cell selects a 64-byte chunk of 8&nbsp;&times;&nbsp;8 metatiles, and each metatile is
16&nbsp;&times;&nbsp;16 pixels. So a chunk holds exactly 64 metatiles and a CHR tile holds exactly
64 pixels. <b>One chunk becomes one tile and one metatile becomes one pixel</b> &mdash; 1:16 in each
axis, with no arithmetic at all.</p>
<p>The first thing <code>$DD1A</code> does is copy two short routines into RAM at
<code>$0596</code> and <code>$05A9</code>, because the data it needs lives in two banks the map
screen is not running from: <code>$0596</code> switches to bank 3, reads one byte through
<code>($10),Y</code> and switches back, and <code>$05A9</code> does the same for bank 2 through
<code>($9D),Y</code>. Those two reads are the two bits of every pixel.</p>
<table><tr><th>Plane</th><th>Read by</th><th>The test</th><th>Meaning</th></tr>
<tr><td class='n'>0</td><td class='n'>$05A9</td>
<td>collision class <code>&gt;= 1</code>, from bank 2's <code>$F6EC</code></td>
<td>the metatile is <b>solid</b></td></tr>
<tr><td class='n'>1</td><td class='n'>$0596</td>
<td>metatile <code>&gt;= 1</code>, then <code>EOR</code> plane 0</td>
<td>the metatile is <b>drawn but not solid</b></td></tr></table>
<p>Both are <code>CMP #$01 / ROL</code>, which is how a carry becomes a pixel eight times a row.
So the colours mean: <b>1 is terrain you collide with, 2 is scenery you fly through, 0 is empty
space</b>. Colour 3 would need a metatile that is blank and solid at once; counted over all three
metatile sets and every chunk any planet uses, it never occurs.</p>
<div class='note'><b>Two tables that had never been read against each other</b>
<p>The collision block at bank 2 <code>$F6EC</code> and bank 3's chunks are decoded in two
different annotation files and neither cites the other. The map screen reads <i>both</i>, one byte
apiece, to make one pixel &mdash; and it is the only place in the ROM that puts a metatile's shape
and its collision class side by side for a human to look at.</p></div>

<h3>Only the chunks this planet uses are built</h3>
<p><code>$DD52</code> sweeps the entire layout first, keeping the lowest and highest chunk index it
sees and ignoring 0, 1 and 2. Only that <i>range</i> is rendered, tile 0 is written blank, and chunk
<i>lo</i> becomes tile 1 &mdash; which is why the nametable fill at <code>$E112</code> is
<code>cell &minus; $AA + 1</code> with <code>$AA</code> holding <i>lo</i>, and why a cell of 0, 1 or
2 comes out blank. Every planet below is drawn here by running that loop again over the ROM:</p>
<div class='gallery'>{map_gallery}</div>
<p class='caption'>The colours are the ones the hardware would use. Palette set 8, loaded at
<code>$DF1D</code>, puts <code>3C 2C 1C</code> in background palette 2, and the panel's attribute
block at bank 6 <code>$E2F2</code> holds <code>$AA</code> &mdash; palette 2 in all four quadrants
&mdash; for exactly the four attribute rows and four attribute columns the map window covers. The
backdrop is the planet's own; set 8 does not touch it.</p>

<h3>What you see is a 16 &times; 16 window, centred on the pod</h3>
<p>Those pictures are larger than the game ever shows. The nametable fill writes sixteen rows of
sixteen tiles at <code>$2088</code> &mdash; tile row 4, column 8 &mdash; and <code>$DF20</code>
picks the origin: the pod's position shifted right seven places is its cell, minus 8 centres the
window on it, and the result is clamped to 0 at one end and <code>mapWidth &minus; 15</code> at the
other. The same eight instructions run again for Y into <code>$AE</code>. <code>$D878</code>
multiplies the row origin by the row stride and <code>$10</code>/<code>$11</code> walks the layout
one row per pass.</p>
<div class='note'><b>The row is guarded and the column is not</b>
<p><code>$DFA0</code> blanks a row once the layout runs out below it. Nothing does the same for
columns, and the read is a flat sixteen bytes from a pointer that advances by the row stride &mdash;
so a layout narrower than the window reads straight on into the next row. <b>Planet 1 is the only
one this can happen to</b>, at 8 &times; 8 cells: its right-hand eight columns are the row below it.
The other twelve planets are 24 cells wide or more.</p>
<figure style='margin-top:.6rem'><img alt='Planet 1 as the game writes it to the nametable'
src='{map_win_planet1}'>
<figcaption>Planet 1's sixteen rows of sixteen tiles as <code>$DF92</code> writes them &mdash;
eight columns of map, eight columns of the row below, and eight blank rows.</figcaption></figure>
</div>

<h3>Where the tiles go, and the one planet where they do not fit</h3>
<p><code>$DDA8</code> puts <code>$52</code> in <code>$A0</code>, or <code>$60</code> when the
metatile set is 2, and <code>$DF02</code> adds two before far-calling bank 6's panel builder, which
uploads its 64-tile set at <code>$1000 + $A0 &times; 16</code>. So the built map tiles start at tile
0 and grow upwards, the panel lands on top of them at tile <code>$54</code> or <code>$62</code>, and
those two constants are the ceiling. They are sized for the job: the largest metatile-set-0 or -1
planet needs 78 tiles against a ceiling of 82, and the largest set-2 planet needs 93 against 96.</p>
<div class='scrollx'><table><thead><tr><th>Planet</th><th>Cells</th><th>Chunks used</th>
<th>Tiles built</th><th>Panel at</th><th>Overwritten</th></tr></thead>
<tbody>{map_rows}</tbody></table></div>
<div class='note'><b>Planet 12 overruns by 103 tiles, and its map is drawn with the panel's
graphics from tile <code>$54</code> up</b>
<p>Planet 12 is 46 &times; 49 cells and its layout reaches from chunk 3 to chunk 189, so
<code>$DD1A</code> builds 187 tiles into a space the panel claims 82 tiles into. The panel is
uploaded <i>after</i> the map tiles, so it wins, and 670 of the planet's 2,254 cells &mdash; every
cell whose chunk is 86 to 149 &mdash; draw panel furniture instead of terrain. That is what the
lower part of planet 12's picture above is: not a decode error, but what the tile builder and the
panel builder between them leave in CHR RAM. <b>This follows from the two routines and the order
they run in, and has not been watched happen in the running game</b> &mdash; a check worth one look
that has not been made.</p></div>
<p>One more thing is done to a tile on the way out. <code>$DDF5</code> tests the chunk index against
<code>$2C</code> and <code>$51</code>, and for chunks in between it ANDs plane 0 with the complement
of plane 1 and clears plane 1, which erases the scenery colour and leaves only what you can hit.
Chunk numbers are absolute rather than per-planet, so this reaches only planets 4, 7 and 12 &mdash;
the three built from metatile set 0 whose layouts run that high &mdash; and it is the thin outlined
band across their pictures.</p>

<h3>The markers</h3>
<p>Everything above is background. The three things drawn on top of it are sprites, written in three
passes over a phase byte at <code>$0C</code> by the loop at <code>$DFEB</code>, and the difference
between the two devices is the middle pass:</p>
<table><tr><th>Pass</th><th><code>$0C</code></th><th>Draws</th><th>Tile</th><th>Gated on</th></tr>
<tr><td>1</td><td class='n'>$00</td><td>the pod, object slot 0</td><td class='n'>$85</td>
<td>&mdash;</td></tr>
<tr><td>2</td><td class='n'>$80</td><td>every persistent object on the planet, from
<code>$0513</code>/<code>$052D</code>/<code>$0547</code>, slots <code>$BA</code>&minus;1 down to 1</td>
<td class='n'>$85</td>
<td class='n'><b>$060D</b> &mdash; else Y = <code>$F8</code>, off-screen</td></tr>
<tr><td>3</td><td class='n'>$40</td><td>the mothership marker, two tiles eight pixels apart</td>
<td class='n'>$AD, $AE</td><td>&mdash;</td></tr></table>
<p>So the Mapping Device gives you terrain, your own position and the ship; the Super Mapping
Device adds every item on the planet. That is the whole of the difference, in one
<code>BNE</code> at <code>$E0C3</code>, and it is also the difference between $1,500 and
$5,000.</p>
<p>A marker's position is the window's arithmetic taken one step further. <code>$D3C8</code> shifts
three more places with the fractional byte in <code>$04</code>, so a marker moves eight pixels per
cell and one pixel per sixteenth of a cell &mdash; smooth, not snapped to the character grid.
<code>$E04D</code> then subtracts the window origin and drops anything outside 0&ndash;15, so an
object outside the visible window is simply not drawn. X becomes <code>$40</code> plus the offset
and Y becomes <code>$1C</code> plus it, which is the window's corner. One object gets special
handling: if you are towing something, <code>$0D</code> holds its slot and pass 2 takes that
marker's position from the live object array rather than the persistent list, because a towed
object's stored position is stale.</p>
<div class='note'><b>Two palette tables in bank 0 that had no purpose written against them</b>
<p><code>$92AC</code> and <code>$92B4</code> are annotated as &ldquo;two palettes of three&rdquo;
and &ldquo;four palettes of three&rdquo;, correct about their shape and silent about their job.
They are the markers. The map's frame loop at <code>$9263</code> indexes <code>$92B4</code> with
bits 4&ndash;3 of the frame counter into <code>$8B</code>&ndash;<code>$8D</code>, which is sprite
palette 1 &mdash; the pod &mdash; so the pod marker cycles white, blue, purple, orange, a step every
eight frames. It indexes <code>$92AC</code> with bit 4 into <code>$8F</code>&ndash;<code>$91</code>,
sprite palette 2, the object markers, which alternates <code>30 20 00</code> with
<code>0F 00 30</code> every sixteen frames &mdash; so the items blink between white and black. The
ordinary palette handler uploads both; the map screen writes no PPU registers itself after the
first frame.</p></div>
<p>The map screen also keeps the game's own status panel. <code>$E1C1</code> far-calls bank 1
<code>$9169</code>, the sprite&nbsp;0 hit routine, and <code>$E0F5</code> parks sprite 0 at
Y&nbsp;<code>$BE</code>, so the bottom of the map screen is the same raster split as the bottom of
the game.</p>

<h2>The pods &mdash; items 15 and 16</h2>
<p>The pod is bits 1&ndash;0 of <code>$DC</code>, and five separate routines read it that way.
The one found last is the plainest statement that the upgrades are real:</p>
<div class='scrollx'><table><thead><tr><th><code>$DC &amp; 3</code></th><th>Name</th><th></th>
<th>Price</th><th>Auto-repeat, frames<br><code>$BE39</code></th></tr></thead>
<tbody>{pods}</tbody></table></div>
<p><code>$BE73</code> reads that three-byte table with the pod type and puts the result in
<code>$EF</code>; <code>$BE63</code> counts <code>$EF</code> down while A is held and then
<b>sets the newly-pressed bit itself</b>. So holding fire gives a fresh shot every six frames in
the starting pod, every four in the Nippon Sports and every two in the Italian Racing. The better
the pod, the faster it fires.</p>
<p>Buying one is gated at bank 1 <code>$94ED</code>. The stock number becomes 1 or 2, the 1 is
rewritten to 3, and the result is <code>AND</code>ed with <code>$DC</code>: so the Nippon is
refused if you own <i>either</i> upgraded pod and the Italian only if you already own the
Italian. You may trade up and not down. The credit at <code>$DB7D</code> is
<code>($DC &amp; $C0) | (stock &minus; 12)</code>, which replaces the pod bits and deliberately
keeps the shield and booster ones.</p>

<h2><code>$DC</code>, and how the password carries it</h2>
<p>The byte and the password nibble do not use the same layout, and that has been got wrong here
before. <code>$97F3</code> is three <code>ROL</code>s, a mask, a <code>ROR</code> and an
<code>ORA</code>, and working it through gives the mapping exactly:</p>
<pre><code>$DC        s b - - - - p p     s = shields, b = boosters, p = pod type
nibble 10  0 0 0 0 p p s b</code></pre>
<p>That is: <code>$DC</code> keeps the pod in its <i>low</i> two bits and the two found upgrades
in its top two, while the password keeps the pod in bits 3&ndash;2 and shields and boosters in
bits 1&ndash;0. <code>$98A1</code> runs the shuffle backwards on the way in. Pod value 3 is
rejected by <code>$98AF</code>, which is why every three-entry pod table in the ROM can stop at
three.</p>
<p>One consequence worth noticing: the attract-mode demo at bank 0 <code>$8466</code> does
<code>LDA #$C0 / STA $DC</code>. The pod in the demo has both of the upgrades you cannot buy and
neither of the ones you can.</p>

<h2>Every routine on this page</h2>
<div class='scrollx'><table>
<thead><tr><th>Group</th><th>Bank</th><th>Address</th><th>What</th><th></th></tr></thead>
<tbody>{code_rows}</tbody></table></div>

<h2>Two corrections to the RAM map</h2>
<div class='note'><b><code>$C8</code>/<code>$C9</code> is weapon energy, not maximum fuel</b>
<p>This project carried the pair as <code>maxFuel</code>, <q>the ceiling the meter is drawn
against</q>, renamed from Data Crystal's <code>maxHealth</code> when <code>$C6</code> was renamed
from <code>health</code>. TASvideos calls it weapon power remaining, and the old annotation
dismissed that in one clause: <q>which does not match a maximum</q>. It does not match a maximum
because it is not one.</p>
<p>Nothing in the 256 KB compares it against <code>$C6</code>/<code>$C7</code>. What the sites
that touch it do instead is spend it per shot (<code>$CE86</code>), spend it per frame
(<code>$BEC3</code>), refuse to fire when it is empty (<code>$CF01</code>), refill it on a kill
and clamp at <code>$E0</code> (<code>$A2A3</code>, bank 1 <code>$8512</code>), initialise it
beside the fuel tank (<code>$F1F3</code>), and draw it as a bar (<code>$9913</code>). The mistake
was not missing evidence &mdash; the contradicting source was quoted in the annotation and argued
away.</p></div>
<div class='note'><b><code>$05CE</code> is the fuel reading, not <q>health as displayed</q>
&mdash; and it explains why there are two of them</b>
<p>Data Crystal's <code>healthDisplayed</code> was transcribed and never read against the code.
<code>$A68A</code> compares it with <code>$C7</code> and moves it <b>one or three steps</b> toward
the real value each frame, which is a bar that slides rather than jumps. That is why the fuel
meter reads <code>$05CE</code> and the weapon meter reads <code>$C9</code> straight: only one of
the two is smoothed.</p></div>

<h2>What is not settled</h2>
<ul>
<li><b>MOMENTUM KILLER's X register.</b> <code>$C848</code> is reached with X = 0 &mdash; the pod
&mdash; when nothing is in tow, because <code>$BEEF</code> loads it there. With something in tow,
<code>$C845</code>'s <code>JSR $C7B0</code> can leave X pointing at the <i>towed</i> object, in
which case the braking is applied to the cargo. Which of the two is intended is not established
here; the instructions are.</li>
<li><b>Bank 1's weapon icon index folds two codes together.</b> <code>$999B</code> does
<code>LDY $D1 / DEY / CPY #$04 / BCC / DEY / DEY</code> to reach the six records at
<code>$FB92</code>. Codes 1, 2, 4, 5, 6 and 8 land on records 0, 1, <b>3</b>, 2, <b>3</b> and 5,
so SMART BOMBS and MULTI WARHEAD MISSILES share a record and record 4 is reached only by code 7,
which nothing produces. Bank 2's separate icon path at <code>$905D</code> has no such collision.
Whether the fold is a bug or the records are drawn to suit it has not been checked against the
pixels.</li>
<li><b>What <code>$9B</code> is.</b> It gates raising the shields at <code>$C829</code> and taking
wall damage at bank 2 <code>$8FF4</code>, and it is written from at least four banks. It is not in
the RAM map and nothing is claimed about it here.</li>
</ul>
"""
    return page("Equipment - Solar Jetman ROM map", "equipment.html", body)


# ------------------------------------------------------------------------ password

def build_password(rm: RomMap) -> str:
    """The password format. The alphabet is read back out of the ROM, not hardcoded."""
    region = next((r for r in rm.regions if r["id"] == "bank1.password_alphabet"), None)
    alphabet = (rm.rom[region["offset"] : region["end"]].decode("ascii") if region
                else PASSWORD_ALPHABET)
    matches = alphabet == PASSWORD_ALPHABET

    letters = "".join(
        f"<tr><td class='n'>{i}</td><td class='n' style='font-size:1.2em'>{h(c)}</td>"
        f"<td class='n'>${0x98E1 + i:04X}</td></tr>"
        for i, c in enumerate(alphabet))

    fields = "".join(
        f"<tr><td class='n'>{i}</td><td>{name}</td><td>{detail}</td></tr>"
        for i, (name, detail) in enumerate(PASSWORD_FIELDS))

    def decode(pw: str) -> str:
        v = [alphabet.index(c) for c in pw]
        score = int("".join(str(v[k]) for k in (11, 7, 6, 4, 5, 1)))
        level = v[2] * 4 + (v[8] >> 2)
        return (f"lives {v[0]}, score {score:,}, level {level + 1}, "
                f"map {v[8] & 3}, pod {(v[10] >> 2) & 3}")

    cheats = "".join(
        f"<tr><td class='n'>{pw}</td><td>{h(decode(pw))}</td><td>{note}</td></tr>"
        for pw, note in [("QQQQQQQQQQQQ", "cheat lists: start with $999,999"),
                         ("NNNNNNNNNNNN", "cheat lists: start with 7 lives")])

    link = ""
    if region:
        link = (f" <a href='bank1.html#{h(region['id'])}'>See it in the ROM.</a>")

    return page("Password - Solar Jetman ROM map", "password.html", f"""
<h1>The password system</h1>
<p class='lede'>Twelve letters, four bits each: 48 bits of save state.</p>
<div class='stats'>
  <div><b>12</b><span>letters</span></div>
  <div><b>16</b><span>letter alphabet</span></div>
  <div><b>48</b><span>bits of state</span></div>
  <div><b>2</b><span>check digits</span></div>
</div>
<div class='note'><b>Where this comes from</b>
<p>The layout and checksum below were worked out by Shawn M. Crawford, whose Java password generator
is the source for them. This page restates that algorithm and marks which parts have since been
checked against the ROM itself &mdash; the alphabet, the letter decoder and the unpacking of nibble 8
have; the field positions and the checksum formula have not.</p></div>
<h2>The alphabet</h2>
<p>Each letter is one nibble, 0 to 15. Vowels are absent, and so is every letter that reads like
another or like a digit &mdash; no <code>I</code>, <code>O</code>, <code>S</code>, <code>U</code>,
<code>C</code>.</p>
<p><b>{'Confirmed in the ROM' if matches else 'MISMATCH against the ROM'}</b>: those sixteen bytes sit
at bank 1 <code>$98E1</code>, and the routine at <code>$98D5</code> turns a letter into its value by
walking the table backwards from 15, leaving <code>$FF</code> if the letter is in none of them. That is
how a mistyped password is rejected.{link}</p>
<table><tr><th>Value</th><th>Letter</th><th>In ROM at</th></tr>{letters}</table>
<h2>What each position carries</h2>
<table><tr><th>#</th><th>Field</th><th>Detail</th></tr>{fields}</table>
<p>Two details are worth pulling out. The six score digits are stored <b>one decimal digit per
nibble</b>, not in binary, and they are scattered across six non-adjacent positions rather than kept
together &mdash; so the maximum score is 999,999. And the level number is six bits split across two
nibbles, which allows 64 levels; this project has found 42 screens actually populated.</p>
<div class='note'><b>Three things in one nibble</b>
<p>Position 8 carries the low two bits of the level <em>and</em> the map type, and the ROM unpacks all
of it in eleven instructions at <code>$98AD</code>: mask the low two bits, reject 3 as invalid,
separate the remaining two into flags at <code>$060D</code> and <code>$060C</code>, then shift the
level bits down. Map type 3 being rejected in the ROM matches the generator marking it invalid, which
is a check neither source could pass alone.</p></div>
<h2>How the ROM builds one</h2>
<p>The encoder is bank 1's entry 25 at <code>$97CF</code>, and it explains the layout above. It packs
the save state into <b>six bytes</b> at <code>$04</code>-<code>$09</code>, two fields each, then splits
all six into nibbles and writes them through the alphabet: <b>the six high nibbles become letters 0-5
and the six low nibbles letters 6-11</b>.</p>
<p>That one detail explains the whole layout. The score digits are not scattered at all &mdash; they are
six pairs, unzipped. The score itself sits at <code>$CB</code>-<code>$D0</code> as six decimal digits,
most significant first, which is why the password carries digits rather than binary and why the maximum
is 999,999.</p>
<h2>The checksum, and a disagreement</h2>
<p>The ROM computes both check digits at once, as a single byte:</p>
<pre><code>$9815: LDA $04
$9817: CLC
$9818: EOR $05
$981A: ADC $06
$981C: EOR $08
$981E: ADC $09
$9820: STA $07</code></pre>
<p>So the checksum byte is <code>((($04 XOR $05) + $06) XOR $08) + $09</code>, on whole bytes, and its
two halves are password positions 3 and 9. Note there is <b>no second <code>CLC</code></b>: the last
<code>ADC</code> inherits the carry from the first. Alternating XOR with addition is what catches
transpositions &mdash; a pure XOR would not notice two letters swapped, a pure sum would not notice a
bit flipped in two places.</p>
<p>The generator computes the two check digits separately, per nibble, passing carries between them:</p>
<pre><code>p9 = (((p6 XOR p7) + p8) XOR p10) + p11
p3 = ((((p0 XOR p1) + p2) XOR p4) + p5) + (p9 &gt;&gt; 4)
if p3 &gt;= 16: p9 += 1
p3 = p3 AND 15;  p9 = p9 AND 15</code></pre>
<div class='note'><b>These are not the same function</b>
<p>Simulated over 200,000 randomly generated but <em>realistic</em> save states &mdash; score digits
0-9, level in range, valid pod and map values &mdash; the two agree only about <b>60%</b> of the time,
and tightening the ranges does not help. They do agree whenever every nibble is equal, which is why
both reproduce the cheats below.</p>
<p>What is certain is that <code>$9815</code> is what the game writes when it shows you a password. The
routine that validates a password you <em>type in</em> has not been found, so it remains possible that
entry is more lenient than generation. Until that turns up, the ROM sequence is the one to trust for
what the game produces.</p></div>
<h2>Two well-known cheat passwords</h2>
<p class='cap'>Decoded with the layout above, and compared against what cheat lists have claimed for
decades. Neither side could match the other by accident.</p>
<table><tr><th>Password</th><th>Decodes to</th><th></th></tr>{cheats}</table>
<p>Neither has a deliberately valid checksum; they satisfy it because every nibble is equal, which
makes the XOR terms cancel.</p>
<h2>Still open</h2>
<p>The routine that validates a typed-in password has not been found, which is what would settle the
checksum disagreement above. Nor is it established that the password's level number is the screen selector
<code>$3B</code> directly &mdash; the ROM stores only the low two bits there, so something else has to
supply the high four from position 2.</p>""")


# ------------------------------------------------------------------------- planets

def _nes_rgb_rows(rows: list[list[int]]) -> list[list[tuple[int, int, int]]]:
    """Turn a grid of NES colour numbers into one of RGB triples."""
    return [[tuple(int(NES_RGB[c & 0x3F][k:k + 2], 16) for k in (0, 2, 4)) for c in row]
            for row in rows]


# The save state the frames below are drawn with. It has to be *some* state - the password,
# the money and the counters all come out of RAM - so it is stated rather than implied, and
# it is the one a new game starts in.
DEMO_LIVES, DEMO_PODS, DEMO_MONEY = 4, 4, "001000"


def build_planets(rm: RomMap) -> str:
    a = Approach(rm)
    stats = [a.stats(i) for i in range(13)]

    def frame(i: int, scale: int = 1) -> str:
        return rgb_png_uri(_nes_rgb_rows(a.render(i, DEMO_LIVES, DEMO_PODS, DEMO_MONEY)), scale)

    def globe(i: int) -> str:
        return rgb_png_uri(_nes_rgb_rows(a.globe(i)), 2)

    rows = []
    for st in stats:
        number, _, name = st["name"].partition(" ")
        swatches = "".join(f"<i style='background:#{NES_RGB[c & 0x3F]}' title='${c:02X}'></i>"
                           for c in st["colours"])
        rows.append(
            f"<tr><td class='n'>{h(number)}</td>"
            f"<td><img class='globe' alt='{h(name)}' src='{globe(st['planet'] - 1)}'></td>"
            f"<td><b>{h(name)}</b></td><td>{h(st['system'])}</td>"
            f"<td class='n'>{st['gravity']}</td><td class='n'>{st['diameter']}</td>"
            f"<td class='n'>${st['record_addr']:04X}</td>"
            f"<td class='n'>${st['gravity_byte']:02X}</td>"
            f"<td class='n'>{st['globe']}</td>"
            f"<td><span class='pal' style='margin:0'>{swatches}</span></td>"
            f"<td><a href='map{st['planet']}.html'>Map &rarr;</a></td></tr>")

    frames = "".join(
        f"<figure><img alt='approaching planet {st['planet']}' src='{frame(st['planet'] - 1)}'>"
        f"<figcaption><b>{h(st['name'])}</b><br>{h(st['system'])} &middot; "
        f"gravity {st['gravity']} &middot; diameter {st['diameter']}</figcaption></figure>"
        for st in stats)

    # Sprite 0's four OAM bytes, the region claimed in 59-bank0-approach.json.
    s0 = rm.rom[rm.meta["banks"][0]["offset"] + 0xF2AC - 0x8000:][:4]

    return page("Planets - Solar Jetman ROM map", "planets.html", f"""
<h1>Planets</h1>
<p class='lede'>Thirteen worlds, and the screen the game shows before you land on each. Every frame on
this page is composed at build time out of the ROM &mdash; the starfield, the font, the globe, the
palette and the numbers are decompressed and placed by the same steps the game takes &mdash; so what
is below is what the PPU would put on screen, not a drawing of it.</p>

<figure class='bigframe'><img alt='the planet information screen for Preludon' src='{frame(0, 2)}'>
<figcaption>Planet 1, Preludon, at 2&times;. The money, the two counters and therefore the password all
come out of RAM, so one save state is stated rather than implied: four lives, four pods, $1,000,
nothing bought. Everything else on the screen comes from the planet alone.</figcaption></figure>

<h2>The thirteen</h2>
<p>Gravity and diameter were for a long time the two columns this project could not find, and the
reason is that they are not a table. Each lives inside its planet's <b>27-byte screen record</b> in
bank 2, so a search for thirteen consecutive bytes &mdash; or for thirteen bytes at any stride from 1
to 32, both of which were tried &mdash; was never going to hit them.</p>
<table><tr><th>#</th><th></th><th>Name</th><th>System</th><th>Gravity</th><th>Diameter</th>
<th>Record</th><th>Byte 11</th><th>Globe</th><th>Colours</th><th>Surface</th></tr>
{"".join(rows)}</table>

<p><a href='warpzones.html'>The two warp zones</a> have a page of their own: screens 27 and 28
hold nothing but exits, and bank 0's two-key table at <code>$9DBA</code> says where each one
leads. So do <a href='cyberzones.html'>the thirteen cyberzones</a>, which turn out to be one room
in thirteen colour schemes, and <a href='minigame.html'>the bonus minigame</a> &mdash; the vertical
scroller planets 1, 5 and 9 hide behind a vanishing wormhole, which is a different thing again.
And so does <a href='endgame.html'>the end-game level</a> &mdash; screen 26, a horizontal shooter
with its own controls, its own sprites and a five-eyed boss, reached only with all twelve
Warpship pieces.
And <a href='demo.html'>the title-screen demo</a> visits three of these planets on its own: it is
not a recording of button presses but 88 waypoints and an autopilot that writes the controller
bytes itself.</p>

<p>Each <b>Map</b> link opens that planet's whole surface, composed from the ROM the same way
the frames above are: the layout in bank 3, a 64-byte chunk per 128-pixel cell, four tiles per
metatile, and the attribute map in bank 0 choosing between the four palettes a cell at a time.
The item placements from bank 2's lists are marked on it.</p>
<p class='cap'>Names, systems, gravities, diameters, globes and colours are all read out of the ROM by
this build. The globes are drawn at 2&times;.</p>

<div class='note'><b>Gravity is five bits, which is why every value is a multiple of 8</b>
<p>Bank 2 <code>$83F6</code> loads byte 11 of the record and uses it twice: <code>AND #$07</code>
gives the graphics-set index, <code>AND #$F8</code> gives the gravity. The gravity goes into
<code>$6F</code> and is printed by a <em>signed</em> decimal routine, bank 6 <code>$872A</code>. Two
fields in one byte. Shishkebab's byte is <code>$E8</code>, so its gravity is &minus;24 and its
graphics set is 0 &mdash; the reversed gravity the guides describe, stored as an ordinary
two's-complement byte and not as a flag.</p>
<p><b>Diameter is byte 8</b>, and it is not a decorative number: bank 2 <code>$84DB</code> takes the
same byte, shifts it right one, and keeps that as <code>$38</code>, the maximum scroll X. So the
&ldquo;diameter&rdquo; the screen prints is the width of the planet's map, and Preludon's 7 against
Lemonte's 47 is the difference between a small cave and a sprawling one.</p></div>

<div class='note'><b>A correction: screen <i>n</i> really is planet <i>n</i>+1</b>
<p>This project published a table saying the screen-to-planet mapping was a permutation &mdash; screen
1 as planet 4, screen 3 as planet 5, and so on &mdash; on the strength of an outside source's labels
for bank 2's item lists, backed by crystal counts that partitioned neatly. <b>That was wrong.</b> The
approach screen settles it three ways, and all three are in the ROM:</p>
<ul>
<li>bank 6 <code>$86E6</code> does <code>LDX $3B</code> and walks the planet-name records at
<code>$D2FD</code> that many times. Those records read <code>1 PRELUDON</code>,
<code>2 MEXOMORF</code>, &hellip; in order, and the number the screen prints is part of the record
rather than something computed.</li>
<li>bank 0 <code>$8771</code> divides <code>$3B</code> by three into <code>$EA</code>, which picks the
star system name. The grouping 1&ndash;3, 4&ndash;6, 7&ndash;9, 10&ndash;12, 13 only comes out right
if the screen number is the planet number.</li>
<li>the gravity and diameter columns in the table above are read from screen 0 to screen 12 in order,
and they reproduce the published planet 1 to planet 13 figures <b>exactly</b> &mdash; twenty-six
numbers, including the one negative one.</li>
</ul>
<p>Two columns of thirteen numbers agreeing in order is not something a permutation survives. What to
be suspicious of next is the crystal-count argument that propped the permutation up: the unassigned
screens' counts partitioned exactly into the unassigned planets' counts, and that neatness was a
property of the multiset, not evidence about the order.</p></div>

<h2>How the screen is built</h2>
<p>Bank 0's setup routine at <code>$8786</code> is the whole story, read straight down. Six far calls
and several local ones put the screen together, and each is a different bank's business:</p>
<table>
<tr><th>Site</th><th>Call</th><th>What it does</th></tr>
<tr><td class='n'>$87D6</td><td class='n'>bank 2 entry $0C</td><td>expands the 1bpp font into the
pattern table &mdash; twelve digits at <code>$1300</code>, thirty-one letters at
<code>$1410</code></td></tr>
<tr><td class='n'>$87E0</td><td class='n'>bank 2 entry $1B</td><td>reads the 27-byte screen record:
gravity into <code>$6F</code>, diameter into <code>$37</code>, graphics set into
<code>$05FF</code></td></tr>
<tr class='hit'><td class='n'>$87EA</td><td class='n'>bank 6 entry $27</td><td>draws the screen: tiles
to <code>$1800</code>, sprite tiles to <code>$0010</code>, the starfield to <code>$2000</code>, then
the labels, the two numbers and the centred planet name</td></tr>
<tr><td class='n'>$87F1</td><td class='n'>bank 1 entry $4B</td><td>encodes the password into
<code>$06EE</code></td></tr>
<tr><td class='n'>$87F4</td><td class='n'>JSR $D472</td><td>prints its twelve letters, at the address
the call before it left in the PPU &mdash; which is why nothing here names
<code>$224E</code></td></tr>
<tr class='hit'><td class='n'>$87FB</td><td class='n'>bank 6 entry $21</td><td>draws the globe, then
builds and uploads the whole 64-byte attribute table</td></tr>
<tr><td class='n'>$87FE</td><td class='n'>JSR $F790</td><td>palette set 0, from
<code>$F526</code></td></tr>
<tr><td class='n'>$8803</td><td class='n'>&mdash;</td><td>overwrites three of its colours with this
planet's triple from <code>$F463</code></td></tr>
<tr><td class='n'>$8837</td><td class='n'>bank 1 entry $42</td><td>the status bar's own tiles, to
<code>$1E40</code></td></tr>
<tr><td class='n'>$883E</td><td class='n'>JSR $980F</td><td>SYSTEM, the number, the system name, the
two counters and the money &mdash; into the <em>other</em> nametable page</td></tr>
<tr><td class='n'>$8841</td><td class='n'>JSR $F28A</td><td>builds sprite 0's tile and places it, for
the split</td></tr>
<tr><td class='n'>$884B</td><td class='n'>JSR $D82B</td><td>installs vblank handler
<code>$B78A</code>, whose resume point is <code>$884E</code> &mdash; the frame loop that waits for
START</td></tr>
</table>

<div class='note'><b>Two nametable pages, and a split</b>
<p>This is AxROM: bit 4 of the bank latch chooses which single 1&nbsp;KB nametable page every address
in <code>$2000</code>-<code>$23FF</code> lands in. <code>$D3A4</code> selects page 0 and
<code>$D3AC</code> page 1, and <code>$980F</code> is wrapped in exactly that pair &mdash; so the
approach screen is drawn into page 0 and the status bar into page 1, <b>at the same addresses</b>.</p>
<p>Bank 1 <code>$9169</code> spins on the sprite 0 hit and turns rendering off; it writes one queued
tile into page 0, then selects page 1, sets the PPU address to <code>$2060</code> and the X scroll to
252, and re-enables the background with sprites off. Everything
below the split is therefore page 1 from row 3 downward, shifted four pixels right. That is why the
planet name, which sits at row 5 of page 0, does not appear a second time inside the status bar
&mdash; and it is what the reconstructions on this page do at row 24.</p>
<p>Sprite 0 itself is four bytes at bank 0 <code>$F2AC</code>:
<code>{" ".join(f"{b:02X}" for b in s0)}</code> &mdash; Y {s0[0]}, tile <code>${s0[1]:02X}</code>,
attribute <code>${s0[2]:02X}</code>, X {s0[3]}. A sprite is drawn one line below its OAM Y, so the
split fires on scanline {s0[0] + 1}. <code>$F28A</code> builds the tile it hits with first: one opaque
pixel written to <code>$0FF0</code>, then fifteen zero bytes.</p></div>

<div class='note'><b>Nothing writes the backdrop to <code>$3F00</code></b>
<p>Both palette uploaders skip it &mdash; <code>$B94D</code> starts at <code>$3F01</code> and
<code>$B903</code> at <code>$3F11</code>. What paints the black behind the stars is
<code>$B9A6</code>, which sends palette-buffer byte <code>$86</code> to <code>$3F10</code>, and the
PPU mirrors <code>$3F10</code> onto <code>$3F00</code>. In palette set 0 that byte is
<code>$0F</code>. The write is conditional on bit 7 of <code>$9B</code> being clear, so a screen can
skip it and keep whatever backdrop the previous one left.</p></div>

<h2>The globe</h2>
<p>There is no per-planet picture. The globe is a <b>4&times;4 block</b> at <code>$210E</code>, and
only three of them exist in the whole game: two drawn as background tiles and one drawn as sixteen
hardware sprites. Which one a planet gets is <code>$05FF &amp; 3</code>, its graphics set. What makes
thirteen planets look like thirteen planets is the <b>three-colour palette</b> at bank 0
<code>$F463</code> &mdash; 39 bytes, one triple each, written over background palette 2 (or, for the
sprite globe, sprite palette 1).</p>
<p>Each variant is stored as a <b>16-bit mask</b> at bank 6 <code>$866F</code> saying which of the
sixteen cells are drawn, and a first tile number. The tile counter only advances on a cell that is
set, so a mask with fourteen bits means fourteen tiles &mdash; which is how the corners get rounded
off a square. The four nametable masks and their base tiles, <code>$81</code>, <code>$90</code>,
<code>$9E</code> and <code>$AD</code>, account for tiles <code>$81</code> to <code>$B7</code> of the
62 the block uploads with nothing left over, which is the check that the table has four entries rather
than three or five. <b>Only the first two are reached from here</b>; what uses the other two is not
established.</p>
<p>Two details are worth having. Variant 0 has <b>nine grey sprites laid over it</b> &mdash; a
separate mask at <code>$866F+$0A</code>, tiles from <code>$01</code> &mdash; and that is where
Preludon's clouds come from. And the sprite globe is <b>mirrored</b>: <code>$8873</code> lays sixteen
sprites with consecutive tiles, then <code>$87AE</code> rewrites the bottom two rows as the top two
with the vertical-flip bit set, so eight tiles do the work of sixteen.</p>

<h2>Every planet's screen</h2>
<p class='cap'>All thirteen, composed the same way, at 1&times;. Only the globe, its palette, the name,
the two numbers, the system panel and the password change between them &mdash; the starfield is one
block of 196 compressed bytes that every planet shares.</p>
<div class='frames'>{frames}</div>

<h2>What is not settled</h2>
<ul>
<li>The two unused globe variants, base tiles <code>$9E</code> and <code>$AD</code>. They are in the
same table and the same uploaded block as the two that are used, so something reads them; nothing
found here does.</li>
<li>Bytes <code>$0C</code>-<code>$18</code> of the 27-byte screen record. Two more of its fields are
spoken for now &mdash; bytes 8 and 11 &mdash; but the middle of it is still undecoded.</li>
<li>Which of the two counters in the corner is which. <code>$3E</code> is lives, and is what the
password carries; <code>$3D</code> drives the two-tile-tall icon above it and has no name yet.</li>
</ul>""")


# ---------------------------------------------------------------------------- json

def render_json(rm: RomMap) -> str:
    doc = {
        "$schema": "https://github.com/Saph32/sjmre/rom.schema.json",
        "rom": rm.meta,
        "coverage": {
            "total": rm.meta["size"], "documented": rm.covered,
            "undocumented": rm.meta["size"] - rm.covered,
            "fraction": round(rm.covered / rm.meta["size"], 6),
        },
        "symbols": rm.symbols,
        "regions": [{k: v for k, v in r.items() if k != "source"} for r in rm.regions],
        "gaps": rm.gaps,
    }
    return json.dumps(doc, indent=2) + "\n"


# Item ids grouped by what a reader wants to pick out at a glance. Everything not listed
# draws in the "other pickup" colour rather than being hidden, so no placement is silently
# dropped from a map.
MAP_MARKERS = {
    0x0F: ("#f59e0b", "orange crystal"), 0x10: ("#3b82f6", "blue crystal"),
    0x13: ("#facc15", "warpship piece"),
    0x11: ("#a855f7", "wormhole"), 0x12: ("#a855f7", "wormhole"),
    0x1A: ("#a855f7", "wormhole"), 0x1B: ("#a855f7", "wormhole"),
    0x14: ("#a855f7", "wormhole"),   # shares sprite $52 with $12, the large wormhole
    0x15: ("#e5e7eb", "mothership"), 0x16: ("#e5e7eb", "mothership"),
    0x18: ("#e5e7eb", "mothership"),
    0x0A: ("#22c55e", "fuel"), 0x0B: ("#22c55e", "fuel"),
    0x01: ("#ef4444", "extra life"),
}
MAP_OTHER = ("#94a3b8", "other pickup")


def _layout_delta(rm: RomMap, nfo: dict) -> str:
    """The three layout blocks that are not exactly (w+1)(h+1) bytes say so on their own page."""
    for r in rm.regions:
        if r.get("bank") == 3 and r.get("cpu_addr") == nfo["layout"] and r.get("kind") == "level":
            d = r["size"] - nfo["layout_bytes"]
            if d > 0:
                return "the block holds %d, so %d bytes are over and unexplained" % (r["size"], d)
            if d < 0:
                return ("the block holds only %d, so its last row is read out of the block that "
                        "follows" % r["size"])
    return ""


def _attr_note(rm: RomMap, nfo: dict) -> str:
    """Six of the twenty attribute blocks are short at the bottom. Say so on the page rather
    than let a reader assume the colours below that point are the ROM's."""
    for r in rm.regions:
        if r.get("bank") == 0 and r.get("cpu_addr") == nfo["attr"]:
            short = nfo["attr_bytes"] - r["size"]
            if short > 0:
                missed = nfo["rows"] - (r["size"] // nfo["cols"]) * 4
                return (" <b class='warn'>the block holds %d, so the bottom %d cell rows have no "
                        "attribute data and are drawn with what follows it</b>"
                        % (r["size"], missed))
    return ""


def _map_figure(pm, screen: int, tag: str) -> tuple:
    """The zoom controls, the picture and its key for one screen. Returns the HTML and the
    screen's own dimensions and items, because the caller wants them for the table too."""
    nfo = pm.info(screen)
    width, height, rows = pm.pixels(screen)
    palette = [tuple(int(NES_RGB[c & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
               for c in nfo["palette"]]
    items = pm.items(screen)
    for it in items:
        it["oob"] = it["x"] >= width or it["y"] >= height

    marks, seen = [], {}
    for it in items:
        colour, label = MAP_MARKERS.get(it["id"], MAP_OTHER)
        if it["oob"]:
            continue          # there is no terrain under it; it goes in the table instead
        seen[label] = colour
        marks.append(
            "<i class='mk' style='left:%.4f%%;top:%.4f%%;background:%s' "
            "title='#%d $%02X %s at (%d, %d) - $%04X'></i>"
            % (100 * it["x"] / width, 100 * it["y"] / height, colour,
               it["index"], it["id"], h(it["name"]), it["x"], it["y"], it["addr"]))
    marks.append("<i class='mk pod' style='left:%.4f%%;top:%.4f%%' title='pod start (%d, %d)'></i>"
                 % (100 * nfo["pod_x"] / width, 100 * nfo["pod_y"] / height,
                    nfo["pod_x"], nfo["pod_y"]))
    key = "".join("<span><i style='background:%s'></i>%s</span>" % (c, h(l))
                  for l, c in sorted(seen.items()))
    key += ("<span><i class='mk pod' style='position:static;margin:0;width:11px;height:11px'>"
            "</i>pod start</span>")

    figure = """<div class='mapunit'>
<div class='mapzoom'>
  <span style='color:var(--dim);font-size:.85rem'>Zoom</span>
  <button data-z='1'>1:1</button>
  <button data-z='0.5'>1:2</button>
  <button data-z='0.25'>1:4</button>
  <button data-z='fit' aria-pressed='true'>Fit width</button>
  <span style='color:var(--dim);font-size:.85rem'>&mdash; drag the panel's bottom edge to
  resize it</span>
</div>
<div class='mapbox'><div class='inner'><img class='mapimg' alt='%s' width='%d' height='%d'
 src='%s'>%s</div></div>
<div class='key'>%s</div></div>""" % (h(tag), width, height,
                                      indexed_png_uri(rows, palette), "".join(marks), key)
    return figure, nfo, width, height, items


def _placements(items: list, width: int, height: int) -> str:
    out = []
    for it in items:
        colour, _ = MAP_MARKERS.get(it["id"], MAP_OTHER)
        note = ""
        if it["oob"]:
            beyond = []
            if it["x"] >= width:
                beyond.append("%d past the right edge" % (it["x"] - width + 1))
            if it["y"] >= height:
                beyond.append("%d past the bottom" % (it["y"] - height + 1))
            note = "<b class='warn'>off the map</b>, %s" % " and ".join(beyond)
        out.append(
            "<tr class='%s'><td class='n'>%d</td><td class='n'>$%04X</td>"
            "<td class='n'>%d</td><td class='n'>%d</td><td class='n'>$%02X</td>"
            "<td class='dot'><i style='background:%s'></i></td><td>%s</td><td>%s</td></tr>"
            % ("oob" if it["oob"] else "", it["index"], it["addr"], it["x"], it["y"],
               it["id"], colour, h(it["name"]), note))
    return ("<table class='placements'><thead><tr><th>#</th><th>Record</th><th>X</th><th>Y</th>"
            "<th>ID</th><th></th><th>Item</th><th></th></tr></thead><tbody>%s</tbody></table>"
            % "".join(out))


def _oob_callout(items: list, width: int, height: int) -> str:
    oob = [it for it in items if it["oob"]]
    if not oob:
        return ""
    which = "; ".join("#%d, a %s at (%s, %s)"
                      % (it["index"], h(it["name"]), "{:,}".format(it["x"]),
                         "{:,}".format(it["y"])) for it in oob)
    return (
        "<div class='callout'><b>%d placement%s here %s outside the map.</b> %s. The layout "
        "is %s by %s pixels, so there is no terrain under %s at all. Nothing clamps an "
        "object's position &mdash; only the camera is clamped, by bank 6 $8938 &mdash; so the "
        "bytes are reachable by flying past the edge, and bank 3's layout fetch at $828F is "
        "<code>LDA ($0A),Y</code> with no bound on the column index, so out there it reads the "
        "next row's cells rather than failing. Three of the ROM's 451 placements are like this "
        "and two of them are on planet 2; the project owner reports that entering the wormhole "
        "among them breaks the game. What the game actually does out there has not been traced, "
        "so this is a lead rather than a finding. %s not marked on the map above.</div>"
        % (len(oob), "" if len(oob) == 1 else "s", "is" if len(oob) == 1 else "are", which,
           "{:,}".format(width), "{:,}".format(height),
           "it" if len(oob) == 1 else "them",
           "It is" if len(oob) == 1 else "They are"))


def _sources(rm: RomMap, pm, nfo: dict) -> str:
    """Where every part of one picture came from, so the page is checkable rather than pretty."""
    delta = _layout_delta(rm, nfo)
    layout_note = (" <b class='warn'>%s</b>" % h(delta)) if delta else ""
    rows = [
        ("Screen record", "bank 2 $%04X" % nfo["record_addr"], "27 bytes"),
        ("Layout", "bank 3 $%04X" % nfo["layout"],
         "%d x %d cells, %d bytes%s" % (nfo["cols"], nfo["rows"], nfo["layout_bytes"], layout_note)),
        ("Chunks", "bank 3 $C1FA", "64 bytes each, 8 x 8 metatiles of 16 x 16 pixels"),
        ("Metatile set", "bank 3 $%04X" % nfo["metatile_addr"],
         "index %d in the table at $8594, which is not in address order" % nfo["metatile_set"]),
        ("Tiles", "bank 2 $%04X" % nfo["chr_src"], "RLE, to PPU $1000"),
        ("More tiles", "bank 2 $F159", "to PPU $1CC0"),
        ("Attributes", "bank 0 $%04X" % nfo["attr"],
         "2 bits per cell, %d bytes needed%s" % (nfo["attr_bytes"], _attr_note(rm, nfo))),
        ("Items", "bank 2 $%04X" % nfo["item_list"], "%d records of 5 bytes" % nfo["items"]),
    ]
    if nfo["chr_extra"]:
        rows.insert(6, ("Screen-specific tiles", "bank 2", nfo["chr_extra"]))
    return ("<table><thead><tr><th>Part</th><th>Address</th><th>Shape</th></tr></thead>"
            "<tbody>%s</tbody></table>"
            % "".join("<tr><td>%s</td><td class='n'>%s</td><td>%s</td></tr>" % (h(w), v, d)
                      for w, v, d in rows))


def build_map(rm: RomMap, pm, a: Approach, planet: int) -> str:
    """One planet's whole surface and its warpship-piece cave, composed from the ROM."""
    screen = planet - 1
    cave = screen + 13          # bank 0 $9E26: a planet warps to its own cave at +13
    st = a.stats(screen)          # stats() is indexed by screen, not by planet number
    name = st["name"].partition(" ")[2]

    fig, nfo, width, height, items = _map_figure(pm, screen, "the surface of planet %d" % planet)
    cfig, cnfo, cw, ch, citems = _map_figure(pm, cave, "planet %d's warpship-piece cave" % planet)

    swatches = ""
    for i in range(4):
        swatches += "".join(
            "<i style='background:#%s' title='$%02X'></i>" % (NES_RGB[c & 0x3F], c)
            for c in nfo["palette"][i * 4:i * 4 + 4]) + "<b></b>"

    piece = next((i for i in citems if i["id"] == 0x13), None)
    holes = [i for i in citems if i["id"] in (0x11, 0x12)]
    cave_line = ""
    if piece:
        cave_line = ("The piece is at (%s, %s), record <code>$%04X</code>. "
                     % ("{:,}".format(piece["x"]), "{:,}".format(piece["y"]), piece["addr"]))
    cave_line += "%s wormhole%s: %s." % (
        {1: "One", 2: "Two", 3: "Three"}.get(len(holes), str(len(holes))),
        "" if len(holes) == 1 else "s",
        "; ".join("$%02X, %s, at (%s, %s)"
                  % (w["id"], h(w["name"]), "{:,}".format(w["x"]), "{:,}".format(w["y"]))
                  for w in holes))

    others = "".join(
        "<a class='card' href='map%d.html'><b>Planet %d</b><span class='m'>%s</span></a>"
        % (p, p, h(a.stats(p - 1)["name"].partition(" ")[2]))
        for p in range(1, 14) if p != planet)

    body = """
<h1>Planet %d &mdash; %s</h1>
<p class='lede'>%s &middot; gravity %d &middot; diameter %d &middot; %s &times; %s pixels, which
is %d by %d cells of 128. Every pixel below is composed at build time out of the ROM by the same
four lookups the PPU makes &mdash; layout, chunk, metatile, tile &mdash; with the palette this
screen's own record carries. Nothing is drawn by hand and no picture is stored.</p>
%s
<h2>Where this picture comes from</h2>
%s
<h2>Palette</h2>
<p>Background palettes 0 and 1 are the fixed palette set <code>$0B</code> and are the same on
every planet. Palettes 2 and 3 are bytes <code>$0C</code>&ndash;<code>$11</code> of this screen's
own record, and the attribute map picks between all four one cell at a time.</p>
<span class='pal'>%s</span>

<h2>Items</h2>
<p>%s five-byte records at bank 2 <code>$%04X</code>, the count coming from byte
<code>$18</code> of the screen record: X and Y as 16-bit little-endian words in world pixels,
then a one-byte item id. The names are from SJ-rando except the ones this project has confirmed
on its own &mdash; see GAME.md section 3 for which is which.</p>
%s
%s

<h2>The warpship-piece cave</h2>
<p>A planet's piece of the Golden Warpship is not on the planet. It is on <b>screen %d</b>, a
separate area with its own record, its own dimensions and its own three-item list, and bank 0's
warp handler at <code>$9DF7</code> is what pairs them: from a screen below 13 it adds 13. So this
is planet %d's cave, %s &times; %s pixels, and you reach it through the large wormhole on the
surface above. %s</p>
%s
%s
<h3>Where the cave comes from</h3>
%s

<h2>The other twelve</h2>
<div class='cards'>%s</div>

<p style='margin-top:2rem'><a href='planets.html'>&larr; Back to the planets</a></p>
<script>
(function () {
  document.querySelectorAll('.mapunit').forEach(function (unit) {
    var img = unit.querySelector('.mapimg'), box = unit.querySelector('.mapbox');
    var w = img.width, btns = unit.querySelectorAll('.mapzoom button');
    function zoom(z) {
      // Fit never magnifies: a 256-wide cave shown at 3x is not more informative, just bigger.
      var px = z === 'fit' ? Math.min(box.clientWidth - 2, w) : w * parseFloat(z);
      img.style.width = px + 'px';
      img.style.height = 'auto';
    }
    btns.forEach(function (b) {
      b.addEventListener('click', function () {
        btns.forEach(function (o) { o.setAttribute('aria-pressed', o === b ? 'true' : 'false'); });
        zoom(b.dataset.z);
      });
    });
    zoom('fit');
    addEventListener('resize', function () {
      var on = unit.querySelector('.mapzoom button[aria-pressed=true]');
      if (on && on.dataset.z === 'fit') { zoom('fit'); }
    });
  });
})();
</script>""" % (planet, h(name), h(st["system"]), st["gravity"], st["diameter"],
                "{:,}".format(width), "{:,}".format(height), nfo["cols"], nfo["rows"],
                fig, _sources(rm, pm, nfo), swatches,
                "{:,}".format(nfo["items"]), nfo["item_list"],
                _oob_callout(items, width, height), _placements(items, width, height),
                cave, planet, "{:,}".format(cw), "{:,}".format(ch), cave_line,
                cfig, _placements(citems, cw, ch), _sources(rm, pm, cnfo),
                others)
    return page("Planet %d map - Solar Jetman ROM map" % planet, "planets.html", body)


WARP_ZONES = (27, 28)          # screens $1B and $1C, the two hub rooms
TWO_KEY_TABLE = 0x9DBA         # bank 0, three 7-entry arrays: $DB, screen, new screen


def _two_key_rows(rm: RomMap) -> list:
    """Bank 0 $9DD5 walks three arrays at $9DBA matching two keys at once - $DB against the
    first and the screen selector $3B against the second - and returns the third. It stops on
    the negative byte at $9DC1, which fixes the count at seven."""
    b0 = rm.rom[rm.meta["banks"][0]["offset"]:][:0x8000]
    at = TWO_KEY_TABLE - 0x8000
    keys = b0[at:at + 7]
    screens = b0[at + 8:at + 15]
    results = b0[at + 15:at + 22]
    return list(zip(keys, screens, results))


SCREEN_HANDLERS = 0xA81A       # bank 0, 42 split pointers, the per-screen tick


def _screen_handlers(rm: RomMap) -> list:
    b0 = rm.rom[rm.meta["banks"][0]["offset"]:][:0x8000]
    at = SCREEN_HANDLERS - 0x8000
    return [b0[at + i] | (b0[at + 42 + i] << 8) for i in range(42)]


def _secret_warps(rm: RomMap, pm, a: Approach) -> str:
    """The hard-coded warps: what the per-screen handler at $A81A does for each screen."""
    handlers = _screen_handlers(rm)
    b0 = rm.rom[rm.meta["banks"][0]["offset"]:][:0x8000]
    # A handler that is a bare RTS does nothing. Saying which are bare is a fact about bytes.
    rows = []
    for sc in range(13):
        addr = handlers[sc]
        bare = b0[addr - 0x8000] == 0x60
        what = {
            0: "counts to $5E = 5, then zeroes $0460 &mdash; a timed despawn",
            1: "counts to $5E = 2, then zeroes persist slot 1, which is this screen's "
               "<code>$1A</code> warp",
            2: "position box, and four objects of type $AA &rarr; warp zone 1",
            3: "counts to $5E = 5, then zeroes $04A6 &mdash; a timed despawn",
            5: "position box &rarr; warp zone 2",
            6: "sets $0595 from the pod's height",
            11: "sets $0595 and cycles the palette with height",
        }.get(sc, "nothing &mdash; a bare <code>RTS</code>" if bare else "palette work only")
        rows.append("<tr%s><td class='n'>%d</td><td>%s</td><td class='n'>$%04X</td><td>%s</td></tr>"
                    % (" class='oob'" if sc in (0, 1, 2, 3, 5) else "", sc + 1,
                       h(a.stats(sc)["name"].partition(" ")[2]), addr, what))
    table = "".join(rows)

    # Where the $1B objects are, straight out of the item lists.
    cyber = []
    for sc in range(13):
        for it in pm.items(sc):
            if it["id"] == 0x1B:
                nfo = pm.info(sc)
                cyber.append(
                    "<tr><td class='n'>%d</td><td>%s</td><td class='n'>#%d</td>"
                    "<td class='n'>$%04X</td><td class='n'>%d, %d</td><td>%s</td></tr>"
                    % (sc + 1, h(a.stats(sc)["name"].partition(" ")[2]), it["index"],
                       it["addr"], it["x"], it["y"],
                       ("at the very top of the map" if it["y"] < 64 else
                        "near the top" if it["y"] < 256 else "mid-map")
                       + (" &mdash; <b>$A365 sends this one to screen 12, planet 13</b>"
                          if sc == 7 else
                          " &mdash; <a href='minigame.html'>the bonus minigame</a>")))

    return """
<h2>The secret warps</h2>
<p>Five of the thirteen planets run a handler that does something beyond palette work, and two of
the five can move you somewhere no item list mentions.
Bank 0 keeps a <b>42-entry per-screen jump table at <code>$A81A</code></b>, the largest in the ROM,
indexed by the screen selector <code>$3B</code> and entered from <code>$A817</code>; it is called
once a frame. All thirteen caves share one handler, both warp zones share another and all thirteen
cyberzones a third, which is the 13 + 13 + 1 + 2 + 13 grouping again. The planets are where the
interesting ones are:</p>
<table><thead><tr><th>Planet</th><th></th><th>Handler</th><th>What it does</th></tr></thead>
<tbody>%s</tbody></table>

<h3>Two of them are a place, not an object</h3>
<p>Planet 3's handler at <code>$A9D3</code> and planet 6's at <code>$AA1F</code> are the same
idea: they compare the pod's own position against a fixed box a few pixels across and, if it is
inside, set <code>$DB</code> and trigger the warp. Nothing is drawn there and nothing is in the
item list &mdash; the warp <i>is</i> the coordinate.</p>
<ul>
<li><b>Planet 3</b>, <code>$A9D3</code>: X in <b>1536&ndash;1543</b> and Y in <b>864&ndash;871</b>,
an eight-pixel square. It then counts object slots <code>$17</code>&ndash;<code>$1E</code> whose
type is <code>$AA</code> and needs <b>at least four</b> of them present. Only then does it load
<code>#$1B</code> &mdash; 27, <b>warp zone 1</b>.</li>
<li><b>Planet 6</b>, <code>$AA1F</code>: X in <b>2876&ndash;2883</b> and Y in
<b>3436&ndash;3451</b>, and it loads <code>#$1C</code> &mdash; 28, <b>warp zone 2</b>. No object
count on this one.</li>
</ul>
<p>Both go through <code>$AA0B</code>, which first reads the pod's own object type through the
flag table at <code>$BE0E</code> and does nothing if that entry is zero. Neither destination has a
row in the two-key table, so both fall through <code>$9DEE</code> to <q>use <code>$DB</code> as
the screen</q>, which is how <code>$1B</code> and <code>$1C</code> become screens 27 and 28.</p>

<h3>Three of them despawn on a timer</h3>
<p><code>$5E</code> is the high byte of the frame counter: <code>$8182</code> increments
<code>$5D</code> every frame and carries into <code>$5E</code>, and both are zeroed when a screen
is set up. So one tick of <code>$5E</code> is 256 frames, about <b>4.3 seconds</b>.</p>
<ul>
<li><b>Planet 1</b>, <code>$A943</code>: at <code>$5E</code> = 5 &mdash; about <b>21 seconds</b>
into the screen &mdash; it writes zero to <code>$0460</code>, the head of the persistent enemy
array.</li>
<li><b>Planet 4</b>, <code>$A976</code>: the same, at the same 21 seconds, to
<code>$04A6</code>.</li>
<li><b>Planet 2</b>, <code>$AA59</code>: at <code>$5E</code> = 2 &mdash; about <b>8.5 seconds</b>
&mdash; it writes zero to <code>persistObjectId[1]</code>, and item 1 of planet 2's list is the
<code>$1A</code> warp to the middle section. So that wormhole is on a timer, and this is the only
place in the ROM that touches a placed item's id after loading.</li>
</ul>

<div class='callout' style='border-left-color:var(--accent)'><b>This resolves the two rows that
did not fit.</b> The two-key table's leftovers are <code>$DB</code> = 5 from screen 0 and
<code>$DB</code> = <code>$15</code> from screen 3 &mdash; <b>planets 1 and 4</b>, which are
exactly the two screens with a timed despawn and no other business. Their <code>$DB</code> values
match no entry in either screen's item list, and they do not have to: an object spawned at runtime
carries its own index in <code>$0393</code>, and <code>$A395</code> copies that into
<code>$DB</code> whatever it is. So those two rows are warps from objects that are not placements
at all. <b>Reported by the project owner:</b> planet 1's appears only after a certain enemy is
defeated and goes away again if you leave it. The ROM half of that &mdash; a timed despawn on
exactly that screen, and a warp row keyed to an index its list does not contain &mdash; agrees;
the enemy, and which object carries index 5, have not been traced.</div>

<div class='callout'><b>One report this project cannot yet match to bytes.</b> The owner's note
says planet 1's warp leads to <b>planet 7</b>. The table's result byte is <b>7</b>, and screen 7
is planet <b>8</b>, SHISHKEBAB, under the screen-to-planet mapping this project confirmed three
ways. One of the two is off by one and nothing here settles which; a save state taken after
using it would, in one line.</div>

<div class='callout' style='border-left-color:var(--accent)'><b>CORRECTION: where
<code>$1B</code> leads is traced now, and it leads two different places.</b> This page said for a
long time that it had never been traced and that the <q>cyberzone warp</q> name came from
SJ-rando rather than from this project. The handler is bank 0 <code>$A361</code>:
<code>CMP #$1B / BNE</code>, then <code>LDA $3B / CMP #$07 / BNE</code>. On <b>screen 7</b> it
saves 7 into <code>$3C</code>, writes <code>$0C</code> into <code>currentMapId</code> and jumps
to <code>$9E34</code> &mdash; so the owner's report of a secret wormhole at the top of planet 8
leading to <b>planet 13</b> is exactly right, and it is a hard-coded warp after all, just not one
of the two-key table's. On the other three, <code>$A37A</code> sets the mode byte to 7 and the
game enters <a href='minigame.html'>the bonus minigame</a>, which is a vertical scroller and not
a room at all. Those three screens are 0, 4 and 8, which is byte for byte the table at bank 7
<code>$80F8</code> that the minigame indexes by. So the <q>cyberzone warp</q> label is wrong for
planet 8's, and for the other three it names the wrong bonus area.</div>

<h3>Where the <code>$1B</code> objects are</h3>
<p>Four planets carry one, and two of the four sit within 50 pixels of the top edge of a map
thousands of pixels tall &mdash; which is what <q>secret</q> looks like in a list of
coordinates.</p>
<table><thead><tr><th>Planet</th><th></th><th>Item</th><th>Record</th><th>X, Y</th>
<th>Where</th></tr></thead><tbody>%s</tbody></table>
""" % (table, "".join(cyber))


def build_warpzones(rm: RomMap, pm, a: Approach) -> str:
    """The two hub rooms, and the table that says where each of their exits goes."""
    rows = _two_key_rows(rm)

    def planet_of(screen: int) -> str:
        if screen < 13:
            return "planet %d, %s" % (screen + 1, a.stats(screen)["name"].partition(" ")[2])
        return "screen %d" % screen

    sections = []
    for n, screen in enumerate(WARP_ZONES, start=1):
        fig, nfo, w, hgt, items = _map_figure(pm, screen, "warp zone %d" % n)
        dests = [r for r in rows if r[1] == screen]
        body = []
        for it in items:
            colour, _ = MAP_MARKERS.get(it["id"], MAP_OTHER)
            match = [r for r in dests if r[0] == it["index"]]
            where = ("&rarr; screen %d, %s" % (match[0][2], h(planet_of(match[0][2])))
                     if match else "<span style='color:var(--dim)'>no row matches</span>")
            body.append(
                "<tr><td class='n'>%d</td><td class='n'>$%04X</td><td class='n'>%d</td>"
                "<td class='n'>%d</td><td class='n'>$%02X</td><td class='dot'>"
                "<i style='background:%s'></i></td><td>%s</td><td>%s</td></tr>"
                % (it["index"], it["addr"], it["x"], it["y"], it["id"], colour,
                   h(it["name"]), where))
        sections.append("""
<h2>Warp zone %d &mdash; screen %d</h2>
<p>%s &times; %s pixels, %d by %d cells. Its whole item list is <b>%d</b> records and every one
of them is id <code>$14</code>, which occurs nowhere else in the ROM. Bank 0's two-key lookup
has <b>exactly %d rows</b> for this screen.</p>
%s
<table class='placements'><thead><tr><th>#</th><th>Record</th><th>X</th><th>Y</th><th>ID</th>
<th></th><th>Object</th><th>Leads to</th></tr></thead><tbody>%s</tbody></table>
<h3>Where this picture comes from</h3>
%s""" % (n, screen, "{:,}".format(w), "{:,}".format(hgt), nfo["cols"], nfo["rows"],
         nfo["items"], len(dests), fig, "".join(body), _sources(rm, pm, nfo)))

    table = "".join(
        "<tr><td class='n'>$%02X</td><td class='n'>%d</td><td class='n'>%d</td><td>%s</td></tr>"
        % (k, sc, res, h(planet_of(res))) for k, sc, res in rows)

    body = """
<h1>Warps</h1>
<p class='lede'>Two rooms that are neither a planet nor a cave. Each holds nothing but exits, and
each exit drops you somewhere further along than you could otherwise have reached &mdash; which
is what makes them worth a page: the destinations are in a table, and the table is small enough
to print whole.</p>

<h2>What decides where an exit goes</h2>
<p>Bank 0 <code>$9DD5</code> is one of only two searches in this ROM &mdash; everything else
indexes a table directly. It walks three seven-entry arrays at <code>$9DBA</code> matching two
keys at once: <code>$DB</code> against the first and the screen selector <code>$3B</code> against
the second, returning the third array's entry as the new screen. It stops on the negative byte at
<code>$9DC1</code>, which is what fixes the count at seven. If nothing matches, <code>$9DEE</code>
falls back to using <code>$DB</code> itself.</p>
<table><thead><tr><th><code>$DB</code></th><th>From screen</th><th>New screen</th>
<th>Which is</th></tr></thead><tbody>%s</tbody></table>
<p>Five of the seven rows are the two rooms below, and the count is the argument: screen 27 has
three <code>$14</code> objects and three rows, screen 28 has two and two. <code>$DB</code> is set
from the object you touched, at bank 0 <code>$A395</code>, so exit <i>n</i> leading to the screen
in row <i>n</i> is the reading that fits.</p>
<div class='callout'><b>The last two rows do not fit that reading.</b> <code>$DB</code> = 5 from
screen 0 and <code>$DB</code> = <code>$15</code> from screen 3 have no matching object: screen 0's
item 5 is a <code>$12</code>, and <code>$A391</code> branches away before <code>$DB</code> is set
for a <code>$12</code>; screen 3's list has 21 records, so index <code>$15</code> is one past its
end. So <code>$DB</code> is not always an object index, and what sets it on those two paths has
not been traced. Recorded as a lead, not smoothed over.</div>
%s
%s

%s
<h2>The screen next door</h2>
<p>Screen 26 is the third of the three that are neither planet nor cave, and it is the odd one:
7,168 &times; 1,536 pixels, the widest area in the game, reusing screen 25's three-item list.
Bank 0 <code>$9DF7</code>'s arithmetic does not reach it &mdash; the cave branch would send it to
a screen 42 that does not exist &mdash; and no path into it has been found. It is not drawn here
because nothing yet says it is a warp zone.</p>

<p style='margin-top:2rem'><a href='planets.html'>&larr; Back to the planets</a></p>
<script>
(function () {
  document.querySelectorAll('.mapunit').forEach(function (unit) {
    var img = unit.querySelector('.mapimg'), box = unit.querySelector('.mapbox');
    var w = img.width, btns = unit.querySelectorAll('.mapzoom button');
    function zoom(z) {
      var px = z === 'fit' ? Math.min(box.clientWidth - 2, w) : w * parseFloat(z);
      img.style.width = px + 'px';
      img.style.height = 'auto';
    }
    btns.forEach(function (b) {
      b.addEventListener('click', function () {
        btns.forEach(function (o) { o.setAttribute('aria-pressed', o === b ? 'true' : 'false'); });
        zoom(b.dataset.z);
      });
    });
    zoom('fit');
    addEventListener('resize', function () {
      var on = unit.querySelector('.mapzoom button[aria-pressed=true]');
      if (on && on.dataset.z === 'fit') { zoom('fit'); }
    });
  });
})();
</script>""" % (table, sections[0], sections[1], _secret_warps(rm, pm, a))
    return page("Warps - Solar Jetman ROM map", "planets.html", body)


CYBERZONES = tuple(range(29, 42))     # screens $1D-$29, one per planet


def _thumb(rows: list, palette: list, factor: int) -> list:
    """Box-average a map down for a thumbnail.

    Not the browser's job. `image-rendering: pixelated` point-samples, which throws away
    fifteen pixels in sixteen and turns tile texture into noise - a mistake already made once
    on this project's planet renders. So the averaging happens here where the pixels are, and
    the result is RGB rather than indexed, because an average is not a palette entry.
    """
    rgb = [tuple(int(NES_RGB[c & 0x3F][k:k + 2], 16) for k in (0, 2, 4)) for c in palette]
    out = []
    n = factor * factor
    for y in range(0, len(rows) - factor + 1, factor):
        band = rows[y:y + factor]
        line = []
        for x in range(0, len(rows[0]) - factor + 1, factor):
            r = g = b = 0
            for row in band:
                for px in row[x:x + factor]:
                    c = rgb[px]
                    r += c[0]
                    g += c[1]
                    b += c[2]
            line.append((r // n, g // n, b // n))
        out.append(line)
    return out


def build_cyberzones(rm: RomMap, pm, a: Approach) -> str:
    """The thirteen cyberzones, which are one room in thirteen colour schemes."""
    first = CYBERZONES[0]
    fig, nfo, w, hgt, items = _map_figure(pm, first, "a cyberzone")
    _, _, rows = pm.pixels(first)

    # The records differ in exactly six bytes, and they are the palette. Say which, from the
    # bytes, rather than asserting it.
    recs = [bytes(pm.record(sc)) for sc in CYBERZONES]
    differ = [i for i in range(27) if len({r[i] for r in recs}) > 1]
    same = all(pm.info(sc)["layout"] == nfo["layout"]
               and pm.info(sc)["item_list"] == nfo["item_list"]
               and pm.info(sc)["attr"] == nfo["attr"] for sc in CYBERZONES)

    gallery = []
    for n, sc in enumerate(CYBERZONES, start=1):
        swatch = "".join("<i style='background:#%s' title='$%02X'></i>"
                         % (NES_RGB[c & 0x3F], c) for c in pm.palette(sc)[8:])
        gallery.append(
            "<figure><img class='thumb' alt='cyberzone %d' src='%s'>"
            "<figcaption><b>Cyberzone %d</b><br>planet %d, %s<br>"
            "<span class='m'>screen %d &middot; record $%04X</span><br>"
            "<span class='pal' style='margin:.3rem 0 0;justify-content:center'>%s</span>"
            "</figcaption></figure>"
            % (n, rgb_png_uri(_thumb(rows, pm.palette(sc), 4), 1), n, n,
               h(a.stats(n - 1)["name"].partition(" ")[2]), sc,
               pm.info(sc)["record_addr"], swatch))

    body = """
<h1>The thirteen cyberzones</h1>
<p class='lede'>One per planet, reached from that planet's warpship-piece cave: bank 0's warp
handler at <code>$9DF7</code> adds 16 to a cave's screen number, so cave 13 leads to screen 29 and
cave 25 to screen 41. Ten blue crystals, a timer, and a bonus for taking all ten.</p>

<div class='callout' style='border-left-color:var(--accent)'><b>They are the same room thirteen
times.</b> All thirteen screen records point at the same layout <code>$%04X</code>, the same item
list <code>$%04X</code> and the same attribute block <code>$%04X</code>, and comparing the records
byte by byte, the only ones that differ are <b>%s</b> &mdash; which is exactly the range this
project decoded as the screen's two background palettes. So the thirteen differ in colour and in
nothing else, and that is a second, independent confirmation of what bytes
<code>$0C</code>&ndash;<code>$11</code> are for: they are the only thing thirteen otherwise
identical rooms need to vary.</div>

<h2>The room</h2>
%s
<p>%s five-byte records at bank 2 <code>$%04X</code>, and every one of them is id
<code>$10</code>, the blue crystal. The count comes from byte <code>$18</code> of the record.</p>
%s
<div class='callout'><b>Twelve more records follow the ten, and nothing reads them.</b> The list
runs to <code>$A0D9</code>, which is 110 bytes rather than the 50 the count asks for, and records
10 to 21 at <code>$A09E</code> are byte-identical copies of record 0 &mdash; X = 320, Y = 192,
id <code>$10</code>. Filler. It is the reason this project's "340 item placements" was corrected
to 328: the lists tile their range exactly, and filler tiles just as well as data.</div>

<h2>Thirteen colour schemes</h2>
<p>Every picture below is the same layout, the same chunks and the same tiles, drawn with the
palette from its own screen record. The swatches under each are that record's bytes
<code>$0C</code>&ndash;<code>$11</code>, background palettes 2 and 3.</p>
<div class='frames'>%s</div>

<h2>Where this picture comes from</h2>
%s

<p style='margin-top:2rem'><a href='planets.html'>&larr; Back to the planets</a></p>
<script>
(function () {
  document.querySelectorAll('.mapunit').forEach(function (unit) {
    var img = unit.querySelector('.mapimg'), box = unit.querySelector('.mapbox');
    var w = img.width, btns = unit.querySelectorAll('.mapzoom button');
    function zoom(z) {
      var px = z === 'fit' ? Math.min(box.clientWidth - 2, w) : w * parseFloat(z);
      img.style.width = px + 'px';
      img.style.height = 'auto';
    }
    btns.forEach(function (b) {
      b.addEventListener('click', function () {
        btns.forEach(function (o) { o.setAttribute('aria-pressed', o === b ? 'true' : 'false'); });
        zoom(b.dataset.z);
      });
    });
    zoom('fit');
  });
})();
</script>""" % (nfo["layout"], nfo["item_list"], nfo["attr"],
                ", ".join("$%02X" % i for i in differ) if differ else "none",
                fig, "{:,}".format(nfo["items"]), nfo["item_list"],
                _placements(items, w, hgt), "".join(gallery), _sources(rm, pm, nfo))
    if not same:
        body = body.replace("point at the same layout", "do NOT all point at the same layout")
    return page("The thirteen cyberzones - Solar Jetman ROM map", "planets.html", body)


MINIGAME_CSS = """
.zones{display:flex;gap:1.1rem;flex-wrap:wrap;margin:1.2rem 0 1.6rem}
.zone{flex:0 0 auto}
.zone h3{margin:0 0 .35rem;font-size:.95rem}
.zone .strip{position:relative;width:256px;border:1px solid var(--line);border-radius:6px;
             overflow:hidden;background:#000}
.zrow{position:relative;height:32px;border-bottom:1px solid #ffffff10}
.zrow:last-child{border-bottom:0}
.zrow i{position:absolute;top:8px;left:2px;font-style:normal;font-size:9px;color:#ffffff45;
        font-variant-numeric:tabular-nums}
.zrow img{position:absolute;top:8px;width:16px;height:16px;image-rendering:pixelated}
.msprites{display:flex;gap:1.1rem;flex-wrap:wrap;margin:1rem 0 1.5rem}
.msprites figure{margin:0;text-align:center;background:var(--panel);border:1px solid var(--line);
                 border-radius:9px;padding:.7rem .9rem}
.msprites img{display:block;margin:0 auto .4rem;image-rendering:pixelated;background:#000;
              border-radius:4px}
.msprites figcaption{font-size:12px;color:var(--dim)}
.bgrows{display:flex;flex-direction:column;gap:4px;margin:1rem 0}
.bgrows img{image-rendering:pixelated;width:512px;height:32px;border:1px solid var(--line);
            border-radius:3px}
"""


def _nes(c: int) -> tuple[int, int, int]:
    return tuple(int(NES_RGB[c & 0x3F][k:k + 2], 16) for k in (0, 2, 4))


def _sprite_uri(mg, sid: int, palettes) -> str:
    """One metasprite as a transparent PNG, in the sprite palettes the zone's own setup loads."""
    w, hgt, _, _, rows = mg.cells(sid)
    out = []
    for row in rows:
        line = []
        for v in row:
            line.append(None if v % 4 == 0 else _nes(palettes[v // 4][v % 4]))
        out.append(line)
    return rgba_png_uri(out, 1)


def _bg_row_uri(mg, sheet: bytes, row: list[int], palette) -> str:
    """One 32-tile nametable row drawn against the background pattern table."""
    pix = [[(0, 0, 0)] * 256 for _ in range(8)]
    for col, tile in enumerate(row):
        o = tile * 16
        if o + 16 > len(sheet):
            continue
        for y in range(8):
            p0, p1 = sheet[o + y], sheet[o + 8 + y]
            for x in range(8):
                bit = 7 - x
                v = ((p0 >> bit) & 1) | (((p1 >> bit) & 1) << 1)
                pix[y][col * 8 + x] = _nes(0x0F if v == 0 else palette[v])
    return rgb_png_uri(pix, 1)


def build_minigame(rm: RomMap) -> str:
    """The vertical scroller behind a vanishing wormhole: three zones of thirty-two rows."""
    mg = Minigame(rm)
    ramp = mg.ramp()
    pals = mg.sprite_palettes()
    art = {sid: _sprite_uri(mg, sid, pals)
           for sid in (0x65,) + tuple(range(0xA1, 0xAB))}
    sheet = mg.bg_sheet()

    # The pod, rebuilt from the four OAM entries the hardware actually held in the savestate:
    # tiles $01 and $02 of the starting-Jetpod block, the right half mirrored. Drawn from the
    # ROM bytes; the *arrangement* is the savestate's, because the metasprite path that
    # produces it is not modelled here.
    pod_sheet = mg.sprite_sheet()
    pod_cells = [(0, 8, 0x02, 0x00), (8, 8, 0x02, 0x40), (0, 0, 0x01, 0x00), (8, 0, 0x01, 0x40)]
    pod_rows = [[None] * 16 for _ in range(16)]
    for dx, dy, tile, attr in pod_cells:
        o = tile * 16
        for y in range(8):
            p0, p1 = pod_sheet[o + y], pod_sheet[o + 8 + y]
            for x in range(8):
                v = ((p0 >> (7 - x)) & 1) | (((p1 >> (7 - x)) & 1) << 1)
                if v:
                    pod_rows[dy + y][dx + (7 - x if attr & 0x40 else x)] = _nes(pals[0][v])
    pod_uri = rgba_png_uri(pod_rows, 1)

    # The three zones, drawn as strips 256 pixels wide - the width of the playfield, which is
    # also the whole width of the world: every object's X high byte is written zero at $8139.
    strips = []
    for g, screen in enumerate(mg.screens):
        rows_html = []
        for r in mg.rows(g):
            rows_html.append(
                "<div class='zrow'><i>%d</i><img src='%s' alt='%s' title='row %d - %s at X=%d'"
                " style='left:%dpx'></div>"
                % (r["row"], art[r["sprite"]], h(r["name"]), r["row"], h(r["name"]), r["x"],
                   max(-4, min(240, r["x"] - 4))))
        c = mg.counts(g)
        swatch = "".join("<i style='background:#%s;width:14px;height:14px' title='$%02X'></i>"
                         % (NES_RGB[v & 0x3F], v) for v in mg.zone_palette(g))
        strips.append(
            "<div class='zone'><h3>Zone %d &mdash; planet %d, screen %d</h3>"
            "<div class='m' style='font-size:12px;margin-bottom:.4rem'>%d gems &middot; "
            "%d boulders &middot; %d mines &nbsp; <span class='pal' style='display:inline-flex;"
            "margin:0;vertical-align:middle'>%s</span></div>"
            "<div class='strip'>%s</div></div>"
            % (g + 1, screen + 1, screen, c[1], c[2], c[3], swatch, "".join(rows_html)))

    # Every zone holds ten gems, and nothing in the tables says so - it comes out of counting.
    gem_counts = [mg.counts(g)[1] for g in range(3)]
    spare_x, spare_type = mg.spare_entry()

    lanes = mg.lanes()
    lane_row = "".join("<td class='n'>%d</td>" % l["width"] for l in lanes)
    off_row = "".join("<td class='n'>%d</td>" % l["offset"] for l in lanes)
    bg_imgs = "".join(
        "<img src='%s' alt='background frame %d' title='frame %d'>"
        % (_bg_row_uri(mg, sheet, mg.bg_row(f), mg.zone_palette(0)), f, f) for f in range(4))
    bg_used = mg.bg_tiles_used()

    sprites_fig = (
        "<figure><img src='%s' alt='the pod' style='width:32px;height:32px'>"
        "<figcaption><b>the pod</b><br>tiles $01/$02</figcaption></figure>" % pod_uri
        + "".join(
            "<figure><img src='%s' alt='%s' style='width:%dpx;height:%dpx'>"
            "<figcaption><b>%s</b><br>sprite $%02X</figcaption></figure>"
            % (art[sid], h(label), mg.cells(sid)[0] * 2, mg.cells(sid)[1] * 2, h(label), sid)
            for sid, label in ((0x65, "gem"), (0xA1, "boulder"),
                               (0xA2, "boulder"), (0xA3, "boulder"), (0xA4, "boulder"),
                               (0xA5, "mine"), (0xA6, "mine"), (0xA7, "mine"), (0xA8, "mine"),
                               (0xA9, "mine"), (0xAA, "mine"))))

    body = """<style>%s</style>
<h1>The bonus minigame</h1>
<p class='lede'>A vertical scroller behind a vanishing wormhole: the pod is carried upward on a
fixed acceleration ramp and all you do is steer left and right, for thirty-four seconds, while gems
and hazards come down the screen. Every gem is worth 100 credits with a thousand more for taking
all ten. Three planets have one, and the whole of it &mdash; the layout, the length, the difficulty
curve &mdash; is five tables in bank 7 and a velocity ramp in bank 0.</p>

<div class='callout'><b>This is not the page called <i>cyberzones</i>.</b> That page documents
screens 29&ndash;41, the thirteen rooms of ten blue crystals reached from a warpship-piece cave,
and the ROM's own splash text &mdash; CYBERZONE / COLLECT 10 GEMS / BEFORE TIME CATCHES UP
&mdash; belongs to <i>those</i>: bank 0 <code>$C163</code> gates the splash on
<code>currentMapId</code> being <code>$0D</code> or more, and this minigame only ever runs on
screens 0, 4 and 8. The two are different pieces of the game that both pay out for ten gems, and
this project has no ROM evidence for what to call this one. It is filed here under a plain
description of what it does.</div>

<h2>How you get in</h2>
<p>Item id <code>$1B</code> is placed on four screens. Bank 0's item-touch handler at
<code>$A361</code> is <code>CMP #$1B / BNE</code>, and then it splits:</p>
<ul>
<li><b>Screen 7</b> &mdash; <code>CMP #$07 / BNE</code> takes the other arm: it saves 7 into
<code>$3C</code>, writes <code>$0C</code> into <code>currentMapId</code> and jumps to
<code>$9E34</code>. That is the secret wormhole at the top of planet 8, and it goes to
<b>screen 12, planet 13</b>. It never reaches this minigame.</li>
<li><b>Screens 0, 4 and 8</b> &mdash; <code>$A37A</code> marks the object consumed through
<code>$D395</code> and then <code>LDA #$07 / STA $3F</code>. Mode&nbsp;7 is the only thing that
byte can be set to that reaches <code>$CF20</code>.</li>
</ul>
<p><b>Those three screens are exactly the three bytes at bank 7 <code>$80F8</code></b> &mdash;
<code>00 04 08</code>, planets 1, 5 and 9 &mdash; which is the table the zone builder and the
spawner both index by. The two facts were derived from different code in different banks and
they agree with nothing left over: four <code>$1B</code> placements, one diverted before it can
set the mode, three zones.</p>
<div class='note'><b>Reported</b><p>The project owner reports reaching this from planet 1 and
planet 9 and supplied a savestate taken inside planet 1's. Planet 5's <code>$1B</code> is
record 2 of its item list and the ROM treats it exactly like the other two; whether it is easy
to find in play is not something the ROM can answer.</p></div>

<h2>The layout is two arrays of ninety-seven bytes</h2>
<p>Bank 7 <code>$8033</code> holds an X position per row and <code>$8094</code> a type, 1, 2 or
3. <code>$8112</code> walks <code>$80F8</code> for <code>currentMapId</code> and
<code>$811E</code> shifts the matched <i>position</i> left five times, so the index is
<b>zone&nbsp;&times;&nbsp;32&nbsp;+&nbsp;row</b> and the screen number never enters it. The row
is <code>(&minus;$4F)&nbsp;&gt;&gt;&nbsp;1</code>, the negated high byte of the scroll, so it
steps once every <b>512 pixels</b> of camera travel; <code>$810F</code> keeps the last row it
spawned in <code>$AA</code> and spawns only when that changes. <code>$812B</code> scans slots
<code>$0B</code>&ndash;<code>$0E</code> for a free one, so four objects live at a time &mdash; and
the scan has no not-found path: with all four occupied it falls out with X&nbsp;=&nbsp;<code>$0F</code>
and the new object is written there, into a slot the update loop at <code>$8163</code> never
visits, because that loop stops at <code>$0F</code> too. Whether the spacing ever allows five at
once is not established here.</p>
<p>Three zones of 32 rows is 96 and both arrays are 97 long. The 97th entry is
<code>$%02X</code> / type&nbsp;%d and nothing indexes it: the largest index the arithmetic can
produce is 2&nbsp;&times;&nbsp;32&nbsp;+&nbsp;31&nbsp;=&nbsp;95.</p>

<h2>The three zones</h2>
<p>Row 0 is at the top of each strip and is the first thing you meet. Each strip is 256 pixels
wide, which is the whole width of the world &mdash; <code>$8139</code> writes zero into the
object's X high byte, so there is no horizontal scrolling and no off-screen. The swatch beside
each is that zone's four background palette bytes from <code>$833A</code>, the only other thing
that differs between them.</p>
<div class='zones'>%s</div>
<p class='legend'><span style='--c:#%s'>gem &mdash; type 1, sprite $65</span>
<span style='--c:#%s'>boulder &mdash; type 2, sprite $A1</span>
<span style='--c:#%s'>mine &mdash; type 3, sprite $A5</span></p>

<div class='callout'><b>Every zone holds exactly ten gems.</b> %d, %d and %d. Nothing in these
tables records a count; it falls out of counting the type bytes, and it is the third independent
statement of ten in this part of the ROM &mdash; the other two being the payout at
<code>$9197</code>, which switches from 100 credits to 1,100 on the tenth, and the splash text
the sibling rooms use. The difficulty is carried in the other two types instead: zone 1 has
<b>no type 3 at all</b>, and zones 2 and 3 trade fifteen boulders for fifteen mines.</div>

<h2>What the three types do</h2>
<p>The collision at <code>$81AE</code> is a box: the object is hit when the player is within 12
pixels of it on both axes, and the player's sprite id being <code>$FF</code> skips the test
entirely. <code>$81EE</code> then branches on the type.</p>
<table><thead><tr><th>Type</th><th>Sprite</th><th>On contact</th></tr></thead><tbody>
<tr><td class='n'>1</td><td class='n'>$65</td><td><b>Collected.</b> <code>INC $67</code>, sound
request <code>$15</code>, and the object's type is cleared so it disappears. <code>$67</code> is
the gem counter this zone shares with the crystal rooms.</td></tr>
<tr><td class='n'>2</td><td class='n'>$A1&ndash;$A4</td><td><b>Knocked back.</b> Sets
<code>invulnFrames</code> to <code>$10</code> and the player's X velocity high byte to 3. The
object survives. <code>$8182</code> animates it through four sprite ids from bits 3&ndash;4 of
its own counter.</td></tr>
<tr><td class='n'>3</td><td class='n'>$A5&ndash;$AA</td><td><b>Fatal.</b> The player's type is
zeroed and its sprite id set to <code>$FF</code>; the object becomes type 4 with item id
<code>$0B</code>, which is the third of the three <code>$FF</code>-terminated lists at
<code>$8297</code> &mdash; a seven-frame explosion stepped every fourth frame by
<code>$826C</code>. <code>$818F</code> animates the live object through six sprite ids.</td></tr>
</tbody></table>
<div class='msprites'>%s</div>
<p>The ten hazard records name tiles <code>$80</code>&ndash;<code>$9B</code> and nothing else:
sixteen tiles for four 2&times;2 boulders and twelve for six 2&times;1 mines, which is
<b>exactly the 28 tiles</b> bank 7's <code>$82B1</code> copies from <code>$A88D</code> to CHR
<code>$0800</code>, with none missing and none spare. The gem's record names <code>$DB</code> and
<code>$DC</code>, which are tiles 10 and 11 of the thirteen-tile block at bank 1
<code>$E2A5</code> that <code>$98F1</code> puts at CHR <code>$0D10</code> &mdash; and
<code>$98F1</code> is bank 1 entry <code>$24</code>, one of the three far calls
<code>$CF20</code> makes on the way in. So every tile these sprites name is placed by a call this
page can name, which is what makes drawing them honest: see <a href='graphics.html'>the graphics
page</a> on why an absolute-tile record drawn against the wrong sheet still draws something.</p>

<h2>The run is a velocity ramp, and it is exactly as long as the table</h2>
<p><code>$CFC4</code>, the per-frame body, does nothing but this: add 4 to the player's Y velocity
each frame until its high byte reaches <code>$10</code>, then set bit 0 of <code>$0355</code> and
subtract 4 a frame until the velocity is zero, at which point it writes 1 to <code>$DB</code>,
sets the mode byte to 6 and leaves. <code>$8346</code> subtracts that velocity from the player's
Y every frame and puts <code>playerY &minus; $A0</code> in the scroll, so the pod sits 160 pixels
down the screen and the camera is the pod.</p>
<p>Integrate it. %d frames to the ceiling and %d back, at a top speed of %d pixels a frame:
<b>%s pixels</b> of travel. Thirty-two rows at 512 pixels a row is <b>%s</b>. The table length
and the acceleration constant were written by different hands for different reasons and they
come out equal, which is the strongest thing this page has to say about either. The run lasts
<b>%d frames</b>, about %.1f seconds.</p>
<p>Objects do not sit still in the world while that happens. <code>$8239</code> gives each one
three quarters of the player's Y velocity in the same direction &mdash; the player's value
halved, then halved again and added &mdash; so relative to the camera they drift <i>down</i> the
screen at a quarter of the camera's speed. One row is 512 pixels of camera travel and therefore
128 pixels of relative descent, which is why a 240-pixel screen holds about two of them at a time
and why four object slots are enough.</p>

<h2>The background is generated, not stored</h2>
<p>There is no nametable for this zone anywhere in the ROM. <code>$8386</code> keeps a row cursor
in <code>$03</code>, and each time the view crosses an 8-pixel line it computes the PPU address
and builds one fresh 32-tile row in the buffer at <code>$0102</code>. The row is fifteen lanes.
Each lane has a width and a starting column, and each keeps its own 0&ndash;3 frame counter in
<code>$0596</code>; a lane whose counter is zero starts again only if
<code>($5A += $37) &amp; $7F</code> comes out below <code>$17</code>, so about
%d&nbsp;times&nbsp;in&nbsp;128 &mdash; the field is different every run.</p>
<table><thead><tr><th>Lane</th>%s</tr></thead><tbody>
<tr><th>Width</th>%s</tr>
<tr><th>Column</th>%s</tr></tbody></table>
<p>The widths bulge in the middle and the columns spread with them: 30 of the 32 tiles in a row,
leaving column 0 and column 31 blank, which is why both ends of every frame at <code>$A80D</code>
are <code>$FF</code> and never read. That shape is a perspective &mdash; the same object drawn
four tiles wide down the centre of the screen and one tile wide at the edges.</p>
<p>Here are the four frames with every lane showing at once, drawn against the background pattern
table and zone 1's palette. In play you never see this: each lane is on its own phase and most of
them are blank.</p>
<div class='bgrows'>%s</div>
<p>The reader at <code>$83E9</code> adds 1 to each index before storing it, so index
<code>$00</code> means tile <code>$01</code> and tile <code>$00</code> is the blank one every
untouched cell keeps. The tiles the four frames can name run <code>$%02X</code> to
<code>$%02X</code>, %d of them, and the block at <code>$A430</code> decompresses to
<b>1,425 bytes</b> &mdash; 89 tiles and one byte over. So tile <code>$00</code> plus tiles
<code>$01</code>&ndash;<code>$58</code> is the whole of what was uploaded, with a single stray
byte at the end that no tile number reaches.</p>

<h2>What the gems are worth</h2>
<p>Nothing pays out inside the zone. <code>$67</code> just counts up, and it is the same counter
the crystal rooms fill at bank 0 <code>$A47B</code> &mdash; the same increment, the same sound
request <code>$15</code> and the same three sound bytes <code>$18</code>, <code>$1C</code>,
<code>$1C</code>. It is spent in exactly one place in the ROM.</p>
<p>Leaving sets the mode byte to 6, which is <code>$AFDD</code>: the wormhole flight, palette set
<code>$14</code>, sprite <code>$9D</code> falling down the screen. <code>$AFDD</code> installs
vblank handler <code>$B33B</code>, and <code>$B33B</code>'s resume tail is
<code>JMP $9148</code> &mdash; the tally. There, once every sixteen frames,
<code>$9166</code> decrements <code>$67</code>, raises the sound pitch by two each time, and
<code>$91A3</code> far-calls bank 0's six-digit BCD add with <code>$000100</code> &mdash;
<b>100 credits</b> &mdash; except that <code>$9197</code> tests the running count against 10 and
uses <code>$001100</code> instead, so the <b>tenth gem pays 1,100</b>. Ten gems is
9&nbsp;&times;&nbsp;100 plus 1,100 = <b>2,000 credits</b>: a hundred a gem and a thousand for the
set.</p>
<div class='callout'><b>This confirms a lead that had stood for a long time.</b> GAME.md carried
&ldquo;up to ten $100 crystals, plus a $1,000 bonus for collecting all ten&rdquo; from outside the
ROM, marked <i>Lead</i>. Both halves are in the instruction stream, and the thousand is not a
separate award at all &mdash; it is one BCD constant swapped for another on the last payment.</div>
<p>The tally then reads <code>$DB</code>. It is non-zero &mdash; the zone's exit wrote 1 &mdash;
so <code>$91CC</code> copies <code>$05A6</code>&ndash;<code>$05AB</code> back into the player's X,
Y, type and sprite id and jumps to <code>$9029</code> to re-enter the planet. Those six bytes are
written in exactly one place in the ROM, <code>$CF20</code>, and read in exactly one,
<code>$91CC</code>. <code>annotations/ram.json</code> recorded them for a long time with the note
that the restoring end had not been traced; this is that end.</p>

<h2>What this page does not establish</h2>
<ul>
<li><b>What the game calls it.</b> No text in the ROM is tied to this mode. The CYBERZONE splash
belongs to the crystal rooms, by the <code>CMP #$0D</code> above.</li>
<li><b>Whether the difficulty split is deliberate.</b> Zone 1 having no fatal hazard at all is a
fact about the type bytes; that it is because planet 1 comes first is a story, and the ROM does
not tell it.</li>
<li><b>How the pod gets from a sprite id to OAM.</b> The type-<code>$0A</code> player handler at
bank 0 <code>$BF0E</code> sets sprite id <code>$00</code> when neither direction is held and
<code>$01</code> or <code>$1F</code> when one is, but the low-slot metasprite record for id
<code>$00</code> names tiles <code>$F7</code>/<code>$F8</code>, and the savestate's hardware OAM
holds four entries using tiles <code>$01</code> and <code>$02</code> with the right half mirrored.
The pod drawn above is those four entries, composed from the ROM block that supplies those two
tiles: the <i>pixels</i> are the ROM's and the <i>arrangement</i> is the hardware's. What sits
between the id and OAM is not modelled here, so do not read the picture as a decode of a
record.</li>
<li><b>The 97th entry of each array.</b> Unreachable by the index arithmetic, which is a claim
about that arithmetic and not about the bytes.</li>
</ul>

<p style='margin-top:2rem'><a href='cyberzones.html'>&larr; The thirteen cyberzones</a> &middot;
<a href='endgame.html'>The end-game level &rarr;</a></p>
""" % (MINIGAME_CSS, spare_x, spare_type, "".join(strips),
       NES_RGB[pals[1][2] & 0x3F], NES_RGB[pals[2][2] & 0x3F], NES_RGB[pals[3][2] & 0x3F],
       gem_counts[0], gem_counts[1], gem_counts[2], sprites_fig,
       ramp["frames"] // 2, ramp["frames"] // 2, 0x10,
       "{:,}".format(ramp["distance"]), "{:,}".format(32 * 512),
       ramp["frames"], ramp["seconds"], 0x17,
       "".join("<th class='n'>%d</th>" % l["lane"] for l in lanes), lane_row, off_row,
       bg_imgs, bg_used[0], bg_used[-1], len(bg_used))
    return page("The bonus minigame - Solar Jetman ROM map", "planets.html", body)


ITEM_PRESET_SPRITE, ITEM_PRESET_TYPE = 0x86B1, 0x86CD   # bank 2, 28 entries each
TOW_WEIGHT = 0xA535            # bank 0, 19 entries, read as $A534,Y with Y = item id
ITEM_MONEY = 0xD52D            # bank 0, 36 three-byte packed-BCD records
FLAGS_POSITIVE = 0x87F8        # bank 1, object type used directly - see the note below
FLAGS_NEGATIVE = 0x881D        # bank 1, type AND $7F

# Bank 7's positive-type dispatch and its per-type hit points. The type space is $00-$27, forty
# wide: the split dispatch is exactly 80 bytes and the negative table begins at the byte after
# it. The other two arrays are shorter than that in the region map - FLAGS_POSITIVE is 37 and
# LIMIT_POSITIVE 34 - because their last entries lie inside the region named for the negative
# table, whose first six entries a negative type can never reach ($86 AND $7F is 6). Type $23's
# single hit point is at $AB2A, which is one of them.
DISPATCH_POS_LO, DISPATCH_POS_HI = 0xAA4D, 0xAA75   # bank 7, 40 entries each
LIMIT_POSITIVE = 0xAB07                             # bank 7, 40 entries, running into $AB29
CARGO_OFFSETS, CARGO_TEXT = 0x9F22, 0x9F34             # bank 0
MSG_LO, MSG_HI = 0x9C72, 0x9CA6        # bank 1, 52 split pointers
MSG_ELEMENTS = 28                      # message 28 + n is cargo n's element list
MSG_END = 0xFF                         # what the renderer stops on

# Every bit of the behaviour byte that some reader actually tests, and where it is tested.
FLAG_BITS = [
    (0x80, "custom", "bit 7 &mdash; the low nibble is an index into the jump table at $89BC "
                     "and the other bits do not apply ($88E2)"),
    (0x40, "pops", "bit 6 &mdash; destroyed the moment the pod touches it, with no health "
                   "check ($83A2)"),
    (0x20, "dmg hi", "bit 5 &mdash; part of the contact damage class ($83D1)"),
    (0x10, "dmg lo", "bit 4 &mdash; part of the contact damage class ($83D5)"),
    (0x08, "fragments", "bit 3 &mdash; leaves a fragment object behind when hit ($886D)"),
    (0x04, "bit 2", "bit 2 &mdash; takes a further path at $8906 after surviving damage "
                    "($88DD); what that path does is not established"),
    (0x01, "tough", "bit 0 &mdash; cannot be damaged at all ($83B1, $88CA)"),
]


def _bcd(three: bytes) -> str:
    return "%d" % int("".join("%02X" % b for b in three))


def build_objects(rm: RomMap, pm, a: Approach) -> str:
    """Everything the ROM stores about an object, gathered from the tables that store it."""
    def bank(n):
        off = rm.meta["banks"][n]["offset"]
        return rm.rom[off:off + 0x8000]

    b0, b1, b2, b7 = bank(0), bank(1), bank(2), bank(7)

    def rd(b, addr, n):
        return b[addr - 0x8000:addr - 0x8000 + n]

    sprite = rd(b2, ITEM_PRESET_SPRITE, 28)
    otype = rd(b2, ITEM_PRESET_TYPE, 28)
    tow = rd(b0, TOW_WEIGHT, 19)
    money = rd(b0, ITEM_MONEY, 108)

    placed = {}
    for sc in range(42):
        for it in pm.items(sc):
            placed[it["id"]] = placed.get(it["id"], 0) + 1

    rows = []
    for i in range(28):
        name = ITEM_NAMES.get(i, "")
        weight = tow[i - 1] if 1 <= i <= 19 else None
        # Records 20-36 are the cargo values, not item values: an id of $14 or more is a
        # mothership or a warp and is never cashed in, so reading a record for it would be
        # an artefact of the indexing rather than a fact about the item.
        value = _bcd(money[(i - 1) * 3:(i - 1) * 3 + 3]) if 1 <= i <= 19 else ""
        colour = MAP_MARKERS.get(i, MAP_OTHER)[0] if name else "#3a3f47"
        rows.append(
            "<tr%s><td class='n'>$%02X</td><td class='dot'><i style='background:%s'></i></td>"
            "<td>%s</td><td class='n'>$%02X</td><td class='n'>$%02X</td><td class='n'>%s</td>"
            "<td class='n'>%s</td><td class='n'>%s</td></tr>"
            % ("" if name else " style='color:var(--dim)'", i, colour,
               h(name) if name else "<i>never placed, and unnamed</i>",
               sprite[i], otype[i],
               ("&times;%d" % (1 << weight)) if weight is not None else "&mdash;",
               value if value and value != "0" else "&mdash;",
               placed.get(i, 0) or "&mdash;"))
    items_table = "".join(rows)

    # Behaviour flags. Positive types are indexed directly; negative ones are masked with $7F,
    # and the range in use is $86-$BA because that is what the spawn tables store.
    def flag_rows(base, first, last, mask):
        out = []
        for t in range(first, last + 1):
            byte = b1[base - 0x8000 + (t & mask)]
            if byte == 0:
                continue
            if byte & 0x80:
                what = "custom handler %d" % (byte & 0x0F)
            else:
                bits = [n for m, n, _ in FLAG_BITS if m != 0x80 and byte & m]
                what = ", ".join(bits) if bits else "no bit set"
            out.append("<tr><td class='n'>$%02X</td><td class='n'>$%02X</td><td>%s</td></tr>"
                       % (t, byte, what))
        return "".join(out)

    neg = flag_rows(FLAGS_NEGATIVE, 0x86, 0xBA, 0x7F)

    # The forty positive types, one row each. Handler, hit points and flag byte come out of the
    # ROM; the last three columns are POSITIVE_TYPES, written by hand from the handlers.
    def flagwords(byte):
        if byte & 0x80:
            return "custom handler %d" % (byte & 0x0F)
        bits = [n for m, n, _ in FLAG_BITS if m != 0x80 and byte & m]
        return ", ".join(bits) if bits else "&mdash;"

    pos_rows = []
    for t in range(0x28):
        handler = (b7[DISPATCH_POS_LO - 0x8000 + t]
                   | (b7[DISPATCH_POS_HI - 0x8000 + t] << 8))
        hp = b7[LIMIT_POSITIVE - 0x8000 + t]
        flag = b1[FLAGS_POSITIVE - 0x8000 + t]
        label, made, note = POSITIVE_TYPES[t]
        pos_rows.append(
            "<tr><td class='n'>$%02X</td><td><b>%s</b></td><td class='n'>%s</td>"
            "<td class='n'>%s</td><td class='n'>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>"
            % (t, label, _region_link(rm, 7, handler),
               hp if hp else "&mdash;", "$%02X" % flag,
               flagwords(flag), made, note))
    pos_rows = "".join(pos_rows)

    positive_section = f"""
<h2>The forty positive types</h2>
<p class='lede'>Bank 7's dispatch loop at {_region_link(rm, 7, 0xBD55, "$BD55")} has two arms.
The negative one is the enemy roster and the <a href='enemies.html'>Enemies page</a> covers it.
This is the other, walked one entry at a time.</p>

<div class='callout'><b>The positive type space is <code>$00</code>&ndash;<code>$27</code>, and
three tables say so independently.</b> The split dispatch at <code>$AA4D</code> is <b>80 bytes</b>
&mdash; 40 low and 40 high &mdash; and the byte after it is where the negative table starts, so a
type of <code>$28</code> would read the high array as its low byte. The per-type hit points at
<code>$AB07</code> and the behaviour flags at bank 1 <code>$87F8</code> are both cut short in the
region map, at 34 and 37 entries, and <b>both run on into the negative table's first entries</b>
&mdash; which the negative path cannot reach, because a negative type masks to <code>$06</code> or
more. It is not a rounding error: type <code>$23</code>'s single hit point, the one that makes a
Drifting Sphere die to one shot, is stored at <code>$AB2A</code>, six bytes inside the region
called <i>per-type limit, negative types</i>. This is the overlap idiom this project has recorded
before at bank 0's mode dispatch, where two arrays shared a byte because slot 0 of each was
unused.</div>

<div class='callout'><b>Slot 0 never dispatches</b>, and that is why some of these rows read as two
different things. {_region_link(rm, 7, 0xBD55, "$BD55")} runs <code>X</code> from 1 to
<code>$1E</code>. The type byte in slot 0 is <b>what the player currently is</b> &mdash; pod,
Jetman, ship &mdash; and no handler ever runs for it, so <code>$01</code> and <code>$06</code> are
free to mean something else in every other slot.</div>

<div class='scrollx'><table><thead><tr><th>Type</th><th>What it is</th><th>Handler</th><th>HP</th>
<th>Flags</th><th></th><th>What creates it</th><th>What the handler does</th></tr></thead>
<tbody>{pos_rows}</tbody></table></div>

<h3>What the survey found</h3>
<ul>
<li><b>Six of the forty never run anything.</b> <code>$07</code>, <code>$0C</code> and
<code>$27</code> share one <code>RTS</code> at <code>$AB64</code>; <code>$11</code> has its own at
<code>$C3DD</code>; <code>$00</code> is never dispatched at all. The sixth is <code>$26</code>,
which does have a real handler &mdash; but its objects exist only on the mapping device's screen,
which runs its own frame loop at bank 0 <code>$9263</code> &mdash; and that loop's own body has no
far call to bank 7 at all, so as a dispatch entry this looks unused. <b>Looks</b>: two routines it
calls have not been read through, and nothing here has traced every path into <code>$8EFC</code>.</li>
<li><b>Most of the rest is machinery</b> &mdash; bullets, bolts, one-shot animations, fragments,
the tow. Ten of them exist only to count something down and remove themselves.</li>
<li><b>Four are the special weapons</b>, and they were <em>already documented</em>: GAME.md
section 4's weapons table gives types <code>$0F</code>, <code>$10</code>, <code>$12</code> and
<code>$14</code> with their handlers, read out of the nine-entry arrays at bank 0
<code>$CE97</code>. Nothing had ever put that table beside this one. Three more &mdash;
<code>$19</code>, <code>$1E</code>, <code>$1F</code> &mdash; were already on the Enemies page as
what the three vent families emit.</li>
<li><b>Two rows have no creator found.</b> <code>$0D</code>, which pins itself 56 pixels below the
pod, and <code>$11</code>, whose handler is a bare <code>RTS</code>. The searches run were: every
<code>STA</code>/<code>STX</code>/<code>STY</code> into <code>$0317</code> in the whole
disassembly, <b>121</b> of them, each walked back to the last immediate in its own basic block;
the five sites that store a type <em>from a table</em> (bank 2 <code>$86CD</code>, bank 0
<code>$CE97</code> and <code>$DEC2</code>, bank 4 <code>$A2BE</code>, bank 7 <code>$8094</code>),
with every entry of all five dumped; and the
three helper routines that store whatever is in <code>A</code> (bank 0 <code>$CDA0</code>, bank 1
<code>$89A7</code>, bank 7 <code>$CD61</code>). <b>That is a statement about those searches.</b>
This project has published "nothing reaches this" eight times and been wrong eight times.</li>
<li><b>And the survey found no third creature.</b> The two the savestates turned up &mdash; the
Drifting Sphere and the Turret Head &mdash; are the whole of it. Everything else here is either
the player's own equipment, an effect, or something a documented enemy emits.</li>
</ul>
"""


    bits_table = "".join("<tr><td class='n'>$%02X</td><td>%s</td><td>%s</td></tr>"
                         % (m, h(n), d) for m, n, d in FLAG_BITS)

    # The seventeen cargoes, paired with the seventeen money records a points item can take.
    offs = rd(b0, CARGO_OFFSETS, 18)
    msg_lo, msg_hi = rd(b1, MSG_LO, 52), rd(b1, MSG_HI, 52)
    b1_off = rm.meta["banks"][1]["offset"]
    cargo = []
    for i in range(17):
        start, end = offs[i], offs[i + 1]
        label = decode_text(rm.rom, rm.meta["banks"][0]["offset"] + CARGO_TEXT - 0x8000 + start,
                            end - start).strip()
        # Cargo n's elements are message 28 + n, which runs to the first $FF - the byte the
        # renderer stops on. Decoding a fixed span instead runs straight into the next message,
        # because the seventeen of them are packed end to end.
        at = msg_lo[MSG_ELEMENTS + i] | (msg_hi[MSG_ELEMENTS + i] << 8)
        raw = b1[at - 0x8000:]
        span = raw.index(MSG_END)
        elems = decode_text(rm.rom, b1_off + at - 0x8000, span).split("\n")
        cargo.append("<tr><td class='n'>%d</td><td>%s</td><td>%s</td><td class='n'>%d</td>"
                     "<td class='n'>$%04X</td><td class='n'>%s</td></tr>"
                     % (i, h(label), " &middot; ".join(h(e) for e in elems if e),
                        20 + i, at, _bcd(money[(19 + i) * 3:(19 + i) * 3 + 3])))

    body = """
<h1>Objects</h1>
<p class='lede'>What a thing in this game <i>is</i> takes three tables. A screen's item list
stores a one-byte <b>id</b>; bank 2 turns that id into a <b>sprite</b> and an <b>object type</b>;
and the type indexes a byte of <b>behaviour flags</b> that decides what happens when you touch it,
shoot it or tow it. This page is those tables put side by side.</p>

<h2>The twenty-eight ids</h2>
<p>Bank 2 <code>$86B1</code> and <code>$86CD</code> are two parallel 28-byte arrays read with one
index at <code>$8662</code>: the first supplies the sprite written to <code>$0374</code> and the
second the type written to <code>$0317</code>. The id is the last byte of a five-byte placement
record, so an id is what a level designer writes and a type is what the engine runs.</p>
<table><thead><tr><th>Id</th><th></th><th>Item</th><th>Sprite</th><th>Type</th><th>Tow</th>
<th>Value</th><th>Placed</th></tr></thead><tbody>%s</tbody></table>
<p>The value column stops at <code>$13</code>. The money table has 36 records and only the first
19 are item values &mdash; records 20 to 36 are the cargo list further down &mdash; so a
<q>value</q> for id <code>$14</code> or above would be an artefact of the indexing rather than
anything about the item. Those ids are motherships, hub exits and warps: nothing you can tow to a
mothership and sell.</p>

<p>Eight ids are never placed on any screen and this project has no name for them. They are not
padding &mdash; each has a real sprite and type, and <code>$02</code> is the only id in the table
whose type is negative &mdash; so they read as objects the game can still make, just not from a
screen's list.</p>

<h2>Towing, and how heavy a thing is</h2>
<div class='callout' style='border-left-color:var(--accent)'><b>Bank 0 <code>$A535</code> is the
weight table, and this project had it recorded as read by nothing.</b> Its annotation said
<q>nothing reads it &mdash; no absolute-indexed load in the ROM is based here</q>. The reader is
<code>$A4EE</code>: <code>LDA $A534,Y</code>, based one byte below the table because the index is
a 1-based item id. That is the exact idiom <code>CLAUDE.md</code> warns about, and it caught this
project again.</div>
<p>When the tow line attaches, <code>$A4DE</code> stores the slot in <code>$66</code> and
<code>$A4EE</code> looks the item's weight up into <code>$67</code>. Bank 7 spends it in the tow
physics: <code>$8576</code> for the X axis and <code>$8602</code> for the Y both compute a force
into <code>$06</code>/<code>$07</code> and then <b>shift it left once if <code>$67</code> is 1 and
twice if it is 2</b>, so the three weight classes pull the pod &times;1, &times;2 and &times;4.
Nineteen entries covers ids <code>$01</code>&ndash;<code>$13</code>, and the ids above that
&mdash; the motherships, the hub exit, the warps &mdash; are the ones you cannot tow.</p>
<p>The values agree with the game: crystals and fuel are the lightest class, and the warpship
piece is in the heaviest.</p>

<h2>What a type does</h2>
<p>Bank 1 keeps one byte of flags per object type, in two arrays because types come in two signs:
<code>$87F8</code> for the 37 positive types <code>$00</code>&ndash;<code>$24</code>, and
<code>$881D</code> for the negative ones, indexed after <code>AND #$7F</code>. Two routines read
them, and between them they test every bit below:</p>
<table><thead><tr><th>Bit</th><th>Short</th><th>What tests it</th></tr></thead>
<tbody>%s</tbody></table>

<h3>Touching one &mdash; bank 1 <code>$839E</code></h3>
<p>Bit 6 destroys the object outright. Otherwise, unless bit 0 says it cannot be hurt, its health
byte at <code>$0441</code> is decremented and it dies at zero; an object that survives just plays
sound <code>$15</code>. Then the pod pays: <code>$83CC</code> tests <code>$65</code>, and with
that flag set the damage is 32 if bit 4 is set and 8 otherwise, while with bits 4 and 5 both clear
it is 64. The subtraction is from <code>$C7</code>, the high byte of the fuel pair, and on borrow
<b>fuel is zeroed outright</b> &mdash; so a hard enough contact empties the tank rather than
denting it.</p>

<h3>Shooting one &mdash; bank 1 <code>$8858</code></h3>
<p>Bit 7 short-circuits everything: the low nibble becomes an index into the seven-entry jump
table at <code>$89BC</code>/<code>$89C3</code> and the object handles the hit itself. Otherwise
bit 3 spawns a fragment into the first free slot of <code>$0B</code>&ndash;<code>$0E</code>,
copying the position across and making it type <code>$24</code> with sprite <code>$55</code>
&mdash; or type <code>$25</code>, sprite <code>$64</code>, if what was hit was type
<code>$23</code>. Bit 0 makes the object immune; anything else takes damage through
<code>$88F3</code>.</p>

<h4>Positive types</h4>
<p>In the survey below, which carries the flag byte for all forty of them rather than only the
ones whose byte is non-zero.</p>
<h4>Negative types</h4>
<p>The negative range in use is <code>$86</code>&ndash;<code>$BA</code>, which is fixed from
outside bank 1: it is what bank 4's 97-entry type array stores and where bank 7's dispatch stops.
Rows whose byte is zero are left out of both tables.</p>
<table><thead><tr><th>Type</th><th>Flags</th><th>Meaning</th></tr></thead><tbody>%s</tbody></table>

%s
<h2>Cashing one in</h2>
<p>Bank 0 <code>$D607</code> is what happens when a towed object reaches the mothership. It reads
the carried object's id from <code>$03B2</code>, multiplies by three, and pulls a three-byte
packed-BCD amount out of the 36 records at <code>$D52D</code> &mdash; addressed as
<code>$D52A,X</code>, three below the table, because the id is 1-based again. <code>$DA6F</code>
adds it to the six-digit total. Two ids do not take that path:</p>
<ul>
<li><b><code>$13</code>, the warpship piece</b>, goes through <code>$D5D5</code>, which builds a
single-bit mask from the current screen and ORs it into <code>$DE</code>. Collecting a piece sets
a bit rather than paying money, and <code>$D5DD</code> is the matching test.</li>
<li><b><code>$09</code>, the points item</b>, goes through <code>$D5BB</code>, which adds the
object's list index to the screen number and takes the result modulo 17, then
<code>$D5CC</code> turns that into <b>record 20 + n</b>. So a points item is one of seventeen
cargoes, and which one depends on where it was and which planet you are on.</li>
</ul>

<h2>The seventeen cargoes</h2>
<p>Seventeen names at bank 0 <code>$9F34</code>, split by the eighteen offsets at
<code>$9F22</code>; seventeen values in records 20 to 36 of the same money table; seventeen element
lists at messages 28 to 44. They are the same seventeen, and the argument is not that they are the
same length: <b>the cargo number in <code>$68</code> reaches all three inside one routine</b>
&mdash; <code>$A041</code> for the name, <code>$D5CC</code> for the value, <code>$9BF0</code> for
the elements &mdash; along with the picture at bank 6 <code>$AF76</code> and the palette at
<code>$D599</code>. See the ANALYSIS screen above.</p>
<table><thead><tr><th>n</th><th>Cargo</th><th>Analysis</th><th>Money record</th>
<th>Message</th><th>Credits</th></tr></thead><tbody>%s</tbody></table>
<p>The analysis column is message 28&nbsp;+&nbsp;n, read to the <code>$FF</code> the renderer stops
on. Each is exactly <b>three</b> elements, and the seventeen messages are packed end to end from
<code>$A12C</code> to <code>$A326</code> with nothing between them. Read as one run they are 51
names in a row &mdash; CARBON, OXYGEN, ZINC, LEAD, SILICON, TARROGON, &hellip; &mdash; cut into
groups of three in order, so which elements a cargo gets is <b>positional, not descriptive</b>.
That is the joke working as designed: ABSOLUTELY NOTHING analyses as californium, gold and nickel
and is worth one credit, while A PILE OF GEMS analyses as plastic, glass and pebbles and is worth
the most of any cargo in the game.</p>


<h2>What the mothership says, and the crystal's 500</h2>
<p>Bank 0 <code>$9A34</code> is <q>show message N</q>: it stores the number in <code>$04</code> and
far-calls bank 1's entry <code>$18</code>, which indexes the split pointer table at
<code>$9C72</code>/<code>$9CA6</code>. It is a <code>JMP</code>, not a <code>JSR</code>, which is
why a byte search for the far-call sequence finds one caller in the ROM and misses every message
the game actually shows.</p>
<p>The store dispatch branches on the id before it ever reaches the money table:</p>
<ul>
<li><b><code>$0F</code> or <code>$10</code>, either crystal</b> &rarr; <code>$9C72</code>. This is
where the 500 comes from, and it is <b>an immediate, not a table entry</b>:
<code>LDA #$00 / LDX #$05 / TAY / JSR $DA6F</code> at <code>$9CAC</code> is packed BCD
<code>00 05 00</code>. Then message <code>$19</code> &mdash; <q>STORING&nbsp;&nbsp;CRYSTAL / VALUE
500 / MORE CRYSTALS NEEDED FOR / A BONUS LIFE</q>. The <q>VALUE 500</q> is literal text; the
number appears twice in the ROM and never once in a table. <b>So the money table's zero for both
crystals is correct rather than missing</b> &mdash; a crystal never reaches <code>$D607</code>.</li>
<li><b>Every sixth crystal</b> goes the other way at <code>$9C8A</code>: <code>$E0</code> is the
stored-crystal counter, and on reaching 6 it resets to zero, increments <code>$3E</code> and
<code>$3D</code>, shows message <code>$32</code>, <q>YOU HAVE ENOUGH CRYSTALS</q>, and adds
<b>2,000</b> the same way with <code>LDX #$20</code>. The <code>CMP #$06</code> is what the other
message's second line is counting down to.</li>
<li><b><code>$0C</code></b> &rarr; message 46, <q>RADIOACTIVES</q> &mdash; and the money table
gives it 750, which is what that screen prints.</li>
<li><b><code>$13</code></b> &rarr; message 47 or 48, <q>YOU HAVE FOUND A PIECE</q>.</li>
<li><b>anything else</b> &rarr; message 6 and then message <b>id + 6</b>. Ids 4 to 14 all land on
the same pointer, <code>$9FB7</code>, so most items share one screen: the fuel-status message.</li>
</ul>
<h2>The ANALYSIS screen</h2>
<p>It is the points item, <code>$09</code>, and it has its own arm of the dispatch at
<code>$9BC8</code> &mdash; which is why <code>id + 6</code> never reaches it. A search of the whole
ROM for a request of message <code>$1B</code> finds <b>exactly one site</b>, <code>$9BE8</code>,
and it is here. The arm runs:</p>
<ol>
<li><code>$D5BB</code> works out the cargo number into <code>$68</code>: the object's index in its
screen's item list, plus the screen number, modulo 17.</li>
<li>palette set <code>$1A</code>, then bank 6 entry <code>$0F</code> and entry <code>0</code>, the
second with <code>$68</code> in <code>$04</code> &mdash; it uploads that cargo's <b>eighteen-tile
picture</b> from bank 6 <code>$AF76</code> + n&nbsp;&times;&nbsp;288.</li>
<li>message <code>$1B</code>, <q>ANALYSIS</q>, then message <code>$1C</code>&nbsp;+&nbsp;n, which
is that cargo's own list of elements.</li>
<li><code>$9BF9</code> finishes with a two-colour palette from <code>$D599</code> +
n&nbsp;&times;&nbsp;2.</li>
</ol>
<div class='callout' style='border-left-color:var(--accent)'><b>Five structures, one index, all
seventeen long.</b> <code>$68</code> reaches the cargo's <b>name</b> through the offsets at
<code>$9F22</code>, its <b>value</b> at record 20&nbsp;+&nbsp;n of the money table, its
<b>elements</b> at message 28&nbsp;+&nbsp;n, its <b>picture</b> at <code>$AF76</code>, and its
<b>palette</b> at <code>$D599</code>. That is what pairs the seventeen names with the seventeen
values &mdash; not the order they happen to be written in, but one byte reaching both inside one
routine. The ordering argument above is no longer what the pairing rests on.</div>

<p style='margin-top:2rem'><a href='planets.html'>&larr; Back to the planets</a></p>
""" % (items_table, bits_table, neg, positive_section, "".join(cargo))
    return page("Objects - Solar Jetman ROM map", "objects.html", body)


# --------------------------------------------------------------------------- enemies

def _region_link(rm: RomMap, bank: int, addr: int, label: str | None = None) -> str:
    """A code address as a link into the bank page, if a region claims it."""
    text = label or "$%04X" % addr
    for r in rm.regions:
        if r["bank"] == bank and r["cpu_addr"] is not None \
                and r["cpu_addr"] <= addr < r["cpu_addr"] + r["size"]:
            return f"<a href='bank{bank}.html#{h(r['id'])}'>{text}</a>"
    return text


def _foe_sprite(en: Enemies, sid: int, palette: list[int], scale: int = 3) -> str | None:
    """One metasprite drawn in the colours the PPU would give it, or None if it cannot be."""
    cells = en.sprite_cells(sid, en.reading(sid))
    if cells is None:
        return None
    w, hh, rows = cells
    rgb = [None if c == 0 else
           tuple(int(NES_RGB[palette[c] & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
           for c in range(16)]
    return rgba_png_uri([[rgb[c] for c in row] for row in rows], scale)


def _abs_sprite(en: Enemies, sid: int, low: bool, block: int, tiles: int,
                first_tile: int, palette: list[int], scale: int = 3) -> str | None:
    """One metasprite drawn against a block named by an uploader rather than by a keyed range.

    Every record on this page above is drawn against the block bank 1's screen loader files for
    that sprite id's range. These three are not in any range, so their tile numbers are absolute
    and the block has to come from whatever uploads it - here the player CHR loader at $98F1,
    which sets a PPU address and then names the source as an immediate pair. The caller passes
    both the block and the tile number its first tile lands on, and says in the page text where
    it got them.
    """
    cells = en.sprite_cells(sid, low, sheet=en.b1[block - 0x8000: block - 0x8000 + tiles * 16],
                            first_tile=first_tile)
    if cells is None:
        return None
    _, _, rows = cells
    rgb = [None if c == 0 else
           tuple(int(NES_RGB[palette[c] & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
           for c in range(16)]
    return rgba_png_uri([[rgb[c] for c in row] for row in rows], scale)


# ------------------------------------------------------------------ the positive type space
#
# Bank 7's dispatch loop at $BD55 has two arms. The negative one, $AA17/$AA4C, is the enemy
# roster and the Enemies page covers it. This is the other: 40 entries at $AA4D/$AA75 covering
# types $00-$27, walked here one at a time. What each row asserts is what its handler's own
# instructions say, and where a handler was read only far enough to classify it the text says
# so. WHAT CREATES IT is the harder half and is not complete: two rows have no creator found,
# and that is a statement about the searches listed under the table, not about the ROM.
POSITIVE_TYPES = {
    0x00: ("an empty slot",
           "&mdash;",
           "Never dispatched: $BD68's <code>BEQ</code> skips a zero type, so index 0 of the table "
           "is unreachable and the byte it points at is the shared <code>RTS</code>."),
    0x01: ("the pod, and a bonus-zone object",
           "bank 0, sixteen sites, and bank 7 $8094",
           "In <b>slot 0</b> this is the player's own form, and slot 0 never dispatches. In any "
           "other slot the handler runs: it moves, counts $0393,X up to $90 and clears itself, "
           "cycling the four sprite ids at $C910. Bank 7 $8094's per-row array for the bonus "
           "minigame stores types 1, 2 and 3, which is where the other slots come from."),
    0x02: ("a bonus-zone object that bounces",
           "bank 0 $80CD, $8374, $C362, $C3CD, $C3ED",
           "Calls $C8F3 &mdash; type $01's handler &mdash; then flips its Y direction against a "
           "limit of $40 through $B934 and $B8EC."),
    0x03: ("something that rides on another object",
           "bank 2 $88DA, bank 7 $B223",
           "On half the frames it copies the linked slot's X and its Y plus $16, so it hangs "
           "below whatever $0422,X names."),
    0x04: ("a one-shot animation",
           "bank 0 $C78A, bank 1 $8561, $8662, bank 7 $822C",
           "Counts $0393,X down from 4 and steps $03B2,X through the $FF-terminated list at "
           "$8297, removing itself at the terminator. $04 and $05 share the handler and differ "
           "only in where their list starts."),
    0x05: ("a one-shot animation",
           "bank 0 $C37B, $C79A, bank 1 $8973, $8980",
           "The same handler as $04."),
    0x06: ("the ship, and an invisible award marker",
           "bank 0 $83FD, $A275, $F221, bank 1 $84E1, bank 7 $B00A",
           "Two jobs on one byte. In slot 0 on screen 26 it is what the pod becomes &mdash; "
           "$F21A is the only <code>LDA #$06</code> into $0317 on that screen. Elsewhere $A275 "
           "makes one with sprite $FF, which draws nothing, and one pixel a frame of upward "
           "velocity; $ABDB then reads the two award bits in $D2. It is the bonus award being "
           "counted, not a thing you can see."),
    0x07: ("inert",
           "bank 0 $9D62, $C038, $C212, $CC33; item ids $15&ndash;$19",
           "The handler is the bare <code>RTS</code> at $AB64. Bank 2's item table at $86CD "
           "gives this type to five of the twenty-seven items."),
    0x08: ("the pod's bullet",
           "bank 0 $CD58 and $A23E",
           "Moves, counts $0393,X down, and every fourth tick reads <code>equippedBullets</code> "
           "at $050E. $CD61 loads its health &mdash; which $88F3 spends as damage &mdash; with "
           "the bullet pack number plus one, so the pack the player bought is the damage."),
    0x09: ("the tow",
           "bank 0 $A424",
           "$AEF6 opens on <code>carriedObject</code> and clears both it and the bonus-run "
           "counter when there is nothing being towed."),
    0x0A: ("an ordinary collectable",
           "bank 2's item table at $86CD &mdash; 22 of the 27 items &mdash; and bank 0 $CF71",
           "$AE6A opens <code>CPX carriedObject</code>: this is the type that knows how to be "
           "towed. Most of what is worth picking up on a planet is one of these."),
    0x0B: ("a four-frame effect",
           "bank 0 $A3E9",
           "Counts $0393,X down to zero and clears its own type; the sprite id is "
           "$69 + ((custom &gt;&gt; 1) &amp; 3)."),
    0x0C: ("inert",
           "bank 0 $9439, $943C, bank 6 $ABF1, $AD26",
           "The shared <code>RTS</code> again."),
    0x0D: ("something pinned below the pod",
           "<b>not found</b>",
           "$AB82 copies slot 0's position with a Y offset of $38 &mdash; 56 pixels below the "
           "pod &mdash; and pushes its X velocity up. Nothing found so far writes this type."),
    0x0E: ("a collectable of a second kind",
           "bank 2's item table &mdash; item ids $11 and $1A",
           "Its own sprite alternates on the frame counter, and if it is the towed object it "
           "jumps straight into $AE6A, the ordinary collectable's handler."),
    0x0F: ("HOMING MISSILES",
           "bank 0 $CDA0, from the nine-entry table at $CE97",
           "Weapon code 1. $C28D picks a target and steers &mdash; see the weapons table in "
           "GAME.md section 4, which had this type and three more written up long before this "
           "survey and was never read against the dispatch."),
    0x10: ("TIME BOMBS",
           "bank 0 $CDA0, from $CE97",
           "Weapon code 5. $CDED zeroes its velocity so it stays where it was dropped, and "
           "$C3BC steps its sprite id to $42 and detonates."),
    0x11: ("nothing established",
           "<b>not found</b>",
           "The handler is a bare <code>RTS</code> at $C3DD, its flag byte and its hit-point "
           "entry are both zero, and no site found so far writes this type. That is a claim "
           "about the searches below, not about the ROM."),
    0x12: ("STAR BULLETS",
           "bank 0 $CDA0, from $CE97",
           "Weapon code 8. $C402 alternates sprites $27 and $28 on the frame counter and copies "
           "itself into a free slot."),
    0x13: ("a six-frame animation",
           "bank 7 $C460",
           "Moves, and every sixteenth tick steps $03B2,X through the six sprite ids at $C3DE, "
           "removing itself when it reads the terminator."),
    0x14: ("MULTI WARHEAD MISSILES",
           "bank 0 $CDA0, from $CE97",
           "Weapon code 6, and the same handler as $0F; $C389 gives this type a fuse four times "
           "longer."),
    0x15: ("an enemy's bolt",
           "bank 7 $C783 and $D2CE",
           "Move, count $0393,X down, remove. The fixed guns and the magenta cannon both fire "
           "it, and $D2CE gives it sprite $33."),
    0x16: ("a shot that homes first",
           "bank 7 $B371, sprite $93",
           "$B075 steers with $BAD4 while $0393,X is under $40 and then flies straight."),
    0x17: ("something the boss puts in slot $19",
           "bank 7 $B345, sprite $60",
           "The creator hard-codes <code>LDY #$19</code> and refuses if that slot is taken; "
           "slots $17&ndash;$1B are the boss eyes' health bytes. $C883 runs a twelve-frame "
           "cycle out of $C89E with the X mirror flags at $C8AA and removes itself on the $FF."),
    0x18: ("the same cycle, four sprites lower",
           "bank 7 $CB4C, sprite $60",
           "$C8B7 reads the same two tables as $C883 and subtracts 4 from the sprite id: the "
           "preset-and-fall-through idiom done with an offset instead of a flag."),
    0x19: ("the Bolt Vent's bolt",
           "bank 7 $CD80, reached by <code>JMP</code> from $B721",
           "Already on the Enemies page as what the Bolt Vent emits. Flag byte $40: it pops the "
           "instant the pod touches it, with no health check."),
    0x1A: ("a rising shot",
           "bank 7 $CF59, sprite $52",
           "Y velocity 8, sprite stepped up to $54, and $0393,X counted down from $80 to a "
           "removal. Flag byte $51 &mdash; pops on contact, low damage class, cannot be shot."),
    0x1B: ("the magenta cannon's shot",
           "bank 7 $C9DE",
           "The big projectile. $CC1E counts $0393,X down from $40, so it lives 64 frames at 8 "
           "pixels a frame."),
    0x1C: ("the turret head",
           "bank 7 $CA5D and $CC57",
           "The gun on a Magenta Cannon or a Scissor Jack. 16 hit points where the column under "
           "it has 255 and cannot be damaged at all."),
    0x1D: ("the turret head, eight-frame variant",
           "bank 7 $CA54 and $CC4E",
           "The same handler; the type is what picks the eight-frame table at $CA20 over the "
           "four-frame one at $CA18."),
    0x1E: ("the Domecap Vent's Domecap",
           "bank 7 $B6CD, sprite $9A",
           "Already on the Enemies page as what that vent emits."),
    0x1F: ("the Dart Vent's dart",
           "bank 7 $B6F2, sprite $A3",
           "Already on the Enemies page as what that vent emits."),
    0x20: ("the pod's bullet, sprite reset",
           "bank 0 $C70C",
           "$AE24 counts $0422,X up, writes sprite $6E every eighth frame and <b>falls into "
           "$AE33</b>, type $08's handler. Two dispatch entries three bytes apart are one "
           "routine."),
    0x21: ("a growing effect",
           "bank 0 $AE67",
           "Counts $0393,X up, takes sprite $AF at 8, and removes itself when the count goes "
           "negative."),
    0x22: ("a part that dies with its parent",
           "bank 7 $D13C",
           "$D0DD reads $03B2,X as a slot number and removes itself unless the object there "
           "still has a type of 6 or more."),
    0x23: ("the Drifting Sphere",
           "bank 0 $A663",
           "The manual's Saucer Forcers. See the Enemies page."),
    0x24: ("the fragment every kill leaves",
           "bank 1 $88C5",
           "Sprite $55, worth 50 points when collected."),
    0x25: ("the container a Drifting Sphere leaves",
           "bank 1 $88C5",
           "Sprite $64, worth 25 points and $1F of weapon energy. The only reason there are two "
           "of these is one <code>CMP #$23</code>."),
    0x26: ("the map screen's pod marker",
           "bank 0 $DE91, from five five-entry tables at $DEC2",
           "<b>Placed but never dispatched.</b> The mapping device has its own frame loop at "
           "$9263, which does not run bank 7's object loop at all; these two types are written "
           "into the object array so that the sprite renderer draws them."),
    0x27: ("the map screen's object markers",
           "bank 0 $DE91",
           "Four of the five entries. Its dispatch entry is the shared <code>RTS</code>, which "
           "is consistent with a marker but is not evidence that it ever runs."),
}


def build_enemies(rm: RomMap, pm) -> str:
    """The enemy roster: what the ROM stores, drawn, and named by this project."""
    en = Enemies(rm)

    # A screen's own size, so a placement can be checked against the map it is on. Bank 3's
    # layout fetch has no bound on the column index, so a position past the edge is a real
    # position and not a mistake in the table - but it is not one the camera can reach.
    extent = {s: (pm.info(s)["width"], pm.info(s)["height"]) for s in range(42)}

    def offmap(s: int, p: dict) -> bool:
        w, hgt = extent[s]
        return p["x"] >= w or p["y"] >= hgt

    closes = sum(1 for s in range(42) if en.stream_closes(s))
    extents = en.record_extents()
    tiles = all(extents[i][0] == extents[i - 1][1] for i in range(1, len(extents)))
    placed_total = sum(len(en.placements(s)) for s in range(42))

    # --- one card per family --------------------------------------------------------
    cards = []
    for fam in FAMILIES:
        types = fam["types"]
        head = types[0]
        ids = [i for t in types for i in en.ids_of_type(t)]
        sids = list(dict.fromkeys(en.sprite_id(i) for i in ids if en.sprite_id(i) != 0xFF))
        where: dict[int, int] = {}
        off: dict[int, int] = {}
        for s in range(42):
            for p in en.placements(s):
                if en.type_of(p["id"]) not in types:
                    continue
                where[s] = where.get(s, 0) + 1
                if offmap(s, p):
                    off[s] = off.get(s, 0) + 1
        total = sum(where.values())
        off_total = sum(off.values())

        # Colour the shapes with a screen the family actually appears on, and say which:
        # sprite palettes 2 and 3 are per screen, so there is no such thing as *the* colours.
        pal_screen = min(where) if where else 0
        palette = en.sprite_palette(pal_screen)

        figs, missing = [], []
        for sid in sids:
            uri = _foe_sprite(en, sid, palette)
            if uri is None:
                missing.append(sid)
                continue
            low = en.reading(sid)
            blk = en.block_of(sid, low)
            title = ("metasprite $%04X, block $%04X, %d tiles"
                     % (en.metasprite_ptr(sid, low), blk[0], blk[1])) if blk else ""
            figs.append(f"<figure><img alt='sprite ${sid:02X}' src='{uri}' title='{h(title)}'>"
                        f"<figcaption>${sid:02X}</figcaption></figure>")
        # Two different reasons a shape cannot be drawn, and they are worth telling apart:
        # no keyed range covers the id at all, or one does and the record indexes past the
        # end of the block it names. Saying which is the difference between "not found" and
        # "found and it does not fit".
        for reason, group in (
                ("no keyed range covers %s",
                 [s for s in missing if en.block_of(s, en.reading(s)) is None]),
                ("a range covers %s, but every tile the record names lies past the end of "
                 "the block it points at",
                 [s for s in missing if en.block_of(s, en.reading(s)) is not None])):
            if not group:
                continue
            figs.append(
                "<p class='nodraw'><b>Not drawn:</b> %s &mdash; %s.</p>"
                % (", ".join("$%02X" % s for s in group),
                   reason % ("it" if len(group) == 1 else "them")))
        if not sids:
            figs = ["<p class='nodraw'><b>No shape.</b> Every id here has <code>$FF</code> "
                    "for its sprite, and the metasprite table has 193 entries.</p>"]

        # Records the family reaches at runtime but that no spawn id names - animation frames
        # the handler steps into, and the things a vent produces. Each family says why its own
        # are here rather than the page asserting a general rule.
        for sid in fam.get("extra", []):
            uri = _foe_sprite(en, sid, palette)
            if uri is None:
                continue
            figs.append(f"<figure><img alt='sprite ${sid:02X}' src='{uri}' "
                        f"style='opacity:.92'><figcaption>${sid:02X}&#8202;*</figcaption>"
                        f"</figure>")
        if fam.get("extra"):
            figs.append("<p class='nodraw'><b>*</b> %s</p>" % fam["extra_note"])

        hp = en.health(head)
        hps = {en.health(t) for t in types}
        hp_text = ("&ndash;".join("%d" % v for v in (min(hps), max(hps)))
                   if len(hps) > 1 else "%d" % hp)
        bar = "".join("<i style='width:%dpx'></i>" % max(3, min(96, v)) for v in (max(hps),))

        handlers = list(dict.fromkeys(en.handler(t) for t in types))
        hlinks = ", ".join(_region_link(rm, 7, a) for a in handlers)
        seen_flags: dict[int, str] = {}
        for t in types:
            seen_flags.setdefault(en.flags(t), ", ".join(en.flag_words(t)))
        flagwords = " &middot; ".join("$%02X %s" % (b, w) for b, w in sorted(seen_flags.items()))
        hit = list(dict.fromkeys(x for t in types if (x := en.hit_handler(t))))
        pal_used = sorted({p for s in sids for p in en.palettes_used(s, en.reading(s))})

        chips = "".join(
            "<span class='%s%s'%s>%s <b>&times;%d</b></span>"
            % (screen_kind(s), " off" if off.get(s) == n else "",
               " title='every placement here is past the edge of that map'"
               if off.get(s) == n else "",
               h(screen_label(s)), n)
            for s, n in sorted(where.items()))
        if off_total:
            chips += ("<span class='off' style='border-style:dashed'>%d of those sit past the "
                      "edge of their own map</span>" % off_total)

        rows = "".join(
            "<tr><td class='n'>$%02X</td><td class='n'>%s</td><td class='n'>%s</td>"
            "<td class='n'>%d</td><td class='n'>%s</td><td>%s</td></tr>"
            % (t,
               ", ".join("$%02X" % i for i in en.ids_of_type(t)),
               ", ".join("$%02X" % s for s in
                         dict.fromkeys(en.sprite_id(j) for j in en.ids_of_type(t))),
               en.health(t), "$%02X" % en.flags(t),
               _region_link(rm, 7, en.handler(t)))
            for t in types)

        anchor = fam["name"].lower().replace(" ", "-")
        if fam.get("manual_name"):
            lead = ("<b>The manual calls it %s.</b> " % h(fam["manual_name"]))
        else:
            lead = "<b>The manual.</b> "
        manual = ("<p class='cap' style='margin:.6rem 0 0'>%s%s.</p>"
                  % (lead, fam["manual"])) if fam.get("manual") else ""
        badge = ("<span class='coined manualname'>manual: %s</span>"
                 % h(fam["manual_name"])) if fam.get("manual_name") else ""

        cards.append(f"""
<article class='foe' id='{h(anchor)}'>
<h3>{h(fam['name'])}<span class='coined'>name coined here</span>{badge}</h3>
<div class='split'>
<div class='foeart'>{''.join(figs)}</div>
<div>
<dl>
<dt>Hit points</dt><dd><span class='hp'>{hp_text}<i style='width:{max(3, min(96, max(hps)))}px'></i></span></dd>
<dt>Object types</dt><dd>{', '.join('$%02X' % t for t in types)}</dd>
<dt>Spawn ids</dt><dd>{len(ids)} &mdash; {', '.join('$%02X' % i for i in ids[:10])}{'&hellip;' if len(ids) > 10 else ''}</dd>
<dt>Handler</dt><dd>bank 7 {hlinks}</dd>
<dt>On being hit</dt><dd class='plain'>{flagwords}{(' &mdash; bank 1 ' + ', '.join(_region_link(rm, 1, a) for a in hit)) if hit else ''}</dd>
<dt>Placed</dt><dd>{total} on {len(where)} screen{'' if len(where) == 1 else 's'}</dd>
</dl>
<p><b>Why the name.</b> {fam['look']}</p>
<p><b>What the code does.</b> {fam['note']}</p>
{manual}
</div></div>
<div class='where'>{chips}</div>
<details style='margin-top:.9rem'><summary style='cursor:pointer;color:var(--dim);font-size:.85rem'>
The types, one row each</summary>
<div class='scrollx' style='margin-top:.6rem'><table><thead><tr><th>Type</th><th>Ids</th><th>Sprite</th><th>HP</th>
<th>Flags</th><th>Handler</th></tr></thead><tbody>{rows}</tbody></table></div>
<p class='cap' style='margin:.5rem 0 0'>Drawn with screen {pal_screen}'s sprite palettes
&mdash; {'palette ' if len(pal_used) == 1 else 'palettes '}{', '.join(str(p) for p in pal_used) or '&mdash;'}
of the four. Palettes 2 and 3 differ per screen, so these are one set of colours the ROM gives
this shape and not the only one.</p>
</details>
</article>""")

    # --- the per-screen table --------------------------------------------------------
    screen_rows = []
    for s in range(42):
        pl = en.placements(s)
        counts: dict[str, int] = {}
        for p in pl:
            fam = next((f["name"] for f in FAMILIES if en.type_of(p["id"]) in f["types"]), "?")
            counts[fam] = counts.get(fam, 0) + 1
        listing = ", ".join(
            "<a href='#%s'>%s</a>&nbsp;&times;%d" % (n.lower().replace(" ", "-"), h(n), c)
            for n, c in sorted(counts.items(), key=lambda kv: -kv[1]))
        screen_rows.append(
            "<tr><td class='n'>%d</td><td>%s</td><td class='n'>%d</td>"
            "<td class='n'>$%04X</td><td class='n'>$%04X</td><td style='font-size:13px'>%s</td></tr>"
            % (s, h(screen_label(s)), len(pl), en.record_addr(s), en.list_addr(s), listing))

    # --- the record-tiling table -----------------------------------------------------
    ext_rows = "".join(
        "<tr><td class='n'>$%04X&ndash;$%04X</td><td class='n'>%d</td><td>%s</td>"
        "<td class='n'>%s</td></tr>"
        % (a, b - 1, b - a, h(screen_label(s)),
           "&mdash;" if i == 0 or extents[i - 1][1] == a else "GAP")
        for i, (a, b, s) in enumerate(extents))

    biggest = max(range(42), key=lambda s: len(en.placements(s)))
    unplaced_handler = _region_link(rm, 7, en.handler(UNPLACED))
    placed_ids = {p["id"] for s in range(42) for p in en.placements(s)}
    unplaced_ids = [i for i in range(1, 98) if i not in placed_ids]
    unplaced_list = ", ".join("<code>$%02X</code>" % i for i in unplaced_ids)

    # The Scallop Gun's five launch arrays, read with the spawn id. Names for the nine shells
    # come from where each one sits, which is what the zero entries in the two velocity arrays
    # establish for four of them and the mirror flag for the rest.
    b7 = rm.rom[rm.meta["banks"][7]["offset"]:][:0x8000]
    SHELL = {0x1B: "floor", 0x1E: "ceiling", 0x18: "wall",
             0x21: "corner", 0x24: "corner", 0x27: "corner",
             0x2A: "corner", 0x2D: "corner", 0x30: "corner"}
    dir_rows = "".join(
        "<tr><td class='n'>$%02X</td><td class='n'>$%02X</td><td class='n'>$%02X</td>"
        "<td>%s%s</td><td class='n'>$%02X</td><td class='n'>$%02X</td><td class='n'>%d</td>"
        "<td class='n'>%+d, %+d</td></tr>"
        % (i, en.type_of(i), en.sprite_id(i),
           SHELL.get(en.sprite_id(i), "?"),
           ", mirrored" if en.handler(en.type_of(i)) == 0xC6F0 else "",
           b7[0xC654 - 0x8000 + i - 1], b7[0xC664 - 0x8000 + i - 1],
           b7[0xC674 - 0x8000 + i - 1],
           b7[0xC634 - 0x8000 + i - 1] - (256 if b7[0xC634 - 0x8000 + i - 1] > 127 else 0),
           b7[0xC644 - 0x8000 + i - 1] - (256 if b7[0xC644 - 0x8000 + i - 1] > 127 else 0))
        for i in range(1, 17))

    # ---------------------------------------------------------------- the drifting sphere
    #
    # Object type $23. It is not in this page's roster because this page's roster is bank 4's:
    # 52 spawn ids, types $86-$BA, every one of them negative and dispatched through $AA17 and
    # $AA4C. $BD55's other arm sends a *positive* type through $AA4D/$AA75, and bank 0 creates
    # this one on a timer. Reported by the project owner with a savestate; every address below
    # is read from the ROM. The five records here are drawn against blocks named by bank 1's
    # player CHR loader, because no keyed range covers any of them - see the page text.
    sphere_pal = en.sprite_palette(1)
    sphere_figs = "".join(
        "<figure><img alt='sprite $%02X' src='%s'><figcaption>$%02X</figcaption></figure>"
        % (sid, _abs_sprite(en, sid, False, 0xFE22, 11, 0xBD, sphere_pal, 4), sid)
        for sid in (0xBB, 0xBA, 0xB9))
    drop_fig = ("<figure><img alt='sprite $64' src='%s'><figcaption>$64</figcaption></figure>"
                % _abs_sprite(en, 0x64, True, 0xDF45, 16, 0xDF, sphere_pal, 4))
    other_fig = "".join(
        "<figure><img alt='sprite $%02X' src='%s'><figcaption>$%02X</figcaption></figure>"
        % (sid, _abs_sprite(en, sid, True, 0xFE22, 11, 0xBD, sphere_pal, 4), sid)
        for sid in (0x55, 0x56))
    planet_chips = "".join("<span class='planet'>%s</span>" % h(screen_label(i))
                           for i in range(13))

    # ------------------------------------------------------------------ the turret head
    #
    # Types $1C and $1D, positive again. The Magenta Cannon and the Scissor Jack are each an
    # indestructible column plus one of these, and this page had both families down as whole
    # creatures with 255 hit points. The head's records are covered by a keyed range, so these
    # are drawn the ordinary way.
    turret_figs = "".join(
        "<figure><img alt='sprite $%02X' src='%s'><figcaption>$%02X</figcaption></figure>"
        % (sid, _foe_sprite(en, sid, sphere_pal, 3), sid)
        for sid in (0x55, 0x56, 0x57, 0x58, 0x59, 0x5A, 0x5B, 0x5C))
    turret_section = f"""
<h2>The gun on top of two of the families above</h2>
<article class='foe' id='turret-head'>
<h3>Turret Head<span class='coined'>name coined here</span></h3>
<div class='split'>
<div class='foeart'>{turret_figs}</div>
<div>
<dl>
<dt>Hit points</dt><dd><span class='hp'>16 or 12<i style='width:16px'></i></span></dd>
<dt>Object types</dt><dd>$1C and $1D &mdash; positive, through <code>$AA4D</code>/<code>$AA75</code></dd>
<dt>Spawn ids</dt><dd class='plain'>none. A column creates it</dd>
<dt>Handler</dt><dd>bank 7 {_region_link(rm, 7, 0xC917, "$C917")}</dd>
<dt>Created by</dt><dd>bank 7 {_region_link(rm, 7, 0xCA30, "$CA30")} (Magenta Cannon) and
{_region_link(rm, 7, 0xCC2A, "$CC2A")} (Scissor Jack)</dd>
</dl>
<p><b>Two objects, one machine.</b> The Magenta Cannon and the Scissor Jack are not creatures with
255 hit points and a flag bit saying they cannot be hurt. They are <b>columns</b>, and the first
thing each does is take a free slot above its own, link the two through <code>$0422</code> in both
directions, and put one of these on top. <b>The head is what a shot kills</b> &mdash; 16 hit points
on a Magenta Cannon, 12 on a Scissor Jack, from the positive table at <code>$AB07</code>.</p>
<p><b>It rides at the height the column has reached, and the code says so in one subtraction.</b>
{_region_link(rm, 7, 0xC917, "$C917")} sets the head's Y to the column's Y minus <b>the column's
own sprite id minus <code>$57</code></b>. In the savestate the column is on sprite <code>$6E</code>,
so the offset is 23, and the two objects' Y positions are 396 and 373. The Scissor Jack's linkage
is irregular, so it gets a table instead: the three bytes at {_region_link(rm, 7, 0xC914, "$C914")}
are 25, 20 and 30.</p>
<p><b>The turning is a sprite id and a mirror bit.</b> Type <code>$1C</code> steps the four ids at
{_region_link(rm, 7, 0xCA18, "$CA18")} &mdash; <code>55 56 57 56</code> &mdash; against the flags at
<code>$CA1C</code>; type <code>$1D</code> steps the eight at <code>$CA20</code> against
<code>$CA28</code>. All of <code>$55</code>&ndash;<code>$5B</code> come out of one 30-tile block at
bank 1 <code>$E9E5</code>, which is why the two animations share frame <code>$57</code>.</p>
<p><b>Firing.</b> On the frames where the counter lines up and a slot is free, <code>$BCA6</code>
works out which side the pod is on &mdash; it leaves bit 6 of <code>$08</code> set when the pod is
to the right &mdash; and the shot goes 24 pixels that way with an X velocity high byte of <b>8</b>.
It is object type <code>$1B</code>, sprite <code>$5C</code>, the last figure above and tile
<code>$84</code> of the same block; {_region_link(rm, 7, 0xCC1E, "$CC1E")} counts its
<code>$0393,X</code> down from <code>$40</code> and removes it, so it lives 64 frames and crosses
about 512 pixels. Its entry in <code>$AB07</code> is 255, and <code>$88F3</code> spends that same
byte as the damage an object deals.</p>
</div></div>
</article>
<div class='callout' style='border-left-color:var(--good)'><b>Checked against the hardware, not by
eye.</b> Rebuilding these records from the ROM &mdash; the metasprite, the block, and the base tile
bank 1's screen loader filed for that sprite id's range &mdash; reproduces the savestate's OAM
exactly: <b>twelve entries for the head and six for the column, every tile, offset and attribute
byte</b>. The shot matches too, on tile and mirror, nine pixels along its own path, which is one
frame of the velocity the code gives it.</div>
<div class='callout'><b>What this cost, and it is the same cost twice.</b> The Magenta Cannon was
published as a <q>press</q> and the Scissor Jack's handler as one that <q>scans the object array
upward from its own slot before doing anything else</q>. Both descriptions were written from the
family's own base record and its own dispatch entry, and <b>both stop one instruction short of the
scan's purpose</b>, which is to find a slot for the gun. A roster built from one spawner will
describe half a machine and read as complete, because every number in it is right.</div>
"""
    sphere_section = f"""
<h2>The ones this page does not place</h2>
<p>Everything above is bank 4's: 52 spawn ids, object types <code>$86</code>&ndash;<code>$BA</code>,
<b>every one of them negative</b>. That is not the whole of the object dispatch.
{_region_link(rm, 7, 0xBD55, "$BD55")} has two arms, and the other one sends a <b>positive</b>
type through a second split table at <code>$AA4D</code>/<code>$AA75</code>. Most of what is in
there is machinery &mdash; shots, explosions, the things a pickup turns into. <b>Some of it is
not</b>, and nothing in bank 4 places any of it, which is why none of it has ever been on this
page. Two savestates from the project owner have turned up two cases so far: a creature the game
spawns on a timer, and <b>the half of two families above that does the shooting</b>.</p>

<article class='foe' id='drifting-sphere'>
<h3>Drifting Sphere<span class='coined'>name coined here</span><span class='coined manualname'>manual: Saucer Forcers</span></h3>
<div class='split'>
<div class='foeart'>{sphere_figs}</div>
<div>
<dl>
<dt>Hit points</dt><dd><span class='hp'>1<i style='width:3px'></i></span></dd>
<dt>Object type</dt><dd>$23 &mdash; positive, so it dispatches through <code>$AA4D</code>/<code>$AA75</code></dd>
<dt>Spawn ids</dt><dd class='plain'>none &mdash; bank 4's arrays never name it</dd>
<dt>Handler</dt><dd>bank 7 {_region_link(rm, 7, 0xBD85, "$BD85")}</dd>
<dt>Created by</dt><dd>bank 0 {_region_link(rm, 0, 0xA627, "$A663")}</dd>
<dt>Placed</dt><dd class='plain'>on the thirteen planet surfaces, three at a time at most</dd>
</dl>
<p><b>Why the name.</b> A sphere that splits across its equator: three frames &mdash; closed, ajar,
wide open &mdash; and the halves separate symmetrically because <b>each frame is one tile drawn
four times</b>: tile <code>$BD</code>, <code>$BE</code> or <code>$BF</code> at <code>&plusmn;4</code>
in both axes with the two mirror bits set to suit. The records are <code>$C6A8</code>,
<code>$C6B9</code> and <code>$C6CA</code>, four entries each.</p>
<p><b>What the code does.</b> {_region_link(rm, 7, 0xBD85, "$BD85")} opens
<code>LDA $5D / LSR / LSR / LSR / AND #$03</code> and indexes the four-byte table at
{_region_link(rm, 7, 0xBD81, "$BD81")} &mdash; <code>B9 BA BB B9</code> &mdash; so the frame is a
function of <b>the global frame counter</b>: every sphere on the screen opens and closes in step,
eight frames a step, and none of them has an animation byte of its own. It steers by the pod
through <code>$BAD4</code>, harder when the player is towing something and the bonus run is three
or more. Every 64 ticks it takes a free slot and calls <code>$D2CE</code> &mdash; type
<code>$15</code>, sprite <code>$33</code>, the same bolt the Scallop Guns fire. When its own
counter at <code>$0393,X</code> reaches <code>$10</code> it stops all of that, accelerates
sideways to the maximum <code>$B886</code> allows and <b>leaves</b>.</p>
</div></div>
<div class='where'>{planet_chips}</div>
</article>

<h3>Where it comes from, and what it leaves</h3>
<p>Bank 0 {_region_link(rm, 0, 0xA627, "$A663")} is the only thing in the ROM that writes
<code>#$23</code> into <code>$0317</code>. It refuses unless <code>$3B</code> is under
<code>$0D</code> &mdash; <b>the thirteen planet surfaces and nothing else</b> &mdash; then scans
slots <code>$17</code> to <code>$19</code> for a free one, so <b>three at a time is the ceiling</b>,
and hands the slot to {_region_link(rm, 0, 0xD49F, "$D49F")}, which puts it 32 pixels beyond the
camera edge at the pod's own height plus <code>($5B AND $7F) - $40</code>. It flies in from the
side.</p>
<div class='callout'><b>The gate is a timer, not an idle detector, and the difference is worth
stating.</b> The test at <code>$A643</code> is <code>LDA $5D / AND #$FE</code> &mdash; true twice
in every 256 frames. Past that there are two ways through: the player is towing something and the
bonus-run count <code>$6E AND $7F</code> is 3 or more, which spawns one outright; or
<code>($5E EOR $07) AND $03</code> is zero and <code>$5A</code> is positive. <code>$5E</code> is
the frame counter's high byte, so that is another window and not anything the player does.
<b>The only player-dependent term in the whole gate is <code>$5A</code></b>, the volatile RNG
&mdash; and four of that byte's eight addends are the controller bytes, so what a player is
pressing does feed the sign bit this branch reads. That is the mechanism. How it shows up in play
has not been measured here, and the project owner's report that these appear while idling is an
observation this page can explain a route for but has not verified.</div>
<div class='split' style='grid-template-columns:150px minmax(0,1fr)'>
<div class='foeart'>{drop_fig}{other_fig}</div>
<div>
<p><b>Shooting one leaves something to collect, and it is not the usual thing.</b> Bank 1
{_region_link(rm, 1, 0x88F3, "$88A4")} names this creature in an instruction:
<code>LDA $0317,X / CMP #$23</code>. Every other destructible drops sprite <code>$55</code> as
type <code>$24</code> &mdash; the star &mdash; and this one drops sprite <code>$64</code> as type
<code>$25</code>, the flat container. Both land in slots <code>$0B</code>&ndash;<code>$0E</code>,
which is below <code>$0F</code>, so both are drawn from the <b>low-slot</b> metasprite tables and
not the ones the roster above uses.</p>
<p><b>What each is worth is written twice, in two banks, keyed on two different bytes.</b> Bank 0
{_region_link(rm, 0, 0xA282, "$A282")} tests the <em>sprite id</em> against <code>$64</code>;
bank 1 {_region_link(rm, 1, 0x84FA, "$84FA")} tests the <em>object type</em> against
<code>$24</code>. They agree: the container is <code>#$25</code> into the score adder and
<code>$1F</code> added to weapon energy <code>$C9</code>, clamped at <code>$E0</code>; the star is
<code>#$50</code> and no energy. The score is BCD, so those are <b>25</b> and <b>50</b> points.
Two routines reaching the same answer from different bytes is why this one is not a reading of a
single instruction.</p>
</div></div>
<div class='callout' style='border-left-color:var(--good)'><b>Drawn against a block an uploader
names, and checked against the hardware.</b> No keyed range covers any of these five records, so
their tile numbers are absolute and this page will not draw such a record on a guess. The sheet is
named by bank 1's player CHR loader at {_region_link(rm, 1, 0x98F1, "$98F1")}: it sets PPU
<code>$0BD0</code> and uploads eleven tiles from <code>$FE22</code>, which is tiles
<code>$BD</code>&ndash;<code>$C7</code> &mdash; the sphere's three and the star's six. A savestate
of planet 2 from the project owner settles it from outside the ROM. Those 176 bytes are <b>byte
for byte</b> the live pattern table from tile <code>$BD</code>, and the four OAM entries for one
of the two spheres on that screen are tile <code>$BD</code> at exactly the offsets and mirror bits
the record holds. The same state corrected a block name: the sixteen tiles at <code>$DF45</code>
land at PPU <code>$0DF0</code>, not the <code>$0DE0</code> the loader last set, because the upload
before it was a single tile and the uploader leaves the address advanced. The container is the
last of those sixteen, tile <code>$EE</code>.</div>
"""

    body = f"""
<h1>Enemies</h1>
<p class='lede'>The ROM has no word for these. What it has is a list of one-byte ids per screen,
a stream of positions to go with them, two arrays turning an id into a sprite and an object
type, and &mdash; keyed on that type &mdash; a handler address, a starting hit-point count and a
byte of damage flags. Follow that chain and {placed_total} placed objects fall out across the
42 screens, in <b>{len(en.types())} types</b>. This page is those, drawn in the colours the game
gives them, with names invented here because the ROM supplies none.</p>

<div class='callout'><b>Every name on this page was made up by this project.</b>
The ROM stores no enemy names, and neither does any table in it. What the ROM fixes is the
grouping: types that share a handler, a tile block and a hit-point value are one creature here
because that is what the code treats as one creature. Each entry says which pixels its name was
taken from, so the naming can be disagreed with on the evidence. The game's manual does name five
kinds &mdash; Limpet Cannons, Saucer Forcers, Double-Barrelled Piston Pumpers, Crystal Snappers
and Mega-Gravity Planets &mdash; and it <b>draws each one beside its name</b>. <b>All five are
now placed</b>, from the illustrations and, for the last two, from savestates the project owner
supplied: Limpet Cannons are the Scallop Gun, Mega-Gravity Planets the Cobalt Ball, Crystal
Snappers the Piston Pump, Saucer Forcers the Drifting Sphere below, and Double-Barrelled Piston
Pumpers the Magenta Cannon. Those are matches of pictures to pixels, <b>not to a type byte</b>
&mdash; the ROM stores no name and nothing in it ties one to a handler. The names on this page
are left as they were coined, and where a name turned out to describe the wrong mechanism the
entry says so rather than quietly changing.</div>

<h2>How an enemy gets on screen</h2>
<p>Bank 0 <code>$90F7</code> sets the play screen up: it loads palette sets <code>$0A</code> and
<code>$0B</code>, uploads the sprite palettes at <code>$B903</code>, and then far-calls
<b>bank 4 entry 0</b>. That entry, {_region_link(rm, 4, 0x8024, "$8024")}, reads five parallel
42-byte arrays at {_region_link(rm, 4, 0x80F3, "$80F3")} with <code>LDY $3B</code> &mdash; the
screen selector &mdash; and copies this screen's id list into <code>$0460</code>, the array
<code>annotations/ram.json</code> already called <code>persistEnemyIds</code>.</p>
<p>From then on {_region_link(rm, 4, 0x81E7, "$81E7")} runs eight entries a frame, cycling
through the list forever. For each id it reads a position, checks it against the camera, and if
the object is near enough and its list entry is not zero it takes a free object slot from
<code>$17</code> to <code>$1E</code> and fills it in at {_region_link(rm, 4, 0x8369, "$8369")}:
sprite id from <code>$A25E</code>, object type from <code>$A2BF</code>, then a far call to
<b>bank 7 entry <code>$12</code></b> &mdash; {_region_link(rm, 7, 0xB7AD, "$B7AD")} &mdash;
which is the only place an enemy's hit points are ever set.</p>
<pre><code>$B7AD: LDY $0317,X        ; the object type
       BPL +              ; positive types use $AB07
       TYA / AND #$7F / TAY
       LDA $AB29,Y        ; the per-type starting hit points
       STA $0441,X</code></pre>
<p>A list entry of zero is skipped at <code>$8242</code>, and that is how a killed enemy stays
killed: bank 2 <code>$A21E</code> compresses the same <code>$0460</code> array one bit per enemy
into <code>$0633</code> onward, so the kill survives leaving the screen. Bank 7
{_region_link(rm, 7, 0xBD55, "$BD55")} then walks slots 1 to <code>$1E</code> once a frame and
enters each type's handler through <code>JMP ($0010)</code>.</p>

<h2>The placement stream, decoded</h2>
<p>The second of bank 4's split pointers hands {_region_link(rm, 4, 0x81EB, "$81EB")} a stream
of positions, and its format was recorded here as undecoded. It is:</p>
<pre><code>X lo, X hi, Y lo, Y hi, count,  dx1, dy1,  dx2, dy2,  ...  dx<i>n</i>, dy<i>n</i></code></pre>
<p>One id is consumed per object, so a group with a count of <i>n</i> covers <b>n + 1
consecutive ids</b> sharing one base position: the first at the position itself and the rest at
signed offsets from it. The count byte is not always present. <code>$C0</code> starts at 1 and
holds the last count read; the moment a count of zero appears, <code>$822C</code>'s
<code>BEQ</code> stops reading counts altogether and every later entry is four plain bytes. The
arithmetic that returns to the base position for each group member is
<code>$8218</code>: <code>TXA / ASL A / ADC #$05</code>, subtracted from <code>Y</code>.</p>
<div class='callout' style='border-left-color:var(--good)'><b>The evidence is that it closes,
and it closes everywhere.</b> Nothing in the ROM records where a screen's stream ends. Walking
exactly as many entries as the screen has ids finishes, for <b>{closes} of 42 screens</b>, on the
byte that the <em>other</em> pointer &mdash; <code>$8171</code>/<code>$819B</code> &mdash;
independently names as the start of that screen's id list. The thirty distinct records then
{'tile <code>$8417</code> to <code>$94C7</code> with no gap and no overlap' if tiles else 'do not tile'},
ending exactly where bank 4's copy of the RLE decompressor begins. Neither fact was used to
derive the format; both are what happens when the format is right.</div>
<div class='scrollx'><table><thead><tr><th>Record</th><th>Bytes</th><th>Screen</th><th>Joins</th></tr></thead>
<tbody>{ext_rows}</tbody></table></div>

<h2>The roster</h2>
<p class='cap'>Each shape is composed from its own metasprite record and drawn against the tile
block its sprite id maps to &mdash; the numbers in these records are relative to that block, not
indices into any sheet, which is what defeated every earlier attempt to identify them. See
GAME.md section 7. Colours are the real ones: sprite palettes 0 and 1 come from palette set
<code>$0A</code> at bank 0 <code>$F5C5</code>, palettes 2 and 3 from bytes <code>$12</code>&ndash;
<code>$17</code> of that screen's own 27-byte record in bank 2, and the metasprite's attribute
byte picks which of the four. Colour 0 is not drawn, because on a sprite it is not a colour.</p>
{''.join(cards)}

<h2>Sixteen ids, sixteen directions</h2>
<p>The Scallop Gun's firing routine {_region_link(rm, 7, 0xC684, "$C684")} takes a free slot and
then reads five parallel 16-entry arrays at
{_region_link(rm, 7, 0xC634, "$C634")}, <code>$C644</code>, <code>$C654</code>,
<code>$C664</code> and <code>$C674</code> &mdash; launch offset X and Y, velocity X and Y, and
the Y sign. The index is <code>$03B2,X</code> minus one.</p>
<div class='callout' style='border-left-color:var(--good)'><b>That index is the spawn id, and
this settles a question the annotation left open.</b> <code>annotations/regions/46-bank7-launch.json</code>
says of those arrays: <q>Whether the byte here is an item ID or a direction is not settled by
anything above.</q> It is the spawn id &mdash; bank 4 {_region_link(rm, 4, 0x8369, "$8369")}
opens <code>STA $03B2,X</code> with the id it is placing &mdash; and the sixteen Scallop Gun ids
are <code>$01</code>&ndash;<code>$10</code>, which is why the arrays are sixteen long.
<b>The table then checks itself three ways.</b> The two entries with zero X velocity are ids
<code>$01</code> and <code>$02</code>, the floor and ceiling shells, and their Y signs are
opposite. The two with zero Y velocity are <code>$0F</code> and <code>$10</code>, the two wall
shells. And every id whose type is the mirrored one takes its X sign from
<code>$0336,X</code> at <code>$C6E0</code> &mdash; except ids 1 and 2, which
<code>$C6D4</code> forces to zero, because a gun firing straight up has no sideways component to
mirror.</div>
<div class='scrollx'><table><thead><tr><th>Id</th><th>Type</th><th>Sprite</th><th>Shell</th><th>X vel</th>
<th>Y vel</th><th>Y sign</th><th>Launch offset</th></tr></thead><tbody>{dir_rows}</tbody></table></div>

<h2>What is in the tables and not in the game</h2>
<p>Bank 7's dispatch covers <code>$86</code> to <code>$BA</code>, 53 entries. Bank 4's array
holds 52 of them: <b><code>$96</code> is missing</b>, and it is a clean hole in an otherwise
unbroken run. Its handler is {unplaced_handler} and it decodes like any other. Nothing here
claims it is unreachable &mdash; this project has published that eight times and been wrong eight
times. What is claimed is narrower: <b>no entry in the 97-entry array at <code>$A2BF</code>
holds <code>$96</code></b>, so the screen spawner is not what creates one.</p>
<p>The other direction has a bigger hole. <b>{len(unplaced_ids)} of the 97 spawn ids appear in no
screen's list</b> &mdash; {unplaced_list}. Every one has a real sprite and a real type, and they
are not scattered: ten are Petal Mines and eight are Stalked Petals &mdash; the two families
with sixteen ids each, of which only six and eight are used &mdash; and the remaining two,
<code>$4F</code> and <code>$57</code>, are Boss launcher ids on a screen that uses thirteen of
its fifteen. Every family with a full set of facings has some it never needs. This is a statement about the 42
lists in bank 4 and nothing else &mdash; bank 7 creates objects of its own all through the
roster, and an id that no list names can still be reached that way.</p>

<h2>Which screen holds what</h2>
<p class='cap'>Screen {biggest} is the fullest at {len(en.placements(biggest))} objects. The
thirteen cyberzones and the two warp zones each hold exactly one entry, and the cyberzones' is at
X = 32,768, Y = 32,768 &mdash; far outside a room that is 1,024 pixels across. A cyberzone has an
enemy in its table and never on its screen.</p>
<div class='scrollx'><table><thead><tr><th>#</th><th>Screen</th><th>Objects</th><th>Stream</th><th>Ids</th>
<th>What</th></tr></thead><tbody>{''.join(screen_rows)}</tbody></table></div>

{sphere_section}

{turret_section}

<h2>What this page does not answer</h2>
<ul>
<li><b>Screen 26's sprites.</b> The four boss types draw sprite ids <code>$AF</code>&ndash;
<code>$B4</code>, and the keyed ranges bank 1's screen loader uses either do not cover them or
cover them with a block whose tiles the records index past the end of. Something else uploads the
end-game level's sprite graphics and this page has not found it, so those four are the roster's
only undrawn entries.</li>
<li><b>What the handlers mean.</b> Every handler address here is read from the dispatch table and
every routine decodes, but only the boss eye at {_region_link(rm, 7, 0xC063, "$C063")} has been
read end to end. The descriptions above quote the opening instructions and the constants; they
are not claims about how each enemy behaves in play.</li>
<li><b>The manual's five names</b> &mdash; <b>all five are now placed</b>, three from the
manual's labelled illustrations alone and two with a savestate to say which object in the ROM the
picture is. <b>None is tied to a type byte</b>, and a picture cannot do that: it takes a source
that cites addresses or a debugger session naming the type of a creature on screen, which is what
the savestates supplied. <b>Three earlier guesses were wrong</b> and all three were made the same
way, from what a word or a single frame suggested about a shape: the corrections are on the
Bellows Crab, the Petal Mine and the Magenta Cannon.</li>
<li><b>The rest of the record.</b> The placement stream and the id list account for every byte
of all thirty records, so there is no third field hiding in them &mdash; but nothing here says
what the base positions mean for an object that moves, and several types overwrite their own
position from their velocity arrays on the first frame.</li>
</ul>

<p style='margin-top:2rem'><a href='objects.html'>&larr; Objects</a> &middot;
<a href='planets.html'>The planets &rarr;</a></p>
"""
    return page("Enemies - Solar Jetman ROM map", "enemies.html", body)


# --------------------------------------------------------------------------- end-game level

ENDGAME_CSS = """
.eg{display:flex;gap:1.4rem;flex-wrap:wrap;align-items:flex-end;margin:1rem 0 1.6rem}
.eg figure{margin:0;text-align:center}
.eg figcaption{font-size:12px;color:var(--dim);margin-top:.35rem;line-height:1.35}
.eg img{image-rendering:pixelated;display:block;margin:0 auto}
.bosspic{border:1px solid var(--line);border-radius:10px;background:#000;padding:.5rem;
  display:inline-block;line-height:0;max-width:100%;overflow:auto}
.bosspic img{image-rendering:pixelated;max-width:100%;height:auto}
.wp td.n{text-align:right}
.wp tr.back td{color:var(--warm)}
"""

# One colour per end-game object type, so the layout picture and the tables agree. The names
# are this page's own, coined from what each handler does and nothing else.
ENDGAME_TYPE_COLOURS = {
    0xB4: "#f97316", 0xB5: "#38bdf8", 0xB6: "#64748b", 0xB7: "#facc15",
}
ENDGAME_TYPE_NAMES = {
    0xB4: "diagonal launcher", 0xB5: "leftward launcher",
    0xB6: "recycling launcher", 0xB7: "boss eye",
}


def _eg_sprite_uri(eg, sid: int, palette, scale: int = 3) -> str:
    """One end-game metasprite as a transparent PNG in this screen's own sprite palettes."""
    _, _, _, _, rows = eg.sprite(sid)
    return rgba_png_uri([[None if v == 0 else _nes(palette[v]) for v in row]
                         for row in rows], scale)


def _eg_boss_picture(eg, pm, scale: int = 3):
    """The boss arena: this screen's terrain with the five eyes composited onto it.

    Three separate things go into this picture and each is named so it can be argued with.
    The terrain is bank 3's layout for screen 26 through the same pipeline the planet maps
    use. The eyes are the metasprite record for sprite $B6 - the open frame - out of the
    pattern table bank 1 $9A1D fills. The *positions* are bank 4's placement stream, drawn at
    their own coordinates rather than laid out by eye, which is the whole point: the
    arrangement is the ROM's and not this page's. That is the lesson from the shield, where
    four frames bottom-aligned by hand read as evidence against a tile sheet that was right.
    """
    width, height, terrain = pm.pixels(ENDGAME_SCREEN)
    bg = pm.palette(ENDGAME_SCREEN)
    sp = eg.en.sprite_palette(ENDGAME_SCREEN)
    eyes = eg.eyes()
    w, hgt, ox, oy, rows = eg.sprite(0xB6)

    pad = 56
    x0 = max(0, min(e["x"] for e in eyes) - ox - pad)
    x1 = min(width, max(e["x"] for e in eyes) - ox + w + pad)
    y0 = max(0, min(e["y"] for e in eyes) - oy - pad)
    y1 = min(height, max(e["y"] for e in eyes) - oy + hgt + pad)

    pix = [[_nes(bg[terrain[y][x]]) for x in range(x0, x1)] for y in range(y0, y1)]
    for e in eyes:
        px, py = e["x"] - ox - x0, e["y"] - oy - y0
        for y in range(hgt):
            for x in range(w):
                v = rows[y][x]
                if v and 0 <= py + y < y1 - y0 and 0 <= px + x < x1 - x0:
                    pix[py + y][px + x] = _nes(sp[v])
    return rgb_png_uri(pix, scale), x0, y0, x1 - x0, y1 - y0


def _eg_layout_figure(eg, pm):
    """The whole 7,168-pixel stage, with every placement marked where the ROM puts it."""
    nfo = pm.info(ENDGAME_SCREEN)
    width, height, rows = pm.pixels(ENDGAME_SCREEN)
    palette = [_nes(c) for c in nfo["palette"]]
    marks, seen = [], {}
    for p in eg.placements():
        colour = ENDGAME_TYPE_COLOURS[p["type"]]
        seen[ENDGAME_TYPE_NAMES[p["type"]]] = colour
        marks.append(
            "<i class='mk' style='left:%.4f%%;top:%.4f%%;background:%s' "
            "title='#%d spawn id $%02X, type $%02X %s at (%s, %s) - $%04X'></i>"
            % (100 * p["x"] / width, 100 * p["y"] / height, colour, p["index"], p["id"],
               p["type"], h(ENDGAME_TYPE_NAMES[p["type"]]), "{:,}".format(p["x"]),
               "{:,}".format(p["y"]), p["addr"]))
    marks.append(
        "<i class='mk pod' style='left:%.4f%%;top:%.4f%%' title='ship start (%d, %d)'></i>"
        % (100 * nfo["pod_x"] / width, 100 * nfo["pod_y"] / height,
           nfo["pod_x"], nfo["pod_y"]))
    key = "".join("<span><i style='background:%s'></i>%s</span>" % (c, h(l))
                  for l, c in sorted(seen.items()))
    key += ("<span><i class='mk pod' style='position:static;margin:0;width:11px;height:11px'>"
            "</i>ship start</span>")
    figure = """<div class='mapunit'>
<div class='mapzoom'>
  <span style='color:var(--dim);font-size:.85rem'>Zoom</span>
  <button data-z='1'>1:1</button>
  <button data-z='0.5'>1:2</button>
  <button data-z='0.25'>1:4</button>
  <button data-z='fit' aria-pressed='true'>Fit width</button>
  <span style='color:var(--dim);font-size:.85rem'>&mdash; the stage is %s pixels wide, so 1:1
  is a long scroll; drag the panel's bottom edge to resize it</span>
</div>
<div class='mapbox'><div class='inner'><img class='mapimg' alt='the end-game level'
 width='%d' height='%d' src='%s'>%s</div></div>
<div class='key'>%s</div></div>""" % ("{:,}".format(width), width, height,
                                      indexed_png_uri(rows, palette), "".join(marks), key)
    return figure, nfo, width, height


ENDGAME_BODY = """<style>%(css)s</style>
<h1>The end-game level</h1>
<p class='lede'>Screen 26 is the one stage in this ROM that is not the game. The pod becomes a
ship the pad steers directly, the camera drags it right along a %(width)s-pixel tunnel, the A
button fires, rocks come at it, the walls are lethal, and at the far end five eyes open and shut
in a wall of rock. It has its own dispatch handler, its own player behaviour handler, its own
sprite tiles, its own music and its own way in &mdash; and every one of those is a single
address you can put against the bytes.</p>

<div class='callout'><b>How much of this is the ROM.</b> Every number on this page is read out of
an instruction or a table when the page is built, and the address it came from is printed beside
it. What is <i>not</i> claimed anywhere here is how the stage plays: whether a drain is
survivable, how long it takes, or what the tune is called. Those are claims about running the
game, and this project documents a ROM image.</div>

<h2>How you get in</h2>
<p>Bank 0 <code>$93C2</code> calls <code>$D899</code>, and that routine is the whole of the
test:</p>
<pre><code>$D899: LDY $DE / INY / BNE $D8A2      ; every bit of $DE set?
       LDY $DF / CPY #$F0              ; and the top four bits of $DF?
$D8A2: RTS</code></pre>
<p>Twelve Warpship pieces, eight bits in <code>$DE</code> and four in <code>$DF</code>. On the
equal path the caller runs a handful of instructions that between them set the stage up:</p>
<table><thead><tr><th>Where</th><th>What</th><th>Why it matters here</th></tr></thead><tbody>
<tr><td class='n'>$93CD</td><td><code>STA $3E</code> with 0</td><td>lives are zeroed &mdash;
after this there is nothing to lose a life <i>to</i></td></tr>
<tr><td class='n'>$93D3</td><td><code>STA $D1</code> with 0</td><td>no special weapon is
selected, which is also why bank 1 <code>$999B</code> skips the weapon's tiles</td></tr>
<tr><td class='n'>$93D9</td><td><code>LDA #$80 / STA $9A</code></td><td>bit 7 is the flag the
rest of the stage keys off: the CHR loader, the music, and <code>$8EE1</code>'s branch</td></tr>
<tr><td class='n'>$93DD</td><td><code>LDA #$1A / STA $3B</code></td><td>screen 26. The only
place in the ROM that names it as an immediate</td></tr>
<tr><td class='n'>$93E3</td><td><code>STA $E0</code> with 0</td><td>the autopilot's waypoint
index, back to entry 0</td></tr>
</tbody></table>
<p>Two more instructions finish the transformation, in the level-start routine at
<code>$F1E9</code>:</p>
<pre><code>$F1F1: LDA #$E0 / STA $C7 / STA $C9        ; fill the fuel tank and the weapon meter
$F212: LDA #$01 / LDX $3B / CPX #$1A / BNE $F221
$F21A: LDA #$2D / STA $0374 / LDA #$06     ; on screen 26 only
$F221: STA $0317</code></pre>
<p><b>That <code>LDA #$06</code> is the pod becoming the ship.</b> Object slot 0's type is
<code>$01</code> everywhere else in the game and <code>$06</code> here, and the type is what
picks the player's behaviour handler out of the eleven-entry table at <code>$BE18</code>. Entry
6 is <code>$C57A</code>. Everything about how the ship moves follows from that one byte.</p>

<h2>The stage</h2>
<p>%(width)s by %(height)s pixels &mdash; %(cols)d cells by %(rows)d. It is the widest and
flattest screen in the game, and the only one whose layout block is exactly
(width+1)&nbsp;&times;&nbsp;(height+1) bytes with nothing over. The ship starts at
(%(podx)d, %(pody)d), at the left-hand end.</p>
%(figure)s
%(sources)s

<h2>The controls</h2>
<p>The pod is a thrust-and-inertia machine: you point it and burn fuel to accelerate. The ship is
not. <code>$C57A</code> reads <code>$18</code> &mdash; the held-buttons mirror &mdash; and drives
the velocity itself, one axis at a time, with a hard cap and no fuel cost for moving.</p>
<table><thead><tr><th>Button</th><th>What $C57A does</th><th>Where</th></tr></thead><tbody>
<tr><td>Right</td><td>X sign byte 0, accelerate by $%(accel)02X/256 per frame, cap
$%(cap)02X.00 px/frame</td><td class='n'>$C592</td></tr>
<tr><td>Left</td><td>X sign byte $05, same acceleration and cap</td><td class='n'>$C588</td></tr>
<tr><td>Up</td><td>Y sign byte 0, cap $%(cap)02X.00 px/frame</td><td class='n'>$C5C7</td></tr>
<tr><td>Down</td><td>Y sign byte 1, same</td><td class='n'>$C5D4</td></tr>
<tr><td>neither, on an axis</td><td>that axis decelerates toward rest</td>
<td class='n'>$C5BC, $C5FE</td></tr>
<tr><td><b>A</b></td><td><code>LDA $19 / AND #$80</code> &mdash; the <i>newly pressed</i> mirror,
so it does not autofire. <code>$CC79</code> finds a free slot, and that slot becomes object type
$%(shottype)02X, sprite $%(shotsprite)02X, Y velocity zero, X velocity
<b>$%(shotspeed)02X.00 px/frame to the right</b></td><td class='n'>$C6FF</td></tr>
</tbody></table>
<p>Then <code>$C61E</code> onwards does something no other screen does to the player: it
<b>clamps the ship inside the camera window</b> &mdash; X to <code>scrollX + $%(wl)02X</code>
through <code>scrollX + $%(wl)02X + $%(ww)02X</code>, and Y to
<code>scrollY + $%(wt)02X</code> through <code>scrollY + $%(wt)02X + $%(wh)02X</code>. You
cannot fall behind the scroll and you cannot outrun it; the screen carries you.</p>
<p>The ship's sprite id is <code>$2D</code>, or <code>$2E</code> on alternate frames while any
direction is held (<code>$C609</code>). Object slot 0 is below <code>$0F</code>, so bank 1
<code>$8E96</code> takes the record from the low-slot table at <code>$AA1B</code>: sprite
<code>$2D</code> is <code>$AD9E</code>, which is the three-byte shorthand for <b>one 8&times;8
sprite, tile <code>$F1</code>, attribute <code>$41</code></b> &mdash; palette 1, flipped
horizontally. Palette 1 is the fixed sprite palette every screen gets,
<code>$0F $38 $27 $16</code>: pale yellow, orange, red-orange. A gold ship, one tile across.</p>
<div class='callout'><b>Where tile <code>$F1</code> comes from is not established, so the ship is
not drawn on this page.</b> The only upload in the ROM that covers it is bank 1
<code>$9992</code>, six tiles to PPU <code>$0EF0</code> chosen by <code>equippedWeapon</code>
&mdash; and <code>$999B</code> is <code>LDY $D1 / DEY / BMI</code>, which skips that upload when
the weapon index is zero, which <code>$93D3</code> has just made it. Searched and negative:
every <code>LDX #$0F / LDY #$10</code> and every <code>LDX #$0F / LDY #$00</code> pair in the
256 KB (none at all), and every <code>LDX #$0E / LDY #$F0</code> pair (exactly one, the weapon
upload above). So either something reaches PPU <code>$0EF0</code> by a route those searches do
not see, or the ship is drawn out of whatever the previous screen left in CHR RAM. This project
has published &ldquo;nothing reaches this&rdquo; eight times and been wrong eight times, so what
is asserted here is only that those three searches came back the way they did.</div>

<h2>What damages you, and by how much</h2>
<p>The fuel tank is <code>$C6</code>/<code>$C7</code>, sixteen bits, and <code>$F1F1</code>
fills it to <b>$E000, %(tank)s units</b> on the way in. It is the only meter that matters here:
lives are zero, so the frame the tank empties is the end of the run.</p>
<table><thead><tr><th>What</th><th>Cost</th><th>Of a full tank</th><th>Where</th></tr></thead>
<tbody>
<tr><td><b>Touching a wall</b></td><td><b>the whole tank</b> &mdash; both bytes stored zero</td>
<td class='n'>100%%</td><td class='n'>bank 0 $C72A</td></tr>
<tr><td>Touching a meteorite or an eye, shields down</td><td>$%(contact)02X off the <i>high</i>
byte, which is %(contactunits)s units</td><td class='n'>%(contactpct).1f%%</td>
<td class='n'>bank 1 $83E6</td></tr>
<tr><td>Touching one with shields up</td><td>nothing at all</td><td class='n'>0%%</td>
<td class='n'>bank 1 $83D3</td></tr>
<tr><td>Moving</td><td>nothing &mdash; the ship's movement is not thrust, and the per-frame
thrust charge at bank 7 <code>$866B</code> is not on its path</td><td class='n'>&mdash;</td>
<td class='n'>&mdash;</td></tr>
</tbody></table>
<p><b>The wall rule belongs to this stage and it is four instructions.</b> Bank 2's terrain
routine &mdash; entry <code>$1E</code> of that bank &mdash; clears <code>$DD</code> when it
starts and ORs a bit into it for each side it collided against. The ordinary game reads that as
a bounce. The ship's handler reads it as death:</p>
<pre><code>$C721: LDX #$00 / LDA #$02 / LDY #$1E / JSR $FFAC   ; bank 2's terrain collision
$C72A: LDA $DD / BEQ $C734
       LDA #$00 / STA $C7 / STA $C6                ; touched anything: tank to zero
$C734: RTS</code></pre>
<p>The game's ordinary speed-proportional wall drain at bank 2 <code>$8FEE</code> still runs
first &mdash; it scales the impact velocity by 16 with no shield and by 2 with one &mdash; but
on this screen what it subtracts makes no difference, because <code>$C72A</code> zeroes the pair
a few instructions later regardless.</p>
<p><b>The contact rule is the game's general one, and a flag byte picks the number.</b> Bank 1's
player-versus-object loop at <code>$8272</code> walks slots <code>$0F</code> to
<code>$1E</code>, and on a hit reads the <i>other</i> object's behaviour byte from
<code>$881D</code>. All four end-game types are <code>$84</code> or <code>$85</code>: bit 7 set,
bits 4 and 5 clear. Bits 4 and 5 are the contact-damage class and clear is the mild one &mdash;
<code>$83D3</code> returns without touching the tank when shields are up, and
<code>$83E6</code> takes $%(contact)02X off the high byte when they are not. A type carrying bit
4 or 5 would empty the tank outright on contact; none of these four does.</p>
<div class='callout'><b>Whether the shield can be raised in this stage at all has not been
established here.</b> Bank 0 <code>$C825</code> is what sets <code>$65</code>, and it sits
inside the <i>pod's</i> behaviour handler, which object type $06 never reaches; Down is a
steering button here. Both of those are in the disassembly. The step between them &mdash; that
no other writer sets <code>$65</code> on this screen &mdash; has not been checked exhaustively,
so it is not asserted.</div>
<p>One more thing happens on contact and is not damage: the meteorites <b>die</b>. Their
behaviour byte has bit 0 clear, so <code>$83B5</code> does <code>DEC $0441,X</code> on the
object the ship touched, their hit points are 1, it reaches zero, and the object is cleared. The
eyes' byte has bit 0 <i>set</i>, so touching an eye costs the same fuel and does the eye no harm
whatever.</p>

<h2>What is in the tunnel</h2>
<p>Bank 4's record for screen 26 places <b>%(nplace)d objects</b> &mdash; more than the sixteen
slots bank 4 uses, so they are not all resident at once &mdash; and there are four object types
between them:</p>
<table><thead><tr><th></th><th>Type</th><th></th><th>Placed</th><th>Spawn ids</th>
<th>Sprite ids</th><th>HP</th><th>Handler</th><th>Flags</th><th>Hit handler</th></tr></thead>
<tbody>%(kinds)s</tbody></table>
<p>The names in that table are this page's, coined from what each handler does, and each is one
sentence of code:</p>
<ul>
<li><b>$B6</b>, sprite id <code>$FF</code>, is <b>never drawn</b> &mdash; <code>$FF</code> is
the id bank 1 <code>$8922</code> tests for and skips. <code>$BFC0</code> waits until
<code>scrollX</code> passes its own X, then gives itself an X velocity of four and a fraction
with the volatile RNG byte <code>$5A</code> as the fraction, and sets its own sprite id to
<code>persistEnemyIds[$0393] + $56</code>. It is a launcher that becomes the thing it
launches.</li>
<li><b>$B5</b> (<code>$BFF6</code>) does the same but simpler: X velocity 2.00 with the sign
byte set, so it comes at the ship head-on.</li>
<li><b>$B4</b> (<code>$C032</code>) counts <code>$0422,X</code> up to <code>$10</code> first,
then leaves with both velocity high bytes at 2 and the X sign at 3 &mdash; a diagonal.</li>
<li>All three share a guard at <b><code>$C011</code></b>, and it is what ends the shooting
gallery: <code>LDA $4D / CMP #$%(spawnscroll)02X / BCC (return normally)</code>, then
<code>CMP #$%(arenascroll)02X</code> &mdash; once the camera's high byte reaches
<code>$%(arenascroll)02X</code>, which is scroll X %(arenax)s, the guard pulls the caller's
return address off the stack and jumps to <code>$B818</code> instead. Past that point nothing
new launches. <b>That is where the boss arena begins, written as a number.</b></li>
</ul>

<h3>The meteorites</h3>
<p>Five sizes, and the size <i>is</i> the sprite id. They are drawn from tiles
<code>$2D</code>&ndash;<code>$5C</code> of the sprite pattern table, which is exactly where the
copy loop described further down puts <b>the background</b> &mdash; the rocks flying at you are
made of the same tiles as the walls beside you.</p>
<div class='eg'>%(rocks)s</div>
<p>Shooting one runs custom hit handler 4, bank 1 <code>$8A92</code>, and it is Asteroids:</p>
<pre><code>$8A92: LDA $0374,X / SEC / SBC #$AF / STA $12 / BEQ (destroy)
       LDA #$AF / STA $0374,X          ; the survivor becomes the smallest
       LDA #$01 / STA $0441,X
       LDY #$07                        ; then fill $12 free slots among $17-$1E
       ... type $21, sprite $AF, this object's X and Y, health 1 ...</code></pre>
<p>So a shot never subtracts hit points from a rock. It reads the sprite id, and <b>sprite id
minus <code>$AF</code> is the number of fragments it breaks into</b>: the <code>$B3</code> in
the picture becomes an <code>$AF</code> plus four more <code>$AF</code>s, each of which takes
one more shot. Each fragment's direction comes from the six four-entry arrays at
<code>$8AF9</code>.</p>

<h2>The boss</h2>
<p>The boss is not an object. It is a shape in the terrain &mdash; the isolated mass at the
right-hand end of the layout above &mdash; with <b>five eyes</b> placed on it as ordinary
objects, all of spawn id <code>$5E</code> and object type <code>$B7</code>. This is that arena
as the ROM composes it:</p>
<div class='bosspic'><img src='%(boss)s' alt='the final boss' width='%(bw2)d'
 height='%(bh2)d'></div>
<p style='color:var(--dim);font-size:12px'>%(bw)d &times; %(bh)d pixels of screen 26 starting at
(%(bx)s, %(by)s), drawn at 3&times;. Terrain from bank 3 <code>$B716</code> through the same
pipeline the planet maps use; eyes from the metasprite record at bank 1 <code>$C388</code>, at
their own bank 4 coordinates. All five are shown open; in play each is independently shut or
open. Nothing about the arrangement is this page's invention &mdash; that is the point of
drawing it from the placement stream rather than by eye.</p>

<h3>One eye</h3>
<div class='eg'>%(eyeart)s</div>
<p>Bank 7 <code>$C063</code> is the whole of an eye. Its first act is a clamp:</p>
<pre><code>$C066: LDA $0441,X / CMP #$%(hptest)02X / BCC $C072 / LDA #$%(hp)02X / STA $0441,X</code></pre>
<p><code>BCC</code> is taken when the eye's health is <i>below</i> <code>$%(hptest)02X</code>, so
in the ordinary case the clamp does nothing, and otherwise it pins the value at <b>%(hpd)d</b>.
That agrees with the other end: bank 7's per-type starting hit points at <code>$AB29</code> give
type <code>$B7</code> exactly %(hpd)d, and bank 7 <code>$B7AD</code> is what writes it once when
the object is created.</p>
<p>The rest is a two-state cycle, and both states are gated on
<code>TXA / CLC / ADC $5D / AND #$%(stepmask)02X</code> &mdash; the eye's own slot number plus
the frame counter &mdash; so the five eyes update on different frames and never move in
step.</p>
<ol>
<li><b>Shut.</b> <code>INC $0403,X</code>, then <code>AND #$%(timermask)02X</code> on the
result: the eye opens on the tick the timer passes a multiple of $%(timerspan)02X. The timer is
then reloaded from the random-number generator &mdash; <code>TXA / AND #$01 / TAY /
LDA $005A,Y / AND #$%(timermask)02X</code>, which is <code>$5A</code> for even slots and
<code>$5B</code> for odd &mdash; so every opening after the first runs on a clock the player's
own input drives.</li>
<li><b>Opening.</b> <code>$0422,X</code> steps, masked <code>AND #$07</code>, and indexes the
eight sprite ids at <code>$C0B4</code>: <code>%(frames)s</code>. Three distinct frames, and five
of the eight steps draw the open one.</li>
</ol>

<h3>How much damage a shot does</h3>
<p>None, in the usual sense. The eye's behaviour byte is <code>$85</code> &mdash; bit 7 set
&mdash; so bank 1 <code>$88E2</code> routes the hit through custom handler 5 and the ordinary
subtract-and-clamp at <code>$88F3</code> never runs at all. Handler 5 is bank 1
<code>$8A7E</code>:</p>
<pre><code>$8A7E: LDA $0374,X / CMP #$%(open)02X / BNE $8A20   ; not the open frame? bounce, no damage
       LDY #$01 / STY $EC / DEY / STY $ED
       DEC $0441,X                          ; exactly one hit point
       BEQ (destroy) / RTS</code></pre>
<table><thead><tr><th></th><th></th><th>From</th></tr></thead><tbody>
<tr><td>Health per eye</td><td class='n'><b>%(hpd)d</b></td><td class='n'>bank 7 $AB29 entry
$B7, and the clamp at $C06D</td></tr>
<tr><td>Damage per shot</td><td class='n'><b>1</b></td><td class='n'><code>DEC $0441,X</code> at
$8A8C &mdash; the shot's own $0441 is never read</td></tr>
<tr><td>Shots to kill one eye</td><td class='n'><b>%(hpd)d</b></td><td class='n'>the two
above</td></tr>
<tr><td>Shots to kill the boss</td><td class='n'><b>%(allhp)d</b></td><td class='n'>five
eyes</td></tr>
<tr><td>When a shot counts</td><td>only while that eye's sprite id is $%(open)02X</td>
<td class='n'>the <code>CMP</code> at $8A81</td></tr>
</tbody></table>
<p>The shot itself is object type $%(shottype)02X with %(shothp)d hit points of its own, and
those hit points are what it would deal to anything on the ordinary damage path. Against an eye
they are not consulted, so <b>no weapon, upgrade or pod in the game changes how many shots the
boss takes</b>.</p>
<p>Two stores in that handler are worth flagging on their own. <code>STY $EC</code> and
<code>STY $ED</code> set an index and a counter that bank 0 reads at <code>$AD1B</code> and
<code>$AD20</code> as <code>LDA $ABE2,Y / STA $10 / LDA $ABE3,Y / STA $11</code> &mdash; through
sixteen bytes at <code>$ABE2</code> that are <b>one of the two remaining unclaimed stretches in
the whole 256 KB</b>. That gap's annotation says what would settle it: <i>what sets
<code>$EC</code> would settle it</i>. This is what sets <code>$EC</code>. It does not decode the
bytes and they are still not claimed here, but the reader now has a caller, and the caller is
the boss being hit.</p>

<h3>Winning</h3>
<p>The screen's own handler tests it once a frame, and the test is a type comparison rather than
a health one:</p>
<pre><code>$AC04: LDX #$00 / LDY #$04
       LDA $032E,Y / CMP #$06 / BCC (skip) / INX     ; $032E is objectType + $17
       DEY / BPL ...                                 ; slots $17-$1B, the five eyes
$AC14: JSR $AC04 / TXA / BNE (not yet)
       LDA $5D / AND #$1E / BNE (not this frame)
$AC20: ... the credits</code></pre>
<p>A destroyed eye has had its type cleared, so counting the slots whose type is still
<code>$06</code> or more counts the eyes still alive. When that count reaches zero &mdash; and
on one frame in sixteen, which is what the <code>AND #$1E</code> costs &mdash; the run falls
into <code>$AC20</code>, which tears the mode down, loads two palette sets, starts song
<code>$20</code> and ends <code>LDA #$FF / JMP $9EFE</code>. That is the ending.</p>
<p>Getting there needs one thing first. <code>$AA99</code> opens <code>BIT $9A / BVC</code>, so
<code>$AC14</code> is reached only once <b>bit 6</b> of <code>$9A</code> is set, and the one
instruction in the ROM that sets it is <code>$AAF4</code> &mdash; the last waypoint of the
autopilot below. The boss cannot be defeated until the ship has arrived.</p>

<h2>The autopilot</h2>
<p>Two parallel 26-entry tables at <code>$AB97</code> and <code>$ABB1</code> steer the ship when
you are not. <code>$AABD</code> reads the first as a camera X &mdash; <code>TAY / AND #$1F</code>
is the high byte and <code>TYA / AND #$E0</code> the low &mdash; and advances the index in
<code>$E0</code> when <code>scrollX</code> arrives there. The second table's low two bits become
the X drift and bits 2&ndash;3 the Y drift, expressed as the very same sign bytes the pad
produces: 1 is Right's, 2 or 3 is Left's, <code>$04</code> is Down's, <code>$08</code> or
<code>$0C</code> is Up's. <code>$AB1D</code> then applies them &mdash; but only on an axis the
pad is not touching, and to a cap of <b>$%(autocap)02X.00 px/frame</b> against the ship's own
$%(cap)02X.00. You always win the argument.</p>
<table class='wp'><thead><tr><th>#</th><th>$AB97</th><th>Camera X</th><th>$ABB1</th>
<th>X drift</th><th>Y drift</th></tr></thead><tbody>%(waypoints)s</tbody></table>
<p>The last entry is the one that matters. Its drift byte is <code>$00</code>, and
<code>$AADE</code> branches on that before storing anything: that arm clears both drifts, clears
object slot <code>$1E</code>, gives it a Y velocity, writes <code>$80</code> into
<code>$EB</code> and <code>$E0</code>, and finishes <code>LDA #$40 / ORA $9A / STA $9A</code>
&mdash; the arrival bit. From that frame on, the first thing <code>$AA99</code> does each frame
is call the boss-defeated check.</p>
<div class='callout'><b>%(backwards)d of the 26 waypoints step backwards in X</b> (marked in the
table), which means the index only advances if the camera returns to a position it has already
passed. The camera follows a ship that can move left inside its window, so that is possible;
whether it is what these entries are for has not been traced, and no reading of them is offered
here beyond what <code>$AABD</code> and <code>$AADB</code> literally do with the bytes.</div>

<h2>Where the sprites come from</h2>
<p>GAME.md carried this as open: <i>&ldquo;the four boss types draw sprite ids
$AF&ndash;$B4, which bank 1's keyed ranges either do not cover or cover with a block whose tiles
the records index past the end of. Something else uploads the end-game level's sprites and it
has not been found.&rdquo;</i> It is found, and it is the one place in the CHR loader that
mentions this screen:</p>
<pre><code>$99FA: LDA $3B / CMP #$1A / BEQ $9A01 / RTS       ; the tail of $98F1, the player CHR loader
$9A19: BIT $9A / BPL (skip)                       ; bit 7, set by $93D9
$9A1D: LDX #$00 / LDY #$00 / JSR $9B01            ; PPUADDR = $0000
       LDA #$C5 / STA $04 / LDA #$F4              ; bank 1 $F4C5
       LDX #$B2 / LDY #$01 / JSR $A4FC            ; RLE, %(chrtiles)d tiles
$9A33: LDX #$12 / LDY #$70                        ; then PPU $1270 upward...
       ... read 16 bytes, set PPUADDR to $02xx, write them straight back ...
$9A65: CPY #$D0 / BNE / CPX #$15 / BNE            ; ...as far as $15D0</code></pre>
<p>Two uploads, and the second is the interesting one. It copies <b>%(copyn)d tiles,
$%(copyfirst)02X to $%(copylast)02X, straight out of pattern table 1 into pattern table 0</b>
&mdash; the background into the sprites. That is why the meteorite records index tiles
<code>$2D</code>&ndash;<code>$5C</code>, why they have no keyed range and never needed one, and
why they look like the walls. The eyes and the ship's shot come out of the other upload, the
%(chrtiles)d tiles of <code>$F4C5</code>, whose own annotation had said only <i>&ldquo;uploaded
to PPU $0000 from $9A30&rdquo;</i>.</p>
<p>The music is picked by the same flag: <code>$90E6</code> is
<code>BIT $9A / BPL / LDA #$%(song)02X</code> just before <code>$D480</code>, so this screen
plays <b>song $%(song)02X</b>, number %(songn)d of the ROM's 34. Which tune that is has not been
identified here &mdash; see <a href='sound.html'>Sound</a> for why only one song in this ROM
has been.</p>

<h2>Every routine that belongs to this stage</h2>
<p>Reached only when <code>$3B</code> is 26, or reached generally but branching specifically on
it. This is the list; anything not on it is the ordinary game doing its ordinary job.</p>
<table><thead><tr><th>Address</th><th>What</th><th>How it is tied to screen 26</th></tr></thead>
<tbody>
<tr><td class='n'>bank 0 $93C2</td><td>the twelve-piece test and the entry sequence</td>
<td><code>LDA #$1A / STA $3B</code> at $93DD</td></tr>
<tr><td class='n'>bank 0 $D899</td><td>are all twelve Warpship pieces collected</td>
<td>the gate on that path</td></tr>
<tr><td class='n'>bank 0 $F212</td><td>makes object slot 0 type $06, sprite $2D</td>
<td><code>CPX #$1A / BNE</code></td></tr>
<tr><td class='n'>bank 0 $AA99</td><td>the screen handler: colour cycle, autopilot, arrival</td>
<td>entry 26 of the 42-way table at $A81A, used by no other screen</td></tr>
<tr><td class='n'>bank 0 $AAAE</td><td>expands one colour-ramp byte into a three-shade
palette</td><td>called only from $AAA7</td></tr>
<tr><td class='n'>bank 0 $AB1D</td><td>applies the autopilot's drift to slot 0</td>
<td>the tail of $AA99</td></tr>
<tr><td class='n'>bank 0 $AA82</td><td>the sixteen-byte colour ramp</td>
<td>read only at $AAAE</td></tr>
<tr><td class='n'>bank 0 $AB97 / $ABB1</td><td>the 26 waypoints and their drifts</td>
<td>read only at $AABD and $AADB</td></tr>
<tr><td class='n'>bank 0 $C57A</td><td>the ship: direct pad control, camera clamp, fire, and the
wall-death test</td><td>entry 6 of $BE18, and only screen 26 makes slot 0 type $06</td></tr>
<tr><td class='n'>bank 0 $AC04</td><td>counts the boss eyes still alive</td>
<td>reads slots $17&ndash;$1B</td></tr>
<tr><td class='n'>bank 0 $AC14</td><td>boss defeated: the guard, and the credits at $AC20</td>
<td>called only from $AAA4</td></tr>
<tr><td class='n'>bank 0 $90E6</td><td>picks song $%(song)02X</td>
<td><code>BIT $9A / BPL</code></td></tr>
<tr><td class='n'>bank 1 $99FA</td><td>the branch that loads this screen's sprites</td>
<td><code>CMP #$1A / BEQ</code></td></tr>
<tr><td class='n'>bank 1 $9A1D</td><td>decompresses $F4C5 to PPU $0000</td>
<td>gated on bit 7 of $9A</td></tr>
<tr><td class='n'>bank 1 $9A33</td><td>copies %(copyn)d background tiles into the sprite
table</td><td>the same gate</td></tr>
<tr><td class='n'>bank 1 $F4C5</td><td>the %(chrtiles)d tiles: the eyes and the ship's shot</td>
<td>its only reader is $9A30</td></tr>
<tr><td class='n'>bank 1 $8A92</td><td>custom hit handler 4: the meteorite split</td>
<td>reached only by types $B4&ndash;$B6, all of them end-game types</td></tr>
<tr><td class='n'>bank 1 $8A7E</td><td>custom hit handler 5: one hit point off an open eye</td>
<td>reached only by type $B7</td></tr>
<tr><td class='n'>bank 7 $BFC0</td><td>the recycling launcher, type $B6</td>
<td>only screen 26 places it</td></tr>
<tr><td class='n'>bank 7 $BFF6</td><td>the leftward launcher, type $B5</td>
<td>only screen 26 places it</td></tr>
<tr><td class='n'>bank 7 $C032</td><td>the diagonal launcher, type $B4</td>
<td>only screen 26 places it</td></tr>
<tr><td class='n'>bank 7 $C011</td><td>the shared guard that stops the launchers at the
arena</td><td>called by all three</td></tr>
<tr><td class='n'>bank 7 $C063</td><td>one boss eye</td>
<td>entry 183 of the negative-type dispatch; only screen 26 places type $B7</td></tr>
<tr><td class='n'>bank 7 $C0B4</td><td>the eight eye frames</td><td>read only at $C0AD</td></tr>
<tr><td class='n'>bank 2 $9886</td><td>the 27-byte screen record</td>
<td>entry 26 of $956E/$9598</td></tr>
<tr><td class='n'>bank 3 $B716</td><td>the 672-byte layout</td><td>entry 26 of $859A</td></tr>
<tr><td class='n'>bank 4 $93F0</td><td>the 197-byte placement record</td>
<td>entry 26 of $80F3</td></tr>
<tr><td class='n'>bank 0 $EFE1</td><td>the attribute map</td><td>entry 26 of $E1D5</td></tr>
</tbody></table>

<h2>Every placement, in the order bank 4 stores them</h2>
<table><thead><tr><th></th><th>#</th><th>Spawn id</th><th>Type</th><th>Sprite</th><th>X</th>
<th>Y</th><th>Record</th></tr></thead><tbody>%(places)s</tbody></table>

<h2>What is still open</h2>
<ul>
<li><b>Tile <code>$F1</code>, the ship itself.</b> Three searches, listed above, and none of
them finds an upload that fills it on this screen.</li>
<li><b>The sixteen bytes at bank 0 <code>$ABE2</code></b>, read at <code>$AD1B</code> with the
index <code>$8A7E</code> sets. One of the ROM's last two unclaimed stretches, and it sits in the
middle of this stage's own code.</li>
<li><b>The %(backwards)d backwards waypoints.</b></li>
<li><b>Whether the shield can be raised here at all.</b></li>
<li><b>Bank 2's item list for this screen is screen 25's.</b> The record's pointer at
<code>$A044</code> and its count of three are the ship-part cave's, byte for byte, and the three
items it names are a wormhole, a cave warp and a Warpship piece &mdash; none of which belongs in
a shooter. Whether they are ever placed has not been traced, and they are deliberately not
marked on the picture above.</li>
<li><b>Bank 0 <code>$9DFC</code>'s <code>CMP #$1A</code></b> is in the warp handler, and its
<code>+16</code> branch would send screen 26 to a screen 42 that does not exist. Nothing here
establishes that the branch is reachable.</li>
</ul>

<p style='margin-top:2rem'><a href='minigame.html'>&larr; The bonus minigame</a> &middot;
<a href='planets.html'>The planets &rarr;</a></p>
<script>
(function () {
  document.querySelectorAll('.mapunit').forEach(function (unit) {
    var img = unit.querySelector('.mapimg'), box = unit.querySelector('.mapbox');
    var w = img.width, btns = unit.querySelectorAll('.mapzoom button');
    function zoom(z) {
      var px = z === 'fit' ? Math.min(box.clientWidth - 2, w) : w * parseFloat(z);
      img.style.width = px + 'px';
      img.style.height = 'auto';
    }
    btns.forEach(function (b) {
      b.addEventListener('click', function () {
        btns.forEach(function (o) { o.setAttribute('aria-pressed', o === b ? 'true' : 'false'); });
        zoom(b.dataset.z);
      });
    });
    zoom('fit');
    addEventListener('resize', function () {
      var on = unit.querySelector('.mapzoom button[aria-pressed=true]');
      if (on && on.dataset.z === 'fit') { zoom('fit'); }
    });
  });
})();
</script>
"""


def build_endgame(rm: RomMap, pm) -> str:
    """Screen 26: the horizontal shooter behind twelve Warpship pieces."""
    en = Enemies(rm)
    eg = Endgame(rm, pm, en)
    o = eg.operand
    fig, nfo, width, height = _eg_layout_figure(eg, pm)
    sp = en.sprite_palette(ENDGAME_SCREEN)
    boss_uri, bx, by, bw, bh = _eg_boss_picture(eg, pm)
    waypoints = eg.waypoints()

    eye_art = "".join(
        "<figure><img src='%s' alt='eye frame $%02X' style='width:%dpx'>"
        "<figcaption><b>$%02X</b><br>%s</figcaption></figure>"
        % (_eg_sprite_uri(eg, sid, sp, 4), sid, eg.sprite(sid)[0] * 4, sid, h(label))
        for sid, label in ((0xB4, "shut"), (0xB5, "opening"),
                           (0xB6, "open - the only frame a shot counts on")))
    # sid - $AF is what $8A92 puts in $12: the number of fragments. Zero means the BEQ two
    # instructions earlier has already taken the destroy path, so say that rather than "0".
    rock_art = "".join(
        "<figure><img src='%s' alt='meteorite $%02X' style='width:%dpx'>"
        "<figcaption><b>$%02X</b><br>%d tiles<br>%s</figcaption></figure>"
        % (_eg_sprite_uri(eg, sid, sp, 3), sid, eg.sprite(sid)[0] * 3, sid,
           len(eg.metasprite(sid)[1]),
           "destroyed outright" if sid == 0xAF else "splits into %d" % (sid - 0xAF))
        for sid in ROCK_SPRITES)

    kinds = "".join(
        "<tr><td class='dot'><i style='background:%s'></i></td><td class='n'>$%02X</td>"
        "<td>%s</td><td class='n'>%d</td><td class='n'>%s</td><td class='n'>%s</td>"
        "<td class='n'>%d</td><td class='n'>bank 7 $%04X</td><td class='n'>$%02X</td>"
        "<td class='n'>bank 1 $%04X</td></tr>"
        % (ENDGAME_TYPE_COLOURS[k["type"]], k["type"], h(ENDGAME_TYPE_NAMES[k["type"]]),
           k["n"], ", ".join("$%02X" % i for i in k["ids"]),
           ", ".join("$%02X" % s for s in k["sprites"]), k["health"], k["handler"],
           k["flags"], en.hit_handler(k["type"]))
        for k in eg.kinds())

    wp = "".join(
        "<tr class='%s'><td class='n'>%d</td><td class='n'>$%02X</td><td class='n'>%s</td>"
        "<td class='n'>$%02X</td><td>%s</td><td>%s</td></tr>"
        % ("back" if i and w["x"] < waypoints[i - 1]["x"] else "",
           w["index"], w["byte"], "{:,}".format(w["x"]), w["drift"],
           w["dx"] or "&mdash;", w["dy"] or "&mdash;")
        for i, w in enumerate(waypoints))
    backwards = sum(1 for i, w in enumerate(waypoints)
                    if i and w["x"] < waypoints[i - 1]["x"])

    places = "".join(
        "<tr><td class='dot'><i style='background:%s'></i></td><td class='n'>%d</td>"
        "<td class='n'>$%02X</td><td class='n'>$%02X</td><td class='n'>$%02X</td>"
        "<td class='n'>%s</td><td class='n'>%s</td><td class='n'>$%04X</td></tr>"
        % (ENDGAME_TYPE_COLOURS[p["type"]], p["index"], p["id"], p["type"], p["sprite"],
           "{:,}".format(p["x"]), "{:,}".format(p["y"]), p["addr"])
        for p in eg.placements())

    tank = 0xE000
    contact = o("contact_bare") << 8

    body = ENDGAME_BODY % {
        "css": ENDGAME_CSS,
        "width": "{:,}".format(width), "height": "{:,}".format(height),
        "cols": nfo["cols"], "rows": nfo["rows"],
        "podx": nfo["pod_x"], "pody": nfo["pod_y"],
        "figure": fig, "sources": _sources(rm, pm, nfo),
        "accel": o("ship_accel"), "cap": o("ship_speed"), "autocap": o("auto_speed"),
        "shottype": o("shot_type"), "shotsprite": o("shot_sprite"),
        "shotspeed": o("shot_speed"), "shothp": en.health(o("shot_type")),
        "wl": o("window_left"), "ww": o("window_width"),
        "wt": o("window_top"), "wh": o("window_height"),
        "tank": "{:,}".format(tank), "contact": o("contact_bare"),
        "contactunits": "{:,}".format(contact), "contactpct": 100 * contact / tank,
        "nplace": len(eg.placements()), "kinds": kinds, "rocks": rock_art,
        "spawnscroll": o("spawn_scroll"), "arenascroll": o("arena_scroll"),
        "arenax": "{:,}".format(o("arena_scroll") * 256),
        "boss": boss_uri, "bw": bw, "bh": bh, "bw2": bw * 3, "bh2": bh * 3,
        "bx": "{:,}".format(bx), "by": "{:,}".format(by),
        "eyeart": eye_art,
        "hp": o("eye_hp"), "hptest": o("eye_hp_test"), "hpd": o("eye_hp"),
        "allhp": o("eye_hp") * 5, "open": o("eye_open_sprite"),
        "stepmask": o("eye_step_mask"), "timermask": o("eye_timer_mask"),
        "timerspan": o("eye_timer_mask") + 1,
        "frames": " ".join("$%02X" % f for f in eg.eye_frames()),
        "waypoints": wp, "backwards": backwards,
        "chrtiles": eg.chr_block_tiles(),
        "copyn": COPY_LAST_TILE - COPY_FIRST_TILE + 1,
        "copyfirst": COPY_FIRST_TILE, "copylast": COPY_LAST_TILE,
        "song": o("song"), "songn": o("song"),
        "places": places,
    }
    return page("The end-game level - Solar Jetman ROM map", "planets.html", body)


DEMO_CSS = """
.rt{margin:0 0 1.5rem}
.rt img{width:100%;image-rendering:pixelated;border:1px solid var(--line);display:block}
.rt figcaption{color:var(--dim);font-size:.83rem;margin-top:.4rem}
.wp{font-size:.8rem}
.wp td,.wp th{padding:2px 6px}
.key i{display:inline-block;width:11px;height:11px;border:1px solid var(--line);
  vertical-align:-1px;margin-right:.3rem}
"""


def _demo_route_figure(dm, screen: int, shrink: int = 8) -> str:
    """One planet, box-averaged to 1:8, with the route drawn over it.

    The picture is the strongest check this page has and it is worth saying exactly what it
    exercises: the layout, chunk, metatile and CHR chain that ``maps.py`` already draws
    everywhere else, plus **the waypoint decode and nothing else**. If the five-byte record
    were the wrong shape the line would cut through walls, because nothing here consults
    the terrain.
    """
    rows, wp = dm.route_image(screen, shrink)
    st = dm.route_stats(screen)
    uri = rgb_png_uri(rows, 1)
    return (
        "<figure class='rt'><img src='%s' alt='the demo route on planet %d'>"
        "<figcaption><b>Planet %d</b> (screen %d), %d&times;%d pixels shown at 1:%d. "
        "<span class='key'><i style='background:#58F898'></i>the pod's start, bytes 4-7 of "
        "the screen record &middot; <i style='background:#F83800'></i>the %d waypoints "
        "&middot; <i style='background:#FCFCFC'></i>the straight lines between them, which "
        "are drawn here and are <i>not</i> the path the pod flies</span></figcaption>"
        "</figure>" % (uri, st["planet"], st["planet"], screen, st["width"], st["height"],
                       shrink, st["n"]))


def build_demo(rm: RomMap, pm) -> str:
    """The title-screen demo: 88 waypoints and an autopilot that types on the controller."""
    dm = Demo(rm, pm)
    o = dm.operand
    legs = dm.cycle()
    stats = {leg["screen"]: dm.route_stats(leg["screen"]) for leg in legs}
    total_wp = sum(s["n"] for s in stats.values())
    total_bytes = sum(s["bytes"] for s in stats.values()) + 9
    span = ROUTE_END - SEARCH_KEYS

    cycle_rows = "".join(
        "<tr><td class='n'>%d</td><td class='n'>$%02X</td><td class='n'>%d</td>"
        "<td><a href='map%d.html'>Planet %d</a></td><td class='n'>$%02X</td>"
        "<td class='n'>$%04X</td><td class='n'>%d</td></tr>"
        % (leg["counter"], leg["index"], leg["screen"], leg["planet"], leg["planet"],
           leg["weapon"], leg["route"], stats[leg["screen"]]["n"])
        for leg in legs)

    route_rows = "".join(
        "<tr><td><a href='map%d.html'>Planet %d</a></td><td class='n'>%d</td>"
        "<td class='n'>$%04X</td><td class='n'>%d</td><td class='n'>%d</td>"
        "<td class='n'>%d&times;%d</td><td class='n'>%d, %d</td>"
        "<td class='n'>%+d, %+d</td><td class='n'>$%02X&ndash;$%02X</td></tr>"
        % (s["planet"], s["planet"], s["screen"], s["addr"], s["bytes"], s["n"],
           s["width"], s["height"], s["pod_x"], s["pod_y"],
           s["first_dx"], s["first_dy"], s["min_radius"], s["max_radius"])
        for s in (stats[leg["screen"]] for leg in legs))

    oct_rows = "".join(
        "<tr><td class='n'>%d</td><td>%s, %s</td><td class='n'>%d</td>"
        "<td class='n'>%d</td><td class='n'>%d</td></tr>"
        % (r["flags"], "left" if r["left"] else "right", "up" if r["up"] else "down",
           r["steep"], r["diagonal"], r["flat"])
        for r in dm.octants())

    bit_rows = "".join(
        "<tr><td class='n'>$%02X</td><td>%s</td><td>%s</td><td>%s</td></tr>"
        % (bit, h(name), h(BIT_MEANING[bit][0]), BIT_MEANING[bit][1])
        for bit, name in BUTTONS if bit in BIT_MEANING)

    wp_tables = "".join(
        "<div><h4>Planet %d &mdash; $%04X, %d records</h4><table class='wp'>"
        "<tr><th>#</th><th>Address</th><th>X</th><th>Y</th><th>Radius</th></tr>%s</table></div>"
        % (stats[leg["screen"]]["planet"], stats[leg["screen"]]["addr"],
           stats[leg["screen"]]["n"],
           "".join("<tr><td class='n'>%d</td><td class='n'>$%04X</td><td class='n'>%d</td>"
                   "<td class='n'>%d</td><td class='n'>$%02X</td></tr>"
                   % (w["index"], w["addr"], w["x"], w["y"], w["radius"])
                   for w in dm.route(leg["screen"])))
        for leg in legs)

    figures = "".join(_demo_route_figure(dm, leg["screen"]) for leg in legs)

    body = """<style>%(css)s</style>
<h1>The title-screen demo</h1>
<p class='lede'>Leave the title screen alone and the game flies itself. The demo is
<b>not a recording of button presses</b> &mdash; it is %(nwp)d waypoints in three lists of
five-byte records, and an autopilot in bank 6 that reads the pod's position, works out which way
to point, and then <i>writes the controller bytes itself</i>. Everything downstream of the pad
runs exactly as it does for a player, because as far as the rest of the engine is concerned a
player is what it has.</p>

<div class='callout'><b>A correction: <code>$050F</code> is not <code>soundOff</code>.</b>
This project's RAM map carried that name, and bit&nbsp;7 does silence the game &mdash; three
sites test it and skip, at <code>$90E1</code>, <code>$CC82</code> and <code>$F438</code>. But
four more sites read the same byte and not one of them is about sound: <code>$9500</code> runs
the autopilot, <code>$C8D1</code> arms the demo's shields, <code>$955D</code> sends the game back
to the title when the pod dies, and <code>$95C6</code> takes the demo's own death path. Bank 0
<code>$8463</code> sets it to <code>$%(flag)02X</code> on the way into a demo and
<code>$876E</code> clears it on the way into the planet information screen, which is the first
thing a real game does. It is the attract-mode flag. Silence is one of its effects, and naming
the byte after that effect is what hid the other four readers.</div>

<h2>The attract cycle</h2>
<p>The title screen's own counter runs out into bank 0 <code>$8445</code>, which is
<code>INC $0D / BEQ $8452</code> &mdash; a one-byte timer, so the wrap is what starts an attract
item. <code>$8452</code> then does <code>INC $0512</code> and a single <code>LSR</code>:</p>
<ul>
<li><b>Odd</b> &rarr; <code>$849E</code>, the animated sequence. It loads palette set
<code>$13</code>, far-calls bank 6's entries <code>$15</code> and <code>$18</code>, and steps a
frame number through <code>$A34A + 176 &times; frame</code> &mdash; a 16&times;11 grid of tile
numbers per frame.</li>
<li><b>Even</b> &rarr; a demo. <code>$0512 &gt;&gt; 1</code> indexes the two four-entry arrays
that overlap at <code>$844E</code>, the same shape as the mode dispatch at <code>$95F1</code>:
one entry into <code>currentMapId</code>, one into <code>equippedWeapon</code>. It also zeroes
<code>$0510</code>, sets <code>$050F</code>, and writes <code>#$%(upg)02X</code> into
<code>$DC</code> &mdash; bits&nbsp;7 and 6, which is the shield and the booster both delivered,
so the demo pod is better equipped than a new game's.</li>
</ul>
<p>Because <code>$0512</code> is incremented <i>before</i> the shift, the demo branch only ever
sees an even value, so index&nbsp;0 of both arrays is unreachable &mdash; which is just as well,
since the screen array's base <code>$844B</code> is the last byte of the <code>STA $3B</code>
above it. <code>CMP #$%(wrap)02X</code> resets the counter after index 3. So the two alternate,
and the demo works through three planets in turn:</p>
<table><tr><th><code>$0512</code></th><th>Index</th><th>Screen</th><th>Planet</th>
<th>Weapon</th><th>Route</th><th>Waypoints</th></tr>%(cycle)s</table>

<h2>Where the routes live</h2>
<p>Bank 6's entry&nbsp;9 opens by <b>searching</b> rather than indexing: <code>$81EE</code> walks
the three keys at <code>$802D</code> comparing each against <code>currentMapId</code> and takes
the matching pointer out of the split arrays at <code>$8030</code>/<code>$8033</code>. It is the
only lookup of that shape found in the ROM, and it is why only three screens can have a route
&mdash; the loop has no not-found path, so a fourth screen would run <code>Y</code> off the end.
The nine table bytes and the three blocks fill <code>$802D</code>&ndash;<code>$81ED</code>
exactly: %(bytes)d bytes, ending on the driver's own first instruction, which is the address the
bank's public entry table already names.</p>

<h3>The record</h3>
<p><code>$821E</code> builds the offset as <code>$0510 &times; 5</code> &mdash;
<code>ASL / ASL / CLC / ADC $0510</code> &mdash; and the driver then makes five
<code>LDA ($10),Y</code> reads in a row. Two build a 16-bit target X and two a 16-bit target Y;
the fifth is compared at <code>$82AA</code> against <code>|dx| + |dy|</code>, and when the sum is
below it <code>$82AE</code> does <code>INC $0510</code> and re-enters. So the record is
<b>X, Y, arrival radius</b>, and every block divides by five with nothing over.</p>
<table><tr><th>Planet</th><th>Screen</th><th>Address</th><th>Bytes</th><th>Waypoints</th>
<th>Map</th><th>Pod starts at</th><th>First waypoint, relative</th><th>Radii</th></tr>
%(routes)s</table>
<p>Three things check the decode and none of them was arranged for. Every block is a whole
number of records. Every one of the %(nwp)d waypoints falls inside its own planet's surface,
which four random bytes per record would not. And the first waypoint of each route sits within
about a tile and a half of the pod's own starting position, taken from bytes 4&ndash;7 of a
27-byte screen record in a different bank that this page never touches.</p>

<h2>Drawing them</h2>
<p>And then there is the fourth check, which is to draw it. Each planet below is composed from the ROM the way
every other map on this site is, box-averaged to 1:8 so the ground keeps its texture, with the
route drawn on top. <b>Nothing in the drawing consults the terrain</b> &mdash; the waypoints are
plotted where their bytes say &mdash; so the fact that all three routes stay inside open space,
thread the gaps between formations and dive down the shafts is evidence about the record layout
and not about the renderer.</p>
%(figures)s
<p class='cap'>The white lines are straight segments between consecutive waypoints, drawn to make
the order readable. The pod does not fly them: it is under gravity and thrust the whole time and
the real trajectory sags between targets, which is part of what the arrival radius is for.</p>

<h2>How it steers</h2>
<p>The driver's whole output is four stores into <code>$18</code> and two into <code>$19</code>.
These are the bits it sets and the code it is driving:</p>
<table><tr><th>Bit</th><th>Button</th><th>Effect</th><th>Read by</th></tr>%(bits)s</table>

<h3>Which way to point</h3>
<p><code>$8431</code> reduces the vector to the target to one of eight compass directions. It
records the two signs in <code>$13</code> &mdash; bit&nbsp;1 for a target to the left,
bit&nbsp;0 for one above &mdash; and then splits each quadrant three ways by comparing
<code>|dx|</code> and <code>|dy|</code> against each other and against twice each other. Two of
the three arms compute their answer (<code>($13 &amp; 2) &times; 2 + 2</code> and
<code>(($13 &amp; 1) ^ 1) &times; 4</code>); the diagonal arm reads the four bytes at
<code>$84C0</code>. Put the three arms side by side and the numbering resolves into an ordinary
compass with 0 at the top, which is a check on the <code>$84C0</code> table that nothing about
those four bytes gives away on its own:</p>
<table><tr><th><code>$13</code></th><th>Target is</th><th>Mostly vertical</th><th>Diagonal</th>
<th>Mostly horizontal</th></tr>%(octants)s</table>
<p>The pod's facing is a 5-bit value in its sprite ID, masked <code>AND #$%(fmask)02X</code> at
<code>$C925</code>, so there are 32 of them; the autopilot multiplies its octant by four and can
therefore only ever aim at eight. <code>$82D4</code> compares that against the current facing and
presses Left or Right &mdash; one step a frame, exactly as a player's press would &mdash; until
the two agree.</p>

<h3>When to thrust, and when to turn round</h3>
<p><code>$83D5</code> is the interesting half. It builds <code>|dx| + |dy|</code> as the
distance, then checks <code>$13</code> against <code>$C0</code>: bits&nbsp;7 and 6 were
exclusive-ORed with the pod's two velocity sign flags at <code>$0336</code> and
<code>$0355</code> back at <code>$8285</code>, so <code>$C0</code> means <b>the pod is already
moving toward the target on both axes</b>. Only then does it add the two velocity components,
and only if their sum is at least <code>#$%(bfloor)02X</code>. It shifts that speed right twice
and compares it with the distance. If a quarter of the speed exceeds the distance the carry comes
back set, and <code>$82C0</code> takes the other arm: <code>#$%(turn)02X</code> minus the octant
step, masked &mdash; <b>half a turn</b>. The autopilot brakes by pointing the pod backwards and
thrusting, which is how a human plays this game too.</p>
<p>What it holds while turning is chosen per screen, and the three legs are not the same:</p>
<ul>
<li><b>Towing something</b> (<code>carriedObject</code> non-zero) &rarr;
<code>ORA #$%(tboost)02X</code>: thrust and booster.</li>
<li><b>Screen %(scoast)d</b> &rarr; nothing added at all. It coasts through its turns.</li>
<li><b>Screen %(splain)d</b> &rarr; <code>ORA #$%(tplain)02X</code>: thrust without the
booster.</li>
<li><b>Otherwise</b> &rarr; <code>ORA #$%(tboost)02X</code>.</li>
</ul>
<p>The booster bit only does anything because of the <code>#$%(upg)02X</code> written into
<code>$DC</code> at demo start: bank 7 <code>$8691</code> tests bit&nbsp;6 of that byte before it
will look at Select at all, and when it does the thrust costs <code>$10</code> of fuel a frame
instead of <code>$02</code>.</p>

<h2>Shields, in two banks</h2>
<p>The demo raises its own shields, and the logic is split. Bank 0 <code>$C8D1</code> sits in the
pod's per-frame handler behind <code>LDA $050F / BEQ</code>, so it is demo-only code: it walks
one object slot per two frames through slots 15&ndash;30, far-calls bank 7 for the distance, and
if anything is inside <code>#$%(near)02X</code> it writes <code>#$%(sframes)02X</code> into
<code>$0511</code>. Bank 6 <code>$8208</code> spends it: while the counter is at or above
<code>#$%(sthr)02X</code> it ORs <code>#$%(sup)02X</code> &mdash; Down &mdash; into the
newly-pressed byte, and once it reaches zero it ORs <code>#$%(sdown)02X</code> &mdash; Up. So the
demo holds the shield up for three frames when something comes near and drops it again, and the
whole thing is skipped while it is towing, because shields and the tow beam are mutually
exclusive.</p>

<h2>Firing</h2>
<p><code>$832E</code> is one check every 32 frames: <code>LDA $5D / AND #$%(fire)02X / BNE</code>
to leave, then four <code>ROL</code>s of the frame counter plus <code>#$17</code> to pick a
slot. Because only the top three bits of the counter survive the mask, that walks object slots
23 to 30 and back in 256 frames &mdash; one per check, all eight per sweep. If the slot holds a
type of <code>#$%(ftype)02X</code> or more it presses A, with Select on alternate sweeps
(<code>#$%(fa)02X</code> or <code>#$%(faB)02X</code>). This store is a plain <code>STA $19</code>
rather than an <code>ORA</code>, so on the one frame in 32 where the demo shoots, a shield press
computed earlier in the same routine is overwritten.</p>

<h2>How it ends</h2>
<p>Two ways, both in bank 0's per-frame body:</p>
<ul>
<li><b>A button.</b> <code>$9505</code> is <code>LDA $19 / BEQ</code> &mdash; anything newly
pressed, on either pad, jumps to <code>$923A</code>, which clears <code>$DC</code>,
<code>$D1</code> and all 31 object slots and goes back to the title screen. The autopilot's own
writes cannot trigger it because they happen after this test, in the call it guards.</li>
<li><b>The pod dies.</b> <code>$955D</code> tests the flag again and then object&nbsp;0's type
for exactly <code>#$%(dead)02X</code>, the ejected Jetman. Same exit.</li>
</ul>

<h2>What this page does not claim</h2>
<ul>
<li><b>That a demo ever finishes its route.</b> Nothing bounds <code>$0510</code>:
<code>$82AE</code> is a bare <code>INC</code> and the driver re-enters with no comparison against
a count. Past the last record it would read the next block's bytes as waypoints, and past
index&nbsp;51 the <code>&times;5</code> would wrap <code>Y</code> altogether. Whether a run gets
that far is a question about play and the bytes do not answer it.</li>
<li><b>What <code>$A8</code>&ndash;<code>$B7</code> holds during a demo.</b> The shield check at
<code>$C8DD</code> compares each of those sixteen bytes against its own index and skips the
proximity test unless all sixteen match. Bank 2 <code>$F5C8</code> reads the same array while
drawing the status bar. What the comparison is testing for has not been established.</li>
<li><b>That the routes are good, or winnable.</b> They are what the bytes say. How far a pod
actually gets down one of them is not in the ROM.</li>
</ul>

<h2>The waypoints</h2>
<p>All %(nwp)d of them, as the driver reads them.</p>
<div class='msgrid' style='display:flex;gap:2rem;flex-wrap:wrap;align-items:flex-start'>
%(wps)s</div>

<p style='margin-top:2rem'><a href='planets.html'>&larr; The planets</a> &middot;
<a href='endgame.html'>The end-game level &rarr;</a></p>
""" % {
        "css": DEMO_CSS,
        "nwp": total_wp, "bytes": total_bytes,
        "flag": o("flag_on"), "upg": o("upgrades"), "wrap": o("cycle_wrap"),
        "cycle": cycle_rows, "routes": route_rows, "figures": figures,
        "bits": bit_rows, "octants": oct_rows,
        "fmask": o("facing_mask"), "bfloor": o("brake_floor"), "turn": o("turn_full"),
        "tboost": o("thrust_boost"), "tplain": o("thrust_plain"),
        "scoast": o("screen_noboost"), "splain": o("screen_plain"),
        "near": o("near"), "sframes": o("shield_frames"), "sthr": o("shield_threshold"),
        "sup": o("shields_up"), "sdown": o("shields_down"),
        "fire": o("fire_mask"), "ftype": o("fire_type"),
        "fa": o("fire_a"), "faB": o("fire_a_boost"), "dead": o("dead_type"),
        "wps": wp_tables,
    }
    assert span == total_bytes, "the search table and its three routes no longer tile"
    return page("The title-screen demo - Solar Jetman ROM map", "planets.html", body)


def build_site(rm: RomMap, root, out_dir) -> list:
    out_dir.mkdir(exist_ok=True)
    written = []

    def emit(name: str, content: str) -> None:
        (out_dir / name).write_text(content, encoding="utf-8")
        written.append(name)

    emit("index.html", build_index(rm))
    emit("code.html", build_code(rm))
    emit("text.html", build_text(rm, root))
    emit("graphics.html", build_graphics(rm, root))
    emit("sound.html", build_sound(rm, root))
    emit("planets.html", build_planets(rm))
    pm = PlanetMap(rm)
    approach = Approach(rm)
    for planet in range(1, 14):
        emit("map%d.html" % planet, build_map(rm, pm, approach, planet))
    emit("warpzones.html", build_warpzones(rm, pm, approach))
    emit("cyberzones.html", build_cyberzones(rm, pm, approach))
    emit("minigame.html", build_minigame(rm))
    emit("endgame.html", build_endgame(rm, pm))
    emit("demo.html", build_demo(rm, pm))
    emit("objects.html", build_objects(rm, pm, approach))
    emit("enemies.html", build_enemies(rm, pm))
    emit("shop.html", build_shop(rm))
    emit("equipment.html", build_equipment(rm, pm))
    emit("password.html", build_password(rm))
    emit("ram.html", build_ram(rm, root))
    for meta in rm.meta["banks"]:
        emit(f"bank{meta['index']}.html", build_bank(rm, meta["index"]))
    emit("rom.json", render_json(rm))
    return written
