import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/debt_model.dart';
import '../utils/constants.dart';

class DebtService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<List<DebtModel>> getUserDebts(String userId) {
    return _db
        .collection(AppConstants.debtsCollection)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => DebtModel.fromMap(d.data(), d.id)).toList());
  }

  Stream<List<DebtModel>> getAllDebts() {
    return _db
        .collection(AppConstants.debtsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) =>
            s.docs.map((d) => DebtModel.fromMap(d.data(), d.id)).toList());
  }

  Future<void> payDebt(String debtId) async {
    await _db
        .collection(AppConstants.debtsCollection)
        .doc(debtId)
        .update({'status': 'paid', 'amount': 0});
  }

  Future<void> payAllDebts(String userId) async {
    final snap = await _db
        .collection(AppConstants.debtsCollection)
        .where('userId', isEqualTo: userId)
        .where('status', isEqualTo: 'pending')
        .get();
    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.update(doc.reference, {'status': 'paid', 'amount': 0});
    }
    await batch.commit();
  }

  Future<void> deleteDebt(String debtId) async {
    await _db.collection(AppConstants.debtsCollection).doc(debtId).delete();
  }
}