import '../l10n/app_strings.dart';
import '../l10n/board_strings.dart';
import 'control_word.dart';
import 'cpu.dart';
import 'microcode.dart';
import 'opcode.dart';

/// A module that can drive or read the bus.
enum BusNode {
  programCounter('PC'),
  ram('RAM'),
  instructionRegister('IR'),
  registerA('A'),
  registerB('B'),
  alu('ALU'),
  memoryAddress('MAR'),
  output('OUT'),
  stackPointer('SP'),
  portRegister('PORT'),
  device('I/O'),
  timer('TIMER'),
  flags('FLAGS');

  final String _label;
  const BusNode(this._label);

  /// Short name on the datapath, e.g. `PC`; `I/O` is translated.
  String get label => switch (this) {
    device => tApp.ioNode,
    alu => tApp.groupAlu,
    timer => tBoard.timer,
    flags => tBoard.flags,
    _ => _label,
  };
}

/// Plain-language description of the micro-step a [Cpu] just executed:
/// who drove the bus, who read it, and what else changed.
class StepInfo {
  /// T-state that was executed, or null before the first step.
  final int? step;
  final int controlWord;

  /// What the step is for, e.g. `fetch: load instruction` or `LDA 0xE`.
  final String purpose;

  /// Module that drove the bus, or null if nothing did.
  final BusNode? source;

  /// Modules that latched the bus value.
  final List<BusNode> destinations;

  /// The bus transfer, e.g. `RAM[0xE] = 0x07 → bus → A`; empty if none.
  final String transfer;

  /// Other effects: counter increment, flags, halt.
  final List<String> effects;

  /// Label of the bus source, e.g. `RAM[0xE]`, or null.
  final String? sourceLabel;

  /// Labels of the modules that latch the bus, e.g. `A`.
  final List<String> destinationLabels;

  /// Value on the bus this step (meaningful when [source] is not null).
  final int busValue;

  const StepInfo({
    required this.step,
    required this.controlWord,
    required this.purpose,
    required this.source,
    required this.destinations,
    required this.transfer,
    required this.effects,
    this.sourceLabel,
    this.destinationLabels = const [],
    this.busValue = 0,
  });

  String get stepLabel => step == null ? '--' : 'T$step';

  /// Active signals, e.g. `RO|AI`.
  String get signals => Microcode.describe(controlWord);

  /// One-line caption: transfer and effects.
  String get caption =>
      [if (transfer.isNotEmpty) transfer, ...effects].join(';  ');

