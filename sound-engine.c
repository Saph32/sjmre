/* =================================================================================================
 * Solar Jetman's sound engine, as pseudo-C.
 *
 * This is bank 4, $A320-$A8C0, rewritten to be read rather than assembled. It does not compile and
 * it will not produce the same 6502; where the assembly does something in a way that only makes
 * sense on a 6502, the C says what the effect is and the comment says how the original got there.
 * Every function carries the ROM address of the routine it stands for, so any line here can be
 * checked against `disasm/bank4.s`.
 *
 * The shape of the thing in one paragraph. Four APU channels, four independent byte-code tracks,
 * one shared tick called from the NMI. A track is a stream of notes and commands; a note is a
 * number in a 61-entry equal-tempered table plus a duration in "steps"; a step is a frame on
 * which a fractional accumulator overflowed, which is how tempo works. On the frames that are
 * *not* steps the engine does not read the track at all - it runs vibrato, pitch slides and
 * volume envelopes over the note that is already sounding. Sound effects are a second, simpler
 * byte code that shares the command dispatcher, and they never interrupt the music: they take
 * the channel's *output*, while the sequencer keeps running underneath into a shadow copy of the
 * registers that the hardware is not currently being shown.
 *
 * Two things are worth knowing before reading any of it:
 *
 *   - The engine indexes everything by X = 0, 4, 8, 12 (square 1, square 2, triangle, noise), so
 *     what looks like sixty scattered addresses is really one struct-of-arrays. Here it is a
 *     struct, indexed 0..3. `$0639,X` becomes `ch->duration`.
 *   - There are two full shadow copies of each channel's four APU registers: the music's at
 *     `$0658,X` and the effect's at `$0668,X`. Nothing writes $4000-$400F except two places, and
 *     both copy a shadow. That is the whole trick to effects not disturbing music.
 * ============================================================================================= */

#include <stdint.h>

/* ---- The APU, and who is allowed to touch it ------------------------------------------------ */

/* $4000,X .. $4003,X for X = 0,4,8,12. Channel 2 is the triangle, so its "volume" register is
 * really the linear counter and its "sweep" register is unused; the engine writes them anyway
 * and the hardware ignores what it does not have. */
extern uint8_t APU[16];         /* $4000 */
#define APU_VOL(ch)   APU[(ch) * 4 + 0]
#define APU_SWEEP(ch) APU[(ch) * 4 + 1]
#define APU_LO(ch)    APU[(ch) * 4 + 2]
#define APU_HI(ch)    APU[(ch) * 4 + 3]

/* ---- Per-channel state ($0638,X and friends) ------------------------------------------------ */

