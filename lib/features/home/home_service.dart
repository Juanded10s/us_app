import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // Obtener los datos de MI pareja
  Stream<Map<String, dynamic>?> getCoupleData() async* {
    final user = _auth.currentUser;
    if (user == null) yield null;

    // 1. Buscamos en qué documento de 'couples' estoy yo
    // Puede ser que yo sea user1 o user2
    final query1 = await _db
        .collection('couples')
        .where('user1_id', isEqualTo: user!.uid)
        .get();

    final query2 = await _db
        .collection('couples')
        .where('user2_id', isEqualTo: user.uid)
        .get();

    String? coupleId;

    if (query1.docs.isNotEmpty) coupleId = query1.docs.first.id;
    if (query2.docs.isNotEmpty) coupleId = query2.docs.first.id;

    if (coupleId != null) {
      // 2. Nos suscribimos a ese documento para ver cambios en vivo
      yield* _db.collection('couples').doc(coupleId).snapshots().map((
        snapshot,
      ) {
        return snapshot.data();
      });
    } else {
      yield null;
    }
  }

  // Calcular días juntos
  String calculateDaysTogether(Timestamp? matchedAt) {
    if (matchedAt == null) return "0 Días";

    final start = matchedAt.toDate();
    final now = DateTime.now();
    final difference = now.difference(start).inDays;

    if (difference == 0) return "¡Hoy!";
    if (difference == 1) return "1 Día";
    return "$difference Días";
  }
}
