import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MissionsService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // 1. GENERAR MISIONES POR DEFECTO (Solo se corre una vez o si está vacío)
  Future<void> seedMissions() async {
    final batch = _db.batch();
    final collection = _db.collection('missions');

    // Misiones A DISTANCIA
    final distantMissions = [
      {
        'title': 'Check-in de Ánimo',
        'reward': 10,
        'type': 'daily',
        'mode': 'distance',
        'description': 'Actualiza cómo te sientes hoy en el Home',
      },
      {
        'title': 'Foto del Reto',
        'reward': 50,
        'type': 'daily',
        'mode': 'distance',
        'description': 'Sube la foto del reto diario',
      },
      {
        'title': 'Videollamada 15m',
        'reward': 100,
        'type': 'daily',
        'mode': 'distance',
        'description': 'Hablen por lo menos 15 minutos',
      },
      {
        'title': 'Quiz de Compatibilidad',
        'reward': 200,
        'type': 'weekly',
        'mode': 'distance',
        'description': 'Respondan el quiz de la semana',
      },
    ];

    // Misiones JUNTOS
    final togetherMissions = [
      {
        'title': 'Detectar Cercanía',
        'reward': 100,
        'type': 'daily',
        'mode': 'together',
        'description': 'Estar juntos físicamente > 1 hora',
      },
      {
        'title': 'Selfie Juntos',
        'reward': 50,
        'type': 'daily',
        'mode': 'together',
        'description': 'Suban una foto juntos',
      },
      {
        'title': 'Noche sin Celular',
        'reward': 300,
        'type': 'weekly',
        'mode': 'together',
        'description': 'Dejen los celulares por 2 horas',
      },
    ];

    for (var m in distantMissions) {
      final docRef = collection.doc(); // ID automático
      batch.set(docRef, m);
    }
    for (var m in togetherMissions) {
      final docRef = collection.doc();
      batch.set(docRef, m);
    }

    await batch.commit();
  }

  // 2. OBTENER MISIONES (Filtradas por modo)
  Stream<List<Map<String, dynamic>>> getMissions(bool isTogether) {
    String mode = isTogether ? 'together' : 'distance';

    return _db
        .collection('missions')
        .where('mode', isEqualTo: mode)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            final data = doc.data();
            data['id'] = doc.id; // Guardamos el ID para usarlo luego
            return data;
          }).toList(),
        );
  }

  // 3. COMPLETAR MISIÓN (Ganar Monedas)
  Future<void> completeMission(
    String missionId,
    int reward,
    String coupleId,
  ) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final coupleRef = _db.collection('couples').doc(coupleId);

    // Transacción para asegurar que no se pierdan monedas si fallas internet
    await _db.runTransaction((transaction) async {
      final coupleDoc = await transaction.get(coupleRef);
      if (!coupleDoc.exists) return;

      // Determinar si soy user1 o user2 para sumar en mi billetera correcta
      String fieldToUpdate = '';
      if (coupleDoc['user1_id'] == user.uid) {
        fieldToUpdate = 'coins_user1';
      } else if (coupleDoc['user2_id'] == user.uid) {
        fieldToUpdate = 'coins_user2';
      }

      if (fieldToUpdate.isNotEmpty) {
        int currentCoins = coupleDoc[fieldToUpdate] ?? 0;
        transaction.update(coupleRef, {fieldToUpdate: currentCoins + reward});
      }
    });
  }
}
