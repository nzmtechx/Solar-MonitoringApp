import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

//  Models

class PlantModel {
  final String id;
  final String name;
  final Color color;
  final bool hasFault;
  final double dailyMWh;
  final double peakMW;
  final double voltage;
  final double totalPOA;
  final double capacityPercent;

  const PlantModel({
    required this.id,
    required this.name,
    required this.color,
    required this.hasFault,
    required this.dailyMWh,
    required this.peakMW,
    required this.voltage,
    required this.totalPOA,
    required this.capacityPercent,
  });

  factory PlantModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PlantModel(
      id: doc.id,
      name: data['name'] ?? '',
      color: Color(int.tryParse((data['colorHex'] ?? '4280391411').toString()) ?? 0xFF4CAF50),
      hasFault: data['hasFault'] ?? false,
      dailyMWh: (data['dailyMWh'] ?? 0).toDouble(),
      peakMW: (data['peakMW'] ?? 0).toDouble(),
      voltage: (data['voltage'] ?? 132).toDouble(),
      totalPOA: (data['totalPOA'] ?? 0).toDouble(),
      capacityPercent: (data['capacityPercent'] ?? 0).toDouble(),
    );
  }
}

class SummaryModel {
  final double totalMWh;
  final double monthlyMWh;
  final String weatherCondition;
  final double ambientTemp;
  final double irradiance;
  final double windSpeed;

  const SummaryModel({
    required this.totalMWh,
    required this.monthlyMWh,
    required this.weatherCondition,
    required this.ambientTemp,
    required this.irradiance,
    required this.windSpeed,
  });

  factory SummaryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SummaryModel(
      totalMWh: (data['totalMWh'] ?? 0).toDouble(),
      monthlyMWh: (data['monthlyMWh'] ?? 0).toDouble(),
      weatherCondition: data['weatherCondition'] ?? 'Clear',
      ambientTemp: (data['ambientTemp'] ?? 0).toDouble(),
      irradiance: (data['irradiance'] ?? 0).toDouble(),
      windSpeed: (data['windSpeed'] ?? 0).toDouble(),
    );
  }
}

//  Firestore Instance 

final _db = FirebaseFirestore.instance;

//  Plants Stream Provider 

final plantsStreamProvider = StreamProvider<List<PlantModel>>((ref) {
  return _db
      .collection('plants')
      .orderBy('name')
      .snapshots()
      .map((snap) => snap.docs.map(PlantModel.fromFirestore).toList());
});

//  Summary Stream Provider 

final summaryStreamProvider = StreamProvider<SummaryModel>((ref) {
  final today = DateTime.now();
  final docId =
      '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';

  return _db
      .collection('summary')
      .doc(docId)
      .snapshots()
      .map((snap) {
    if (!snap.exists) {
      // Default if document not found
      return const SummaryModel(
        totalMWh: 0,
        monthlyMWh: 0,
        weatherCondition: 'Clear',
        ambientTemp: 0,
        irradiance: 0,
        windSpeed: 0,
      );
    }
    return SummaryModel.fromFirestore(snap);
  });
});