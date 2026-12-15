import 'package:flutter_8_bit_cpu_simulator/core/assembler.dart';
import 'package:flutter_8_bit_cpu_simulator/core/builtin_program_list.dart';
import 'package:flutter_8_bit_cpu_simulator/core/cpu_mode.dart';
import 'package:flutter_8_bit_cpu_simulator/core/io/ports_used.dart';
import 'package:flutter_test/flutter_test.dart';

Set<int> used(String source) => portsUsed(
  Assembler(mode: CpuMode.extended).assembleWithSourceMap(source),
  CpuMode.extended,
);

void main() {
  test('OUT and IN ports are found; plain OUT is not a device', () {
    expect(used('OUT\nOUT 2\nIN 5\nOUT 3\nHLT'), {2, 3, 5});
  });

  test('a data byte equal to an OUT opcode is not an instruction', () {
    // 0x18 is OUT port: as data it must not make 0x04 a port.
    expect(used('HLT\nd: .db 0x18, 4'), isEmpty);
  });

  test('the new programs show only the devices they use', () {
    Set<int> of(String name) {
      final p = BuiltinProgramList.getByName(name)!;
      return portsUsed(
        Assembler(mode: p.mode).assembleWithSourceMap(p.code),
        p.mode,
      );
    }

    expect(of('Bubble sort (self-modifying)'), {3, 4});
    expect(of('Binary to decimal (LCD)'), {1, 2});
    expect(of('Code lock (keypad)'), {1, 2, 5});
  });
}
