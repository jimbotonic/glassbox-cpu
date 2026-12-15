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
              'instruction and, in Extended, stack pointer on the left; A, '
              'B, ALU with its flags, I/O port (Extended) and output '
              'register on the right.',
        ],
        [
          'Display',
          'Under the left column: what the program shows with `OUT`. The '
              'red wire comes from the output register.',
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
          'Step back (◂)',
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
        ['`OUT port`  `IN port`', 'Devices (chapter 7).'],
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
      'There is no "store through B". To write to a computed address, the '
          'program can change the operand of its own `STA`: see the "Bubble '
          'sort" program.',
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
        ['3', 'LED matrix, row', 'Selects the row (0-7) for the next byte.'],
        [
          '4',
          'LED matrix, pixels',
          "The row's 8 LEDs, bit 7 on the left. The next row is selected "
              'after it.',
        ],
        [
          '5',
          'Keypad',
          'The ASCII code of the last key pressed, read once. 0 if no key is '
              'waiting.',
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
    ManualHeading('Real hardware'),
    ManualText(
      'The **Real hardware** button in the I/O devices panel mirrors the '
      'devices to an Arduino, ESP32, Raspberry Pi Pico or Raspberry Pi, over '
      'USB or Wi-Fi: the program drives a real LCD or LED matrix.',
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
      ],
    ),
  ]),
];
