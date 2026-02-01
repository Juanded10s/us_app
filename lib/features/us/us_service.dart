import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UsService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // 1. RECUERDOS (Bitácora)
  Stream<QuerySnapshot> getMemories() async* {
    final user = _auth.currentUser;
    if (user == null) {
      yield* const Stream.empty();
      return;
    }
    final docId = await _getCoupleDocId(user.uid);
    if (docId != null) {
      yield* _db
          .collection('couples')
          .doc(docId)
          .collection('memories')
          .orderBy('date', descending: true)
          .snapshots();
    }
  }

  // 2. METAS
  Stream<QuerySnapshot> getGoals() async* {
    final user = _auth.currentUser;
    if (user == null) {
      yield* const Stream.empty();
      return;
    }
    final docId = await _getCoupleDocId(user.uid);
    if (docId != null) {
      yield* _db
          .collection('couples')
          .doc(docId)
          .collection('goals')
          .orderBy('timestamp', descending: true)
          .snapshots();
    }
  }

  // 3. AGREGAR (Ahora acepta photoUrl)
  Future<void> addItem(
    bool isMemory,
    String title,
    DateTime? date, {
    String? photoUrl,
  }) async {
    final user = _auth.currentUser;
    final docId = await _getCoupleDocId(user!.uid);
    if (docId != null) {
      if (isMemory) {
        await _db.collection('couples').doc(docId).collection('memories').add({
          'title': title,
          'date': Timestamp.fromDate(date ?? DateTime.now()),
          'photoUrl': photoUrl, // <--- GUARDAMOS LA FOTO AQUÍ
          'added_by': user.uid,
        });
      } else {
        await _db.collection('couples').doc(docId).collection('goals').add({
          'title': title,
          'isCompleted': false,
          'timestamp': FieldValue.serverTimestamp(),
          'added_by': user.uid,
        });
      }
    }
  }

  // 4. MARCAR META
  Future<void> toggleGoal(String goalId, bool currentStatus) async {
    final user = _auth.currentUser;
    final docId = await _getCoupleDocId(user!.uid);
    if (docId != null) {
      await _db
          .collection('couples')
          .doc(docId)
          .collection('goals')
          .doc(goalId)
          .update({'isCompleted': !currentStatus});
    }
  }

  // 5. BORRAR
  Future<void> deleteItem(String collection, String id) async {
    final user = _auth.currentUser;
    final docId = await _getCoupleDocId(user!.uid);
    if (docId != null) {
      await _db
          .collection('couples')
          .doc(docId)
          .collection(collection)
          .doc(id)
          .delete();
    }
  }

  Future<String?> _getCoupleDocId(String uid) async {
    final q1 = await _db
        .collection('couples')
        .where('user1_id', isEqualTo: uid)
        .get();
    if (q1.docs.isNotEmpty) return q1.docs.first.id;
    final q2 = await _db
        .collection('couples')
        .where('user2_id', isEqualTo: uid)
        .get();
    if (q2.docs.isNotEmpty) return q2.docs.first.id;
    return null;
  }
}
