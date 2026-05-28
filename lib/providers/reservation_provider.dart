import 'package:flutter/material.dart';
import '../models/reservation_model.dart';
import '../services/reservation_service.dart';

class ReservationProvider extends ChangeNotifier {
  final ReservationService _service = ReservationService();

  Stream<List<ReservationModel>> getUserReservations(String userId) =>
      _service.getUserReservations(userId);

  Stream<List<ReservationModel>> getAllReservations() =>
      _service.getAllReservations();

  Future<void> createReservation(ReservationModel reservation) async {
    await _service.createReservation(reservation);
    notifyListeners();
  }

  Future<void> updateStatus(String id, String status) async {
    await _service.updateReservationStatus(id, status);
    notifyListeners();
  }

  Future<void> deleteReservation(String id) async {
    await _service.deleteReservation(id);
    notifyListeners();
  }
}