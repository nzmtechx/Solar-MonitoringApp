import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// ─── Hourly Entry Model ────────────────────────────────────────────
class HourlyEntry {
  final String time;
  final double mw;
  final double mwh;
  final double kv;
  final double poa;

  const HourlyEntry({
    required this.time,
    required this.mw,
    required this.mwh,
    required this.kv,
    required this.poa,
  });

  factory HourlyEntry.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return HourlyEntry(
      time: data['time']?.toString() ?? '',
      mw: (data['mw'] as num?)?.toDouble() ?? 0.0,
      mwh: (data['mwh'] as num?)?.toDouble() ?? 0.0,
      kv: (data['kv'] as num?)?.toDouble() ?? 0.0,
      poa: (data['poa'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

// ─── Plant Model ───────────────────────────────────────────────────
class PlantModel {
  final String id;
  final String name;
  final Color color;
  final double dailyMWh;
  final double peakMW;
  final double totalPOA;
  final double voltage;
  final bool hasFault;
  final double capacityPercent;
  final String status;

  const PlantModel({
    required this.id,
    required this.name,
    required this.color,
    required this.dailyMWh,
    required this.peakMW,
    required this.totalPOA,
    required this.voltage,
    required this.hasFault,
    required this.capacityPercent,
    required this.status,
  });


  factory PlantModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PlantModel(
      id: doc.id,
      name: data['name']?.toString() ?? '',
      color: _hexToColor(data['color']?.toString() ?? '#4361EE'),
      dailyMWh: (data['dailyMWh'] as num?)?.toDouble() ?? 0.0,
      peakMW: (data['peakMW'] as num?)?.toDouble() ?? 0.0,
      totalPOA: (data['totalPOA'] as num?)?.toDouble() ?? 0.0,
      voltage: (data['voltage'] as num?)?.toDouble() ?? 0.0,
      hasFault: data['hasFault'] as bool? ?? false,
      capacityPercent: (data['capacityPercent'] as num?)?.toDouble() ?? 0.0,
      status: data['status']?.toString() ?? 'Normal',
    );
  }

  static Color _hexToColor(String hex) {
    hex = hex.replaceAll('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
}

// ─── Summary Model ─────────────────────────────────────────────────
class SummaryModel {
  final double totalMWh;
  final double monthlyMWh;
  final double ambientTemp;
  final double irradiance;
  final double windSpeed;
  final String weatherCondition;

  const SummaryModel({
    required this.totalMWh,
    required this.monthlyMWh,
    required this.ambientTemp,
    required this.irradiance,
    required this.windSpeed,
    required this.weatherCondition,
  });


  factory SummaryModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SummaryModel(
      totalMWh: (data['totalMWh'] as num?)?.toDouble() ?? 0.0,
      monthlyMWh: (data['monthlyMWh'] as num?)?.toDouble() ?? 0.0,
      ambientTemp: (data['ambientTemp'] as num?)?.toDouble() ?? 0.0,
      irradiance: (data['irradiance'] as num?)?.toDouble() ?? 0.0,
      windSpeed: (data['windSpeed'] as num?)?.toDouble() ?? 0.0,
      weatherCondition: data['weatherCondition']?.toString() ?? 'Clear',
    );
  }
}

// ─── Plant Service ─────────────────────────────────────────────────
class PlantService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<PlantModel>> getPlantsStream() {
    return _db.collection('plants').snapshots().map(
      (snapshot) {
        debugPrint('✅ Plants fetched: ${snapshot.docs.length}');
        for (var doc in snapshot.docs) {
          debugPrint('Plant doc: ${doc.id} → ${doc.data()}');
        }
        return snapshot.docs
            .map((doc) => PlantModel.fromFirestore(doc))
            .toList();
      },
    );
  }

  // Single plant stream
  Stream<PlantModel> getPlantStream(String plantId) {
    return _db
        .collection('plants')
        .doc(plantId)
        .snapshots()
        .map((doc) => PlantModel.fromFirestore(doc));
  }

  Stream<SummaryModel> getSummaryStream() {
    return _db
        .collection('summary')
        .doc('today')
        .snapshots()
        .map((doc) {
          debugPrint('✅ Summary fetched: ${doc.data()}');
          return SummaryModel.fromFirestore(doc);
        });
  }

  // Update plant
//   Future<void> updatePlant(String plantId, Map<String, dynamic> data) async {
//     await _db.collection('plants').doc(plantId).update(data);
//   }
// }

// Update plant
  Future<void> updatePlant(String plantId, Map<String, dynamic> data) async {
    await _db.collection('plants').doc(plantId).update(data);
  }

  // Hourly data stream
  Stream<List<HourlyEntry>> getHourlyStream(String plantId) {
    return _db
        .collection('plants')
        .doc(plantId)
        .collection('hourly_data')
        .orderBy(FieldPath.documentId)
        .snapshots()
        .map((snapshot) {
          debugPrint('✅ Hourly fetched: ${snapshot.docs.length}');
          return snapshot.docs
              .map((doc) => HourlyEntry.fromFirestore(doc))
              .toList();
        });
  }
}

// ─── Providers ─────────────────────────────────────────────────────
final plantServiceProvider = Provider<PlantService>((ref) => PlantService());

final plantsStreamProvider = StreamProvider<List<PlantModel>>((ref) {
  return ref.watch(plantServiceProvider).getPlantsStream();
});

final plantStreamProvider =
    StreamProvider.family<PlantModel, String>((ref, plantId) {
  return ref.watch(plantServiceProvider).getPlantStream(plantId);
});

// final summaryStreamProvider = StreamProvider<SummaryModel>((ref) {
//   return ref.watch(plantServiceProvider).getSummaryStream();
// });

final summaryStreamProvider = StreamProvider<SummaryModel>((ref) {
  return ref.watch(plantServiceProvider).getSummaryStream();
});

final hourlyStreamProvider =
    StreamProvider.family<List<HourlyEntry>, String>((ref, plantId) {
  return ref.watch(plantServiceProvider).getHourlyStream(plantId);
});