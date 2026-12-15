import '../../audio/buzzer_sound.dart';
import '../../audio/tone.dart';
import '../../core/io/buzzer.dart';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../core/control_word.dart';
import '../../core/cpu.dart';
import '../../core/io/dsky.dart';
import '../../core/io/io_ports.dart';
import '../../core/io/keypad.dart';
import '../../core/io/led_matrix.dart';
import '../../core/io/text_lcd.dart';
import '../hardware/hardware_controller.dart';
import '../hardware/hardware_dialog.dart';
import '../../l10n/board_strings.dart';
import '../theme/glass.dart';
import 'dsky_view.dart';
import 'glass_widgets.dart';

/// The devices on the I/O ports, drawn as the hardware would look. A card
/// lights up in the bus colours when the CPU writes (DI, orange) or reads
/// (DO, blue) one of its ports.
class DevicesPanel extends StatelessWidget {
  final Cpu cpu;

  /// The user pressed a keypad key.
  final ValueChanged<String> onKey;

  /// The user pressed a DSKY key, by its name in [Dsky.keys].
  final ValueChanged<String> onDskyKey;

  /// The link to a real board mirroring these devices.
  final HardwareController hardware;

  /// The ports the loaded program names in IN and OUT, or null when no
  /// program is assembled: then every device shows.
  final Set<int>? usedPorts;

  /// Whether the panel fills a column of bounded height: the LED matrix
  /// then takes the height the other devices leave.
  final bool fill;

  /// What the loaded program's keypad keys do, shown on them.
  final Map<String, String> keyHints;

  /// Whether devices the program does not use show too. Shared by every
  /// panel, so the choice survives the panel moving beside or under the
  /// datapath.
  static final showAll = ValueNotifier<bool>(false);

  const DevicesPanel({
    super.key,
    required this.cpu,
    required this.onKey,
    required this.onDskyKey,
    required this.hardware,
    this.usedPorts,
    this.fill = false,
    this.keyHints = const {},
  });

  /// What [device] does on the bus during the step just executed.
  BusRole _role(IoDevice device) {
    if (cpu.executedStep == null) return BusRole.idle;
    if (!device.ports.contains(cpu.portRegister)) return BusRole.idle;
    if (ControlWord.dout.isActive(cpu.controlWord)) return BusRole.drive;
    if (ControlWord.di.isActive(cpu.controlWord)) return BusRole.read;
    return BusRole.idle;
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: showAll,
    builder: (context, all, _) => _build(context, all),
  );

