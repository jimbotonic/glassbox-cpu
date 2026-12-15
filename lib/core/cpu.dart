import 'control_word.dart';
import 'cpu_mode.dart';
import 'io/io_ports.dart';
import 'microcode.dart';
import 'opcode.dart';

/// What can interrupt the CPU, by priority, and where its handler starts.
enum InterruptSource {
  timer(0x10),
  keypad(0x14);

  /// Address of the handler: four bytes apart, room for a `JMP`.
  final int vector;
  const InterruptSource(this.vector);
}

/// The 8-bit CPU, independent of any UI.
///
/// Each [tick] is one clock cycle: it looks up the control word for the
/// current micro-step in [Microcode] and applies it. Applying a control
/// word is generic, exactly as on the breadboard: the "out" signals choose
/// which module drives the bus, then every "in" signal latches the bus.
///
/// [mode] picks the machine: Classic (16 bytes, 4-bit addresses) or
/// Extended (256 bytes, 8-bit addresses, stack pointer, more ALU
/// operations, I/O ports). See [CpuMode].
///
/// Devices sit on numbered ports behind [io]. `OUT port` latches the port
/// number into [portRegister] (PI), then the device there reads the bus
/// (DI); `IN port` has the device drive the bus (DO). Port 0 is the output
/// register, so plain `OUT` and `OUT 0` both feed the display.
class Cpu {
  Cpu({CpuMode mode = CpuMode.classic, IoPorts? io})
    : _mode = mode,
      ram = List.filled(mode.ramSize, 0),
      io = io ?? IoPorts.standard();

  CpuMode get mode => _mode;
  CpuMode _mode;

  int get ramSize => _mode.ramSize;

  List<int> ram;

  /// Program written back into RAM on [reset].
  List<int> get program => _program;
  List<int> _program = const [];

  /// Called with the value latched into the output register (port 0).
  void Function(int value)? onOutput;

  /// Devices on the I/O ports.
  final IoPorts io;

  // Bus
  int bus = 0;
  bool busActive = false;

  // Registers
  int registerA = 0;
  int registerB = 0;
  int instructionRegister = 0;
  int memoryAddressRegister = 0;
  int programCounter = 0;
  int outputRegister = 0;
  int sumRegister = 0;

  /// Next free stack byte (Extended mode). The stack grows down from the
  /// top of RAM.
  int stackPointer = initialStackPointer;
  static const int initialStackPointer = 0xFF;

  /// Port selected by the last PI (Extended mode).
  int portRegister = 0;

  /// The timer (Extended mode): counts down by one each clock cycle while
  /// above 0. `STT` loads it from A; `STT` with 0 stops it.
  int timer = 0;

  /// Raised when [timer] counts down from 1 to 0, and held until the next
  /// `STT` (TI) clears it. It cannot fire at reset, when the timer is 0.
  bool timerRequest = false;

  /// Whether the last [tick] counted the timer down.
  bool timerCounted = false;

  /// The Interrupts switch: whether this CPU has interrupts at all. Off,
  /// EI, DI and RTI run as NOP and nothing interrupts.
  bool get interrupts => _interrupts;
  bool _interrupts = false;

  /// The I flag: whether the program accepts an interrupt now. 0 after
  /// reset; EI sets it, DI and the interrupt sequence clear it, RTI
  /// restores it.
  bool interruptFlag = false;

  /// The interrupt sequence running, which replaced the fetch, or null.
  InterruptSource? interrupt;

  /// The interrupt sequence the last [tick] ran a step of, or null.
  InterruptSource? executedInterrupt;

  /// The flags as one byte: bit 0 = C, bit 1 = Z, bit 2 = I.
  int get flagsByte =>
      (carryFlag ? 1 : 0) + (zeroFlag ? 2 : 0) + (interruptFlag ? 4 : 0);

  /// The source that would interrupt before the next instruction, by
  /// priority (timer first), or null.
  InterruptSource? get pendingInterrupt {
    if (!_interrupts || !interruptFlag || halted) return null;
    if (timerRequest) return InterruptSource.timer;
    if (io.interruptRequest) return InterruptSource.keypad;
    return null;
  }

  /// Whether some source asks for an interrupt, allowed by I or not.
  bool get interruptRequested => timerRequest || io.interruptRequest;

  // Flags
  bool carryFlag = false;
  bool zeroFlag = false;
  bool halted = false;

  /// Micro-step (T-state) the next [tick] executes; 0 is T0.
  int microStep = 0;

