import '../../core/control_word.dart';
import '../../core/cpu_mode.dart';
import '../../l10n/app_strings.dart';
import '../theme/glass.dart';

/// Control signals grouped by what they do, for the microcode panel.
class SignalGroup {
  final SignalGroupKind kind;
  final BusRole role;
  final List<ControlWord> signals;

  const SignalGroup(this.kind, this.role, this.signals);

  /// Name in the current language, e.g. `Drive bus`.
  String get name {
    final t = tApp;
    return switch (kind) {
      SignalGroupKind.drive => t.groupDrive,
      SignalGroupKind.read => t.groupRead,
      SignalGroupKind.counters => t.groupCounters,
      SignalGroupKind.alu => t.groupAlu,
      SignalGroupKind.control => t.groupControl,
    };
  }
}

/// What a group of signals does.
enum SignalGroupKind { drive, read, counters, alu, control }

const List<SignalGroup> _allGroups = [
  SignalGroup(SignalGroupKind.drive, BusRole.drive, [
    ControlWord.co,
    ControlWord.ro,
    ControlWord.io,
    ControlWord.ao,
    ControlWord.bo,
    ControlWord.spo,
    ControlWord.so,
    ControlWord.dout,
    ControlWord.to,
    ControlWord.fo,
    ControlWord.vo,
  ]),
  SignalGroup(SignalGroupKind.read, BusRole.read, [
    ControlWord.mi,
    ControlWord.ri,
    ControlWord.ii,
    ControlWord.ai,
    ControlWord.bi,
    ControlWord.oi,
    ControlWord.j,
    ControlWord.pi,
    ControlWord.di,
    ControlWord.ti,
    ControlWord.fb,
  ]),
  SignalGroup(SignalGroupKind.counters, BusRole.count, [
    ControlWord.ce,
    ControlWord.spInc,
    ControlWord.spDec,
  ]),
  SignalGroup(SignalGroupKind.alu, BusRole.count, [
    ControlWord.su,
    ControlWord.an,
    ControlWord.or,
    ControlWord.xr,
    ControlWord.sl,
    ControlWord.sr,
    ControlWord.fi,
  ]),
  SignalGroup(SignalGroupKind.control, BusRole.count, [
    ControlWord.hlt,
    ControlWord.ie,
    ControlWord.id,
  ]),
];

/// The groups, keeping only the signals wired up in [mode], with or
/// without [interrupts].
List<SignalGroup> signalGroups(CpuMode mode, {bool interrupts = false}) {
  final wired = ControlWord.forMode(mode, interrupts: interrupts).toSet();
  return [
    for (final g in _allGroups)
      SignalGroup(g.kind, g.role, g.signals.where(wired.contains).toList()),
  ];
}

/// Role of one signal: drives the bus, reads it, or does something else.
BusRole signalRole(ControlWord signal) {
  for (final g in _allGroups) {
    if (g.signals.contains(signal)) return g.role;
  }
  return BusRole.count;
}

/// Short note on what a control word does, e.g. `RAM → A, PC + 1`.
String wordNote(int word) {
  final t = tApp;
  if (word == 0) return t.noteNothing;
  bool on(ControlWord s) => s.isActive(word);
  final source = on(ControlWord.co)
      ? 'PC'
      : on(ControlWord.ro)
      ? 'RAM'
      : on(ControlWord.io)
      ? 'IR'
      : on(ControlWord.ao)
      ? 'A'
      : on(ControlWord.bo)
      ? 'B'
      : on(ControlWord.spo)
      ? 'SP'
      : on(ControlWord.so)
      ? 'ALU'
      : on(ControlWord.dout)
      ? t.noteDevice
      : on(ControlWord.to)
      ? 'TIMER'
      : on(ControlWord.fo)
      ? 'FLAGS'
      : on(ControlWord.vo)
      ? t.noteVector
      : null;
  final readers = [
    if (on(ControlWord.mi)) 'MAR',
    if (on(ControlWord.ri)) 'RAM',
    if (on(ControlWord.ii)) 'IR',
    if (on(ControlWord.ai)) 'A',
    if (on(ControlWord.bi)) 'B',
    if (on(ControlWord.oi)) 'OUT',
    if (on(ControlWord.j)) 'PC',
    if (on(ControlWord.pi)) 'PORT',
    if (on(ControlWord.di)) t.noteDevice,
    if (on(ControlWord.ti)) 'TIMER',
    if (on(ControlWord.fb)) 'FLAGS',
  ];
  return [
    if (source != null)
      '$source → ${readers.isEmpty ? t.bus : readers.join(', ')}',
    if (on(ControlWord.ce)) 'PC + 1',
    if (on(ControlWord.spInc)) 'SP + 1',
    if (on(ControlWord.spDec)) 'SP − 1',
    if (on(ControlWord.fi)) t.noteFlags,
    if (on(ControlWord.hlt)) t.noteHalt,
    if (on(ControlWord.ie)) 'I = 1',
    if (on(ControlWord.id)) 'I = 0',
  ].join(', ');
}
