import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import '../models/cable_model.dart';
import '../models/cable_map_state.dart';
import '../painters/cable_painter.dart';

/// Widget untuk canvas dengan zoom dan pan
class CableMapCanvas extends StatefulWidget {
  final CableMapState state;
  final Function(CableMapState)? onStateChanged;
  final Function(String?)? onCableSelected;
  final Function(String?)? onNodeSelected;

  const CableMapCanvas({
    super.key,
    required this.state,
    this.onStateChanged,
    this.onCableSelected,
    this.onNodeSelected,
  });

  @override
  State<CableMapCanvas> createState() => CableMapCanvasState();
}

/// State class untuk expose methods
class CableMapCanvasState extends State<CableMapCanvas> {
  double _scale = 1.0;
  Offset _panOffset = Offset.zero;
  Offset? _lastPanPosition;
  String? _selectedCableId;
  String? _selectedNodeId;
  String? _draggedNodeId;
  bool _isDrawingCable = false;
  List<Offset>? _currentCablePoints;

  void zoomIn() {
    setState(() {
      _scale = (_scale * 1.2).clamp(0.1, 5.0);
    });
  }

  void zoomOut() {
    setState(() {
      _scale = (_scale / 1.2).clamp(0.1, 5.0);
    });
  }

  void resetZoom() {
    setState(() {
      _scale = 1.0;
      _panOffset = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: _handleScaleStart,
      onScaleUpdate: _handleScaleUpdate,
      onScaleEnd: _handleScaleEnd,
      onTapDown: _handleTapDown,
      onLongPressStart: _handleLongPressStart,
      onPanStart: _handlePanStart,
      onPanUpdate: _handlePanUpdate,
      onPanEnd: _handlePanEnd,
      child: CustomPaint(
        painter: CablePainter(
          state: widget.state,
          selectedCableId: _selectedCableId,
          selectedNodeId: _selectedNodeId,
          scale: _scale,
          panOffset: _panOffset,
        ),
        size: Size.infinite,
      ),
    );
  }


  void _handleScaleStart(ScaleStartDetails details) {
    _lastPanPosition = details.localFocalPoint;
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    // Zoom dengan pinch gesture
    if (details.scale != 1.0) {
      setState(() {
        _scale = (_scale * details.scale).clamp(0.1, 5.0);
      });
    }

    // Pan dengan drag
    if (details.pointerCount == 1 && _lastPanPosition != null) {
      final delta = details.localFocalPoint - _lastPanPosition!;
      setState(() {
        _panOffset += delta;
      });
      _lastPanPosition = details.localFocalPoint;
    }
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    _lastPanPosition = null;
  }

  void _handleTapDown(TapDownDetails details) {
    final localPosition = _screenToWorld(details.localPosition);

    // Check jika klik pada node
    for (final node in widget.state.nodes) {
      final distance = (node.position - localPosition).distance;
      if (distance <= node.size) {
        setState(() {
          _selectedNodeId = node.id;
          _selectedCableId = null;
        });
        widget.onNodeSelected?.call(node.id);
        return;
      }
    }

    // Check jika klik pada kabel
    for (final cable in widget.state.cables) {
      if (_isPointNearCable(localPosition, cable)) {
        setState(() {
          _selectedCableId = cable.id;
          _selectedNodeId = null;
        });
        widget.onCableSelected?.call(cable.id);
        return;
      }
    }

    // Deselect jika klik di area kosong
    setState(() {
      _selectedCableId = null;
      _selectedNodeId = null;
    });
    widget.onCableSelected?.call(null);
    widget.onNodeSelected?.call(null);
  }

  void _handleLongPressStart(LongPressStartDetails details) {
    final localPosition = _screenToWorld(details.localPosition);

    // Check jika long press pada kabel untuk split
    for (final cable in widget.state.cables) {
      if (_isPointNearCable(localPosition, cable)) {
        final newState = widget.state.splitCable(cable.id, localPosition);
        widget.onStateChanged?.call(newState);
        return;
      }
    }
  }

  void _handlePanStart(DragStartDetails details) {
    final localPosition = _screenToWorld(details.localPosition);

    // Check jika mulai drag node
    for (final node in widget.state.nodes) {
      final distance = (node.position - localPosition).distance;
      if (distance <= node.size) {
        _draggedNodeId = node.id;
        return;
      }
    }

    // Jika tidak drag node, mulai drawing kabel baru
    _isDrawingCable = true;
    _currentCablePoints = [localPosition];
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    final localPosition = _screenToWorld(details.localPosition);

    if (_draggedNodeId != null) {
      // Update node position
      final newState = widget.state.updateNodePosition(_draggedNodeId!, localPosition);
      widget.onStateChanged?.call(newState);
    } else if (_isDrawingCable && _currentCablePoints != null) {
      // Update cable drawing
      setState(() {
        _currentCablePoints!.add(localPosition);
      });
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    if (_draggedNodeId != null) {
      _draggedNodeId = null;
    } else if (_isDrawingCable && _currentCablePoints != null && _currentCablePoints!.length >= 2) {
      // Selesai drawing kabel, buat kabel baru
      final newCable = Cable(
        id: 'cable_${DateTime.now().millisecondsSinceEpoch}',
        points: _currentCablePoints!,
        cores: [
          CableCore(id: 'core_1', color: Colors.blue),
          CableCore(id: 'core_2', color: Colors.red),
          CableCore(id: 'core_3', color: Colors.green),
        ],
        label: 'Cable ${widget.state.cables.length + 1}',
      );
      final newState = widget.state.addCable(newCable);
      widget.onStateChanged?.call(newState);
    }

    _isDrawingCable = false;
    _currentCablePoints = null;
  }


  bool _isPointNearCable(Offset point, Cable cable) {
    const threshold = 10.0;
    for (int i = 0; i < cable.points.length - 1; i++) {
      final start = cable.points[i];
      final end = cable.points[i + 1];
      final distance = _pointToLineDistance(point, start, end);
      if (distance <= threshold) {
        return true;
      }
    }
    return false;
  }

  double _pointToLineDistance(Offset point, Offset lineStart, Offset lineEnd) {
    final A = point.dx - lineStart.dx;
    final B = point.dy - lineStart.dy;
    final C = lineEnd.dx - lineStart.dx;
    final D = lineEnd.dy - lineStart.dy;

    final dot = A * C + B * D;
    final lenSq = C * C + D * D;
    final param = lenSq != 0 ? dot / lenSq : -1;

    Offset closestPoint;
    if (param < 0) {
      closestPoint = lineStart;
    } else if (param > 1) {
      closestPoint = lineEnd;
    } else {
      closestPoint = Offset(lineStart.dx + param * C, lineStart.dy + param * D);
    }

    final dx = point.dx - closestPoint.dx;
    final dy = point.dy - closestPoint.dy;
    return (dx * dx + dy * dy);
  }

  Offset _screenToWorld(Offset screenPosition) {
    // Convert screen coordinates ke world coordinates dengan mempertimbangkan zoom dan pan
    return Offset(
      (screenPosition.dx - _panOffset.dx) / _scale,
      (screenPosition.dy - _panOffset.dy) / _scale,
    );
  }
}