  /// Control word applied by the last [tick].
  int controlWord = 0;

  /// Micro-step the last [tick] executed, or null if none since reset.
  int? executedStep;

  /// RAM address of the instruction being executed, latched at T0.
  int instructionAddress = 0;

  /// Clock cycles run since the last reset.
  int cycles = 0;

  /// Instructions completed since the last reset.
  int instructions = 0;

  /// The instruction in IR. Without interrupts, EI, DI and RTI are NOP:
  /// the hardware they drive is not there.
  Opcode get currentOpcode {
    final opcode = Opcode.decode(instructionRegister, _mode);
    return opcode.needsInterrupts && !_interrupts ? Opcode.nop : opcode;
  }

  /// Operand of the current instruction: the low nibble of IR in Classic
  /// mode, the byte after the opcode in Extended mode (null if it takes
  /// none).
  int? get currentOperand {
    final opcode = currentOpcode;
    if (!opcode.takesValue) return null;
    if (_mode == CpuMode.classic) return instructionRegister & 0xF;
    return ram[(instructionAddress + 1) & _mode.addressMask];
  }

  /// Switches machine. RAM is resized and cleared, and the program dropped,
  /// since code for one machine does not run on the other.
  void setMode(CpuMode mode) {
    _mode = mode;
    // Classic has no interrupt hardware.
    if (mode == CpuMode.classic) _interrupts = false;
    ram = List.filled(mode.ramSize, 0);
    _program = const [];
    reset();
  }

  /// Fits or removes the interrupt hardware, then resets.
  void setInterrupts(bool on) {
    _interrupts = on;
    reset();
  }

  /// Loads [program] into RAM, keeps it for [reset], and resets the CPU.
  void load(List<int> program) {
    _program = List.unmodifiable(program.take(ramSize));
    reset();
  }

  /// Clears registers and flags, and writes the loaded program back into
  /// RAM, undoing any writes made while it ran.
  void reset() {
    bus = 0;
    busActive = false;
    registerA = 0;
    registerB = 0;
    instructionRegister = 0;
    memoryAddressRegister = 0;
    programCounter = 0;
    outputRegister = 0;
    sumRegister = 0;
    stackPointer = initialStackPointer;
    portRegister = 0;
    timer = 0;
    timerRequest = false;
    timerCounted = false;
    interruptFlag = false;
    interrupt = null;
    executedInterrupt = null;
    carryFlag = false;
    zeroFlag = false;
    halted = false;
    microStep = 0;
    controlWord = 0;
    executedStep = null;
    instructionAddress = 0;
    cycles = 0;
    instructions = 0;
    io.reset();

    ram.fillRange(0, ramSize, 0);
    ram.setRange(0, _program.length, _program);
  }

  /// Edits RAM by hand, as with the DIP switches on the breadboard.
  void writeRam(int address, int value) {
    ram[address & _mode.addressMask] = value & 0xFF;
  }

  /// Runs one clock cycle (one micro-step). Does nothing once halted.
  void tick() {
    if (halted) return;

    final step = microStep;

    // Between instructions, an allowed request runs the interrupt
    // sequence instead of the fetch.
    if (step == 0 && interrupt == null) {
      interrupt = pendingInterrupt;
      if (interrupt != null) instructionAddress = programCounter;
    }
    final source = interrupt;
    if (source != null) {
      controlWord = Microcode.interrupt[step];
      _apply(controlWord);
      executedStep = step;
      executedInterrupt = source;
      cycles++;
      if (step + 1 >= Microcode.interrupt.length) {
        microStep = 0;
        interrupt = null;
      } else {
        microStep = step + 1;
      }
      return;
    }
    executedInterrupt = null;

    final opcode = currentOpcode;
    // Step count is taken before the word is applied: flags may change
    // during the instruction, but its length is fixed when it starts.
    final int? stepCount = step < Microcode.fetch.length
        ? null
        : Microcode.stepCount(
            opcode,
            mode: _mode,
            carry: carryFlag,
            zero: zeroFlag,
          );

    if (step == 0) instructionAddress = programCounter;
    controlWord = Microcode.controlWordAt(
      opcode,
      step,
      mode: _mode,
      carry: carryFlag,
      zero: zeroFlag,
    );
    _apply(controlWord);
    executedStep = step;

    microStep = (stepCount != null && step + 1 >= stepCount) ? 0 : step + 1;
    cycles++;
    if (microStep == 0) instructions++;
  }

