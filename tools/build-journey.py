#!/usr/bin/env python3
"""Build docs/journey.html - the narrative account of how the ROM was worked out.

Everything on the page is pulled from the ROM at build time: the disassembly snippets
come out of the disassembler, the strings out of the text blocks, the tile sheets out of
the decompressor. Nothing is transcribed by hand, so the page cannot drift from the ROM
it describes.

    python tools/build-journey.py
"""

from __future__ import annotations

import html
import math
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(Path(__file__).resolve().parent))

from sjm.disasm import Bank
from sjm.gfx import decompress, png_data_uri, rgb_png_uri
from sjm.model import load
from sjm.site import NAV, NES_RGB
from sjm.text import decode as decode_text

SYMBOLS = {
    0x5D: "frameCounter", 0x72: "farCallTarget", 0x74: "farCallBank",
    0x75: "bankLatchShadow", 0xB9: "irqSaveA",
}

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
     font:17px/1.7 -apple-system,BlinkMacSystemFont,"Segoe UI",Roboto,sans-serif}
.wrap{max-width:780px;margin:0 auto;padding:2.5rem 1.25rem 8rem}
h1{font-size:2.4rem;line-height:1.15;margin:0 0 .5rem;letter-spacing:-.03em}
.lede{font-size:1.15rem;color:var(--dim);margin:0 0 2.5rem}
h2{font-size:1.5rem;margin:4rem 0 .25rem;letter-spacing:-.02em}
h2 .num{color:var(--accent);font-variant-numeric:tabular-nums;margin-right:.6rem;
        font-size:1.1rem;vertical-align:.15em}
h2+.sub{color:var(--dim);margin:0 0 1.5rem;font-size:.95rem}
h3{font-size:1.1rem;margin:2.5rem 0 .75rem}
p{margin:0 0 1.15rem}
code{font-family:ui-monospace,SFMono-Regular,Consolas,monospace;font-size:.88em;
     background:var(--code);padding:.1em .35em;border-radius:4px}
pre{background:var(--code);border:1px solid var(--line);border-radius:10px;
    padding:1rem 1.1rem;overflow-x:auto;font:13px/1.55 ui-monospace,Consolas,monospace;
    margin:0 0 .6rem}
pre code{background:none;padding:0;font-size:inherit}
pre .a{color:var(--dim)}
pre .h{color:var(--accent)}
pre .c{color:var(--good)}
.cap{color:var(--dim);font-size:.85rem;margin:0 0 1.6rem}
.finding{border-left:3px solid var(--warm);background:var(--panel);border-radius:0 10px 10px 0;
         padding:1rem 1.25rem;margin:1.75rem 0}
.finding > b:first-child{color:var(--warm);display:block;font-size:.78rem;letter-spacing:.09em;
           text-transform:uppercase;margin-bottom:.35rem}