  Widget _build(BuildContext context, bool all) {
    final io = cpu.io;
    final used = usedPorts;
    // A device shows when the program uses one of its ports.
    T? shown<T extends IoDevice>() {
      final device = io.device<T>();
      if (device == null || all || used == null) return device;
      return device.ports.any(used.contains) ? device : null;
    }

    final lcd = shown<TextLcd>();
    final matrix = shown<LedMatrix>();
    final keypad = shown<Keypad>();
    final buzzer = shown<Buzzer>();
    final dsky = shown<Dsky>();
    final t = tBoard;
    final hidden =
        used != null &&
        [
          io.device<TextLcd>(),
          io.device<LedMatrix>(),
          io.device<Keypad>(),
          io.device<Buzzer>(),
          io.device<Dsky>(),
        ].any((d) => d != null && !d.ports.any(used.contains));

    // The matrix shows the interface the program draws through.
    final video =
        matrix != null &&
        (matrix.usedVideo ||
            (used != null &&
                [matrix.addressPort, matrix.pixelPort].any(used.contains)));
    final lcdCard = lcd == null
        ? null
        : _DeviceCard(
            device: lcd,
            role: _role(lcd),
            child: _LcdView(lcd: lcd),
          );
    final keypadCard = keypad == null
        ? null
        : _DeviceCard(
            device: keypad,
            role: _role(keypad),
            child: _KeypadView(keypad: keypad, onKey: onKey, hints: keyHints),
          );
    final buzzerCard = buzzer == null
        ? null
        : _DeviceCard(
            device: buzzer,
            role: _role(buzzer),
            child: _BuzzerView(buzzer: buzzer),
          );
    // The full DSKY when it has the column to itself; the compact one
    // beside other devices, or under the datapath.
    final dskyCard = dsky == null
        ? null
        : _DeviceCard(
            device: dsky,
            role: _role(dsky),
            child: DskyView(
              dsky: dsky,
              onKey: onDskyKey,
              compact: !fill || matrix != null || lcd != null || keypad != null,
            ),
          );
    final small = [?lcdCard, ?keypadCard, ?buzzerCard, ?dskyCard];
    // In a filled column: the LCD and the DSKY on their own rows, the
    // keypad and the buzzer side by side, the buzzer taking the width the
    // keypad leaves.
    final fillRows = <Widget>[
      ?lcdCard,
      ?dskyCard,
      if (keypadCard != null && buzzerCard != null)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            keypadCard,
            const SizedBox(width: 12),
            Expanded(child: buzzerCard),
          ],
        )
      else if (keypadCard != null || matrix == null)
        ?keypadCard ?? buzzerCard,
    ];
    // Without the keypad, the buzzer sits beside the matrix.
    final buzzerBesideMatrix =
        keypadCard == null && buzzerCard != null && matrix != null;
    final matrixCard = matrix == null
        ? null
        : _DeviceCard(
            device: matrix,
            role: _role(matrix),
            ports: video
                ? [matrix.addressPort!, matrix.pixelPort!]
                : [matrix.rowPort, matrix.dataPort],
            stretch: fill,
            child: _MatrixView(matrix: matrix, video: video, fill: fill),
          );

    return GlassPanel(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
        children: [
          // The note gives way first, then the title gets smaller: the
          // header fits the 400 px devices column in every language.
          TitleRow(
            name: Text(t.ioDevices, style: Glass.panelTitle),
            role: Text(
              t.ioDevicesNote,
              style: Glass.note,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            value: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hidden) ...[
                  GlassButton(
                    icon: all
                        ? FluentIcons.eye_off_24_regular
                        : FluentIcons.eye_24_regular,
                    height: 32,
                    tooltip: all
                        ? t.devicesShowUsedTooltip
                        : t.devicesShowAllTooltip,
                    onPressed: () => showAll.value = !all,
                  ),
                  const SizedBox(width: 6),
                ],
                _HardwareButton(hardware: hardware),
              ],
            ),
          ),
          const SizedBox(height: 12),
          if (small.isEmpty && matrixCard == null)
            Text(t.devicesNoneUsed, style: Glass.note)
          else if (fill) ...[
            // The LCD, then the keypad with the buzzer beside it, then
            // the matrix in all the height left.
            for (final (i, row) in fillRows.indexed) ...[
              if (i > 0) const SizedBox(height: 12),
              row,
            ],
            if (matrixCard != null) ...[
              if (fillRows.isNotEmpty) const SizedBox(height: 12),
              Expanded(
                child: buzzerBesideMatrix
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: matrixCard),
                          const SizedBox(width: 12),
                          SizedBox(width: 150, child: buzzerCard),
                        ],
                      )
                    : matrixCard,
              ),
            ],
          ] else
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [...small, ?matrixCard],
            ),
        ],
      ),
    );
  }
}

/// Shows whether a real board mirrors the devices; opens the dialog.
class _HardwareButton extends StatelessWidget {
  final HardwareController hardware;

  const _HardwareButton({required this.hardware});

  @override
  Widget build(BuildContext context) {
    final bridge = hardware.bridge;
    final connected = hardware.connected;
    final t = tBoard;
    final label = connected
        ? t.boardButton(bridge.board!.board)
        : hardware.busy
        ? t.connecting
        : t.realHardware;
    return GlassButton(
      label: label,
      height: 32,
      tooltip: connected
          ? t.mirroredTo(bridge.link!.description)
          : t.mirrorTooltip,
      fill: connected ? Glass.okText.withValues(alpha: 0.12) : null,
      foreground: connected ? Glass.okText : null,
      onPressed: () => showHardwareDialog(context, hardware),
    );
  }
}

