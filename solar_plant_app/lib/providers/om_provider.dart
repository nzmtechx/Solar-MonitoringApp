import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:solar_plant_app/models/om_ticket_model.dart';

final omFilterProvider = StateProvider<String>((ref) => 'all');

final omTicketsProvider =
    StreamProvider.family<List<OmTicketModel>, String?>((ref, plantFilter) {
  Query query = FirebaseFirestore.instance
      .collection('om_tickets')
      .orderBy('date', descending: true);

  if (plantFilter != null && plantFilter != 'all') {
    query = query.where('plantId', isEqualTo: plantFilter);
  }

  return query.snapshots().map((snapshot) {
    return snapshot.docs
        .map((doc) =>
            OmTicketModel.fromMap(doc.data() as Map<String, dynamic>, doc.id))
        .toList();
  });
});

class OmNotifier extends StateNotifier<AsyncValue<void>> {
  final FirebaseFirestore _firestore;
  // ignore: unused_field
  final String _userId;

  OmNotifier(this._firestore, this._userId)
      : super(const AsyncValue.data(null));

  Future<void> addTicket(OmTicketModel ticket) async {
    state = const AsyncValue.loading();
    try {
      await _firestore.collection('om_tickets').add(ticket.toMap());
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateStatus(String ticketId, String status) async {
    state = const AsyncValue.loading();
    try {
      await _firestore
          .collection('om_tickets')
          .doc(ticketId)
          .update({'status': status});
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> deleteTicket(String ticketId) async {
    state = const AsyncValue.loading();
    try {
      await _firestore.collection('om_tickets').doc(ticketId).delete();
      state = const AsyncValue.data(null);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}

final omNotifierProvider =
    StateNotifierProvider<OmNotifier, AsyncValue<void>>((ref) {
  return OmNotifier(
    FirebaseFirestore.instance,
    FirebaseAuth.instance.currentUser?.uid ?? '',
  );
});