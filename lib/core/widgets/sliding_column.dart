import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

/// A column whose children slide to their new places when their order changes.
/// They are laid out there at once; only painting moves, so that nothing is
/// measured again while it runs. Every child needs a key.
class SlidingColumn extends StatefulWidget {
  const new({required this.children, super.key});

  final List<Widget> children;

  @override
  State<SlidingColumn> createState() => _SlidingColumnState();
}

class _SlidingColumnState extends State<SlidingColumn>
    with SingleTickerProviderStateMixin {
  late final _slide = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
    value: 1,
  );
  late final _way = CurvedAnimation(
    parent: _slide,
    curve: Curves.easeInOutCubic,
  );

  /// Counts the changes of the order.
  int _order = 0;

  @override
  void didUpdateWidget(SlidingColumn oldWidget) {
    super.didUpdateWidget(oldWidget);
    final (before, after) = (oldWidget.children, widget.children);
    final isSame =
        before.length == after.length &&
        [for (var i = 0; i < after.length; i++) before[i].key == after[i].key]
            .every((same) => same);
    if (isSame) return;
    _order++;
    if (MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled) {
      _slide.value = 1;
    } else {
      _slide.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _way.dispose();
    _slide.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Sliding(
    way: _way,
    order: _order,
    children: [
      for (final child in widget.children)
        RepaintBoundary(key: ValueKey(child.key), child: child),
    ],
  );
}

class _Sliding extends MultiChildRenderObjectWidget {
  const new({required this.way, required this.order, required super.children});

  final Animation<double> way;
  final int order;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliding(way, order);

  @override
  void updateRenderObject(BuildContext context, _RenderSliding renderObject) =>
      renderObject
        ..way = way
        ..order = order;
}

class _Place extends ContainerBoxParentData<RenderBox> {
  /// How far from its place the child was seen when the order changed; `null`
  /// before the first layout.
  double? from;
}

class _RenderSliding extends RenderBox
    with
        ContainerRenderObjectMixin<RenderBox, _Place>,
        RenderBoxContainerDefaultsMixin<RenderBox, _Place> {
  new(this._way, this._order);

  Animation<double> _way;
  Animation<double> get way => _way;
  set way(Animation<double> value) {
    if (value == _way) return;
    if (attached) {
      _way.removeListener(markNeedsPaint);
      value.addListener(markNeedsPaint);
    }
    _way = value;
    markNeedsPaint();
  }

  int _order;
  int get order => _order;
  bool _isReordered = false;
  set order(int value) {
    if (value == _order) return;
    _order = value;
    _isReordered = true;
    markNeedsLayout();
  }

  /// The way that was painted last: a change on the way starts from there.
  double _painted = 1;

  @override
  void setupParentData(RenderBox child) {
    if (child.parentData is! _Place) child.parentData = _Place();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _way.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _way.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  void performLayout() {
    final width = BoxConstraints.tightFor(width: constraints.maxWidth);
    var y = 0.0;
    for (var child = firstChild; child != null; child = childAfter(child)) {
      child.layout(width, parentUsesSize: true);
      final place = child.parentData! as _Place;
      final from = place.from;
      if (from == null) {
        place.from = 0;
      } else if (_isReordered) {
        place.from = place.offset.dy + from * (1 - _painted) - y;
      }
      place.offset = Offset(0, y);
      y += child.size.height;
    }
    _isReordered = false;
    size = constraints.constrain(Size(constraints.maxWidth, y));
  }

  Offset _seenAt(_Place place) =>
      place.offset + Offset(0, (place.from ?? 0) * (1 - _way.value));

  @override
  void paint(PaintingContext context, Offset offset) {
    _painted = _way.value;
    // Who moves up passes over the others.
    for (final isRising in [false, true]) {
      for (var child = firstChild; child != null; child = childAfter(child)) {
        final place = child.parentData! as _Place;
        if (((place.from ?? 0) > 0) == isRising) {
          context.paintChild(child, offset + _seenAt(place));
        }
      }
    }
  }

  @override
  void applyPaintTransform(RenderBox child, Matrix4 transform) {
    final at = _seenAt(child.parentData! as _Place);
    transform.translateByDouble(at.dx, at.dy, 0, 1);
  }

  @override
  bool hitTestChildren(BoxHitTestResult result, {required Offset position}) =>
      defaultHitTestChildren(result, position: position);
}