typedef struct {
    /* --- music track ------------------------------------------------------------------------ */
    uint8_t  music_active;      /* $0638,X  non-zero: this channel has a running track          */
    uint8_t  duration;          /* $0639,X  steps left on the current note                      */
    uint16_t track;             /* $063A,X  where the next event byte is                        */

    uint16_t block_return;      /* $0678,X  set by command 4; see call_block() - it points AT    */
                                /*          the call's address operands, not past them          */
    uint8_t  block_count;       /* $067A,X  repeats left on the called block                    */

    uint8_t  sticky_length;     /* $0688,X  0 = every note carries its own duration byte        */
    uint8_t  transpose;         /* $068B,X  added to every note byte except the rest            */

    /* --- what the music wants the hardware to look like -------------------------------------- */
    uint8_t  shadow[4];         /* $0658,X  the music's copy of $4000,X..$4003,X                */
    uint8_t  volume;            /* $0689,X  kept OUT of shadow[0] so a volume change does not    */
                                /*          disturb the duty/envelope bits the instrument set    */
    /* shadow[2] and shadow[3] together are the 11-bit timer plus the length-counter bits. Slides
     * and vibrato add to them as one 16-bit number and can carry out of the timer into the length
     * bits, so they have to be treated as a word, not as a masked 11-bit field. */

    /* --- sound effect ------------------------------------------------------------------------ */
    uint8_t  sfx_number;        /* $0648,X  non-zero: an effect owns this channel's output      */
    uint8_t  sfx_timer;         /* $0649,X  high nibble counts down, low nibble is the reload   */
    uint16_t sfx_ptr;           /* $064A,X                                                      */
    uint8_t  sfx_shadow[4];     /* $0668,X  the effect's copy of the same four registers        */

    /* --- pitch slide, command 10 / 11 ($A780 sets these) ------------------------------------- */
    uint8_t  slide_rate;        /* $06D8,X  frames per increment; 0 = no slide running          */
    uint8_t  slide_delay;       /* $06B9,X  frames to wait before it starts                     */
    uint8_t  slide_count;       /* $06AB,X  countdown to the next increment                     */
    uint8_t  slide_steps;       /* $06B8,X  increments left                                     */
    int8_t   slide_step;        /* $06BA,X  signed amount added to the timer each increment     */
    uint8_t  slide_reversed;    /* $06BB,X  leading increments that use the opposite sign       */

    /* --- vibrato, command 8 ------------------------------------------------------------------ */
    uint8_t  vib_depth;         /* $0698,X  ticks per half swing; 0 = vibrato off               */
    uint8_t  vib_half;          /* $0699,X  countdown to reversing direction                    */
    uint8_t  vib_rate;          /* $069A,X  frames per tick                                     */
    uint8_t  vib_tick;          /* $069B,X  countdown to the next tick                          */
    int8_t   vib_step;          /* $067B,X  signed amount added to the timer each tick          */

    /* --- volume envelopes, commands 13 / 14 / 22 --------------------------------------------- */
    uint8_t  env_mode;          /* $06CA,X  0 off, 1 ramp to a target, 2 tremolo                */
    uint8_t  env_delay;         /* $068A,X  ramp: frames before it starts. tremolo: half swing  */
    uint8_t  env_count;         /* $06AA,X  countdown to the next envelope step                 */
    uint8_t  env_rate;          /* $06CB,X  frames per envelope step                            */
    uint8_t  env_target;        /* $06C8,X  ramp: the level to walk to. tremolo: signed step    */
    uint8_t  env_half;          /* $06C9,X  tremolo: countdown to reversing. ramp: saved delay  */
    uint8_t  retrigger;         /* $06A8,X  bit 7 set = re-arm envelope 1 on every new note,    */
                                /*          low 7 bits = the level to restore it from           */
} Channel;

static Channel chan[4];

/* ---- Globals ($F8-$FF are the engine's zero-page scratch) ------------------------------------ */

static uint8_t  accumulator;    /* $F8   fractional frame counter                               */
static uint8_t  tempo;          /* $F9   added to it every frame; the carry out is a step       */
static uint8_t  is_step;        /* $FA   bit 7 = this frame is a step. See sound_tick()         */
static uint16_t evt;            /* $FB   pointer the event readers work through                 */
static uint8_t  scratch;        /* $FD   also the argument register: song / effect number       */
static uint8_t  hi_before;      /* $FE   shadow[3] as it was before modulation touched it       */

/* ---- ROM tables ------------------------------------------------------------------------------ */

extern const uint8_t  song_tempo[34];      /* $A320  one byte per song                          */
extern const uint16_t note_period[61];     /* $A847  entry 0 = 0 (the rest), 1..60 = C2..B6,    */
                                           /*        equal temperament at A440                  */
extern const uint8_t  track_lo[136];       /* $A907  split pointer table: 34 songs x 4 tracks   */
extern const uint8_t  track_hi[136];       /* $A98F                                             */
extern const uint16_t sfx_ptr_table[35];   /* $A8C1  stored whole, not split                    */

extern uint8_t rom(uint16_t addr);         /* read one byte of the track data                   */

/* =================================================================================================
 * PART 1 - starting a song
 * ============================================================================================= */

/* $A342, bank 4 entry 6. Called with the song number in $FD.
 *
 * Song 0 points all four channels at the same address and is silence. Note what this does NOT
 * clear: the retrigger flag, the envelope mode and the block-call state all survive into the new
 * song. In practice the first commands of a track overwrite them, but nothing enforces it. */
void start_music(uint8_t song)
{
    accumulator = 0;
    tempo = song_tempo[song];

    for (int ch = 0; ch < 4; ch++) {
        Channel *c = &chan[ch];
        int slot = song * 4 + ch;               /* $A345: the number is shifted left twice      */

        c->music_active = 1;
        c->track        = track_lo[slot] | (track_hi[slot] << 8);
        c->duration     = 1;                    /* 1, so the first step reads an event at once  */
        c->sticky_length = 0;                   /* every note carries its own length, to start  */
        c->vib_depth    = 0;
        c->slide_rate   = 0;
        c->transpose    = 0;
    }
}

