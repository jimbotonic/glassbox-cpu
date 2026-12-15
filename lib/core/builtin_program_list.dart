import '../l10n/editor_strings.dart';
import 'cpu_mode.dart';

enum BuiltinProgramCategory {
  beginner,
  arithmetic,
  controlFlow,
  patterns,
  extended,
  devices,
  timer,
  algorithms,
  projects;

  /// Heading in the current language.
  String get label => tEditor.categoryName(this);
}

/// Identifies a built-in program; its name and description, in each
/// language, are in `lib/l10n/editor_strings.dart`.
enum BuiltinProgramId {
  counter,
  binaryBlinker,
  fibonacci,
  powersOf2,
  triangleNumbers,
  squareNumbers,
  multiplication,
  countdown,
  countdownLabels,
  evenNumbers,
  multiplesOf5,
  alternating,
  countdownImmediates,
  hello,
  stackReverse,
  multiply,
  bouncingBit,
  lcdHello,
  lcdCustomChar,
  ledSmiley,
  keypadEcho,
  overflow,
  binaryToDecimal,
  caesarCipher,
  bubbleSort,
  codeLock,
  guessNumber,
  lunarLanding,
  timerPolling,
  timerTicker,
  keypadInterrupt,
  reactionTester,
  stopwatch,
  twoTasks,
  snake,
  dsky,
  alarm1202,
}

class BuiltinProgram {
  final BuiltinProgramId id;
  final String code;
  final BuiltinProgramCategory category;

  /// Machine the program is written for; opening it switches to it.
  final CpuMode mode;

  /// Whether the program needs the Interrupts switch; opening it turns
  /// interrupts on.
  final bool interrupts;

  /// Clock speed in Hz the program is written for, or null for any:
  /// opening it sets the clock. Games and real-time programs need it, as
  /// their timer counts cycles.
  final double? speed;

  /// What keypad keys do, shown on them: `{'2': '↑'}`. Arrow labels also
  /// let the computer's arrow keys press those keys.
  final Map<String, String> keyHints;

  const BuiltinProgram({
    required this.id,
    required this.code,
    required this.category,
    this.mode = CpuMode.classic,
    this.interrupts = false,
    this.speed,
    this.keyHints = const {},
  });

  /// Name in the current language.
  String get name => tEditor.programName(id);

  /// Description in the current language.
  String get description => tEditor.programDescription(id);

  /// English name, the same in every language.
  String get englishName => englishEditorStrings.programName(id);
}

class BuiltinProgramList {
  static const List<BuiltinProgram> beginnerPrograms = [
    BuiltinProgram(
      id: BuiltinProgramId.counter,
      category: BuiltinProgramCategory.beginner,
      code: '''; CONCEPTS: loop, variable in RAM,
;   8-bit wrap-around
; SKILLS: read-modify-write with
;   LDA, ADD, STA; leave a loop
;   with JZ
; TRY: count by 3: when does it
;   stop now, and why?
;
LDI #0       ; Start at 0
STA 0xF      ; Store in RAM
LDI #1       ; Increment = 1
STA 0xE      ; Store increment
LDA 0xF      ; Load counter
OUT          ; Output
ADD 0xE      ; Add 1
STA 0xF      ; Store back
JZ 0xA       ; Jump to halt, if 0
JMP 0x4      ; Loop
HLT          ; Halt''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.binaryBlinker,
      category: BuiltinProgramCategory.beginner,
      code: '''; CONCEPTS: endless loop, output
; SKILLS: load a constant (LDI),
;   show it (OUT), jump back (JMP)
; TRY: blink 5 and 10 (0101 and
;   1010): watch the bits swap
;
LDI #0       ; Load 0
OUT          ; Output
LDI #1       ; Load 1
OUT          ; Output
JMP 0x0      ; Loop''',
    ),
  ];

  static const List<BuiltinProgram> arithmeticPrograms = [
    BuiltinProgram(
      id: BuiltinProgramId.fibonacci,
      category: BuiltinProgramCategory.arithmetic,
      code: '''; CONCEPTS: sequence, temporary
;   variable, overflow
; SKILLS: keep two numbers in RAM
;   and move them along with a
;   temp
; TRY: start with 0 and 2: what do
;   you notice?
;
LDI #0       ; a = 0
STA 0xE      ; Store a
LDI #1       ; b = 1
STA 0xF      ; Store b
LDA 0xE      ; Load a
OUT          ; Output
ADD 0xF      ; a + b
STA 0xD      ; Save temp
LDA 0xF      ; Load b
STA 0xE      ; a = b
LDA 0xD      ; Load temp
STA 0xF      ; b = temp
JMP 0x4      ; Loop''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.powersOf2,
      category: BuiltinProgramCategory.arithmetic,
      code: '''; CONCEPTS: doubling, binary place
;   values
; SKILLS: double a number by
;   adding it to itself; stop when
;   it wraps
; TRY: show the powers of 3. Why
;   does it never stop?
;
LDI #1       ; Start with 1
STA 0xF      ; Store
LDA 0xF      ; Load
OUT          ; Output
ADD 0xF      ; Double
STA 0xF      ; Store
JZ 0x8       ; Jump to halt, if 0
JMP 0x2      ; Loop
HLT          ; Halt''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.triangleNumbers,
      category: BuiltinProgramCategory.arithmetic,
      code: '''; CONCEPTS: running sum, two
;   variables
; SKILLS: add a growing n to a
;   total
; TRY: set the increment to 2:
;   which numbers appear?
;
LDI #1       ; Load 1
STA 0xD      ; Store inc
STA 0xF      ; n = 1 (A is 1)
LDI #0       ; sum = 0
STA 0xE      ; Store sum
LDA 0xE      ; Load sum
ADD 0xF      ; Add n
STA 0xE      ; Store sum
OUT          ; Output
LDA 0xF      ; Load n
ADD 0xD      ; n + 1
STA 0xF      ; Store n
JMP 0x5      ; Loop''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.squareNumbers,
      category: BuiltinProgramCategory.arithmetic,
      code: '''; CONCEPTS: squares are sums of
;   odd numbers: 1, 1+3, 1+3+5 ...
; SKILLS: grow a step by 2 and add
;   it up
; TRY: start the odd number at 3:
;   what comes out?
;
LDI #2       ; inc = 2
STA 0xD      ; Store at 0xD
LDI #1       ; odd = 1
STA 0xE      ; Store at 0xE
LDI #0       ; square = 0
ADD 0xE      ; Add odd
OUT          ; Output
STA 0xF      ; Store square
LDA 0xE      ; Load odd
ADD 0xD      ; Add 2
STA 0xE      ; Store odd
LDA 0xF      ; Load square
JMP 0x5      ; Loop to addr 5''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.multiplication,
      category: BuiltinProgramCategory.arithmetic,
      code: '''; CONCEPTS: multiplying is adding
;   again and again
; SKILLS: add the same address
;   several times
; TRY: compute 7 x 5
;
LDI #7       ; Load 7
STA 0xF      ; Store at 0xF
ADD 0xF      ; 7 + 7 = 14
ADD 0xF      ; 14 + 7 = 21
OUT          ; Output 21
HLT          ; Halt''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.overflow,
      category: BuiltinProgramCategory.arithmetic,
      code: '''; CONCEPTS: 8-bit limit, carry
;   flag
; SKILLS: read a wrapped result;
;   see ADD set the carry
; TRY: find two numbers whose sum
;   shows 0
;
; 200 + 100 = 300, but a byte
; only goes up to 255. The adder
; keeps the low 8 bits: 44. The
; 256 that does not fit sets the
; carry flag.
        LDA x         ; A = 200
        ; A = 44, carry set
        ADD y
        OUT           ; 44, not 300
        ; did a bit fall off?
        JC  over
        HLT
        ; yes: 1 for the lost 256
over:   LDI #1
        OUT
        HLT
x:      .db 200
y:      .db 100''',
    ),
  ];