class _DeviceCard extends StatelessWidget {
  final IoDevice device;
  final BusRole role;
  final Widget child;

  /// The ports to name, when not all of the device's: the matrix names
  /// the interface in use.
  final List<int>? ports;

  /// Whether the card takes the width and height it is given, its
  /// [child] the height left under the header; otherwise it is as small
  /// as its content.
  final bool stretch;

  const _DeviceCard({
    required this.device,
    required this.role,
    required this.child,
    this.ports,
    this.stretch = false,
  });

  /// `1–2` for consecutive ports, `3–4, 7–8` for two runs.
  static String _portRuns(List<int> ports) {
    final runs = <String>[];
    var start = ports.first, end = ports.first;
    for (final p in ports.skip(1)) {
      if (p == end + 1) {
        end = p;
        continue;
      }
      runs.add(start == end ? '$start' : '$start–$end');
      start = end = p;
    }
    runs.add(start == end ? '$start' : '$start–$end');
    return runs.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final ports = this.ports ?? device.ports;
    final t = tBoard;
    final portText = ports.length == 1
        ? t.devicePort(ports.first, device.portName(ports.first))
        : t.devicePorts(
            _portRuns(ports),
            [for (final p in ports) device.portRole(p)].join(', '),
          );
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: stretch ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(device.name.toUpperCase(), style: Glass.panelTitle),
            const SizedBox(width: 16),
            const Spacer(),
            RoleLabel(role: role),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          portText,
          style: const TextStyle(fontSize: 11, color: Glass.dim),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 10),
        stretch ? Expanded(child: child) : child,
      ],
    );
    return GlassPanel(
      role: role,
      color: Glass.sunken,
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      child: stretch ? content : IntrinsicWidth(child: content),
    );
  }
}

// ------------------------------------------------------------------ LCD

class _LcdView extends StatelessWidget {
  final TextLcd lcd;

  const _LcdView({required this.lcd});

  static const double _cellW = 17;
  static const double _cellH = 27;
  static const _screenOn = Color(0xFF9DB33A);
  static const _screenOff = Color(0xFF3E471C);
  static const _cellOn = Color(0xFF93A934);
  static const _ink = Color(0xFF1C2608);

  String _status() {
    final t = tBoard;
    if (!lcd.displayOn) return t.lcdOff;
    final where = lcd.addressingCgram
        ? 'CGRAM 0x${lcd.address.toRadixString(16).toUpperCase().padLeft(2, '0')}'
        : t.lcdCursor(Glass.hex2(lcd.address));
    return '$where · ${lcd.moveRight ? t.writesRight : t.writesLeft}'
        '${lcd.displayShift == 0 ? '' : ' · ${t.shifted(lcd.displayShift)}'}';
  }

