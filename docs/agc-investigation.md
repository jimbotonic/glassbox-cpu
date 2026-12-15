# Apollo Guidance Computer: can GlassBox run it, or its programs?

Dec 15, 2026 · reference document for the timer and interrupt design

## Short answer

GlassBox cannot emulate the AGC itself: the AGC's flight software alone is about 280 times larger than all of GlassBox's RAM. Three other routes work, from cheapest to most ambitious:

1. **Port AGC ideas and programs at GlassBox scale.** This route is started: *Lunar landing (Apollo 11)* is a built-in program.
2. **Use a real AGC emulator alongside GlassBox** to run the actual Apollo flight software in the browser. There is nothing to build.
3. **Add an AGC machine mode to the simulator**, written from the public documentation. This is a large project, possibly a good one for OC students.

## The AGC in numbers

| | AGC (Block II, Apollo 11) | GlassBox Extended |
| --- | --- | --- |
| Word | 15 bits + parity, ones' complement | 8 bits, two's complement |
| Writable memory | 2,048 words (magnetic core) | 256 bytes, code included |
| Read-only memory | 36,864 words (core rope, woven by hand) | none |
| Speed | ~11.7 µs memory cycle; an addition takes 2 (~40,000 per second) | 0.25–1000 Hz, 3–6 cycles per instruction |
| Instructions | 34, 3-bit opcode + 12-bit address, `EXTEND` for more | 31 |
| Index register | none: `INDEX` adds a value to the *next* instruction | none: programs patch their own operands |
| I/O | DSKY (verb/noun keypad and displays), IMU, radars, engines | LCD, LED matrix, keypad |
| Software | Executive (priority jobs), Waitlist (timed tasks), Interpreter (vector maths VM), restarts | one program |

