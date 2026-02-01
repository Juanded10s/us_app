import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WikiService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // OBTENER WIKI DE UN USUARIO (Sea mía o de mi pareja)
  Stream<DocumentSnapshot> getWiki(String coupleId, String targetUid) {
    return _db
        .collection('couples')
        .doc(coupleId)
        .collection('wiki')
        .doc(targetUid)
        .snapshots();
  }

  // GUARDAR/ACTUALIZAR MI WIKI
  Future<void> updateMyWiki(String coupleId, Map<String, dynamic> data) async {
    final user = _auth.currentUser;
    if (user == null) return;

    await _db
        .collection('couples')
        .doc(coupleId)
        .collection('wiki')
        .doc(user.uid)
        .set(data, SetOptions(merge: true));
  }

  // Helpers para obtener IDs
  Future<String?> getCoupleId() async {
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
}
