import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/config/theme/toast_service.dart';
import 'package:us_app/features/missions/gamification_service.dart';
import 'package:us_app/features/shop/inventory_screen.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final _service = GamificationService();
  String _selectedCategory = 'Distancia';

  final Map<String, List<Map<String, dynamic>>> catalog = {
    'Distancia': [
      {
        'title': 'Playlist dedicada 🎵',
        'desc': '3 canciones que te recuerden a mí.',
        'price': 50,
        'icon': Icons.music_note_rounded,
        'money': false,
      },
      {
        'title': 'Carta digital 💌',
        'desc': 'Mínimo 10 líneas de puro amor.',
        'price': 80,
        'icon': Icons.email_rounded,
        'money': false,
      },
      {
        'title': 'Noche de peli (Sync) 🍿',
        'desc': 'Vemos lo mismo al mismo tiempo.',
        'price': 150,
        'icon': Icons.movie_filter_rounded,
        'money': false,
      },
      {
        'title': 'Vestirse para mí 👗',
        'desc': 'Outfit especial para videollamada.',
        'price': 200,
        'icon': Icons.checkroom_rounded,
        'money': false,
      },
      {
        'title': 'Baile gracioso 💃',
        'desc': 'Video de 15s haciendo el tonto.',
        'price': 120,
        'icon': Icons.accessibility_new_rounded,
        'money': false,
      },
      {
        'title': 'Audio fantasía 🔥',
        'desc': 'Cuéntame algo hot al oído.',
        'price': 250,
        'icon': Icons.record_voice_over_rounded,
        'money': false,
      },
      {
        'title': 'Elegir tu Foto Perfil 🖼️',
        'desc': 'Yo decido tu foto por 24h.',
        'price': 100,
        'icon': Icons.account_circle_rounded,
        'money': false,
      },
      {
        'title': '10 min de atención full 👀',
        'desc': 'Deja lo que hagas y mírame.',
        'price': 60,
        'icon': Icons.timelapse_rounded,
        'money': false,
      },
      {
        'title': 'Llamada para dormir 😴',
        'desc': 'Nos quedamos en línea hasta soñar.',
        'price': 100,
        'icon': Icons.phone_in_talk_rounded,
        'money': false,
      },
      {
        'title': 'Invítame Delivery 🍔',
        'desc': 'Pídeme algo rico a mi casa.',
        'price': 500,
        'icon': Icons.delivery_dining_rounded,
        'money': true,
      },
      {
        'title': 'Detalle Sorpresa 🎁',
        'desc': 'Algo pequeño que llegue por correo.',
        'price': 600,
        'icon': Icons.card_giftcard_rounded,
        'money': true,
      },
    ],
    'Juntos': [
      {
        'title': 'Beso rápido 😘',
        'desc': 'Un piquito robado cuando quiera.',
        'price': 30,
        'icon': Icons.favorite_border_rounded,
        'money': false,
      },
      {
        'title': 'Beso de 1 minuto ⏱️',
        'desc': 'Intenso y sin respirar.',
        'price': 60,
        'icon': Icons.favorite_rounded,
        'money': false,
      },
      {
        'title': 'Ráscame la espalda 💆',
        'desc': 'Donde yo te diga, hasta aliviar.',
        'price': 100,
        'icon': Icons.pan_tool_rounded,
        'money': false,
      },
      {
        'title': 'Zafarse de lavar 🧼',
        'desc': 'Hoy lavas tú los platos.',
        'price': 350,
        'icon': Icons.cleaning_services_rounded,
        'money': false,
      },
      {
        'title': 'Cucharita al dormir 🥄',
        'desc': 'Me abrazas toda la noche.',
        'price': 150,
        'icon': Icons.bed_rounded,
        'money': false,
      },
      {
        'title': 'Tengo la razón ☝️',
        'desc': 'Gano esta discusión automáticamente.',
        'price': 400,
        'icon': Icons.gavel_rounded,
        'money': false,
      },
      {
        'title': 'Masaje 20 min 💆‍♂️',
        'desc': 'Con aceites y sin quejas.',
        'price': 250,
        'icon': Icons.spa_rounded,
        'money': false,
      },
      {
        'title': 'El Rapidín ⚡',
        'desc': 'Ya sabes qué. Rápido y furioso.',
        'price': 300,
        'icon': Icons.bolt_rounded,
        'money': false,
      },
      {
        'title': 'Día de Rey/Reina 👑',
        'desc': 'Me consientes todo el día.',
        'price': 800,
        'icon': Icons.emoji_events_rounded,
        'money': false,
      },
      {
        'title': 'Invítame Cine 🎬',
        'desc': 'Entradas y palomitas a tu cuenta.',
        'price': 600,
        'icon': Icons.local_movies_rounded,
        'money': true,
      },
      {
        'title': 'Cena Romántica 🍷',
        'desc': 'Restaurante lindo, tú pagas.',
        'price': 1000,
        'icon': Icons.dinner_dining_rounded,
        'money': true,
      },
      {
        'title': 'Escapada Finde ✈️',
        'desc': 'Viaje corto pagado por ti.',
        'price': 3000,
        'icon': Icons.flight_takeoff_rounded,
        'money': true,
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E1),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _service.getGamificationData(),
        builder: (context, snapshot) {
          int coins = 0;
          if (snapshot.hasData && snapshot.data != null) {
            coins = snapshot.data!['totalCoins'] ?? 0;
          }

          return SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(context, coins),
                const SizedBox(height: 20),
                _buildFilter(),
                const SizedBox(height: 15),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 100),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      // AJUSTE CRÍTICO: Cambiamos de 0.85 a 0.70.
                      // Esto hace las tarjetas más altas para que quepan las letras grandes.
                      childAspectRatio: 0.70,
                      crossAxisSpacing: 15,
                      mainAxisSpacing: 15,
                    ),
                    itemCount: catalog[_selectedCategory]!.length,
                    itemBuilder: (context, index) {
                      final product = catalog[_selectedCategory]![index];
                      return _buildProductCard(product, coins);
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader(BuildContext context, int coins) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Tienda",
                style: GoogleFonts.outfit(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Colors.brown,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.monetization_on_rounded,
                      color: Colors.amber,
                      size: 20,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      "$coins",
                      style: GoogleFonts.outfit(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: Colors.brown,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const InventoryScreen(),
                ),
              );
            },
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.brown,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.brown.withOpacity(0.3),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.backpack_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilter() {
    return Container(
      height: 50,
      margin: const EdgeInsets.symmetric(horizontal: 25),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(25),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: ['Distancia', 'Juntos'].map((category) {
          final isSelected = _selectedCategory == category;
          return GestureDetector(
            onTap: () => setState(() => _selectedCategory = category),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? Colors.brown : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                category,
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : Colors.brown.shade300,
                  fontSize: 16,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product, int currentCoins) {
    bool isRealMoney = product['money'] == true;
    bool canAfford = currentCoins >= product['price'];

    return GestureDetector(
      onTap: () => _showPurchaseDialog(product, canAfford),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isRealMoney ? const Color(0xFFFFF3E0) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: isRealMoney
              ? Border.all(color: Colors.orange.shade200, width: 2)
              : null,
          boxShadow: [
            BoxShadow(
              color: isRealMoney
                  ? Colors.orange.withOpacity(0.2)
                  : Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        // CORRECCIÓN DE OVERFLOW: Usamos Expanded y MainAxisSize.min
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isRealMoney
                          ? Colors.white
                          : AppColors.pastelLilac.withOpacity(0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      product['icon'],
                      size: 38,
                      color: isRealMoney ? Colors.orange : AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    product['title'],
                    textAlign: TextAlign.center,
                    style: GoogleFonts.outfit(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      color: Colors.brown.shade800,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    product['desc'],
                    textAlign: TextAlign.center,
                    style: GoogleFonts.nunito(
                      fontSize: 11,
                      color: Colors.grey.shade600,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: canAfford
                    ? (isRealMoney ? Colors.orange : AppColors.primary)
                    : Colors.grey.shade300,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "🪙 ${product['price']}",
                style: GoogleFonts.nunito(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPurchaseDialog(Map<String, dynamic> product, bool canAfford) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          canAfford ? "Confirmar" : "Sin fondos",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              product['desc'],
              textAlign: TextAlign.center,
              style: GoogleFonts.nunito(color: Colors.grey, fontSize: 16),
            ),
            const SizedBox(height: 15),
            Text(
              canAfford
                  ? "¿Comprar por ${product['price']}?"
                  : "Te faltan monedas.",
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
          ),
          if (canAfford)
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: () async {
                Navigator.pop(context);
                bool success = await _service.buyItem(
                  product['title'],
                  product['desc'],
                  product['price'],
                  _selectedCategory,
                  product['money'],
                );
                if (mounted) {
                  if (success) {
                    ToastService.showSuccess(context, "¡Comprado! 🎒");
                  } else {
                    ToastService.showError(context, "Error en la compra 😢");
                  }
                }
              },
              child: const Text(
                "Comprar",
                style: TextStyle(color: Colors.white),
              ),
            ),
        ],
      ),
    );
  }
}
