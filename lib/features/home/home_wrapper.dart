import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_nav_bar/google_nav_bar.dart';
import 'package:line_icons/line_icons.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/features/home/dashboard_screen.dart';
import 'package:us_app/features/missions/missions_screen.dart';
import 'package:us_app/features/shop/shop_screen.dart';
import 'package:us_app/features/us/us_screen.dart';

class HomeWrapper extends StatefulWidget {
  const HomeWrapper({super.key});

  @override
  State<HomeWrapper> createState() => _HomeWrapperState();
}

class _HomeWrapperState extends State<HomeWrapper> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const MissionsScreen(),
    const UsScreen(),
    const ShopScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false, // Evita que el teclado rompa el diseño
      // AQUÍ ESTÁ LA SOLUCIÓN DEL COLOR DE FONDO
      backgroundColor: _getBackgroundColor(_selectedIndex),

      body: Stack(
        children: [
          // 1. EL FONDO (Tus pantallas)
          // Ocupan TODA la pantalla, de arriba a abajo.
          _screens[_selectedIndex],

          // 2. LA CÁPSULA FLOTANTE (Como un Sticker encima)
          Positioned(
            left: 20,
            right: 20,
            bottom: 25, // Distancia desde abajo
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95), // Cápsula blanca pura
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: SafeArea(
                top: false,
                bottom: false, // Ignoramos safearea para que sea compacta
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 10,
                  ),
                  child: GNav(
                    rippleColor: AppColors.primary.withOpacity(0.2),
                    hoverColor: AppColors.primary.withOpacity(0.1),
                    haptic: true,
                    tabBorderRadius: 30,
                    gap: 8,
                    activeColor: AppColors.primary,
                    iconSize: 24,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    duration: const Duration(milliseconds: 300),
                    tabBackgroundColor: AppColors.primary.withOpacity(0.1),
                    color: Colors.grey,
                    tabs: const [
                      GButton(icon: LineIcons.home, text: 'Inicio'),
                      GButton(
                        icon: LineIcons.gamepad,
                        text: 'Jugar',
                      ), // Texto corto
                      GButton(icon: LineIcons.heart, text: 'Nosotros'),
                      GButton(icon: LineIcons.shoppingBag, text: 'Tienda'),
                    ],
                    selectedIndex: _selectedIndex,
                    onTabChange: (index) {
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // FUNCIÓN PARA DARLE COLOR AL FONDO SEGÚN LA PESTAÑA
  Color _getBackgroundColor(int index) {
    switch (index) {
      case 0:
        return const Color(0xFFD6E4FF); // Azul más visible 🔵
      case 1:
        return const Color(0xFFE8D7FF); // Lila más visible 💜
      case 2:
        return const Color(0xFFFFD6E0); // Rosa más visible 💖
      case 3:
        return const Color(0xFFFFF0C2); // Crema/Amarillo más visible 💛
      default:
        return Colors.white;
    }
  }
}
