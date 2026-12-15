import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/io/dsky.dart';
import '../../l10n/board_strings.dart';
import '../theme/glass.dart';

/// The DSKY drawn after Apollo's: lamps, an electroluminescent display
/// (COMP ACTY, PROG, VERB, NOUN, R1-R3) and the 19-key keyboard.
///
/// [compact] draws the same device in about two thirds of the height:
/// the lamps in two rows above the display, the registers labelled, the
/// keys smaller. Click the DSKY, then type: V, N, 0-9, + and -, C (CLR),
/// P (PRO), K (KEY REL), Enter (ENTR) and R (RSET) press its keys.
class DskyView extends StatefulWidget {
  final Dsky dsky;

  /// The user pressed a key, by its name in [Dsky.keys].
  final ValueChanged<String> onKey;

  final bool compact;

  const DskyView({
    super.key,
    required this.dsky,
    required this.onKey,
    this.compact = false,
  });

  /// Width the view needs: the devices column's inner width.
  static const double width = 348;

  @override
  State<DskyView> createState() => _DskyViewState();
}

class _DskyViewState extends State<DskyView> {
  final _focus = FocusNode(debugLabel: 'DSKY');
  Timer? _flasher;
  bool _flashOn = true;

  static const _green = Color(0xFF8BFF7A);
  static const _label = Color(0xFF5BD45C);
  static const _labelInk = Color(0xFF04160A);
  static const _screen = Color(0xFF060B06);
  static const _screenEdge = Color(0xFF1F3320);
  static const _rule = Color(0xFF2B5A2C);
  static const _lampOff = Color(0xFF26231D);
  static const _lampOffInk = Color(0xFFA39A85);
  static const _amber = Color(0xFFF5C451);
  static const _white = Color(0xFFE9ECEF);
  static const _lampInk = Color(0xFF17130A);