  @override
  Widget build(BuildContext context) {
    final on = lcd.displayOn;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label:
              'LCD: ${[
                for (int r = 0; r < TextLcd.rows; r++) String.fromCharCodes([for (int c = 0; c < TextLcd.columns; c++) lcd.charAt(r, c)]).trimRight(),
              ].join(' / ')}',
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF14200E),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF2B3A1E)),
            ),
            child: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: on ? _screenOn : _screenOff,
                borderRadius: BorderRadius.circular(3),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (int r = 0; r < TextLcd.rows; r++)
                    Padding(
                      padding: EdgeInsets.only(top: r == 0 ? 0 : 3),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          for (int c = 0; c < TextLcd.columns; c++)
                            Padding(
                              padding: EdgeInsets.only(left: c == 0 ? 0 : 2),
                              child: _cell(r, c, on),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _status(),
          style: Glass.code.copyWith(fontSize: 11, color: Glass.muted),
        ),
      ],
    );
  }

  Widget _cell(int row, int column, bool on) {
    final code = lcd.charAt(row, column);
    final cursor = on && lcd.cursorColumn(row) == column;
    Widget? glyph;
    if (on) {
      glyph = code < 0x10
          ? CustomPaint(
              size: const Size(_cellW - 3, _cellH - 6),
              painter: _GlyphPainter(lcd.customGlyph(code), _ink),
            )
          : Text(
              lcdCharacter(code),
              style: const TextStyle(
                fontFamily: Glass.mono,
                fontSize: 17,
                height: 1,
                fontWeight: FontWeight.w600,
                color: _ink,
              ),
            );
    }
    return Container(
      width: _cellW,
      height: _cellH,
      color: on ? _cellOn : null,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (cursor && lcd.blinkOn)
            Container(color: _ink.withValues(alpha: 0.75)),
          if (glyph != null) glyph,
          if (cursor && lcd.cursorOn)
            Positioned(
              left: 1,
              right: 1,
              bottom: 1,
              child: Container(height: 2, color: _ink),
            ),
        ],
      ),
    );
  }
}

/// Character of HD44780 code [code] in the common A00 (Japanese) ROM:
/// ASCII from 0x20 to 0x7D, then ¥ for `\`, arrows, katakana and symbols.
/// Codes 0x00-0x0F are custom characters and are drawn from CGRAM.
String lcdCharacter(int code) {
  if (code >= 0x20 && code <= 0x7D) {
    return code == 0x5C ? '¥' : String.fromCharCode(code);
  }
  if (code == 0x7E) return '→';
  if (code == 0x7F) return '←';
  if (code >= 0xA1 && code <= 0xDF) {
    return String.fromCharCode(0xFF61 + code - 0xA1); // half-width kana
  }
  if (code >= 0xE0) return _highCharacters[code - 0xE0];
  return ' ';
}

const List<String> _highCharacters = [
  'α',
  'ä',
  'β',
  'ε',
  'μ',
  'σ',
  'ρ',
  'g',
  '√',
  '⁻',
  'j',
  'ˣ',
  '¢',
  '£',
  'ñ',
  'ö', //
  'p',
  'q',
  'θ',
  '∞',
  'Ω',
  'ü',
  'Σ',
  'π',
  'x',
  'y',
  '千',
  '万',
  '円',
  '÷',
  ' ',
  '█',
];

/// A 5x8 custom character, bit 4 of each row on the left.
class _GlyphPainter extends CustomPainter {
  final List<int> rows;
  final Color color;

