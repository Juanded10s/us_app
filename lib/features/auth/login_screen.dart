import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/features/auth/auth_service.dart';
import 'package:us_app/features/auth/pairing_screen.dart';
import 'package:us_app/shared/widgets/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Estado de la pantalla
  bool isLogin = true; // true = Login, false = Registro
  bool isLoading = false;

  // Controladores para capturar el texto
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  final _authService = AuthService();

  // Limpiamos memoria cuando se cierra la pantalla
  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  // Lógica de envío
  void _submit() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text.trim();
    final name = _nameController.text.trim();

    // 1. Validaciones
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor llena todos los campos")),
      );
      return;
    }

    if (!isLogin && name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Por favor dinos tu nombre")),
      );
      return;
    }

    // 2. Mostrar carga
    setState(() => isLoading = true);

    try {
      if (isLogin) {
        // LOGIN
        await _authService.login(email: email, password: password);
      } else {
        // REGISTRO
        await _authService.register(
          email: email,
          password: password,
          name: name,
        );
      }

      // 3. Éxito: Navegar a Vinculación
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const PairingScreen()),
        );
      }
    } catch (error) {
      // 4. Error: Mostrar mensaje rojo
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error.toString()),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      // 5. Apagar carga
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Fondo Degradado Pastel
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.pastelPink, AppColors.pastelBlue],
          ),
        ),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              children: [
                SizedBox(height: size.height * 0.15),

                // --- HEADER ---
                Text(
                  'Us',
                  style: GoogleFonts.outfit(
                    fontSize: 60,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withOpacity(0.1),
                        offset: const Offset(0, 4),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Nuestra historia, gamificada',
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                    fontWeight: FontWeight.w600,
                  ),
                ),

                SizedBox(height: size.height * 0.08),

                // --- FORMULARIO GLASS ---
                AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white.withOpacity(0.6)),
                  ),
                  child: Column(
                    // ¡AQUÍ ESTÁ EL ARREGLO! <Widget>[]
                    children: <Widget>[
                      // Campo Nombre (Solo en Registro)
                      if (!isLogin) ...[
                        CustomTextField(
                          label: "¿Cómo te dice tu pareja?",
                          icon: Icons.person_outline,
                          controller: _nameController,
                        ),
                        const SizedBox(height: 15),
                      ],

                      // Campo Email
                      CustomTextField(
                        label: "Correo electrónico",
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        controller: _emailController,
                      ),
                      const SizedBox(height: 15),

                      // Campo Password
                      CustomTextField(
                        label: "Contraseña secreta",
                        icon: Icons.lock_outline,
                        isPassword: true,
                        controller: _passwordController,
                      ),

                      const SizedBox(height: 30),

                      // Botón de Acción
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: isLoading ? null : _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 5,
                            shadowColor: AppColors.primary.withOpacity(0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(15),
                            ),
                          ),
                          child: isLoading
                              ? const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 3,
                                  ),
                                )
                              : Text(
                                  isLogin
                                      ? 'Entrar a nuestro mundo'
                                      : 'Crear Cuenta',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // --- SWITCH LOGIN/REGISTRO ---
                TextButton(
                  onPressed: () {
                    setState(() {
                      isLogin = !isLogin;
                      // Limpiamos errores o textos al cambiar
                      if (!isLogin) _nameController.clear();
                    });
                  },
                  child: Text(
                    isLogin
                        ? '¿Primera vez aquí? Crea una cuenta'
                        : '¿Ya tienes cuenta? Ingresa',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      shadows: [
                        Shadow(
                          color: Colors.black12,
                          offset: Offset(0, 1),
                          blurRadius: 2,
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(height: size.height * 0.05),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
