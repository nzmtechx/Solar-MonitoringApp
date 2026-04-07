import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/legacy.dart';

class DailyDataState {
  final bool isLoading;
  final String? error;
  const DailyDataState({this.isLoading = false, this.error});
}

class DailyDataNotifier extends StateNotifier<DailyDataState> {
  DailyDataNotifier() : super(const DailyDataState());

  // ignore: unused_field
  final _db = FirebaseFirestore.instance;

  Future<void> saveHourlyReading({
  required String plantId,
  required String time,
  required double mw,
  required double mwh,
  required double kv,
  required double poa,
}) async {
  state = const DailyDataState(isLoading: true);

  try {
    // ✅ Subcollection mein save karo
    await FirebaseFirestore.instance
        .collection('plants')
        .doc(plantId)
        .collection('hourly_data')
        .doc(time)          // document ID = "06:00", "07:00" etc
        .set({
      'time': time,
      'mw': mw,
      'mwh': mwh,
      'kv': kv,
      'poa': poa,
      'savedAt': FieldValue.serverTimestamp(),
    });

    // Plants document update
    await _updateDailySummary(plantId);

    state = const DailyDataState(isLoading: false);
  } catch (e) {
    state = DailyDataState(isLoading: false, error: e.toString());
    rethrow;
  }
}

Future<void> _updateDailySummary(String plantId) async {
  // Subcollection se saari entries fetch karo
  final snap = await FirebaseFirestore.instance
      .collection('plants')
      .doc(plantId)
      .collection('hourly_data')
      .get();

  double totalMwh = 0;
  for (final doc in snap.docs) {
    totalMwh += (doc.data()['mwh'] ?? 0).toDouble();
  }

  // Plant document update
  await FirebaseFirestore.instance
      .collection('plants')
      .doc(plantId)
      .update({'dailyMWh': totalMwh});
}
}
final dailyDataNotifierProvider =
    StateNotifierProvider<DailyDataNotifier, DailyDataState>(
  (ref) => DailyDataNotifier(),
);