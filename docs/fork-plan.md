# 8-bit CPU Simulator — Fork Plan

Nov 10, 2026 · Jimmy

> Exported from the Claude Docs version of this plan: <https://claude.ai/artifact/KwDNrCw8MGSGjxRdkveG3q>

## Context

We fork [devmuaz/8bit-CPU-Simulator](https://github.com/devmuaz/8bit-CPU-Simulator) to make execution easy to follow and to run richer programs that drive a small external display. The review below is based on upstream commit `5752526` (19 Sep 2026); the code was read, not run.

The upstream app is a Flutter simulator of Ben Eater's 8-bit breadboard CPU: 16 bytes of RAM, registers A and B, 11 instructions, one 7-segment output.

Three goals for the fork:

1. **Traceable execution** — a learner can follow every step and relate it to the source line.
2. **A clearer interface** — every panel explains what it shows and why it matters.
3. **Expressive programs** — enough memory, instructions and I/O to drive an LCD or LED matrix, simulated and real.

## Findings

Execution is hard to follow mainly because of the speed control and missing debugger features, not because the CPU itself is complex.

| Area | Finding | Where |
| --- | --- | --- |
| Speed | The slider spans 0.5–100 Hz in 19 steps, so only 0.5, 5.7, 11.0, 16.2… Hz are selectable. Nothing between 0.5 and 5.7 Hz, and the 10 Hz default is not a step. | `lib/ui/modules/clock_module.dart` |
| Speed | Each instruction takes 3–5 clock cycles; at 10 Hz the screen changes every 50 ms. | `lib/cpu_board.dart` `_runClock` |
| Stepping | Step advances one clock cycle only. No step-instruction, run-to-cursor, breakpoints or step-back. | `lib/cpu_board.dart` |
| Editor | The current source line is never highlighted, so RAM and registers cannot be tied back to code. | `lib/ui/editor/code_editor.dart` |
| Reset | Reset clears RAM, so the program must be reassembled before every re-run. | `_onReset` in `lib/cpu_board.dart` |
| Panels | The Bus panel shows 8 LEDs but not who drives the bus or who reads it, which is the whole point of each step. | `lib/ui/modules/bus_module.dart` |
| Panels | Control Word and Control Unit panels show the same 16 signals twice. | `lib/cpu_layout.dart` |
| Architecture | All CPU state and microcode sit in one 530-line widget, as an if/else chain per opcode. | `lib/cpu_board.dart` |
| Tests | The test file contains only `void main() {}`. | `test/widget_test.dart` |
| ISA | 16 bytes of RAM, 4-bit operands, two registers, no stack, no labels, one output port. | `lib/core/` |
| Licence | The README says MIT, but there is no `LICENSE` file. | repo root |

## Roadmap

Six phases, in order: quick wins first, then a refactor that makes every later phase cheaper. Phase 1 fixes are small enough to offer back upstream.

### Phase 1 — Quick wins

- [x] Log-scale speed control, 0.25–1000 Hz on a 1-2-5 scale, default 2 Hz (upstream PR #1)
- [x] Step one instruction, alongside step one clock cycle ("Instr" button)
- [x] Highlight the current source line in the editor
- [x] Reset restarts the loaded program instead of clearing RAM (upstream PR #3)
- [x] Guard single-step against double presses (upstream PR #2)

### Phase 2 — Refactor

- [x] Move CPU state into a plain Dart `Cpu` class with `tick()`; the UI only displays it (`lib/core/cpu.dart`)
- [x] Describe each instruction as a microcode table: opcode → list of control words (`lib/core/microcode.dart`)
- [x] Unit tests per instruction and for the built-in programs (47 tests)

### Phase 3 — Clarity

- [x] Central bus line with an arrow from source to destination on every step
- [x] Plain-language caption per step, e.g. `T3  RAM[0xE] → bus → A   (RO | AI)`
- [x] Merge Control Word and Control Unit into one microcode table, current step highlighted
- [x] Simple / Detailed view toggle
- [x] Remove the credits block under the A/B registers ("Developed by … / Inspired by …" and the quote) to free space for new indicators or displays; move the credits to an About dialog and keep them in the README (the MIT notice itself lives in `LICENSE-MIT`). GlassBox only, not for upstream.
- [x] Breakpoints in the editor gutter, run-to-cursor
- [x] Step back, from a history buffer of past states

### Phase 4 — Assembler

- [x] Labels (`loop:` / `JMP loop`)
- [x] Named constants (`.equ`)
- [x] Data directives (`.db 1,2,3`, `.db "HELLO"`)
- [x] Listing view: address next to source line

### Phase 5 — Extended CPU

- [x] Two-byte instructions (opcode byte + operand byte): 256 bytes of RAM, 8-bit immediates
- [x] New instructions: `LDB`, `ADI`, `SBI`, `AND`, `OR`, `XOR`, `SHL`, `SHR`, `CMP`, `JNZ`, `JNC`
- [x] Stack pointer with `PUSH`, `POP`, `CALL`, `RET`
- [x] Indexed load `LDA [B]` for arrays and strings
- [x] Keep a Classic mode with the original 16-byte machine

### Phase 6 — I/O and external display

- [x] Numbered ports with `OUT port` / `IN port` and a common device interface
- [x] Simulated text LCD and LED matrix on screen
- [x] Hardware bridge to Arduino, ESP32, Raspberry Pi Pico and Raspberry Pi, over USB serial or Wi-Fi (see `hardware-bridge.md`)

## External display design

Add numbered I/O ports behind one device interface; every device gets an on-screen version first, and a serial bridge can mirror writes to a real display.

```
+-------------------+   OUT / IN   +---------------------------+
| CPU               | <----------> | Port router               |
| OUT port/IN port  |              | port number + 8-bit value |
+-------------------+              +---------------------------+
                                                |
                                                | each port write
                                                v
+------------------------------------------------------------------------------+
| Simulated devices, drawn on screen                                           |
|  +---------------+  +------------------+  +-----------------+  +-----------+ |
|  | 7-segment     |  | Text LCD 16x2    |  | LED matrix 8x8  |  | Keypad    | |
|  | port 0        |  | ports 1-2        |  | ports 3-4       |  | port 5,   | |
|  | (as today)    |  | cmd, data        |  | row, data       |  | input     | |
|  +---------------+  +------------------+  +-----------------+  +-----------+ |
+------------------------------------------------------------------------------+
                                                |
                                                | mirrored over USB serial
                                                v
+------------------------------------------------------------------------------+
| Real hardware, optional                                                      |
|  +------------------+      +--------------------+      +------------------+  |
|  | Serial bridge    | ---> | Arduino or ESP32   | ---> | Real LCD or OLED |  |
|  | in the simulator |      | decodes port writes|      | HD44780/SSD1306  |  |
|  +------------------+      +--------------------+      +------------------+  |
+------------------------------------------------------------------------------+
```

The CPU only knows `OUT port` and `IN port`; the router hands each write to the device on that port, and the bridge forwards the same writes to the microcontroller.

| Port | Device | Direction | Why |
| --- | --- | --- | --- |
| 0 | 7-segment (existing) | out | Old programs keep working |
| 1–2 | Text LCD 16×2 (HD44780): command + data | out | Simple; the chip Ben Eater uses in his 6502 series |
| 3–4 | LED matrix 8×8: row select + row data | out | Simple graphics and animations |
| 5 | Keypad / buttons | in | Interactive programs |

**Serial bridge**

- Message format: two bytes per write, port number then value.
- Desktop builds: the `flutter_libserialport` package.
- Web build: Web Serial via JavaScript interop (Chrome and Edge only).
- Firmware: a small Arduino sketch that reads the two bytes and drives the LCD or an SSD1306 OLED.
- With a slow clock, the real display visibly updates step by step too.

## Fork and upstream setup

Fork on GitHub, clone your fork as `origin`, and add the original repo as `upstream`; the default branch is `main`.

**With the GitHub CLI** (one command; given a repository name and `--clone`, it creates the fork, clones it and adds `upstream` itself; `--remote` only works inside an existing clone):

```bash
gh repo fork devmuaz/8bit-CPU-Simulator --clone --fork-name glassbox-cpu
cd glassbox-cpu
git remote -v   # origin = your fork, upstream = devmuaz
```

If `upstream` is missing after cloning, add it by hand (see the next block).

**Without the CLI:** click **Fork** on the GitHub page, then:

```bash
git clone https://github.com/<your-account>/glassbox-cpu.git
cd glassbox-cpu
git remote add upstream https://github.com/devmuaz/8bit-CPU-Simulator.git
git remote set-url --push upstream no_push   # blocks accidental pushes to upstream
git fetch upstream
```

**Day-to-day workflow**

1. Our `main` carries GlassBox work (GPL v3 licence, features); `upstream/main` stays the reference copy of their code.
2. Pull in upstream changes with a normal merge (our `main` has diverged, so no fast-forward):

```bash
git switch main
git fetch upstream
git merge upstream/main
git push origin main
```

3. Start our own changes from `main`: `git switch -c feat/log-speed-slider main`.
4. Start fixes meant for upstream from their code, so no GPL files end up in the PR: `git switch -c fix/speed-slider upstream/main`, push it to `origin`, then `gh pr create --repo devmuaz/8bit-CPU-Simulator --base main --head jimbotonic:fix/speed-slider`.
5. Merge each upstream-bound fix into our `main` too.

Keep Phase 1 fixes as small, separate branches so they can go upstream; Phase 2 onwards will diverge, so expect to stop merging upstream after the refactor.

## Naming the fork

**Decision:** the fork is named **GlassBox CPU**, repository `glassbox-cpu`. Command: `gh repo fork devmuaz/8bit-CPU-Simulator --clone --fork-name glassbox-cpu`.

Rename the repository now; rebrand the app (title, README heading, `pubspec.yaml` name) only after the Phase 1 fixes have gone upstream.

- **Why now:** a renamed fork stays linked to upstream, PRs still work and old URLs redirect. A distinct name avoids confusion with upstream's live demo, and our extended CPU will not run their programs.
- **Why wait on the rebrand:** app-name changes would appear in every Phase 1 PR diff and make them harder to accept.
- **How:** at fork time `gh repo fork devmuaz/8bit-CPU-Simulator --clone --fork-name <new-name>`; after forking, inside the clone, `gh repo rename <new-name>`, then check `git remote -v`.
- **Rules:** no "devmuaz" or "Eater" in the name; keep credit to both in the README, as the MIT licence requires.
- **Later:** once we stop sending fixes upstream, GitHub support can detach the repo from the fork network.

**Candidate names**

| Name | Repo slug | Angle | GitHub repos matching the slug |
| --- | --- | --- | --- |
| StepCPU | `stepcpu` | Step-by-step execution is the core promise | 0 |
| GlassBox CPU | `glassbox-cpu` | Nothing hidden: every signal and bus transfer visible | 0 |
| Octet | `octet-cpu` | An octet is 8 bits; short and neutral | 0 |
| BusLine | `busline-cpu` | Puts the bus, now the centre of the UI, in the name | 0 |
| MicroStep | `microstep-cpu` | Microcode steps (T-states) made visible | 1 |
| TraceByte | `tracebyte` | Tracing execution, byte by byte | 6 |

Match counts come from a GitHub repository search on 2026-11-10; they do not cover trademarks, app stores or domains. Check those before committing to a name.

## Licence

GlassBox CPU is released under GPL v3; the upstream code we started from stays under MIT, and its notice is kept.

| File | Content |
| --- | --- |
| `LICENSE` | Full GPL v3 text from gnu.org |
| `LICENSE-MIT` | Upstream's MIT notice, copyright 2025 AbdulMuaz (devmuaz) |
| `NOTICE` | GlassBox CPU is based on devmuaz/8bit-CPU-Simulator (MIT); our changes are GPL v3 |
| `README.md` | Licence section pointing to the three files above |

| Direction | Allowed? |
| --- | --- |
| Upstream code into GlassBox | Yes, keeping the MIT notice |
| Our fixes sent upstream as PRs | Yes, contributed under their MIT licence |
| Upstream taking GlassBox code on its own | No, unless we license that piece to them under MIT |

- Contributing guide: ask contributors to agree that their changes may also be offered upstream under MIT, so the team can keep sending fixes.
- iOS: GPL v3 conflicts with App Store terms, so App Store publishing is off the table unless we relicense.
- Dependencies (Flutter, `collection`, `url_launcher`, `fluentui_system_icons`) are BSD or MIT, all GPL-compatible; confirm the Google Sans Code font licence before release.

## Open questions and risks

- [ ] **Licence:** ask the author to add a `LICENSE` file (the README says MIT) before we switch the fork to GPL v3; keep their attribution either way.
- [x] **External display:** both: simulated devices on screen, mirrored to real hardware over USB serial or Wi-Fi.
- [x] **Platforms:** desktop (`flutter_libserialport`) and web (Web Serial in Chrome and Edge; Wi-Fi in every browser).
- [ ] **Audience:** if the fork stays a teaching tool, Classic mode must remain the default view.

- **Divergence risk:** after the Phase 2 refactor, upstream changes will no longer merge cleanly; we accept that and cherry-pick fixes by hand.
- **Screen size:** upstream needs at least 1400 × 900 px; new panels (LCD, matrix, microcode table) must fit or move into tabs.
