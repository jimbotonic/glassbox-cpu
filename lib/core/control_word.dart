import 'control_signal.dart';
import 'cpu_mode.dart';

enum ControlWord {
  // ? Bit 0 - Halt
  hlt(ControlSignal.hlt, 0x0001),

  // ? Bit 1 - Memory Address Register In
  mi(ControlSignal.mi, 0x0002),

  // ? Bit 2 - RAM In
  ri(ControlSignal.ri, 0x0004),

  // ? Bit 3 - RAM Out
  ro(ControlSignal.ro, 0x0008),

  // ? Bit 4 - Instruction Register Out (lower 4 bits)
  io(ControlSignal.io, 0x0010),

  // ? Bit 5 - Instruction Register In
  ii(ControlSignal.ii, 0x0020),

  // ? Bit 6 - A Register In
  ai(ControlSignal.ai, 0x0040),

  // ? Bit 7 - A Register Out
  ao(ControlSignal.ao, 0x0080),

  // ? Bit 8 - B Register In
  bi(ControlSignal.bi, 0x0100),

  // ? Bit 9 - Sum Out (ALU output, also called EO)
  so(ControlSignal.so, 0x0200),

  // ? Bit 10 - Subtract mode
  su(ControlSignal.su, 0x0400),

  // ? Bit 11 - Output Register In
  oi(ControlSignal.oi, 0x0800),

  // ? Bit 12 - Program Counter Enable (increment)
  ce(ControlSignal.ce, 0x1000),

  // ? Bit 13 - Program Counter Out
  co(ControlSignal.co, 0x2000),

  // ? Bit 14 - Jump (load Program Counter)
  j(ControlSignal.j, 0x4000),

  // ? Bit 15 - Flags In
  fi(ControlSignal.fi, 0x8000),

  // Extended mode only: a second control EEPROM's worth of signals.

  // ? Bit 16 - B Register Out
  bo(ControlSignal.bo, 0x10000),

  // ? Bit 17 - Stack Pointer Out
  spo(ControlSignal.spo, 0x20000),

  // ? Bit 18 - Stack Pointer increment
  spInc(ControlSignal.spInc, 0x40000),

  // ? Bit 19 - Stack Pointer decrement
  spDec(ControlSignal.spDec, 0x80000),

  // ? Bit 20 - ALU AND
  an(ControlSignal.an, 0x100000),

  // ? Bit 21 - ALU OR
  or(ControlSignal.or, 0x200000),

  // ? Bit 22 - ALU XOR
  xr(ControlSignal.xr, 0x400000),

  // ? Bit 23 - ALU shift left
  sl(ControlSignal.sl, 0x800000),

  // ? Bit 24 - ALU shift right
  sr(ControlSignal.sr, 0x1000000),

  // ? Bit 25 - Port register In (selects the I/O port)
  pi(ControlSignal.pi, 0x2000000),

  // ? Bit 26 - Device In (the device at the selected port reads the bus)
  di(ControlSignal.di, 0x4000000),

  // ? Bit 27 - Device Out (the device at the selected port drives the bus)
  dout(ControlSignal.dout, 0x8000000),

  // ? Bit 28 - Timer Out (the timer's count drives the bus)
  to(ControlSignal.to, 0x10000000),

  // ? Bit 29 - Timer In (the timer loads the bus, clearing its request)
  ti(ControlSignal.ti, 0x20000000),

  // Interrupts only: wired when the Interrupts switch is on. From bit 32
  // on, a control word no longer fits the 32 bits that bitwise operators
  // keep on the web, so words are built with + and read with [isActive].

  // ? Bit 30 - Flags Out (the flags byte drives the bus)
  fo(ControlSignal.fo, 0x40000000),

  // ? Bit 31 - Flags from Bus (the flags byte loads the bus)
  fb(ControlSignal.fb, 0x80000000),

  // ? Bit 32 - Vector Out (the interrupt handler's address drives the bus)
  vo(ControlSignal.vo, 0x100000000),

  // ? Bit 33 - Interrupts Enable (I = 1)
  ie(ControlSignal.ie, 0x200000000),

  // ? Bit 34 - Interrupts Disable (I = 0)
  id(ControlSignal.id, 0x400000000);

  final ControlSignal controlSignal;
  final int hex;

  const ControlWord(this.controlSignal, this.hex);

  /// Whether this signal is on in [word]. Arithmetic rather than `&`:
  /// on the web, `&` keeps only 32 bits and words go up to bit 34.
  bool isActive(int word) => (word ~/ hex) % 2 == 1;

  /// Whether the signal exists only with the Interrupts switch on.
  bool get interruptsOnly => hex >= fo.hex;

  /// The 16 signals of the breadboard computer.
  static final List<ControlWord> classic = List.unmodifiable(
    values.where((w) => w.hex <= 0x8000),
  );

  /// Signals wired up in [mode], those of the interrupts included when
  /// [interrupts] is on.
  static List<ControlWord> forMode(CpuMode mode, {bool interrupts = false}) =>
      mode == CpuMode.classic
      ? classic
      : [
          for (final w in values)
            if (interrupts || !w.interruptsOnly) w,
        ];

  /// Hex digits needed to show a control word: 4 in Classic, 8 in
  /// Extended, 9 with interrupts.
  static int hexDigits(CpuMode mode, {bool interrupts = false}) =>
      mode == CpuMode.classic
      ? 4
      : interrupts
      ? 9
      : 8;
}
