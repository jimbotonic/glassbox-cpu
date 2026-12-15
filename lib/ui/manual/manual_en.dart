import 'manual_content.dart';

const manualFrameEn = ManualFrame(
  'USER MANUAL',
  'How to use GlassBox CPU, chapter by chapter',
  'Next',
  'About',
);

const List<ManualChapter> manualEn = [
  ManualChapter('Getting started', [
    ManualText(
      'GlassBox CPU is a small computer you can watch working. At every '
      'step it shows which part puts a value on the **bus** (in **blue**) '
      'and which part reads it (in **orange**). Nothing happens out of '
      'sight.',
    ),
    ManualHeading('Your first program in four steps'),
    ManualList([
      'In the **Program** panel on the right, click **Built-in programs** '
          'and open one, for example "Countdown from 10". Or type your own.',
      'Click **Assemble & load**. The assembler turns your text into bytes '
          'and puts them in RAM, on the left.',
      'Click **Step · cycle** a few times and read the **Last step** strip '
          'under the top bar: it says what moved and why.',
      'Click **Run** to let the clock go. Change its speed with the '
          '**Clock** slider.',
    ]),
    ManualHeading('Two machines'),
    ManualText(
      'The **Classic / Extended** switch at the top chooses the machine. '
      '**Classic** is the original 8-bit breadboard computer: 16 bytes of '
      'RAM and 11 instructions, small enough to follow every bit. '
      '**Extended** has 256 bytes, a stack, subroutines, and devices: an '
      'LCD, an LED matrix and a keypad. Switching machine clears RAM.',
    ),
    ManualHeading('Language and screen'),
    ManualText(
      'The **EN / FR / DE** switch changes the language of the whole '
      'interface, this manual included. In a web browser, the choice is '
      'kept for your next visit.',
    ),
    ManualText(
      'The board needs a window of at least 1340 × 640 pixels. On a wide '
      'screen (about 1900 pixels and more), the Extended devices get a '
      'column of their own and everything is in view at once.',
    ),
  ]),

  ManualChapter('The board', [
    ManualImage(
      'assets/manual/en/board.png',
      'The Extended CPU running Snake in Detailed view: RAM, the datapath with the microcode, the display and I/O devices, and the program.',
    ),
    ManualText('From top to bottom and left to right:'),
    ManualTable(
      ['Part', 'What it shows'],
      [
        [
          'Top bar',
          'The controls and the clock, then the machine (Classic / '
              'Extended), the view (Simple / Detailed), the language, this '
              'manual (?) and About (i).',
        ],
        [
          'Last step',
          'What the last clock cycle did, in words, e.g. '
              '`RAM[0xE] = 0x07 → bus → A`, and what the next one will do.',
        ],
        [
          'RAM',
          'Every byte of memory. The byte the CPU selects (MAR) is '
              'highlighted; PC and, in Extended, SP mark where the program '
              'counter and the stack pointer point. Click a byte to change '
              'it.',
        ],
        [
          'Registers',
          'On each side of the bus: program counter, memory address, RAM, '
              'instruction and, in Extended, stack pointer and timer on '
              'the left; A, '
              'B, ALU with its flags, I/O port (Extended) and output '
              'register on the right.',
        ],
        [
          'Display',
          'What the program shows with `OUT`. In Classic, under the left '
              'column, with a red wire from the output register; in '
              'Extended, at the top of the I/O devices.',
        ],
        [
          'I/O devices',
          'Extended only: LCD, LED matrix and keypad (chapter 7). A column '
              'of their own on wide screens, else under the registers.',
        ],
        [
          'Microcode',
          'Detailed view only: the steps of the current instruction, the '
              'current one highlighted, and every control signal.',
        ],
        [
          'Program',
          'The editor, its buttons, and under them the assembler log or the '
              'full comment of the line where the cursor is.',
        ],
      ],
    ),
    ManualHeading('Colours'),
    ManualList([
      '**Blue**: drives the bus. Only one part can, at each step.',
      '**Orange**: reads the bus. Several parts can.',
      '**Yellow**: the bus itself, and counters going up or down by one.',
    ]),
    ManualHeading('Simple and Detailed view'),
    ManualText(
      '**Simple** hides the microcode and the signal names. **Detailed** '
      'shows them: use it once the fetch-execute cycle is familiar.',
    ),
  ]),

  ManualChapter('Running and debugging', [
    ManualTable(
      ['Control', 'What it does'],
      [
        [
          'Step back (◄)',
          'Undoes the last step, up to 2000 steps back. Devices are '
              'restored too.',
        ],
        ['Step · cycle', 'One clock cycle: one row of the microcode.'],
        ['Step · instruction', 'Runs the rest of the current instruction.'],
        ['Run / Pause', 'Runs until a breakpoint or `HLT`.'],
        [
          'Run to cursor',
          'Runs until the instruction on the editor line where the cursor '
              'is.',
        ],
        [
          'Reset',
          'Restarts the loaded program: RAM goes back to the program as it '
              'was loaded, registers to 0.',
        ],
        [
          'Clock',
          'From 0.25 to 1000 cycles per second. 2 Hz is slow enough to '
              'follow.',
        ],
        [
          'Cycles · Instructions · Elapsed',
          'Counted since the last Reset. Elapsed is clock time: each cycle '
              'counts one clock period at the speed it ran at. Step back '
              'undoes them too.',
        ],
        [
          'Interrupts Off / On',
          'Extended only: fits the interrupt hardware (chapter 8). '
              'Switching restarts the program.',
        ],
      ],
    ),
    ManualHeading('Cycles and instructions'),
    ManualText(
      'Every instruction starts with the same two cycles, the **fetch**: '
      '`T0` copies the program counter to the memory address register, '
      '`T1` loads the instruction register and adds 1 to the program '
      'counter. The next cycles, from `T2`, **execute** the instruction. An '
      'instruction ends after its last step, so short instructions take '
      'fewer cycles.',
    ),
    ManualHeading('Breakpoints'),
    ManualText(
      'Click in the gutter of the editor, left of an instruction, to set or '
      'clear a breakpoint. **Run** stops before that instruction.',
    ),
    ManualHeading('Clock speed'),
    ManualText(
      'The **Clock** slider goes from 0.25 Hz, to follow every step, up '
      'to 10 kHz. Games and real-time programs are written for one speed, '
      'as their timer counts cycles: opening Snake, the DSKY or the '
      'Stopwatch sets the clock to 1 kHz, and the keypad programs to 200 '
      'Hz. From 50 Hz a run is too fast to follow cycle by cycle: the '
      'board refreshes 3 times a second, the display and the devices stay '
      'live, and the **Last step** strip says so. Pause or step to see '
      'each cycle again.',
    ),
    ManualText(
      'Click the keypad or the DSKY, then type on your computer: the keys '
      'go to that device. Snake also takes the arrow keys, shown on its '
      'keys 2, 4, 6 and 8. Keys typed faster than the program reads them '
      'wait, up to 8, and are read in order.',
    ),
  ]),

  ManualChapter('Writing programs', [
    ManualText(
      'One instruction per line. A semicolon starts a comment. Upper or '
      'lower case does not matter.',
    ),
    ManualCode(
      '; Count down from 5\n'
      '.equ START 5 ; a constant\n'
      'loop:  LDA n       ; a label\n'
      '       OUT\n'
      '       SUB one\n'
      '       STA n\n'
      '       JZ  done    ; jump ahead\n'
      '       JMP loop\n'
      'done:  HLT\n'
      'n:     .db START   ; data\n'
      'one:   .db 1',
    ),
    ManualTable(
      ['Write', 'Meaning'],
      [
        ['`42`  `0x2A`  `0b101010`', 'Decimal, hexadecimal, binary.'],
        ["`'A'`", 'A character: its code, 65.'],
        ['`#5`', 'An immediate value. The `#` is optional.'],
        ['`loop:`', 'A label: the address of the next byte.'],
        ['`.equ NAME 5`', 'A constant. Takes no room in RAM.'],
        [
          '`.db 1, 2, "HI", 0`',
          'Bytes placed in RAM: numbers, characters, strings, labels.',
        ],
        [
          '`name+1`  `name-1`',
          'A name plus or minus a number, e.g. the operand byte of a '
              'labelled instruction.',
        ],
      ],
    ),
    ManualText(
      'In strings, `\\n`, `\\t`, `\\0`, `\\\\` and `\\"` stand for a '
      'newline, a tab, a zero byte, a backslash and a quote. In an '
      'instruction, write a space as `32` or `0x20`.',
    ),
    ManualHeading('Comments'),
    ManualText(
      'A long explanation can go on comment lines just above its '
      'instruction. When the cursor is on that instruction, the whole '
      'comment appears in full under the editor. The built-in programs are '
      'written this way, with lines of at most 36 characters.',
    ),
    ManualHeading('Listing and errors'),
    ManualText(
      'After assembling, each line shows its address. Hover over it to see '
      'its bytes. An error appears in the **Assembler log** with its line '
      'number, and the line turns red in the gutter.',
    ),
    ManualText(
      'The **Instruction set** button lists every instruction of the '
      'current machine, with examples.',
    ),
  ]),

  ManualChapter('The Classic CPU', [
    ManualText(
      "The Classic CPU is Ben Eater's 8-bit breadboard computer. Each "
      'instruction is one byte: a 4-bit **opcode** and a 4-bit **operand**, '
      'so addresses and immediate values go from 0 to 15.',
    ),
    ManualTable(
      ['Register', 'Role'],
      [
        ['A', 'The accumulator: most instructions work on it.'],
        ['B', 'The second input of the adder, loaded from RAM.'],
        ['PC', 'Program counter: address of the next instruction.'],
        ['MAR', 'Memory address register: which RAM byte is selected.'],
        ['IR', 'Instruction register: the instruction being run.'],
        ['OUT', 'Output register, shown on the display.'],
      ],
    ),
    ManualHeading('Flags'),
    ManualList([
      '**Z** (zero) is set when the result is 0.',
      '**C** (carry) is set when an addition goes past 255, or when a '
          'subtraction goes below 0 (a borrow: A was smaller).',
      'Only `ADD` and `SUB` change the flags. `LDA`, `LDI` and `STA` keep '
          'them, so a jump can test a result after it was stored.',
    ]),
    ManualText(
      'Try the "Overflow (200 + 100)" program: the adder keeps the low 8 '
      'bits, 44, and the carry flag records the 256 that did not fit.',
    ),
  ]),

  ManualChapter('The Extended CPU', [
    ManualText(
      'The Extended CPU keeps the Classic machine and widens it: 256 bytes '
      'of RAM, and an 8-bit program counter, memory address and stack '
      'pointer. The opcode is a whole byte. An instruction that needs an '
      'address or a value is followed by a second byte, its **operand**. '
      'Immediate values go from -128 to 255.',
    ),
    ManualHeading('What it adds'),
    ManualTable(
      ['Instructions', 'Use'],
      [
        ['`LDB addr`', 'Load B from RAM.'],
        ['`ADI val`  `SBI val`', 'Add or subtract a value.'],
        ['`AND`  `OR`  `XOR addr`', 'Bitwise operations; they clear C.'],
        ['`CMP addr`', 'Compare: sets the flags like `SUB`, A unchanged.'],
        ['`SHL`  `SHR`', 'Shift A by one bit; the bit pushed out goes into C.'],
        ['`JNZ`  `JNC addr`', 'Jump if Z or C is clear.'],
        ['`PUSH`  `POP`', 'Save and restore A on the stack.'],
        ['`CALL addr`  `RET`', 'Subroutines.'],
        ['`LDA [B]`', 'Load from the address held in B: arrays, strings.'],
        ['`STA [B]`', 'Store A at the address held in B: fill an array.'],
        ['`OUT port`  `IN port`', 'Devices (chapter 7).'],
        ['`STT`  `LDT`', 'The timer (chapter 8).'],
        ['`EI`  `DI`  `RTI`', 'Interrupts, switch on (chapter 8).'],
      ],
    ),
    ManualHeading('Good to know'),
    ManualList([
      'The ALU always works on A and B, so `ADD`, `CMP`, `ADI` and the '
          'others **overwrite B**.',
      'Only ALU instructions change the flags. `LDA`, `LDI`, `STA`, `POP` '
          'and `IN` keep them: after `IN`, use `CMP` to test the value.',
      'After `CMP x`, **C = 1** means A < x, and **Z = 1** means A = x.',
      'The stack starts at 0xFF and grows down. Keep your program and data '
          'below it.',
      'B can hold an address: a **pointer**. `LDA [B]` reads through it '
          'and `STA [B]` writes through it. "Bubble sort" shows the other '
          'way: a program can change the operand of its own `STA`.',
    ]),
    ManualCode(
      '; CALL saves the return\n'
      '; address on the stack\n'
      '        LDI 7\n'
      '        CALL double\n'
      '        OUT           ; 14\n'
      '        HLT\n'
      'double: STA tmp\n'
      '        ADD tmp       ; A + A\n'
      '        RET\n'
      'tmp:    .db 0',
    ),
  ]),

  ManualChapter('I/O devices', [
    ManualText(
      'In Extended mode, `OUT port` sends A to a device and `IN port` reads '
      'a device into A. Plain `OUT` is port 0, the display.',
    ),
    ManualTable(
      ['Port', 'Device', 'Use'],
      [
        ['0', 'Display', '`OUT` or `OUT 0`.'],
        [
          '1',
          'LCD, commands',
          '`0x38` 2 lines, `0x0C` display on, `0x01` clear, `0x80` + column '
              'for line 1, `0xC0` + column for line 2, `0x40` custom '
              'characters.',
        ],
        [
          '2',
          'LCD, characters',
          'One character at the cursor; the cursor moves right.',
        ],
        [
          '3',
          'LED matrix, row',
          'Selects the 8 × 8 row (0-7) for the next byte.',
        ],
        [
          '4',
          'LED matrix, pixels',
          "The row's 8 pixels, bit 7 on the left; each pixel lights 2 × 2 "
              'LEDs. The next row is selected after it.',
        ],
        [
          '5',
          'Keypad',
          'The ASCII code of the oldest key not yet read: up to 8 presses '
              'wait, read once each, in order. 0 if no key is waiting.',
        ],
        [
          '6',
          'Buzzer',
          'A note, until the next one: 0 is silent, 60 is middle C (C4), 69 '
              'the A at 440 Hz; one step is a semitone. Heard in the web '
              'version.',
        ],
        [
          '7',
          'LED matrix, address',
          'Selects the byte (0-31) for the next pixel byte.',
        ],
        [
          '8',
          'LED matrix, 16 × 16',
          '8 LEDs, bit 7 on the left. The next byte is selected after it.',
        ],
        [
          '9',
          'DSKY, digit',
          'Selects one of the 24 digits: PROG 0-1, VERB 2-3, NOUN 4-5, then '
              'R1 6-11, R2 12-17 and R3 18-23. `IN 9` reads it back.',
        ],
        [
          '10',
          'DSKY, data',
          "`'0'`-`'9'`, `'+'`, `'-'` or a blank for that digit. The next "
              'digit is selected after it.',
        ],
        [
          '11',
          'DSKY, lamps',
          'One bit per lamp: 7 RESTART, 6 PROG, 5 GIMBAL LOCK, 4 TEMP, 3 OPR '
              'ERR, 2 KEY REL, 1 NO ATT, 0 UPLINK ACTY.',
        ],
        [
          '12',
          'DSKY, keys',
          "`IN`: the oldest key not yet read (up to 8 wait): `'0'`-`'9'`, `'V'` VERB, `'N'` "
              "NOUN, `'E'` ENTR, `'R'` RSET, `'C'`, `'P'`, `'K'`, `'+'`, "
              "`'-'`; 0 if none. `OUT`: 1 lights COMP ACTY, 2 flashes VERB "
              'and NOUN, 4 lets a key interrupt, 0x80 blanks every digit.',
        ],
      ],
    ),
    ManualText(
      'The LCD starts switched off, like the real HD44780: send `0x38` and '
      '`0x0C` first.',
    ),
    ManualCode(
      '; Show each key on the LCD\n'
      '        LDI 0x38      ; 2 lines\n'
      '        OUT 1\n'
      '        LDI 0x0C      ; display on\n'
      '        OUT 1\n'
      'wait:   IN  5         ; key or 0\n'
      '        ; IN sets no flags\n'
      '        CMP zero\n'
      '        JZ  wait\n'
      '        OUT 2         ; show it\n'
      '        JMP wait\n'
      'zero:   .db 0',
    ),
    ManualText(
      'The LED matrix has 16 × 16 LEDs and two ways in. Ports 3 and 4 draw '
      '8 × 8 pixels, a row at a time, each pixel lighting a square of 2 × 2 '
      'LEDs. Ports 7 and 8 reach every LED: the matrix is then 32 bytes of '
      'video memory, two per row, left half first. The LED at row r, '
      'column c is in byte (16r + c) / 8, at bit 7 − c % 8: three `SHR` give '
      'the byte. `IN 8` reads the selected byte back.',
    ),
    ManualCode(
      '; Light the LED at row 5, column 9\n'
      '        LDI 11        ; (5*16+9)/8\n'
      '        OUT 7         ; select byte 11\n'
      '        LDI 0x40      ; bit 7-9%8 = 6\n'
      '        OUT 8\n'
      '        HLT',
    ),
    ManualImage(
      'assets/manual/en/snake.png',
      'Snake\'s devices: only those the program uses show, and the LED matrix takes the height the others leave.',
    ),
    ManualText(
      'The **DSKY** is drawn after the display and keyboard of the Apollo '
      'Guidance Computer: PROG, VERB and NOUN, three registers of a sign and '
      'five digits, eight lamps and 19 keys. Select a digit on port 9, then '
      'write characters to port 10: each one moves to the next digit, so a '
      'register takes six writes. Click the DSKY to type on it: V, N, '
      'digits, + and −, C, P, K, Enter and R. With bit 2 of port 12 set and '
      'the Interrupts switch on, a key calls the handler at 0x14, as the '
      'keypad does.',
    ),
    ManualCode(
      '; VERB 16 on the DSKY\n'
      '        LDI 2         ; VERB: digits 2-3\n'
      '        OUT 9\n'
      "        LDI '1'\n"
      '        OUT 10        ; then digit 3\n'
      "        LDI '6'\n"
      '        OUT 10\n'
      '        LDI 0x40      ; the PROG lamp\n'
      '        OUT 11\n'
      '        HLT',
    ),
    ManualImage(
      'assets/manual/en/dsky.png',
      'The DSKY program after VERB 16 NOUN 36 ENTR: the mission clock counts in R3, in hundredths of a second.',
    ),
    ManualImage(
      'assets/manual/en/alarm1202.png',
      'The 1202 alarm: the compact DSKY beside the matrix and the buzzer. PROG and RESTART are lit, and V05 N09 flashes with 01202 in R1.',
    ),
    ManualHeading('Real hardware'),
    ManualText(
      'The **Real hardware** button in the I/O devices panel mirrors the '
      'devices to an Arduino, ESP32, Raspberry Pi Pico or Raspberry Pi, over '
      'USB or Wi-Fi: the program drives a real LCD or LED matrix.',
    ),
  ]),

  ManualChapter('Timer and interrupts', [
    ManualText(
      'The Extended CPU has a hardware **timer**, drawn under the stack '
      'pointer. A program can wait for it by reading it, or, with the '
      '**Interrupts** switch on, let it call a routine on its own.',
    ),
    ManualHeading('The timer'),
    ManualTable(
      ['Instruction', 'Use'],
      [
        [
          '`STT`',
          'Load the timer from A. It counts down one per clock cycle; 0 '
              'stops it.',
        ],
        ['`LDT`', 'Copy the timer into A. The flags do not change.'],
      ],
    ),
    ManualText(
      'When the timer goes from 1 to 0 it raises a **request**, shown in '
      'the TIMER panel; the next `STT` clears it. The timer counts cycles, '
      'not seconds, so a program runs the same at every clock speed. '
      'Without interrupts, the program **polls**: it reads the timer until '
      'it is 0.',
    ),
    ManualCode(
      '; Count to 5, one step every\n'
      '; 20 cycles, by polling\n'
      'loop:   LDI 20\n'
      '        STT           ; timer = 20\n'
      'wait:   LDT           ; A = timer\n'
      '        CMP zero      ; LDT keeps the flags\n'
      '        JNZ wait\n'
      '        LDA n\n'
      '        ADI 1\n'
      '        STA n\n'
      '        OUT\n'
      '        CMP five\n'
      '        JNZ loop\n'
      '        HLT\n'
      'n:      .db 0\n'
      'zero:   .db 0\n'
      'five:   .db 5',
    ),
    ManualHeading('Interrupts'),
    ManualText(
      'Switch **Interrupts** to **On** in the top bar (Extended only). The '
      'CPU gets the **I** flag, three instructions, and the interrupt '
      'sequence. Switched off, `EI`, `DI` and `RTI` are assembler errors. '
      'Switching restarts the program.',
    ),
    ManualTable(
      ['Instruction', 'Use'],
      [
        ['`EI`', 'I = 1: interrupts allowed.'],
        ['`DI`', 'I = 0: interrupts blocked; requests wait.'],
        [
          '`RTI`',
          'Return from a handler: the flags, then PC, back from the stack. '
              '7 cycles.',
        ],
      ],
    ),
    ManualList([
      'An interrupt is taken only **between two instructions**, and only '
          'when I = 1. I is 0 after Reset: no program is interrupted before '
          'its `EI`.',
      'The **interrupt sequence** (INT) replaces the next fetch. In 5 '
          'cycles it pushes PC, pushes the flags, sets I to 0 and jumps to '
          'the handler. It is not counted as an instruction.',
      'Two sources, each with its handler: the **timer** at 0x10, the '
          '**keypad** at 0x14. When both ask, the timer goes first. Place a '
          'handler with `.org 0x10`. With both handlers, the one at 0x10 '
          'starts with a `JMP`: only 4 bytes separate them.',
      'The keypad asks only after `OUT 5` with 1 (0 turns it off). Its '
          'request ends when `IN 5` reads the key.',
      'Interrupts do not nest: I stays 0 in the handler until `RTI` '
          'brings it back.',
    ]),
    ManualHeading('Saved as on the 6502'),
    ManualText(
      'GlassBox follows the convention of the **6502**, the CPU of the '
      'Apple II and the Commodore 64: on an interrupt, the hardware saves '
      'the program counter **and the flags**. PC goes on the stack first, '
      'then the flags byte; `RTI` takes them back in reverse order. The '
      'flags byte has C in bit 0, Z in bit 1 and I in bit 2, as on the '
      '6502. One difference: on GlassBox, I = 1 means interrupts are '
      '**allowed**; on the 6502 it means blocked.',
    ),
    ManualText(
      'Why the flags? An interrupt can come between a `CMP` and the `JZ` '
      'that reads its result. The handler changes Z with its own `ADI` or '
      '`CMP`; without the saved flags, the `JZ` would decide on the '
      'handler\'s result. A and B are not saved: a handler that uses them '
      'saves them first (`STA`, or `PUSH`) and restores them before `RTI`. '
      'The Z80 saves only PC and leaves the flags to the handler.',
    ),
    ManualCode(
      '; Every 40 cycles the timer calls\n'
      '; tick; the main loop counts on\n'
      'start:  LDA delay\n'
      '        STT           ; timer = 40\n'
      '        EI            ; I = 1\n'
      'main:   LDA work\n'
      '        ADI 1\n'
      '        STA work\n'
      '        JMP main\n'
      '        .org 0x10     ; timer handler\n'
      'tick:   STA saveA     ; save A\n'
      '        LDA ticks\n'
      '        ADI 1\n'
      '        STA ticks\n'
      '        OUT\n'
      '        LDA delay\n'
      '        STT           ; again in 40\n'
      '        LDA saveA     ; restore A\n'
      '        RTI           ; flags, then PC\n'
      'delay:  .db 40\n'
      'ticks:  .db 0\n'
      'work:   .db 0\n'
      'saveA:  .db 0',
    ),
    ManualText(
      'In Detailed view, the microcode shows the steps of INT and, with '
      'interrupts on, the rows T6 and T7 that `RTI` needs. The FLAGS box '
      'shows I and the interrupt state: no request, a request waiting for '
      'I = 1, the interrupt that comes next, or the INT step running.',
    ),
  ]),

  ManualChapter('Built-in programs', [
    ManualText(
      'Click **Built-in programs** in the Program panel. Opening one '
      'switches to its machine; then click **Assemble & load**. A suggested '
      'order:',
    ),
    ManualTable(
      ['Category', 'What to learn'],
      [
        ['Beginner', 'Fetch and execute, `OUT`, jumps.'],
        ['Arithmetic', 'Adding in binary, overflow and carry.'],
        ['Control Flow', 'Loops, conditions, labels.'],
        ['Patterns', 'Repetition and sequences.'],
        [
          'Extended CPU',
          'Immediates, strings, the stack, subroutines, shifts.',
        ],
        ['I/O devices', 'Driving the LCD, the LED matrix and the keypad.'],
        ['Algorithms', 'Binary to decimal, Caesar cipher, bubble sort.'],
        [
          'Games & projects',
          'A code lock, guess the number, and the Apollo 11 lunar landing.',
        ],
      ],
    ),
    ManualText(
      'Every program explains itself in its comments. Change a value, '
      'assemble again and see what happens: that is the best way to learn.',
    ),
  ]),

  ManualChapter('Glossary', [
    ManualTable(
      ['Word', 'Meaning'],
      [
        [
          'Bus',
          'The 8 shared wires that carry one byte from one part to another '
              'at each step.',
        ],
        ['Clock cycle', 'One step of the CPU: one row of the microcode.'],
        [
          'Fetch',
          'The first two cycles of every instruction: read it from RAM.',
        ],
        ['Opcode', 'The number that says which instruction it is.'],
        ['Operand', 'The address or value the instruction works on.'],
        ['Immediate', 'A value written in the instruction itself.'],
        ['Flag', 'A one-bit note about the last result: zero, carry.'],
        [
          'Microcode',
          'The control signals switched on at each cycle of an instruction.',
        ],
        [
          'Control signal',
          'A wire that tells one part what to do, e.g. `AI`: A reads the '
              'bus.',
        ],
        ['Stack', 'RAM used last-in first-out, for `PUSH`, `POP`, `CALL`.'],
        ['Port', 'A numbered connection to a device.'],
        [
          'Interrupt',
          'A request that makes the CPU run a handler between two '
              'instructions, then go back where it was.',
        ],
      ],
    ),
  ]),
];
