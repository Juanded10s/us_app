import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class GamificationService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  Future<String?> _getCoupleDocId() async {
    final user = _auth.currentUser;
    if (user == null) return null;
    final q1 = await _db
        .collection('couples')
        .where('user1_id', isEqualTo: user.uid)
        .get();
    if (q1.docs.isNotEmpty) return q1.docs.first.id;
    final q2 = await _db
        .collection('couples')
        .where('user2_id', isEqualTo: user.uid)
        .get();
    if (q2.docs.isNotEmpty) return q2.docs.first.id;
    return null;
  }

  // --- 1. DATOS BÁSICOS ---
  Stream<Map<String, dynamic>?> getGamificationData() async* {
    final docId = await _getCoupleDocId();
    if (docId != null) {
      yield* _db
          .collection('couples')
          .doc(docId)
          .snapshots()
          .map((doc) => doc.data());
    } else {
      yield null;
    }
  }

  // --- 2. TIENDA E INVENTARIO ---
  Stream<QuerySnapshot> getInventory() async* {
    final docId = await _getCoupleDocId();
    if (docId != null) {
      yield* _db
          .collection('couples')
          .doc(docId)
          .collection('inventory')
          .snapshots();
    } else {
      yield* const Stream.empty();
    }
  }

  Future<bool> buyItem(
    String title,
    String desc,
    int price,
    String category,
    bool isRealMoney,
  ) async {
    final user = _auth.currentUser;
    final docId = await _getCoupleDocId();

    if (user == null || docId == null) return false;

    try {
      await _db.runTransaction((transaction) async {
        final coupleRef = _db.collection('couples').doc(docId);
        final coupleSnapshot = await transaction.get(coupleRef);

        if (!coupleSnapshot.exists) throw Exception("Pareja no encontrada");

        final currentCoins = coupleSnapshot.data()?['totalCoins'] ?? 0;

        if (currentCoins < price) {
          throw Exception("No hay suficientes monedas");
        }

        transaction.update(coupleRef, {'totalCoins': currentCoins - price});

        final newItemRef = _db
            .collection('couples')
            .doc(docId)
            .collection('inventory')
            .doc();
        transaction.set(newItemRef, {
          'title': title,
          'description': desc,
          'category': category,
          'price': price,
          'is_real_money': isRealMoney,
          'owner_uid': user.uid,
          'status': 'available',
          'purchased_at': FieldValue.serverTimestamp(),
        });
      });
      return true;
    } catch (e) {
      print("Error comprando: $e");
      return false;
    }
  }

  Future<void> redeemItem(String itemId) async {
    final docId = await _getCoupleDocId();
    if (docId != null) {
      await _db
          .collection('couples')
          .doc(docId)
          .collection('inventory')
          .doc(itemId)
          .update({
            'status': 'redeemed',
            'redeemed_at': FieldValue.serverTimestamp(),
          });
    }
  }

  Future<void> fulfillItem(String itemId) async {
    final docId = await _getCoupleDocId();
    if (docId != null) {
      await _db
          .collection('couples')
          .doc(docId)
          .collection('inventory')
          .doc(itemId)
          .delete();
    }
  }

  // --- 3. MISIONES ---

  Stream<QuerySnapshot> getMissionHistory() async* {
    final docId = await _getCoupleDocId();
    if (docId != null) {
      yield* _db
          .collection('couples')
          .doc(docId)
          .collection('mission_history')
          .orderBy('completed_at', descending: true)
          .snapshots();
    } else {
      yield* const Stream.empty();
    }
  }

  Stream<QuerySnapshot> getPendingRequests() async* {
    final docId = await _getCoupleDocId();
    final user = _auth.currentUser;

    if (docId != null && user != null) {
      yield* _db
          .collection('couples')
          .doc(docId)
          .collection('mission_requests')
          .where('status', isEqualTo: 'pending')
          .where('sender_uid', isNotEqualTo: user.uid)
          .snapshots();
    } else {
      yield* const Stream.empty();
    }
  }

  Future<void> completeMissionHonor(String missionId, int points) async {
    final user = _auth.currentUser;
    final docId = await _getCoupleDocId();

    if (user == null || docId == null) return;

    await _db.runTransaction((transaction) async {
      final coupleRef = _db.collection('couples').doc(docId);
      final historyRef = _db
          .collection('couples')
          .doc(docId)
          .collection('mission_history')
          .doc();

      transaction.update(coupleRef, {
        'totalCoins': FieldValue.increment(points),
      });

      transaction.set(historyRef, {
        'mission_id': missionId,
        'completed_by': user.uid,
        'completed_at': FieldValue.serverTimestamp(),
        'points_earned': points,
        'type': 'honor',
      });
    });
  }

  Future<void> requestValidation(
    String missionId,
    String title,
    int points,
    String? proofText,
    String? proofUrl,
  ) async {
    final user = _auth.currentUser;
    final docId = await _getCoupleDocId();

    if (user == null || docId == null) return;

    await _db
        .collection('couples')
        .doc(docId)
        .collection('mission_requests')
        .add({
          'mission_id': missionId,
          'mission_title': title,
          'points': points,
          'sender_uid': user.uid,
          'proof_text': proofText,
          'proof_url': proofUrl,
          'status': 'pending',
          'created_at': FieldValue.serverTimestamp(),
        });
  }

  Future<void> approveRequest(
    String requestId,
    int points,
    String senderUid,
    String missionId,
  ) async {
    final docId = await _getCoupleDocId();
    if (docId == null) return;

    await _db.runTransaction((transaction) async {
      final coupleRef = _db.collection('couples').doc(docId);
      final requestRef = _db
          .collection('couples')
          .doc(docId)
          .collection('mission_requests')
          .doc(requestId);
      final historyRef = _db
          .collection('couples')
          .doc(docId)
          .collection('mission_history')
          .doc();

      transaction.update(coupleRef, {
        'totalCoins': FieldValue.increment(points),
      });
      transaction.delete(requestRef);
      transaction.set(historyRef, {
        'mission_id': missionId,
        'completed_by': senderUid,
        'completed_at': FieldValue.serverTimestamp(),
        'points_earned': points,
        'type': 'validated',
      });
    });
  }

  Future<void> denyRequest(String requestId) async {
    final docId = await _getCoupleDocId();
    if (docId == null) return;

    await _db
        .collection('couples')
        .doc(docId)
        .collection('mission_requests')
        .doc(requestId)
        .update({'status': 'rejected'});
  }
}