  static const List<BuiltinProgram> controlFlowPrograms = [
    BuiltinProgram(
      id: BuiltinProgramId.countdown,
      category: BuiltinProgramCategory.controlFlow,
      code: '''; CONCEPTS: decrement, zero flag
; SKILLS: SUB, then JZ to leave
;   the loop
; TRY: count down by 2 from 11:
;   what goes wrong, and why?
;
LDI #10      ; Start at 10
STA 0xF      ; Store
LDI #1       ; dec = 1
STA 0xE      ; Store
LDA 0xF      ; Load
OUT          ; Output
SUB 0xE      ; Subtract 1
STA 0xF      ; Store
JZ 0xA       ; Jump to halt, if 0
JMP 0x4      ; Loop
HLT          ; Halt''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.countdownLabels,
      category: BuiltinProgramCategory.controlFlow,
      code: '''; CONCEPTS: labels, named
;   constants, data
; SKILLS: name addresses with
;   labels; .equ and .db
; TRY: count from 15 by changing
;   one line
;
; Labels replace raw addresses
.equ START 10 ; Named constant

loop:  LDA count   ; Load counter
       OUT         ; Show it
       SUB one     ; Subtract 1
       STA count   ; Store back
       JZ  done    ; Stop at 0
       JMP loop    ; Repeat
done:  HLT         ; Halt

count: .db START   ; Counter byte
one:   .db 1       ; Constant 1''',
    ),
  ];

  static const List<BuiltinProgram> patternsPrograms = [
    BuiltinProgram(
      id: BuiltinProgramId.evenNumbers,
      category: BuiltinProgramCategory.patterns,
      code: '''; CONCEPTS: arithmetic sequence
; SKILLS: change the step to
;   change the sequence
; TRY: show the odd numbers. Does
;   it still stop?
;
LDI #0       ; Start at 0
STA 0xF      ; Store
LDI #2       ; inc = 2
STA 0xE      ; Store
LDA 0xF      ; Load
OUT          ; Output
ADD 0xE      ; Add 2
STA 0xF      ; Store
JZ 0xA       ; Jump to halt, if 0
JMP 0x4      ; Loop
HLT          ; Halt''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.multiplesOf5,
      category: BuiltinProgramCategory.patterns,
      code: '''; CONCEPTS: carry flag as a stop
;   signal
; SKILLS: JC leaves the loop when
;   a sum passes 255
; TRY: multiples of 7: which is
;   the last one shown?
;
LDI #0       ; Start at 0
STA 0xF      ; Store
LDI #5       ; inc = 5
STA 0xE      ; Store
LDA 0xF      ; Load
OUT          ; Output
ADD 0xE      ; Add 5
STA 0xF      ; Store
JC 0xA       ; Halt on carry
JMP 0x4      ; Loop
HLT          ; Halt''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.alternating,
      category: BuiltinProgramCategory.patterns,
      code: '''; CONCEPTS: pattern, endless loop
; SKILLS: output values in turn
; TRY: cycle through three values
;
LDI #10      ; Load 10
OUT          ; Output
LDI #5       ; Load 5
OUT          ; Output
JMP 0x0      ; Loop''',
    ),
  ];

  static const List<BuiltinProgram> extendedPrograms = [
    BuiltinProgram(
      id: BuiltinProgramId.countdownImmediates,
      category: BuiltinProgramCategory.extended,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: two-byte instructions,
;   immediate values
; SKILLS: SBI and JNZ; the operand
;   byte after the opcode
; TRY: count down from 100 in
;   steps of 10
;
; Extended CPU: 8-bit immediates
; and two-byte instructions
        ; Opcode byte + value byte
        LDI 10        ; A = 10
loop:   OUT           ; Show A
        SBI 1         ; A-1, sets Z
        JNZ loop      ; Until A = 0
        HLT''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.hello,
      category: BuiltinProgramCategory.extended,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: strings in memory,
;   pointer, 0 as end marker
; SKILLS: indexed load LDA [B];
;   CMP to test; move a pointer
; TRY: write your own name
;
; Extended CPU: an indexed load
; walks a string
        ; B = next char's address
loop:   LDB ptr
        LDA [B]       ; A = RAM[B]
        ; End of string? (sets Z,
        ; A unchanged)
        CMP zero
        JZ  done
        OUT           ; Char code
        LDA ptr       ; ptr + 1
        ADI 1
        STA ptr
        JMP loop
done:   HLT

ptr:    .db msg       ; → string
zero:   .db 0
msg:    .db "HELLO", 0''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.stackReverse,
      category: BuiltinProgramCategory.extended,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: stack (last in, first
;   out), stack pointer
; SKILLS: PUSH and POP reverse a
;   sequence
; TRY: reverse five values
;
; Extended CPU: the stack grows
; down from 0xFF
        LDI 1
        ; RAM[SP] = A, SP = SP - 1
        PUSH
        LDI 2
        PUSH
        LDI 3
        PUSH
        ; SP = SP + 1, A = RAM[SP]
        POP
        OUT           ; 3
        POP
        OUT           ; 2
        POP
        OUT           ; 1
        HLT''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.multiply,
      category: BuiltinProgramCategory.extended,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: subroutine,
;   shift-and-add multiplication,
;   bit masks
; SKILLS: CALL and RET; SHL and
;   SHR; AND to test a bit
; TRY: compute 15 x 17. Why does
;   16 x 16 give 0?
;
; Extended CPU: a subroutine,
; shifts and masks
        ; Push return address, jump
        CALL multiply
        OUT           ; 143
        HLT

; result = x * y, one bit of y
; at a time
multiply:
        LDI 0
        STA result
next:   LDA y
        CMP zero      ; y = 0?
        JZ  finish
        AND one       ; Low bit of y
        JZ  shift
        ; Bit set: result += x
        LDA result
        ADD x
        STA result
shift:  LDA x         ; x = x * 2
        SHL
        STA x
        LDA y         ; y = y / 2
        SHR
        STA y
        JMP next
finish: LDA result
        RET           ; Pop, return

x:      .db 13
y:      .db 11
result: .db 0
zero:   .db 0
one:    .db 1''',
    ),

    BuiltinProgram(
      id: BuiltinProgramId.bouncingBit,
      category: BuiltinProgramCategory.extended,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: bit shifts, carry
; SKILLS: SHL and SHR; JNC to spot
;   the edge
; TRY: bounce two lit bits
;
; Extended CPU: shifts move a bit;
; the carry says when it fell off
start:  LDI 1
left:   OUT
        SHL           ; Bit 7 → C
        JNC left
        LDI 0x40
right:  OUT
        SHR           ; Bit 0 → C
        JNC right
        LDI 2
        JMP left''',
    ),
  ];

  /// Programs for the devices on the I/O ports (Extended CPU): text LCD
  /// on ports 1-2, LED matrix on 3-4, keypad on 5.
  static const List<BuiltinProgram> devicePrograms = [
    BuiltinProgram(
      id: BuiltinProgramId.lcdHello,
      category: BuiltinProgramCategory.devices,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: device on a port,
;   commands and data, start-up
; SKILLS: OUT to a port; set up an
;   HD44780 LCD
; TRY: write on line 2 too (cursor
;   0xC0)
;
; Text LCD: port 1 takes commands,
; port 2 characters
.equ LCD_CMD 1
.equ LCD_DATA 2
        ; function set: 8-bit bus,
        ; 2 lines
        LDI 0x38
        OUT LCD_CMD
        ; display on (starts off),
        ; no cursor
        LDI 0x0C
        OUT LCD_CMD
        ; clear, cursor to top left
        LDI 0x01
        OUT LCD_CMD
        ; B = next char's address
loop:   LDB ptr
        LDA [B]
        CMP zero      ; end?
        JZ  done
        CMP newline   ; line 2?
        JZ  line2
        ; show it; the cursor moves
        OUT LCD_DATA
next:   LDA ptr
        ADI 1
        STA ptr
        JMP loop
        ; DDRAM address 0x40: line 2
line2:  LDI 0xC0
        OUT LCD_CMD
        JMP next
done:   HLT

ptr:     .db msg
zero:    .db 0
newline: .db 10
msg:     .db "Hello, world!\\nGlassBox CPU", 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.lcdCustomChar,
      category: BuiltinProgramCategory.devices,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: bitmaps, character
;   generator memory
; SKILLS: draw 5 x 8 pixels row by
;   row, one byte each
; TRY: draw a heart, or an icon of
;   your own
;
; Custom LCD character: 8 rows
; of 5 pixels in CGRAM
.equ LCD_CMD 1
.equ LCD_DATA 2
        ; 8-bit bus, 2 lines
        LDI 0x38
        OUT LCD_CMD
        LDI 0x0C      ; display on
        OUT LCD_CMD
        LDI 0x01      ; clear
        OUT LCD_CMD
        ; CGRAM address 0: char 0,
        ; top row
        LDI 0x40
        OUT LCD_CMD
        ; the heart, a row per byte
glyph:  LDB gptr
        LDA [B]
        OUT LCD_DATA
        LDA gptr
        ADI 1
        STA gptr
        LDA count
        SBI 1
        ; STA keeps SBI's flags
        STA count
        JNZ glyph
        ; back to DDRAM: line 1,
        ; column 0
        LDI 0x80
        OUT LCD_CMD
text:   LDB tptr
        LDA [B]
        ; 0xFF ends the text;
        ; 0 is the heart
        CMP end
        JZ  done
        OUT LCD_DATA
        LDA tptr
        ADI 1
        STA tptr
        JMP text
done:   HLT

gptr:   .db heart
tptr:   .db msg
count:  .db 8
end:    .db 0xFF
heart:  .db 0, 10, 31, 31, 31, 14, 4, 0
msg:    .db "I ", 0, " CPU", 0xFF''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.ledSmiley,
      category: BuiltinProgramCategory.devices,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: pixels are bits,
;   tables
; SKILLS: write rows in binary
;   (0b...); walk a table with LDA
;   [B]
; TRY: draw a sad face, or your
;   initial
;
; LED matrix: port 3 selects a row,
; port 4 lights it
.equ ROW 3
.equ PIXELS 4
        LDI 0
        OUT ROW       ; top row
loop:   LDB ptr
        ; one row: bit 7 is the
        ; left column
        LDA [B]
        ; the matrix then moves to
        ; the next row
        OUT PIXELS
        LDA ptr
        ADI 1
        STA ptr
        LDA count
        SBI 1
        STA count
        JNZ loop
        HLT

ptr:    .db face
count:  .db 8
face:   .db 0b00111100, 0b01000010, 0b10100101, 0b10000001
        .db 0b10100101, 0b10011001, 0b01000010, 0b00111100''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.keypadEcho,
      speed: 200,
      category: BuiltinProgramCategory.devices,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: input, polling, ASCII
;   codes
; SKILLS: IN; CMP to test; send a
;   key to the LCD
; TRY: clear the screen when # is
;   pressed
;
; Keypad on port 5: IN gives the
; ASCII code of the oldest key not
; yet read, once, or 0 when no key
; is waiting.
.equ LCD_CMD 1
.equ LCD_DATA 2
.equ KEYPAD 5
        ; 8-bit bus, 2 lines
        LDI 0x38
        OUT LCD_CMD
        ; display on, cursor on
        LDI 0x0E
        OUT LCD_CMD
        LDI 0x01      ; clear
        OUT LCD_CMD
wait:   IN  KEYPAD    ; key or 0
        ; IN sets no flags, so
        ; compare to test
        CMP zero
        JZ  wait      ; none yet
        ; ASCII goes straight to
        ; the LCD
        OUT LCD_DATA
        OUT           ; and port 0
        JMP wait

zero:   .db 0''',
    ),
  ];

