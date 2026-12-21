import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// Groups [widths] into rows that fit within [maxWidth], longest first.
///
/// Each width goes into the first row with room for it, where a row's used width counts
/// [spacing] between its items. A width wider than [maxWidth] gets a row of its own. The
/// rows hold indexes into [widths].
List<List<int>> packRows(List<double> widths, double maxWidth, double spacing) {
  final order = List<int>.generate(widths.length, (index) => index)
    ..sort((a, b) => widths[b].compareTo(widths[a]));
  final rows = <List<int>>[];
  final used = <double>[];
  for (final index in order) {
    var row = 0;
    while (row < rows.length &&
        used[row] + spacing + widths[index] > maxWidth) {
      row++;
    }
    if (row == rows.length) {
      rows.add([index]);
      used.add(widths[index]);
    } else {
      rows[row].add(index);
      used[row] += spacing + widths[index];
    }
  }
  return rows;
}

/// Lays its children out in rows, longest first, so each row fills before the next one
/// starts, at any width. The rows keep the children's own order within each row.
class PackedRows extends MultiChildRenderObjectWidget {
  const PackedRows({
    super.key,
    this.spacing = 8,
    this.runSpacing = 8,
    required super.children,
  });

  /// The gap between two children in one row.
  final double spacing;

  /// The gap between two rows.
  final double runSpacing;

  @override
  RenderPackedRows createRenderObject(BuildContext context) =>
      RenderPackedRows(spacing, runSpacing);

  @override
  void updateRenderObject(BuildContext context, RenderPackedRows renderObject) {
    renderObject
      ..spacing = spacing
      ..runSpacing = runSpacing;
  }
}

class PackedRowsParentData extends ContainerBoxParentData<RenderBox> {}

class RenderPackedRows extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, PackedRowsParentData>,
        RenderBoxContainerDefaultsMixin<RenderBox, PackedRowsParentData> {
  RenderPackedRows(this._spacing, this._runSpacing);

  double get spacing => _spacing;
  double _spacing;
  set spacing(double value) {
    if (_spacing == value) return;
    _spacing = value;
    markNeedsLayout();
  }

  double get runSpacing => _runSpacing;
  double _runSpacing;
  set runSpacing(double value) {
    if (_runSpacing == value) return;
    _runSpacing = value;
    markNeedsLayout();
  }

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! PackedRowsParentData) {
      child.parentData = PackedRowsParentData();
    }
  }

  @override
  void performLayout() {
    final children = <RenderBox>[];
    for (
      RenderBox? child = firstChild;
      child != null;
      child = childAfter(child)
    ) {
      child.layout(
        BoxConstraints(maxWidth: constraints.maxWidth),
        parentUsesSize: true,
      );
      children.add(child);
    }
    final rows = packRows(
      [for (final child in children) child.size.width],
      constraints.maxWidth,
      spacing,
    );
    var y = 0.0;
    var width = 0.0;
    for (var i = 0; i < rows.length; i++) {
      var x = 0.0;
      var height = 0.0;
      for (final index in rows[i]) {
        final child = children[index];
        (child.parentData! as PackedRowsParentData).offset = Offset(x, y);
        x += child.size.width + spacing;
        height = math.max(height, child.size.height);
      }
      width = math.max(width, x - spacing);
      y += height + (i == rows.length - 1 ? 0 : runSpacing);
    }
    size = constraints.constrain(Size(width, y));
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);

  @override
  void paint(PaintingContext context, Offset offset) =>
      defaultPaint(context, offset);
}