/* =================================================================================================
 * PART 2 - the frame tick
 *
 * $A383, bank 4 entry 5. The NMI switches to bank 4 and calls this once a frame, and this is the
 * only thing the shared NMI body does besides counting frames.
 * ============================================================================================= */

void sound_tick(void)
{
    /* Tempo. The accumulator is a fixed-point phase: adding the tempo byte every frame makes it
     * overflow `tempo/256` times per frame, and each overflow is one sequencer step. So the tempo
     * byte is a rate out of 256 and nothing here divides.
     *
     * The 6502 keeps the carry out in bit 7 of $FA by doing `ROR A` right after the ADC, which is
     * a two-byte way of saying "remember whether that carried" - so the per-channel code below
     * tests it with a plain BMI. */
    unsigned sum = accumulator + tempo;
    accumulator  = sum & 0xFF;
    is_step      = (sum > 0xFF);

    for (int ch = 0; ch < 4; ch++) {            /* $A38F, X = 0, 4, 8, 12                       */
        if (chan[ch].music_active)
            music_tick(ch);                     /* $A3A8 - keeps running even under an effect   */
        if (chan[ch].sfx_number)
            sfx_tick(ch);                       /* $A5C6                                        */
    }
}

/* $A3A8. Two completely different jobs depending on whether this frame is a step. */
void music_tick(int ch)
{
    Channel *c = &chan[ch];

    if (!is_step) {                             /* $A3AC -> $A436                               */
        modulation_frame(ch);
        return;
    }

    if (--c->duration != 0)                     /* $A3AF: still holding the current note        */
        return;

    evt = c->track;                             /* $A3B4: $063A,X -> $FB/$FC                    */
    read_events(ch);                            /* $A3BE                                        */
}

/* =================================================================================================
 * PART 3 - reading the track
 *
 * $A3BE. Reads event bytes until one of them is a note, because a note is the only thing that
 * ends a step's work: it is what sets a new duration. Commands fall through this loop as fast as
 * the channel meets them, so a track can change instrument, volume and transpose and then play a
 * note all within one step.
 *
 * The split is on bit 7: $80-$FF is a note, $00-$7F is a command.
 * ============================================================================================= */

void read_events(int ch)
{
    Channel *c = &chan[ch];
    uint16_t y = 0;                             /* the 6502 keeps this in Y, indexing ($FB),Y   */

    for (;;) {
        uint8_t byte = rom(evt + y);

        if (byte < 0x80) {                      /* $A3C5 -> $A650, the command dispatcher       */
            /* Every handler either returns into this loop having advanced past its operands, or
             * changes `evt` and restarts it (jump, call, end-of-block), or leaves it (stop). */
            if (dispatch_command(ch, byte, &y))
                return;
            continue;
        }

        /* --- a note ------------------------------------------------------------------------- */

        /* $A3C8: $80 is the rest and is deliberately exempt from transposition, which is the code
         * saying that $80 means "silence" and not "the lowest note". */
        uint8_t value = (byte == 0x80) ? 0x80 : (byte + c->transpose);
        uint8_t index = value & 0x7F;           /* $A3D0's ASL drops bit 7 and doubles it, so    */
        y++;                                    /* the register really holds a byte offset       */

        /* $A3D4: if command 22 armed the retrigger, every note restores the stored level and
         * restarts envelope 1 from the top. This is the mechanism behind a plucked or decaying
         * sound - the envelope is re-armed per note rather than per command. */
        if (c->retrigger) {
            c->volume    = c->retrigger & 0x7F;
            c->env_mode  = 1;
            c->env_delay = c->env_half;
        }

        /* $A3E9: restart the vibrato at HALF a swing, rounded up (the LSR is followed by an
         * ADC #$00 that command 8's own halving at $A740 does not have). A note therefore begins
         * at the centre of the swing rather than at an extreme, while the direction carries over
         * from wherever the previous note left it. */
        c->vib_half = (c->vib_depth >> 1) + (c->vib_depth & 1);

        if (ch != 3) {
            /* $A3F2/$A40E: the timer's low byte comes straight from the table, and the high byte
             * keeps its top five bits - the length-counter bits the instrument command put there -
             * and takes only the table's low three. Striking a note therefore wipes whatever a
             * slide had accumulated in the timer, while the slide itself keeps running. */
            uint16_t period = note_period[index];
            c->shadow[2] = period & 0xFF;
            c->shadow[3] = (c->shadow[3] & 0xF8) | ((period >> 8) & 7);
        } else {
            /* $A3F9, the noise channel: the table value is loaded and thrown away. $400E's period
             * is derived from the note number arithmetically instead, which is why noise tracks
             * are the only ones using bytes above $BC - they are not indices into anything. */
            c->shadow[2] = index ? (uint8_t)((index * 2 - 0x82) >> 1) : 0;
            c->shadow[3] = c->shadow[3] & 0xF8;
        }

        /* $A411: push it to the hardware - unless an effect owns this channel's output, in which
         * case the note is struck silently and only the shadow moves. */
        if (!c->sfx_number)
            write_channel_full(ch);

        /* $A41B: the duration. If command 6 set a sticky length the stream carries no duration
         * byte at all, which is why a parser has to track that command to stay in sync. */
        if (c->sticky_length)
            c->duration = c->sticky_length;
        else
            c->duration = rom(evt + y++);

        c->track = evt + y;                     /* $A426: where the next step resumes           */
        return;
    }
}