  /// True when the next [tick] starts a new instruction (T0) at
  /// [programCounter]; used for breakpoints and run-to-cursor.
  bool get atInstructionStart => microStep == 0 && !halted;

  /// Copy of the whole machine state, for step-back.
  CpuSnapshot snapshot() => CpuSnapshot._(this);

  /// Puts the machine back in the state captured by [snapshot]. The
  /// snapshot must come from the current mode.
  void restore(CpuSnapshot s) {
    ram.setAll(0, s._ram);
    bus = s._bus;
    busActive = s._busActive;
    registerA = s._registerA;
    registerB = s._registerB;
    instructionRegister = s._instructionRegister;
    memoryAddressRegister = s._memoryAddressRegister;
    programCounter = s._programCounter;
    outputRegister = s._outputRegister;
    sumRegister = s._sumRegister;
    stackPointer = s._stackPointer;
    portRegister = s._portRegister;
    timer = s._timer;
    timerRequest = s._timerRequest;
    timerCounted = s._timerCounted;
    interruptFlag = s._interruptFlag;
    interrupt = s._interrupt;
    executedInterrupt = s._executedInterrupt;
    io.restore(s._io);
    carryFlag = s._carryFlag;
    zeroFlag = s._zeroFlag;
    halted = s._halted;
    microStep = s._microStep;
    controlWord = s._controlWord;
    executedStep = s._executedStep;
    instructionAddress = s._instructionAddress;
    cycles = s._cycles;
    instructions = s._instructions;
  }

  /// Runs the remaining micro-steps of the current instruction; from T0
  /// this is a whole instruction, fetch included.
  void stepInstruction() {
    // The longest instruction takes 7 cycles (RTI); the cap guards against
    // a loop.
    for (int i = 0; i < 8; i++) {
      tick();
      if (microStep == 0 || halted) return;
    }
  }

  /// Ticks until the CPU halts or [maxTicks] cycles have run. Returns the
  /// number of cycles run.
  int run({int maxTicks = 100000}) {
    int ticks = 0;
    while (!halted && ticks < maxTicks) {
      tick();
      ticks++;
    }
    return ticks;
  }

  /// What the ALU computes this cycle, from A and B as they are before
  /// the cycle's latches: the 8-bit result and the carry it would set.
  ({int value, bool carry}) aluResult([int? word]) {
    final w = word ?? controlWord;
    bool on(ControlWord signal) => signal.isActive(w);
    final a = registerA;
    final b = registerB;
    if (on(ControlWord.sl)) {
      return (value: (a << 1) & 0xFF, carry: (a & 0x80) != 0);
    }
    if (on(ControlWord.sr)) return (value: a >> 1, carry: (a & 0x01) != 0);
    if (on(ControlWord.an)) return (value: a & b, carry: false);
    if (on(ControlWord.or)) return (value: a | b, carry: false);
    if (on(ControlWord.xr)) return (value: a ^ b, carry: false);
    if (on(ControlWord.su)) {
      // Carry on subtract is a borrow.
      return (value: (a - b) & 0xFF, carry: a - b < 0);
    }
    return (value: (a + b) & 0xFF, carry: a + b > 0xFF);
  }

