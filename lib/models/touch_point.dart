import 'package:flutter/material.dart';

class TouchPoint {
  final int id;
  final Offset position;
  final Color color;
  final DateTime timestamp;
  final double pressure;
  bool isSelected;
  bool isAnimating;

  TouchPoint({
    required this.id,
    required this.position,
    required this.color,
    required this.timestamp,
    this.pressure = 1.0,
    this.isSelected = false,
    this.isAnimating = false,
  });

  TouchPoint copyWith({
    int? id,
    Offset? position,
    Color? color,
    DateTime? timestamp,
    double? pressure,
    bool? isSelected,
    bool? isAnimating,
  }) {
    return TouchPoint(
      id: id ?? this.id,
      position: position ?? this.position,
      color: color ?? this.color,
      timestamp: timestamp ?? this.timestamp,
      pressure: pressure ?? this.pressure,
      isSelected: isSelected ?? this.isSelected,
      isAnimating: isAnimating ?? this.isAnimating,
    );
  }
}