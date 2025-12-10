import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/cable_model.dart';
import '../models/cable_map_state.dart';

/// CustomPainter untuk menggambar cable map
class CablePainter extends CustomPainter {
  final CableMapState state;
  final String? selectedCableId;
  final String? selectedNodeId;
  final double scale;
  final Offset panOffset;

  CablePainter({
    required this.state,
    this.selectedCableId,
    this.selectedNodeId,
    this.scale = 1.0,
    this.panOffset = Offset.zero,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Apply transform untuk zoom dan pan
    canvas.save();
    canvas.translate(panOffset.dx, panOffset.dy);
    canvas.scale(scale);

    // Draw closures terlebih dahulu (background)
    for (final closure in state.closures) {
      _drawClosure(canvas, closure);
    }

    // Draw ODPs
    for (final odp in state.odps) {
      _drawODP(canvas, odp);
    }

    // Draw ODCs
    for (final odc in state.odcs) {
      _drawODC(canvas, odc);
    }

    // Draw splitters
    for (final splitter in state.splitters) {
      _drawSplitter(canvas, splitter);
    }

    // Draw cables
    for (final cable in state.cables) {
      _drawCable(canvas, cable);
    }

    // Draw nodes di atas kabel
    for (final node in state.nodes) {
      _drawNode(canvas, node);
    }

    canvas.restore();
  }

  void _drawCable(Canvas canvas, Cable cable) {
    if (cable.points.length < 2) return;

    final isSelected = cable.id == selectedCableId;
    final paint = Paint()
      ..strokeWidth = cable.thickness * (isSelected ? 1.5 : 1.0)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    // Draw setiap core dengan warna berbeda
    for (int i = 0; i < cable.cores.length; i++) {
      final core = cable.cores[i];
      paint.color = core.color;
      paint.strokeWidth = core.thickness * (isSelected ? 1.5 : 1.0);

      // Offset untuk multi-core (core sejajar)
      final offsetY = (i - (cable.cores.length - 1) / 2) * 3.0;
      final offsetPoints = cable.points.map((point) {
        return Offset(point.dx, point.dy + offsetY);
      }).toList();

      // Draw path
      final path = Path();
      path.moveTo(offsetPoints[0].dx, offsetPoints[0].dy);
      for (int j = 1; j < offsetPoints.length; j++) {
        if (j == 1 && offsetPoints.length > 2) {
          // Smooth curve untuk titik tengah
          final controlPoint = Offset(
            (offsetPoints[j - 1].dx + offsetPoints[j].dx) / 2,
            (offsetPoints[j - 1].dy + offsetPoints[j].dy) / 2,
          );
          path.quadraticBezierTo(
            controlPoint.dx,
            controlPoint.dy,
            offsetPoints[j].dx,
            offsetPoints[j].dy,
          );
        } else {
          path.lineTo(offsetPoints[j].dx, offsetPoints[j].dy);
        }
      }
      canvas.drawPath(path, paint);
    }

    // Draw label jika ada
    if (cable.label != null && cable.points.isNotEmpty) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: cable.label,
          style: TextStyle(
            color: Colors.black87,
            fontSize: 12 / scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      final labelPosition = cable.points[cable.points.length ~/ 2];
      textPainter.paint(
        canvas,
        Offset(labelPosition.dx - textPainter.width / 2, labelPosition.dy - 20),
      );
    }

    // Highlight jika selected
    if (isSelected) {
      final highlightPaint = Paint()
        ..color = Colors.blue.withOpacity(0.2)
        ..strokeWidth = cable.thickness * 2.5
        ..style = PaintingStyle.stroke;
      final highlightPath = Path();
      highlightPath.moveTo(cable.points[0].dx, cable.points[0].dy);
      for (int i = 1; i < cable.points.length; i++) {
        highlightPath.lineTo(cable.points[i].dx, cable.points[i].dy);
      }
      canvas.drawPath(highlightPath, highlightPaint);
    }
  }

  void _drawNode(Canvas canvas, Node node) {
    final isSelected = node.id == selectedNodeId;
    final paint = Paint()
      ..color = node.color
      ..style = PaintingStyle.fill;

    // Draw node berdasarkan type
    switch (node.type) {
      case NodeType.connection:
        canvas.drawCircle(node.position, node.size / 2, paint);
        // Draw border
        final borderPaint = Paint()
          ..color = Colors.black
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2;
        canvas.drawCircle(node.position, node.size / 2, borderPaint);
        break;
      case NodeType.split:
        // Draw diamond shape untuk split node
        final path = Path();
        path.moveTo(node.position.dx, node.position.dy - node.size / 2);
        path.lineTo(node.position.dx + node.size / 2, node.position.dy);
        path.lineTo(node.position.dx, node.position.dy + node.size / 2);
        path.lineTo(node.position.dx - node.size / 2, node.position.dy);
        path.close();
        canvas.drawPath(path, paint);
        break;
      case NodeType.endpoint:
        canvas.drawCircle(node.position, node.size / 2, paint);
        // Draw inner circle
        final innerPaint = Paint()
          ..color = Colors.white
          ..style = PaintingStyle.fill;
        canvas.drawCircle(node.position, node.size / 4, innerPaint);
        break;
    }

    // Highlight jika selected
    if (isSelected) {
      final highlightPaint = Paint()
        ..color = Colors.blue.withOpacity(0.3)
        ..style = PaintingStyle.fill;
      canvas.drawCircle(node.position, node.size, highlightPaint);
    }

    // Draw label
    if (node.label != null) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: node.label,
          style: TextStyle(
            color: Colors.black87,
            fontSize: 10 / scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          node.position.dx - textPainter.width / 2,
          node.position.dy + node.size / 2 + 5,
        ),
      );
    }
  }

  void _drawClosure(Canvas canvas, Closure closure) {
    final paint = Paint()
      ..color = closure.color
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final rect = closure.rect;
    canvas.drawRect(rect, paint);
    canvas.drawRect(rect, borderPaint);

    // Draw label
    if (closure.label != null) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: closure.label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 12 / scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          closure.position.dx + (closure.size.width - textPainter.width) / 2,
          closure.position.dy + (closure.size.height - textPainter.height) / 2,
        ),
      );
    }
  }

  void _drawODP(Canvas canvas, ODP odp) {
    final paint = Paint()
      ..color = odp.color
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw hexagon shape untuk ODP
    final path = Path();
    final radius = 25.0;
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 - 30).toDouble();
      final x = odp.position.dx + radius * _cos(angle);
      final y = odp.position.dy + radius * _sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);

    // Draw label
    if (odp.label != null) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: odp.label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 10 / scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          odp.position.dx - textPainter.width / 2,
          odp.position.dy - textPainter.height / 2,
        ),
      );
    }
  }

  void _drawODC(Canvas canvas, ODC odc) {
    final paint = Paint()
      ..color = odc.color
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw rectangle dengan sudut rounded untuk ODC
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: odc.position,
        width: 60,
        height: 40,
      ),
      const Radius.circular(5),
    );
    canvas.drawRRect(rect, paint);
    canvas.drawRRect(rect, borderPaint);

    // Draw label
    if (odc.label != null) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: odc.label,
          style: TextStyle(
            color: Colors.white,
            fontSize: 10 / scale,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          odc.position.dx - textPainter.width / 2,
          odc.position.dy - textPainter.height / 2,
        ),
      );
    }
  }

  void _drawSplitter(Canvas canvas, Splitter splitter) {
    final paint = Paint()
      ..color = splitter.color
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw circle untuk splitter
    canvas.drawCircle(splitter.position, 20, paint);
    canvas.drawCircle(splitter.position, 20, borderPaint);

    // Draw split ratio text
    final textPainter = TextPainter(
      text: TextSpan(
        text: '1:${splitter.splitRatio.toString()}',
        style: TextStyle(
          color: Colors.white,
          fontSize: 10 / scale,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        splitter.position.dx - textPainter.width / 2,
        splitter.position.dy - textPainter.height / 2,
      ),
    );

    // Draw label
    if (splitter.label != null) {
      final labelPainter = TextPainter(
        text: TextSpan(
          text: splitter.label,
          style: TextStyle(
            color: Colors.black87,
            fontSize: 9 / scale,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      labelPainter.layout();
      labelPainter.paint(
        canvas,
        Offset(
          splitter.position.dx - labelPainter.width / 2,
          splitter.position.dy + 25,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(CablePainter oldDelegate) {
    return oldDelegate.state != state ||
        oldDelegate.selectedCableId != selectedCableId ||
        oldDelegate.selectedNodeId != selectedNodeId ||
        oldDelegate.scale != scale ||
        oldDelegate.panOffset != panOffset;
  }
}

// Helper untuk menghitung cos dan sin dalam radians
double _cos(double degrees) {
  return math.cos(degrees * math.pi / 180);
}

double _sin(double degrees) {
  return math.sin(degrees * math.pi / 180);
}

