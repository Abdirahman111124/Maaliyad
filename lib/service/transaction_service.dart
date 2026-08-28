import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class TransactionService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<QuerySnapshot<Map<String, dynamic>>> getTransactions() {
    final user = _auth.currentUser;

    if (user == null) {
      return const Stream.empty();
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .collection('transactions')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  double calculateIncome(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    double total = 0;

    for (var doc in docs) {
      final data = doc.data();

      if (data['type'] == 'income') {
        total += (data['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    return total;
  }

  double calculateExpenses(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
  ) {
    double total = 0;

    for (var doc in docs) {
      final data = doc.data();

      if (data['type'] == 'expense') {
        total += (data['amount'] as num?)?.toDouble() ?? 0;
      }
    }

    return total;
  }
}
