import 'dart:math' as math;

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';

import '../../core/cpu_mode.dart';
import '../../l10n/app_strings.dart';
import '../../l10n/l10n.dart';
import '../theme/glass.dart';
import 'first_that_fits.dart';
import 'glass_widgets.dart';

/// Identity, execution controls and view switches: one row on wide
/// windows, two rows otherwise.
class TopBar extends StatelessWidget {
  final CpuMode mode;
  final ValueChanged<CpuMode> onModeChanged;
  final bool detailed;
  final ValueChanged<bool> onDetailedChanged;
  final VoidCallback onAbout;
  final VoidCallback onManual;

  final bool clockHigh;
  final bool isRunning;
  final bool halted;
  final double speed;
  final ValueChanged<double> onSpeedChanged;
  final VoidCallback? onStepBack;
  final VoidCallback? onStep;
  final VoidCallback? onInstructionStep;
  final VoidCallback? onRunToggle;
  final VoidCallback? onRunToCursor;
  final VoidCallback onReset;
  final ValueChanged<Lang> onLangChanged;

  /// Run counter since the last reset: clock cycles, instructions
  /// completed, and clock time in seconds.
  final int cycles;
  final int instructions;
  final double elapsed;

  /// The Interrupts switch, shown in Extended only.
  final bool interrupts;
  final ValueChanged<bool> onInterruptsChanged;

  const TopBar({
    super.key,
    required this.mode,
    required this.onModeChanged,
    required this.detailed,
    required this.onDetailedChanged,
    required this.onAbout,
    required this.onManual,
    required this.clockHigh,
    required this.isRunning,
    required this.halted,
    required this.speed,
    required this.onSpeedChanged,
    required this.onStepBack,
    required this.onStep,
    required this.onInstructionStep,
    required this.onRunToggle,
    required this.onRunToCursor,
    required this.onReset,
    required this.onLangChanged,
    required this.cycles,
    required this.instructions,
    required this.elapsed,
    required this.interrupts,
    required this.onInterruptsChanged,
  });

  /// Selectable clock speeds in Hz, on a 1-2-5 log scale.
  static const List<double> speeds = [
    0.25, 0.5, 1, 2, 5, 10, 20, 50, 100, 200, 500, 1000, 2000, 5000, 10000, //
  ];

  /// Index into [speeds] closest to [hz], measured on a log scale.
  static int speedIndex(double hz) {
    int best = 0;
    for (int i = 1; i < speeds.length; i++) {
      if ((math.log(speeds[i]) - math.log(hz)).abs() <
          (math.log(speeds[best]) - math.log(hz)).abs()) {
        best = i;
      }
    }
    return best;
  }

