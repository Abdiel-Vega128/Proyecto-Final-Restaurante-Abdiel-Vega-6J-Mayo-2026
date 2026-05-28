import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reservation_model.dart';
import '../utils/constants.dart';

class ReservationService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> createReservation(ReservationModel reservation) async {
    await _db
        .collection(AppConstants.reservationsCollection)
        .add(reservation.toMap());
  }

  Stream<List<ReservationModel>> getUserReservations(String userId) {
    return _db
        .collection(AppConstants.reservationsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => ReservationModel.fromMap(d.data(), d.id))
            .toList());
  }

  Stream<List<ReservationModel>> getAllReservations() {
    return _db
        .collection(AppConstants.reservationsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs
            .map((d) => ReservationModel.fromMap(d.data(), d.id))
            .toList());
  }

  Future<void> updateReservationStatus(
      String reservationId, String status) async {
    await _db
        .collection(AppConstants.reservationsCollection)
        .doc(reservationId)
        .update({'status': status});
  }

  Future<void> deleteReservation(String id) async {
    await _db
        .collection(AppConstants.reservationsCollection)
        .doc(id)
        .delete();
  }
}