/* =================================================================================================
 * PART 4 - the command set
 *
 * $A650 dispatches through the 23-entry jump table at $A663. Operand counts are read off each
 * handler to its end, and two of them do not stand alone:
 *
 *   - command 22 ($A7B4) has no terminator and falls through into command 13's handler, so it
 *     takes three operands where the table shape suggests none. Assuming none desynchronises
 *     every track that uses it.
 *   - commands 10 and 11 take five operands, because the helper they share at $A780 returns with
 *     the fifth already in the accumulator.
 *
 * Returns non-zero if the channel is done for this step.
 * ============================================================================================= */

int dispatch_command(int ch, uint8_t cmd, uint16_t *py)
{
    Channel *c = &chan[ch];
    uint16_t y = *py;
    /* The handlers read operands with pre-increment, so op(1) is the byte after the command. */
    #define op(n) rom(evt + y + (n))
    #define DONE_WITH_OPERANDS(n) do { *py = y + (n) + 1; return 0; } while (0)

    switch (cmd) {

    case 0:  /* stop - $A691 */
        c->music_active = 0;
        APU_VOL(ch) = 0x10;                     /* jumps straight to $A5F6, so this silences the */
        return 1;                               /* channel even if an effect is mid-play         */

    case 1:  /* jump - $A6E1. Two operands, and nothing follows it in the stream. All 116 jumps
              * in the song data point backwards, without exception: this is how a song loops. */
        evt = op(1) | (op(2) << 8);
        *py = 0;
        return 0;

    case 2:  /* release to effect - $A699. Clears bit 0 of the effect number and continues in the
              * *effect* reader rather than the music one, so it only makes sense inside effect
              * data. It occurs exactly once in the ROM, in effect 29. */
        c->sfx_number &= 0xFE;
        sfx_read_events(ch, y + 1);
        return 1;

    case 3:  /* instrument - $A6B6. Three operands, written straight into APU shadow registers
              * 0, 1 and 3: duty and envelope bits, sweep, and length counter plus the top of the
              * timer. The low five bits of operand 1 are ALSO filed as the channel volume, kept
              * separately, so a later volume command changes loudness without disturbing the
              * patch. 708 uses across the songs draw on 73 distinct triples. */
        c->shadow[0] = op(1);
        set_volume(ch, op(1) & 0x1F);
        c->shadow[1] = op(2);
        c->shadow[3] = op(3);
        DONE_WITH_OPERANDS(3);

    case 4:  /* call block - $A6F2. The address of a block plus a repeat count: play it N times,
              * then resume at the byte after this command.
              *
              * The saved return pointer points AT the two address operands, not past them. That
              * is not an off-by-one - it is what lets command 5 do both of its jobs from one
              * saved word: re-read the block address to repeat, or skip two bytes to return. */
        c->block_count  = op(1);
        c->block_return = evt + y + 2;
        evt = op(2) | (op(3) << 8);
        *py = 0;
        return 0;

    case 5:  /* end of block - $A717. There is exactly one return slot per channel, so blocks do
              * not nest. A track head is typically nothing but calls and a stop - song 1's square
              * 1 track is six commands total, and all of the music is in the blocks. */
        if (--c->block_count != 0) {
            evt = rom(c->block_return) | (rom(c->block_return + 1) << 8);
            *py = 0;
        } else {
            evt = c->block_return;
            *py = 2;                            /* step over the call's address operands         */
        }
        return 0;

    case 6:  /* set note length - $A6AD. Sticky duration: from here notes carry no length byte.
              * Only three values are ever used - 2, 4 and 8. */
        c->sticky_length = op(1);
        DONE_WITH_OPERANDS(1);

    case 7:  /* length per note - $A6A5 */
        c->sticky_length = 0;
        DONE_WITH_OPERANDS(0);

    case 8:  /* vibrato on - $A73A. Half-swing length, rate - 1, period step. */
        c->vib_depth = op(1);
        c->vib_half  = op(1) >> 1;              /* plain LSR here; note $A3E9 rounds up instead  */
        c->vib_rate  = c->vib_tick = op(2) + 1; /* so operand 2 of 0 means "every frame"         */
        c->vib_step  = -(int8_t)op(3);
        DONE_WITH_OPERANDS(3);

    case 9:  /* vibrato off - $A75E. Unused: every vibrato in the data runs until another
              * command 8 replaces it. */
        c->vib_depth = 0;
        DONE_WITH_OPERANDS(0);

    case 10: /* pitch slide up - $A76C   } the same handler, differing only in the step's sign. */
    case 11: /* pitch slide down - $A766 } "Up" negates it, because a smaller timer is a higher
              * pitch. Five operands: delay, rate - 1, steps, period step, reversed steps. The
              * last is a count of leading increments that use the opposite sign, which puts a
              * small kick the other way at the start of the slide. */
        c->slide_delay    = op(1);
        c->slide_rate     = c->slide_count = op(2) + 1;
        c->slide_steps    = op(3);
        c->slide_step     = (cmd == 10) ? -(int8_t)op(4) : (int8_t)op(4);
        c->slide_reversed = op(5);
        DONE_WITH_OPERANDS(5);

    case 12: /* volume - $A79C. The most common command in the data by a wide margin. Bit 4 is
              * forced on, which is what tells the APU to use a constant volume instead of its own
              * hardware envelope, and any software envelope in progress is cancelled. Thirteen of
              * the fifteen levels occur: 1 to 12, and 15. */
        c->env_mode = 0;
        set_volume(ch, op(1) | 0x10);
        DONE_WITH_OPERANDS(1);

    case 22: /* envelope 1 with retrigger - $A7B4. Arms the per-note retrigger, storing the
              * current level to restore, and then FALLS THROUGH into command 13 - which is where
              * its three operands come from. */
        c->retrigger = c->volume | 0x80;
        /* fall through */
    case 13: /* envelope 1 - $A7BC. A one-shot volume ramp: after a delay, the level walks one
              * step at a time toward a target and the envelope switches itself off on arrival.
              * Command 13 is never reached by its own byte in the data - every use of this ramp
              * comes through command 22. */
        c->env_mode   = 1;
        c->env_delay  = c->env_half  = op(1) + 1;
        c->env_rate   = c->env_count = op(2) + 1;
        c->env_target = op(3) | 0x10;
        set_volume(ch, c->volume | 0x10);       /* $A7E1                                        */
        DONE_WITH_OPERANDS(3);

    case 14: /* envelope 2 - $A7E7. Tremolo: exactly the shape of vibrato, one register over. The
              * level gains a signed step every few frames and the step reverses each half swing.
              * Unused in this ROM's data. */
        c->env_mode   = 2;
        c->env_delay  = op(1);
        c->env_half   = op(1) >> 1;
        c->env_rate   = c->env_count = op(2) + 1;
        c->env_target = op(3);
        set_volume(ch, c->volume | 0x10);
        DONE_WITH_OPERANDS(3);

    case 15: /* envelope off - $A80B. Unused - command 12 already clears the mode as a side
              * effect of setting a level. */
        c->env_mode = 0;
        DONE_WITH_OPERANDS(0);

    case 16: tempo  = op(1);        DONE_WITH_OPERANDS(1);  /* set tempo    - $A813, unused     */
    case 17: tempo += op(1);        DONE_WITH_OPERANDS(1);  /* tempo delta  - $A81E, unused     */
    case 18: c->transpose  = op(1); DONE_WITH_OPERANDS(1);  /* set transpose- $A823, unused     */

    case 19: /* transpose delta - $A82F. Wraps, so an operand with bit 7 set shifts downward, and
              * 25 of the 105 uses do exactly that. */
        c->transpose += op(1);
        DONE_WITH_OPERANDS(1);

    case 20: /* transpose all channels - $A835. Writes the same value to all four channels'
              * transpose, whichever channel the command was read from: a key change for the whole
              * song from one track. Only ever 0, 1 or 3. */
        for (int i = 0; i < 4; i++)
            chan[i].transpose = op(1);
        DONE_WITH_OPERANDS(1);

    case 21: /* note retrigger off - $A7AC. Unused: nothing ever turns it back off. */
        c->retrigger = 0;
        DONE_WITH_OPERANDS(0);
    }
    #undef op
    #undef DONE_WITH_OPERANDS
}

