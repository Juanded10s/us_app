import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardService {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  // 1. OBTENER DATOS DE LA PAREJA (Stream en tiempo real)
  Stream<Map<String, dynamic>?> getCoupleData() async* {
    final user = _auth.currentUser;
    if (user == null) {
      yield null;
      return;
    }

    // Buscamos si soy user1
    final query1 = await _db
        .collection('couples')
        .where('user1_id', isEqualTo: user.uid)
        .get();
    if (query1.docs.isNotEmpty) {
      final data = query1.docs.first.data();
      data['coupleId'] = query1.docs.first.id;
      data['isUser1'] = true;
      yield data;
      // Escuchamos cambios en este documento
      yield* _db.collection('couples').doc(data['coupleId']).snapshots().map((
        doc,
      ) {
        final d = doc.data()!;
        d['coupleId'] = doc.id;
        d['isUser1'] = true;
        return d;
      });
      return;
    }

    // Buscamos si soy user2
    final query2 = await _db
        .collection('couples')
        .where('user2_id', isEqualTo: user.uid)
        .get();
    if (query2.docs.isNotEmpty) {
      final data = query2.docs.first.data();
      data['coupleId'] = query2.docs.first.id;
      data['isUser1'] = false;
      yield data;
      // Escuchamos cambios
      yield* _db.collection('couples').doc(data['coupleId']).snapshots().map((
        doc,
      ) {
        final d = doc.data()!;
        d['coupleId'] = doc.id;
        d['isUser1'] = false;
        return d;
      });
      return;
    }

    yield null;
  }

  // 2. ACTUALIZAR ESTADO (Actividad y Emoción)
  Future<void> updateStatus(
    String coupleId,
    bool isUser1,
    String activity,
    String mood,
  ) async {
    final prefix = isUser1 ? 'user1' : 'user2';
    await _db.collection('couples').doc(coupleId).update({
      'activity_$prefix': activity,
      'mood_$prefix': mood,
      'last_updated': FieldValue.serverTimestamp(),
    });
  }

  // 3. ACTUALIZAR BATERÍA (Simulada por ahora)
  Future<void> updateVitalSigns(String coupleId, bool isUser1) async {
    final batteryLevel = 85 - Random().nextInt(10);
    final prefix = isUser1 ? 'battery_user1' : 'battery_user2';
    await _db.collection('couples').doc(coupleId).update({
      prefix: batteryLevel,
    });
  }

  // 4. PING DE AMOR
  Future<void> sendLovePing(
    String coupleId,
    bool isUser1,
    Timestamp? lastPing,
  ) async {
    final now = DateTime.now();
    if (lastPing != null) {
      final diff = now.difference(lastPing.toDate()).inSeconds;
      if (diff < 10) return;
    }

    final prefix = isUser1 ? 'last_ping_user1' : 'last_ping_user2';
    await _db.collection('couples').doc(coupleId).update({
      prefix: FieldValue.serverTimestamp(),
    });
  }

  // 5. ACTUALIZAR PERFIL (Nombre)
  Future<void> updateProfile(
    String coupleId,
    bool isUser1,
    String newName,
  ) async {
    final field = isUser1 ? 'user1_name' : 'user2_name';
    await _db.collection('couples').doc(coupleId).update({field: newName});
  }

  // 6. ACTUALIZAR UBICACIÓN (Simulada por ahora)
  Future<void> updateLocation(String coupleId, bool isUser1) async {
    final lat = -12.0464 + (Random().nextDouble() * 0.01);
    final lng = -77.0428 + (Random().nextDouble() * 0.01);
    final prefix = isUser1 ? 'location_user1' : 'location_user2';
    await _db.collection('couples').doc(coupleId).update({
      prefix: GeoPoint(lat, lng),
    });
  }

  // 7. CALCULAR DISTANCIA
  String calculateDistance(GeoPoint? loc1, GeoPoint? loc2) {
    if (loc1 == null || loc2 == null) return "Desconocida";
    const p = 0.017453292519943295;
    final a =
        0.5 -
        cos((loc2.latitude - loc1.latitude) * p) / 2 +
        cos(loc1.latitude * p) *
            cos(loc2.latitude * p) *
            (1 - cos((loc2.longitude - loc1.longitude) * p)) /
            2;
    final km = 12742 * asin(sqrt(a));
    if (km < 1) return "${(km * 1000).toStringAsFixed(0)} m";
    return "${km.toStringAsFixed(1)} km";
  }

  // 8. CERRAR SESIÓN
  Future<void> logout() async {
    await _auth.signOut();
  }

  // 9. ACTUALIZAR FOTO DE PERFIL
  Future<void> updateProfilePhoto(
    String coupleId,
    bool isUser1,
    String url,
  ) async {
    final field = isUser1 ? 'user1_photo' : 'user2_photo';
    await _db.collection('couples').doc(coupleId).update({field: url});
  }

  // --- NUEVO: LÓGICA DE BATALLA DIARIA ---

  // 10. OBTENER (O CREAR) EL RETO DE HOY
  Stream<Map<String, dynamic>> getDailyBattle(String coupleId) async* {
    final todayStr = DateTime.now().toIso8601String().split(
      'T',
    )[0]; // Ejemplo: "2023-10-27"

    final docRef = _db
        .collection('couples')
        .doc(coupleId)
        .collection('battles')
        .doc(todayStr);

    // Escuchamos el documento de hoy
    yield* docRef.snapshots().asyncMap((snapshot) async {
      if (!snapshot.exists) {
        // SI NO EXISTE, LO CREAMOS AHORA MISMO
        final themes = [
          'Tu desayuno 🍳',
          'Algo Azul 💙',
          'Selfie Graciosa 🤪',
          'Tus Zapatos 👟',
          'El Cielo Hoy ☁️',
          'Tu Bebida ☕',
          'Algo Rojo 🔴',
          'Tu Mascota (o peluche) 🐶',
          'Vista desde la ventana 🪟',
          'Haciendo muecas 😝',
          'Tu mano 🖐️',
          'Algo verde 💚',
        ];
        final randomTheme = themes[Random().nextInt(themes.length)];

        await docRef.set({
          'theme': randomTheme,
          'date': todayStr,
          'user1_photo': null,
          'user2_photo': null,
          'timestamp': FieldValue.serverTimestamp(),
        });

        return {'theme': randomTheme, 'user1_photo': null, 'user2_photo': null};
      }
      return snapshot.data()!;
    });
  }

  // 11. SUBIR FOTO DE LA BATALLA
  Future<void> uploadBattlePhoto(
    String coupleId,
    bool isUser1,
    String url,
  ) async {
    final todayStr = DateTime.now().toIso8601String().split('T')[0];
    final field = isUser1 ? 'user1_photo' : 'user2_photo';

    await _db
        .collection('couples')
        .doc(coupleId)
        .collection('battles')
        .doc(todayStr)
        .update({field: url});
  }
}
