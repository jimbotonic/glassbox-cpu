import 'io_ports.dart';
import '../../l10n/board_strings.dart';

/// A 16x16 LED matrix with two ways in.
///
/// The 8x8 interface, for the first programs, draws a row at a time; each
/// of its pixels lights a 2x2 block of LEDs:
///
/// * [rowPort]: selects the row (0-7) the next data byte goes to.
/// * [dataPort]: the selected row's 8 pixels, bit 7 on the left;
///   afterwards the matrix moves to the next row, so eight writes fill the
///   picture.
///
/// The 16x16 interface treats the LEDs as 32 bytes of video memory, read
/// left to right and top to bottom: byte n holds LEDs 8n to 8n+7, so LED
/// `row*16 + column` is in byte `(row*16 + column) >> 3`, at bit
/// `7 - column % 8`. Each row takes two bytes, left half first.
///
/// * [addressPort]: selects the byte (0-31) the next pixel byte goes to.
/// * [pixelPort]: the selected byte's 8 LEDs, bit 7 on the left;
///   afterwards the matrix moves to the next byte.
///
/// An LED is lit when either interface lights it. Reading a data port
/// returns the selected byte of that interface, without moving on.
class LedMatrix extends IoDevice {
  LedMatrix({
    required this.rowPort,
    required this.dataPort,
    this.addressPort,
    this.pixelPort,
  }) : assert((addressPort == null) == (pixelPort == null));

  final int rowPort;
  final int dataPort;

  /// Ports of the 16x16 interface, or null on a matrix without one.
  final int? addressPort;
  final int? pixelPort;

  /// Rows and columns of the 8x8 interface.
  static const int size = 8;

  /// Rows and columns of LEDs.
  static const int ledSize = 16;

  /// Bytes of the 16x16 interface: two per row.
  static const int videoBytes = ledSize * ledSize ~/ 8;

  /// Pixels of each row of the 8x8 interface, bit 7 = leftmost column.
  List<int> get rows => List.unmodifiable(_rows);
  final List<int> _rows = List.filled(size, 0);

  /// Row the next 8x8 data byte is written to.
  int get selectedRow => _row;
  int _row = 0;

  /// The 32 bytes of the 16x16 interface.
  List<int> get video => List.unmodifiable(_video);
  final List<int> _video = List.filled(videoBytes, 0);

  /// Byte the next 16x16 pixel byte is written to.
  int get selectedByte => _byte;
  int _byte = 0;

  /// Whether the program has used the 16x16 interface since the last
  /// reset.
  bool get usedVideo => _usedVideo;
  bool _usedVideo = false;

  @override
  String get name => tBoard.ledMatrix;

  @override
  List<int> get ports => [
    rowPort,
    dataPort,
    if (addressPort != null) addressPort!,
    if (pixelPort != null) pixelPort!,
  ];

  /// Whether [port] belongs to the 16x16 interface.
  bool isVideoPort(int port) => port == addressPort || port == pixelPort;

  @override
  String portName(int port) => port == rowPort
      ? tBoard.matrixRowPort
      : port == dataPort
      ? tBoard.matrixDataPort
      : port == addressPort
      ? tBoard.matrixAddressPort
      : tBoard.matrixPixelPort;

  @override
  String portRole(int port) => port == rowPort
      ? tBoard.rowRole
      : port == addressPort
      ? tBoard.addressRole
      : tBoard.dataRole;

  /// Whether pixel [row], [column] (0 = left) of the 8x8 interface is on.
  bool isLit(int row, int column) => (_rows[row] >> (7 - column)) & 1 == 1;

  /// Whether LED [row], [column] (0-15, 0 = left) of the 16x16 interface
  /// is on.
  bool isVideoLit(int row, int column) {
    final cell = row * ledSize + column;
    return (_video[cell >> 3] >> (7 - cell % 8)) & 1 == 1;
  }

  /// Whether LED [row], [column] (0-15) is lit, by either interface.
  bool isLedLit(int row, int column) =>
      isVideoLit(row, column) || isLit(row >> 1, column >> 1);

  @override
  void write(int port, int value) {
    if (port == rowPort) {
      _row = value % size;
    } else if (port == dataPort) {
      _rows[_row] = value;
      _row = (_row + 1) % size;
    } else if (port == addressPort) {
      _byte = value % videoBytes;
      _usedVideo = true;
    } else {
      _video[_byte] = value;
      _byte = (_byte + 1) % videoBytes;
      _usedVideo = true;
    }
  }

  @override
  int read(int port) {
    if (port == rowPort) return _row;
    if (port == dataPort) return _rows[_row];
    if (port == addressPort) return _byte;
    return _video[_byte];
  }

  @override
  List<(int, int)> replay() => [
    for (int r = 0; r < size; r++) ...[(rowPort, r), (dataPort, _rows[r])],
    (rowPort, _row),
    if (_usedVideo) ...[
      (addressPort!, 0),
      for (final b in _video) (pixelPort!, b),
      (addressPort!, _byte),
    ],
  ];

  @override
  void reset() {
    _rows.fillRange(0, size, 0);
    _row = 0;
    _video.fillRange(0, videoBytes, 0);
    _byte = 0;
    _usedVideo = false;
  }

  @override
  Object? save() => (
    List<int>.unmodifiable(_rows),
    _row,
    List<int>.unmodifiable(_video),
    _byte,
    _usedVideo,
  );

  @override
  void restore(Object? state) {
    final (rows, row, video, byte, usedVideo) =
        state as (List<int>, int, List<int>, int, bool);
    _rows.setAll(0, rows);
    _row = row;
    _video.setAll(0, video);
    _byte = byte;
    _usedVideo = usedVideo;
  }
}