  void _apply(int word) {
    bool on(ControlWord signal) => signal.isActive(word);
    final mask = _mode.addressMask;
    final alu = aluResult(word);

    // 1. Who drives the bus. At most one "out" signal is active per step.
    busActive = true;
    if (on(ControlWord.co)) {
      bus = programCounter;
    } else if (on(ControlWord.ro)) {
      bus = ram[memoryAddressRegister];
    } else if (on(ControlWord.io)) {
      bus = instructionRegister & 0xF;
    } else if (on(ControlWord.ao)) {
      bus = registerA;
    } else if (on(ControlWord.bo)) {
      bus = registerB;
    } else if (on(ControlWord.spo)) {
      bus = stackPointer;
    } else if (on(ControlWord.so)) {
      sumRegister = alu.value;
      bus = sumRegister;
    } else if (on(ControlWord.dout)) {
      bus = readPort(portRegister);
    } else if (on(ControlWord.to)) {
      bus = timer;
    } else if (on(ControlWord.fo)) {
      bus = flagsByte;
    } else if (on(ControlWord.vo)) {
      bus = (interrupt ?? InterruptSource.timer).vector;
    } else {
      busActive = false; // nothing drives the bus; it keeps its last value
    }

    // 2. Who reads it, on the clock edge.
    if (on(ControlWord.mi)) memoryAddressRegister = bus & mask;
    if (on(ControlWord.ri)) ram[memoryAddressRegister] = bus;
    if (on(ControlWord.ii)) instructionRegister = bus;
    if (on(ControlWord.ai)) registerA = bus;
    if (on(ControlWord.bi)) registerB = bus;
    if (on(ControlWord.oi)) _writePort(IoPorts.displayPort, bus);
    if (on(ControlWord.pi)) portRegister = bus;
    if (on(ControlWord.di)) _writePort(portRegister, bus);
    if (on(ControlWord.j)) programCounter = bus & mask;
    if (on(ControlWord.ce)) programCounter = (programCounter + 1) & mask;
    if (on(ControlWord.spInc)) stackPointer = (stackPointer + 1) & 0xFF;
    if (on(ControlWord.spDec)) stackPointer = (stackPointer - 1) & 0xFF;
    if (on(ControlWord.fi)) {
      carryFlag = alu.carry;
      zeroFlag = alu.value == 0;
    }
    if (on(ControlWord.hlt)) halted = true;
    if (on(ControlWord.fb)) {
      carryFlag = bus & 1 != 0;
      zeroFlag = bus & 2 != 0;
      interruptFlag = bus & 4 != 0;
    }
    if (on(ControlWord.ie)) interruptFlag = true;
    if (on(ControlWord.id)) interruptFlag = false;

    // 3. The timer counts the cycle, unless it was just loaded.
    timerCounted = false;
    if (on(ControlWord.ti)) {
      timer = bus;
      timerRequest = false;
    } else if (timer > 0) {
      timer--;
      timerCounted = true;
      if (timer == 0) timerRequest = true;
    }
  }

  /// What the device at [port] drives onto the bus; port 0 is the output
  /// register.
  int readPort(int port) =>
      port == IoPorts.displayPort ? outputRegister : io.read(port);

  /// [readPort] without side effects, for showing a port's value.
  int peekPort(int port) =>
      port == IoPorts.displayPort ? outputRegister : io.peek(port);

  void _writePort(int port, int value) {
    if (port == IoPorts.displayPort) {
      outputRegister = value;
      onOutput?.call(value);
    }
    io.write(port, value);
  }
}

/// Immutable copy of a [Cpu]'s state (the loaded program is not included).
class CpuSnapshot {
  CpuSnapshot._(Cpu cpu)
    : _ram = List.unmodifiable(cpu.ram),
      _bus = cpu.bus,
      _busActive = cpu.busActive,
      _registerA = cpu.registerA,
      _registerB = cpu.registerB,
      _instructionRegister = cpu.instructionRegister,
      _memoryAddressRegister = cpu.memoryAddressRegister,
      _programCounter = cpu.programCounter,
      _outputRegister = cpu.outputRegister,
      _sumRegister = cpu.sumRegister,
      _stackPointer = cpu.stackPointer,
      _portRegister = cpu.portRegister,
      _timer = cpu.timer,
      _timerRequest = cpu.timerRequest,
      _timerCounted = cpu.timerCounted,
      _interruptFlag = cpu.interruptFlag,
      _interrupt = cpu.interrupt,
      _executedInterrupt = cpu.executedInterrupt,
      _io = cpu.io.save(),
      _carryFlag = cpu.carryFlag,
      _zeroFlag = cpu.zeroFlag,
      _halted = cpu.halted,
      _microStep = cpu.microStep,
      _controlWord = cpu.controlWord,
      _executedStep = cpu.executedStep,
      _instructionAddress = cpu.instructionAddress,
      _cycles = cpu.cycles,
      _instructions = cpu.instructions;

  final List<int> _ram;
  final int _bus;
  final bool _busActive;
  final int _registerA;
  final int _registerB;
  final int _instructionRegister;
  final int _memoryAddressRegister;
  final int _programCounter;
  final int _outputRegister;
  final int _sumRegister;
  final int _stackPointer;
  final int _portRegister;
  final int _timer;
  final bool _timerRequest;
  final bool _timerCounted;
  final bool _interruptFlag;
  final InterruptSource? _interrupt;
  final InterruptSource? _executedInterrupt;
  final List<Object?> _io;
  final bool _carryFlag;
  final bool _zeroFlag;
  final bool _halted;
  final int _microStep;
  final int _controlWord;
  final int? _executedStep;
  final int _instructionAddress;
  final int _cycles;
  final int _instructions;
}
