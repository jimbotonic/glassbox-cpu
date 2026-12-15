/// The user manual, opened with the "?" button, in each language.
///
/// The text of each language is in its own file. Inline `**bold**` and
/// `` `code` `` are styled by the dialog. Keep every language in step with
/// the app: a chapter describes only what the app does today.
library;

import '../../l10n/l10n.dart';
import 'manual_de.dart';
import 'manual_en.dart';
import 'manual_fr.dart';

sealed class ManualBlock {
  const ManualBlock();
}

class ManualHeading extends ManualBlock {
  final String text;
  const ManualHeading(this.text);
}

class ManualText extends ManualBlock {
  final String text;
  const ManualText(this.text);
}

class ManualList extends ManualBlock {
  final List<String> items;
  const ManualList(this.items);
}

class ManualCode extends ManualBlock {
  final String code;
  const ManualCode(this.code);
}

class ManualTable extends ManualBlock {
  final List<String> header;
  final List<List<String>> rows;
  const ManualTable(this.header, this.rows);
}

/// A screenshot from `assets/manual/<language>/`, with its caption. It
/// shows at the size the app draws it, smaller if the page is narrower.
/// Regenerate them with tool/manual_screenshots_test.dart.
class ManualImage extends ManualBlock {
  final String asset;
  final String caption;
  const ManualImage(this.asset, this.caption);
}

class ManualChapter {
  final String title;
  final List<ManualBlock> blocks;
  const ManualChapter(this.title, this.blocks);
}

/// The dialog's own words: its title, its note, and its two buttons.
class ManualFrame {
  final String title;
  final String note;
  final String next;
  final String about;
  const ManualFrame(this.title, this.note, this.next, this.about);
}

/// The manual in the current language.
List<ManualChapter> get manual => L10n.pick(manualEn, manualFr, manualDe);

/// The dialog's own words in the current language.
ManualFrame get manualFrame =>
    L10n.pick(manualFrameEn, manualFrameFr, manualFrameDe);
