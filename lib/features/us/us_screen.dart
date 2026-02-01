import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // <--- FALTABA ESTO
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/config/theme/toast_service.dart';
import 'package:us_app/features/us/us_service.dart';
import 'package:us_app/features/shared/storage_service.dart';

class UsScreen extends StatefulWidget {
  const UsScreen({super.key});

  @override
  State<UsScreen> createState() => _UsScreenState();
}

class _UsScreenState extends State<UsScreen> {
  final _service = UsService();
  final _storageService = StorageService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildPassportHeader(),
              const SizedBox(height: 25),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Próximos Destinos ✈️",
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              _buildGoalsCarousel(),
              const SizedBox(height: 30),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  "Bitácora de Viaje 📸",
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.brown,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              _buildMemoriesList(),
            ],
          ),
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 90),
        child: FloatingActionButton.extended(
          backgroundColor: AppColors.primary,
          onPressed: _showAddOptions,
          icon: const Icon(Icons.explore_rounded, color: Colors.white),
          label: Text(
            "Nueva Aventura",
            style: GoogleFonts.nunito(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  // --- SECCIÓN 1: EL PASAPORTE (CON NOMBRES REALES) ---
  Widget _buildPassportHeader() {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('couples')
          .where('user1_id', isEqualTo: FirebaseAuth.instance.currentUser?.uid)
          .snapshots(),
      builder: (context, snapshotUser1) {
        String names = "Cargando...";

        if (snapshotUser1.hasData && snapshotUser1.data!.docs.isNotEmpty) {
          final data =
              snapshotUser1.data!.docs.first.data() as Map<String, dynamic>;
          names = "${data['user1_name']} & ${data['user2_name']}";
          return _passportCardDesign(names);
        } else {
          return StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('couples')
                .where(
                  'user2_id',
                  isEqualTo: FirebaseAuth.instance.currentUser?.uid,
                )
                .snapshots(),
            builder: (context, snapshotUser2) {
              if (snapshotUser2.hasData &&
                  snapshotUser2.data!.docs.isNotEmpty) {
                final data =
                    snapshotUser2.data!.docs.first.data()
                        as Map<String, dynamic>;
                names = "${data['user1_name']} & ${data['user2_name']}";
              } else {
                names = "Diego & Patty"; // Valor por defecto si falla
              }
              return _passportCardDesign(names);
            },
          );
        }
      },
    );
  }

  Widget _passportCardDesign(String names) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1A237E),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
          const BoxShadow(
            color: Color(0xFFFFD700),
            spreadRadius: -2,
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.5),
                width: 2,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.flight_takeoff, color: Colors.white, size: 20),
                Text(
                  "EST.\n2025",
                  textAlign: TextAlign.center,
                  style: GoogleFonts.courierPrime(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "PASSPORT",
                  style: GoogleFonts.outfit(
                    color: Colors.white54,
                    letterSpacing: 3,
                    fontSize: 10,
                  ),
                ),
                Text(
                  names,
                  style: GoogleFonts.outfit(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 5),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "EN CURSO 🟢",
                    style: GoogleFonts.nunito(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- SECCIÓN 2: BOLETOS DE AVIÓN ---
  Widget _buildGoalsCarousel() {
    return SizedBox(
      height: 140,
      child: StreamBuilder<QuerySnapshot>(
        stream: _service.getGoals(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
            return _buildEmptyTicket();

          var docs = snapshot.data!.docs;
          docs.sort((a, b) {
            bool doneA = (a.data() as Map)['isCompleted'] ?? false;
            bool doneB = (b.data() as Map)['isCompleted'] ?? false;
            if (doneA == doneB) return 0;
            return doneA ? 1 : -1;
          });

          return ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;
              return _buildBoardingPass(doc.id, data);
            },
          );
        },
      ),
    );
  }

  Widget _buildBoardingPass(String id, Map<String, dynamic> data) {
    bool isCompleted = data['isCompleted'] ?? false;
    return GestureDetector(
      onTap: () {
        _service.toggleGoal(id, isCompleted);
        if (!isCompleted && mounted)
          ToastService.showSuccess(context, "¡Destino Alcanzado! ✈️");
      },
      child: Container(
        width: 280,
        margin: const EdgeInsets.only(right: 15),
        child: Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                color: isCompleted ? Colors.grey.shade300 : Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  Container(
                    height: 40,
                    decoration: BoxDecoration(
                      color: isCompleted
                          ? Colors.grey
                          : const Color(0xFFE3F2FD),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(15),
                      ),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 15),
                    alignment: Alignment.centerLeft,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "BOARDING PASS",
                          style: GoogleFonts.outfit(
                            fontSize: 10,
                            letterSpacing: 2,
                            color: Colors.black45,
                          ),
                        ),
                        Icon(Icons.flight, size: 16, color: Colors.black45),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(15),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "DESTINO:",
                                  style: GoogleFonts.nunito(
                                    fontSize: 10,
                                    color: Colors.grey,
                                  ),
                                ),
                                Text(
                                  data['title'],
                                  style: GoogleFonts.outfit(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.black87,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          RotatedBox(
                            quarterTurns: 1,
                            child: Icon(
                              Icons.qr_code_2,
                              size: 40,
                              color: Colors.grey.shade300,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (isCompleted)
              Positioned.fill(
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Colors.red.withOpacity(0.7),
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    transform: Matrix4.rotationZ(-0.2),
                    child: Text(
                      "VIAJADO",
                      style: GoogleFonts.courierPrime(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.red.withOpacity(0.7),
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 35,
              left: -10,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
            Positioned(
              top: 35,
              right: -10,
              child: CircleAvatar(
                radius: 10,
                backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTicket() {
    return Container(
      width: 280,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: Colors.grey.shade300,
          style: BorderStyle.solid,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.add_circle_outline,
            size: 30,
            color: Colors.brown.shade300,
          ),
          const SizedBox(height: 5),
          Text(
            "Agregar primer destino",
            style: GoogleFonts.nunito(color: Colors.brown.shade300),
          ),
        ],
      ),
    );
  }

  // --- SECCIÓN 3: POLAROIDS ---
  Widget _buildMemoriesList() {
    return StreamBuilder<QuerySnapshot>(
      stream: _service.getMemories(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty)
          return Center(
            child: Text(
              "Aún no hay fotos en el álbum 🥺",
              style: GoogleFonts.nunito(color: Colors.grey),
            ),
          );
        return ListView.builder(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;
            return _buildPolaroid(doc.id, data);
          },
        );
      },
    );
  }

  Widget _buildPolaroid(String id, Map<String, dynamic> data) {
    final date = (data['date'] as Timestamp).toDate();
    final photoUrl = data['photoUrl'];

    return Dismissible(
      key: Key(id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _service.deleteItem('memories', id),
      background: Container(
        alignment: Alignment.centerRight,
        child: const Icon(Icons.delete, color: Colors.red),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 25),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        padding: const EdgeInsets.fromLTRB(15, 15, 15, 40),
        child: Column(
          children: [
            Container(
              height: 250,
              width: double.infinity,
              color: Colors.grey.shade100,
              child: photoUrl != null && photoUrl.isNotEmpty
                  ? Image.network(photoUrl, fit: BoxFit.cover)
                  : Icon(
                      Icons.favorite,
                      size: 50,
                      color: AppColors.primary.withOpacity(0.3),
                    ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    data['title'],
                    style: GoogleFonts.indieFlower(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.grey.shade400),
                  ),
                  child: Column(
                    children: [
                      Text(
                        DateFormat('dd').format(date),
                        style: GoogleFonts.outfit(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(date).toUpperCase(),
                        style: GoogleFonts.outfit(
                          fontSize: 10,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showAddOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "¿Qué agregamos a la bitácora?",
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.confirmation_number_outlined,
                  color: Colors.blue,
                ),
              ),
              title: const Text("Nueva Meta (Boleto)"),
              subtitle: const Text("Un lugar o sueño por cumplir"),
              onTap: () {
                Navigator.pop(context);
                _showAddDialog(false);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.pink.shade50,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.pink,
                ),
              ),
              title: const Text("Nuevo Recuerdo (Foto)"),
              subtitle: const Text("Un momento especial vivido"),
              onTap: () {
                Navigator.pop(context);
                _showAddDialog(true);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDialog(bool isMemory) {
    final controller = TextEditingController();
    DateTime selectedDate = DateTime.now();

    File? selectedImage;
    bool isUploading = false;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              isMemory ? "Nuevo Recuerdo 📸" : "Próximo Destino ✈️",
              style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isMemory) ...[
                  GestureDetector(
                    onTap: () async {
                      final img = await _storageService.pickImage(false);
                      if (img != null) {
                        setState(() => selectedImage = img);
                      }
                    },
                    child: Container(
                      height: 150,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: selectedImage != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(15),
                              child: Image.file(
                                selectedImage!,
                                fit: BoxFit.cover,
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.add_a_photo_rounded,
                                  color: Colors.grey,
                                  size: 40,
                                ),
                                Text(
                                  "Toca para agregar foto",
                                  style: GoogleFonts.nunito(color: Colors.grey),
                                ),
                              ],
                            ),
                    ),
                  ),
                  const SizedBox(height: 15),
                ],

                TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: isMemory
                        ? "¿Qué pasó ese día?"
                        : "¿A dónde vamos?",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                if (isMemory)
                  ListTile(
                    title: Text(
                      "Fecha: ${DateFormat('dd/MM/yyyy').format(selectedDate)}",
                    ),
                    trailing: const Icon(Icons.calendar_today_rounded),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: selectedDate,
                        firstDate: DateTime(2000),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => selectedDate = picked);
                    },
                  ),

                if (isUploading)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: LinearProgressIndicator(color: AppColors.primary),
                  ),
              ],
            ),
            actions: [
              if (!isUploading)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Cancelar",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                ),
                onPressed: isUploading
                    ? null
                    : () async {
                        if (controller.text.isEmpty) return;

                        String? uploadedUrl;

                        if (isMemory && selectedImage != null) {
                          setState(() => isUploading = true);
                          uploadedUrl = await _storageService.uploadImage(
                            selectedImage!,
                          );
                          if (uploadedUrl == null) {
                            setState(() => isUploading = false);
                            return;
                          }
                        }

                        await _service.addItem(
                          isMemory,
                          controller.text,
                          selectedDate,
                          photoUrl: uploadedUrl,
                        );

                        if (context.mounted) {
                          Navigator.pop(context);
                          ToastService.showSuccess(
                            context,
                            "¡Guardado en la bitácora! 💾",
                          );
                        }
                      },
                child: Text(
                  isUploading ? "Subiendo..." : "Guardar",
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
