import 'package:flutter/material.dart';

import '../../core/assembler.dart';
import '../../core/control_word.dart';
import '../../core/cpu.dart';
import '../../core/cpu_mode.dart';
import '../../core/disassembler.dart';
import '../../core/microcode.dart';
import '../../core/opcode.dart';
import '../../core/step_info.dart';
import '../../l10n/app_strings.dart';
import '../../l10n/board_strings.dart';
import '../theme/glass.dart';
import 'glass_widgets.dart';
import 'row_grid.dart';

/// The modules around the bus: who drives it (blue), who reads it
/// (orange), the flags hanging off the ALU, and the display fed by the
/// output register.
class Datapath extends StatelessWidget {
  final Cpu cpu;
  final StepInfo info;
  final AssemblyResult? assembly;

  /// Every value written to the output register since the last reset.
  final List<int> outputs;

  const Datapath({
    super.key,
    required this.cpu,
    required this.info,
    required this.assembly,
    required this.outputs,
  });

  static const double _gap = 8;

  /// Width of the stub from a card to the bus line, and of the bus line.
  static const double _stub = 28;
  static const double _spine = 4;

  /// Where the output register meets the bus, and where its wire to the
  /// display leaves, measured up from the register's bottom edge. The bus
  /// line ends at the first, so the wire passes under its end.
  static const double _outBusFromBottom = 42;

  /// Most height a card gains when the board has room to spare.
  static const double _maxGrow = 14;
  static const double _outWireFromBottom = 17;

  bool _on(ControlWord s) => s.isActive(cpu.controlWord);

  BusRole _role(ControlWord? drive, ControlWord? read, [ControlWord? count]) {
    if (info.step == null) return BusRole.idle;
    if (drive != null && _on(drive)) return BusRole.drive;
    if (read != null && _on(read)) return BusRole.read;
    if (count != null && _on(count)) return BusRole.count;
    return BusRole.idle;
  }

  /// `msg+1` for an address inside labelled data, the label itself, or null.
  String? _symbolAt(int address) {
    final labels = assembly?.labels;
    if (labels == null || labels.isEmpty) return null;
    if (labels[address] != null) return labels[address];
    for (int a = address - 1; a >= 0 && address - a < 64; a--) {
      if (!(assembly!.dataAddresses.contains(a))) return null;
      final label = labels[a];
      if (label != null) return '$label+${address - a}';
    }
    return null;
  }

  String _decoded(int value) {
    final char = Glass.char(value);
    return '$value${char == null ? '' : ' · $char'}';
  }