  /// Describes the last micro-step [cpu] executed.
  factory StepInfo.of(Cpu cpu) {
    final step = cpu.executedStep;
    final word = cpu.controlWord;
    final t = tApp;

    if (step == null) {
      return StepInfo(
        step: null,
        controlWord: 0,
        purpose: t.ready,
        source: null,
        destinations: const [],
        transfer: '',
        effects: [t.nextFetchesAt(cpu.mode.hexAddress(cpu.programCounter))],
      );
    }

    bool on(ControlWord signal) => signal.isActive(word);
    final mode = cpu.mode;
    final mar = mode.hexAddress(cpu.memoryAddressRegister);

    BusNode? source;
    String? sourceLabel;
    if (on(ControlWord.co)) {
      source = BusNode.programCounter;
      sourceLabel = 'PC';
    } else if (on(ControlWord.ro)) {
      source = BusNode.ram;
      sourceLabel = 'RAM[$mar]';
    } else if (on(ControlWord.io)) {
      source = BusNode.instructionRegister;
      sourceLabel = t.irOperand;
    } else if (on(ControlWord.ao)) {
      source = BusNode.registerA;
      sourceLabel = 'A';
    } else if (on(ControlWord.bo)) {
      source = BusNode.registerB;
      sourceLabel = 'B';
    } else if (on(ControlWord.spo)) {
      source = BusNode.stackPointer;
      sourceLabel = 'SP';
    } else if (on(ControlWord.so)) {
      source = BusNode.alu;
      sourceLabel = aluLabel(word);
    } else if (on(ControlWord.dout)) {
      source = BusNode.device;
      sourceLabel = portLabel(cpu, cpu.portRegister);
    } else if (on(ControlWord.to)) {
      source = BusNode.timer;
      sourceLabel = tBoard.timer;
    } else if (on(ControlWord.fo)) {
      source = BusNode.flags;
      sourceLabel = tBoard.flags;
    } else if (on(ControlWord.vo)) {
      source = BusNode.flags;
      sourceLabel = t.vectorLabel(
        t.interruptSource(cpu.executedInterrupt ?? InterruptSource.timer),
      );
    }

    final destinations = <BusNode>[];
    final destinationLabels = <String>[];
    void reads(ControlWord signal, BusNode node, String label) {
      if (on(signal)) {
        destinations.add(node);
        destinationLabels.add(label);
      }
    }

    reads(ControlWord.mi, BusNode.memoryAddress, 'MAR');
    reads(ControlWord.ri, BusNode.ram, 'RAM[$mar]');
    reads(ControlWord.ii, BusNode.instructionRegister, 'IR');
    reads(ControlWord.ai, BusNode.registerA, 'A');
    reads(ControlWord.bi, BusNode.registerB, 'B');
    reads(ControlWord.oi, BusNode.output, 'OUT');
    reads(ControlWord.j, BusNode.programCounter, 'PC');
    reads(ControlWord.pi, BusNode.portRegister, 'PORT');
    reads(ControlWord.di, BusNode.device, portLabel(cpu, cpu.portRegister));
    reads(ControlWord.ti, BusNode.timer, tBoard.timer);
    reads(ControlWord.fb, BusNode.flags, tBoard.flags);

    final transfer = sourceLabel == null
        ? ''
        : '$sourceLabel = ${_hex8(cpu.bus)} → ${t.bus}'
              '${destinationLabels.isEmpty ? '' : ' → ${destinationLabels.join(', ')}'}';

    final effects = <String>[
      if (on(ControlWord.ce)) 'PC + 1 → ${mode.hexAddress(cpu.programCounter)}',
      if (on(ControlWord.spInc)) 'SP + 1 → ${_hex8(cpu.stackPointer)}',
      if (on(ControlWord.spDec)) 'SP − 1 → ${_hex8(cpu.stackPointer)}',
      if (on(ControlWord.fi))
        t.flags(cpu.carryFlag ? 1 : 0, cpu.zeroFlag ? 1 : 0),
      if (on(ControlWord.fb))
        t.flagsRestored(
          cpu.carryFlag ? 1 : 0,
          cpu.zeroFlag ? 1 : 0,
          cpu.interruptFlag ? 1 : 0,
        ),
      if (on(ControlWord.ie)) t.interruptsAllowed,
      if (on(ControlWord.id)) t.interruptsBlocked,
      if (on(ControlWord.hlt)) t.clockStopped,
      if (cpu.timerCounted && cpu.timer == 0) t.timerReachedZero,
      if (word == 0) t.nothingThisCycle,
    ];

    return StepInfo(
      step: step,
      controlWord: word,
      purpose: _purpose(cpu, step),
      source: source,
      destinations: destinations,
      transfer: transfer,
      effects: effects,
      sourceLabel: sourceLabel,
      destinationLabels: destinationLabels,
      busValue: cpu.bus,
    );
  }

  /// `port 2 (LCD data)`: a port and what it is for.
  static String portLabel(Cpu cpu, int port) =>
      tApp.port(port, cpu.io.portName(port));

  /// The ALU operation selected by [word], e.g. `A + B` or `A << 1`.
  static String aluLabel(int word) {
    bool on(ControlWord signal) => signal.isActive(word);
    if (on(ControlWord.sl)) return 'A << 1';
    if (on(ControlWord.sr)) return 'A >> 1';
    if (on(ControlWord.an)) return 'A AND B';
    if (on(ControlWord.or)) return 'A OR B';
    if (on(ControlWord.xr)) return 'A XOR B';
    if (on(ControlWord.su)) return 'A − B';
    return 'A + B';
  }

  static String _purpose(Cpu cpu, int step) {
    final interrupt = cpu.executedInterrupt;
    if (interrupt != null) {
      return tApp.interruptPurpose(tApp.interruptSource(interrupt));
    }
    if (step == 0) return tApp.fetchAddress;
    if (step == 1) return tApp.fetchLoad;
    final opcode = cpu.currentOpcode;
    final operand = cpu.currentOperand;
    return switch (opcode.operand) {
      OperandKind.none => opcode.mnemonic,
      OperandKind.indexedB => opcode.usage,
      OperandKind.immediate => '${opcode.mnemonic} #$operand',
      OperandKind.port => '${opcode.mnemonic} $operand',
      OperandKind.address =>
        '${opcode.mnemonic} ${cpu.mode.hexAddress(operand!)}',
    };
  }
}

String _hex8(int v) => '0x${v.toRadixString(16).toUpperCase().padLeft(2, '0')}';