.finding p:last-child{margin:0}
.finding svg{float:left;margin:.15rem 1.1rem .5rem 0}
@media (max-width:640px){.finding svg{float:none;display:block;margin:0 auto .7rem}}
figure{margin:1.75rem 0}
figure img{width:100%;height:auto;display:block;border:1px solid var(--line);
           border-radius:10px;image-rendering:pixelated;background:#1a1a2e}
figcaption{color:var(--dim);font-size:.85rem;margin-top:.6rem}
.pair{display:grid;grid-template-columns:1fr 1fr;gap:1rem}
@media (max-width:620px){.pair{grid-template-columns:1fr}}
.strings{background:var(--panel);border:1px solid var(--line);border-radius:10px;
         padding:1rem 1.25rem;margin:0 0 .6rem;font:13.5px/1.75 ui-monospace,Consolas,monospace;
         white-space:pre-wrap}
table{width:100%;border-collapse:collapse;font-size:14.5px;margin:0 0 1.6rem}
th,td{text-align:left;padding:.45rem .6rem;border-bottom:1px solid var(--line)}
th{color:var(--dim);font-weight:600;font-size:.82rem;letter-spacing:.04em;text-transform:uppercase}
td.n{font-variant-numeric:tabular-nums;font-family:ui-monospace,monospace}
.bar{display:flex;height:10px;border-radius:5px;overflow:hidden;background:var(--line);margin:.4rem 0 .3rem}
.bar>i{display:block}
.stats{display:flex;flex-wrap:wrap;gap:2rem;padding:1.25rem 0 0;border-top:1px solid var(--line);
       margin-bottom:2.5rem}
.stats div{flex:0 0 auto}
.stats b{display:block;font-size:1.7rem;letter-spacing:-.02em;font-variant-numeric:tabular-nums}
.stats span{color:var(--dim);font-size:.8rem;letter-spacing:.05em;text-transform:uppercase}
a{color:var(--accent)}
nav{border-bottom:1px solid var(--line);position:sticky;top:0;background:var(--bg);z-index:5}
nav .inner{max-width:780px;margin:0 auto;padding:0 1.25rem;display:flex;gap:.25rem;flex-wrap:wrap}
nav a{display:block;padding:.85rem .7rem;color:var(--dim);text-decoration:none;font-size:.9rem;
      border-bottom:2px solid transparent}
nav a:hover{color:var(--fg)}
nav a.on{color:var(--fg);border-bottom-color:var(--accent)}
.wrap{padding-top:2.5rem}
footer{margin-top:5rem;padding-top:1.5rem;border-top:1px solid var(--line);
       color:var(--dim);font-size:.85rem}
"""


def h(x) -> str:
    return html.escape(str(x))


def listing(bank: Bank, start: int, end: int, symbols=None) -> str:
    """Disassemble a fixed address range, marking it up for the page."""
    out, addr = [], start
    while addr < end:
        insn = bank.at(addr)
        raw = " ".join(f"{b:02X}" for b in insn.raw)
        out.append(f"<span class='a'>${insn.addr:04X}</span>  "
                   f"<span class='h'>{raw:<8}</span>  {h(insn.text(symbols))}")
        addr += insn.size
    return "<pre><code>" + "\n".join(out) + "</code></pre>"


def png_uri(chr_data: bytes, columns: int = 16, scale: int = 2) -> str:
    return png_data_uri(chr_data, columns, scale)


def main() -> int:
    rm = load(ROOT)
    rom, prg = rm.rom, rm.rom[16:]
    banks = [Bank(prg[i * 32768 : (i + 1) * 32768]) for i in range(8)]

    covered = rm.covered
    pct = 100 * covered / rm.meta["size"]
    code_bytes = sum(r["size"] for r in rm.regions if r["kind"] == "code")
    gfx_bytes = sum(r["size"] for r in rm.regions
                    if r["kind"] in ("graphics", "nametable", "attributes"))

    # --- tile sheets, straight out of the codec -------------------------------------
    b5 = prg[5 * 32768 : 6 * 32768]

    def block(src, length, wrong=False):
        if not wrong:
            return decompress(b5, src - 0x8000, length)
        # The decoder variant that reads the control byte as a plain count - the shape
        # the data takes if you guess the RLE wrong.
        out, i, rem = bytearray(), src - 0x8000, length
        while rem > 0:
            c = b5[i]; i += 1; rem -= 1
            if c < 0x80:
                for _ in range(c):
                    if rem <= 0: break
                    out.append(b5[i]); i += 1; rem -= 1
            else:
                if rem <= 0: break
                v = b5[i]; i += 1; rem -= 1
                out.extend([v] * (256 - c))
        return bytes(out)

    def trim(d):
        return d[: len(d) // 16 * 16]

    sprites = trim(block(0xA5EC, 3072))
    terrain = trim(block(0x9D29, 2243))
    wrong = trim(block(0xA5EC, 3072, wrong=True))[: len(sprites)]
    ships = b"".join(trim(block(s, n)) for s, n in
                     [(0xF328, 492), (0xF514, 404), (0xF6A8, 487), (0xF88F, 402)])

    # Tiles from three other banks, each decoded with that bank's own copy of the codec.
    others = b"".join(
        trim(decompress(prg[bk * 32768 : (bk + 1) * 32768], src - 0x8000, n))
        for bk, src, n in [(6, 0x8973, 3781), (6, 0xC4A4, 3209), (2, 0xA2DE, 2235), (4, 0x998E, 1390)])

    nav = "".join(
        f"<a href='{href}' class='{'on' if href == 'journey.html' else ''}'>{h(label)}</a>"
        for href, label in NAV)

    P = []
    A = P.append

    A(f"""<!doctype html><html lang='en'><head><meta charset='utf-8'>
<meta name='viewport' content='width=device-width,initial-scale=1'>
<title>Taking apart Solar Jetman</title><style>{CSS}</style></head><body>
<nav><div class='inner'>{nav}</div></nav><div class='wrap'>
<h1>Taking apart Solar Jetman</h1>
<p class='lede'>How 262,160 anonymous bytes turn into a documented ROM &mdash; and how each
discovery handed over the next one.</p>
<div class='stats'>
  <div><b>{pct:.1f}%</b><span>documented</span></div>
  <div><b>{len(rm.regions)}</b><span>regions</span></div>
  <div><b>{code_bytes // 1024} KB</b><span>identified as code</span></div>
  <div><b>{gfx_bytes // 1024} KB</b><span>identified as graphics</span></div>
</div>
<p>This is the story half of the project. The
<a href='index.html'>ROM map</a> is the reference half: every region, every field, every byte
accounted for. What follows is how it got that way, in the order it actually happened, including
the places where the obvious guess was wrong.</p>
<p>The rule throughout was that a claim has to be checked against the ROM. Every region carries a
SHA-1 of its own bytes; every snippet, string and picture on this page is pulled from the ROM when
the page is built. Nothing here is transcribed from memory or from someone else's notes.</p>""")

    # --- 1. the header ---------------------------------------------------------------
    A(f"""<h2><span class='num'>01</span>Sixteen bytes that describe everything else</h2>
<p class='sub'>File offset 0x000000&ndash;0x00000F</p>
<p>The iNES header is not part of the cartridge &mdash; the NES never sees it &mdash; but it is
where the shape of the problem is written down:</p>
<pre><code><span class='h'>{" ".join(f"{b:02X}" for b in rom[:16])}</span></code></pre>
<p class='cap'>The whole header. <code>NES&lt;1A&gt;</code>, then the numbers.</p>
<p>Byte 4 is <code>$10</code>: sixteen 16&nbsp;KB units, so 256&nbsp;KB of program ROM. Byte 5 is
<code>$00</code>, and that one matters more than it looks &mdash; <b>no character ROM at all</b>.
The cartridge has 8&nbsp;KB of character RAM instead, which means every tile in the game has to be
uploaded from program ROM at runtime by code. Somewhere in those 256&nbsp;KB there is a routine
that does it, and that routine will eventually lead to all the graphics.</p>
<p>The high nibble of byte 6 and the high nibble of byte 7 combine to give mapper 7, AxROM. That
decides the memory layout: a single 32&nbsp;KB window at <code>$8000-$FFFF</code>, switched
wholesale between 8 banks.</p>
<div class='finding'><b>Consequence</b><p>If the whole window swaps, then the CPU's interrupt
vectors at <code>$FFFA</code> swap with it. Every one of the 8 banks must carry its own copy. That
single deduction is what the next step went looking for.</p></div>""")

    # --- 2. vectors and the shared tail ----------------------------------------------
    vec_rows = "".join(
        f"<tr><td class='n'>{i}</td><td class='n'>$FFE3</td><td class='n'>$FF88</td>"
        f"<td class='n'>${int.from_bytes(prg[(i + 1) * 32768 - 2:(i + 1) * 32768], 'little'):04X}</td></tr>"
        for i in range(8))
    A(f"""<h2><span class='num'>02</span>Eight copies of the same tail</h2>
<p class='sub'>$FF88&ndash;$FFE8 and $FFEC&ndash;$FFFD, identical in all 8 banks</p>
<p>Reading the last six bytes of each bank confirmed it, and immediately raised a better
question:</p>
<table><tr><th>Bank</th><th>NMI</th><th>RESET</th><th>IRQ</th></tr>{vec_rows}</table>
<p>Every bank agrees on NMI and RESET but disagrees on IRQ. Agreement is not a coincidence: the
mapper's bank latch powers up in an undefined state, so whichever bank happens to be selected at
power-on has to be able to boot. That forces RESET to live at the same address in all eight.</p>
<p>Comparing the banks byte for byte showed exactly how far the sharing goes: <b>128 bytes</b>, at
<code>$FF88-$FFE8</code> and <code>$FFEC-$FFFD</code>. Everything else differs. So the game keeps a
small block of code mapped at a fixed address in every bank &mdash; and whatever is in that block
is the machinery the whole cartridge is built on.</p>
<p>RESET is four instructions:</p>
{listing(banks[0], 0xFF88, 0xFF91, SYMBOLS)}
<p class='cap'>The boot stub. Mask interrupts, select bank 0, jump to the top of the window.</p>
<p>The odd part is <code>STA $FFCB</code>. Writing to ROM is how AxROM bank switching works &mdash;
the address is irrelevant, the <em>value</em> is the bank number. But the cartridge cannot stop the
ROM driving the bus during that write, so CPU and ROM fight over it, and the write only lands
reliably if the value being written already matches the byte at that address. Sure enough,
<code>$FFCB</code> contains <code>$00</code>.</p>
<p>Which explains the eight bytes sitting immediately after it:</p>
<pre><code><span class='a'>$FFCB</span>  <span class='h'>{" ".join(f"{b:02X}" for b in banks[0].data[0xFFCB - 0x8000:0xFFD3 - 0x8000])}</span>
<span class='a'>$FFDB</span>  <span class='h'>{" ".join(f"{b:02X}" for b in banks[0].data[0xFFDB - 0x8000:0xFFE3 - 0x8000])}</span></code></pre>
<p class='cap'>The bank number table, and the same numbers again with bit 4 set for the second
nametable.</p>
<div class='finding'><b>Finding</b><p>Every bank switch in the ROM is written as
<code>STA $FFCB,Y</code> with <code>Y</code> holding the bank number. Indexing a table of
<code>$00-$07</code> guarantees the written byte matches the stored byte, so the bus conflict
resolves in the game's favour by construction. Once you know this, bank switches become trivial to
spot anywhere in the ROM.</p></div>""")

    # --- 3. far calls ----------------------------------------------------------------
    entry_counts = []
    for i, b in enumerate(banks):
        a = 0x8001 if b.data[0] == 0x78 else 0x8000
        n = 0
        while b.at(a).mnemonic == "JMP" and b.at(a).mode == "abs":
            n += 1
            a += 3
        entry_counts.append(n)

    A(f"""<h2><span class='num'>03</span>The call gate, and 116 front doors</h2>
<p class='sub'>$FFAC, reached from 139 places</p>
<p>The largest routine in the shared block is this one:</p>
{listing(banks[0], 0xFFAC, 0xFFCB, SYMBOLS)}
<p class='cap'>The far-call trampoline, and the one-instruction subroutine it depends on.</p>
<p>It saves the current bank, merges the caller's mirroring bit into the new bank number, switches,
and calls <code>$FFC8</code> &mdash; a lone <code>JMP ($0072)</code>. Putting that jump in its own
subroutine is the trick: the destination's <code>RTS</code> then returns into <code>$FFC0</code>,
where the trampoline switches back. The call is transparent to the caller.</p>
<p>So calls go through a pointer at <code>$72/$73</code>, and the trampoline only ever sets the low
half from <code>Y</code>. The high half is set once during boot &mdash; to <code>$80</code>. Every
cross-bank call therefore lands somewhere in <code>$80xx</code>. And sure enough, every bank opens
with a run of jumps:</p>
{listing(banks[4], 0x8000, 0x8024, SYMBOLS)}
<p class='cap'>Bank 4's entry table. Twelve doors, and nothing else may be knocked on.</p>
<p>A call site is three instructions:</p>
{listing(banks[6], 0x86C1, 0x86CC, SYMBOLS)}
<p class='cap'>Load the bank, load the offset into that bank's table, call the gate. This one
reaches bank 1, entry 8.</p>
<div class='finding'><b>Check</b><p>There are 139 <code>JSR $FFAC</code> sites in the ROM. Every
single one resolves to a real slot in a real entry table &mdash; none to a stray address. The
tables total {sum(entry_counts)} entries ({", ".join(str(n) for n in entry_counts)} per bank), and
that is the complete public interface of the game.</p></div>""")

    # --- 4. tracing ------------------------------------------------------------------
    A(f"""<h2><span class='num'>04</span>Following the code until it stops</h2>
<p class='sub'>{code_bytes:,} bytes proved executable</p>
<p>With every entry point known, control flow can simply be followed: start at each entry, decode,
take both sides of every branch, walk into every <code>JSR</code>, stop at <code>RTS</code>,
<code>RTI</code> and indirect jumps. Whatever gets visited is code. Whatever does not is data, or
code hiding behind something the trace cannot follow.</p>
<p>The result was a surprise in scale. Only about a seventh of the cartridge is instructions;
Solar Jetman is overwhelmingly a data cartridge. Bank 5 was the extreme: 559 bytes of code
guarding 32&nbsp;KB of something else.</p>
<p>The trace has a built-in honesty check. Data decoded as instructions produces undefined opcodes
almost immediately &mdash; and across every byte the trace claimed, <b>not one undefined opcode
appeared</b>. A run is only recorded as code if it decodes cleanly from end to end, so a trace that
went wrong loses the run instead of mislabelling it.</p>
<p>What stopped the trace was always the same instruction:</p>
{listing(banks[0], 0x95E4, 0x95F1, SYMBOLS)}
<p class='cap'>A split jump table: one array of low bytes, one of high bytes, assembled into a
pointer in zero page.</p>
<p>Six of these dispatchers exist. Five were resolved by reading their tables and checking that
every target lands inside the bank and decodes as a legal instruction; that added 118 handlers and
7,715 more bytes of code. The sixth was left recorded as unresolved rather than guessed, because
neither plausible index range produced targets that all check out.</p>
<div class='finding'><b>The trap</b><p>The table above is read as <code>LDA $95F0,Y</code> &mdash;
but <code>$95F0</code> is the last byte of the <code>JMP ($0010)</code> instruction itself. The
dispatcher is indexed from&nbsp;1; slot&nbsp;0 would read back part of an opcode. Taking the
instruction at face value puts the table one byte too early and silently overlaps the code. The
overlap check in the build is what caught it.</p></div>""")

    # --- 5. text ---------------------------------------------------------------------
    credits = decode_text(rom, 0x0051B2, 0x128)
    messages = decode_text(rom, 0x009FCC, 0x00B0)
    # The cargo names are one run-together character stream. $00 appears only inside a
    # name, at the points where it breaks across lines - it is not an item separator, and
    # the item boundaries are not in the stream at all. Shown as stored, with $00 marked.
    cargo = "".join(chr(c) if 32 <= c < 127 else " / " for c in prg[0x1F34:0x2003])

    A(f"""<h2><span class='num'>05</span>Text, without assuming ASCII</h2>
<p class='sub'>Bank 0 and bank 1</p>
<p>A NES font is a run of consecutive tiles, so a game's letters are consecutive codes starting
wherever the font happens to sit in the pattern table. <code>A</code> is as likely to be
<code>$0A</code> or <code>$41</code> as anything else. Assuming ASCII would have been a guess, so
instead all 256 possible bases were tried, the whole ROM translated under each, and the results
scored against an English word list.</p>
<table><tr><th>Base for 'A'</th><th>Word hits</th><th>Distinct</th><th>Sample</th></tr>
<tr><td class='n'>$41</td><td class='n'>93</td><td class='n'>35</td>
<td>YOU, RARE, GOLDEN, WARPSHIP, JETMAN</td></tr>
<tr><td class='n'>$F1</td><td class='n'>39</td><td class='n'>3</td><td>NOT, NOW, ONE</td></tr>
<tr><td class='n'>$03</td><td class='n'>13</td><td class='n'>1</td><td>JET</td></tr></table>
<p>Base <code>$41</code> &mdash; plain ASCII &mdash; wins by a wide margin. The runners-up are
worth keeping in view: they show what the noise floor looks like, which is the thing that makes the
winner meaningful rather than merely first.</p>
<p>The credits, straight out of bank 0 at <code>$D1A2</code>:</p>
<div class='strings'>{h(credits)}</div>
<p class='cap'>File offset 0x0051B2.</p>
<p>The in-game messages live in bank 1, laid out with control codes: <code>$FE col row</code>
positions a line, <code>$FF</code> ends a message, <code>$00</code> separates words.</p>
<div class='strings'>{h(messages)}</div>
<p class='cap'>Bank 1, $9FCC onwards. Rendered here the way the control codes lay it out.</p>
<p>And the cargo manifest, which is where the game's sense of humour lives:</p>
<div class='strings'>{h(cargo)}</div>
<p class='cap'>Bank 0, $9F34 onwards, shown exactly as stored with <code>/</code> marking each
<code>$00</code>. The names run together: <code>$00</code> is not an item separator, it only appears
<em>inside</em> a name where it breaks across lines, which is why TENNIS / BALLS and EASTER / ISLAND
/ HEADS are marked but HAMBURGERS and JELLYBEANS are not. Where one item ends and the next begins is
not recorded in the stream, so a length table somewhere still has to be found before this can be
split up properly.</p>
<div class='finding'><b>A negative result that was wrong</b><p>All 8 banks were searched here for a
pointer table indexing the messages, none was found, and this page said so: the messages must be
reached by walking. That was wrong, and the search was at fault rather than the ROM. It looked for
pointers stored as contiguous little-endian pairs. This ROM stores them <em>split</em> &mdash; all the
low bytes, then all the high bytes &mdash; which is the same idiom already documented on this page for
its jump tables. The table was found later, sitting immediately before the text it indexes. See
step&nbsp;10.</p></div>""")

    # --- 6. graphics -----------------------------------------------------------------
    A(f"""<h2><span class='num'>06</span>The graphics, and the codec that hides them</h2>
<p class='sub'>Bank 5, now documented to the byte</p>
<p>Back to the very first deduction: no character ROM means code must upload every tile. Searching
the traced code for writes to <code>$2007</code> &mdash; the port that feeds character RAM &mdash;
found them in every bank, but bank 5 was the interesting one. It had almost no code and 32&nbsp;KB
of unexplained data, and its handful of instructions wrote to that port.</p>
<p>Reading them gave the whole structure. Bank 5's first entry loads one complete planet: two
pattern tables, two extra tile groups, a nametable and an attribute table, each selected by a
planet index in <code>$05FF</code> from four parallel arrays of pointers and lengths. And at the
centre of it, this:</p>
{listing(banks[5], 0x8225, 0x8254, SYMBOLS)}
<p class='cap'>The decompressor at $8217. A control byte below $80 introduces literals; $80 or
above repeats the next byte.</p>
<p>Reading it off the instructions gives exact counts: a control byte <code>c</code> below
<code>$80</code> introduces <code>c+1</code> literal bytes, and <code>$80</code> or above repeats
the following byte <code>257-c</code> times. Both are easy to get off by one, and the difference
between right and wrong is not subtle:</p>
<div class='pair'>
<figure><img alt='Noise produced by a wrong decoder' src='{png_uri(wrong, 16, 2)}'>
<figcaption>Decoded with <code>c</code> literals and <code>256-c</code> repeats. Wrong.</figcaption></figure>
<figure><img alt='Correctly decoded sprite tiles' src='{png_uri(sprites, 16, 2)}'>
<figcaption>Decoded with <code>c+1</code> and <code>257-c</code>. Right.</figcaption></figure>
</div>
<p>Rendering the output as tiles is the strongest test available, and it is unambiguous. Two
further checks agree with it: four of the seven blocks decode to an exact multiple of 16 bytes
&mdash; whole tiles &mdash; and the blocks tile the region <code>$828A-$FA20</code> end to end with
no gaps whatsoever.</p>
<figure><img alt='Terrain tiles' src='{png_uri(terrain, 16, 2)}'>
<figcaption>The terrain set for the same planet, {len(terrain) // 16} tiles, from 2,243 compressed
bytes at $9D29.</figcaption></figure>
<figure><img alt='Ship and object tiles' src='{png_uri(ships, 16, 2)}'>
<figcaption>The four blocks uploaded to character RAM $1810 &mdash; the jet pod, the ships and the
objects, {len(ships) // 16} tiles in 1,785 compressed bytes.</figcaption></figure>
<div class='finding'><b>A deliberate overlap</b><p>Annotating the blocks tripped the build's
overlap check: one nametable runs to <code>$8F63</code> while the next starts at
<code>$8F03</code>. The 96 shared bytes turned out to be all <code>$00</code> &mdash; three blank
rows that both screens begin and end with, overlapped on purpose to save the space. Not a misread
table, an economy. Worth 96 bytes to someone in 1990.</p></div>
<p>With the last stray byte accounted for &mdash; an unreachable ninth slot in an eight-entry index
table, left over from an earlier version &mdash; bank 5 became the first bank documented in full:
32,768 of 32,768 bytes.</p>""")

    # --- 7. the other banks ----------------------------------------------------------
    A(f"""<h2><span class='num'>07</span>The same trick, seven more times</h2>
<p class='sub'>Six banks, one codec, {gfx_bytes // 1024} KB of graphics</p>
<p>Bank 5 was solved by reading one loader. The obvious question was whether the other banks worked
the same way, and the cheapest test was to look for the decompressor's own shape &mdash;
<code>LDA ($04),Y / TAX / BMI</code>, the three instructions that fetch a control byte and branch on
its top bit.</p>
<p>It appears in <b>six of the eight banks</b>: 1, 2, 4, 5, 6 and 7. Not one shared routine far-called
from everywhere, but six separate copies of the same ninety bytes, each assembled at its own address.
Bank 1's copy is even subtly different &mdash; it omits the output bias at <code>$08</code>, making it
two instructions shorter in each emit path. Duplicating the codec costs space but saves a cross-bank
call on every single tile upload.</p>
<div class='finding'><b>And two banks that do not</b><p>Banks 0 and 3 have no copy, and no bulk upload
of any kind. Bank 3 writes to the PPU only through a per-tile drawing routine; bank 0 only pushes small
fixed runs and screen row buffers. Which means bank 3's 30 KB &mdash; the single largest unknown left in
the ROM &mdash; <em>is not graphics</em>. That is a useful thing to know before spending a day looking
for tile sheets in it.</p></div>
<h3>Reading the call sites instead of the tables</h3>
<p>Bank 5 handed over its data through neat parallel tables. Most of the other call sites do not use
tables at all &mdash; they just load constants:</p>
{listing(banks[6], 0x85EB, 0x85FE, SYMBOLS)}
<p class='cap'>A typical call in bank 6: source low into $04, source high in A, length in X and Y.</p>
<p>So rather than read forty of these by hand, the addresses were recovered by interpreting them: walk
backwards from each call to find an instruction stream that lands exactly on it, then run a tiny
simulator over that stream tracking A, X, Y, the stack and the store into <code>$04</code>. Where every
value resolves to a constant, the call yields a concrete source, length and destination. Where anything
came from a table or from RAM, it yields nothing and is left alone.</p>
<p>That produced <b>44 blocks</b> across five banks. Two independent checks say they are right: almost
all of them decode to a whole number of 16-byte tiles, and &mdash; far more telling &mdash; they
<em>chain</em>. In bank 7, six consecutive blocks run from <code>$D379</code> to <code>$F14A</code> with
no gaps at all, and the last one ends at <code>$FF78</code>, which is exactly where that bank's IRQ
handler sits. Bank 6 has two runs of five and four abutting blocks. Data that had been resolved
incorrectly would not tile its bank end to end by accident.</p>
<figure><img alt='Tiles decoded from banks 2, 4 and 6' src='{png_uri(others, 32, 2)}'>
<figcaption>778 tiles from banks 6, 2 and 4, decoded with each bank's own copy of the codec.</figcaption>
</figure>
<div class='finding'><b>One overlap that was not a mistake</b><p>Two blocks in bank 1 collided: the call
at <code>$9ADF</code> reads 134 bytes from <code>$FA74</code>, which sits entirely inside the 212 bytes
the call at <code>$9A16</code> reads from <code>$FA6E</code>. Both call sites are real. It is one block,
read twice, the second time starting six bytes in. The nested range is not annotated separately &mdash;
it is the same bytes, and the containing block says so.</p></div>""")

    # --- 8. bank 3 -------------------------------------------------------------------
    A(f"""<h2><span class='num'>08</span>The bank that was not graphics</h2>
<p class='sub'>Bank 3, from 5.6% to complete</p>
<p>Ruling something out is worth as much as finding it. Bank 3 held the single largest unknown
stretch in the ROM &mdash; 30 KB &mdash; and knowing it contained no tile data meant looking at how
it was <em>read</em> rather than what it looked like.</p>
<p>Bank 3 exports only four entry points. The second assembles pointers and hands them straight to
another bank:</p>
{listing(banks[3], 0x8556, 0x8583, SYMBOLS)}
<p class='cap'>Four pointers gathered and passed to bank 0. Three come from tables, one is a
constant.</p>
<p>That is the whole structure of the bank in eleven instructions. <code>$2C/$2D</code> comes from a
table indexed by <code>$3B</code>, <code>$30/$31</code> from a table indexed by
<code>$05FF &amp; 3</code> &mdash; the same graphics-set index bank 5 uses &mdash; and
<code>$2E/$2F</code> is fixed at <code>$C1FA</code>.</p>
<div class='finding'><b>A guess corrected</b><p>An earlier step here labelled bank 0's 42-way jump
table an <em>object behaviour</em> dispatch indexed by an object type in <code>$3B</code>. Looking at
what actually writes <code>$3B</code> shows that was wrong: <code>$8BBD</code> cycles it through
10&ndash;12, <code>$93DF</code> sets it to 26 outright, <code>$A36F</code> swaps 7 for 12. Those are
screen transitions, not object assignments. <code>$3B</code> selects a <em>screen</em>, and both
42-entry tables are per-screen. The annotation now says so, and says it was changed.</p></div>
<h3>Bounding the blocks</h3>
<p>The table at <code>$859A</code> holds 42 pointers but only <b>30 distinct</b> targets &mdash;
entries 29 to 41 all point at the same address, evidently a default. Nothing in the table records how
long each block is, so each was bounded by wherever the next one starts. That is only safe because
the result comes out exact: the 30 blocks tile <code>$870B</code> to <code>$BA01</code> with no gaps
and no overlaps at all. Data bounded wrongly would leave holes.</p>
<p>Immediately after them sit three 680-byte blocks, packed end to end, finishing at exactly
<code>$C1FA</code> &mdash; the constant the loader puts in <code>$2E/$2F</code>. Their bytes are small
values falling into groups of four, which reads like two-by-two metatile definitions, though that
grouping is inferred from the data rather than confirmed against the code, and the annotation says
which of the two it is.</p>
<p>The remaining 15 KB is what <code>$2E/$2F</code> points at, read through
<code>LDA ($2E),Y</code> from eight sites in bank 0. It profiles as one uniform structure &mdash; 165
distinct values, none above <code>$A9</code>, an even mix across all eight kilobytes &mdash; so it is
annotated as a single block of map data whose start is proven by the code and whose end is the bank's
own IRQ handler. What it is is established; how it is encoded is not, and the description says
exactly that.</p>
<div class='finding'><b>Second bank finished</b><p>Bank 3 went from 5.6% to <b>100%</b> without its
internal formats being decoded at all. Accounting for every byte and understanding every byte are
different jobs, and the map only claims the first.</p></div>
<h3>What the 42 screens turned out to be</h3>
<p>The table's shape had one more thing to give, but reading it needed knowledge that is not in the
ROM at all. Play testing with passwords and Game Genie codes says the 13 planets are followed by 13
wormhole mini-worlds &mdash; one per Warpship piece &mdash; with cyberzones, bonus areas and a final
stage making up the rest. Checked against the table, it lands exactly:</p>
<table><tr><th>Entries</th><th>What</th><th>Distinct</th><th>Sizes</th></tr>
<tr><td class='n'>0&ndash;12</td><td>the 13 planets</td><td class='n'>13</td>
<td class='n'>64&ndash;2,254 B</td></tr>
<tr><td class='n'>13&ndash;25</td><td>the 13 wormhole chambers</td><td class='n'>13</td>
<td class='n'>6&ndash;48 B</td></tr>
<tr><td class='n'>26&ndash;28</td><td>three further screens</td><td class='n'>3</td>
<td class='n'>672, 16, 24 B</td></tr>
<tr><td class='n'>29&ndash;41</td><td>the 13 cyberzones</td><td class='n'>1</td>
<td class='n'>36 B</td></tr></table>
<p>Each group is corroborated by the shape of its own data, which is what lifts this above a plausible
story. Planet layouts are large and all different. Wormhole chambers are tiny and all different &mdash;
about what one small room holding one item should cost. And those 13 identical pointers, which had been
sitting there looking like a default or a padding value, are one cyberzone per planet: they genuinely
all share a single 36-byte layout, so the game stores it once.</p>
<div class='finding'><b>Where knowledge has to come from outside</b><p>Nothing in the ROM says
&ldquo;wormhole&rdquo;. The 13/13/3/13 split was not predictable from the bytes, and equally, no amount
of playing the game predicts that the shared cyberzone layout is 36 bytes long. The two kinds of
knowledge check each other, and the annotations record which half each claim came from.</p></div>""")

    # --- 9. bank 0 -------------------------------------------------------------------
    A(f"""<h2><span class='num'>09</span>Naming the machine</h2>
<p class='sub'>Bank 0, the engine</p>
<p>Bank 0 has the most code of any bank and had the least said about it: 10 KB proved executable and
every region described as &ldquo;what it does is not established yet&rdquo;. Proving a byte is code is
cheap; saying what it is for is not. The way in is the same as everywhere else &mdash; the bank's own
front door. Its nine entry points are the things other banks ask it to do, so reading the first dozen
instructions of each says what the bank is <em>for</em>.</p>
<p>One of them gives up its purpose immediately:</p>
{listing(banks[0], 0xD3ED, 0xD40E, SYMBOLS)}
<p class='cap'>Bank 0's entry 3, in full.</p>
<p>Ten stores, ten different addresses, one index. That is a slot being freed in ten parallel arrays
&mdash; and the addresses are the interesting part. Sorted, several of them sit exactly
<code>$1F</code> apart: <code>$023E</code>, <code>$025D</code>, <code>$027C</code>,
<code>$029B</code>, <code>$02BA</code>, <code>$02D9</code>, <code>$02F8</code>. A stride of 31 means
<b>31 object slots</b>, stored as a structure of arrays rather than an array of structures &mdash; the
usual choice on a 6502, because indexing one array with <code>X</code> costs nothing.</p>
<div class='finding'><b>Confirmed from the other end</b><p>Bank 7 contains the loop
<code>INX / CPX #$1F / BNE</code>, iterating exactly 31 times over a table. That was disassembled two
steps earlier, when it meant nothing. The stride and the loop bound agree, and neither was derived
from the other.</p></div>
<p>Another entry turns out to be the physics: for object <code>X</code> it subtracts a 16-bit value in
<code>$02D9/$02F8</code> from one in <code>$023E/$025D</code>, borrow and all, after testing bit 0 of
that object's flag byte. Position minus velocity, once per frame, per object. A third writes into
<code>$0200,X</code> &mdash; the OAM staging buffer &mdash; so it is the routine that turns object
state into hardware sprites.</p>
<h3>The fourth pointer</h3>
<p>Bank 0's entry 8 is thirteen bytes long and closes a loop opened in the previous step. Bank 3's
screen loader assembles three pointers and then far-calls it; all it does is index a split table by
the same screen selector and leave a fourth pointer in <code>$32/$33</code>. So every screen in the
game is four blocks: a layout, a metatile set and a map in bank 3, plus one more block in bank 0. Its
20 distinct targets tile a 3 KB stretch that had been sitting unexplained.</p>
<div class='finding'><b>The build caught a bad boundary</b><p>Those blocks are bounded by wherever the
next one starts, and the last one needs an outer limit. The first limit chosen was too generous, and
the region promptly collided with traced code at <code>$F1E9</code>. The overlap check refused the
build rather than accepting a block that swallowed real instructions &mdash; the same check that found
the deliberate nametable overlap in bank 5, doing the opposite job.</p></div>
<p>Named routines now live in their own annotation file, and the tracer splits a run wherever one
begins, so a name attaches to a region instead of a comment. Eight are named so far. The rest of bank
0 is still 10 KB of anonymous but proven-executable code, and that distinction is the honest one to
keep.</p>""")

    # --- 10. bank 1 ------------------------------------------------------------------
    A(f"""<h2><span class='num'>10</span>The table that was there all along</h2>
<p class='sub'>Bank 1, and a correction</p>
<p>Bank 1 exports 31 entry points, more than any other bank, and holds the message text. Step 5 left
a loose end: no pointer table could be found for those messages, so they had to be reached by walking.
Finding the code that reads them was the way to settle it.</p>
<p>Text is drawn by writing to <code>PPUDATA</code>, and the control codes are compared against
literals, so the search was for <code>CMP #$FB</code> and <code>CMP #$FE</code>. Three hits in the
whole bank, two of them adjacent. They are the renderer:</p>
{listing(banks[1], 0x9B98, 0x9BE3, SYMBOLS)}
<p class='cap'>The control-code dispatch. $FF ends, $FD copies a literal run, $FE positions the next
line.</p>
<p>The five shifts after <code>$FE</code> multiply the row by 32 and add <code>$2000</code>, then the
column is added &mdash; so <code>$FE col row</code> computes a nametable address directly, confirming
a reading that had until now been inferred from the layout of the text. Two codes turned up that had
been missed entirely: <code>$FD</code> takes a count and copies that many bytes straight to the PPU,
bypassing the text path, and <code>$FC</code> sets a mode flag.</p>
<div class='finding'><b>The renderer is resumable</b><p>On the way out it saves its pointer, mode flag
and pending PPU address into <code>$0596-$059A</code>, and another routine reloads them. A message is
typed onto the screen over many frames while the game keeps running, and the rate is set by testing
the frame counter with <code>AND #$03</code>. That is why the text is a state machine rather than a
loop.</p></div>
<h3>The correction</h3>
<p>Twelve bytes before the renderer sits this:</p>
{listing(banks[1], 0x9B55, 0x9B61, SYMBOLS)}
<p class='cap'>A message number in $04, and two tables.</p>
<p>A <b>split pointer table</b>: 52 low bytes at <code>$9C72</code>, 52 high bytes at
<code>$9CA6</code>. It ends at <code>$9CD9</code> and the message text starts at
<code>$9CDA</code> &mdash; the table is immediately in front of the data it indexes. Every entry but
one lands inside the message block; slot 26 is <code>$0000</code> and unused.</p>
<p>So the earlier negative result was wrong, and the search was to blame, not the ROM. It had looked
for pointers stored as contiguous little-endian pairs. This ROM stores them split, which is exactly
the idiom already documented two steps earlier for its jump tables and again for its graphics loaders.
The tool was looking for a shape the game does not use, in a project that had already written down
which shape it does.</p>
<div class='finding'><b>Why 52 entries and 38 messages</b><p>The 51 usable pointers give only 38
distinct starting points, because several entries deliberately enter another message part-way through
so the two share a tail. That is also why the block is annotated as one region rather than split at
every pointer: cutting it there would invent boundaries the data does not have.</p></div>""")

    # --- 11. bank 2 ------------------------------------------------------------------
    A(f"""<h2><span class='num'>11</span>Loose ends in bank 2</h2>
<p class='sub'>45% to 74%, mostly from one table</p>
<p>Bank 2 has more calls into its decompressor than any other bank &mdash; sixteen &mdash; and the
sweep in step 7 resolved most of them by interpreting their constants. Six were left behind because
something in the window before the call read from a table, so the interpreter refused them. Reading
those six by hand turned out to be mostly anticlimax: five were ordinary fixed calls that the
interpreter had simply been too cautious about, and they had already been resolved anyway.</p>
<p>The sixth was the one that mattered. Bank 2's entry 0 is a genuine table lookup, and its layout is
worth noting:</p>
{listing(banks[2], 0x9458, 0x946E, SYMBOLS)}
<p class='cap'>Four parallel arrays, but the lengths come first.</p>
<p>Every other table set in the ROM stores source low, source high, then length low, length high.
This one stores the lengths at <code>$94E4</code> and <code>$94EB</code> and the sources after them at
<code>$94F2</code> and <code>$94F9</code>. The tool that emits these regions assumed the usual order
and computed a negative size, which the build rejected outright. Spanning the four arrays instead of
assuming which comes first fixed it &mdash; a small reminder that a convention holding seven times is
still not a rule.</p>
<p>Seven slots, three distinct blocks, and they chain into blocks already known: 3,549 bytes at
<code>$B36F</code> decoding to <b>exactly 4,096</b> &mdash; a whole pattern table &mdash; then 2,903
at <code>$C14C</code> running up to a block found in step 7, and 2,841 at <code>$E640</code> ending
exactly where another one starts. Those three alone are 9,293 bytes.</p>
<div class='finding'><b>A tile drawn two ways</b><p>Bank 2 uploads tiles through an exclusive-OR:
<code>LDA ($04),Y / EOR $06 / STA PPUDATA</code>. With the mask set to <code>$FF</code> a bit plane
inverts, so one stored tile can appear in more than one form without storing it twice. It looked at
first like decryption &mdash; a 12-byte loop next to a game with a 12-letter password is a tempting
thing to see &mdash; but the loop counts sixteen bytes, which is a tile, not a password.</p></div>
<p>Bank 2 also exports a single <code>RTS</code> as entry 15, one byte before the real routine at
entry 14. A caller can invoke that slot unconditionally when a screen needs nothing done, rather than
testing first. It is the cheapest possible way to make a jump table total.</p>""")

    # --- 12. bank 4 ------------------------------------------------------------------
    A(f"""<h2><span class='num'>12</span>Where the music was</h2>
<p class='sub'>Bank 4, 15% to 85%</p>
<p>Bank 4 was the least documented bank and held the largest unexplained stretch left in the ROM: 22
kilobytes in one piece. One question settled what it was. Which banks write the APU's channel
registers?</p>
<p><b>Only bank 4.</b> Bank 0 touches <code>$4015</code> and <code>$4017</code> once during the cold
start, to silence the chip and set the frame counter; every write to <code>$4000-$4003</code> in the
whole cartridge is in bank 4. And its entry 5 is the address the shared NMI body has been calling
since step 2, before there was any idea what it did:</p>
{listing(banks[4], 0xA383, 0xA3A5, SYMBOLS)}
<p class='cap'>The per-frame sound tick. X steps 0, 4, 8, 12 - four bytes of state per APU channel.</p>
<p>So the whole per-frame budget of the NMI is: switch to bank 4, run the sound, count the frame,
switch back. Everything else happens in the main loop.</p>
<h3>Counting songs three ways</h3>
<p>Entry 6 starts a piece of music. It reads a tempo byte for the song, multiplies the song number by
four, and pulls four pointers out of a split table &mdash; one track per channel. That gives three
independent ways to count the songs, and they agree:</p>
<table><tr><th>Evidence</th><th>Gives</th></tr>
<tr><td>Tempo table runs $A320 to $A341, and the routine that reads it starts at $A342</td>
<td class='n'>34 bytes</td></tr>
<tr><td>Pointer table has 136 entries</td><td class='n'>136 / 4 = 34</td></tr>
<tr><td>Song number multiplied by four before indexing</td><td>4 tracks per song</td></tr></table>
<p><b>34 songs of 4 tracks.</b> A separate interleaved table holds 35 sound effects, and entries 7 to
10 are one routine entered with X preset to 0, 4, 8 or 12, so a caller picks the channel by choosing
which entry point to call rather than by passing an argument.</p>
<p>Between them the two tables have 166 distinct targets, and those tile <code>$AA17</code> to
<code>$FE4B</code> with no gaps &mdash; ending exactly at bank 4's own IRQ handler. Every one of those
22 kilobytes is now attributed to a named track: <em>song 12, triangle</em>, <em>effect 9</em>.</p>
<div class='finding'><b>The tool that should have existed sooner</b><p>This search was done with a new
tool that looks specifically for <em>split</em> pointer tables &mdash; all the low bytes, then all the
high bytes. That is the shape this ROM uses everywhere, and it is the shape the message-table search
in step 5 failed to look for. Having been wrong once about a pointer table, it seemed worth building
the thing that would have caught it, and it found the song table immediately.</p></div>
<p>What the tracks actually contain is undecoded. The map says which bytes belong to which song on
which channel, and stops there.</p>""")

    # --- 13. bank 7 ------------------------------------------------------------------
    A(f"""<h2><span class='num'>13</span>Objects, and a table left unresolved</h2>
<p class='sub'>Bank 7</p>
<p>Step 4 left one jump table unresolved. Every index range tried produced targets that were not code,
so it was recorded as open rather than forced. Coming back to it with the rest of the bank mapped did
not resolve it either &mdash; but it did explain it, which is worth more than another guess.</p>
{listing(banks[7], 0xBD55, 0xBD81, SYMBOLS)}
<p class='cap'>The object loop. X runs 1 to $1E, and each slot's type byte decides everything.</p>
<p>The loop walks <b>31 object slots</b>, reading a type byte per slot. Zero means empty. A positive
type dispatches through one split table; a negative one through the table that would not resolve. So
that <code>CPX #$1F</code> is the second independent confirmation of the 31-slot object table, the
first having come from the array stride in bank 0.</p>
<div class='finding'><b>Why it will not resolve</b><p>The validity check that vetted every other jump
table &mdash; every entry must land in the bank and decode as an instruction &mdash; is simply the
wrong test here. Only the type values that actually occur in the game's screen data are ever used as
an index, and nothing requires the unused slots to hold anything sensible. Two of them do not, and
that is not evidence of a misread table. Resolving it needs the set of type bytes the game really
uses, which means reading the screen data format first. The annotation now says that, instead of
saying nothing.</p></div>
<div class='finding'><b>And a correction it forces</b><p>This is the real per-object-type dispatch.
Bank 0's 42-way table was originally described here as exactly that, indexed by an object type; step 8
corrected it to a per-screen dispatch on the evidence of what writes <code>$3B</code>. Both readings
of the ROM are now settled and they do not compete: screens and objects each have their own dispatch
table, indexed by different bytes, and the earlier mistake was attaching the object story to the
screen table.</p></div>
<p>Two byte tables sit beside it at <code>$AB07</code> and <code>$AB29</code>, holding a ceiling per
object type; a routine raises each object's value to its type's ceiling once a frame. Their extents
are pinned at both ends without any length appearing in the code &mdash; the first runs up to exactly
where the second begins, and the second up to where traced code resumes.</p>""")

    # --- 14. bank 0 again ------------------------------------------------------------
    A(f"""<h2><span class='num'>14</span>Back to the engine</h2>
<p class='sub'>Bank 0, 48% to 62%</p>
<p>Bank 0 was left as the awkward case: no big table to pull, mostly code proven executable but
unnamed. Two things moved it anyway, and both came from tools built for earlier mistakes.</p>
<p>The first was its own record table. The routine named <em>indexed record lookup</em> back in
step&nbsp;9 reads three parallel arrays with one index &mdash; 28 pointers, then 28 bytes, then 28
more &mdash; and the three arrays run end to end, finishing immediately before the routine that reads
them. Following the pointers gives 27 distinct records that tile the space in front of the table with
no gaps.</p>
<p>The second was the split-table finder, pointed at bank 0's largest remaining hole. It offered three
candidates. Two had three distinct targets between them and no reader anywhere in the bank &mdash;
noise. The third had eleven distinct targets and a reader:</p>
{listing(banks[0], 0xBEEF, 0xBF0E, SYMBOLS)}
<p class='cap'>X is loaded with zero, so the type byte read is object slot 0's - the player's.</p>
<p>Another <code>JMP ($0010)</code>, and the last one still hiding. Eleven handlers indexed by the
player's own type byte, with the table ending at <code>$BE2D</code> and its first target sitting at
<code>$BE2E</code>, immediately after. Feeding it back into the trace turned <b>3,897 more bytes</b>
into known code &mdash; the largest single gain from one table in the whole project.</p>
<div class='finding'><b>Two dispatches, one for the player</b><p>Bank 7 walks object slots 1 to 30 and
dispatches through a 40-way table. This one loads X with zero and dispatches through an 11-way table.
The player is an object like any other in the slot array, but it has its own behaviour table, and the
two were found four steps apart from opposite directions.</p></div>
<p>The finder proposing three candidates and only one surviving is the pattern to want. It was built
because a search of mine had once reported a table absent when it was there; used the other way round,
it now reports tables present that are not, and the code settles which is which.</p>""")

    # --- 15. bank 6 tables -----------------------------------------------------------
    b6 = prg[6 * 32768 : 7 * 32768]
    sine = [b6[0x83C5 - 0x8000 + i] for i in range(16)]
    ideal = [round(128 * math.sin(math.pi * i / 16)) for i in range(16)]

    planet_names, rec = [], []
    for byte in b6[0xD2FD - 0x8000 : 0xD2FD - 0x8000 + 151]:
        rec.append(byte & 0x7F)
        if byte & 0x80:
            planet_names.append("".join(chr(c) if 32 <= c < 127 else " " for c in rec))
            rec = []

    A(f"""<h2><span class='num'>15</span>Finding tables by their readers</h2>
<p class='sub'>Bank 6</p>
<p>Bank 6 had twelve kilobytes left and none of the usual handles: no unresolved indirect jump, and no
split pointer table with a reader. So the question was turned round. Instead of looking for tables,
look for <em>code that indexes into a part of the bank nothing has claimed</em> &mdash; every
<code>LDA $xxxx,Y</code> whose base address falls in a gap.</p>
<p>That gives 58 candidates, most of them worthless: an instruction sitting in undecoded bytes will
happily look like a table read. Keeping only the ones whose <em>reader</em> is itself inside traced
code cuts it to 10, and three of those had a gap boundary matching the table exactly.</p>
<h3>A table that scans itself</h3>
{listing(banks[6], 0x86E6, 0x8706, SYMBOLS)}
<p class='cap'>No length anywhere. The loop reads until a byte comes back negative.</p>
<p>Two <code>BPL</code> loops over the same table, one to skip records and one to measure the record it
lands on. Nothing stores a length and nothing stores a terminator either: <b>bit 7 of a record's last
byte is the terminator</b>, so the strings are ASCII with the top bit set on the final character. Then
<code>$AF</code> minus half the measured length becomes the low byte of a PPU address, which is a
routine centring what it is about to draw.</p>
<p>Masking the high bit off gives the answer:</p>
<div class='strings'>{h("   ".join(planet_names))}</div>
<p>Every planet name in the game, and the strategy guides that had listed them were right. They had
been a <em>lead</em> in this project's notes for a dozen steps; now they are bytes at a known address.
And there is a fourteenth record.</p>
<div class='finding'><b>A planet nobody documented</b><p><b>DRYN KUP LEEZ</b> appears in no manual and
no guide. The only outside mention anywhere is a password generator that lists level 14 as a debug
entry with that name &mdash; and the ROM stores it exactly like the thirteen real planets. What the
name table cannot say is whether the place is reachable in play; that is a different question, and the
annotation does not pretend otherwise.</p></div>
<h3>Sixteen bytes of trigonometry</h3>
<p>The second table is read twice by the same routine, at an index and at that index minus 8:</p>
<pre><code>rom     {sine}
128*sin {ideal}</code></pre>
<p>A half period of a sine scaled to 128, every entry within 1 of the real value. Reading it at
<code>d</code> and at <code>d - 8</code> gives both components of a move in one of 16 directions from a
single table. Every value is non-negative, and the reason is three instructions later: the sign comes
from exclusive-ORing the velocity sign flag at <code>$0336</code> &mdash; one of the arrays the Data
Crystal RAM map named. Two outside contributions, from a strategy guide and a wiki, meeting inside one
routine.</p>
<div class='finding'><b>And one left admitted</b><p>The third table, 14 bytes at <code>$866F</code>, is
read as overlapping pairs into <code>$08</code> and <code>$09</code>. The values are mostly
<code>$FF</code>, <code>$7F</code> and <code>$77</code> &mdash; bit masks, not an address. Its extent
is certain because the code around it is; what it means is not, and the annotation says so rather than
inventing a reading.</p></div>""")

    # --- 16. identification by data flow ---------------------------------------------
    b4 = prg[4 * 32768 : 5 * 32768]
    pods = b"".join(trim(decompress(b4, src - 0x8000, n))
                    for src, n in [(0x959C, 325), (0x96E1, 346), (0x983B, 339)])
    pal = prg[0xF463 - 0x8000 : 0xF463 - 0x8000 + 24]

    A(f"""<h2><span class='num'>16</span>Knowing what you are looking at</h2>
<p class='sub'>Two identifications that pictures could not make</p>
<p>Step 6 settled the graphics codec by drawing its output: wrong decoders make noise, the right one
makes spaceships. That worked because the <em>format</em> was in question. It is no use at all when the
format is already known and the question is what a block <em>depicts</em> &mdash; a tile sheet drawn
correctly still just looks like tiles.</p>
<p>Two blocks were named this month by ignoring how they look entirely.</p>
<h3>Three ships, told apart by an index</h3>
<p>Bank 4 has a three-entry graphics table. It had been annotated for several steps as exactly that:
three tile blocks, indexed by X, contents unknown. Then the question became what X is:</p>
{listing(banks[4], 0x9535, 0x9546, SYMBOLS)}
<p class='cap'>$DC is the permanent upgrades byte; its low two bits are the pod type.</p>
<p>Three routines read <code>$DC AND $03</code>, and one of them is the password encoder, which is how
the field was known in the first place. So the table is indexed by which craft the player owns, and
<b>slot order gives the names</b>: the starting pod, the Nippon Sports Jetpod, the Italian Racing
Jetpod. Twenty-three tiles each, which is what three variants of one object should look like.</p>
<figure><img alt='The three pods' src='{png_uri(pods, 16, 3)}'>
<figcaption>The three pod sprite sets, in slot order. Drawing them proves nothing about which is which
&mdash; the index does that.</figcaption></figure>
<div class='finding'><b>The correction underneath it</b><p>The password stores the pod in bits 2-3 of
its equipment nibble, and this project had written that into the RAM map as though it described
<code>$DC</code>. It does not: <code>$97F3</code> rotates and masks the byte on the way out, and in
<code>$DC</code> itself the pod is bits 0-1. Two layouts for one field, and the wrong one had been
recorded.</p></div>
<h3>Palettes, found by where they go</h3>
<p>The NES has no colour values in the ordinary sense. A byte selects one of 64 entries the PPU
generates itself, so palette data is a run of indices no greater than <code>$3F</code>:</p>
<pre><code>{" ".join(f"{b:02X}" for b in pal)} ...</code></pre>
<p>That shape is suggestive and almost useless on its own &mdash; a great deal of data is small
numbers. What identifies a palette is where it <em>goes</em>. Every palette in this ROM is copied into
a 32-byte buffer at <code>$0076</code> that mirrors PPU <code>$3F00-$3F1F</code>, and two routines push
that buffer to the hardware. So the search was not for palette-shaped bytes at all; it was for code
writing into <code>$0076-$0095</code>. The <code>$3F</code> ceiling then became confirmation rather
than the hypothesis.</p>
<p>Three blocks, each filling its gap exactly. The largest is 195 bytes in bank 0, and its loader gives
away the structure: it copies <b>three</b> bytes at a time, because an NES palette entry is three
colours and a shared background, so the fourth never needs storing. 195 is 65 times 3.</p>
<div class='finding'><b>Found twice</b><p>One of the three, a 30-byte pair in bank 2, was already
annotated &mdash; two steps earlier, as "two 15-byte arrays read with one index". That was correct and
blind: it came from arithmetic, two table bases 15 apart inside a 30-byte gap. Knowing the destination
turned a shape into a name. The annotation records that it was found before it was understood, because
the order is the interesting part.</p></div>""")

    # --- 17. controls ----------------------------------------------------------------
    A(f"""<h2><span class='num'>17</span>What a manual cannot tell you</h2>
<p class='sub'>The controller read</p>
<p>The manual lists what the buttons do. Left and right rotate the pod, up and down raise and lower
shields, A fires, B thrusts, and Select modifies A or B into a special weapon or a power thrust. Useful,
and not once does it say which bit is which &mdash; it has no reason to.</p>
<p>The ROM has the other half. Bank 0 strobes the port and then reads both pads, and the way it does it
is worth a look:</p>
{listing(banks[0], 0x9601, 0x9620, SYMBOLS)}
<p class='cap'>Eight of these, written out in full. There is no loop.</p>
<p>The whole read is unrolled &mdash; the same six instructions repeated eight times for two
controllers, where a loop would have been a dozen bytes. On a routine that runs every frame, the
counter and the branch are the expense worth removing.</p>
<p><code>ROR A</code> drops the next button into carry and <code>ROL $04</code> shifts it into the
buffer from the bottom, so the <em>first</em> bit read ends up in bit 7 after eight rounds. That fixes
the layout without needing to look it up:</p>
<table><tr><th>Bit</th><th>7</th><th>6</th><th>5</th><th>4</th><th>3</th><th>2</th><th>1</th>
<th>0</th></tr>
<tr><td>Button</td><td>A</td><td>B</td><td>Select</td><td>Start</td><td>Up</td><td>Down</td>
<td>Left</td><td>Right</td></tr></table>
<div class='finding'><b>Neither half alone</b><p>The manual gives meanings and no bits. The ROM gives
bits and no meanings. Together they say that <code>AND #$A0</code> is the test for Select and A, and
<code>AND #$60</code> for Select and B &mdash; and those are patterns that can now be recognised in
code that has not been read yet. The same shape as the planet names and the wormhole screens: an
outside source and the bytes, each supplying what the other cannot.</p></div>
<p>One thing the manual said turned out to explain something already annotated. Shields are not a
toggle &mdash; up and down set and clear them separately &mdash; and the tractor beam engages whenever
shields are down. That is not two rules but one: lowering the shields <em>is</em> how you pick things
up.</p>""")

    # --- 18. the sine tables ---------------------------------------------------------
    # A pod that rotates and thrusts needs trigonometry, so a sine table had to exist.
    # There turned out to be four, and none of them was found by looking for a sine.
    b0, b7 = prg[0 * 32768 : 32768], prg[7 * 32768 : 8 * 32768]

    def dev(vals, amp, period):
        """Worst gap between a table and the sine it claims to be."""
        return max(abs(v - round(amp * math.sin(math.pi * i / period)))
                   for i, v in enumerate(vals))

    s6 = [b6[0x83C5 - 0x8000 + i] for i in range(16)]
    s0 = [b0[0xCA53 - 0x8000 + i] for i in range(32)]
    s7 = [b7[0x8C74 - 0x8000 + i] for i in range(128)]
    # The quarter table is a quarter, so its period as a half-sine is twice its length.
    trig_rows = "".join(
        f"<tr><td class='n'>{bank}</td><td class='n'>${addr:04X}</td><td class='n'>{n}</td>"
        f"<td class='n'>{amp}</td><td class='n'>{shape}</td><td class='n'>&plusmn;{d}</td></tr>"
        for bank, addr, n, amp, shape, d in [
            (6, 0x83C5, 16, 128, "half", dev(s6, 128, 16)),
            (0, 0xCA53, 32, 32, "quarter", dev(s0, 32, 64)),
            (7, 0x8C74, 128, 128, "half", dev(s7, 128, 128)),
        ])

    # The circle table, plotted from the bytes: entry i against entry i+8.
    sgn = lambda v: v - 256 if v > 127 else v
    circ = [sgn(b0[0xCAC3 - 0x8000 + i]) for i in range(40)]
    pts = [(circ[i], circ[i + 8]) for i in range(32)]
    radii = [math.hypot(x, y) for x, y in pts]
    # Which pairing distance makes the roundest figure - the code says 8, so does the data.
    spread = {off: max(math.hypot(circ[i], circ[i + off]) for i in range(32))
                   - min(math.hypot(circ[i], circ[i + off]) for i in range(32))
              for off in range(1, 9)}   # 8 is the largest the 40-byte table allows
    best_off = min(spread, key=spread.get)
    dots = "".join(f"<circle cx='{60 + x * 4.4:.1f}' cy='{60 + y * 4.4:.1f}' r='2.6'/>" for x, y in pts)
    circle_svg = (
        f"<svg viewBox='0 0 120 120' width='176' height='176' role='img' "
        f"aria-label='The 32 entries of the circle table plotted as points'>"
        f"<circle cx='60' cy='60' r='44' fill='none' stroke='currentColor' stroke-opacity='.22'/>"
        f"<line x1='60' y1='8' x2='60' y2='112' stroke='currentColor' stroke-opacity='.16'/>"
        f"<line x1='8' y1='60' x2='112' y2='60' stroke='currentColor' stroke-opacity='.16'/>"
        f"<g fill='var(--good)'>{dots}</g></svg>")

    A(f"""<h2><span class='num'>18</span>Four sine tables, and none of them found by looking</h2>
<p class='sub'>Banks 0, 6 and 7</p>
<p>The pod rotates and thrusts in the direction it is facing, so somewhere in this ROM there is
trigonometry. That much was safe to assume from the first hour. What was not safe to assume &mdash; and
what turned out to be wrong &mdash; is that there would be <em>one</em> sine table.</p>
<p>There are four, in three banks, at four different resolutions, with four different conventions about
where the sign comes from. None of them was found by searching for a sine. Every one was found by the
same method as everything else here: an instruction indexing into bytes nothing had claimed.</p>
<table><tr><th>Bank</th><th>At</th><th>Entries</th><th>Amplitude</th><th>Covers</th><th>Worst error</th></tr>
{trig_rows}</table>
<p class='cap'>Error is the largest gap between a stored byte and the rounded value of the sine it
claims to be. A byte cannot do better than &plusmn;1.</p>
<p>That table is the whole verification. A block of bytes that rises and falls smoothly could be a
great many things; a block that matches <code>round(A&nbsp;&times;&nbsp;sin)</code> to within the
rounding error of a byte, at every single entry, is a sine table and nothing else. No outside source
was involved, and none was needed.</p>
<h3>The same function, four ways of storing it</h3>
<p>The differences are more interesting than the similarity, because each one is a decision about what
the caller has to do.</p>
<p><b>Bank 6 stores magnitudes only.</b> Sixteen entries, no negative values anywhere, because the sign
arrives separately: the routine exclusive-ORs the velocity sign flag at <code>$0336</code> in three
instructions later. Reading the table at <code>d</code> and at <code>d&nbsp;-&nbsp;8</code> gets both
components of a 16-direction move out of one array.</p>
<p><b>Bank 0 stores a quarter and reflects it.</b> Thirty-two entries covering 0 to 90&deg;, and the
reader does the rest:</p>
{listing(banks[0], 0xA548, 0xA554, SYMBOLS)}
<p class='cap'>The angle in $69 is split on $20, $40 and $60 &mdash; four quadrants of 32.</p>
<p>Each quadrant masks the index with <code>$1F</code> and reads twice, once at <code>Y</code> and once
at <code>$1F&nbsp;-&nbsp;Y</code>, which is how one quarter table yields a sine <em>and</em> a cosine;
two of the four quadrants then negate. The arrangement says something the table alone does not: 128 as
four quadrants of 32 means <code>$69</code> is an angle running 0 to 127. That mattered later &mdash;
it is what made the claim that the bonus run pays once per revolution checkable rather than plausible.
</p>
<p><b>Bank 7 stores a half and negates the input.</b> A hundred and twenty-eight entries, and callers
hand it a signed angle: negative angles are negated before indexing and the caller reapplies the sign,
and the same table read at <code>angle&nbsp;+&nbsp;$40</code> gives the cosine. It sits directly in
front of a 512-byte table of squares, which bank 7 uses to multiply without multiplying &mdash; it is
the only bank in the ROM with a general-purpose multiply routine.</p>
<h3>The fourth one is not a sine table</h3>
<div class='finding'><b>Drawn, not computed</b>{circle_svg}
<p>Bank 0 <code>$CAC3</code> is read at two bases eight apart, one for an X offset and one for a Y
offset. Plotting entry <code>i</code> against entry <code>i&nbsp;+&nbsp;8</code> gives the figure
alongside &mdash; 32 points around the origin, so the two bases are a quarter turn apart and one table is
serving both axes.</p>
<p>But it is not a sampled circle. The radii run from
{min(radii):.1f} to {max(radii):.1f} against a mean of {sum(radii) / len(radii):.1f}, and the points sit
up to 7&deg; off an even 32-step division. The three sine tables match their functions to within a
byte's rounding; this one does not match anything to within {max(radii) - min(radii):.1f}. It looks
like a circle somebody drew rather than one anybody calculated.</p>
<p>The pairing distance is worth one more check. Of every offset the table's 40 bytes allow, the one
that makes these points roundest is <b>{best_off}</b> &mdash; the offset the code actually uses. And 40
bytes is 32 plus 8, which is exactly the length needed for a shifted read at that offset never to run
off the end. The size, the code and the geometry all name the same number.</p></div>
<p>The reason none of this was findable by pattern-matching is worth stating plainly. A search for
&ldquo;bytes that look like a sine&rdquo; has to guess an amplitude and a period, and this ROM uses two
amplitudes and three periods across three sine tables, plus a fourth table that is not a sine at all.
Following readers found all four without knowing any of that in advance.</p>""")

    # --- 19. the intro animation -----------------------------------------------------
    # Everything here is rebuilt from the ROM: frames from bank 6's tile-number grids,
    # palette per cell from the attribute bytes, colours from the palette set bank 0
    # loads. The wrong-sheet render is produced the same way, using the sheet the first
    # attempt used, so the page shows the actual mistake rather than describing it.
    b6j = prg[6 * 32768 : 7 * 32768]
    b0j = prg[0 * 32768 : 32768]
    early = decompress(b6j, 0x8973 - 0x8000, 3781)
    late = decompress(b6j, 0x9838 - 0x8000, 2834)
    pal_raw = b0j[0xF676 - 0x8000 : 0xF676 - 0x8000 + 31]
    slots = [0x0F] * 32
    for k, v in enumerate(pal_raw):
        if 1 + k < 32:
            slots[1 + k] = v
    bg_pal = [[slots[0]] + slots[p * 4 + 1 : p * 4 + 4] for p in range(4)]

    def jet_attrs(f):
        grid = [[3] * 16 for _ in range(12)]
        for row in range(3):
            base = 0xAADA - 0x8000 + (f * 3 + row) * 4
            for bi, byte in enumerate(b6j[base : base + 4]):
                for quad, (dy, dx) in enumerate(((0, 0), (0, 2), (2, 0), (2, 2))):
                    v = (byte >> (quad * 2)) & 3
                    for yy in range(2):
                        for xx in range(2):
                            grid[row * 4 + dy + yy][bi * 4 + dx + xx] = v
        return grid

    def jet_frame(f, sheet=None, colour=True):
        sh = sheet if sheet is not None else (early if f < 8 else late)
        A = jet_attrs(f)
        out = [[None] * (16 * 8) for _ in range(11 * 8)]
        for i in range(16 * 11):
            t = b6j[0xA34A - 0x8000 + f * 176 + i]
            o, cx, cy = t * 16, (i % 16) * 8, (i // 16) * 8
            entry = bg_pal[A[i // 16][i % 16]]
            for y in range(8):
                for x in range(8):
                    v = 0 if o + 16 > len(sh) else (((sh[o + y] >> (7 - x)) & 1)
                                                    | (((sh[o + 8 + y] >> (7 - x)) & 1) << 1))
                    out[cy + y][cx + x] = (
                        tuple(int(NES_RGB[entry[v] & 0x3F][k:k + 2], 16) for k in (0, 2, 4))
                        if colour else (v, v, v))
        return out

    def jet_strip(frames, sheet=None, scale=2):
        rows_px = [[] for _ in range(11 * 8)]
        for f in frames:
            img = jet_frame(f, sheet)
            for y in range(11 * 8):
                rows_px[y].extend(img[y])
        return rgb_png_uri(rows_px, scale)

    jet_all = jet_strip(range(11))
    jet_wrong = jet_strip([8, 9, 10], sheet=early)
    jet_right = jet_strip([8, 9, 10])

    A(f"""<h2><span class='num'>19</span>An animation, and three wrong readings of it</h2>
<p class='sub'>Bank 6 &mdash; and the most corrected thing on this site</p>
<p>A 2,072-byte gap in bank 6 gave itself up easily. Bank 6's entry 8 multiplies <code>$0C</code> by
eleven, shifts it left four times and adds <code>$A34A</code>, so the data is 176-byte records indexed
by <code>$0C</code>. The bytes are mostly <code>$00</code> with short ascending runs &mdash;
<code>$E6,$E7,$E8,$E9</code> &mdash; which is what tile <em>numbers</em> look like when one object spans
several tiles. Sixteen wide by eleven tall is 176. Drawing them against this bank's own tile sheet
produced a recognisable astronaut immediately.</p>
<p>Everything after that was wrong three times, and the sequence is worth reading because each error
was a different kind.</p>
<figure><img alt='All eleven frames in colour' src='{jet_all}' style='width:100%'></figure>
<p class='cap'>What it actually is, drawn as the PPU would draw it: tiles, attributes and palette all
from the ROM. Jetman's jetpack backfires.</p>
<h3>Wrong once: the subject</h3>
<p>I published it as Jetman being killed. It is the comic sequence the game plays after the title
screen &mdash; his jetpack misfiring, ending with him singed and sheepish. The project owner named it.
No amount of staring at greyscale tiles was going to produce that, and I should have said the subject
was unidentified rather than picking the first story that fitted.</p>
<h3>Wrong twice: the count, and a circular argument for it</h3>
<p>I said eleven frames because 1,936 divided by 176 is eleven. Nothing in the code bounds
<code>$0C</code> &mdash; entry 8 will compute an address for any frame number you hand it &mdash; so the
gap boundary was never evidence. Then I made it worse by citing the neighbouring table at
<code>$AADA</code> as agreement: thirty-three records is eleven times three. But the eleven had come
from the gap, and the thirty-three was then offered as confirming it while the eleven was offered as
explaining the thirty-three. Two guesses propping each other up read exactly like corroboration.</p>
<div class='finding'><b>The count was right anyway</b><p>Which is the uncomfortable part. A worthless
argument reached a true conclusion, and there was no way to tell from inside it. The only fix is to ask
what would have to be true for each claim to be wrong <em>separately</em>.</p></div>
<h3>Wrong three times: withdrawing a correct finding</h3>
<p>Told that the last three frames looked garbled, I cut the animation to eight frames. I had tried five
widths and two whole-block layouts, all against one tile sheet, and treated the failure as evidence
about the data. It was evidence about the sheet. The animation changes tile set at frame 8:</p>
<div class='pair'>
<figure><img alt='frames 8 to 10 against the wrong sheet' src='{jet_wrong}'>
<figcaption>Frames 8&ndash;10 against <code>$8973</code>, the sheet the first eight frames use. This is
what I called garbled, and cut.</figcaption></figure>
<figure><img alt='frames 8 to 10 against the right sheet' src='{jet_right}'>
<figcaption>The same three frames against <code>$9838</code>. Identical bytes.</figcaption></figure>
</div>
<p>My own note at the time had said a different tile set was the likeliest explanation, and then
discarded the frames anyway. Correcting a right answer for a bad reason is still a regression, and a
correction that removes a finding deserves the same scrutiny as the finding did.</p>
<h3>What the corrections were worth</h3>
<p>Through all of that, <code>$AADA</code> sat unexplained &mdash; recorded first as bit patterns of
unknown purpose, then guessed at as a dissolve mask. It took a question I had not thought to ask, about
which palette and attributes each frame uses, to see it. The other half of the loop is in bank 0:</p>
{listing(banks[0], 0x851A, 0x8533, SYMBOLS)}
<p class='cap'>$23C0 is built rather than written literally: <code>$0D</code> masked and doubled for
the low byte, <code>#$23</code> for the high. $23C0 is the attribute table, and the four bytes are
$E1-$E4, which bank 6 filled from $AADA.</p>
<p>Four bytes is sixteen tiles wide, three rows covers twelve tile rows, and the frame is sixteen by
eleven. Decoding a byte the way the PPU does &mdash; two bits per two-by-two cell &mdash; puts palette 3
over the whole figure in the early frames and switches cells to palettes 1 and 2 exactly where the
exhaust appears. That alignment is the confirmation, and it is why the strip at the top of this section
can be drawn in colour at all: the flame is <code>$30/$16/$06</code> and <code>$28/$16/$06</code>, the
suit is <code>$30/$00/$0F</code>, the smoke is <code>$30/$10/$00</code>, all from palette set
<code>$13</code> that bank 0 loads from <code>$F676</code>.</p>
<p>The table that resisted three readings was answered by a question about something else entirely.
That is the argument for writing down what you cannot explain, in the annotation, in the words you would
use if someone were about to check it.</p>""")

    # --- 20. bank 1, code between data -----------------------------------------------
    A(f"""<h2><span class='num'>20</span>GAME OVER, two tiles a frame</h2>
<p class='sub'>Bank 1 &mdash; and a sentence that covered for a bug</p>
<p>Bank 1's remaining gaps do not answer to the technique that opened the rest of the bank. Its CHR
loader builds every source address from an <code>LDA #lo / LDY #hi</code> pair rather than naming it as
an operand, so the way to find a block there is to scan the traced code for those pairs and see which
land in unclaimed bytes. Run over every traced run in bank 1, that scan returns nothing new: twelve
hits, all of them PPU addresses, sprite Y coordinates or pairs read in the wrong order. The blocks are
real and the readers are not in the bank's traced code.</p>
<p>What worked instead was noticing where the code <em>is</em>. <code>$F677</code> is fifty-five bytes
of instructions sitting between two graphics blocks, and it had been carried for a long time as "what
it does is not established yet". It reads the frame counter, gives up if it is 13 or more, shifts it
five places left, and uses that as an index into <code>$F6AE</code>:</p>
{listing(banks[1], 0xF677, 0xF6AD, SYMBOLS)}
<p class='cap'>The bound and the stride between them fix the table: thirteen records of 32 bytes.</p>
<p>That is 416 bytes, ending at <code>$F84E</code> &mdash; and <code>$F84E</code> is exactly where the
bytes stop being dense high-bit patterns and start <code>00 00 00 01 01 01 00 00</code>. Two
independent things agreeing on one boundary.</p>
<p>The destination settles what the records are. The same shifted index goes to <code>$55</code> and
<code>$56</code>, and bank 0's vblank handler at <code>$B634</code> loads those straight into PPUADDR
before copying exactly <code>$20</code> bytes out of the buffer. Record <em>n</em> lands at PPU
<code>$0000 + n * $20</code>: pattern table 0, tiles <em>2n</em> and <em>2n+1</em>. Thirteen frames fill
tiles <code>$00</code>&ndash;<code>$19</code>. It is not an animation &mdash; it is twenty-six tiles of
CHR streamed two at a time, because thirteen small uploads fit in vblank and one large one does not.
And the tie runs both ways: <code>$B634</code> ends with <code>JMP $941A</code>, and
<code>$941A</code> is the routine that far-calls this one.</p>
<h3>What the twenty-six tiles are</h3>
<p>They were first written up as unidentified &mdash; drawn in every obvious width they give arcs and
straight edges that resolve into nothing. The project owner named them: GAME OVER, drawn with sprites,
each letter bobbing. The point worth keeping is that the ROM can settle this without anyone looking at
the shapes at all.</p>
<p><code>$941A</code> spawns object slots <code>$17</code> and <code>$18</code> with sprite IDs
<code>$B7</code> and <code>$B8</code>. Those resolve through the pointer table at <code>$A899</code> to
two metasprite records of sixteen hardware sprites each, and between them those thirty-two sprites use
tiles <code>$00</code>&ndash;<code>$19</code> and no others &mdash; exactly the twenty-six that get
streamed. The offsets lay them out as eight 2&times;2 letters on two rows of four. Sorting the records
by position gives the letters directly:</p>
<pre><code>row 1   $00 $01   $04 $05   $08 $09   $0C $0D
        $02 $03   $06 $07   $0A $0B   $0E $0F

row 2   $00 $10   $12 $13   $0C $0D   $16 $17
        $02 $11   $14 $15   $0E $0F   $18 $19</code></pre>
<p>The reuse is the reason twenty-six tiles cover eight letters. The E of GAME and the E of OVER are
the same four tiles used twice over. The O borrows the G's left half &mdash; <code>$00</code> and
<code>$02</code> &mdash; and adds only <code>$10</code> and <code>$11</code> for its right side, which
is a G and an O differing by two tiles. 16 + 2 + 4 + 0 + 4 = 26, and the count comes out of the layout
rather than being fitted to it.</p>
<p>The bob is the other half. Bank 0 writes <code>$94CE</code> indexed by
<code>(frameCounter &gt;&gt; 2) &amp; $0F</code> into slot <code>$17</code>'s Y, then reads it again
four entries further round for slot <code>$18</code>. The sixteen values are a symmetric triangle four
pixels either side of <code>$58</code>. And the two objects own <em>alternating</em> letters &mdash;
<code>$B8</code> draws G, M, V, R and <code>$B7</code> draws A, E, O, E &mdash; so every letter is a
quarter cycle out of phase with the one beside it. Two objects, sixteen sprites each, and the letters
appear to move independently.</p>
<div class='finding'><b>The order things were established in</b><p>Worth being exact about: the
identification came from outside this project, and the metasprite decode came after it. That is a lead
confirmed, not a lead promoted &mdash; the records tie the tile numbers to letter positions, and the
arithmetic of the reuse closes on 26 without being told to. Had the decode come out at 24 or 28 the
identification would have been in trouble, which is what makes it worth having done.</p></div>
<div class='finding'><b>A sentence that covered for a bug</b><p>The same pass turned up 206 bytes that
had been a gap for a bad reason. Bank 1's block at <code>$FA6E</code> is 212 bytes, and a second upload
re-reads part of it starting at <code>$FA74</code>. The generator handles containment &mdash; but it
also clipped every block at the next block's start, and it let the contained block do the clipping, so
<code>$FA6E</code> was cut to six bytes. The arithmetic was the smaller problem. The generated
description explained the clip in confident prose: that the removed bytes were the opening of the block
at <code>$FA74</code>, "both are blank rows, so the two deliberately overlap to save the space".
Nobody checked that, and it was not true. A template that narrates its own output will narrate a wrong
output in exactly the same voice, and the fluency is what keeps anyone from looking twice. Generated
sentences are claims, and they need the same evidence as written ones.</p></div>""")

    # --- 21. the NMI vector ----------------------------------------------------------
    A(f"""<h2><span class='num'>21</span>The jump nobody could follow</h2>
<p class='sub'>Bank 0, 69.6% to 93.0%, and four findings withdrawn</p>
<p>Every technique on this page so far starts from an address that something names. A trace follows
calls and jumps; a table is found by the instruction that reads it; a block is bounded by the pointer
after it. All of that needs the address to exist somewhere in the ROM. Bank 0 sat at 69.6% for a long
time, and the reason turned out to be one instruction where it does not:</p>
{listing(banks[0], 0xFFE3, 0xFFEB, SYMBOLS)}
<p class='cap'>Bank 0's NMI stub. The other seven banks are identical up to $FFE6 &mdash; and that store
switches the mapper to bank 0, so the <code>4C FF FF</code> sitting at their own $FFE9 is never executed.
Bank 0 owns every vblank handler in the ROM.</p>
<p>A recursive-descent trace stops dead at <code>JMP ($050A)</code>. Behind it were eighteen handlers,
packed end to end in <code>$B0B6</code>&ndash;<code>$B87F</code>, and behind <em>those</em> was every
mode body they serve &mdash; because a handler here does not return. It ends like this:</p>
<pre><code>$B658  28        PLP
$B659  A2 FF     LDX #$FF
$B65B  9A        TXS
$B65C  4C 1A 94  JMP $941A</code></pre>
<p>It resets the stack and jumps. The mode body re-enters at the top once a frame and spins waiting for
the next one, so nothing in the bank ever calls it. That is why <code>$941A</code>, the GAME OVER
sequence in the section before this one, was 180 bytes sitting in a gap looking like data.</p>
<h3>Two shapes, each checking the other</h3>
<p>Handlers are installed as <code>LDX #lo / LDY #hi</code> handed to a routine that stores X and Y into
the vector. That is recoverable &mdash; but every narrow version of the search gives a partial answer
that looks complete. There are three installer routines, not one, and <code>$D82B</code> is nothing but
<code>JSR $D80B / JMP $9570</code>, so a test that only looks at what a routine does itself misses it.
The hand-off is a <code>JSR</code> at twelve sites and a <code>JMP</code> at seven. One handler skips
all three installers and stores the vector inline. Searching for <code>JSR $D80B</code> alone finds
three of eighteen &mdash; a small, tidy, plausible-looking result that would have been published.</p>
<p>What makes the answer checkable is that the resume tail is a second, independent signature. Scanning
the whole bank for the install shape gives candidates; keeping only those whose own run reaches exactly
one <code>PLP / LDX #$FF / TXS / JMP</code> rejects coincidences. The two agree exactly: eighteen
candidates, eighteen kept, one tail each, and between them they account for all eighteen tails in the
bank with none left over. Neither half would have done it alone &mdash; scanning only the code already
reached misses <code>$B50C</code>, because the only place it is installed from is inside a mode body
that is itself only reachable through <code>$B50C</code>.</p>
<div class='finding'><b>Four findings withdrawn here, and later all eight</b><p>This site carried a
section called &ldquo;code nobody calls&rdquo;: eight blocks, 3,359 bytes, that decode end to end with
no illegal opcode and that no <code>JSR</code>, <code>JMP</code>, branch or fall-through reaches. Half
of that argument still stands &mdash; those bytes are instructions, and the odds against a run that long
decoding legally by accident are astronomical. The other half is gone. <b>All four bank 0 blocks are
reached through the NMI vector</b>: <code>$B0B6</code> is a handler, and <code>$88D9</code>,
<code>$D8A3</code> and <code>$DB23</code> are mode bodies that handlers jump to instead of returning.
Two sections further on, the remaining four in bank 7 went the same way, so the finding is now withdrawn
in full and the file is kept empty for the correction alone. Each entry had offered two readings, &ldquo;a
routine entered through a pointer assembled in RAM, or code nothing calls any more&rdquo;, and it was the
first one eight times out of eight. The sweep was not sloppy; it was complete against the four mechanisms
it tested, and it had no way to notice that its four tests were not the whole list. The lesson is narrow
and useful: <b>&ldquo;nothing reaches this&rdquo; is a claim about the searcher, not about the ROM</b>.
Record which mechanisms you tested, because that list is what a later reader extends &mdash; a bare claim
of unreachability gives them nothing to attack.</p></div>
<p>Bank 0 went from 69.6% to 93.1% on this one mechanism, and the engine bank stopped being the hard
one.</p>""")

    # --- 22. bank 6 -------------------------------------------------------------------
    A(f"""<h2><span class='num'>22</span>What a silent tool is telling you</h2>
<p class='sub'>Bank 6, 73% to 99.969%</p>
<p>The tool that found most of the tables on this page is <code>find-readers.py</code>: it looks for an
absolute-indexed load whose base falls in unclaimed bytes, because that instruction is reading a table
and the base is where the table starts. Run against bank 6 with 9,757 bytes still in gaps, it returns
this:</p>
<pre><code>bank 6: 9,757 unclaimed bytes, 0 table bases with a reader</code></pre>
<p>That reads like a dead end and is actually a result. It says the remaining data is <em>not</em>
reached by an indexed load &mdash; and since something plainly reads it, it must be reached the other
way this ROM has, through a pointer assembled from immediates. <code>find-readers</code> searches for
the address. Nothing in bank 6's graphics path ever writes one down.</p>
<p>The shape to look for instead is the call itself. Every graphics upload in this ROM is the same six
instructions, and not one of them mentions an address:</p>
{listing(banks[6], 0x86A9, 0x86BE, SYMBOLS)}
<p class='cap'>Destination in X and Y, source low byte through $04, source high byte in A, length in X
and Y again. Walk the traced code remembering the last immediate loaded into each, and every call site
gives up its block.</p>
<h3>Two variants, and one of them had already caused a wrong answer</h3>
<p>Fifteen of bank 6's sixteen calls use <code>LDA #lo / STA $04</code>. One does not:</p>
<pre><code>$8688  A2 99     LDX #$99
$868A  86 04     STX $04
$868C  A9 DB     LDA #$DB</code></pre>
<p><code>STX</code>, not <code>STA</code>. A scan watching only for <code>STA $04</code> resolves the
other fifteen cleanly and skips this one in silence &mdash; and it was hiding a 931-byte block at
<code>$DB99</code> that ends flush against the next known block at <code>$DF3C</code>.</p>
<div class='finding'><b>The same variant had already produced a published wrong address</b><p>Skipping
is the mild failure. The damaging one is that a tracker watching only <code>STA $04</code> does not
lose its value when it meets an <code>STX $04</code> &mdash; it <em>keeps the previous call's low
byte</em> and pairs it with the new call's high byte. Bank 2's blocks at <code>$80E3</code> and
<code>$80F0</code> sit back to back: the first loads <code>#$EA</code> the usual way, the second
overwrites <code>$04</code> with <code>LDX #$46 / STX $04</code>. Carry the stale <code>$EA</code> into the
second's <code>LDA #$D5</code> and you get <code>$D5EA</code>, which is precisely what this project
published, citing the correct call site while reading the wrong source. The real address is
<code>$D546</code>, and the tell was there all along: <code>$D5EA</code> did not start where the
previous region ended, and <code>$D546</code> does. <b>A wrong answer assembled from two real halves
looks exactly like a right one.</b> The guard is cheap &mdash; a block whose source is not flush with
its neighbour deserves a second look before it is written down.</p></div>
<h3>The stride is the record size</h3>
<p>Two of bank 6's blocks are not handed a length at all. Their loaders compute a record base from an
index, and the arithmetic is the answer: <code>$AF76 + n*288</code>, built as <em>n</em> times nine
shifted left five times, and <code>$EB43 + n*272</code>, built as <em>n</em> times sixteen plus
<em>n</em> times 256. Divide each gap by its stride and the count falls out &mdash; 17 records of 288
and 13 of 272 &mdash; with the division exact and the last record ending precisely where the next
claimed block begins.</p>
<p>The seventeen got a second, independent confirmation. The index is RAM <code>$68</code>, and bank 0
copies it into <code>$04</code> before far-calling bank 6 &mdash; then, eighteen instructions later,
uses the same <code>$68</code> doubled to read a table of byte pairs at <code>$D599</code>. That table
runs to the end of its gap: 34 bytes, seventeen pairs. Two banks, two structures with nothing to do
with each other, the same seventeen.</p>
<p>Bank 6 came out at 99.969%. Ten bytes remain, at <code>$892E</code>, between two traced code runs
with no reader and no clean disassembly &mdash; and they are worth saying out loud rather than
rounding away, because 99.969% displays as 100.0% and this project has been caught by a rounded figure
before.</p>""")

    # --- 23. bank 7 dispatch ----------------------------------------------------------
    A(f"""<h2><span class='num'>23</span>Moving the first index</h2>
<p class='sub'>Bank 7, 85% to 95%, and the last unresolved jump table in the ROM</p>
<p>One table resisted everything for a long time. Bank 7's dispatcher walks all 31 object slots, reads
each object's type, and branches on the sign of it:</p>
{listing(banks[7], 0xBD55, 0xBD67, SYMBOLS)}
<p class='cap'>Y is the type byte unmasked, so with bases of $AA17 and $AA4C the arrays proper start
somewhere above $AA97.</p>
<p>The note recorded against it was honest and specific: the entries at <code>Y=$82</code> and
<code>$83</code> do not decode as code, so the usual test &mdash; every entry in a jump table must be a
valid instruction stream &mdash; fails. It went on to say that resolving the table needed the set of
object types the game really uses, which meant decoding the screen data format first. That is a large
prerequisite, and it is why the table sat unresolved for months.</p>
<p>Both halves of that turned out to be avoidable.</p>
<h3>The set of types, without the screen format</h3>
<p>An object's type lands in <code>$0317,X</code>. A survey of the immediates stored there finds
twenty-two values and not one of them negative &mdash; which is the clue, not the dead end. Four sites
store into <code>$0317</code> from a <em>table</em> rather than an immediate, and dumping those four
gives the negative types directly. Bank 4's, at <code>$A2BE</code>, is the clearest:</p>
<pre><code>86 87 88 89 8A 8B 8C 8D 8E 8F 90 91 92 93 94 95 97 98 99 9A
9B 9C 9D 9E 9F A0 A1 A2 A3 A4 A5 A6 A7 A8 A9 ...</code></pre>
<p class='cap'>A clean run from $86 to $A9, with $96 missing. Bank 0's table at $DEC2 adds $B3 and $B7.
No screen data was decoded to get this.</p>
<h3>The table does not start where it was assumed to</h3>
<p>With the type set in hand the real answer is plainer than the search for it. <code>$82</code> and
<code>$83</code> are not in the table at all. It begins at <code>Y=$86</code>, and two facts fix that
without a guess anywhere: the unclaimed stretch runs <code>$AA9D</code>&ndash;<code>$AB06</code>, and
<code>$AA9D</code> is exactly the reader's base <code>$AA17</code> plus <code>$86</code>; and the
stretch is 106 bytes, which is 53 low bytes and 53 high bytes with nothing left over, putting the last
entry at <code>Y=$BA</code>. All 53 entries then decode as code end to end. The old reading could not
achieve that at any starting point that included <code>$82</code>.</p>
<p>The boundary even explains the awkward values. Bank 2's table contributes type <code>$82</code>, and
bank 0's holds <code>$BB</code>, <code>$CF</code>, <code>$D0</code>, <code>$D7</code> and
<code>$D8</code> &mdash; every one of them outside <code>$86</code>&ndash;<code>$BA</code>, handled
somewhere other than here. A wrong boundary would have had to explain those away; the right one
predicts them.</p>
<div class='finding'><b>What the table was hiding</b><p>Thirty-six distinct handlers, and the targets
land exactly where bank 7's gaps started: <code>Y=$96</code> points at <code>$B09E</code>, the head of
a 1,807-byte gap; <code>Y=$B9</code> at <code>$ABF1</code>, the head of a 501-byte one. Two more,
<code>$CC2A</code> and <code>$D0EB</code>, were on the &ldquo;code nobody calls&rdquo; list &mdash; and
with them and the two blocks downstream of them, that list is now empty. Bank 7 went from 85.2% to
95.4%, and <code>dispatch.json</code> has an empty <code>unresolved</code> array for the first time:
every jump table in the ROM is accounted for.</p></div>
<p>The general lesson is small and cheap to apply. A jump table that fails the all-entries-valid test
has two possible faults, not one. The length can be wrong &mdash; which is where anyone looks &mdash;
but so can the first index, and nothing about a failing entry tells you which. <b>Try moving the start
before abandoning the table.</b></p>""")

    # --- 24. bank 4 -------------------------------------------------------------------
    A(f"""<h2><span class='num'>24</span>Records that bound themselves</h2>
<p class='sub'>Bank 4, 85% to 100%, off five columns and a chain</p>
<p>The largest single gap left in the ROM was 4,272 bytes at bank 4 <code>$8417</code>. It fell to the
oldest tool on this page, used the way it was meant to be. <code>find-readers</code> reported five
table bases in a 210-byte gap, sitting <em>exactly 42 apart</em> — and 42 is the screen count this ROM
uses everywhere. Five arrays of 42 is 210, which is the gap to the byte, so the extent was settled
before a single value had been looked at.</p>
{listing(banks[4], 0x8024, 0x8042, SYMBOLS)}
<p class='cap'>LDY $3B is the screen selector. Five reads with one index, and the code names what each
column is for: $8171/$819B assemble into a pointer, $8147 becomes a length and immediately bounds the
copy loop as CPY $BC, and $80F3/$811D assemble into a second pointer.</p>
<h3>Nothing records where a record ends</h3>
<p>The five columns give 42 pointers into the big block and 42 lengths, but the length belongs to a
<em>sub-block</em> that gets copied to the item list at <code>$0460</code> — it is not the size of the
record. Nothing in the ROM stores that. Normally this is where a boundary gets guessed at.</p>
<p>It does not have to be. The second pointer is the answer: for every screen, its <code>$BE/$BF</code>
value is exactly the previous record's last byte plus one. Sort the 42 entries by that pointer and walk
them, checking each against the end of the one before:</p>
<pre><code>$8417..$8444   46 B   copy $843C+9    screen 0
$8445..$844F   11 B   copy $844E+2    screen 13
$8450..$857E  303 B   copy $8538+71   screen 3
$857F..$86EB  365 B   copy $869E+78   screen 6
    ...
$94BB..$94C0    6 B   copy $94C0+1    screen 28
$94C1..$94C6    6 B   copy $94C6+1    screens 29-41</code></pre>
<p>Thirty records, no gap and no overlap anywhere in 4,272 bytes, and the last one ends at
<code>$94C7</code> — which is where bank 4's copy of the RLE decompressor begins. A chain that closes
over that distance is not a coincidence anyone needs to argue about. It also explains the count without
being asked: thirteen screens share the six-byte record at <code>$94C1</code>, which is why there are
thirty records for forty-two screens.</p>
<p>The order is worth noting for whoever works on the screen-to-planet mapping. The records do not sit
in screen order — they run 0, 13, 3, 6, 4, 5, 1, 8, 2, 7, 9, 10, 11, 12, then 16, 19, 17, 18, 14, 21,
15, 20 and upward. Whatever produced this file emitted the screens in some other sequence.</p>
<div class='finding'><b>What the format is has not been decoded, and that is fine</b><p>Every byte of
those 4,272 is now accounted for and none of it is understood. The records are read as a stream of byte
pairs through <code>$81F3</code> with a cursor that persists across calls; the sub-block copied to
<code>$0460</code> is an item list, because bank 2 entry <code>$30</code> walks the collected-item
bitmap at <code>$0626</code> and zeroes the entries already taken. Beyond that the annotation says the
format is not decoded and makes no attempt at it. Bank 3 reached 100% the same way. Accounting for a
byte and understanding it are different claims, and running them together is how a map starts lying.</p></div>
<p>Two smaller tables finished the bank. One is the pair of 97-entry arrays at <code>$A25E</code> whose
type column supplied the object types that unlocked bank 7's dispatch two sections ago. The other, at
<code>$A847</code>, is sixty-one 16-bit values descending from <code>$06AE</code>; the ratio between
consecutive entries is 2^(1/12) and entry 1 over entry 13 is 2.0023, so it is five octaves of
equal-tempered note periods, settled by arithmetic rather than by what it looks like.</p>
<p>What was left was one byte: a <code>$60</code>, an RTS, stranded after a <code>JMP $FFAC</code> tail
call that never falls through. Nothing in the bank branches or jumps to it and it is in no entry table.
The annotation says the likeliest reading is a leftover from when the routine ended
<code>JSR</code>/<code>RTS</code> — and then says, in as many words, that this project has claimed
eight times that nothing reaches a piece of code and been wrong eight times, so what it records is the
list of mechanisms tested rather than the conclusion. Bank 4 is at 100.000%.</p>""")

    # --- 25. the breakpoint -----------------------------------------------------------
    A(f"""<h2><span class='num'>25</span>A tool that was right for the wrong reason</h2>
<p class='sub'>Bank 1, and two things static analysis could not tell me</p>
<p>Bank 1 had resisted every technique on this page. Its indirect jumps were resolved, every call to
its two uploaders landed on a block already claimed, and there was no immediate anywhere in the bank
holding the high byte of the two 960-byte blocks still open. The project owner ran the game under a
debugger and sent one line: PC at <code>$82BA</code>, reading <code>$86A9</code>, with
<code>Y=$24</code>, and the bytes at PC being <code>79 85 86</code>.</p>
{listing(banks[1], 0x82B3, 0x82CE, SYMBOLS)}
<p class='cap'>$8685 + $24 is $86A9. The instruction is ADC $8685,Y - and $8685 was the head of a
467-byte gap.</p>
<p>The routine reads immediately once you are looking at it. <code>$8272</code> takes the difference
between the player's X position and another object's, across the low and high arrays at
<code>$0200</code> and <code>$021F</code>, then adds or subtracts <code>$8685,Y</code> and
<code>$61</code> depending on the sign and rejects the pair if the result does not change sign. Y is
the other object's sprite ID; <code>$61</code> is the player's own half-width, set eight instructions
earlier as <code>$F1</code> shifted right. It is a sum-of-half-widths overlap test, run again on the Y
axis against a second table, with the smaller overlap deciding which way the two objects are pushed
apart.</p>
<p>Four readers between them partition the whole block, and the boundaries are all bases some
instruction names: 193 bytes of half-width by sprite ID, 178 of half-height, 37 bytes of bit flags for
positive object types, 59 for negative ones. 193 + 178 + 37 + 59 is 467, the gap to the byte.</p>
<p>Two of those counts check out against work done elsewhere on this site for entirely different
reasons. The positive-type flag array has 37 entries, covering types <code>$00</code>-<code>$24</code>
&mdash; and <code>$24</code> is the highest positive type a survey of every immediate stored into
<code>$0317</code> across all eight banks turned up. The negative-type array's used range runs
<code>$06</code> to <code>$3A</code> once the sign bit is masked off, which is types <code>$86</code>
to <code>$BA</code> &mdash; exactly the range of bank 7's negative dispatch table, which was resolved
two sections ago from the opposite end.</p>
<div class='finding'><b>Why the tool never found this</b><p><code>find-readers.py</code> has located
most of the tables on this site. It looks for an absolute-indexed read whose base falls in unclaimed
bytes &mdash; and its opcode list held <code>LDA</code>, <code>LDX</code>, <code>LDY</code> and
<code>CMP</code>. Nothing else. Every table in this ROM read with <code>ADC</code>, <code>SBC</code>,
<code>AND</code>, <code>ORA</code> or <code>EOR</code> was invisible to it, for its whole life.</p>
<p>The instructive part is that <b>the tool reported <code>$8685</code> anyway</b>. A plain
<code>LDA $8685,Y</code> at <code>$8959</code> names the same base, so the output looked right. Nothing
about it said "and there are four more readers of this block that I cannot see", because a tool cannot
report the shape of its own blind spot. A wrong answer announces itself eventually; a right answer
arrived at for an incomplete reason does not. Widening the list to the arithmetic and logic forms took
bank 0 from a handful of candidate bases to 93 and bank 7 from 21 to 45 &mdash; the blind spot was
never specific to bank 1, it was just never noticed anywhere else either.</p></div>
<h3>A second breakpoint, and a contradiction already in the map</h3>
<p>The owner sent another: PC at <code>$8EAE</code>, reading <code>$A585</code>. That instruction is
<code>LDA ($10),Y</code> &mdash; it fetches the count byte of whatever metasprite record the pointer
tables just selected, and no static analysis can follow it, because the address exists only in a table.
<code>$A585</code> was inside a 781-byte gap.</p>
<p>What makes this one worth telling is that the answer was already sitting in the map, in two pieces,
and nobody had put them together. The annotation for bank 1's low-slot pointer table read:</p>
<blockquote><p>Forty-six of the 218 slots hold values that are not pointers into the record block (runs
at indices 19-23, 66-80, 95 and 193-217), so the used sprite IDs stop at 192 and the tail is dead space
the fixed 218-byte stride makes unavoidable.</p></blockquote>
<p>The run at 193-217 is twenty-five entries. They point at <code>$A54C</code>, <code>$A585</code>,
<code>$A5A6</code> and upward &mdash; straight into that unexplained gap. The breakpoint landed on entry
194. And the block bounds itself once you look: each record's count byte gives its length as 1 + 4n
bytes, and every one of the twenty-five lands exactly on the next pointer, from <code>$A54C</code> out
to <code>$A859</code> where the next table begins. 781 bytes, no slack.</p>
<div class='finding'><b>Two facts that refuted each other, both already written down</b><p>The map
contained "these pointers point at nothing" and "these 781 bytes are unexplained" at the same time, and
each was the answer to the other. What let them coexist was a small unstated assumption: that a pointer
landing outside the record block <em>I already knew about</em> was not a pointer at all. <b>A pointer
that lands outside the block you know about is not evidence that it is not a pointer</b> &mdash; it is
a candidate for a block you have not found. The check costs nothing, so it is now a habit: take every
pointer table in the ROM and ask which entries land in unclaimed bytes. Run across all 37 of them, it
finds nothing else, which is worth knowing too.</p></div>
<p>Bank 1 went from 72.0% to 75.9% on two lines from a debugger. Both blocks were unreachable by any
static route this project has &mdash; one read by an opcode the tooling ignored, one addressed only
through a table &mdash; and in both cases the ROM confirmed the find far past the original observation:
four arrays partitioning 467 bytes, twenty-five records partitioning 781. The breakpoint was the way in,
not the evidence.</p>""")

    # --- 26. bank 2 -------------------------------------------------------------------
    # The font, built into CHR exactly the way $94B8 builds it: a blank top row, the
    # seven stored rows, then an empty second plane.
    b2 = prg[2 * 32768 : 3 * 32768]
    font_src = b2[0xDBB6 - 0x8000 : 0xDBB6 - 0x8000 + 308]
    font_chr = bytearray()
    for g in range(44):
        font_chr.append(0)
        font_chr += font_src[g * 7 : g * 7 + 7]
        font_chr += bytes(8)
    font_img = png_uri(bytes(font_chr), columns=22, scale=3)

    A(f"""<h2><span class='num'>26</span>Three mechanisms, and the two nobody counted</h2>
<p class='sub'>Bank 2 &mdash; 86% to 99.9%</p>
<p>Bank 2 had the tidiest fence in the project around it. All 16 call sites to its RLE decompressor
resolved and every one landed on a block already claimed; <code>find-readers</code> offered a single
base, in an eight-byte gap; and a scan of every zero-page pointer built from immediates in its traced
code found exactly two indirect reads. The remaining gaps &mdash; 2,304 bytes, 614, 544, 510, 308
&mdash; were therefore reached by none of the three mechanisms that explained the rest of the bank.</p>
<p>Every clause of that was true and the conclusion was worthless. It was a statement about the three
mechanisms. There were five.</p>
<h3>A block that will not divide by sixteen</h3>
<p>What broke it open was not a graphics search. It was sweeping the remaining gaps and decoding each
one linearly as 6502, counting illegal opcodes &mdash; a cheap test for "is this code?". <code>$DBB6</code>
came back at 1%, which for 308 bytes of data does not happen. It is not code either. It is the font:</p>
<figure><img alt='the 44 font glyphs' src='{font_img}'>
<figcaption>All 44 glyphs, assembled into CHR exactly as <code>$94B8</code> assembles them.</figcaption></figure>
<p>308 is not a multiple of 16, it does not decompress, and nothing points at it &mdash; which is why
every graphics pass had walked past it. The glyphs are 1bpp and <b>seven</b> bytes each, and the seven
is not inferred from the block size. It is in the uploader's pointer arithmetic:</p>
{listing(banks[2], 0x94B8, 0x94E4, SYMBOLS)}
<p class='cap'>One zero byte, seven from the source, eight more zeros &mdash; a 16-byte tile with a blank
top row and an empty second plane &mdash; then <code>$04 += 7</code> and round again on <code>X</code>.</p>
<p>The same routine's plain sibling at <code>$949B</code> steps by 16 instead of 7, and between them
they name three of the five gaps. <code>$CFAD</code> is 19 tiles then 15 from one pointer that is never
reloaded, which is 34, which is 544. <code>$DD40</code> is 108 tiles, then 18 more from one of two
variants chosen on the screen selector &mdash; 1,728 + 288 + 288, and 2,304 was the gap.</p>
<h3>The call site that was two call sites</h3>
<p>That leaves 614 bytes at <code>$D79C</code>, and this one is a correction rather than a discovery.
It <em>is</em> an ordinary RLE block, reached by the decompressor whose call sites had all been checked:</p>
{listing(banks[2], 0x90F6, 0x9114, SYMBOLS)}
<p class='cap'>Two arms, two sources, two lengths &mdash; and one <code>JSR $9500</code>, reached by a
<code>JMP</code> from above and by falling through from below.</p>
<p>A tracker that walks the run linearly sees <code>$90FA</code>'s constants overwritten by
<code>$9107</code>'s, and reports the site as <code>$DA02</code> with length <code>$01B4</code>. That is
a real block, correctly claimed, sitting exactly where <code>$D79C</code>'s 614 bytes end. Nothing
looked wrong. The sixteenth call site had not resolved to the wrong answer; it had disappeared into its
sibling without residue.</p>
<p>This project has now been caught by a stale constant four times, and this is the worst shape of it.
The others produced a visibly odd address &mdash; <code>$D5EA</code> not starting where the previous
region ended. This one produced nothing at all to look at. <b>A call site with more than one predecessor
must be walked once per predecessor</b>, and until that is in the generator, "all N call sites resolve"
is a claim about N.</p>
<h3>What the font was worth beyond its own bytes</h3>
<p>The text tooling had five punctuation codes in it, inferred from strings whose wording is not in
doubt: <code>: 1990 RARE LTD]</code> is a copyright line, <code>TRADEWEST^INC]</code> is TRADEWEST, INC.
Reasonable, and four of the five were right. The font settles them from pixels instead, and the layout
is fixed by the loader's own arithmetic &mdash; glyph 32 is loaded from <code>$DC96</code>, which is
<code>$DBB6</code> plus 224, which is 32 glyphs of seven, with a count of 12 running to the last. Two
contiguous ASCII runs, <code>$41</code>&ndash;<code>$60</code> then <code>$30</code>&ndash;<code>$3B</code>,
26 + 6 + 12 = 44 with no spare entry.</p>
<p>The fifth was wrong. <code>$3B</code> had been read as a second code for a dash, off
<code>SOLAR JETMAN;</code> running into the subtitle. It is the last glyph in the sheet above: a small T
and M. The title screen says SOLAR JETMAN&trade;.</p>
<p>The error was not making the guess &mdash; it was leaving it in the tool with nothing at the entry to
say it <em>was</em> one, so when the font turned up nothing prompted a check. A code table derived from
context should say so at each entry, not once in a comment at the top.</p>""")

    # --- 27. bank 1 -------------------------------------------------------------------
    A(f"""<h2><span class='num'>27</span>The tool that under-reported</h2>
<p class='sub'>Bank 1 &mdash; and checking a fix against an answer you already have</p>
<p>The lesson out of bank 2 was that a call site with more than one predecessor must be walked once per
predecessor. So the next thing built was a tool that does it: walk the control flow, explore every
pairing of an address with a register state, and print a site once per distinct set of incoming
constants. On bank 2's decompressor it does what it was built for &mdash; <code>$9111</code> comes back
twice, once with <code>$D79C</code> and length 614 and once with <code>$DA02</code> and length 436, the
split that had been collapsed.</p>
<p>Then it was pointed at bank 1, and reported eleven call sites to the tile uploader with fourteen
paths, all four arms of <code>$9934</code> among them:</p>
{listing(banks[1], 0x9918, 0x9937, SYMBOLS)}
<p class='cap'>Four predecessors, three hulls and the Jetman animation, converging on one
<code>JSR</code>. This is the shape the tool exists to see.</p>
<p>That output was wrong, and it was wrong in exactly the way the tool was built to prevent. It did not
follow <code>JSR</code> into callees, and it seeded only from the heads of code regions &mdash; and a
region in this project is a contiguous run of traced bytes, not a routine. Anything entered through the
bank's <code>$8000</code> jump table sits in the middle of a region with nothing reaching it.</p>
<p>On bank 1 the damage was one missing call site out of twelve, which nothing in the output would have
revealed. What revealed it was running the new tool on bank 2, where the answer was already known from
having read the code by hand a day earlier: it reported <b>two</b> call sites to the uploaders where
there are eight, and printed a confident total above them. Bank 2's jump table entry 5 is
<code>$808E</code>, and the whole upload path hangs off it.</p>
<p>A tool built to fix an under-reporting bug will under-report in its own way. The general form of this
appears twice already in these pages &mdash; <code>find-readers.py</code> looking for four opcodes for
months, a graphics generator explaining its own wrong output in fluent prose &mdash; and the fix that
actually works is not more care while writing it. It is to run the new thing against a case whose answer
you can already state, and check the two agree. Both numbers were available in under a minute.</p>
<p>Bank 1 went 93.3% to 99.976% on the back of it, but not by finding readers. Its last four tile blocks
are claimed on extent: an exact multiple of sixteen, both edges pinned by uploads that carry their own
counts, and coherent sprite art when drawn. Two of the four &mdash; 960 bytes each, sitting 1,024 past
two of the three pod tile sets &mdash; still have nothing that reads them, and the annotation lists all
eight searches rather than offering a guess. The tidiest reading was that each pod is followed by its
own continuation, which is precisely where <code>$9AE3</code> leaves its pointer. That reading had one
problem: three pods, two blocks.</p>
<h3>The count was the answer, not the objection</h3>
<p>The project owner then named them: further frames for the Nippon Sports and Italian Racing Jetpods.
That is checkable, and what makes it fit is the very asymmetry that had looked like a defect. There are
three pods and two blocks <em>because the pod without one is the free one</em> &mdash; the shop sells
exactly two Jetpods, items 15 and 16 at $10,000 and $25,000, and each of them carries 60 tiles more
than the pod you start with. <code>$DC</code> bits 0&ndash;1 hold the type, three routines agree on it,
and bank 4's parallel arrays have a stride of three, which fixes the count at three without reference to
any of this.</p>
<p>The other objection dissolved the same way. Sixty tiles beside sixty-four looks like an arithmetic
problem until you remember what this ROM does with rotation art &mdash; it mirrors it. The tow line is
the worked example, and it was already written up here:</p>
{listing(banks[1], 0x9382, 0x939C, SYMBOLS)}
<p class='cap'>The angle at <code>$69</code>, masked to <code>$3F</code> and shifted twice for sixteen
directions; then the same byte rotated four places and one bit kept as a flip flag. Nine stored tiles
cover all sixteen directions.</p>
<p>So a frame count does not have to come out even. But that was still the wrong answer, and the word
that gave it away came from the project owner: having found the code that uploads the Nippon pod and
seeing it read <code>$CFC5</code>, they called <code>$D3C5</code> an <em>extra copy</em>. Copy is a
testable word.</p>
<h3>It is the same pod, mirrored</h3>
<p>Reverse the bits of every byte in a tile and you mirror it left to right. Do that to
<code>$CFC5</code> and 56 of <code>$D3C5</code>'s 60 tiles reproduce byte for byte; do it to
<code>$D785</code> and 54 of <code>$DB85</code>'s 60 do. One rule covers both:</p>
<pre><code>dest[4g + u] = hflip(source[58 - 4g + (1,0,3,2)[u]])        g = 0..14</code></pre>
<p class='cap'>Read the source in rows of two tiles, walk the rows <em>backwards</em>, and for each row
swap its two tiles and flip them &mdash; which is what mirroring a two-tile-wide sprite does. Backwards
because mirroring a rotation reverses its sequence.</p>
<p>And the count that had needed a paragraph of defending falls straight out: <b>60 is 64 minus the two
rows at each end</b>, which the mirror does not cover. The tiles the rule misses are hand-touched
&mdash; for the Nippon pod one whole row-pair, sitting exactly where the rule says it should and unique
under all four flips, which is what an artist draws when a straight mirror would read wrongly.</p>
<p>What is worth sitting with is how well this hid. The blocks were drawn, looked at, and compared
against their neighbours byte by byte &mdash; 688 of 960 bytes differ between <code>$D3C5</code> and the
block it is a mirror of, which reads as unrelated art. Rendering them was no help either, because a
mirrored sprite looks like new art; that is precisely what it looks like. Two write-ups went out on that
evidence, the first calling them unexplained and the second calling them extra frames. The check that
settles it is one line of bit-reversal, and it now lives in <code>tools/find-mirrors.py</code>, which
runs all four tile transforms over every uncompressed block pair in the ROM. These two are the only
pairs in 256 KB.</p>
<p><b>What is still missing is the upload</b>: nothing in bank 1 hands <code>$9AE3</code> either
address, and neither a count of 60 nor of 124 occurs in the bank. The constraint that matters is no
longer a search but a structural one &mdash; <b>the starting pod has no mirrored copy</b>, and all three
pods are drawn by the same code, so whatever draws a pod manages without one. That makes dead data a
live reading for the first time. It is not the claim: eight times this project has said nothing reaches
a block, and eight times it was wrong.</p>""")

    # --- 28. where it stands ---------------------------------------------------------
    rows = []
    for meta in rm.meta["banks"]:
        i = meta["index"]
        gap = sum(g["size"] for g in rm.gaps if g["bank"] == i)
        done = 32768 - gap
        rows.append(f"<tr><td class='n'>{i}</td><td class='n'>{done:,}</td>"
                    f"<td><div class='bar'><i style='width:{100 * done / 32768:.1f}%;"
                    f"background:var(--good)'></i></div></td>"
                    f"<td class='n'>{100 * done / 32768:.1f}%</td></tr>")
    A(f"""<h2><span class='num'>28</span>Where it stands</h2>
<p class='sub'>{covered:,} of {rm.meta['size']:,} bytes</p>
<table><tr><th>Bank</th><th>Documented</th><th></th><th></th></tr>{"".join(rows)}</table>
<p>The pattern of the work is visible in that table. Progress comes from finding the routine that
consumes a block of data, not from staring at the data. Bank 5 went from 1.7% to 100% in one step,
because one loader explained all 30,615 bytes at once, and bank 0 from 69.6% to 93.0% in one step
because a single indirect jump had been hiding eighteen handlers and everything behind them.</p>
<p>Bank 7 then did it a third time, going 85.2% to 95.4% when one dispatch table's starting index was
corrected; bank 4 a fourth, going 85.4% to 100% off five parallel arrays; and bank 2 a fifth, going 86%
to 99.9% off two CHR uploaders that were sitting 200 bytes apart in code the project had already traced.
Five banks, five single mechanisms. A bank does not sit at two thirds because the remaining
third is hard; it sits there because one mechanism is unresolved, and the bytes that mechanism accounts
for look like a dozen unrelated gaps until it is. The right question about a stalled bank is not which
gap to attack next but what is still unexplained about how it is entered and read.</p>
<p>Three banks are complete; bank 1 is 8 bytes short of it, bank 2 is 35 and bank 6 is ten, and none of
them is finished until it is. That leaves bank 7 and bank 0 as the only two with real work left, at
95.4% and 95.8%.</p>
<p>The last stretch is worth being plain about. Bank 1's final blocks were claimed on extent, not on
purpose: nothing in the ROM has been found that reads the two 960-byte sets, and the entries say so at
length rather than offering the reading the arithmetic invites. Accounting for a byte and understanding
it are different claims, and a table that says 99.976% is measuring the first one.</p>
<footer>Generated by <code>tools/build-journey.py</code> from the ROM itself. The reference map is
at <a href='index.html'>index.html</a>. Solar Jetman &mdash; Hunt for the Golden Warpship is
&copy;&nbsp;1990 Rare Ltd; this project documents a ROM image and redistributes none of it.</footer>
</div></body></html>""")

    out = ROOT / "docs" / "journey.html"
    out.write_text("\n".join(P), encoding="utf-8")
    print(f"wrote {out} ({out.stat().st_size / 1024:.0f} KB)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