Flight software for the lunar module (Luminary) and command module (Colossus) was transcribed from printouts by the [Virtual AGC project](https://ibiblio.org/apollo/) and the code is on GitHub. The project describes it as public domain, with a hedge: "to the best of my non-lawyer understanding".

## Route A: emulate the AGC inside GlassBox

**Not feasible.** About 38,900 words of 16 bits is ~76 KB, against 256 bytes. Even with a much larger RAM, an 8-bit machine with no multiply would need dozens of instructions to emulate each AGC instruction. At GlassBox's display speeds, that is hours per second of flight.

## Route B: run the real software in a browser emulator

**Feasible today, no development.** These emulators run real flight software:

- [Virtual AGC](https://ibiblio.org/apollo/) (yaAGC + yaDSKY), the reference emulator. It is a desktop program and runs Luminary and Colossus.
- [Moonjs](https://svtsim.com/moonjs/agc.html) ([source](https://github.com/siravan/moonjs)) is yaAGC compiled to JavaScript. It runs Colossus 249 (Apollo 9) with a clickable DSKY.
- [web-AGC](https://michaelfranzl.github.io/webAGC/demo/) is yaAGC compiled to WebAssembly, also with a DSKY.

In class, students can type real astronaut procedures: `V35E` (lamp test), `V16N36E` (mission clock), `V37E00E` (back to program 00). Then they compare the verb/noun interface with GlassBox's keypad. This shows the real thing, but not *inside* it: these emulators show no registers or buses.

Licence: the emulators are GPL (yaAGC is GPLv2). Linking to them or opening them in an `<iframe>` is fine. Copying their code into GlassBox (GPLv3) is not, unless the code is "GPLv2 or later", which I could not confirm.

## Route C: an AGC mode in GlassBox

**Feasible, but weeks of work.** GlassBox already has two machines behind a mode switch (Classic, Extended), so a third mode for an AGC-like machine fits the architecture. It would show:

- the real AGC registers (`A`, `L`, `Q`, `Z`) and memory banks, at instruction level;
- ones' complement arithmetic, with its "minus zero";
- `INDEX`, the AGC's answer to having no index register, next to GlassBox's self-modifying sort;
- a DSKY panel on the keypad and LCD.

Constraints:

- It must be written from the public documentation, not ported from yaAGC, because of the licence.
- Running Luminary itself would also need the hardware simulated (IMU, radar, descent engine). A realistic target is the DSKY-only programs (lamp test, clock, program changes), or small AGC assembly programs written by students.

This is a credible OC (option complémentaire) project for 3M/4M students. It is not a feature for 1M/2M.

## Route D: AGC programs at GlassBox scale (recommended)

The AGC's ideas fit in 256 bytes, and they are what makes the story worth telling.

| Program | Status | What it teaches |
| --- | --- | --- |
| **Lunar landing (Apollo 11)**: height, speed, fuel; a burn 0–9 each turn | **Built in** | A control loop like program P66 (the rate-of-descent mode Armstrong flew), decimal display, carry as "below zero". It uses 244 of 256 bytes, so RAM is as tight as it was on the AGC. |
| **DSKY**: `VERB` and `NOUN` on keypad keys A and B, `#` for ENTER; e.g. V16 N36 shows a counter | **Built in** (250 bytes): V16 N36 shows the mission clock in seconds on the display, V35 is the lamp test, anything else OPR ERR; `*` is RSET | Command interpreter, dispatch table, state machine |
| **1202 alarm**: a tiny executive runs jobs from a table; too many jobs fill it, "1202" appears, and a restart keeps only the important jobs | **Built in** (226 bytes): the timer is the radar, each job takes one of 7 core sets (top row of the matrix); key 1 floods it, key 0 sets the switch right, and guidance lands the Eagle | Scheduling, priorities, graceful degradation. On Apollo 11 the computer was overloaded and the landing still went on: the most motivating story in early computing. |
| **Ones' complement**: show +0 and −0, and the end-around carry | Proposed | Number representation, beyond the two's complement students already know |

The DSKY and 1202 programs need about 200 bytes each, and they need what the AGC itself relied on: **a timer and interrupts**. The design for both is below.

## Design: timer and interrupts in Extended mode

This document is the reference for the design: decisions D1–D33 are recorded below.

### Why interrupts fit the AGC programs

The AGC was built around interrupts:

- **Timer interrupts:** T3RUPT ran the Waitlist (timed tasks), and T4RUPT refreshed the DSKY and checked the hardware.
- **Keypad interrupt:** KEYRUPT fired on each DSKY key press, so no program waited in a loop for keys.
- **The 1202 alarm** is a story about interrupt load. Radar counter updates took part of the processor's time, jobs could not all finish, and a restart kept only the important ones.

On an interrupt, the AGC hardware saved the return address (in ZRUPT), and the handler saved A and the other registers. That is the same split as the 6502 model below. Without interrupts, the GlassBox versions could only imitate the story.

### First decisions (D1–D13)

| # | Decision |
| --- | --- |
| D1 | **6502 model.** On an interrupt the CPU saves PC and flags; the handler saves A and B if it uses them. Saving the flags in hardware prevents the bug where an interrupt lands between `CMP` and `JZ`. The Z80 model (PC only) is kept as a lesson. |
| D2 | Stack unchanged: grows down from 0xFF; push = write at SP, then SP − 1. `CALL`/`RET` do not change. |
| D3 | Push PC first, then flags. `RTI` pulls the flags first, then PC, so I comes back on in the instruction that returns. |
| D4 | Flags byte: bit 0 = C, bit 1 = Z, bit 2 = I, other bits 0. These are the 6502 bit positions, but **I = 1 means "allowed"**, the reverse of the 6502. The manual says so. |
| D5 | Extended microcode counter: 8 steps (T0–T7), because `RTI` needs 7 with its fetch. An instruction ends after its last used step. **Checked in the code:** the CPU already does this (`lib/core/cpu.dart`, `tick`), so no existing cycle count changes. |
| D6 | Interrupts are taken only between instructions; `INT` replaces the next fetch. |
| D7 | Timer vector: the handler starts at 0x10. D15 adds the keypad's. |
| D8 | I = 0 after Reset; interrupts start only after `EI`. Old programs are never interrupted. |
| D9 | The timer raises a held request when T goes from 1 to 0. `STT` clears it, and `STT` with 0 stops the timer. |
| D10 | `INT` clears I; `EI`/`DI` set and clear it; `RTI` restores it. Interrupts do not nest. |
| D11 | An Interrupts **Off/On** switch in the top bar, Extended only. Off: no INTERRUPT panel, and `EI`, `DI`, `RTI` are assembler errors. |
| D12 | Flags get their own bus path: `FO` (flags → bus) and `FB` (bus → flags). |
| D13 | Existing programs run unchanged. |

New signals: `TO`, `TI` (timer), `FO`, `FB` (flags), `VO` (vector), `IE`, `ID` (I flag). New instructions: `STT` 0x31 (A → timer), `LDT` 0x32 (timer → A), `EI` 0x33, `DI` 0x34, `RTI` 0x35. **Checked:** 0x31–0x35 are free. Extended uses 0x00–0x15, 0x18, 0x19, 0x20–0x23 and 0x30.

The microcode sequences, as drawn:

| | INT (instead of the fetch) | RTI |
| --- | --- | --- |
| T0 | `SPO MI`: SP → MAR | fetch |
| T1 | `CO RI SP−`: PC → RAM[SP] | fetch |
| T2 | `SPO MI` | `SP+` |
| T3 | `FO RI SP−`: flags → RAM[SP] | `SPO MI` |
| T4 | `VO J ID`: vector → PC, I = 0 | `RO FB SP+`: flags back, I included |
| T5 | — | `SPO MI` |
| T6 | — | `RO J`: PC back |

`INT` saves the address of the next instruction, so `RTI` jumps straight back to it. `RET` is different: `CALL` saves the address of its own operand byte, and `RET` steps past it. The two must not share microcode.

### Decisions added here (D14–D20)

| # | Decision | Why | Set aside |
| --- | --- | --- | --- |
| D14 | **The timer is a CPU register** (`STT`, `LDT`), drawn in the datapath. It counts down **once per clock cycle**. | You can watch it count next to the other registers. Counting cycles rather than real time makes runs the same at every clock speed, keeps tests reproducible, and lets step-back work. | A timer on an I/O port (this document's first proposal): it would hide the countdown in the devices panel. Real-time counting: results would depend on the speed slider. |
| D15 | **Second source: the keypad**, with its own vector at **0x14**. The timer's is at 0x10. | The AGC worked this way (KEYRUPT), and it removes the waiting loops from every keypad program. The vectors are 4 bytes apart: room for a `JMP handler`. The AGC's vectors were also 4 words apart. `VO` puts the vector of the source being served on the bus. | A single vector where the handler asks each device who fired (the 6502 way): more code, and harder to see on the board. |
| D16 | **The keypad raises interrupts only after the program enables it**: `OUT 5` with 1 turns it on, with 0 off (port 5 is input-only today). Its request is held until `IN 5` reads the key. | With one I flag for both sources, a timer-only program would otherwise jump to 0x14 on a key press. Devices with their own enable bit and "acknowledge by reading" are how real hardware works. | A second flag in the CPU: it would change D4's flags byte. |
| D17 | **Fixed priority: timer first**, then keypad, when both are waiting. | Simple to state and to see. The AGC also had fixed priorities. | Programmable priorities. |
| D18 | **When the timer handler and keypad handler are both used**, the timer handler at 0x10 begins with `JMP`, because only 4 bytes separate the two vectors. With the timer alone, the handler can start at 0x10 directly, as on the board. | Keeps D7 and the board's example program as they are. | Vectors 16 bytes apart: wastes RAM on a 256-byte machine. |
| D19 | **Step-back and Reset cover the new state**: timer value, held requests (timer and keypad), keypad enable, I flag. | Step-back already restores every device; an interrupt must be undoable like any other step. | |
| D20 | **Not now:** NMI, `BRK` (software interrupt), nested interrupts, `WAI`. | None of them is needed for the AGC programs. `BRK` could come later to explain system calls. | |

### Does it fit the UI?

#### Heights measured in the app

Measured in the running app (a widget test with the real fonts), in Detailed view, today, before the timer and interrupts. "Visible" is the height of the middle column, which scrolls.

| Window | Mode | Visible | Datapath + display | I/O devices | Microcode | Total | To scroll |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1400 × 900 (minimum) | Classic | 633 | 690 | — | 212 | 916 | 283 |
| 1400 × 900 | Extended | 633 | 784 | 592 | 243 | 1647 | 1014 |
| 1920 × 1080 | Classic | 813 | 690 | — | 212 | 916 | 103 |
| 1920 × 1080 | Extended | 813 | 784 | 361 | 243 | 1416 | 603 |

Nothing overflows: the middle column scrolls. But **Extended mode already does not fit in one screen**. At 1400 × 900 even the datapath with the display (784 px) is taller than the visible area (633 px). The devices panel is the largest part: its cards stack in two rows when the column is narrow.

#### What the timer and interrupts add

One datapath row is about 94 px (Classic → Extended adds one: I/O PORT). One microcode row is about 31 px.

- **TIMER costs nothing in height.** The right column sets the height: A, B, ALU + FLAGS (about 2 rows), OUTPUT REGISTER, I/O PORT. The left column has an empty slot under Stack pointer, and TIMER fills it. Both columns then end level.
- **A separate INTERRUPT panel would add a row (+94 px)** and leave the left column one row short.
- **Eight microcode rows add 62 px** in Detailed view.

#### Layout decisions

| # | Decision | Why |
| --- | --- | --- |
| D21 | **Panels keep their order.** Left: PC, MAR, RAM, Instruction, Stack pointer, TIMER. Right: A, B, ALU + FLAGS, OUTPUT REGISTER, I/O PORT. A switch or mode adds panels; it never reorders them. | Students find each register where they left it. |
| D22 | **Both columns stay aligned**, row for row, in every mode. | Built (Dec 15). One grid (`lib/ui/board/row_grid.dart`) lays out both columns: a row is as tall as its tallest card. ALU and FLAGS are rows of their own, the FI wire in the gap between them, which widens to 20 px in both columns. In Classic the output register keeps its height, its foot level with the display's. The fit test checks the alignment in every language, size, view and mode. Before, two separate stacks were off by up to 16 px. |
| D23 | **No separate INTERRUPT panel: its state goes in the FLAGS box.** Next to C, Z and I it shows the pending request with its source (◄ timer, ◄ keypad), the vector, and "INT T3 of 5" while the sequence runs. | Built (Dec 15). I is already a flag there, and this keeps 6 rows on each side: aligned columns with no extra height. The I chip and the state share the box's existing status line, so it is no taller. |
| D24 | **The microcode table shows T6–T7 only when Interrupts is On.** | Built (Dec 15). Only `RTI` needs them. Without interrupts, the board stays exactly as tall as today. With eight rows, each row loses 1 px of padding, so Detailed view still shows whole at 1911 × 925 (it scrolled 11 px). |
| D25 | **TIMER is row 6, under Stack pointer, in every Extended board**, interrupts on or off. | Built (Dec 15). Extended only adds rows at the bottom of a column, so the first five panels stay where students know them. An earlier draft moved TIMER up a row when interrupts were on: set aside, panels never move. |
| D26 | **In Extended, the display heads the I/O devices column.** Classic keeps it under the left column, with its red wire. | Built (Dec 15). On `main` the display sat under Stack pointer, so TIMER cost a row: Detailed view scrolled by 50 px at 1911 × 925. With the display beside, both datapath columns have six aligned rows (D22) and the board shows whole again. The display is port 0, so it belongs with the devices. |
| D27 | **Switch off = no interrupt hardware.** `EI`, `DI` and `RTI` bytes in RAM (typed into a byte, say) run as `NOP`, and nothing interrupts. Switching keeps the program in RAM and restarts it; switching to Classic turns interrupts off; opening a built-in program that needs them turns them on. | Built (Dec 15). D11 makes them assembler errors, but RAM can still hold the bytes. Clearing RAM on every switch, as the mode switch does, would lose work for nothing: a program assembled without interrupts runs the same with them (D13). |
| D28 | **Control words above bit 31 are built with `+` and read arithmetically** (`(word ~/ hex) % 2 == 1`). | Built (Dec 15). The interrupt signals take bits 30–34. On the web, Dart's `&` and `\|` keep only 32 bits, so `VO`, `IE` and `ID` would have vanished in the deployed app with every test passing on the desktop. A test checks every word is a sum of distinct signals. |
| D29 | **With interrupts, the FLAGS chips show letter and value only** (`C 0`, `Z 0`, `I 1`), the name in a tooltip. Status texts are short: `◄ timer · INT next → 0x10`, `INT (timer) · step 4/5`. | Built (Dec 15). Three named chips next to "INDICATEURS" shrank until unreadable. |
| D30 | **`.org` fills the gap with zeros, marked as data**, and a label on its line names the new address. `.org` cannot go back. | Built (Dec 15). Marked as data, the filler shows as bytes rather than a run of `NOP`s in the RAM panel. |
| D31 | **B is not saved, and cannot be**: no instruction reads B, and every ALU instruction (`ADI`, `CMP`, `ADD`…) loads it. A handler that computes can change B between a main loop's `LDB` and `LDA [B]` / `STA [B]`. The built-in programs use one of three cures, each named in its comments: the handler only notes the event and the main loop works (Snake); the main loop uses no pointer (Stopwatch: `LDA time+n`); or `DI` / `EI` around the pair, a critical section (DSKY, 1202). | Built (Dec 15). Saving B would need a new instruction; the three cures teach more. |
| D32 | **Interrupt programs prove their stack while running**: their tests track the lowest stack pointer and fail if the stack wrote over the program. A size limit cannot tell: CALL depth, INT and the handler's PUSH add up differently in each. | Built (Dec 15). It caught the DSKY's stack overwriting its "OPR ERR" string at 254 bytes. |
| D33 | **A DSKY device on ports 9–12** replaces the LCD and keypad in the two Apollo programs: 24 digits (PROG, VERB, NOUN, R1–R3) written through a digit pointer that moves on after each character, eight lamps, COMP ACTY, flashing VERB and NOUN, and the 19 keys, read as letters (`'V'`, `'E'`…). Its key interrupt shares the keypad's vector 0x14. It draws in full when it has the devices column to itself, compact beside other devices or under the datapath. | Built (Dec 15). Both programs now show what the crews saw: V16 N36 with the clock in R3, and the 1202 as the PROG lamp with V05 N09 flashing. Both fit at 1911 × 925 without scrolling (the 1202 scrolled 133 px with the LCD and keypad). The DSKY program dropped the buzzer, which the real DSKY did not have. The bridges do not mirror it yet. |

#### To reduce the scrolling that already exists (proposed)

1. **Show only the devices the program uses**, read from the ports in the assembled code. The LCD programs then show the LCD, not the matrix and keypad: up to about 400 px saved at 1400 wide. A small "all devices" toggle keeps the others reachable.
2. **Keep the display in view.** At 1400 × 900, the datapath and display together are already taller than the column. One option: put the display next to the devices.
3. Remind users of **Simple view**, which hides the microcode table (243 px).

#### Other points

- **The top bar has room** for the Interrupts switch: its first row now holds the machine switch, View, the manual (?) and About (i).
- **The keypad card** in the devices panel needs a small "IRQ on" mark for D16.
- **Assembler:** `.org` (D30) places the handlers at 0x10 and 0x14.

### User manual

The **?** button in the top bar opens the user manual in a modal window (`lib/ui/manual/`): 10 chapters, from getting started to a glossary. Its text is in `manual_content.dart`. It describes only what the app does today, so the **Timer and interrupts** chapter (chapter 8) was written with the feature. It covers the Interrupts switch, the new instructions, what the CPU saves and what the handler must save, the I flag reading the opposite way from the 6502's, and an example program.

### Build order

Steps 1–6 are built (Dec 15). The DSKY and 1202 programs are built, with four more that use the timer and interrupts: Reaction tester, Stopwatch, Two tasks (a scheduler that swaps PC, flags and A between two loops) and Snake.

1. Assembler: `.org`, plus `STT`, `LDT`, `EI`, `DI`, `RTI`, and the D11 errors when interrupts are off.
2. CPU: timer register (D14), held requests, INT sequence, 8 steps, flags bus (D12). Tests: cycle counts unchanged (D13), the CMP/JZ case (D1), step-back over an interrupt (D19).
3. Keypad interrupt (D15–D17).
4. Datapath layout: a grid with aligned rows (D21–D24), the I/O PORT row, and only the devices in use.
5. Programs: timer polled with `LDT`, then the same program with interrupts, then the DSKY and the 1202 alarm.
6. Manual: the **Timer and interrupts** chapter.

## Recommendation

1. Use route D: the lunar landing is in place. Add the timer and interrupts as designed above, then the DSKY and 1202 programs.
2. Teach the timer by polling (`LDT` in a loop) before interrupts: the comparison is a lesson in itself.
3. Show route B in class at the end of the Apollo sequence: "this is the real one".
4. Keep route C as an OC student project, written from the public AGC documentation.
