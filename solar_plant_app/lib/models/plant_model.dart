import 'package:flutter/material.dart';

class PlantModel {
  final String id;
  final String name;
  final String color;
  final String status;
  final double dailyMWh;
  final double peakMW;
  final double capacityPercent;
  final bool hasFault;
  final double voltage;
  final double totalPOA;

  PlantModel({
    required this.id,
    required this.name,
    required this.color,
    required this.status,
    required this.dailyMWh,
    required this.peakMW,
    required this.capacityPercent,
    required this.hasFault,
    required this.voltage,
    required this.totalPOA,
  });

  factory PlantModel.fromMap(Map<String, dynamic> map, String id) {
    return PlantModel(
      id: id,
      name: map['name'] ?? '',
      color: map['color'] ?? '#4361EE',
      status: map['status'] ?? 'Normal',
      dailyMWh: (map['dailyMWh'] ?? 0).toDouble(),
      peakMW: (map['peakMW'] ?? 0).toDouble(),
      capacityPercent: (map['capacityPercent'] ?? 0).toDouble(),
      hasFault: map['hasFault'] ?? false,
      voltage: (map['voltage'] ?? 0).toDouble(),
      totalPOA: (map['totalPOA'] ?? 0).toDouble(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'color': color,
      'status': status,
      'dailyMWh': dailyMWh,
      'peakMW': peakMW,
      'capacityPercent': capacityPercent,
      'hasFault': hasFault,
      'voltage': voltage,
      'totalPOA': totalPOA,
    };
  }

  Color get plantColor {
    try {
      return Color(int.parse(color.replaceAll('#', '0xFF')));
    } catch (_) {
      return const Color(0xFF4361EE);
    }
  }
}