/* $A6D0. Every path that changes the level goes through here, and the reason is the second half:
 * if the per-note retrigger is armed, the level it will restore has to be kept in step, or the
 * next note would snap back to whatever the level was when command 22 ran. */
void set_volume(int ch, uint8_t level)
{
    chan[ch].volume = level;
    if (chan[ch].retrigger & 0x80)
        chan[ch].retrigger = level | 0x80;
}

/* =================================================================================================
 * PART 5 - the frames that are not steps
 *
 * $A436. Between steps the track is not read at all. This is where everything continuous happens:
 * a pitch slide and a vibrato both adding into the same 16-bit timer, and a volume envelope
 * moving the level. Then the result is pushed to the hardware - partially, so the length counter
 * is not retriggered sixty times a second.
 * ============================================================================================= */

void modulation_frame(int ch)
{
    Channel *c = &chan[ch];

    /* $A436: remember the timer's high byte, so the write at the end can tell whether it moved. */
    hi_before = c->shadow[3];

    /* --- pitch slide, $A43B ------------------------------------------------------------------ */
    if (c->slide_rate) {
        int run = 1;
        if (c->slide_delay)                     /* hold off for a few frames first              */
            run = (--c->slide_delay == 0);

        if (run && --c->slide_count == 0) {
            c->slide_count = c->slide_rate;
            if (--c->slide_steps == 0)
                c->slide_rate = 0;              /* that was the last increment                  */

            int8_t delta = c->slide_step;
            if (c->slide_reversed) {            /* the leading kick the other way               */
                c->slide_reversed--;
                delta = -delta;
            }
            /* Added as a signed 16-bit value across shadow[2] and shadow[3], so it can carry out
             * of the 11-bit timer and into the length-counter bits above it. */
            timer_add(c, delta);
        }
    }

    /* --- vibrato, $A488 ---------------------------------------------------------------------- */
    if (c->vib_depth && --c->vib_tick == 0) {
        c->vib_tick = c->vib_rate;
        /* $A4A0: a timer of zero is a rest, and vibrato leaves it alone rather than walking a
         * silent channel's period away from zero. */
        if ((c->shadow[2] | (c->shadow[3] & 7)) != 0) {
            timer_add(c, c->vib_step);
            if (--c->vib_half == 0) {
                c->vib_half = c->vib_depth;
                c->vib_step = -c->vib_step;     /* reverse direction each half swing            */
            }
        }
    }

    /* --- volume envelope, $A4CE -------------------------------------------------------------- */
    if (c->env_mode) {
        int run = 1;
        if (c->env_mode != 2 && c->env_delay != 1)
            run = (--c->env_delay == 0);        /* the ramp's initial delay; tremolo has none    */

        if (run && --c->env_count == 0) {
            c->env_count = c->env_rate;

            if (c->env_mode == 1) {             /* $A520 - ramp toward a target                 */
                if (c->volume >= c->env_target) c->volume--;
                else                            c->volume++;
                if (((c->volume ^ c->env_target) & 0x0F) == 0)
                    c->env_mode = 0;            /* arrived; switch itself off                   */
            } else {                            /* $A4F5 - tremolo                              */
                uint8_t stepped = c->volume + c->env_target;
                /* Bit 4 is the APU's constant-volume flag, so it is also a range check: a swing
                 * that would push the level out of 0..15 clears it, and such a step is dropped
                 * rather than clipped. */
                if (stepped & 0x10)
                    c->volume = stepped;
                if (--c->env_half == 0) {
                    c->env_half   = c->env_delay;
                    c->env_target = -c->env_target;
                }
            }
        }
    }

    /* $A53D: an effect owning the channel means none of the above reaches the hardware. The
     * shadow still moved, so the music is entirely up to date the moment the effect ends. */
    if (!c->sfx_number)
        write_channel_partial(ch);
}

