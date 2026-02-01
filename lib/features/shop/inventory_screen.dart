import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/features/missions/gamification_service.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _service = GamificationService();
  final _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Text(
          "Mochila 🎒",
          style: GoogleFonts.outfit(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppColors.primary,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppColors.primary,
          labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
          tabs: const [
            Tab(text: "Mis Cupones"),
            Tab(text: "Por Cumplir"),
          ],
        ),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _service.getInventory(),
        builder: (context, snapshot) {
          // 1. MANEJO DE ESTADOS DE CARGA
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          // 2. SI NO HAY DATOS O HUBO ERROR (Para que no cargue infinito)
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return TabBarView(
              controller: _tabController,
              children: [_buildEmptyState(true), _buildEmptyState(false)],
            );
          }

          final docs = snapshot.data!.docs;
          final myUid = _auth.currentUser?.uid;

          // 3. FILTRADO DE DATOS
          // Mis cupones: Los compré yo y están disponibles para usar
          final myCoupons = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['owner_uid'] == myUid && data['status'] == 'available';
          }).toList();

          // Por cumplir: Los compró mi pareja (no yo) y ya los canjeó (redeemed)
          final toFulfill = docs.where((doc) {
            final data = doc.data() as Map<String, dynamic>;
            return data['owner_uid'] != myUid && data['status'] == 'redeemed';
          }).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _buildList(myCoupons, true),
              _buildList(toFulfill, false),
            ],
          );
        },
      ),
    );
  }

  // WIDGET PARA LISTAS VACÍAS
  Widget _buildEmptyState(bool isMyList) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            isMyList ? Icons.shopping_bag_outlined : Icons.check_circle_outline,
            size: 60,
            color: Colors.grey.shade300,
          ),
          const SizedBox(height: 10),
          Text(
            isMyList
                ? "No tienes cupones aún.\n¡Ve a la tienda a comprar!"
                : "¡Estás al día!\nNada pendiente por cumplir.",
            textAlign: TextAlign.center,
            style: GoogleFonts.nunito(color: Colors.grey, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildList(List<QueryDocumentSnapshot> items, bool isMyList) {
    if (items.isEmpty) return _buildEmptyState(isMyList);

    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final doc = items[index];
        final data = doc.data() as Map<String, dynamic>;

        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: Colors.grey.shade200),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isMyList
                          ? AppColors.pastelBlue.withOpacity(0.2)
                          : Colors.orange.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isMyList
                          ? Icons.card_giftcard
                          : Icons.notification_important_rounded,
                      color: isMyList ? AppColors.primary : Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          data['title'],
                          style: GoogleFonts.outfit(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          data['description'] ?? '',
                          style: GoogleFonts.nunito(
                            color: Colors.grey,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isMyList
                        ? AppColors.primary
                        : Colors.green,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () {
                    if (isMyList) {
                      // YO LO USO
                      _showConfirmDialog(
                        doc.id,
                        "canjear",
                        "Tu pareja recibirá el aviso para cumplirlo.",
                        () => _service.redeemItem(doc.id),
                      );
                    } else {
                      // YO LO CUMPLO
                      _showConfirmDialog(
                        doc.id,
                        "marcar como cumplido",
                        "El cupón se archivará.",
                        () => _service.fulfillItem(doc.id),
                      );
                    }
                  },
                  child: Text(
                    isMyList ? "USAR CUPÓN 🎟️" : "MARCAR CUMPLIDO ✅",
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showConfirmDialog(
    String id,
    String action,
    String subtitle,
    Function onConfirm,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "¿Estás seguro?",
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: Text("Vas a $action este ítem.\n$subtitle"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancelar", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              onConfirm();
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("¡Listo! Acción realizada 👍")),
              );
            },
            child: const Text(
              "Confirmar",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
