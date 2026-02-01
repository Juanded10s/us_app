import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/features/auth/pairing_service.dart';
import 'package:us_app/features/home/home_wrapper.dart'; // Asegúrate de haber creado este archivo antes
import 'package:us_app/shared/widgets/custom_text_field.dart';

class PairingScreen extends StatefulWidget {
  const PairingScreen({super.key});

  @override
  State<PairingScreen> createState() => _PairingScreenState();
}

class _PairingScreenState extends State<PairingScreen> {
  // Estado
  bool isCreatingCode = true; // true = Modo Generar, false = Modo Unirse
  bool isLoading = false;
  String? generatedCode; // El código que generamos para mostrar

  // Controladores y Servicios
  final _codeController = TextEditingController();
  final _pairingService = PairingService();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  // --- LÓGICA 1: ESCUCHAR SI LA PAREJA SE UNE (MAGIA) ---
  void _listenForMatch(String code) {
    // Nos suscribimos a los cambios de la base de datos en vivo
    FirebaseFirestore.instance
        .collection('couples')
        .doc(code)
        .snapshots()
        .listen((snapshot) {
          if (snapshot.exists) {
            final data = snapshot.data();
            // Si el estado cambia a "matched" (tu pareja ingresó el código)
            if (data?['status'] == 'matched') {
              // ¡Vámonos al Home!
              if (mounted) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (_) => const HomeWrapper()),
                );
              }
            }
          }
        });
  }

  // --- LÓGICA 2: GENERAR CÓDIGO ---
  void _generateCode() async {
    setState(() => isLoading = true);
    try {
      // 1. Crear código en Firebase
      final code = await _pairingService.createPairingCode();

      // 2. Mostrarlo en pantalla
      setState(() {
        generatedCode = code;
      });

      // 3. Empezar a escuchar (esperando a la pareja)
      _listenForMatch(code);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  // --- LÓGICA 3: UNIRSE A UN CÓDIGO EXISTENTE ---
  void _joinCode() async {
    final code = _codeController.text.trim();

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Escribe el código primero")),
      );
      return;
    }

    setState(() => isLoading = true);
    try {
      // 1. Intentar unirse
      await _pairingService.joinCouple(code);

      // 2. Éxito: Navegar al Home
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("¡Conexión Exitosa! ❤️")));
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeWrapper()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString()), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        // Fondo Degradado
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

                // Icono cambiante
                Icon(
                  isCreatingCode ? Icons.favorite : Icons.favorite_border,
                  size: 80,
                  color: Colors.white,
                ),
                const SizedBox(height: 20),

                // Textos
                Text(
                  isCreatingCode ? 'Invita a tu Amor' : 'Únete a tu Amor',
                  style: GoogleFonts.outfit(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  isCreatingCode
                      ? 'Genera un código para conectar sus mundos.'
                      : 'Ingresa el código que te envió tu pareja.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.nunito(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),

                SizedBox(height: size.height * 0.05),

                // --- TARJETA PRINCIPAL (Glassmorphism) ---
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.4),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(color: Colors.white.withOpacity(0.6)),
                  ),
                  child: Column(
                    // IMPORTANTE: <Widget>[] para evitar errores de lista
                    children: <Widget>[
                      // ================== MODO CREAR CÓDIGO ==================
                      if (isCreatingCode) ...[
                        if (generatedCode == null)
                          // Botón para generar
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: isLoading ? null : _generateCode,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(15),
                                ),
                              ),
                              child: isLoading
                                  ? const CircularProgressIndicator(
                                      color: Colors.white,
                                    )
                                  : const Text(
                                      "Generar Código Mágico",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                            ),
                          )
                        else ...[
                          // Código ya generado
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 15,
                              horizontal: 30,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Text(
                              generatedCode!,
                              style: GoogleFonts.outfit(
                                fontSize: 32,
                                letterSpacing: 2,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Esperando a tu pareja...",
                            style: TextStyle(
                              color: Colors.white70,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                          const SizedBox(height: 20),

                          // Botón Copiar
                          ElevatedButton.icon(
                            onPressed: () {
                              Clipboard.setData(
                                ClipboardData(text: generatedCode!),
                              );
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text("Código copiado!"),
                                ),
                              );
                            },
                            icon: const Icon(Icons.copy),
                            label: const Text("Copiar"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],

                        // ================== MODO INGRESAR CÓDIGO ==================
                      ] else ...[
                        CustomTextField(
                          label: "Ingresa el código aquí (Ej: ABC-123)",
                          icon: Icons.vpn_key_outlined,
                          controller: _codeController,
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: isLoading ? null : _joinCode,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(15),
                              ),
                            ),
                            child: isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    "Vincular Pareja",
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // --- SWITCHER INFERIOR ---
                GestureDetector(
                  onTap: () {
                    setState(() {
                      isCreatingCode = !isCreatingCode;
                      generatedCode = null; // Reseteamos si cambiamos de modo
                      _codeController.clear();
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 10,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isCreatingCode
                          ? '¿Ya tienes un código? Ingresa aquí'
                          : '¿Necesitas un código? Créalo aquí',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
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