/* The 16-bit add both modulators use. The 6502 does it as ADC on shadow[2] then a sign-extended
 * ADC on shadow[3]. */
void timer_add(Channel *c, int8_t delta)
{
    uint16_t v = (c->shadow[3] << 8) | c->shadow[2];
    v += (int16_t)delta;
    c->shadow[2] = v & 0xFF;
    c->shadow[3] = v >> 8;
}

/* =================================================================================================
 * PART 6 - the only two routines that write the APU
 *
 * $A543 and its second entry point $A54D. Everything above moves shadow bytes; this is where they
 * become sound.
 * ============================================================================================= */

/* $A543 - the full write, used when a note is struck and when a channel is handed back after an
 * effect. It writes the sweep register and FORCES $4003, which re-arms the length counter. */
void write_channel_full(int ch)
{
    hi_before = 0xFF;                           /* a sentinel that shadow[3] cannot match, which */
                                                /* is how "force the write" is expressed         */
    APU_SWEEP(ch) = chan[ch].shadow[1];
    write_channel_partial(ch);
}

/* $A54D - the per-frame write. No sweep, and $4003 only when the high timer bits actually changed,
 * because writing $4003 restarts the length counter and would re-attack the note every frame. */
void write_channel_partial(int ch)
{
    Channel *c = &chan[ch];

    /* $A54D: one conditional mute, on the triangle only - if object slot 2's type is 8 and
     * something is being carried, the routine returns without writing anything. What game state
     * that corresponds to is not established. */
    if (ch == 2 && object_type[2] == 8 && carried_object != 0)
        return;

    /* Timbre and loudness are recombined here and only here: the top three bits (duty, and the
     * constant-volume and length-halt flags) come from the instrument's shadow, the low five from
     * the separately-kept volume. That separation is the whole reason a volume command does not
     * disturb a patch. */
    APU_VOL(ch) = (c->shadow[0] & 0xE0) | c->volume;
    APU_LO(ch)  = c->shadow[2];
    if (c->shadow[3] != hi_before)
        APU_HI(ch) = c->shadow[3];
}

