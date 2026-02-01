import 'dart:math';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PairingService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Generar un código aleatorio de 6 caracteres (Ej: AX9-2B1)
  String _generateCode() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
    Random rnd = Random();
    String code = '';
    for (var i = 0; i < 3; i++) {
      code += chars[rnd.nextInt(chars.length)];
    }
    code += '-';
    for (var i = 0; i < 3; i++) {
      code += chars[rnd.nextInt(chars.length)];
    }
    return code;
  }

  // 1. CREAR UN CÓDIGO NUEVO
  Future<String> createPairingCode() async {
    final user = _auth.currentUser;
    if (user == null) throw "No estás logueado";

    String newCode = _generateCode();

    // Guardamos en la colección 'couples'
    await _db.collection('couples').doc(newCode).set({
      'code': newCode,
      'user1_id': user.uid, // Tú (el creador)
      'user1_email': user.email,
      'user2_id': null, // Tu pareja (aún no llega)
      'createdAt': FieldValue.serverTimestamp(),
      'status': 'waiting', // Estado: esperando
    });

    return newCode;
  }

  // 2. UNIRSE CON UN CÓDIGO
  Future<bool> joinCouple(String code) async {
    final user = _auth.currentUser;
    if (user == null) throw "No estás logueado";

    // Buscamos el documento con ese código
    final docRef = _db.collection('couples').doc(code.toUpperCase().trim());
    final doc = await docRef.get();

    if (!doc.exists) {
      throw "El código no existe 😢";
    }

    final data = doc.data();
    if (data?['status'] == 'matched') {
      throw "Este código ya fue usado por otra pareja 🚫";
    }

    if (data?['user1_id'] == user.uid) {
      throw "No puedes unirte a tu propio código 😅";
    }

    // ¡ÉXITO! Actualizamos el documento con tus datos
    await docRef.update({
      'user2_id': user.uid,
      'user2_email': user.email,
      'status': 'matched', // ¡Pareja formada!
      'matchedAt': FieldValue.serverTimestamp(),
    });

    return true; // Vinculación exitosa
  }
}
