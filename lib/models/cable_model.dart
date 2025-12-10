import 'package:flutter/material.dart';

/// Model untuk kabel dengan multi-core
class Cable {
  final String id;
  final List<Offset> points;
  final List<CableCore> cores;
  final double thickness;
  final String? label;

  Cable({
    required this.id,
    required this.points,
    required this.cores,
    this.thickness = 3.0,
    this.label,
  });

  Cable copyWith({
    String? id,
    List<Offset>? points,
    List<CableCore>? cores,
    double? thickness,
    String? label,
  }) {
    return Cable(
      id: id ?? this.id,
      points: points ?? this.points,
      cores: cores ?? this.cores,
      thickness: thickness ?? this.thickness,
      label: label ?? this.label,
    );
  }
}

/// Model untuk core kabel (warna berbeda)
class CableCore {
  final String id;
  final Color color;
  final String? label;
  final double thickness;

  CableCore({
    required this.id,
    required this.color,
    this.label,
    this.thickness = 1.5,
  });
}

/// Model untuk node (titik koneksi)
class Node {
  final String id;
  final Offset position;
  final NodeType type;
  final String? label;
  final double size;
  final Color color;

  Node({
    required this.id,
    required this.position,
    required this.type,
    this.label,
    this.size = 20.0,
    this.color = Colors.blue,
  });

  Node copyWith({
    String? id,
    Offset? position,
    NodeType? type,
    String? label,
    double? size,
    Color? color,
  }) {
    return Node(
      id: id ?? this.id,
      position: position ?? this.position,
      type: type ?? this.type,
      label: label ?? this.label,
      size: size ?? this.size,
      color: color ?? this.color,
    );
  }
}

enum NodeType {
  connection, // Titik koneksi biasa
  split, // Split node (untuk split kabel)
  endpoint, // Endpoint
}

/// Model untuk Closure (box)
class Closure {
  final String id;
  final Offset position;
  final Size size;
  final String? label;
  final Color color;

  Closure({
    required this.id,
    required this.position,
    this.size = const Size(80, 60),
    this.label,
    this.color = Colors.grey,
  });

  Closure copyWith({
    String? id,
    Offset? position,
    Size? size,
    String? label,
    Color? color,
  }) {
    return Closure(
      id: id ?? this.id,
      position: position ?? this.position,
      size: size ?? this.size,
      label: label ?? this.label,
      color: color ?? this.color,
    );
  }

  Rect get rect => Rect.fromLTWH(position.dx, position.dy, size.width, size.height);
}

/// Model untuk ODP (Optical Distribution Point)
class ODP {
  final String id;
  final Offset position;
  final String? label;
  final Color color;

  ODP({
    required this.id,
    required this.position,
    this.label,
    this.color = Colors.orange,
  });

  ODP copyWith({
    String? id,
    Offset? position,
    String? label,
    Color? color,
  }) {
    return ODP(
      id: id ?? this.id,
      position: position ?? this.position,
      label: label ?? this.label,
      color: color ?? this.color,
    );
  }
}

/// Model untuk ODC (Optical Distribution Cabinet)
class ODC {
  final String id;
  final Offset position;
  final String? label;
  final Color color;

  ODC({
    required this.id,
    required this.position,
    this.label,
    this.color = Colors.purple,
  });

  ODC copyWith({
    String? id,
    Offset? position,
    String? label,
    Color? color,
  }) {
    return ODC(
      id: id ?? this.id,
      position: position ?? this.position,
      label: label ?? this.label,
      color: color ?? this.color,
    );
  }
}

/// Model untuk Splitter
class Splitter {
  final String id;
  final Offset position;
  final int splitRatio; // 1:2, 1:4, 1:8, dll
  final String? label;
  final Color color;

  Splitter({
    required this.id,
    required this.position,
    this.splitRatio = 2,
    this.label,
    this.color = Colors.green,
  });

  Splitter copyWith({
    String? id,
    Offset? position,
    int? splitRatio,
    String? label,
    Color? color,
  }) {
    return Splitter(
      id: id ?? this.id,
      position: position ?? this.position,
      splitRatio: splitRatio ?? this.splitRatio,
      label: label ?? this.label,
      color: color ?? this.color,
    );
  }
}

/// Model untuk relasi antara node dan kabel
class CableConnection {
  final String cableId;
  final String nodeId;
  final int coreIndex; // Index core yang terhubung

  CableConnection({
    required this.cableId,
    required this.nodeId,
    required this.coreIndex,
  });
}

