import 'io_ports.dart';
import '../../l10n/board_strings.dart';

/// A 4x4 keypad on one input port.
///
/// Reading [port] returns the ASCII code of the oldest key not yet read,
/// so each press is read once and in order; with no key waiting it returns
/// 0. Up to [queueSize] presses wait, so keys typed faster than the
/// program reads them are not lost. ASCII codes can go straight to the
/// LCD's data port.
///
/// Writing 1 to [port] makes the keypad ask for an interrupt while a key
/// waits; writing 0 stops it. The request goes when `IN` reads the key.
class Keypad extends IoDevice {
  Keypad({required this.port});

  final int port;

  /// Key labels as laid out on the pad, row by row.
  static const List<String> layout = [
    '1', '2', '3', 'A', //
    '4', '5', '6', 'B',
    '7', '8', '9', 'C',
    '*', '0', '#', 'D',
  ];

  /// How many presses can wait to be read; more are dropped.
  static const int queueSize = 8;

  /// ASCII code of the next key `IN` reads, or null.
  int? get pending => _queue.isEmpty ? null : _queue.first;

  /// Codes of the keys waiting to be read, oldest first.
  List<int> get queued => List.unmodifiable(_queue);
  final List<int> _queue = [];

  /// Whether a waiting key asks for an interrupt (`OUT 5` with 1).
  bool get interruptEnabled => _interruptEnabled;
  bool _interruptEnabled = false;

  @override
  bool get interruptRequest => _interruptEnabled && _queue.isNotEmpty;

  @override
  String get name => tBoard.keypad;

  @override
  List<int> get ports => [port];

  @override
  String portName(int port) => tBoard.keypadPort;

  /// The user presses [key], one of [layout]. It waits behind the keys
  /// not yet read; with [queueSize] waiting, it is dropped.
  void press(String key) {
    assert(layout.contains(key), 'Unknown key $key');
    if (_queue.length < queueSize) _queue.add(key.codeUnitAt(0));
  }

  @override
  void write(int port, int value) => _interruptEnabled = value != 0;

  @override
  int read(int port) => _queue.isEmpty ? 0 : _queue.removeAt(0);

  @override
  int peek(int port) => pending ?? 0;

  @override
  void reset() {
    _queue.clear();
    _interruptEnabled = false;
  }

  @override
  Object? save() => (List.of(_queue), _interruptEnabled);

  @override
  void restore(Object? state) {
    final (queue, enabled) = state! as (List<int>, bool);
    _queue
      ..clear()
      ..addAll(queue);
    _interruptEnabled = enabled;
  }
}
