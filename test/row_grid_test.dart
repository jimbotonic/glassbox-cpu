import 'package:flutter/material.dart';
import 'package:flutter_8_bit_cpu_simulator/ui/board/row_grid.dart';
import 'package:flutter_test/flutter_test.dart';

Future<Rect Function(String)> _pump(
  WidgetTester t,
  List<GridCell> cells, {
  double height = 1000,
}) async {
  await t.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(
          width: 404,
          height: height,
          child: RowGrid(gap: 8, maxGrow: 10, inset: 4, children: cells),
        ),
      ),
    ),
  );
  return (String name) => t.getRect(find.byKey(ValueKey<String>(name)));
}

class _Fixed extends LeafRenderObjectWidget {
  final double height;
  const _Fixed(this.height, {super.key});

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFixed(height);
}

/// Reports [height] as its intrinsic height and fills any size given.
class _RenderFixed extends RenderBox {
  final double height;
  _RenderFixed(this.height);

  @override
  double computeMinIntrinsicHeight(double width) => height;
  @override
  double computeMaxIntrinsicHeight(double width) => height;
  @override
  void performLayout() => size = constraints.biggest;
}

GridCell _at(
  String name,
  int column,
  int row,
  double height, {
  int span = 1,
  bool stretch = true,
  bool between = false,
}) => GridCell(
  column: column,
  row: row,
  span: span,
  stretch: stretch,
  between: between,
  child: _Fixed(height, key: ValueKey(name)),
);

void main() {
  testWidgets('a row is as tall as its tallest card, in both columns', (
    t,
  ) async {
    final rect = await _pump(t, [
      _at('a', 0, 0, 30),
      _at('b', 1, 0, 50),
      _at('c', 0, 1, 40),
      _at('d', 1, 1, 20),
    ], height: 98); // exactly what they need: no growth
    expect(rect('a'), rect('a').topLeft & const Size(202, 50));
    expect(rect('b').top, rect('a').top);
    expect(rect('b').bottom, rect('a').bottom);
    expect(rect('c').top, 58);
    expect(rect('d').top, rect('c').top);
    expect(rect('d').height, 40);
    // The right column starts past the inset.
    expect(rect('b').left, 206);
    expect(rect('b').width, 198);
  });

  testWidgets('spare height grows rows, then widens the gaps', (t) async {
    final rect = await _pump(t, [
      _at('a', 0, 0, 30),
      _at('b', 0, 1, 30),
    ], height: 100); // needs 68: rows +10 each, then 12 more gap
    expect(rect('a').height, 40);
    expect(rect('b').top, 60);
    expect(rect('b').bottom, 100);
  });

  testWidgets('a card in the gap widens it in both columns', (t) async {
    final rect = await _pump(t, [
      _at('a', 0, 0, 30),
      _at('b', 0, 1, 30),
      _at('c', 1, 0, 30),
      _at('d', 1, 1, 30),
      _at('wire', 1, 0, 20, between: true),
    ], height: 80);
    expect(rect('b').top, 50);
    expect(rect('d').top, 50);
    expect(rect('wire'), const Rect.fromLTWH(206, 30, 198, 20));
  });

  testWidgets('a spanning card covers its rows and the gap', (t) async {
    final rect = await _pump(t, [
      _at('a', 0, 0, 30),
      _at('b', 0, 1, 30),
      _at('tall', 1, 0, 100, span: 2),
    ], height: 100);
    // 100 needed over two rows and a gap of 8: each row grows to 46.
    expect(rect('tall'), const Rect.fromLTWH(206, 0, 198, 100));
    expect(rect('b').top, 54);
  });

  testWidgets('a card that does not stretch keeps its height, at the bottom', (
    t,
  ) async {
    final rect = await _pump(t, [
      _at('display', 0, 0, 100),
      _at('out', 1, 0, 60, stretch: false),
    ], height: 100);
    expect(rect('out').bottom, rect('display').bottom);
    expect(rect('out').height, 60);
  });
}