/* =================================================================================================
 * PART 7 - sound effects
 *
 * A second byte code, sharing the command dispatcher but nothing else. An effect is a three-byte
 * header followed by two-byte steps, ending on $00. Effects are pitched by a raw 11-bit period
 * written directly, so no note table and no scale is involved.
 *
 * The important part is what an effect does NOT do: it never stops the music. It writes only its
 * own shadow, and the music tick above keeps running the whole time - durations count down, notes
 * are read and struck, vibrato and slides keep moving the music's shadow. All that changes is
 * which of the two shadows the hardware is being shown. When the effect ends, one full write
 * reconnects the music mid-note, and it is in the right place because it was never anywhere else.
 * ============================================================================================= */

/* $A578, bank 4 entries 7 to 10 - four entry points that differ only in presetting the channel,
 * converging at $A58E. The effect number arrives in $FD.
 *
 * The number is not the table index: bit 0 is masked off and the result used as a BYTE offset
 * into a table of whole pointers, so the index is the number shifted right one. Every number the
 * ROM posts is even, and the largest, $44, is exactly twice 34 - the last entry. */
void start_sfx(int ch, uint8_t number)
{
    Channel *c = &chan[ch];

    /* $A58E: the only arbitration there is. Asking for the effect already playing on this channel
     * does nothing - it will not restart. Any other request simply takes over; there is no
     * priority scheme at all. */
    if (number == c->sfx_number)
        return;

    c->sfx_number = number;
    uint16_t p = sfx_ptr_table[(number & 0xFE) / 2];

    /* Silence the music's vibrato so it does not keep walking the shadow period under the effect.
     * Pitch slides are NOT cleared - an asymmetry the code does not explain. */
    c->vib_depth = 0;

    /* The three-byte header. */
    c->sfx_timer     = rom(p) & 0x0F;           /* low nibble is the step rate                  */
    c->sfx_shadow[0] = rom(p) & 0xF0;           /* high nibble seeds the volume register        */
    c->sfx_shadow[1] = rom(p + 1);              /* sweep, held for the whole effect             */
    c->sfx_shadow[3] = rom(p + 2);              /* length counter and the top of the timer      */

    c->sfx_ptr = p + 3;
}