  /// Keyboard keys typed on the computer, to DSKY key names.
  static final Map<LogicalKeyboardKey, String> _typed = {
    LogicalKeyboardKey.keyV: 'VERB',
    LogicalKeyboardKey.keyN: 'NOUN',
    LogicalKeyboardKey.add: '+',
    LogicalKeyboardKey.numpadAdd: '+',
    LogicalKeyboardKey.equal: '+',
    LogicalKeyboardKey.minus: '−',
    LogicalKeyboardKey.numpadSubtract: '−',
    LogicalKeyboardKey.keyC: 'CLR',
    LogicalKeyboardKey.keyP: 'PRO',
    LogicalKeyboardKey.keyK: 'KEY REL',
    LogicalKeyboardKey.enter: 'ENTR',
    LogicalKeyboardKey.numpadEnter: 'ENTR',
    LogicalKeyboardKey.keyE: 'ENTR',
    LogicalKeyboardKey.keyR: 'RSET',
    for (int d = 0; d <= 9; d++) ...{
      LogicalKeyboardKey(LogicalKeyboardKey.digit0.keyId + d): '$d',
      LogicalKeyboardKey(LogicalKeyboardKey.numpad0.keyId + d): '$d',
    },
  };

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
    _syncFlasher();
  }

  @override
  void didUpdateWidget(DskyView old) {
    super.didUpdateWidget(old);
    _syncFlasher();
  }

  /// VERB and NOUN flash about 1.5 times a second, as on the real DSKY,
  /// while the program asks for it.
  void _syncFlasher() {
    if (widget.dsky.flashing) {
      _flasher ??= Timer.periodic(const Duration(milliseconds: 320), (_) {
        setState(() => _flashOn = !_flashOn);
      });
    } else {
      _flasher?.cancel();
      _flasher = null;
      _flashOn = true;
    }
  }

  @override
  void dispose() {
    _flasher?.cancel();
    _focus.dispose();
    super.dispose();
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = _typed[event.logicalKey];
    if (key == null) return KeyEventResult.ignored;
    widget.onKey(key);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final dsky = widget.dsky;
    final compact = widget.compact;
    final t = tBoard;
    final pending = dsky.pending;
    final status = [
      t.dskyNext(dsky.cell),
      pending == null
          ? (_focus.hasFocus ? t.dskyTyping : t.dskyClickToType)
          : t.keyWaiting(String.fromCharCode(pending), Glass.hex2(pending)),
    ].join(' · ');
    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKeyEvent,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _focus.requestFocus,
        child: SizedBox(
          width: DskyView.width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                label: t.dskySemantics(
                  'PROG ${dsky.text(Dsky.prog, 2)}, '
                  'VERB ${dsky.text(Dsky.verb, 2)}, '
                  'NOUN ${dsky.text(Dsky.noun, 2)}, '
                  'R1 ${dsky.text(Dsky.r1, 6)}, '
                  'R2 ${dsky.text(Dsky.r2, 6)}, '
                  'R3 ${dsky.text(Dsky.r3, 6)}'
                  '${[for (int b = 0; b < 8; b++)
                    if (dsky.lampOn(b)) ', ${Dsky.lamps[b]}'].join()}',
                ),
                child: compact ? _compactPanel() : _fullPanel(),
              ),
              SizedBox(height: compact ? 6 : 10),
              _keyboard(compact),
              // The compact DSKY leaves its height to the devices beside
              // it: a waiting key still shows on the keyboard.
              if (!compact) ...[
                const SizedBox(height: 6),
                Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Glass.code.copyWith(
                    fontSize: 11,
                    color: pending == null
                        ? (_focus.hasFocus ? Glass.okText : Glass.muted)
                        : Glass.bus,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- lamps

  /// Lamps in the original's two columns: white on the left, amber on
  /// the right.
  static const List<int> _lampOrder = [0, 4, 1, 5, 2, 6, 3, 7];

  Widget _lamp(int bit, {required bool chip}) {
    final on = widget.dsky.lampOn(bit);
    final amber = bit >= 4;
    final name = Dsky.lamps[bit];
    final bg = on ? (amber ? _amber : _white) : _lampOff;
    final text = Text(
      chip ? name : name.replaceFirst(' ', '\n'),
      textAlign: TextAlign.center,
      maxLines: chip ? 1 : 2,
      style: TextStyle(
        fontSize: chip ? 8 : 9,
        height: chip ? 1 : 11 / 9,
        fontWeight: FontWeight.w700,
        letterSpacing: chip ? 0.3 : 0.45,
        color: on ? _lampInk : _lampOffInk,
      ),
    );
    return Container(
      alignment: Alignment.center,
      height: chip ? 16 : null,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(3),
        boxShadow: on
            ? [
                BoxShadow(
                  color: (amber ? _amber : _white).withValues(alpha: 0.5),
                  blurRadius: 10,
                ),
              ]
            : null,
      ),
      child: chip ? FittedBox(fit: BoxFit.scaleDown, child: text) : text,
    );
  }

  // -------------------------------------------------------------- display

  Widget _tag(String text, {double size = 9}) => Container(
    padding: EdgeInsets.symmetric(horizontal: size < 9 ? 5 : 6, vertical: 1),
    decoration: BoxDecoration(
      color: _label,
      borderRadius: BorderRadius.circular(2),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: size,
        height: 1.1,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: _labelInk,
      ),
    ),
  );

  Widget _digits(String text, double size, {bool dim = false}) => Text(
    text,
    softWrap: false,
    style: TextStyle(
      fontFamily: Glass.mono,
      fontSize: size,
      height: (size + 2) / size,
      fontWeight: FontWeight.w700,
      color: dim ? _green.withValues(alpha: 0.18) : _green,
      shadows: dim
          ? null
          : [Shadow(color: _green.withValues(alpha: 0.55), blurRadius: 6)],
    ),
  );

  bool get _vnDim => widget.dsky.flashing && !_flashOn;

  Widget _compActy({required bool chip}) {
    final on = widget.dsky.compActy;
    return Container(
      width: chip ? null : 54,
      height: chip ? null : 40,
      alignment: Alignment.center,
      padding: chip
          ? const EdgeInsets.symmetric(horizontal: 5, vertical: 1)
          : null,
      decoration: BoxDecoration(
        color: on ? _label : const Color(0xFF0E1A0E),
        borderRadius: BorderRadius.circular(chip ? 2 : 3),
      ),
      child: Text(
        chip ? 'COMP ACTY' : 'COMP\nACTY',
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: chip ? 8 : 9,
          height: chip ? 1.1 : 11 / 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.45,
          color: on ? _labelInk : const Color(0xFF3F7A40),
        ),
      ),
    );
  }

  BoxDecoration get _screenBox => BoxDecoration(
    color: _screen,
    borderRadius: BorderRadius.circular(6),
    border: Border.all(color: _screenEdge),
  );

  Widget _fullPanel() {
    final dsky = widget.dsky;
    Widget labelled(String tag, String text, {bool dim = false}) => Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        _tag(tag),
        const SizedBox(height: 2),
        _digits(text, 28, dim: dim),
      ],
    );
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: 132,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: const Color(0xFF1C1F24),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: const Color(0xFF30353D)),
            ),
            child: Column(
              children: [
                for (int row = 0; row < 4; row++) ...[
                  if (row > 0) const SizedBox(height: 6),
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(
                          child: _lamp(_lampOrder[row * 2], chip: false),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _lamp(_lampOrder[row * 2 + 1], chip: false),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: _screenBox,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _compActy(chip: false),
                      labelled('PROG', dsky.text(Dsky.prog, 2)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      labelled('VERB', dsky.text(Dsky.verb, 2), dim: _vnDim),
                      labelled('NOUN', dsky.text(Dsky.noun, 2), dim: _vnDim),
                    ],
                  ),
                  for (final start in [Dsky.r1, Dsky.r2, Dsky.r3]) ...[
                    const SizedBox(height: 6),
                    Container(height: 2, color: _rule),
                    const SizedBox(height: 4),
                    Align(
                      alignment: Alignment.centerRight,
                      child: _digits(dsky.text(start, 6), 28),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactPanel() {
    final dsky = widget.dsky;
    TableRow pair(String tag, String text, {bool dim = false}) => TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Align(
            alignment: Alignment.centerLeft,
            child: _tag(tag, size: 8),
          ),
        ),
        _digits(text, 20, dim: dim),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int row = 0; row < 2; row++) ...[
          if (row > 0) const SizedBox(height: 4),
          Row(
            children: [
              for (int i = 0; i < 4; i++) ...[
                if (i > 0) const SizedBox(width: 4),
                Expanded(child: _lamp(_lampOrder[row + 2 * i], chip: true)),
              ],
            ],
          ),
        ],
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: _screenBox,
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  _compActy(chip: true),
                  const SizedBox(height: 2),
                  Table(
                    defaultColumnWidth: const IntrinsicColumnWidth(),
                    defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                    children: [
                      pair('PROG', dsky.text(Dsky.prog, 2)),
                      pair('VERB', dsky.text(Dsky.verb, 2), dim: _vnDim),
                      pair('NOUN', dsky.text(Dsky.noun, 2), dim: _vnDim),
                    ],
                  ),
                ],
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (i, start) in [
                      Dsky.r1,
                      Dsky.r2,
                      Dsky.r3,
                    ].indexed)
                      Container(
                        margin: EdgeInsets.only(top: i == 0 ? 0 : 2),
                        padding: const EdgeInsets.only(top: 2),
                        decoration: const BoxDecoration(
                          border: Border(top: BorderSide(color: _rule)),
                        ),
                        child: Row(
                          children: [
                            Text(
                              'R${i + 1}',
                              style: const TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.w700,
                                color: _label,
                              ),
                            ),
                            const Spacer(),
                            _digits(dsky.text(start, 6), 20),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------- keyboard

  /// The keyboard's seven columns, top to bottom, as on the original.
  static const List<List<String>> _columns = [
    ['VERB', 'NOUN'],
    ['+', '−', '0'],
    ['7', '4', '1'],
    ['8', '5', '2'],
    ['9', '6', '3'],
    ['CLR', 'PRO', 'KEY REL'],
    ['ENTR', 'RSET'],
  ];

  Widget _keyboard(bool compact) {
    final gap = compact ? 4.0 : 6.0;
    final half = compact ? 12.0 : 17.0;
    final height = 6 * half + 5 * gap;
    final pending = widget.dsky.pending;
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, column) in _columns.indexed) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (j, key) in column.indexed) ...[
                    if (j > 0) SizedBox(height: gap),
                    Expanded(
                      child: _key(
                        key,
                        compact: compact,
                        waiting:
                            pending != null &&
                            Dsky.keys[key]!.codeUnitAt(0) == pending,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _key(String key, {required bool compact, required bool waiting}) {
    final code = Dsky.keys[key]!;
    final word = key.length > 1;
    final twoLines = key.contains(' ');
    final size = word
        ? (twoLines ? (compact ? 8.0 : 10.0) : (compact ? 10.0 : 12.0))
        : (compact ? 14.0 : 17.0);
    return Tooltip(
      message: tBoard.keyTooltip(key, Glass.hex2(code.codeUnitAt(0))),
      waitDuration: const Duration(milliseconds: 600),
      child: Material(
        color: waiting ? Glass.busGround : const Color(0xFF3A3F47),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(compact ? 5 : 6),
          side: BorderSide(
            color: waiting ? Glass.bus : const Color(0xFF4A505A),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            _focus.requestFocus();
            widget.onKey(key);
          },
          child: Center(
            child: Text(
              twoLines ? key.replaceFirst(' ', '\n') : key,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: size,
                height: twoLines ? 1.15 : 1,
                fontWeight: FontWeight.w700,
                letterSpacing: word ? 0.4 : 0,
                color: waiting ? Glass.bus : const Color(0xFFF2F3F5),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