  _GlyphPainter(this.rows, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width / 5;
    final h = size.height / 8;
    final paint = Paint()..color = color;
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 5; c++) {
        if ((rows[r] >> (4 - c)) & 1 == 1) {
          canvas.drawRect(
            Rect.fromLTWH(c * w + 0.5, r * h + 0.5, w - 1, h - 1),
            paint,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.color != color || !_sameRows(old.rows, rows);

  static bool _sameRows(List<int> a, List<int> b) {
    for (int i = 0; i < 8; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

// ----------------------------------------------------------- LED matrix

/// The 16x16 LEDs, the bytes behind them, and which byte is next.
///
/// With [fill], the grid grows to the space the card is given, never
/// below [minGrid]; otherwise it keeps [fixedGrid].
class _MatrixView extends StatelessWidget {
  final LedMatrix matrix;

  /// Whether the program draws through the 16x16 interface; otherwise the
  /// 8x8 one, with a 2x2 block of LEDs per pixel.
  final bool video;

  final bool fill;

  const _MatrixView({
    required this.matrix,
    required this.video,
    required this.fill,
  });

  /// Side of the grid when it does not fill: 16 LEDs at 14 px.
  static const double fixedGrid = 224;

  /// Smallest grid when it fills: 16 LEDs at 7.5 px.
  static const double minGrid = 120;

  @override
  Widget build(BuildContext context) {
    final t = tBoard;
    final bytes = video ? matrix.video : matrix.rows;
    final screen = Semantics(
      label: t.matrixSemantics(bytes.map(Glass.hex2).join(' ')),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: const Color(0xFF0A0606),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0xFF3A1A1A)),
        ),
        child: fill
            ? _AtLeast(
                height: minGrid,
                child: CustomPaint(
                  painter: _MatrixPainter(matrix, video),
                  child: const SizedBox.expand(),
                ),
              )
            : CustomPaint(
                painter: _MatrixPainter(matrix, video),
                size: Size(
                  fixedGrid + _MatrixPainter.sideWidth(video, fixedGrid / 16),
                  fixedGrid,
                ),
              ),
      ),
    );
    final status = Text(
      video ? t.matrixVideo(Glass.hex2(matrix.selectedByte)) : t.matrixScaled,
      style: Glass.code.copyWith(fontSize: 11, color: Glass.muted),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: fill ? MainAxisSize.max : MainAxisSize.min,
      children: [
        fill ? Expanded(child: screen) : screen,
        const SizedBox(height: 6),
        status,
      ],
    );
  }
}

/// At least [height] tall, and says so when asked for its intrinsic
/// height, which [ConstrainedBox] does not: a column measured with
/// [IntrinsicHeight] then keeps room for it.
class _AtLeast extends SingleChildRenderObjectWidget {
  final double height;

  const _AtLeast({required this.height, super.child});

  @override
  _RenderAtLeast createRenderObject(BuildContext context) =>
      _RenderAtLeast(height);

  @override
  void updateRenderObject(BuildContext context, _RenderAtLeast box) =>
      box.height = height;
}

class _RenderAtLeast extends RenderConstrainedBox {
  _RenderAtLeast(double height)
    : super(additionalConstraints: BoxConstraints(minHeight: height));

  set height(double value) =>
      additionalConstraints = BoxConstraints(minHeight: value);

  @override
  double computeMinIntrinsicHeight(double width) => math.max(
    additionalConstraints.minHeight,
    super.computeMinIntrinsicHeight(width),
  );

  @override
  double computeMaxIntrinsicHeight(double width) => math.max(
    additionalConstraints.minHeight,
    super.computeMaxIntrinsicHeight(width),
  );
}

/// Paints the LEDs as large as fit, the arrow at the next row, and the
/// bytes of each row on the right.
class _MatrixPainter extends CustomPainter {
  final LedMatrix matrix;
  final bool video;

  _MatrixPainter(this.matrix, this.video)
    : _rows = matrix.rows,
      _video = matrix.video,
      _row = matrix.selectedRow,
      _byte = matrix.selectedByte;

  // What was painted, to know when to paint again: the device itself
  // changes in place.
  final List<int> _rows;
  final List<int> _video;
  final int _row;
  final int _byte;

  static const int _n = LedMatrix.ledSize;
  static const double _arrow = 12;

  /// Width beside the grid: the arrow and the bytes, for LEDs [pitch] px
  /// apart.
  static double sideWidth(bool video, double pitch) =>
      _arrow + 8 + _labelFont(pitch) * (video ? 5 : 2) * 0.62;

  static double _labelFont(double pitch) => (pitch * 0.8).clamp(8.0, 11.0);

  @override
  void paint(Canvas canvas, Size size) {
    // The grid is square: as wide as the bytes beside it leave, as tall as
    // the card.
    var pitch = size.height / _n;
    final widthLeft = size.width - sideWidth(video, pitch);
    if (widthLeft < size.height) pitch = widthLeft / _n;
    final grid = pitch * _n;
    final top = (size.height - grid) / 2;
    // Arrow, grid and bytes, centred across the card.
    final shift = (size.width - grid - sideWidth(video, pitch)) / 2;
    canvas.save();
    canvas.translate(math.max(0, shift), 0);
    const left = _arrow;
    final radius = pitch * 0.39;

    final off = Paint()..color = const Color(0xFF261515);
    final on = Paint()..color = Glass.led;
    final glow = Paint()
      ..color = Glass.led.withValues(alpha: 0.55)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, pitch * 0.3);
    for (int r = 0; r < _n; r++) {
      for (int c = 0; c < _n; c++) {
        final centre = Offset(
          left + (c + 0.5) * pitch,
          top + (r + 0.5) * pitch,
        );
        if (matrix.isLedLit(r, c)) {
          canvas.drawCircle(centre, radius * 1.15, glow);
          canvas.drawCircle(centre, radius, on);
        } else {
          canvas.drawCircle(centre, radius, off);
        }
      }
    }

    // The next row: the 8x8 row (two LED rows) or the 16x16 byte's row.
    final font = _labelFont(pitch);
    final next = video ? _byte >> 1 : _row;
    final span = video ? 1 : 2;
    _text(
      canvas,
      '►',
      Offset(0, top + (next + span / 2) * pitch),
      font,
      Glass.bus,
    );

    // The bytes: two per LED row, or one per pair of rows.
    final x = left + grid + 8;
    if (video) {
      for (int r = 0; r < _n; r++) {
        for (int half = 0; half < 2; half++) {
          final i = r * 2 + half;
          _text(
            canvas,
            _hex(_video[i]),
            Offset(x + half * font * 3 * 0.62, top + (r + 0.5) * pitch),
            font,
            i == _byte ? Glass.bus : Glass.dim,
          );
        }
      }
    } else {
      for (int r = 0; r < LedMatrix.size; r++) {
        _text(
          canvas,
          _hex(_rows[r]),
          Offset(x, top + (r * 2 + 1) * pitch),
          font,
          r == _row ? Glass.bus : Glass.dim,
        );
      }
    }
    canvas.restore();
  }

  static String _hex(int v) =>
      v.toRadixString(16).toUpperCase().padLeft(2, '0');

  /// [text] with its left edge at [at].dx, centred on [at].dy.
  static void _text(
    Canvas canvas,
    String text,
    Offset at,
    double size,
    Color color,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontFamily: Glass.mono,
          fontSize: size,
          height: 1,
          color: color,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, Offset(at.dx, at.dy - painter.height / 2));
    painter.dispose();
  }

