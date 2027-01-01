import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Two columns of cards whose [floating] cards each go under whichever
/// column is shorter at the time, so neither column ends far above the
/// other: [start] and [end] are stacked first, in order, then each of
/// [floating] in turn.
///
/// [start] is the left column in a left-to-right language and the right one
/// in a right-to-left one, as in a [Row]. The columns share the width
/// [startFlex] to [endFlex], with [gap] between them. A child that shows
/// nothing (a [SizedBox.shrink]) takes no room. [spacing] goes between two
/// cards, one above the other.
///
/// With [mostEven], the floating cards go wherever the two columns end most
/// level, rather than one by one under the shorter. That can send a card to
/// the other side when another's height changes, so it is for a page whose
/// cards differ much in height and seldom change while it is open.
class BalancedColumns extends MultiChildRenderObjectWidget {
  BalancedColumns({
    super.key,
    required List<Widget> start,
    required List<Widget> end,
    List<Widget> floating = const [],
    this.startFlex = 1,
    this.endFlex = 1,
    this.gap = 0,
    this.spacing = 0,
    this.mostEven = false,
  }) : startCount = start.length,
       endCount = end.length,
       super(children: [...start, ...end, ...floating]);

  final int startCount;
  final int endCount;
  final int startFlex;
  final int endFlex;
  final double gap;
  final double spacing;
  final bool mostEven;

  @override
  RenderBalancedColumns createRenderObject(BuildContext context) =>
      RenderBalancedColumns(
        startCount: startCount,
        endCount: endCount,
        startFlex: startFlex,
        endFlex: endFlex,
        gap: gap,
        spacing: spacing,
        mostEven: mostEven,
        textDirection: Directionality.of(context),
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderBalancedColumns renderObject,
  ) {
    renderObject
      ..startCount = startCount
      ..endCount = endCount
      ..startFlex = startFlex
      ..endFlex = endFlex
      ..gap = gap
      ..spacing = spacing
      ..mostEven = mostEven
      ..textDirection = Directionality.of(context);
  }
}

class _BalancedColumnsParentData extends ContainerBoxParentData<RenderBox> {}

class RenderBalancedColumns extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _BalancedColumnsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, _BalancedColumnsParentData> {
  RenderBalancedColumns({
    required int startCount,
    required int endCount,
    required int startFlex,
    required int endFlex,
    required double gap,
    required double spacing,
    required bool mostEven,
    required TextDirection textDirection,
  }) : _startCount = startCount,
       _endCount = endCount,
       _startFlex = startFlex,
       _endFlex = endFlex,
       _gap = gap,
       _spacing = spacing,
       _mostEven = mostEven,
       _textDirection = textDirection;

  int _startCount;
  set startCount(int value) {
    if (value == _startCount) return;
    _startCount = value;
    markNeedsLayout();
  }

  int _endCount;
  set endCount(int value) {
    if (value == _endCount) return;
    _endCount = value;
    markNeedsLayout();
  }

  int _startFlex;
  set startFlex(int value) {
    if (value == _startFlex) return;
    _startFlex = value;
    markNeedsLayout();
  }

  int _endFlex;
  set endFlex(int value) {
    if (value == _endFlex) return;
    _endFlex = value;
    markNeedsLayout();
  }

  double _gap;
  set gap(double value) {
    if (value == _gap) return;
    _gap = value;
    markNeedsLayout();
  }

  double _spacing;
  set spacing(double value) {
    if (value == _spacing) return;
    _spacing = value;
    markNeedsLayout();
  }

  bool _mostEven;
  set mostEven(bool value) {
    if (value == _mostEven) return;
    _mostEven = value;
    markNeedsLayout();
  }

  TextDirection _textDirection;
  set textDirection(TextDirection value) {
    if (value == _textDirection) return;
    _textDirection = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _BalancedColumnsParentData) {
      child.parentData = _BalancedColumnsParentData();
    }
  }

  /// Which floating cards go under the start column for the two to end most
  /// level, as the bits of a number: the first card's is the lowest.
  int _mostEvenSplit(double startWidth, double endWidth) {
    var start = 0.0;
    var end = 0.0;
    double under(double column, double height) =>
        height == 0 ? column : column + height + (column > 0 ? _spacing : 0);
    final floating = <double>[];
    var index = 0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      final inEnd = index >= _startCount && index < _startCount + _endCount;
      child.layout(
        BoxConstraints.tightFor(width: inEnd ? endWidth : startWidth),
        parentUsesSize: true,
      );
      final height = child.size.height;
      if (index < _startCount) {
        start = under(start, height);
      } else if (inEnd) {
        end = under(end, height);
      } else {
        floating.add(height);
      }
      index++;
    }
    // A page has a handful of cards, so every split can be tried.
    assert(floating.length <= 8);
    var best = 0;
    var bestGap = double.infinity;
    for (var split = 0; split < 1 << floating.length; split++) {
      var left = start;
      var right = end;
      for (var i = 0; i < floating.length; i++) {
        if (split & (1 << i) != 0) {
          left = under(left, floating[i]);
        } else {
          right = under(right, floating[i]);
        }
      }
      final gap = (left - right).abs();
      if (gap < bestGap) {
        best = split;
        bestGap = gap;
      }
    }
    return best;
  }

  @override
  void performLayout() {
    final width = constraints.maxWidth;
    final startWidth = math.max(
      0.0,
      (width - _gap) * _startFlex / (_startFlex + _endFlex),
    );
    final endWidth = math.max(0.0, width - _gap - startWidth);
    final rtl = _textDirection == TextDirection.rtl;
    final startX = rtl ? width - startWidth : 0.0;
    final endX = rtl ? 0.0 : startWidth + _gap;

    final split = _mostEven ? _mostEvenSplit(startWidth, endWidth) : null;
    var startHeight = 0.0;
    var endHeight = 0.0;
    var index = 0;
    var child = firstChild;
    while (child != null) {
      final bool inStart;
      if (index < _startCount) {
        inStart = true;
      } else if (index < _startCount + _endCount) {
        inStart = false;
      } else if (split != null) {
        inStart = split & (1 << (index - _startCount - _endCount)) != 0;
      } else {
        inStart = startHeight <= endHeight;
      }
      final columnWidth = inStart ? startWidth : endWidth;
      child.layout(
        BoxConstraints.tightFor(width: columnWidth),
        parentUsesSize: true,
      );
      final parentData = child.parentData! as _BalancedColumnsParentData;
      final above = inStart ? startHeight : endHeight;
      final y = above > 0 && child.size.height > 0 ? above + _spacing : above;
      parentData.offset = Offset(inStart ? startX : endX, y);
      if (inStart) {
        startHeight = y + child.size.height;
      } else {
        endHeight = y + child.size.height;
      }
      index++;
      child = parentData.nextSibling;
    }
    size = constraints.constrain(Size(width, math.max(startHeight, endHeight)));
  }

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
