import 'package:flutter/material.dart';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';

import '../../l10n/app_strings.dart';
import '../about_dialog.dart';
import '../board/glass_widgets.dart';
import '../theme/glass.dart';
import 'manual_content.dart';

/// Opens the user manual in a modal window, at [chapter] if given.
void showManual(BuildContext context, {int chapter = 0}) {
  showGlassDialog<void>(context, child: ManualDialog(initialChapter: chapter));
}

/// The user manual: chapters on the left, the open chapter on the right.
class ManualDialog extends StatefulWidget {
  final int initialChapter;

  const ManualDialog({super.key, this.initialChapter = 0});

  @override
  State<ManualDialog> createState() => _ManualDialogState();
}

class _ManualDialogState extends State<ManualDialog> {
  late int _chapter = widget.initialChapter.clamp(0, manual.length - 1);
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _open(int index) {
    setState(() => _chapter = index);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    // The dialog's own padding and title take about 120 px.
    final height = (screen.height - 80).clamp(360.0, 760.0) - 120;
    final chapter = manual[_chapter];

    return GlassDialogFrame(
      title: manualFrame.title,
      note: manualFrame.note,
      width: 960,
      scrollable: false,
      body: SizedBox(
        height: height,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 210,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nine short tabs: all built, so any can be scrolled to.
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (int i = 0; i < manual.length; i++)
                            _ChapterTab(
                              number: i + 1,
                              title: manual[i].title,
                              selected: i == _chapter,
                              onTap: () => _open(i),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // About lives here too: the compact top bar has room
                  // for the ? button only.
                  GlassButton(
                    icon: FluentIcons.info_24_regular,
                    label: manualFrame.about,
                    tooltip: tApp.aboutTooltip,
                    onPressed: () => showAboutGlassBox(context),
                  ),
                ],
              ),
            ),
            const VerticalDivider(width: 28, color: Glass.borderSoft),
            Expanded(
              child: Scrollbar(
                controller: _scroll,
                child: SingleChildScrollView(
                  controller: _scroll,
                  padding: const EdgeInsets.only(right: 16, bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        '${_chapter + 1}. ${chapter.title}',
                        style: const TextStyle(
                          color: Glass.text,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      for (final block in chapter.blocks) _block(block),
                      if (_chapter + 1 < manual.length) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GlassButton(
                            label:
                                '${manualFrame.next}: ${manual[_chapter + 1].title}',
                            onPressed: () => _open(_chapter + 1),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _block(ManualBlock block) => switch (block) {
    ManualHeading(:final text) => Padding(
      padding: const EdgeInsets.only(top: 10),
      child: GlassSectionTitle(text),
    ),
    ManualText(:final text) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text.rich(inline(text), style: _body),
    ),
    ManualList(:final items) => Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('•  ', style: _body),
                  Expanded(child: Text.rich(inline(item), style: _body)),
                ],
              ),
            ),
        ],
      ),
    ),
    ManualCode(:final code) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GlassCodeBlock(code),
    ),
    ManualTable(:final header, :final rows) => Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: _ManualTableView(header: header, rows: rows),
    ),
    ManualImage(:final asset, :final caption) => Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // As large as the app draws it, smaller if the page is narrower.
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Glass.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.asset(
              asset,
              semanticLabel: caption,
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
          const SizedBox(height: 6),
          Text.rich(inline(caption), style: _caption),
        ],
      ),
    ),
  };

  static const _caption = TextStyle(
    color: Glass.muted,
    fontSize: 12,
    height: 1.4,
  );

  static const _body = TextStyle(
    color: Glass.textSoft,
    fontSize: 13.5,
    height: 1.5,
  );
}

/// Turns `**bold**` and `` `code` `` in manual text into styled spans.
TextSpan inline(String text) {
  final spans = <TextSpan>[];
  final pattern = RegExp(r'\*\*(.+?)\*\*|`(.+?)`');
  int last = 0;
  for (final m in pattern.allMatches(text)) {
    if (m.start > last) {
      spans.add(TextSpan(text: text.substring(last, m.start)));
    }
    if (m.group(1) != null) {
      spans.add(
        TextSpan(
          text: m.group(1),
          style: const TextStyle(
            color: Glass.text,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    } else {
      spans.add(
        TextSpan(
          text: m.group(2),
          style: Glass.code.copyWith(color: Glass.synArg, fontSize: 12.5),
        ),
      );
    }
    last = m.end;
  }
  if (last < text.length) spans.add(TextSpan(text: text.substring(last)));
  return TextSpan(children: spans);
}

class _ChapterTab extends StatelessWidget {
  final int number;
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _ChapterTab({
    required this.number,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? Glass.raised : Colors.transparent,
        borderRadius: BorderRadius.circular(6),
        child: InkWell(
          borderRadius: BorderRadius.circular(6),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 22,
                  child: Text(
                    '$number',
                    style: Glass.code.copyWith(
                      color: selected ? Glass.driveText : Glass.faint,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: selected ? Glass.text : Glass.muted,
                      fontSize: 13,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ManualTableView extends StatelessWidget {
  final List<String> header;
  final List<List<String>> rows;

  const _ManualTableView({required this.header, required this.rows});

  @override
  Widget build(BuildContext context) {
    TableRow row(List<String> cells, {bool head = false}) => TableRow(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: head ? Glass.border : Glass.borderSoft),
        ),
      ),
      children: [
        for (final cell in cells)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text.rich(
              inline(cell),
              style: TextStyle(
                color: head ? Glass.muted : Glass.textSoft,
                fontSize: head ? 12 : 13,
                fontWeight: head ? FontWeight.w700 : FontWeight.w400,
                height: 1.4,
              ),
            ),
          ),
      ],
    );

    return Table(
      defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
      columnWidths: {header.length - 1: const FlexColumnWidth(3)},
      children: [row(header, head: true), for (final r in rows) row(r)],
    );
  }
}