  static String formatSpeed(double hz) {
    if (hz >= 1000) return '${(hz / 1000).toStringAsFixed(0)} kHz';
    if (hz < 1) return '${'$hz'.replaceAll('.', tApp.decimalSeparator)} Hz';
    return '${hz.toStringAsFixed(0)} Hz';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(
        color: Glass.panel,
        borderRadius: BorderRadius.circular(Glass.radius),
        border: Border.all(color: Glass.border),
      ),
      // The widest layout the text of the current language fits: one row
      // with the tagline, without it, compacted, else two rows.
      child: FirstThatFits(
        children: [
          _oneRow(context, tagline: true),
          _oneRow(context),
          _oneRow(context, compact: true),
          _twoRows(context),
        ],
      ),
    );
  }

  Widget _title({required bool tagline}) => Row(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.baseline,
    textBaseline: TextBaseline.alphabetic,
    children: [
      const Text(
        'GlassBox CPU',
        style: TextStyle(
          color: Glass.text,
          fontSize: 17,
          fontWeight: FontWeight.w700,
        ),
      ),
      if (tagline) ...[
        const SizedBox(width: 10),
        Text(tApp.tagline, style: Glass.note),
      ],
    ],
  );

  /// Machine and view switches, the manual (?) and About (i) buttons.
  List<Widget> _switches(AppStrings t, {bool compact = false}) => [
    Tooltip(
      message: t.modeTooltip(
        CpuMode.classic.description,
        CpuMode.extended.description,
      ),
      child: GlassSegmented<CpuMode>(
        semanticLabel: t.machine,
        options: [
          (
            CpuMode.classic,
            CpuMode.classic.label,
            compact ? null : '16 ${t.bytesUnit}',
          ),
          (
            CpuMode.extended,
            CpuMode.extended.label,
            compact ? null : '256 ${t.bytesUnit}',
          ),
        ],
        value: mode,
        onChanged: onModeChanged,
        selectedFill: const Color(0xFF22303F),
        selectedText: Glass.driveChip,
      ),
    ),
    if (mode == CpuMode.extended) ...[
      SizedBox(width: compact ? 8 : 12),
      Tooltip(
        message: t.interruptsTooltip,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(compact ? 'INT' : t.interrupts, style: Glass.note),
            const SizedBox(width: 6),
            GlassSegmented<bool>(
              semanticLabel: t.interrupts,
              options: [
                (false, t.interruptsOff, null),
                (true, t.interruptsOn, null),
              ],
              value: interrupts,
              onChanged: onInterruptsChanged,
              selectedFill: const Color(0xFF3A2A12),
              selectedText: Glass.count,
            ),
          ],
        ),
      ),
    ],
    SizedBox(width: compact ? 8 : 12),
    GlassSegmented<bool>(
      semanticLabel: t.view,
      options: [(false, t.simple, null), (true, t.detailed, null)],
      value: detailed,
      onChanged: onDetailedChanged,
    ),
    SizedBox(width: compact ? 8 : 12),
    GlassSegmented<Lang>(
      semanticLabel: t.language,
      options: [for (final l in Lang.values) (l, l.code, null)],
      value: L10n.current,
      onChanged: onLangChanged,
    ),
    const SizedBox(width: 8),
    GlassButton(
      icon: FluentIcons.question_circle_24_regular,
      tooltip: t.manualTooltip,
      onPressed: onManual,
    ),
    // Compact: About is reached from the manual, so the bar keeps the width
    // it had before the ? button.
    if (!compact) ...[
      const SizedBox(width: 6),
      GlassButton(
        icon: FluentIcons.info_24_regular,
        tooltip: t.aboutTooltip,
        onPressed: onAbout,
      ),
    ],
  ];

  /// The execution buttons: one line in [row], else wrapping. A one-line
  /// bar uses [row] because Wrap leaves its spacing out of its intrinsic
  /// width, and FirstThatFits chooses a layout by that width.
  Widget _controls(AppStrings t, {bool row = false}) {
    final buttons = _controlButtons(t);
    if (!row) return Wrap(spacing: 6, runSpacing: 6, children: buttons);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < buttons.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          buttons[i],
        ],
      ],
    );
  }

  List<Widget> _controlButtons(AppStrings t) => [
    GlassButton(
      icon: FluentIcons.arrow_previous_24_regular,
      tooltip: t.stepBackTooltip,
      onPressed: onStepBack,
    ),
    GlassButton(
      label: t.step,
      detail: t.stepCycle,
      tooltip: t.stepCycleTooltip,
      onPressed: onStep,
    ),
    GlassButton(
      label: t.step,
      detail: t.stepInstruction,
      tooltip: t.stepInstructionTooltip,
      onPressed: onInstructionStep,
    ),
    GlassButton(
      label: isRunning ? t.pause : t.run,
      icon: isRunning
          ? FluentIcons.pause_24_filled
          : FluentIcons.play_24_filled,
      primary: true,
      tooltip: t.runTooltip,
      onPressed: onRunToggle,
    ),
    GlassButton(
      label: t.runToCursor,
      tooltip: t.runToCursorTooltip,
      onPressed: onRunToCursor,
    ),
    GlassButton(label: t.reset, tooltip: t.resetTooltip, onPressed: onReset),
  ];

  Widget _clock(
    BuildContext context,
    AppStrings t, {
    bool compact = false,
    bool bare = false,
  }) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Tooltip(
        message: halted ? t.halted : t.clockState(clockHigh),
        child: Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: clockHigh ? Glass.led : const Color(0xFF3A2020),
            boxShadow: clockHigh
                ? [
                    BoxShadow(
                      color: Glass.led.withValues(alpha: 0.7),
                      blurRadius: 8,
                    ),
                  ]
                : null,
          ),
        ),
      ),
      // Bare: the light alone, its tooltip names it.
      if (!bare) ...[
        const SizedBox(width: 8),
        Text(t.clock, style: Glass.note),
      ],
      SizedBox(
        width: compact ? 110 : 180,
        child: SliderTheme(
          data: SliderTheme.of(context).copyWith(
            activeTrackColor: Glass.drive,
            inactiveTrackColor: Glass.border,
            thumbColor: Glass.driveText,
            overlayColor: Glass.drive.withValues(alpha: 0.15),
            trackHeight: 3,
            tickMarkShape: SliderTickMarkShape.noTickMark,
          ),
          child: Slider(
            value: speedIndex(speed).toDouble(),
            max: (speeds.length - 1).toDouble(),
            divisions: speeds.length - 1,
            label: formatSpeed(speed),
            semanticFormatterCallback: (v) => formatSpeed(speeds[v.round()]),
            onChanged: (v) => onSpeedChanged(speeds[v.round()]),
          ),
        ),
      ),
      SizedBox(
        width: 56,
        child: Text(
          formatSpeed(speed),
          style: const TextStyle(
            fontFamily: Glass.mono,
            fontSize: 13,
            color: Glass.text,
          ),
        ),
      ),
    ],
  );

  Widget _counter(AppStrings t) => Tooltip(
    message: t.counterTooltip,
    child: RunCounter(
      cells: [
        (t.counterCycles, '$cycles', '0000000'),
        (t.counterInstructions, '$instructions', '000000'),
        (
          t.counterElapsed,
          formatElapsed(elapsed),
          '00:00${tApp.decimalSeparator}0',
        ),
      ],
    ),
  );

  /// [seconds] of clock time as `mm:ss.t`, or `h:mm:ss` from one hour on;
  /// the decimal separator follows the language.
  static String formatElapsed(double seconds) {
    String two(int n) => n.toString().padLeft(2, '0');
    final tenths = (seconds * 10).floor();
    final whole = tenths ~/ 10;
    if (whole >= 3600) {
      return '${whole ~/ 3600}:${two(whole ~/ 60 % 60)}:${two(whole % 60)}';
    }
    return '${two(whole ~/ 60)}:${two(whole % 60)}'
        '${tApp.decimalSeparator}${tenths % 10}';
  }

  /// Everything on one line, for wide windows.
  Widget _oneRow(
    BuildContext context, {
    bool tagline = false,
    bool compact = false,
  }) {
    final t = tApp;
    final gap = compact ? 14.0 : 20.0;
    return Row(
      children: [
        _title(tagline: tagline),
        SizedBox(width: gap),
        _controls(t, row: true),
        SizedBox(width: gap),
        _clock(context, t, compact: true, bare: compact),
        SizedBox(width: gap),
        _counter(t),
        SizedBox(width: gap),
        const Spacer(),
        ..._switches(t, compact: compact),
      ],
    );
  }

  /// Identity and view on top, execution below.
  Widget _twoRows(BuildContext context) {
    final t = tApp;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(children: [_title(tagline: true), const Spacer(), ..._switches(t)]),
        const SizedBox(height: 10),
        const Divider(height: 1, thickness: 1, color: Glass.borderSoft),
        const SizedBox(height: 10),
        Wrap(
          spacing: 24,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [_controls(t), _clock(context, t), _counter(t)],
        ),
      ],
    );
  }
}

/// A row of small labelled values in one frame, e.g. Cycles 99 · Instructions
/// 30. Each cell is `(label, value, widest)`: the value keeps the width of
/// `widest` in the same font, so the bar does not shift as numbers grow.
class RunCounter extends StatelessWidget {
  const RunCounter({super.key, required this.cells});

  final List<(String, String, String)> cells;

  static const _value = TextStyle(
    fontFamily: Glass.mono,
    fontSize: 14,
    fontWeight: FontWeight.w700,
    color: Glass.text,
  );
  static const _label = TextStyle(color: Glass.muted, fontSize: 11);

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Glass.ground,
      border: Border.all(color: Glass.border),
      borderRadius: BorderRadius.circular(8),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < cells.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: i == 0
                ? null
                : const BoxDecoration(
                    border: Border(left: BorderSide(color: Glass.borderSoft)),
                  ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(cells[i].$1, style: _label, maxLines: 1),
                Stack(
                  children: [
                    // Holds the cell at its widest value's width.
                    Opacity(
                      opacity: 0,
                      child: Text(cells[i].$3, style: _value, maxLines: 1),
                    ),
                    Text(cells[i].$2, style: _value, maxLines: 1),
                  ],
                ),
              ],
            ),
          ),
      ],
    ),
  );
}
