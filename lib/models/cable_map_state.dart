import 'package:flutter/material.dart';
import 'cable_model.dart';

/// State management untuk cable map
class CableMapState {
  final List<Cable> cables;
  final List<Node> nodes;
  final List<Closure> closures;
  final List<ODP> odps;
  final List<ODC> odcs;
  final List<Splitter> splitters;
  final List<CableConnection> connections;

  CableMapState({
    List<Cable>? cables,
    List<Node>? nodes,
    List<Closure>? closures,
    List<ODP>? odps,
    List<ODC>? odcs,
    List<Splitter>? splitters,
    List<CableConnection>? connections,
  })  : cables = cables ?? [],
        nodes = nodes ?? [],
        closures = closures ?? [],
        odps = odps ?? [],
        odcs = odcs ?? [],
        splitters = splitters ?? [],
        connections = connections ?? [];

  CableMapState copyWith({
    List<Cable>? cables,
    List<Node>? nodes,
    List<Closure>? closures,
    List<ODP>? odps,
    List<ODC>? odcs,
    List<Splitter>? splitters,
    List<CableConnection>? connections,
  }) {
    return CableMapState(
      cables: cables ?? this.cables,
      nodes: nodes ?? this.nodes,
      closures: closures ?? this.closures,
      odps: odps ?? this.odps,
      odcs: odcs ?? this.odcs,
      splitters: splitters ?? this.splitters,
      connections: connections ?? this.connections,
    );
  }

  /// Menambahkan kabel baru
  CableMapState addCable(Cable cable) {
    return copyWith(cables: [...cables, cable]);
  }

  /// Menambahkan node baru
  CableMapState addNode(Node node) {
    return copyWith(nodes: [...nodes, node]);
  }

  /// Menambahkan closure baru
  CableMapState addClosure(Closure closure) {
    return copyWith(closures: [...closures, closure]);
  }

  /// Menambahkan ODP baru
  CableMapState addODP(ODP odp) {
    return copyWith(odps: [...odps, odp]);
  }

  /// Menambahkan ODC baru
  CableMapState addODC(ODC odc) {
    return copyWith(odcs: [...odcs, odc]);
  }

  /// Menambahkan splitter baru
  CableMapState addSplitter(Splitter splitter) {
    return copyWith(splitters: [...splitters, splitter]);
  }

  /// Update node position
  CableMapState updateNodePosition(String nodeId, Offset newPosition) {
    return copyWith(
      nodes: nodes.map((node) {
        if (node.id == nodeId) {
          return node.copyWith(position: newPosition);
        }
        return node;
      }).toList(),
    );
  }

  /// Split kabel pada titik tertentu
  CableMapState splitCable(String cableId, Offset splitPoint) {
    final cable = cables.firstWhere((c) => c.id == cableId);
    final splitNode = Node(
      id: 'split_${DateTime.now().millisecondsSinceEpoch}',
      position: splitPoint,
      type: NodeType.split,
      color: Colors.red,
    );

    // Cari index terdekat untuk split
    int splitIndex = 0;
    double minDistance = double.infinity;
    for (int i = 0; i < cable.points.length - 1; i++) {
      final segmentStart = cable.points[i];
      final segmentEnd = cable.points[i + 1];
      final distance = _pointToLineDistance(splitPoint, segmentStart, segmentEnd);
      if (distance < minDistance) {
        minDistance = distance;
        splitIndex = i + 1;
      }
    }

    // Buat dua kabel baru dari split point
    final cable1Points = [...cable.points.sublist(0, splitIndex), splitPoint];
    final cable2Points = [splitPoint, ...cable.points.sublist(splitIndex)];

    final newCable1 = cable.copyWith(
      id: '${cable.id}_1',
      points: cable1Points,
    );
    final newCable2 = cable.copyWith(
      id: '${cable.id}_2',
      points: cable2Points,
    );

    final updatedCables = cables
        .where((c) => c.id != cableId)
        .followedBy([newCable1, newCable2])
        .toList();

    return copyWith(
      cables: updatedCables,
      nodes: [...nodes, splitNode],
    );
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

  /// Menghapus item berdasarkan ID
  CableMapState removeItem(String id) {
    return copyWith(
      cables: cables.where((c) => c.id != id).toList(),
      nodes: nodes.where((n) => n.id != id).toList(),
      closures: closures.where((c) => c.id != id).toList(),
      odps: odps.where((o) => o.id != id).toList(),
      odcs: odcs.where((o) => o.id != id).toList(),
      splitters: splitters.where((s) => s.id != id).toList(),
    );
  }
}