  /// The timer, polled with LDT, then driving interrupts (Extended).
  static const List<BuiltinProgram> timerPrograms = [
    BuiltinProgram(
      id: BuiltinProgramId.timerPolling,
      category: BuiltinProgramCategory.timer,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: hardware timer,
;   polling, busy waiting
; SKILLS: STT and LDT; a wait
;   loop; which loads set flags
; TRY: count to 10, twice as fast
;
; Count to 5, one step every
; 20 cycles, by polling the timer
loop:   LDI 20
        STT           ; timer = 20
wait:   LDT           ; A = timer
        CMP zero      ; LDT keeps the flags
        JNZ wait
        LDA n
        ADI 1
        STA n
        OUT
        CMP five
        JNZ loop
        HLT
n:      .db 0
zero:   .db 0
five:   .db 5''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.timerTicker,
      category: BuiltinProgramCategory.timer,
      mode: CpuMode.extended,
      interrupts: true,
      code: '''; CONCEPTS: interrupts, handler,
;   vector, saving state
; SKILLS: EI, .org, save and
;   restore A, RTI
; TRY: halve the delay: does work
;   count less?
;
; Every 40 cycles the timer calls
; tick; the main loop counts on
start:  LDA delay
        STT           ; timer = 40
        EI            ; I = 1
main:   LDA work
        ADI 1
        STA work
        JMP main
        .org 0x10     ; timer handler
tick:   STA saveA     ; save A
        LDA ticks
        ADI 1
        STA ticks
        OUT
        LDA delay
        STT           ; again in 40
        LDA saveA     ; restore A
        RTI           ; flags, then PC
delay:  .db 40
ticks:  .db 0
work:   .db 0
saveA:  .db 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.keypadInterrupt,
      speed: 200,
      category: BuiltinProgramCategory.timer,
      mode: CpuMode.extended,
      interrupts: true,
      code: '''; CONCEPTS: event-driven input,
;   per-device interrupt enable
; SKILLS: OUT 5 enables it; jump
;   over the vectors; IN ends the
;   request
; TRY: also show each key on the
;   display
;
; The main loop counts; a key
; press calls the handler at
; 0x14, which writes the key on
; the LCD
.equ LCD_CMD 1
.equ LCD_DATA 2
.equ KEYPAD 5
        JMP start     ; over the vectors
        .org 0x14     ; keypad handler
key:    STA saveA     ; save A
        IN  KEYPAD    ; ends the request
        OUT LCD_DATA
        LDA saveA     ; restore A
        RTI
start:  LDI 0x38      ; 8-bit bus, 2 lines
        OUT LCD_CMD
        LDI 0x0E      ; display on, cursor
        OUT LCD_CMD
        LDI 0x01      ; clear
        OUT LCD_CMD
        LDI 1         ; keypad interrupts
        OUT KEYPAD
        EI
main:   LDA work      ; busy with other
        ADI 1         ; work meanwhile
        STA work
        OUT
        JMP main
work:   .db 0
saveA:  .db 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.reactionTester,
      speed: 1000,
      category: BuiltinProgramCategory.timer,
      mode: CpuMode.extended,
      interrupts: true,
      code: '''; CONCEPTS: reaction time, a timer
;   interrupt as a clock
; SKILLS: count ticks in a
;   handler, poll keys, buzzer
; TRY: when the key comes, read
;   LDT too and show hundredths
;
; Run at 1 kHz: the timer then
; ticks every 1/10 s. Press a
; key, wait for GO and the beep,
; then press again, fast!
.equ LCD_CMD 1
.equ LCD_DATA 2
.equ KEYPAD 5
.equ BUZZER 6
        JMP start     ; over the vector
ticks:  .db 0
goal:   .db 0
ptr:    .db 0
zero:   .db 0
ten:    .db 10
mask:   .db 31
wait:   .db "WAIT...", 0
        .org 0x10     ; timer handler
tick:   PUSH          ; save A
        LDI 83        ; next tick in
        STT           ; 100 cycles
        LDA ticks
        ADI 1
        STA ticks
        POP           ; restore A
        RTI
start:  LDI 0x38      ; 2 lines
        OUT LCD_CMD
        LDI 0x0C      ; display on
        OUT LCD_CMD
        LDI ready
        CALL print
        ; Your key picks the wait:
        ; goal counts until it comes
seed:   LDA goal
        ADI 1
        STA goal
        IN  KEYPAD
        CMP zero
        JZ  seed
        LDI 0
        OUT BUZZER    ; silence
        LDI 0x01      ; clear
        OUT LCD_CMD
        LDI wait
        CALL print    ; before EI:
        LDA goal      ; print and the
        AND mask      ; handler both
        ADI 10        ; use B
        STA goal      ; 1 to 4 s
        LDI 0
        STA ticks
        LDI 83
        STT           ; start ticking
        EI
hold:   IN  KEYPAD    ; too soon?
        CMP zero
        JNZ soon
        LDA ticks
        CMP goal
        JNZ hold
        LDI 81        ; GO: beep (A5)
        OUT BUZZER
        LDI 0xC0      ; line 2
        OUT LCD_CMD
        LDI 'G'       ; not print: the
        OUT LCD_DATA  ; handler would
        LDI 'O'       ; change B in it
        OUT LCD_DATA
        LDI 0
        STA ticks     ; time from now
react:  IN  KEYPAD
        CMP zero
        JNZ done
        LDA ticks
        CMP ten       ; 1 s: asleep?
        JNZ react
done:   DI
        LDI 0
        OUT BUZZER
        STT           ; timer off
        LDA ticks
        CMP ten
        LDI zzz
        JNC say       ; 1 s or more
        LDI dot
        CALL print
        LDA ticks     ; tenths
        ADI '0'
        OUT LCD_DATA
        LDA ticks
        SBI 3         ; 0.3 s or more?
        LDI good      ; (LDI keeps
        JNC say       ; the flags)
        LDI fast
        JMP say
soon:   DI
        LDI 0
        STT
        LDI 40        ; low buzz
        OUT BUZZER
        LDI 0xC0
        OUT LCD_CMD
        LDI early
say:    CALL print
        JMP seed      ; key: again

; Writes the string at the
; address in A, up to its 0.
print:  STA ptr
ploop:  LDB ptr
        LDA [B]
        CMP zero      ; end?
        JZ  pend
        OUT LCD_DATA
        LDA ptr
        ADI 1
        STA ptr
        JMP ploop
pend:   RET

ready:  .db "PRESS A KEY", 0
dot:    .db " 0.", 0
early:  .db "TOO SOON", 0
fast:   .db " S FAST!", 0
good:   .db " S GOOD", 0
zzz:    .db " ZZZ", 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.stopwatch,
      speed: 1000,
      category: BuiltinProgramCategory.timer,
      mode: CpuMode.extended,
      interrupts: true,
      code: '''; CONCEPTS: real-time clock, the
;   handler as a background task
; SKILLS: count in ASCII digits,
;   carry from digit to digit,
;   DI/EI around a still copy
; TRY: after a minute, compare
;   with Elapsed in the top bar
;
; Run at 1 kHz: a tick is 0.1 s.
; A starts and stops, B shows a
; lap on line 2, C clears.
.equ LCD_CMD 1
.equ LCD_DATA 2
.equ KEYPAD 5
        JMP start     ; over the vector
run:    .db 0         ; 1: counting
zero:   .db 0
one:    .db 1
colon:  .db ':'       ; '9' + 1
six:    .db '6'       ; '5' + 1
time:   .db "00:00.0"
        .org 0x10     ; timer handler
tick:   PUSH          ; save A
        LDI 82        ; next tick in
        STT           ; 100 cycles
        LDA run
        CMP zero
        JZ  done      ; stopped
        LDA time+6    ; tenths
        ADI 1
        STA time+6
        CMP colon     ; past 9?
        JNZ done
        LDI '0'       ; 9 -> 0, carry
        STA time+6
        LDA time+4    ; seconds
        ADI 1
        STA time+4
        CMP colon
        JNZ done
        LDI '0'
        STA time+4
        LDA time+3    ; tens of s
        ADI 1
        STA time+3
        CMP six       ; past 5?
        JNZ done
        LDI '0'
        STA time+3
        LDA time+1    ; minutes
        ADI 1
        STA time+1
        CMP colon
        JNZ done
        LDI '0'
        STA time+1
        LDA time      ; tens of min
        ADI 1
        STA time
        CMP six
        JNZ done
        LDI '0'       ; 59:59.9 -> 0
        STA time
done:   POP           ; restore A
        RTI

start:  LDI 0x38      ; 2 lines
        OUT LCD_CMD
        LDI 0x0C      ; display on
        OUT LCD_CMD
        LDI 82
        STT           ; the clock runs
        EI
loop:   LDI 0x84      ; line 1, col 4
        CALL show
        IN  KEYPAD
        SBI 'A'
        JZ  go
        SBI 1         ; 'B'?
        JZ  lap
        SBI 1         ; 'C'?
        JNZ loop
        LDI 0         ; C: stop and
        STA run       ; clear
        LDI '0'
        STA time
        STA time+1
        STA time+3
        STA time+4
        STA time+6
        LDI 0x01      ; clear the LCD
        OUT LCD_CMD
        JMP loop
go:     LDA run       ; A: 0 <-> 1
        XOR one
        STA run
        JMP loop
lap:    DI            ; no tick while
        LDI 0xC4      ; copying: the
        CALL show     ; lap stays whole
        EI
        JMP loop

; Writes the time where the LCD
; command in A puts the cursor.
; No B: the handler changes B.
show:   OUT LCD_CMD
        LDA time
        OUT LCD_DATA
        LDA time+1
        OUT LCD_DATA
        LDA time+2
        OUT LCD_DATA
        LDA time+3
        OUT LCD_DATA
        LDA time+4
        OUT LCD_DATA
        LDA time+5
        OUT LCD_DATA
        LDA time+6
        OUT LCD_DATA
        RET''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.twoTasks,
      category: BuiltinProgramCategory.timer,
      mode: CpuMode.extended,
      interrupts: true,
      code: '''; CONCEPTS: multitasking, context
;   switch, time slices
; SKILLS: swap PC, flags and A in
;   a timer handler; RTI into the
;   other task
; TRY: give task 1 twice the time
;   of task 2
;
; Two endless loops share one CPU.
; Every 200 cycles the timer stops
; the running task, keeps its
; context (PC, flags, A) and
; starts the other one where it
; stopped. Neither task knows!
; They must not CALL or PUSH: they
; share one stack. B is not kept:
; only A, PC and the flags.
.equ ROW 3
.equ DATA 4
        JMP start     ; over the vector
nowA:   .db 0         ; the task just
nowF:   .db 0         ; stopped
nowP:   .db 0
saveA:  .db 0         ; the task
saveF:  .db 4         ; waiting: I = 1
saveP:  .db task2     ; starts here
        .org 0x10     ; timer handler
tick:   STA nowA      ; INT pushed PC,
        POP           ; then flags:
        STA nowF      ; take them off
        POP
        STA nowP
        LDA saveP     ; put the other
        PUSH          ; task's PC and
        LDA saveF     ; flags instead
        PUSH
        LDA nowP      ; and keep this
        STA saveP     ; one's for next
        LDA nowF      ; time
        STA saveF
        LDA saveA     ; swap A too
        PUSH
        LDA nowA
        STA saveA
        LDI 190       ; next slice
        STT
        POP           ; the other's A
        RTI           ; ... and go!

; Task 1: counts on the display.
start:  LDI 190
        STT
        EI
task1:  LDA n
        ADI 1
        STA n
        OUT
        LDI 0         ; then a pause:
wait1:  ADI 1         ; count to 30
        CMP thirty
        JNZ wait1
        JMP task1

; Task 2: a dot runs to and fro on
; the matrix's middle row.
task2:  LDI 3
        OUT ROW
        LDA dot
        OUT DATA
        AND ends      ; at an end?
        JZ  move
        LDA dir       ; turn round
        XOR one
        STA dir
move:   LDA dir
        CMP one
        LDA dot
        JZ  goR
        SHL           ; one left
        JMP keep
goR:    SHR           ; one right
keep:   STA dot
        LDI 0         ; then a pause
wait2:  ADI 1
        CMP thirty
        JNZ wait2
        JMP task2

n:      .db 0
dot:    .db 128
dir:    .db 0         ; 1: rightwards
one:    .db 1
ends:   .db 0b10000001
thirty: .db 30''',
    ),
  ];

