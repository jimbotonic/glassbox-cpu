import '../assembler.dart';
import '../cpu_mode.dart';
import '../opcode.dart';

/// The ports the program's `OUT port` and `IN port` instructions name.
///
/// Walks the instructions from address 0, stepping over `.db` bytes, so a
/// data byte that happens to equal an IN or OUT opcode is not mistaken for
/// one. Plain `OUT` (the display) is not a device port and is not listed.
Set<int> portsUsed(AssemblyResult program, CpuMode mode) {
  final code = program.machineCode;
  final ports = <int>{};
  var address = 0;
  while (address < code.length) {
    if (program.dataAddresses.contains(address)) {
      address++;
      continue;
    }
    final op = Opcode.decode(code[address], mode);
    if ((op == Opcode.outPort || op == Opcode.inPort) &&
        address + 1 < code.length) {
      ports.add(code[address + 1]);
    }
    address += op.sizeIn(mode);
  }
  return ports;
}