/* $A5C6, once a frame for any channel with an effect running - alongside the music tick, not
 * instead of it. */
void sfx_tick(int ch)
{
    Channel *c = &chan[ch];

    /* Effects keep their own timing and ignore the song tempo entirely. One byte holds both the
     * countdown (high nibble) and its reload value (low nibble): subtracting $10 each frame walks
     * the counter down, and the borrow is the tell that it expired. The reload then shifts the
     * low nibble up into the high one and ORs the two back together. */
    if (c->sfx_timer >= 0x10) {                 /* $A5C6: SBC #$10, and BCC is the whole test   */
        c->sfx_timer -= 0x10;
        return;
    }
    uint8_t rate = c->sfx_timer & 0x0F;
    c->sfx_timer = (rate << 4) | rate;          /* reload the countdown, keep the reload value  */

    sfx_read_events(ch, 0);
}

/* $A5EA. Unlike the music reader this consumes exactly one step per tick and returns. */
void sfx_read_events(int ch, uint16_t y)
{
    Channel *c = &chan[ch];
    uint16_t p = c->sfx_ptr;
    uint8_t  byte = rom(p + y);

    if (byte == 0x00) {                         /* --- the end of the effect --------------------*/
        c->sfx_number = 0;
        if (c->music_active) {
            /* $A5FC: one full write puts the music's shadow back on the hardware - sweep
             * included, $4003 forced, so the length counter is re-armed. The music resumes
             * mid-note. */
            write_channel_full(ch);
        } else {
            APU_VOL(ch) = 0x10;                 /* nothing to hand back to; go quiet            */
        }
        return;
    }

    if (byte < 0x10) {                          /* $A601: shares the music command dispatcher   */
        dispatch_command(ch, byte, &y);
        return;
    }

    /* --- a step: volume in the high nibble, period across two bytes ------------------------- */
    c->sfx_shadow[0] = (c->sfx_shadow[0] & 0xF0) | (byte >> 4);
    APU_VOL(ch)   = c->sfx_shadow[0];
    APU_SWEEP(ch) = c->sfx_shadow[1];

    /* Same economy as the music path: $4003 is only written when its low three bits - the top of
     * the period - actually changed, so the length counter survives. */
    if ((byte & 0x07) != (c->sfx_shadow[3] & 0x07)) {
        c->sfx_shadow[3] = (c->sfx_shadow[3] & 0xF8) | (byte & 0x07);
        APU_HI(ch) = c->sfx_shadow[3];
    }

    c->sfx_shadow[2] = rom(p + y + 1);
    APU_LO(ch) = c->sfx_shadow[2];

    c->sfx_ptr = p + y + 2;
}

/* =================================================================================================
 * PART 8 - how anything gets in here at all (bank 0, not bank 4)
 *
 * Almost nothing far-calls the sound engine. 89 sites across five banks instead post into two
 * request slots in zero page, $F3/$F4 and $F5/$F6, each holding a bank 4 entry offset - which
 * picks the APU channel - and an effect number.
 *
 * So the sequencer runs in the NMI, and the requests are drained by the main loop.
 * ============================================================================================= */

void drain_sound_requests(void)                 /* bank 0 $F40D, called from a mode's per-frame
                                                 * body at nineteen sites */
{
    if (suppress_flag & 0x80)                   /* bit 7 of $050F suppresses the far call        */
        return;

    /* $F7 is a hold counter: while it runs, requests are thrown away rather than queued. One
     * caller sets it to $81, which lets two frames through and then discards everything for the
     * next 127. */
    if (hold_counter) { hold_counter--; return; }

    /* One slot per frame, alternating on bit 0 of the frame counter - a two-deep queue emptying
     * at one request a frame. */
    int slot = frame_counter & 1;
    if (request[slot].entry) {
        far_call(4, request[slot].entry, request[slot].number);
        request[slot].entry = 0;
    }
}