  /// Classic algorithms on the Extended CPU, shown on the LCD or matrix.
  static const List<BuiltinProgram> algorithmPrograms = [
    BuiltinProgram(
      id: BuiltinProgramId.binaryToDecimal,
      category: BuiltinProgramCategory.algorithms,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: binary and decimal,
;   digits as ASCII, division by
;   subtraction
; SKILLS: subtract 100s, then 10s;
;   add 48 to make a digit
; TRY: leave out the leading zeros
;
; A register holds bits, not
; digits: to print 173, the
; program must make the characters
; "1", "7" and "3" itself.
.equ LCD_CMD 1
.equ LCD_DATA 2
        LDI 0x38      ; 2 lines
        OUT LCD_CMD
        LDI 0x0C      ; display on
        OUT LCD_CMD
        LDI 0x01      ; clear
        OUT LCD_CMD
        LDA value
        STA bits
        ; line 1: bits, bit 7 first
bit:    LDA bits
        ; the top bit falls into C
        SHL
        STA bits      ; keeps flags
        JC  one
        LDI '0'
        JMP show
one:    LDI '1'
show:   OUT LCD_DATA
        LDA count
        SBI 1
        STA count
        JNZ bit
        ; line 2: the decimal digits
        LDI 0xC0
        OUT LCD_CMD
        LDA value
        CALL print3
        ; the display shows it too
        LDA value
        OUT
        HLT

; Writes A (0-255) as 3 digits:
; how many 100s fit, how many 10s,
; then what is left.
print3: STA n
        LDI 100
        STA div
        CALL digit
        LDI 10
        STA div
        CALL digit
        LDA n         ; units
        ADI '0'
        OUT LCD_DATA
        RET
        ; count in ASCII from '0'
digit:  LDI '0'
        STA ch
dloop:  LDA n
        ; C: n < div, no more fit
        CMP div
        JC  dout
        SUB div
        STA n
        LDA ch
        ADI 1
        STA ch
        JMP dloop
dout:   LDA ch
        OUT LCD_DATA
        RET

; try 0, 255 or 0b11110000
value:  .db 173
bits:   .db 0
count:  .db 8
n:      .db 0
div:    .db 0
ch:     .db 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.caesarCipher,
      category: BuiltinProgramCategory.algorithms,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: letters are numbers,
;   wrapping round, cryptography
; SKILLS: shift a letter; wrap
;   past Z; loop over a string
; TRY: decode a message with key
;   23
;
; Caesar's cipher: each letter
; moves "key" places on, and Z
; wraps round to A. Letters are
; numbers (A = 65), so encrypting
; is an addition. The loop runs
; twice: key 0 for the message on
; line 1, then key2 for line 2.
.equ LCD_CMD 1
.equ LCD_DATA 2
        LDI 0x38      ; 2 lines
        OUT LCD_CMD
        LDI 0x0C      ; display on
        OUT LCD_CMD
        LDI 0x01      ; clear
        OUT LCD_CMD
        LDI 0
        STA key
again:  LDI msg
        STA ptr
loop:   LDB ptr
        LDA [B]
        CMP zero      ; end?
        JZ  eol
        ; C: below 'A', not a letter
        CMP capA
        JC  put
        ; no C: past 'Z', no letter
        CMP afterZ
        JNC put
        ADD key       ; shift it
        ; still a letter?
        CMP afterZ
        JC  put
        ; past Z: wrap round to A
        SBI 26
put:    OUT LCD_DATA
        LDA ptr
        ADI 1
        STA ptr
        JMP loop
eol:    LDA key
        CMP zero
        ; line 2 written too: stop
        JNZ done
        ; line 2, with the real key
        LDI 0xC0
        OUT LCD_CMD
        LDA key2
        STA key
        JMP again
done:   HLT

; 1-25; 23 undoes a shift of 3
key2:   .db 3
key:    .db 0
ptr:    .db 0
zero:   .db 0
capA:   .db 'A'
afterZ: .db 91        ; 'Z' + 1
msg:    .db "VENI VIDI VICI", 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.bubbleSort,
      category: BuiltinProgramCategory.algorithms,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: sorting,
;   self-modifying code, code and
;   data share RAM
; SKILLS: nested loops; swap
;   neighbours; patch the operand
;   of an STA
; TRY: sort from largest to
;   smallest, then swap with
;   STA [B] instead
;
.equ ROW 3
.equ PIXELS 4
; Bubble sort: swap neighbours
; that are out of order; repeat
; until a pass swaps nothing.
; LDA [B] reads list[i]. To write
; it, this program does not use
; STA [B]: code and data share the
; same RAM, so it writes the
; address into its own STA. Watch
; st1 and st2 change in the RAM
; panel.
        CALL draw
pass:   LDI 0
        STA swapped
        LDI list
        STA p         ; p: list[i]
        LDI 7         ; 7 pairs
        STA left
pair:   LDA p
        ADI 1
        STA q         ; q: list[i+1]
        LDB p
        LDA [B]
        STA x
        LDB q
        LDA [B]
        STA y
        ; C: y < x, out of order
        CMP x
        JNC next
        ; patch the two STAs below
        LDA p
        STA st1+1
        LDA q
        STA st2+1
        LDA y
st1:    STA 0         ; list[i] = y
        LDA x
        ; list[i+1] = x
st2:    STA 0
        LDI 1
        STA swapped
        CALL draw
next:   LDA q
        STA p
        LDA left
        SBI 1
        STA left
        JNZ pair
        ; sorted once a pass swaps
        ; nothing
        LDA swapped
        CMP zero
        JNZ pass
        HLT

; Draws list[i] as a bar of that
; many LEDs on row i.
draw:   LDI 0
        OUT ROW
        LDI list
        STA dp
        LDI 8
        STA rows
dnext:  LDB dp
        LDA [B]       ; 1-8
        ; index the bar shapes
        ADI bars
        STA t
        LDB t
        LDA [B]
        ; then the next row
        OUT PIXELS
        LDA dp
        ADI 1
        STA dp
        LDA rows
        SBI 1
        STA rows
        JNZ dnext
        RET

list:   .db 5, 2, 8, 1, 7, 3, 6, 4
bars:   .db 0, 0x80, 0xC0, 0xE0, 0xF0, 0xF8, 0xFC, 0xFE, 0xFF
p:      .db 0
q:      .db 0
x:      .db 0
y:      .db 0
left:   .db 0
swapped: .db 0
dp:     .db 0
rows:   .db 0
t:      .db 0
zero:   .db 0''',
    ),
  ];

  /// Larger programs that combine the devices: keypad, LCD, matrix.
  static const List<BuiltinProgram> projectPrograms = [
    BuiltinProgram(
      id: BuiltinProgramId.codeLock,
      speed: 200,
      category: BuiltinProgramCategory.projects,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: security, state,
;   information leaks
; SKILLS: read four keys; compare
;   to a secret; hide the input
; TRY: change the code, and lock
;   after three tries
;
; A door lock. After a wrong digit
; it reads all four anyway, then
; only says WRONG CODE: a burglar
; never learns which digit was
; wrong, so needs up to 10000
; tries, not 40. Stars hide the
; digits from onlookers.
.equ LCD_CMD 1
.equ LCD_DATA 2
.equ KEYPAD 5
        LDI 0x38      ; 2 lines
        OUT LCD_CMD
        LDI 0x0C      ; display on
        OUT LCD_CMD
start:  LDI 0x01      ; clear
        OUT LCD_CMD
        LDI prompt
        CALL print
        ; p: the digit expected next
        LDI secret
        STA p
        LDI 4
        STA left
        LDI 0
        STA wrong
key:    IN  KEYPAD
        CMP zero
        JZ  key       ; no key yet
        STA k
        LDB p
        LDA [B]       ; expected
        CMP k
        JZ  same
        ; note it, but carry on
        LDI 1
        STA wrong
        ; never show the digit
same:   LDI '*'
        OUT LCD_DATA
        LDA p
        ADI 1
        STA p
        LDA left
        SBI 1
        STA left
        JNZ key
        ; the verdict, on line 2
        LDI 0xC0
        OUT LCD_CMD
        LDA wrong
        CMP zero
        JNZ denied
        LDI opened
        JMP say
denied: LDI refused
say:    CALL print
        ; any key: try again
wait:   IN  KEYPAD
        CMP zero
        JZ  wait
        JMP start

; Writes the string at the
; address in A, up to its 0.
print:  STA ptr
ploop:  LDB ptr
        LDA [B]
        CMP zero      ; end?
        JZ  pend
        OUT LCD_DATA
        LDA ptr
        ADI 1
        STA ptr
        JMP ploop
pend:   RET

; change the code here
secret: .db "1969"
prompt: .db "CODE: ", 0
opened: .db "OPEN", 0
refused: .db "WRONG CODE", 0
p:      .db 0
left:   .db 0
wrong:  .db 0
k:      .db 0
ptr:    .db 0
zero:   .db 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.guessNumber,
      speed: 200,
      category: BuiltinProgramCategory.projects,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: randomness from
;   timing, binary search
; SKILLS: count until a key;
;   compare and say HIGHER or
;   LOWER
; TRY: count 1-63: how many
;   guesses are enough now?
;
; A CPU has no dice. While PRESS
; A KEY shows, it counts 1, 2 ...
; 99 over and over, very fast,
; and stops when you press: your
; reaction time picks the number.
; Try 50, then 25 or 75 ...: each
; guess halves the range, so 7
; guesses always do (2^7 = 128).
; That is binary search.
.equ LCD_CMD 1
.equ LCD_DATA 2
.equ KEYPAD 5
        LDI 0x38      ; 2 lines
        OUT LCD_CMD
        LDI 0x0C      ; display on
        OUT LCD_CMD
        LDI 0x01      ; clear
        OUT LCD_CMD
        LDI press
        CALL print
        ; secret: 1, 2 ... 99, 1 ...
seed:   LDA secret
        ADI 1
        STA secret
        CMP hundred
        JNZ poll
        LDI 1
        STA secret
poll:   IN  KEYPAD
        CMP zero
        ; no key yet: keep counting
        JZ  seed
        LDI 0x01      ; clear
        OUT LCD_CMD
        LDI ask
        CALL print
        ; cursor: line 1, column 12
guess:  LDI 0x8C
        OUT LCD_CMD
        CALL getdig   ; tens: t
        SHL           ; 2t
        STA g
        SHL
        SHL           ; 8t
        ADD g         ; 10t
        STA g
        CALL getdig   ; units
        ADD g
        STA g         ; the guess
        ; the answer, on line 2
        LDI 0xC0
        OUT LCD_CMD
        LDA g
        CMP secret
        JZ  found
        ; C: guess < secret
        JC  higher
        LDI lower
        JMP say
higher: LDI up
say:    CALL print
        JMP guess
found:  LDI win
        CALL print
        HLT

; Waits for a digit key, shows it
; and returns 0-9 in A. SBI '0'
; turns '0'-'9' into 0-9. No key
; (0) or any other key gives 10 or
; more, as bytes wrap round: one
; CMP rejects them all.
getdig: IN  KEYPAD
        SBI '0'
        CMP ten
        JNC getdig
        STA dg
        ADI '0'
        OUT LCD_DATA
        LDA dg
        RET

; Writes the string at the
; address in A, up to its 0.
print:  STA ptr
ploop:  LDB ptr
        LDA [B]
        CMP zero      ; end?
        JZ  pend
        OUT LCD_DATA
        LDA ptr
        ADI 1
        STA ptr
        JMP ploop
pend:   RET

press:  .db "PRESS A KEY", 0
ask:    .db "GUESS 1-99: ", 0
up:     .db "HIGHER", 0
lower:  .db "LOWER ", 0
win:    .db "FOUND IT!", 0
secret: .db 0
hundred: .db 100
ten:    .db 10
g:      .db 0
dg:     .db 0
ptr:    .db 0
zero:   .db 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.lunarLanding,
      speed: 200,
      category: BuiltinProgramCategory.projects,
      mode: CpuMode.extended,
      code: '''; CONCEPTS: simulation (speed,
;   gravity), game loop, Apollo 11
; SKILLS: update the state each
;   turn; stop at 0; test win and
;   lose
; TRY: land with the most fuel
;   left
;
; 20 July 1969: the Eagle descends
; to the Moon. Line 1: H (height),
; V (falling speed), F (fuel).
; Each turn, press a burn 0-9:
;   speed = speed + 2 - burn
;   (never below 0: you hover)
;   height = height - speed
; Land at speed 4 or less. Fuel 40
; is enough if you wait before
; braking. The Apollo computer ran
; its landing loop every 2 s.
.equ LCD_CMD 1
.equ LCD_DATA 2
.equ KEYPAD 5
.equ GRAVITY 2
        LDI 0x38      ; 2 lines
        OUT LCD_CMD
        LDI 0x0C      ; display on
        OUT LCD_CMD
turn:   LDI 0x01      ; clear
        OUT LCD_CMD
        ; line 1: H120 V010 F040
        LDI 'H'
        OUT LCD_DATA
        LDA alt
        CALL print3
        LDI 0x20      ; a space
        OUT LCD_DATA
        LDI 'V'
        OUT LCD_DATA
        LDA vel
        CALL print3
        LDI 0x20      ; a space
        OUT LCD_DATA
        LDI 'F'
        OUT LCD_DATA
        LDA fuel
        CALL print3
        LDI 0xC0      ; line 2
        OUT LCD_CMD
        LDI ask
        CALL print
        ; burn = key - '0'. No key,
        ; or not a digit: ask again
key:    IN  KEYPAD
        SBI '0'
        CMP ten
        JNC key
        STA burn
        CMP fuel      ; C: burn<fuel
        JC  fuelok
        ; no more than what is left
        LDA fuel
        STA burn
fuelok: LDA fuel
        SUB burn
        STA fuel
        ; speed + gravity - burn
        LDA vel
        ADI GRAVITY
        SUB burn
        JNC fly
        ; braked too hard: hover
        LDI 0
fly:    STA vel
        LDA alt
        SUB vel       ; height
        STA alt
        JC  down      ; below 0
        JZ  down      ; or 0
        JMP turn
down:   LDI 0xC0
        OUT LCD_CMD
        LDA vel
        CMP safe      ; C: speed<5
        JC  landed
        LDI crash
        CALL print
        LDA vel
        CALL print3
        HLT
landed: LDI eagle
        CALL print
        HLT

; Writes the string at the
; address in A, up to its 0.
print:  STA ptr
ploop:  LDB ptr
        LDA [B]
        CMP zero      ; end?
        JZ  pend
        OUT LCD_DATA
        LDA ptr
        ADI 1
        STA ptr
        JMP ploop
pend:   RET

; Writes A (0-255) as 3 digits:
; how many 100s fit, how many 10s,
; then what is left.
print3: STA n
        LDI 100
        STA div
        CALL digit
        LDI 10
        STA div
        CALL digit
        LDA n         ; units
        ADI '0'
        OUT LCD_DATA
        RET
        ; count in ASCII from '0'
digit:  LDI '0'
        STA ch
dloop:  LDA n
        ; C: n < div, no more fit
        CMP div
        JC  dout
        SUB div
        STA n
        LDA ch
        ADI 1
        STA ch
        JMP dloop
dout:   LDA ch
        OUT LCD_DATA
        RET

ask:    .db "BURN 0-9?", 0
eagle:  .db "EAGLE HAS LANDED", 0
crash:  .db "CRASH! SPEED ", 0
alt:    .db 120
vel:    .db 10
fuel:   .db 40
burn:   .db 0
safe:   .db 5
ten:    .db 10
n:      .db 0
div:    .db 0
ch:     .db 0
ptr:    .db 0
zero:   .db 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.snake,
      speed: 1000,
      keyHints: {'2': '↑', '4': '←', '6': '→', '8': '↓'},
      category: BuiltinProgramCategory.projects,
      mode: CpuMode.extended,
      interrupts: true,
      code: '''; CONCEPTS: game loop, a queue,
;   video memory, a beat from the
;   timer
; SKILLS: ring buffer, bit masks,
;   read the LED matrix back (IN)
; TRY: keep the snake on its row
;   when it leaves by a side
;
; Run at 1 kHz. Keys 2 4 6 8 go
; up, left, right, down. Eat the
; dots, don't bite yourself!
; Score on the display.
;
; The 16x16 matrix is 32 bytes of
; video memory: cell row*16+col is
; in byte cell/8 (port ADDR), at
; bit 7-col%8 (port PIXELS).
.equ ADDR 7
.equ PIXELS 8
.equ KEYPAD 5
.equ BUZZER 6
        JMP start     ; over the vector
beat:   .db 0         ; 1: time to move
pos:    .db 119       ; head: row*16+col
d:      .db 1         ; step: +-1, +-16
food:   .db 0
rnd:    .db 0
qh:     .db 0         ; queue: head in
qt:     .db 0         ; tail out
tp:     .db 0
m:      .db 0         ; column's bit
score:  .db 0
seven:  .db 7
mq:     .db 31        ; queue size - 1
        .org 0x10     ; timer handler
tick:   PUSH          ; just note it:
        LDI 1         ; the main loop
        STA beat      ; does the work
        LDI 0         ; stop: it would
        STT           ; ask again
        POP
        RTI

start:  CALL grow     ; draw the head
        CALL place    ; and a dot
        EI            ; (again after a
                      ; dot: no harm)
rest:   LDI 100       ; pause, then
        STT           ; the next beat
wait:   LDA rnd       ; stir the dice
        ADI 1
        STA rnd
        IN  KEYPAD    ; '2'-'8' -> 0-6
        SBI '2'
        CMP seven
        JNC nokey
        SHR           ; 0-3 in dirs;
        JC  nokey     ; odd: no key
        ADI dirs
        CALL at
        STA d
nokey:  LDA beat      ; 0: borrow,
        SBI 1         ; keep waiting
        JC  wait
        STA beat      ; 1 -> 0
        OUT BUZZER    ; beep over
        LDA pos       ; one step: the
        ADD d         ; 8-bit sum wraps
        STA pos       ; round the board
        CMP food
        JZ  eat
        ; not eating: tail out
        LDA qt
        ADI q
        CALL at       ; tail's cell
        CALL pix
        XOR m         ; light off
        OUT PIXELS
        LDA qt
        ADI 1
        AND mq
        STA qt
        LDA pos       ; head on me?
        CALL pix
        AND m
        JNZ crash
        CALL grow
        JMP rest
eat:    LDA score
        ADI 1
        STA score
        OUT           ; on the display
        LDI 84        ; beep (C6)
        OUT BUZZER
        JMP start     ; grow, a new dot
crash:  LDI 36        ; low C: lost
        JMP end
won:    LDI 96        ; high C: won
end:    OUT BUZZER
        HLT

; Lights the head and queues it.
grow:   LDA pos
        CALL pix
        CALL lit
        LDA qh
        ADI q
        CALL at       ; B: its slot
        LDA pos
        STA [B]
        LDA qh
        ADI 1
        AND mq
        STA qh
        CMP qt        ; 32 long: won
        JZ  won
        RET

; A new dot on a dark cell.
place:  LDA rnd
again:  STA food
        CALL pix
        AND m
        JZ  pfree
        LDA food      ; lit: next try
        ADI 5
        JMP again
pfree:  IN  PIXELS
; Lights bit m in byte A, written
; back to the byte pix selected.
lit:    OR  m
        OUT PIXELS
        RET

; Cell A (row*16+col): selects its
; byte, m = its column's bit, A =
; the byte's bits now.
pix:    PUSH
        SHR
        SHR
        SHR
        OUT ADDR
        POP
        AND seven
        ADI bits
        CALL at
        STA m
        IN  PIXELS
        RET

; A = the byte at address A; B
; keeps the address, for STA [B].
at:     STA tp
        LDB tp
        LDA [B]
        RET

bits:   .db 128, 64, 32, 16, 8, 4, 2, 1
dirs:   .db 240, 255, 1, 16 ; 2 4 6 8
q:      .db 0, 0, 0, 0, 0, 0, 0, 0
        .db 0, 0, 0, 0, 0, 0, 0, 0
        .db 0, 0, 0, 0, 0, 0, 0, 0
        .db 0, 0, 0, 0, 0, 0, 0, 0''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.dsky,
      speed: 1000,
      category: BuiltinProgramCategory.projects,
      mode: CpuMode.extended,
      interrupts: true,
      code: '''; CONCEPTS: Apollo's DSKY: VERB
;   (what to do) + NOUN (on what)
; SKILLS: decode keys, a pointer,
;   carry digit by digit, DI/EI
; TRY: add V37: the noun becomes
;   the program (P63, P64 ...)
;
; Run at 1 kHz. Press the DSKY's
; keys, or click it and type.
; VERB 16 NOUN 36 ENTR: mission
;   clock in R3, in 1/100 s
; V35 ENTR: lamp test
; Anything else: OPR ERR
; RSET: lamps off, clear
.equ CELL 9
.equ DATA 10
.equ LAMPS 11
.equ KEYS 12
.equ MODE 12
        JMP start     ; over the vector
next:   .db cmd+2     ; where digits go
mon:    .db 0         ; 1: show clock
ptr:    .db 0
key:    .db 0
p:      .db 0
ten:    .db 10
colon:  .db ':'       ; '9' + 1
cmd:    .db "00    ", 0  ; PROG VERB NOUN
        .org 0x10     ; timer handler
tick:   PUSH          ; the clock, a
        LDI 82        ; tick each 0.1 s
        STT
        LDI clock+4   ; tenths
up:     STA p         ; this digit + 1
        LDB p
        LDA [B]
        ADI 1         ; ADI and CMP
        CMP colon     ; load B: past 9?
        JNZ store
        LDI '0'       ; 0, and carry
store:  LDB p         ; B again
        STA [B]
        JNZ done
        LDA p         ; carry to the
        SBI 1         ; left
        JMP up
done:   POP
        RTI

start:  LDI 82
        STT
show:   LDI 0         ; PROG, VERB and
        OUT CELL     ; NOUN: digits 0-5
        LDI cmd
        CALL print
loop:   EI
        LDA mon       ; monitoring?
        ADI 0
        JZ  poll
        LDI 18        ; R3: digits 18-23
        OUT CELL
        LDI clock
        CALL print
poll:   IN  KEYS      ; no key (0)
        STA key       ; matches none
        SBI '0'       ; a digit?
        CMP ten
        JC  digit
        SBI 0x15      ; 'E' - '0'
        JZ  enter
        SBI 9         ; 'N' - 'E'
        JZ  noun
        SBI 4         ; 'R' - 'N'
        JZ  rset
        SBI 4         ; 'V' - 'R'
        JNZ loop
        LDI cmd+2     ; VERB: digits to
        JMP setn      ; the verb
noun:   LDI cmd+4
setn:   STA next
        JMP loop
        ; digits fill from the left,
        ; as on the real DSKY
digit:  DI            ; the handler
        LDB next      ; changes B
        LDA [B]
        ADI 0         ; cmd's 0: full
        JZ  loop
        LDB next      ; ADI changed B
        LDA key
        STA [B]
        LDA next      ; show just this
        SBI cmd       ; digit: its cell
        OUT CELL      ; is next - cmd
        LDA key
        OUT DATA
        LDA next
        ADI 1
        STA next
        JMP loop
rset:   LDI 0         ; lamps and clock
        STA mon       ; off
        OUT LAMPS
        LDI 0x80      ; blank all digits
        OUT MODE
        JMP show

enter:  LDA cmd+2
        SBI '3'       ; V3_?
        JNZ v1
        LDA cmd+3
        SBI '5'       ; V35
        JNZ err
        LDI 0xFF      ; lamp test:
        OUT LAMPS     ; every lamp on
        LDI 0x83      ; blank, digit 0,
        OUT MODE      ; COMP ACTY, flash
eight:  LDI '8'       ; 24 eights, until
        OUT DATA      ; the digit
        IN  CELL      ; pointer wraps
        ADI 0         ; back to 0
        JNZ eight
        JMP loop
v1:     LDA cmd+2
        SBI '1'       ; V1_?
        JNZ err
        LDA cmd+3
        SBI '6'       ; V16?
        JNZ err
        LDA cmd+4
        SBI '3'       ; N3_?
        JNZ err
        LDA cmd+5
        SBI '6'       ; N36?
        JNZ err
        LDI 1         ; monitor the
        STA mon       ; clock
        JMP loop
err:    LDI 8         ; OPR ERR
        OUT LAMPS
        JMP loop

; Writes the string at the
; address in A, up to its 0, to
; the digits from the one chosen.
print:  STA ptr
ploop:  DI            ; no tick between
        LDB ptr       ; LDB and LDA [B]
        LDA [B]
        EI
        ADI 0         ; end?
        JZ  pend
        OUT DATA
        LDA ptr
        ADI 1
        STA ptr
        JMP ploop
pend:   RET

clock:  .db "+00000", 0  ; R3''',
    ),
    BuiltinProgram(
      id: BuiltinProgramId.alarm1202,
      speed: 1000,
      category: BuiltinProgramCategory.projects,
      mode: CpuMode.extended,
      interrupts: true,
      code: '''; CONCEPTS: overload, a job queue,
;   restart, Apollo 11's 1202
; SKILLS: shared data between
;   handler and loop, DI/EI around
;   read-modify-write
; TRY: what if the restart kept
;   the queued jobs?
;
; Run at 1 kHz. The timer is the
; radar asking for work; each job
; takes a core set (top row of the
; matrix, 7 at most) and lights
; COMP ACTY while it runs. DSKY key
; 1 sets the radar switch wrong,
; as on Apollo 11: work comes
; faster than it can be done. No
; core set left: alarm 1202 (PROG
; lamp, V05 N09 flashing), restart,
; drop the jobs, and the landing
; goes on. Key 0: switch right.
.equ ROW 3
.equ DATA 4
.equ BUZZER 6
.equ CELL 9
.equ DIGITS 10
.equ LAMPS 11
.equ KEYS 12
.equ MODE 12
        JMP start     ; over the vector
per:    .db 230       ; radar: cycles
bar:    .db 0         ; core sets used
alarm:  .db 0         ; 1: none left
count:  .db '0'       ; alarms so far
alt:    .db 100       ; altitude
ptr:    .db 0
flash:  .db 0         ; 2: VERB NOUN
full:   .db 0b11111110
top:    .db 0b10000000
len:    .db 3         ; a job: 3 loops
        .org 0x10     ; timer handler
tick:   PUSH          ; the radar wants
        LDA per       ; a job done
        STT
        LDA bar
        CMP full      ; all 7 taken?
        JZ  over
        SHR           ; take one more
        OR  top
        STA bar
        POP
        RTI
over:   LDI 1         ; 1202: no core
        STA alarm     ; set left
        POP
        RTI

start:  LDI 0         ; P63, V06 N63
        OUT CELL
        LDI p63
        CALL print
        LDA per
        STT
        EI
exec:   LDI 0         ; core sets on
        OUT ROW       ; the top row
        LDA bar
        OUT DATA
        LDA alarm
        ADI 0
        JZ  poll
        DI            ; 1202: restart!
        LDI 0         ; drop every
        STA bar       ; queued job
        STA alarm
        EI
        LDA count     ; one alarm more
        ADI 1
        STA count
        LDI 88        ; master alarm
        OUT BUZZER
        LDI 0xC0      ; PROG, RESTART
        OUT LAMPS
        LDI 2         ; VERB and NOUN
        STA flash     ; flash
        OUT MODE
        LDI 2         ; V05 N09: alarm
        OUT CELL      ; code 1202 in R1
        LDI a1202
        CALL print
        LDI 17        ; R2: how many
        OUT CELL
        LDA count
        OUT DIGITS
poll:   IN  KEYS
        SBI '0'
        JZ  off
        SBI 1         ; '1'
        JNZ work
        LDI 50        ; switch wrong:
        JMP setp      ; radar floods
off:    LDI 0         ; switch right:
        OUT BUZZER    ; alarm, lamps,
        OUT LAMPS     ; flashing off,
        STA flash     ; the flood's jobs
        OUT MODE      ; dropped, then a
        STA bar       ; late alarm: in
        STA alarm     ; this order, no
                      ; tick can bring
                      ; it back
        LDI 230
setp:   STA per
work:   LDA bar       ; a job waiting?
        ADI 0
        JZ  guide
        LDA flash     ; COMP ACTY on
        ADI 1
        OUT MODE
        LDI 0         ; do it: work
busy:   ADI 1         ; for a while
        CMP len
        JNZ busy
        DI            ; free its core
        LDA bar       ; set: no tick
        SHL           ; may come in
        STA bar       ; between!
        EI
        LDA flash     ; COMP ACTY off
        OUT MODE
guide:  LDA alt       ; guidance runs
        SBI 1         ; whatever: it
        STA alt       ; flies the LM
        OUT
        JNZ exec
        STT           ; touchdown: A=0,
        OUT BUZZER    ; radar, alarm,
        OUT LAMPS     ; lamps off
        OUT MODE
        OUT CELL      ; P68: landing
        LDI '6'       ; confirmed
        OUT DIGITS
        LDI '8'
        OUT DIGITS
        HLT

; Writes the string at the
; address in A, up to its 0, to
; the digits from the one chosen.
; The handler's CMP and OR load B:
; no tick between LDB and LDA [B].
print:  STA ptr
ploop:  DI
        LDB ptr
        LDA [B]
        EI
        ADI 0         ; end?
        JZ  pend
        OUT DIGITS
        LDA ptr
        ADI 1
        STA ptr
        JMP ploop
pend:   RET

p63:    .db "630663", 0
a1202:  .db "0509 01202", 0''',
    ),
  ];

  static const List<BuiltinProgram> all = [
    ...beginnerPrograms,
    ...arithmeticPrograms,
    ...controlFlowPrograms,
    ...patternsPrograms,
    ...extendedPrograms,
    ...devicePrograms,
    ...timerPrograms,
    ...algorithmPrograms,
    ...projectPrograms,
  ];

  static List<BuiltinProgram> getByCategory(BuiltinProgramCategory category) {
    return all.where((program) => program.category == category).toList();
  }

  static List<BuiltinProgramCategory> getCategories() {
    final categories = all.map((p) => p.category).toSet().toList();
    return categories;
  }

  /// The program whose English name is [name], in any language.
  static BuiltinProgram? getByName(String name) {
    try {
      return all.firstWhere((p) => p.englishName == name);
    } catch (e) {
      return null;
    }
  }
}
