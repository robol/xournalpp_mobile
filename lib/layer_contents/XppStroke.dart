import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:xml/xml.dart';
import 'package:xournalpp/src/HexColor.dart';
import 'package:xournalpp/src/XppLayer.dart';
import 'package:xournalpp/src/XppPageContentWidget.dart';
import 'package:xournalpp/widgets/ToolBoxBottomSheet.dart';

abstract class XppStroke extends XppContent {
  static const int _renderChunkPointCount = 128;

  XppStroke({
    this.tool = XppStrokeTool.PEN,
    this.points,
    this.color,
    this.editingTool,
  });

  XppStrokeTool tool;
  List<XppStrokePoint>? points;
  Color? color;
  EditingTool? editingTool;
  int? fill;
  XppStrokeBounds? _cachedBounds;

  @override
  Offset getOffset() {
    if (points!.isEmpty) return Offset(0, 0);
    return _strokeBounds.rect.topLeft;
  }

  Offset get bottomRight {
    if (points!.isEmpty) return Offset(0, 0);
    return _strokeBounds.rect.bottomRight;
  }

  @override
  Rect? get eraseBounds {
    if (points!.isEmpty) return null;
    return _strokeBounds.rect;
  }

  @override
  XppPageContentWidget render({
    void Function(XppContent newContent)? onReplace,
    void Function(PointerDownEvent event)? onPointerDown,
    bool selectionMode = false,
    bool selected = false,
    VoidCallback? onSelect,
  }) {
    if (points!.isEmpty) {
      return XppPageContentWidget(child: (Container()));
    }
    Color? colorToUse = color;
    if (tool == XppStrokeTool.ERASER) colorToUse = Colors.white;
    if (tool == XppStrokeTool.HIGHLIGHTER) {
      colorToUse = color!.withValues(alpha: .5);
    }
    final strokeBounds = _strokeBounds;
    final chunks = fill == null ? _chunkPoints(points!) : [points!];
    return XppPageContentWidget(
      child: SizedBox(
        width: strokeBounds.rect.width,
        height: strokeBounds.rect.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: chunks.map((chunk) {
            final bounds = XppStrokeBounds.fromPoints(chunk);
            final localRect = bounds.rect.shift(-strokeBounds.rect.topLeft);
            return Positioned.fromRect(
              rect: localRect,
              child: RepaintBoundary(
                child: CustomPaint(
                  foregroundPainter: XppStrokePainter(
                    points: chunk,
                    color: colorToUse,
                    topLeft: bounds.rect.topLeft,
                    smoothPressure: tool == XppStrokeTool.PEN,
                    fill: fill,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
      onPointerDown: onPointerDown,
      selectionMode: selectionMode,
      selected: selected,
      onSelect: onSelect,
    );
  }

  List<List<XppStrokePoint>> _chunkPoints(List<XppStrokePoint> points) {
    if (points.length <= _renderChunkPointCount) return [points];

    final chunks = <List<XppStrokePoint>>[];
    for (
      int start = 0;
      start < points.length;
      start += _renderChunkPointCount
    ) {
      final end = (start + _renderChunkPointCount).clamp(0, points.length);
      final chunkStart = start == 0 ? start : start - 1;
      chunks.add(points.sublist(chunkStart, end));
    }
    return chunks;
  }

  @override
  XmlElement toXmlElement() {
    late String toolString;
    switch (tool) {
      case XppStrokeTool.PEN:
        toolString = 'pen';
        break;
      case XppStrokeTool.HIGHLIGHTER:
        toolString = 'highlighter';
        break;
      case XppStrokeTool.ERASER:
        toolString = 'eraser';
        break;
    }
    XmlElement node = XmlElement(
      XmlName.parts('stroke'),
      [
        XmlAttribute(XmlName.parts('tool'), toolString),
        XmlAttribute(XmlName.parts('color'), color!.toHexTriplet()),
        if (fill != null) XmlAttribute(XmlName.parts('fill'), '$fill'),
        XmlAttribute(
          XmlName.parts('width'),
          points!.map((e) => _formatStrokeNumber(e.width!)).join(' '),
        ),
      ],
      [
        XmlText(
          points!
              .map(
                (e) =>
                    '${_formatStrokeNumber(e.x!)} ${_formatStrokeNumber(e.y!)}',
              )
              .join(' '),
        ),
      ],
    );
    return node;
  }

  @override
  XppContentEraseData eraseWhere({Offset? coordinates, double? radius}) {
    if (coordinates == null || radius == null || points!.isEmpty) {
      return XppContentEraseData();
    }
    if (!_mightErase(coordinates: coordinates, radius: radius)) {
      return XppContentEraseData();
    }
    if (fill != null &&
        points!.any(
          (point) => _shouldRemovePoint(point, coordinates, radius),
        )) {
      return XppContentEraseData(affected: true, delete: true);
    }

    List<XppStroke> newStrokes = [];
    List<XppStrokePoint> currentSegment = [];
    bool removedAnyPoint = false;

    for (final point in points!) {
      if (_shouldRemovePoint(point, coordinates, radius)) {
        removedAnyPoint = true;
        if (currentSegment.isNotEmpty) {
          newStrokes.add(newStroke(color: color, points: currentSegment));
          currentSegment = [];
        }
        continue;
      }

      currentSegment.add(point);
    }

    if (!removedAnyPoint) return XppContentEraseData();

    if (currentSegment.isNotEmpty) {
      newStrokes.add(newStroke(color: color, points: currentSegment));
    }

    return XppContentEraseData(
      affected: true,
      delete: newStrokes.isEmpty,
      newContent: newStrokes,
    );
  }

  /// Apply the same point-removal predicate as repeated eraseWhere calls,
  /// visiting the stroke once. Path samples are indexed in page coordinates.
  XppContentEraseData eraseAlongPath(List<Offset> coordinates, double radius) {
    return _erasePathSteps(coordinates, radius).last!;
  }

  /// Yield between bounded chunks while retaining the exact synchronous split
  /// algorithm. No persistent content is mutated while this is running.
  Future<XppContentEraseData> eraseAlongPathBatched(
    List<Offset> coordinates,
    double radius,
  ) async {
    for (final result in _erasePathSteps(coordinates, radius)) {
      if (result != null) return result;
      await Future<void>.delayed(Duration.zero);
    }
    return XppContentEraseData();
  }

  Iterable<XppContentEraseData?> _erasePathSteps(
    List<Offset> coordinates,
    double radius,
  ) sync* {
    final source = points;
    if (source == null || source.isEmpty || coordinates.isEmpty) {
      yield XppContentEraseData();
      return;
    }
    var work = 0;
    var maxWidth = 0.0;
    for (final point in source) {
      maxWidth = math.max(maxWidth, point.width ?? 0);
      if (++work % 512 == 0) yield null;
    }
    final cellSize = math.max(1.0, radius + maxWidth);
    final cells = <(int, int), List<Offset>>{};
    for (final coordinate in coordinates) {
      if (++work % 512 == 0) yield null;
      (cells[(
                (coordinate.dx / cellSize).floor(),
                (coordinate.dy / cellSize).floor(),
              )] ??=
              [])
          .add(coordinate);
    }
    bool removes(XppStrokePoint point) {
      final extent = (point.width! + radius) / 2;
      for (
        var x = ((point.x! - extent) / cellSize).floor();
        x <= ((point.x! + extent) / cellSize).floor();
        x++
      ) {
        for (
          var y = ((point.y! - extent) / cellSize).floor();
          y <= ((point.y! + extent) / cellSize).floor();
          y++
        ) {
          for (final coordinate in cells[(x, y)] ?? const <Offset>[]) {
            if (_shouldRemovePoint(point, coordinate, radius)) return true;
          }
        }
      }
      return false;
    }

    final strokes = <XppStroke>[];
    var segment = <XppStrokePoint>[];
    var affected = false;
    for (final point in source) {
      if (++work % 512 == 0) yield null;
      if (removes(point)) {
        affected = true;
        if (segment.isNotEmpty) {
          strokes.add(newStroke(color: color, points: segment));
          segment = [];
        }
      } else {
        segment.add(point);
      }
    }
    if (!affected) {
      yield XppContentEraseData();
      return;
    }
    if (fill != null) {
      yield XppContentEraseData(affected: true, delete: true);
      return;
    }
    if (segment.isNotEmpty)
      strokes.add(newStroke(color: color, points: segment));
    yield XppContentEraseData(
      affected: true,
      delete: strokes.isEmpty,
      newContent: strokes,
    );
  }

  XppStroke newStroke({Color? color, List<XppStrokePoint>? points});

  @override
  XppContent translatedBy(Offset delta) => newStroke(
    color: color,
    points: points
        ?.map(
          (point) => XppStrokePoint(
            x: point.x == null ? null : point.x! + delta.dx,
            y: point.y == null ? null : point.y! + delta.dy,
            width: point.width,
          ),
        )
        .toList(),
  )..fill = fill;

  XppStrokeBounds get _strokeBounds {
    return _cachedBounds ??= XppStrokeBounds.fromPoints(points!);
  }

  bool _mightErase({required Offset coordinates, required double radius}) {
    return _strokeBounds.rect.inflate(radius / 2).contains(coordinates);
  }

  bool _shouldRemovePoint(
    XppStrokePoint element,
    Offset coordinates,
    double radius,
  ) {
    return ((element.x! - coordinates.dx).abs() <
            (element.width! + radius) / 2 &&
        (element.y! - coordinates.dy).abs() < (element.width! + radius) / 2);
  }

  static XppStroke byTool({
    required XppStrokeTool tool,
    List<XppStrokePoint>? points,
    Color? color,
  }) {
    XppStroke? stroke;
    switch (tool) {
      case XppStrokeTool.PEN:
        stroke = XppStrokePen(color: color, points: points);
        break;
      case XppStrokeTool.HIGHLIGHTER:
        stroke = XppStrokeHighlight(color: color, points: points);
        break;
      case XppStrokeTool.ERASER:
        stroke = XppStrokeEraser(color: color, points: points);
        break;
    }
    return stroke;
  }
}

/// Six significant decimal digits bound the precision written to notebooks.
/// Parsing the rounded value removes unnecessary trailing zeros and preserves
/// small nonzero values through scientific notation when needed.
String _formatStrokeNumber(double value) =>
    double.parse(value.toStringAsPrecision(6)).toString();

class XppStrokePen extends XppStroke {
  XppStrokeTool tool = XppStrokeTool.PEN;
  List<XppStrokePoint>? points;
  Color? color;

  EditingTool? editingTool;
  XppStrokePen({this.points, this.color})
    : super(
        points: points,
        color: color,
        tool: XppStrokeTool.PEN,
        editingTool: EditingTool.STYLUS,
      );

  @override
  XppStroke newStroke({Color? color, List<XppStrokePoint>? points}) {
    return XppStrokePen(points: points, color: color);
  }
}

class XppStrokeEraser extends XppStroke {
  XppStrokeTool tool = XppStrokeTool.ERASER;
  List<XppStrokePoint>? points;
  Color? color;

  EditingTool? editingTool;
  XppStrokeEraser({this.points, this.color})
    : super(
        points: points,
        color: color,
        tool: XppStrokeTool.ERASER,
        editingTool: EditingTool.ERASER,
      );

  @override
  XppStroke newStroke({Color? color, List<XppStrokePoint>? points}) {
    return XppStrokeEraser(points: points, color: color);
  }
}

class XppStrokeHighlight extends XppStroke {
  XppStrokeTool tool = XppStrokeTool.HIGHLIGHTER;
  List<XppStrokePoint>? points;
  Color? color;

  EditingTool? editingTool;
  XppStrokeHighlight({this.points, this.color})
    : super(
        points: points,
        color: color,
        tool: XppStrokeTool.HIGHLIGHTER,
        editingTool: EditingTool.HIGHLIGHT,
      );

  @override
  XppStroke newStroke({Color? color, List<XppStrokePoint>? points}) {
    return XppStrokeHighlight(points: points, color: color);
  }
}

class XppStrokePainter extends CustomPainter {
  final List<XppStrokePoint>? points;
  final Color? color;
  final Offset? topLeft;
  final bool? smoothPressure;
  final int? fill;

  XppStrokePainter({
    this.points,
    this.color,
    this.topLeft,
    this.smoothPressure,
    this.fill,
    Listenable? repaint,
  }) : super(repaint: repaint);

  @override
  void paint(Canvas canvas, Size size) {
    if (points!.isEmpty) return;
    if (fill != null && points!.length > 2) {
      final path = Path()
        ..moveTo(
          points!.first.x! - topLeft!.dx,
          points!.first.y! - topLeft!.dy,
        );
      for (final point in points!.skip(1)) {
        path.lineTo(point.x! - topLeft!.dx, point.y! - topLeft!.dy);
      }
      path.close();
      canvas.drawPath(
        path,
        Paint()
          ..color = color!.withValues(alpha: fill!.clamp(0, 255) / 255)
          ..style = PaintingStyle.fill,
      );
    }
    if (points!.length == 1) {
      var paint = Paint()
        ..color = color!
        ..strokeWidth = points![0].width ?? 5
        ..style = PaintingStyle.fill
        ..strokeCap = StrokeCap.round;

      Offset offset = points![0].offset;
      canvas.drawCircle(
        Offset(offset.dx - topLeft!.dx, offset.dy - topLeft!.dy),
        paint.strokeWidth / 2,
        paint,
      );
    }
    if (smoothPressure!) {
      for (int i = 1; i < points!.length; i++) {
        var paint = Paint()
          ..color = color!
          ..strokeWidth = points![i].width ?? 5
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round;

        final start = points![i - 1].offset;
        final end = points![i].offset;
        canvas.drawLine(
          Offset(start.dx - topLeft!.dx, start.dy - topLeft!.dy),
          Offset(end.dx - topLeft!.dx, end.dy - topLeft!.dy),
          paint,
        );
      }
    } else {
      double width = 0;

      var path = Path();
      path.moveTo(
        points![0].offset.dx - topLeft!.dx,
        points![0].offset.dy - topLeft!.dy,
      );
      for (int i = 1; i < points!.length; i++) {
        Offset offset = points![i].offset;
        path.lineTo(offset.dx - topLeft!.dx, offset.dy - topLeft!.dy);
        width += points![i].width!;
      }
      width /= points!.length;
      var paint = Paint()
        ..color = color!
        ..strokeWidth = width
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant XppStrokePainter oldDelegate) {
    return oldDelegate.points != points ||
        oldDelegate.color != color ||
        oldDelegate.topLeft != topLeft ||
        oldDelegate.smoothPressure != smoothPressure;
  }
}

enum XppStrokeTool { PEN, HIGHLIGHTER, ERASER }

class XppStrokePoint {
  final double? x;
  final double? y;
  final double? width;

  XppStrokePoint({this.x, this.y, this.width});

  Offset get offset => Offset(x!, y!);
}

class XppStrokeBounds {
  final Rect rect;

  XppStrokeBounds._(this.rect);

  factory XppStrokeBounds.fromPoints(List<XppStrokePoint> points) {
    final firstPoint = points.first;
    double left = firstPoint.x!;
    double top = firstPoint.y!;
    double right = firstPoint.x!;
    double bottom = firstPoint.y!;
    double maxWidth = firstPoint.width ?? 1;

    for (final point in points) {
      final x = point.x!;
      final y = point.y!;
      final width = point.width ?? 1;

      if (x < left) left = x;
      if (x > right) right = x;
      if (y < top) top = y;
      if (y > bottom) bottom = y;
      if (width > maxWidth) maxWidth = width;
    }

    final padding = (maxWidth / 2) + 2;
    return XppStrokeBounds._(
      Rect.fromLTRB(left, top, right, bottom).inflate(padding),
    );
  }
}
