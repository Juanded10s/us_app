import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/features/auth/login_screen.dart';
import 'package:us_app/features/auth/pairing_screen.dart';
import 'package:us_app/features/home/home_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await initializeDateFormatting('es');
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Us App',
      theme: AppTheme.theme,
      home: const AuthWrapper(),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const LoginScreen();

        final user = snapshot.data!;
        // IMPRIMIR MI ID PARA VERIFICAR EN BASE DE DATOS
        print("🆔 MI USUARIO ACTUAL ID: ${user.uid}");

        return StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('couples')
              .where(
                Filter.or(
                  Filter('user1_id', isEqualTo: user.uid),
                  Filter('user2_id', isEqualTo: user.uid),
                ),
              )
              .snapshots(),
          builder: (context, coupleSnapshot) {
            // 1. SI HAY ERROR (Falta Índice)
            if (coupleSnapshot.hasError) {
              print("❌ ERROR FIREBASE: ${coupleSnapshot.error}");
              return Scaffold(
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      "⚠️ ERROR DE ÍNDICE:\n\nMira la consola de VS Code (abajo).\nHay un link largo que empieza con https://console.firebase...\n\nDale clic para crear el índice.",
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              );
            }

            if (coupleSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // 2. SI ENCONTRÓ DATOS
            if (coupleSnapshot.hasData &&
                coupleSnapshot.data!.docs.isNotEmpty) {
              final data =
                  coupleSnapshot.data!.docs.first.data()
                      as Map<String, dynamic>;
              print("✅ PAREJA ENCONTRADA. Estado: ${data['status']}");

              if (data['status'] == 'matched') {
                return const HomeWrapper();
              } else {
                print("⚠️ Encontrado documento, pero status no es 'matched'");
              }
            } else {
              print("⚠️ NO SE ENCONTRARON DOCUMENTOS para este ID.");
            }

            // 3. SI NO ENCONTRÓ NADA -> PAIRING
            return const PairingScreen();
          },
        );
      },
    );
  }
}
