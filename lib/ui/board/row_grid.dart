import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Two columns of cards whose rows line up: a row is as tall as the
/// tallest card in it, from either column, and a card may span rows.
///
/// Given more height than the cards need, each row grows by an equal
/// share, up to [maxGrow]; whatever is left widens the gaps, so the last
/// row always ends at the bottom.
///
/// The left column takes half the width; the right column starts [inset]
/// past the middle, leaving room for whatever is painted between them.
/// Children must be [GridCell]s.
class RowGrid extends MultiChildRenderObjectWidget {
  final double gap;
  final double maxGrow;
  final double inset;

  const RowGrid({
    super.key,
    required this.gap,
    required this.maxGrow,
    this.inset = 0,
    required List<GridCell> super.children,
  });

  @override
  RenderRowGrid createRenderObject(BuildContext context) =>
      RenderRowGrid(gap: gap, maxGrow: maxGrow, inset: inset);

  @override
  void updateRenderObject(BuildContext context, RenderRowGrid renderObject) {
    renderObject
      ..gap = gap
      ..maxGrow = maxGrow
      ..inset = inset;
  }
}

/// Where a card sits in a [RowGrid].
class GridCell extends ParentDataWidget<RowGridParentData> {
  /// 0 for the left column, 1 for the right.
  final int column;
  final int row;

  /// Rows the card covers, from [row] down.
  final int span;

  /// Whether the card fills its rows. Otherwise it keeps its own height
  /// (plus the rows' growth) and sits at their bottom.
  final bool stretch;

  /// Whether the card sits in the gap under [row] instead of in a row.
  /// The gap, in both columns, is then at least as tall as the card.
  final bool between;

  const GridCell({
    super.key,
    required this.column,
    required this.row,
    this.span = 1,
    this.stretch = true,
    this.between = false,
    required super.child,
  }) : assert(column == 0 || column == 1),
       assert(span >= 1);

  @override
  void applyParentData(RenderObject renderObject) {
    final data = renderObject.parentData! as RowGridParentData;
    if (data.column == column &&
        data.row == row &&
        data.span == span &&
        data.stretch == stretch &&
        data.between == between) {
      return;
    }
    data
      ..column = column
      ..row = row
      ..span = span
      ..stretch = stretch
      ..between = between;
    renderObject.parent?.markNeedsLayout();
  }

  @override
  Type get debugTypicalAncestorWidgetClass => RowGrid;
}

class RowGridParentData extends ContainerBoxParentData<RenderBox> {
  int column = 0;
  int row = 0;
  int span = 1;
  bool stretch = true;
  bool between = false;
}

/// Row heights and gaps worked out for one width.
class _Plan {
  final List<double> natural;
  final List<double> gaps;

  _Plan(this.natural, this.gaps);

  double get needed =>
      natural.fold(0.0, (s, h) => s + h) + gaps.fold(0.0, (s, g) => s + g);
}

class RenderRowGrid extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, RowGridParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, RowGridParentData> {
  RenderRowGrid({
    required double gap,
    required double maxGrow,
    required double inset,
  }) : _gap = gap,
       _maxGrow = maxGrow,
       _inset = inset;

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _maxGrow;
  set maxGrow(double value) {
    if (value == _maxGrow) return;
    _maxGrow = value;
    markNeedsLayout();
  }

  double _inset;
  set inset(double value) {
    if (value == _inset) return;
    _inset = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! RowGridParentData) {
      child.parentData = RowGridParentData();
    }
  }

  List<RenderBox> get _children {
    final list = <RenderBox>[];
    var child = firstChild;
    while (child != null) {
      list.add(child);
      child = childAfter(child);
    }
    return list;
  }

  static RowGridParentData _data(RenderBox child) =>
      child.parentData! as RowGridParentData;

  double _columnWidth(double width, int column) =>
      math.max(0, column == 0 ? width / 2 : width / 2 - _inset);

  int get _rowCount => _children.fold(0, (n, c) {
    final d = _data(c);
    return d.between ? n : math.max(n, d.row + d.span);
  });

  _Plan _plan(double width) {
    final rows = _rowCount;
    final natural = List<double>.filled(rows, 0);
    final gaps = List<double>.filled(math.max(0, rows - 1), _gap);
    final children = _children;
    double height(RenderBox c) =>
        c.getMaxIntrinsicHeight(_columnWidth(width, _data(c).column));
    for (final c in children) {
      final d = _data(c);
      if (d.between) {
        if (d.row < gaps.length) {
          gaps[d.row] = math.max(gaps[d.row], height(c));
        }
      } else if (d.span == 1) {
        natural[d.row] = math.max(natural[d.row], height(c));
      }
    }
    // A card spanning rows taller than they are together: share the
    // difference out between its rows.
    for (final c in children) {
      final d = _data(c);
      if (d.between || d.span == 1) continue;
      final last = d.row + d.span - 1;
      var have = 0.0;
      for (int r = d.row; r <= last; r++) {
        have += natural[r] + (r < last ? gaps[r] : 0);
      }
      final short = height(c) - have;
      if (short > 0) {
        for (int r = d.row; r <= last; r++) {
          natural[r] += short / d.span;
        }
      }
    }
    return _Plan(natural, gaps);
  }

  @override
  double computeMinIntrinsicHeight(double width) => _plan(width).needed;

  @override
  double computeMaxIntrinsicHeight(double width) => _plan(width).needed;

  @override
  double computeMinIntrinsicWidth(double height) =>
      2 *
          _children.fold(
            0.0,
            (m, c) => math.max(m, c.getMinIntrinsicWidth(double.infinity)),
          ) +
      _inset;

  @override
  double computeMaxIntrinsicWidth(double height) =>
      2 *
          _children.fold(
            0.0,
            (m, c) => math.max(m, c.getMaxIntrinsicWidth(double.infinity)),
          ) +
      _inset;

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final plan = _plan(width);
    final rows = plan.natural.length;
    final spare = constraints.hasBoundedHeight
        ? math.max(0.0, constraints.maxHeight - plan.needed)
        : 0.0;
    final grow = rows == 0 ? 0.0 : math.min(_maxGrow, spare / rows);
    final left = spare - grow * rows;
    final widen = rows > 1 ? left / (rows - 1) : 0.0;

    final heights = [for (final h in plan.natural) h + grow];
    final gaps = [for (final g in plan.gaps) g + widen];
    final tops = <double>[];
    var y = 0.0;
    for (int r = 0; r < rows; r++) {
      tops.add(y);
      y += heights[r] + (r < gaps.length ? gaps[r] : 0);
    }

    for (final c in _children) {
      final d = _data(c);
      final w = _columnWidth(width, d.column);
      final x = d.column == 0 ? 0.0 : width / 2 + _inset;
      double top, h;
      if (d.between) {
        if (d.row >= gaps.length) {
          c.layout(BoxConstraints.tight(Size(w, 0)));
          (c.parentData! as RowGridParentData).offset = Offset(x, y);
          continue;
        }
        top = tops[d.row] + heights[d.row];
        h = gaps[d.row];
      } else {
        final last = d.row + d.span - 1;
        top = tops[d.row];
        final bottom = tops[last] + heights[last];
        h = bottom - top;
        if (!d.stretch) {
          final own = math.min(h, c.getMaxIntrinsicHeight(w) + grow);
          top = bottom - own;
          h = own;
        }
      }
      c.layout(BoxConstraints.tightFor(width: w, height: h));
      d.offset = Offset(x, top);
    }
    size = constraints.constrain(Size(width, rows == 1 ? y + left : y));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
