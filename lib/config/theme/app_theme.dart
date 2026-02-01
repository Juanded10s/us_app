import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  // Colores Principales
  static const Color primary = Color(
    0xFFFF4081,
  ); // Un rosa vibrante para acciones
  static const Color textDark = Color(0xFF2D3142); // Gris oscuro para texto
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  // Paleta Pastel (Para las diferentes secciones)
  static const Color pastelPink = Color(0xFFFFC1E3);
  static const Color pastelBlue = Color(0xFFBBDEFB);
  static const Color pastelLilac = Color(0xFFE1BEE7); // Misiones
  static const Color pastelMint = Color(0xFFB2DFDB); // Mapa/Nosotros
  static const Color pastelCream = Color(0xFFFFF9C4); // Tienda
  static const Color pastelSky = Color(0xFFE3F2FD); // Perfil
}

class AppTheme {
  // Este es el "getter" que main.dart está buscando
  static ThemeData get theme {
    return ThemeData(
      useMaterial3: true,
      colorSchemeSeed: AppColors.primary,
      scaffoldBackgroundColor: Colors.white,

      // Tipografía Global
      textTheme: GoogleFonts.nunitoTextTheme(),

      // Estilo de los botones elevados por defecto
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
      ),

      // Estilo de los inputs
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.grey.shade100,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
      ),
    );
  }
}