  String _instructionText(int address) {
    final mode = cpu.mode;
    final byte = cpu.ram[address & mode.addressMask];
    final opcode = Opcode.decode(byte, mode);
    return Disassembler.disassemble(
      byte,
      mode: mode,
      operand: opcode.sizeIn(mode) == 2
          ? cpu.ram[(address + 1) & mode.addressMask]
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final mode = cpu.mode;
    final extended = mode == CpuMode.extended;
    final mar = cpu.memoryAddressRegister;
    final marHex = mode.hexAddress(mar);
    final marSymbol = _symbolAt(mar);
    final ramValue = cpu.ram[mar];
    final alu = cpu.aluResult();
    final word = cpu.controlWord;
    final sp = cpu.stackPointer;
    final stackDepth = Cpu.initialStackPointer - sp;
    final isData = assembly?.dataAddresses.contains(mar) ?? false;
    final t = tBoard;

    final ir = cpu.instructionRegister;
    final irNote = info.step == null && cpu.programCounter == 0 && ir == 0
        ? t.irEmpty
        : extended
        ? t.irExtended(
            Disassembler.disassemble(
              ir,
              mode: mode,
              operand: cpu.currentOperand,
            ),
            cpu.currentOpcode.sizeIn(mode) == 2
                ? mode.hexAddress(cpu.instructionAddress + 1)
                : null,
          )
        : t.irClassic(
            Disassembler.disassemble(ir, mode: mode),
            ir >> 4,
            ir & 0xF,
          );

    final left = <Widget>[
      _Module(
        name: t.programCounter,
        value: cpu.programCounter,
        bits: mode.addressBits,
        role: _role(ControlWord.co, ControlWord.j, ControlWord.ce),
        idle: t.bitsWide(mode.addressBits),
        countText: '+1',
        note: cpu.halted
            ? t.stopped
            : t.next(_instructionText(cpu.programCounter)),
        stubOnRight: true,
      ),
      _Module(
        name: t.memoryAddress,
        value: mar,
        bits: mode.addressBits,
        role: _role(null, ControlWord.mi),
        idle: 'MAR',
        note: t.selectsRam(marHex, marSymbol),
        stubOnRight: true,
      ),
      _Module(
        name: 'RAM [MAR]',
        value: ramValue,
        role: _role(ControlWord.ro, ControlWord.ri),
        idle: t.ramPortIdle,
        note: isData
            ? "RAM[$marHex] = ${_decoded(ramValue)}"
            : 'RAM[$marHex] = ${Glass.hex2(ramValue)}',
        stubOnRight: true,
      ),
      _Module(
        name: t.instruction,
        value: ir,
        role: _role(ControlWord.io, ControlWord.ii),
        idle: 'IR',
        note: irNote,
        stubOnRight: true,
      ),
      if (extended)
        _Module(
          name: t.stackPointer,
          value: sp,
          role: _role(ControlWord.spo, null) == BusRole.drive
              ? BusRole.drive
              : (info.step != null &&
                    (_on(ControlWord.spInc) || _on(ControlWord.spDec)))
              ? BusRole.count
              : BusRole.idle,
          idle: t.bitsWide(8),
          countText: _on(ControlWord.spInc) ? '+1' : '−1',
          note: stackDepth == 0 ? t.stackEmpty : t.stackBytes(stackDepth),
          stubOnRight: true,
        ),
      // Row 6, under the stack pointer, whatever else is switched on: a
      // panel never moves when a mode or switch adds another.
      if (extended) _timerModule(),
    ];

    final aluRole = _role(ControlWord.so, null);
    final fiActive = info.step != null && _on(ControlWord.fi);
    // The FLAGS box drives the bus with the flags byte (FO) or the
    // interrupt vector (VO), and reads it back in RTI (FB).
    final flagsRole = info.step != null && _on(ControlWord.vo)
        ? BusRole.drive
        : _role(ControlWord.fo, ControlWord.fb, ControlWord.fi);

    final outActive = _on(ControlWord.oi);
    final right = <Widget>[
      _Module(
        name: t.registerA,
        value: cpu.registerA,
        role: _role(ControlWord.ao, ControlWord.ai),
        idle: t.accumulator,
        note: _decoded(cpu.registerA),
      ),
      _Module(
        name: t.registerB,
        value: cpu.registerB,
        role: _role(ControlWord.bo, ControlWord.bi),
        idle: extended ? t.operandIndex : t.operand,
        note: _decoded(cpu.registerB),
      ),
      _Module(
        name: t.alu,
        value: alu.value,
        role: aluRole,
        idle: StepInfo.aluLabel(word),
        note: t.aluNote(StepInfo.aluLabel(word), alu.value, alu.carry),
      ),
      _Flags(cpu: cpu, role: flagsRole),
      if (extended) _portModule(),
      // Last on the right. In Classic it is level with the display's foot:
      // it meets the bus high on its left side, and its wire to the display
      // leaves lower down.
      _Module(
        name: t.outputRegister,
        value: cpu.outputRegister,
        role: _role(null, ControlWord.oi),
        idle: t.port(0),
        note: t.outputNote(_decoded(cpu.outputRegister)),
        stubFromBottom: extended ? null : _outBusFromBottom,
      ),
    ];
    if (!extended) {
      left.add(
        Padding(
          padding: const EdgeInsets.only(right: _stub),
          child: DisplayPanel(cpu: cpu, outputs: outputs, active: outActive),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _BusHeader(info: info),
        const SizedBox(height: 10),
        // One grid for both columns, so their rows line up (D22): a row
        // is as tall as its tallest card. ALU and FLAGS are rows of their
        // own, the FI wire in the gap between them. In Classic the display
        // ends the left column and the output register the right, bottoms
        // level, so the red wire runs straight across from the register's
        // left side, under the end of the bus line, to the display. In
        // Extended both columns have six rows, and the display heads the
        // devices column (port 0).
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // The bus line, behind the cards, at the start of the right
              // half; in Classic it stops where the output register meets it.
              Positioned.fill(
                child: _rightHalf(
                  Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: EdgeInsets.only(
                        bottom: extended ? 0 : _outBusFromBottom - 1.5,
                      ),
                      child: Container(
                        width: _spine,
                        decoration: BoxDecoration(
                          color: Glass.bus.withValues(
                            alpha: info.source == null ? 0.3 : 0.6,
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              RowGrid(
                gap: _gap,
                maxGrow: _maxGrow,
                inset: _spine,
                children: [
                  for (int i = 0; i < left.length; i++)
                    GridCell(column: 0, row: i, child: left[i]),
                  for (int i = 0; i < right.length; i++)
                    GridCell(
                      column: 1,
                      row: i,
                      // The output register keeps its height, level with
                      // the display's foot.
                      stretch: extended || i < right.length - 1,
                      child: right[i],
                    ),
                  GridCell(
                    column: 1,
                    row: 2,
                    between: true,
                    child: _FlagsWire(active: fiActive),
                  ),
                ],
              ),
              if (!extended)
                Positioned.fill(
                  child: _rightHalf(
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Positioned(
                          left: -_stub,
                          width: _stub + _spine + _stub,
                          bottom: _outWireFromBottom - 6,
                          height: 12,
                          child: CustomPaint(
                            painter: _DisplayWire(active: outActive),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  /// [child] over the right half of the datapath, where the bus line runs.
  static Widget _rightHalf(Widget child) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Expanded(child: SizedBox()),
      Expanded(child: child),
    ],
  );

  /// The port register, and the device it selects: blue when the device
  /// drives the bus (IN), orange when the register or the device reads it.
  Widget _portModule() {
    final port = cpu.portRegister;
    final stepped = info.step != null;
    final devIn = stepped && _on(ControlWord.di);
    final devOut = stepped && _on(ControlWord.dout);
    final role = devOut
        ? BusRole.drive
        : (stepped && _on(ControlWord.pi)) || devIn
        ? BusRole.read
        : BusRole.idle;
    final t = tBoard;
    final name = cpu.io.portName(port);
    final note = devIn
        ? '$name ← ${Glass.hex2(cpu.bus)}'
        : devOut
        ? t.portToBus(name, Glass.hex2(cpu.bus))
        : t.portNote(port, name);
    return _Module(
      name: t.ioPort,
      value: port,
      role: role,
      idle: 'PI · DI · DO',
      note: note,
    );
  }

  /// The timer: blue when it drives the bus (LDT), orange when it loads
  /// it (STT), yellow while it counts down.
  Widget _timerModule() {
    final stepped = info.step != null;
    final role = _role(ControlWord.to, ControlWord.ti);
    final t = tBoard;
    return _Module(
      name: t.timer,
      value: cpu.timer,
      role: role == BusRole.idle && stepped && cpu.timerCounted
          ? BusRole.count
          : role,
      idle: t.timerIdle,
      countText: '−1',
      note: cpu.timerRequest
          ? t.timerRequest
          : cpu.timer == 0
          ? t.timerStopped
          : t.timerCounting(cpu.timer),
      stubOnRight: true,
    );
  }
}

/// The output register's wire to the display: straight left from the
/// register's side, across the stub gaps and under the end of the bus line,
/// ending in an arrow at the display's right edge.
class _DisplayWire extends CustomPainter {
  final bool active;

  const _DisplayWire({required this.active});

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    const head = 6.0;
    final color = Glass.led.withValues(alpha: active ? 1 : 0.7);
    canvas.drawLine(
      Offset(size.width, y),
      Offset(head, y),
      Paint()
        ..color = color
        ..strokeWidth = active ? 3 : 2,
    );
    canvas.drawPath(
      Path()
        ..moveTo(0, y)
        ..lineTo(head, y - 4)
        ..lineTo(head, y + 4)
        ..close(),
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(_DisplayWire old) => old.active != active;
}

/// `BUS 0x45 · 69 · 'E'   RAM drives · A reads`
class _BusHeader extends StatelessWidget {
  final StepInfo info;

  const _BusHeader({required this.info});

  @override
  Widget build(BuildContext context) {
    final idle = info.source == null;
    final value = info.busValue;
    final char = Glass.char(value);
    final t = tBoard;
    final who = idle
        ? t.busIdle
        : t.busWho(info.source!.label, [
            for (final d in info.destinations) d.label,
          ]);
    return Row(
      children: [
        const Expanded(child: Divider(color: Glass.border, height: 1)),
        const SizedBox(width: 10),
        Text(
          'BUS',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
            fontSize: 12,
            color: idle ? Glass.dim : Glass.bus,
          ),
        ),
        const SizedBox(width: 10),
        if (!idle) ...[
          Text(
            '${Glass.hex2(value)} · $value${char == null ? '' : ' · $char'}',
            style: const TextStyle(
              fontFamily: Glass.mono,
              fontSize: 14,
              color: Glass.bus,
            ),
          ),
          const SizedBox(width: 10),
        ],
        Text(who, style: const TextStyle(fontSize: 12, color: Glass.busMuted)),
        const SizedBox(width: 10),
        const Expanded(child: Divider(color: Glass.border, height: 1)),
      ],
    );
  }
}

/// A register-like module: name, role, bit LEDs, hex value and a note,
/// with a stub toward the bus spine.
class _Module extends StatelessWidget {
  final String name;
  final int value;
  final int bits;
  final BusRole role;
  final String idle;
  final String? countText;
  final String note;
  final bool stubOnRight;

  /// Height of the bus stub above the card's bottom edge; null centres it.
  final double? stubFromBottom;

  const _Module({
    required this.name,
    required this.value,
    this.bits = 8,
    required this.role,
    required this.idle,
    this.countText,
    required this.note,
    this.stubOnRight = false,
    this.stubFromBottom,
  });

  @override
  Widget build(BuildContext context) {
    final onBus = role == BusRole.drive || role == BusRole.read;
    final stubHeight = onBus ? 3.0 : 1.0;
    final stub = Container(
      width: 28,
      height: stubHeight,
      color: switch (role) {
        BusRole.drive => Glass.drive,
        BusRole.read => Glass.read,
        _ => const Color(0xFF39404A),
      },
    );
    final panel = Expanded(
      child: Semantics(
        label: '$name ${Glass.hex2(value)}',
        // Two rows: name, role and value; then the bit LEDs and the note.
        child: GlassPanel(
          role: role,
          padding: const EdgeInsets.fromLTRB(12, 7, 12, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // The name always shows in full; the role gives way.
              TitleRow(
                name: Text(name, style: Glass.panelTitle, maxLines: 1),
                role: RoleLabel(role: role, idle: idle, countText: countText),
                value: Text(
                  bits <= 4
                      ? '0x${value.toRadixString(16).toUpperCase()}'
                      : Glass.hex2(value),
                  style: Glass.value,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  LedRow(value: value, bits: bits),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Tooltip(
                      message: note,
                      waitDuration: const Duration(milliseconds: 600),
                      child: Text(
                        note,
                        style: Glass.note,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    final from = stubFromBottom;
    if (from != null) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: EdgeInsets.only(bottom: from - stubHeight / 2),
            child: Align(alignment: Alignment.bottomCenter, child: stub),
          ),
          panel,
        ],
      );
    }
    final centred = Center(child: stub);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: stubOnRight ? [panel, centred] : [centred, panel],
    );
  }
}

/// The FI line from the ALU down to the flags register.
class _FlagsWire extends StatelessWidget {
  final bool active;

  const _FlagsWire({required this.active});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          const SizedBox(width: 28 + 28),
          Container(
            width: 2,
            color: active ? Glass.count : const Color(0xFF6B7480),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              active ? tBoard.flagsLatchedWire : tBoard.flagsInWire,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: Glass.mono,
                fontSize: 11,
                color: active ? Glass.count : const Color(0xFFA8B0BA),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Flags extends StatelessWidget {
  final Cpu cpu;

  /// Drive (FO, VO), read (FB), count when latched from the ALU (FI).
  final BusRole role;

  const _Flags({required this.cpu, required this.role});

  /// The interrupt state, with interrupts on: the sequence running, the
  /// request that goes next, a request I blocks, or none.
  static String _interruptStatus(Cpu cpu) {
    final t = tBoard;
    String name(InterruptSource s) => tApp.interruptSource(s);
    final running = cpu.executedInterrupt;
    final step = cpu.executedStep;
    if (running != null && step != null) {
      return t.irqRunning(name(running), step + 1, Microcode.interrupt.length);
    }
    final pending = cpu.pendingInterrupt;
    if (pending != null) {
      return t.irqPending(name(pending), cpu.mode.hexAddress(pending.vector));
    }
    final asking = cpu.timerRequest
        ? InterruptSource.timer
        : cpu.io.interruptRequest
        ? InterruptSource.keypad
        : null;
    if (asking != null) return t.irqBlocked(name(asking));
    return t.irqNone;
  }

  @override
  Widget build(BuildContext context) {
    final t = tBoard;
    // With interrupts, three chips share the row: letter and value only,
    // the name in a tooltip.
    final named = !cpu.interrupts;
    Widget flag(String letter, bool set, String name) => Expanded(
      child: Tooltip(
        message: name,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 3),
          decoration: BoxDecoration(
            color: set ? const Color(0xFF2A1414) : Glass.ground,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: set ? Glass.led : Glass.border),
          ),
          // One line whatever the language: a long flag name shrinks.
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: '$letter ${set ? 1 : 0}',
                    style: const TextStyle(
                      fontFamily: Glass.mono,
                      fontWeight: FontWeight.w700,
                      color: Glass.text,
                    ),
                  ),
                  if (named)
                    TextSpan(
                      text: '  $name',
                      style: const TextStyle(color: Glass.muted),
                    ),
                ],
              ),
              textAlign: TextAlign.center,
              maxLines: 1,
              style: const TextStyle(fontSize: 12),
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.only(left: 28),
      child: GlassPanel(
        padding: const EdgeInsets.fromLTRB(14, 7, 14, 8),
        borderColor: switch (role) {
          BusRole.drive => Glass.drive,
          BusRole.read => Glass.read,
          BusRole.count => Glass.count,
          BusRole.idle => null,
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Text(t.flags, style: Glass.panelTitle),
                const SizedBox(width: 12),
                flag('C', cpu.carryFlag, t.carry),
                const SizedBox(width: 8),
                flag('Z', cpu.zeroFlag, t.zero),
                if (cpu.interrupts) ...[
                  const SizedBox(width: 8),
                  flag('I', cpu.interruptFlag, t.interruptFlag),
                ],
              ],
            ),
            const SizedBox(height: 5),
            // Kept or latched sits under the chips, leaving them the width.
            Row(
              children: [
                Expanded(
                  child: Text(
                    cpu.interrupts
                        ? _interruptStatus(cpu)
                        : t.flagsDecide(
                            cpu.mode == CpuMode.classic
                                ? 'JC, JZ'
                                : 'JC, JZ, JNC, JNZ',
                          ),
                    style: const TextStyle(fontSize: 11, color: Glass.muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                RoleLabel(role: role, idle: t.kept, countText: t.latched),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// What the person running the program sees: the output register as a
/// big decimal number, and every value output so far.
class DisplayPanel extends StatelessWidget {
  final Cpu cpu;
  final List<int> outputs;
  final bool active;

  const DisplayPanel({
    super.key,
    required this.cpu,
    required this.outputs,
    required this.active,
  });

  static const _pink = Color(0xFFFFB3B3);
  static const _rose = Color(0xFFC9A3A3);
  static const _shell = Color(0xFFFFD9D9);

  /// Most numbers the history lists; two lines hold fewer, and the oldest
  /// give way to an ellipsis.
  static const int _kept = 48;

  /// Characters of text kept: the latest end must stay in view, so no more
  /// than two lines hold even at the narrowest board.
  static const int _keptText = 20;

  @override
  Widget build(BuildContext context) {
    final value = cpu.outputRegister;
    final printable =
        outputs.isNotEmpty && outputs.every((v) => Glass.char(v) != null);
    final t = tBoard;
    final count = outputs.isEmpty ? null : t.valueCount(outputs.length);

    return Semantics(
      label: t.displaySemantics(value),
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
        decoration: BoxDecoration(
          gradient: const RadialGradient(
            center: Alignment.topCenter,
            radius: 1.6,
            colors: [Color(0xFF1E1112), Color(0xFF120B0C)],
          ),
          borderRadius: BorderRadius.circular(Glass.radius),
          border: Border.all(
            color: active ? Glass.read : const Color(0xFF6A2B2B),
          ),
          boxShadow: [
            BoxShadow(
              color: Glass.led.withValues(alpha: 0.12),
              spreadRadius: 1,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Text(
                  t.display,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: _pink,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  t.port(0),
                  style: const TextStyle(fontSize: 11, color: _rose),
                ),
                const Spacer(),
                if (count != null)
                  Text(
                    count,
                    style: const TextStyle(fontSize: 11, color: _rose),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0606),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF3A1A1A)),
                  ),
                  child: Text(
                    value.toString().padLeft(3, '0'),
                    style: TextStyle(
                      fontFamily: Glass.mono,
                      fontSize: 40,
                      height: 1.1,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 3,
                      color: Glass.led,
                      shadows: [
                        Shadow(
                          color: Glass.led.withValues(alpha: 0.55),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(child: _history(printable)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Everything output so far, beside the number: text as it was written
  /// (its latest end kept), numbers newest first.
  Widget _history(bool printable) {
    if (outputs.isEmpty) {
      return Text(
        tBoard.displayEmpty,
        style: const TextStyle(fontSize: 11, height: 1.5, color: _rose),
      );
    }
    const valueStyle = TextStyle(
      fontFamily: Glass.mono,
      fontSize: 14,
      height: 1.45,
      color: _shell,
    );
    const latestStyle = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w700,
    );

    final InlineSpan values;
    if (printable) {
      final cut = outputs.length > _keptText;
      final tail = cut ? outputs.sublist(outputs.length - _keptText) : outputs;
      values = TextSpan(
        children: [
          if (cut) const TextSpan(text: '…'),
          TextSpan(text: String.fromCharCodes(tail.take(tail.length - 1))),
          TextSpan(text: String.fromCharCode(tail.last), style: latestStyle),
        ],
      );
    } else {
      final newest = outputs.reversed.take(_kept).toList();
      values = TextSpan(
        children: [
          TextSpan(text: '${newest.first}', style: latestStyle),
          for (final v in newest.skip(1)) TextSpan(text: '  $v'),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          printable ? tBoard.asText : tBoard.newestFirst,
          style: const TextStyle(fontSize: 11, color: _rose),
        ),
        Text.rich(
          values,
          style: valueStyle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }
}
