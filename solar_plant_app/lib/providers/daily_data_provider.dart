import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

class DailyDataNotifier extends StateNotifier<AsyncValue<void>> {
  final FirebaseFirestore _firestore;
  // ignore: unused_field
  final String _userId;

  DailyDataNotifier(this._firestore, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> saveHourlyReading({
    required String plantId,
    required String time,
    required double mw,
    required double mwh,
    required double kv,
    required double poa,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _firestore
          .collection('plants')
          .doc(plantId)
          .collection('hourly_data')
          .doc(time)
          .set({
        'time': time,
        'mw': mw,
        'mwh': mwh,
        'kv': kv,
        'poa': poa,
      });
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateSummary({
    required double totalMWh,
    required double monthlyMWh,
    required double ambientTemp,
    required double irradiance,
    required double windSpeed,
    required String weatherCondition,
  }) async {
    state = const AsyncValue.loading();
    try {
      await _firestore.collection('summary').doc('today').update({
        'totalMWh': totalMWh,
        'monthlyMWh': monthlyMWh,
        'ambientTemp': ambientTemp,
        'irradiance': irradiance,
        'windSpeed': windSpeed,
        'weatherCondition': weatherCondition,
      });
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final dailyDataNotifierProvider =
    StateNotifierProvider<DailyDataNotifier, AsyncValue<void>>((ref) {
  return DailyDataNotifier(
    FirebaseFirestore.instance,
    FirebaseAuth.instance.currentUser?.uid ?? '',
  );
});