  @override
  bool shouldRepaint(_MatrixPainter old) =>
      old.video != video ||
      old._row != _row ||
      old._byte != _byte ||
      !_same(old._rows, _rows) ||
      !_same(old._video, _video);

  static bool _same(List<int> a, List<int> b) {
    for (int i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

// --------------------------------------------------------------- Keypad

class _KeypadView extends StatefulWidget {
  final Keypad keypad;
  final ValueChanged<String> onKey;

  /// What the program's keys do, shown on them: `{'2': '↑'}`.
  final Map<String, String> hints;

  const _KeypadView({
    required this.keypad,
    required this.onKey,
    this.hints = const {},
  });

  @override
  State<_KeypadView> createState() => _KeypadViewState();
}

class _KeypadViewState extends State<_KeypadView> {
  final _focus = FocusNode(debugLabel: 'Keypad');

  static const double _key = 44;
  static const double _keyHeight = 30;
  static const double _gap = 6;

  /// The computer's arrow keys, to the hint labels they press.
  static final Map<LogicalKeyboardKey, String> _arrows = {
    LogicalKeyboardKey.arrowUp: '↑',
    LogicalKeyboardKey.arrowLeft: '←',
    LogicalKeyboardKey.arrowRight: '→',
    LogicalKeyboardKey.arrowDown: '↓',
  };

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Keypad keys whose hint is an arrow, in up, left, right, down order.
  List<String> get _arrowKeys => [
    for (final arrow in _arrows.values)
      for (final e in widget.hints.entries)
        if (e.value == arrow) e.key,
  ];

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final arrow = _arrows[event.logicalKey];
    String? key;
    if (arrow != null) {
      for (final e in widget.hints.entries) {
        if (e.value == arrow) key = e.key;
      }
    } else {
      final typed = event.character?.toUpperCase();
      if (typed != null && Keypad.layout.contains(typed)) key = typed;
    }
    if (key == null) return KeyEventResult.ignored;
    widget.onKey(key);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final keypad = widget.keypad;
    final pending = keypad.pending;
    final more = keypad.queued.length - 1;
    final t = tBoard;
    final arrows = _arrowKeys;
    final status = pending == null
        ? t.noKey
        : t.keyWaiting(String.fromCharCode(pending), Glass.hex2(pending));
    final typing = more > 0
        ? t.moreKeys(more)
        : !_focus.hasFocus
        ? t.dskyClickToType
        : arrows.isEmpty
        ? t.keypadTyping
        : t.arrowKeys(arrows.join(' '));
    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKeyEvent,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _focus.requestFocus,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 4 * _key + 3 * _gap,
              child: Wrap(
                spacing: _gap,
                runSpacing: _gap,
                children: [
                  for (final key in Keypad.layout)
                    SizedBox(
                      width: _key,
                      child: GlassButton(
                        label: widget.hints[key] == null
                            ? key
                            : '$key${widget.hints[key]}',
                        height: _keyHeight,
                        tooltip: t.keyTooltip(
                          key,
                          Glass.hex2(key.codeUnitAt(0)),
                        ),
                        fill: key.codeUnitAt(0) == pending
                            ? Glass.busGround
                            : widget.hints.containsKey(key)
                            ? Glass.driveRow
                            : null,
                        foreground: key.codeUnitAt(0) == pending
                            ? Glass.bus
                            : widget.hints.containsKey(key)
                            ? Glass.driveText
                            : null,
                        onPressed: () {
                          _focus.requestFocus();
                          widget.onKey(key);
                        },
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              status,
              style: Glass.code.copyWith(
                fontSize: 11,
                color: pending == null ? Glass.muted : Glass.bus,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              typing,
              style: Glass.code.copyWith(
                fontSize: 11,
                color: more > 0
                    ? Glass.bus
                    : _focus.hasFocus
                    ? Glass.okText
                    : Glass.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- Buzzer

/// The note sounding, its frequency, and a mute button.
class _BuzzerView extends StatelessWidget {
  final Buzzer buzzer;

  const _BuzzerView({required this.buzzer});

  @override
  Widget build(BuildContext context) {
    final t = tBoard;
    final note = buzzer.note;
    final on = note != 0;
    // Icon and mute button on one line, the note under them: narrow
    // enough to sit beside the keypad.
    return ValueListenableBuilder<bool>(
      valueListenable: BuzzerSound.muted,
      builder: (context, muted, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(
                muted
                    ? FluentIcons.speaker_mute_24_regular
                    : on
                    ? FluentIcons.speaker_2_24_filled
                    : FluentIcons.speaker_0_24_regular,
                size: 28,
                color: on ? Glass.bus : Glass.dim,
              ),
              const Spacer(),
              if (Tone.audible)
                GlassButton(
                  icon: muted
                      ? FluentIcons.speaker_mute_24_regular
                      : FluentIcons.speaker_2_24_regular,
                  height: 32,
                  tooltip: muted ? t.buzzerUnmute : t.buzzerMute,
                  onPressed: () => BuzzerSound.muted.value = !muted,
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            on ? Buzzer.noteName(note) : t.buzzerSilent,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Glass.code.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: on ? Glass.bus : Glass.muted,
            ),
          ),
          Text(
            on
                ? '$note · ${Buzzer.frequency(note).toStringAsFixed(1)} Hz'
                : Tone.audible
                ? '0'
                : t.buzzerWebOnly,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Glass.code.copyWith(fontSize: 11, color: Glass.muted),
          ),
        ],
      ),
    );
  }
}
