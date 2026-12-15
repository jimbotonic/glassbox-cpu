import 'io_ports.dart';
import '../../l10n/board_strings.dart';

/// A display and keyboard after the Apollo Guidance Computer's DSKY, on
/// four ports.
///
/// - [cellPort]: OUT picks one of the 24 digits ([cells]): PROG 0-1, VERB
///   2-3, NOUN 4-5, then R1 6-11, R2 12-17 and R3 18-23, each register a
///   sign and five digits. IN reads the digit picked.
/// - [dataPort]: OUT writes `'0'`-`'9'`, `'+'`, `'-'` or a blank to that
///   digit and moves to the next, wrapping from 23 to 0. IN reads it.
/// - [lampPort]: OUT sets the eight lamps, bit 7 to bit 0 as in [lamps].
/// - [keyPort]: IN returns the last key pressed ([keys]), then forgets
///   it; 0 when none waits. OUT sets the mode: bit 0 lights COMP ACTY,
///   bit 1 flashes VERB and NOUN, bit 2 lets a waiting key ask for an
///   interrupt, and bit 7 blanks every digit and picks digit 0.
class Dsky extends IoDevice {
  Dsky({
    required this.cellPort,
    required this.dataPort,
    required this.lampPort,
    required this.keyPort,
  });

  final int cellPort;
  final int dataPort;
  final int lampPort;
  final int keyPort;

  /// Digits on the display.
  static const int cells = 24;

  /// First digit of PROG, VERB, NOUN, R1, R2 and R3.
  static const int prog = 0, verb = 2, noun = 4, r1 = 6, r2 = 12, r3 = 18;

  /// Lamp names, bit 0 first.
  static const List<String> lamps = [
    'UPLINK ACTY',
    'NO ATT',
    'KEY REL',
    'OPR ERR',
    'TEMP',
    'GIMBAL LOCK',
    'PROG',
    'RESTART',
  ];

  /// Keys and the code IN reads for each.
  static const Map<String, String> keys = {
    'VERB': 'V',
    'NOUN': 'N',
    '+': '+',
    '−': '-',
    '0': '0',
    '1': '1',
    '2': '2',
    '3': '3',
    '4': '4',
    '5': '5',
    '6': '6',
    '7': '7',
    '8': '8',
    '9': '9',
    'CLR': 'C',
    'PRO': 'P',
    'KEY REL': 'K',
    'ENTR': 'E',
    'RSET': 'R',
  };

  static const int _blank = 0x20;
  static const int _clear = 0x80;

  final List<int> _digits = List.filled(cells, _blank);
  int _cell = 0;
  int _lamps = 0;
  int _mode = 0;
  final List<int> _queue = [];

  /// How many presses can wait to be read; more are dropped.
  static const int queueSize = 8;

  /// Character code at digit [index].
  int digit(int index) => _digits[index];

  /// The characters of [count] digits from [start], blanks as spaces.
  String text(int start, int count) => String.fromCharCodes([
    for (int i = start; i < start + count; i++) _shown(_digits[i]),
  ]);

  static int _shown(int code) =>
      (code >= 0x30 && code <= 0x39) || code == 0x2B || code == 0x2D
      ? code
      : _blank;

  /// The digit the next data write goes to.
  int get cell => _cell;

  int get lampBits => _lamps;
  bool lampOn(int bit) => (_lamps >> bit) & 1 == 1;

  bool get compActy => _mode & 1 != 0;
  bool get flashing => _mode & 2 != 0;
  bool get interruptEnabled => _mode & 4 != 0;

  /// Code of the next key `IN` reads, or null.
  int? get pending => _queue.isEmpty ? null : _queue.first;

  /// Codes of the keys waiting to be read, oldest first.
  List<int> get queued => List.unmodifiable(_queue);

  @override
  bool get interruptRequest => interruptEnabled && _queue.isNotEmpty;

  @override
  String get name => tBoard.dsky;

  @override
  List<int> get ports => [cellPort, dataPort, lampPort, keyPort];

  @override
  String portName(int port) {
    final t = tBoard;
    if (port == cellPort) return t.dskyCellPort;
    if (port == dataPort) return t.dskyDataPort;
    if (port == lampPort) return t.dskyLampPort;
    return t.dskyKeyPort;
  }

  @override
  String portRole(int port) {
    final t = tBoard;
    if (port == cellPort) return t.digitRole;
    if (port == dataPort) return t.dataRole;
    if (port == lampPort) return t.lampsRole;
    return t.keysRole;
  }

  /// The user presses [key], one of [keys]' names. It waits behind the
  /// keys not yet read; with [queueSize] waiting, it is dropped.
  void press(String key) {
    final code = keys[key];
    assert(code != null, 'Unknown key $key');
    if (_queue.length < queueSize) _queue.add(code!.codeUnitAt(0));
  }

  @override
  void write(int port, int value) {
    if (port == cellPort) {
      _cell = value % cells;
    } else if (port == dataPort) {
      _digits[_cell] = value;
      _cell = (_cell + 1) % cells;
    } else if (port == lampPort) {
      _lamps = value;
    } else if (port == keyPort) {
      if (value & _clear != 0) {
        _digits.fillRange(0, cells, _blank);
        _cell = 0;
      }
      _mode = value & 0x07;
    }
  }

  @override
  int read(int port) {
    if (port == keyPort) return _queue.isEmpty ? 0 : _queue.removeAt(0);
    return peek(port);
  }

  @override
  int peek(int port) {
    if (port == cellPort) return _cell;
    if (port == dataPort) return _digits[_cell];
    if (port == lampPort) return _lamps;
    return pending ?? 0;
  }

  @override
  void reset() {
    _digits.fillRange(0, cells, _blank);
    _cell = 0;
    _lamps = 0;
    _mode = 0;
    _queue.clear();
  }

  @override
  List<(int, int)> replay() => [
    if (_digits.any((d) => d != _blank)) ...[
      (cellPort, 0),
      for (final d in _digits) (dataPort, d),
    ],
    if (_cell != 0) (cellPort, _cell),
    if (_lamps != 0) (lampPort, _lamps),
    if (_mode != 0) (keyPort, _mode),
  ];

  @override
  Object? save() => (List.of(_digits), _cell, _lamps, _mode, List.of(_queue));

  @override
  void restore(Object? state) {
    final (digits, cell, lamps, mode, queue) =
        state! as (List<int>, int, int, int, List<int>);
    _digits.setAll(0, digits);
    _cell = cell;
    _lamps = lamps;
    _mode = mode;
    _queue
      ..clear()
      ..addAll(queue);
  }
}
