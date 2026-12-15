import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/app_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/board_strings.dart';
import 'package:flutter_8_bit_cpu_simulator/l10n/l10n.dart';
import 'package:flutter_8_bit_cpu_simulator/main.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/glass_widgets.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/manual/manual_content.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/manual/manual_de.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/manual/manual_dialog.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/manual/manual_en.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/manual/manual_fr.dart';
import 'package:flutter_test/flutter_test.dart';

/// Presses the visible "?" button. The top bar builds one layout per
/// width and lays out only the first that fits, so only one copy has a
/// size. Its handler is called directly: the test font's wide glyphs make
/// the bar fall back to two rows, and taps on it are not what is tested.
void pressManualButton(WidgetTester t) {
  final tooltip = find.byTooltip(tApp.manualTooltip).evaluate().firstWhere((e) {
    final box = e.renderObject;
    return box is RenderBox && box.attached && box.hasSize;
  });
  final button = find.ancestor(
    of: find.byElementPredicate((e) => e == tooltip),
    matching: find.byType(GlassButton),
  );
  t.widget<GlassButton>(button.first).onPressed!();
}

void main() {
  test('inline marks: **bold** and `code`, the rest as typed', () {
    final span = inline('Click **Run**, then `OUT 2`.');
    expect(span.toPlainText(), 'Click Run, then OUT 2.');
    expect(span.children!.length, 5);
  });

  test('every chapter has a title and content', () {
    expect(manual, isNotEmpty);
    for (final chapter in manual) {
      expect(chapter.title, isNotEmpty);
      expect(chapter.blocks, isNotEmpty, reason: chapter.title);
    }
  });

  test('every screenshot is in its language folder and in the app', () {
    final declared = File('pubspec.yaml').readAsStringSync();
    for (final (code, chapters) in [
      ('en', manualEn),
      ('fr', manualFr),
      ('de', manualDe),
    ]) {
      for (final chapter in chapters) {
        for (final image in chapter.blocks.whereType<ManualImage>()) {
          expect(image.asset, startsWith('assets/manual/$code/'));
          expect(File(image.asset).existsSync(), isTrue, reason: image.asset);
          expect(image.caption, isNotEmpty);
        }
      }
      expect(declared, contains('- assets/manual/$code/'));
    }
  });

  test('every language has the same chapters and blocks as English', () {
    for (final (other, frame) in [
      (manualFr, manualFrameFr),
      (manualDe, manualFrameDe),
    ]) {
      expect(other.length, manualEn.length);
      for (int i = 0; i < manualEn.length; i++) {
        final kinds = [for (final b in manualEn[i].blocks) b.runtimeType];
        expect(
          [for (final b in other[i].blocks) b.runtimeType],
          kinds,
          reason: manualEn[i].title,
        );
        for (int j = 0; j < kinds.length; j++) {
          final (en, tr) = (manualEn[i].blocks[j], other[i].blocks[j]);
          // Code is never translated.
          if (en is ManualCode) expect((tr as ManualCode).code, en.code);
          // The same screenshot, taken in each language.
          if (en is ManualImage) {
            final name = en.asset.split('/').last;
            expect((tr as ManualImage).asset.split('/').last, name);
          }
        }
      }
      expect(frame.title, isNotEmpty);
    }
  });

  // At the smallest window the app accepts, every chapter lays out
  // without overflow, in every language; any overflow fails the test.
  for (final lang in Lang.values) {
    testWidgets('the ? button opens the manual, chapter by chapter, '
        'in ${lang.code}', (t) async {
      L10n.debugSet(lang);
      addTearDown(() => L10n.debugSet(Lang.en));
      t.view.physicalSize = const Size(1340, 640);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);

      // Widget tests draw text in a placeholder font with wide square
      // glyphs, which overflows a few board panels that fit with the real
      // fonts. Only an overflow inside the manual fails this test.
      final report = FlutterError.onError!;
      FlutterError.onError = (details) {
        final text = details.toString();
        if (text.contains('overflowed') && !text.contains('lib/ui/manual/')) {
          return;
        }
        report(details);
      };
      addTearDown(() => FlutterError.onError = report);

      await t.pumpWidget(const CPUSimulatorApp());
      await t.pumpAndSettle();

      pressManualButton(t);
      await t.pumpAndSettle();
      expect(find.byType(ManualDialog), findsOneWidget);
      expect(find.text(manualFrame.title), findsOneWidget);

      final dialog = t.getRect(find.byType(ManualDialog));
      expect(dialog.bottom, lessThanOrEqualTo(640));

      for (int i = 0; i < manual.length; i++) {
        final tab = find
            .descendant(
              of: find.byType(ManualDialog),
              matching: find.text(manual[i].title),
            )
            .first;
        await t.ensureVisible(tab);
        await t.pumpAndSettle();
        await t.tap(
          find
              .descendant(
                of: find.byType(ManualDialog),
                matching: find.text(manual[i].title),
              )
              .first,
        );
        await t.pumpAndSettle();
        expect(find.text('${i + 1}. ${manual[i].title}'), findsOneWidget);
      }

      await t.tap(find.byTooltip(tBoard.close));
      await t.pumpAndSettle();
      expect(find.byType(ManualDialog), findsNothing);
    });
  }
}
