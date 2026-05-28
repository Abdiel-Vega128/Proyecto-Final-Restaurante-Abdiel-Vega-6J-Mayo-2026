import 'package:flutter/material.dart';
import '../models/debt_model.dart';
import '../services/debt_service.dart';

class DebtProvider extends ChangeNotifier {
  final DebtService _service = DebtService();

  Stream<List<DebtModel>> getUserDebts(String userId) =>
      _service.getUserDebts(userId);

  Stream<List<DebtModel>> getAllDebts() => _service.getAllDebts();

  Future<void> payDebt(String debtId) async {
    await _service.payDebt(debtId);
    notifyListeners();
  }

  Future<void> payAllDebts(String userId) async {
    await _service.payAllDebts(userId);
    notifyListeners();
  }

  Future<void> deleteDebt(String debtId) async {
    await _service.deleteDebt(debtId);
    notifyListeners();
  }
}