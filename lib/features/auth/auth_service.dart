import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  // Instancia oficial de Firebase Auth
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Obtener usuario actual (si ya está logueado)
  User? get currentUser => _auth.currentUser;

  // 1. Iniciar Sesión (Login)
  Future<User?> login({required String email, required String password}) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential.user;
    } on FirebaseAuthException catch (e) {
      // Aquí manejamos los errores comunes
      if (e.code == 'user-not-found') {
        throw 'No existe usuario con ese correo.';
      } else if (e.code == 'wrong-password') {
        throw 'Contraseña incorrecta.';
      } else {
        throw 'Error: ${e.message}';
      }
    } catch (e) {
      throw 'Ocurrió un error inesperado.';
    }
  }

  // 2. Registrarse (Sign Up)
  Future<User?> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      // Crear usuario en Auth
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Actualizar el "Display Name" (El nombre visible)
      if (credential.user != null) {
        await credential.user!.updateDisplayName(name);
        await credential.user!
            .reload(); // Recargar para asegurar que el nombre se guarde
      }

      return credential.user;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'weak-password') {
        throw 'La contraseña es muy débil (usa 6+ caracteres).';
      } else if (e.code == 'email-already-in-use') {
        throw 'Este correo ya está registrado.';
      } else {
        throw 'Error: ${e.message}';
      }
    } catch (e) {
      throw 'Ocurrió un error inesperado: $e';
    }
  }

  // 3. Cerrar Sesión
  Future<void> logout() async {
    await _auth.signOut();
  }
}
