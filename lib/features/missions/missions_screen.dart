import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/config/theme/toast_service.dart';
import 'package:us_app/features/missions/gamification_service.dart';
import 'package:us_app/features/missions/missions_data.dart';
import 'package:us_app/features/shared/storage_service.dart';

class MissionsScreen extends StatefulWidget {
  const MissionsScreen({super.key});

  @override
  State<MissionsScreen> createState() => _MissionsScreenState();
}

class _MissionsScreenState extends State<MissionsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _service = GamificationService();
  final _storageService = StorageService();
  final _auth = FirebaseAuth.instance;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  // --- CORRECCIÓN DEL ERROR DE FLUTTER ---
  @override
  void dispose() {
    _tabController.dispose(); // Esto evita el error de "deactivated widget"
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6), // Fondo gris suave
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
        leading: const BackButton(color: Colors.black),
        title: Text(
          "Centro de Misiones",
          style: GoogleFonts.outfit(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: StreamBuilder<Map<String, dynamic>?>(
        stream: _service.getGamificationData(),
        builder: (context, snapshotUser) {
          // Lógica de Niveles (Estable)
          int totalCoins = 0;
          if (snapshotUser.hasData && snapshotUser.data != null) {
            totalCoins = snapshotUser.data!['totalCoins'] ?? 0;
          }
          int currentLevel = (totalCoins / 100).floor() + 1;
          int xpCurrent = totalCoins % 100;
          double progress = xpCurrent / 100.0;

          return Column(
            children: [
              // 1. HEADER GRANDE (ESTILO ORIGINAL RESTAURADO)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 25),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    bottom: Radius.circular(30),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    // Círculo de Nivel Grande
                    Container(
                      height: 80,
                      width: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withOpacity(0.7),
                          ],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.3),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.bolt_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                          Text(
                            "$currentLevel",
                            style: GoogleFonts.outfit(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 20),
                    // Estadísticas y Barra
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Nivel $currentLevel",
                                style: GoogleFonts.outfit(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.amber.shade100,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  children: [
                                    const Icon(
                                      Icons.monetization_on_rounded,
                                      size: 14,
                                      color: Colors.orange,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      "$totalCoins",
                                      style: GoogleFonts.nunito(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.orange.shade900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          // Barra de XP
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 12, // Más gruesa
                              backgroundColor: Colors.grey.shade100,
                              valueColor: const AlwaysStoppedAnimation(
                                AppColors.primary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "$xpCurrent / 100 XP para el siguiente nivel",
                            style: GoogleFonts.nunito(
                              fontSize: 12,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // 2. TABS
              TabBar(
                controller: _tabController,
                isScrollable: true,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                labelColor: AppColors.primary,
                unselectedLabelColor: Colors.grey,
                indicatorColor: AppColors.primary,
                indicatorWeight: 3,
                labelStyle: GoogleFonts.outfit(fontWeight: FontWeight.bold),
                tabs: const [
                  Tab(text: "Diarias"),
                  Tab(text: "Semanales"),
                  Tab(text: "Especiales"),
                  Tab(text: "Solicitudes"),
                ],
              ),

              // 3. CONTENIDO LISTAS
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _service.getMissionHistory(),
                  builder: (context, snapshotHistory) {
                    List<String> completedIds = [];
                    if (snapshotHistory.hasData) {
                      completedIds = snapshotHistory.data!.docs
                          .map(
                            (doc) =>
                                (doc.data()
                                        as Map<String, dynamic>)['mission_id']
                                    as String,
                          )
                          .toList();
                    }

                    return TabBarView(
                      controller: _tabController,
                      children: [
                        _buildMissionList(
                          MissionData.dailyMissions,
                          completedIds,
                        ),
                        _buildMissionList(
                          MissionData.weeklyMissions,
                          completedIds,
                        ),
                        _buildMissionList(
                          MissionData.specialMissions,
                          completedIds,
                        ),
                        _buildRequestsTab(),
                      ],
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- TARJETAS DE MISIÓN ---
  Widget _buildMissionList(
    List<Map<String, dynamic>> missions,
    List<String> completedIds,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: missions.length,
      itemBuilder: (context, index) {
        final mission = missions[index];
        final isCompleted = completedIds.contains(mission['id']);

        return Container(
          margin: const EdgeInsets.only(bottom: 15),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: isCompleted
                ? Border.all(color: Colors.green.withOpacity(0.3), width: 1)
                : Border.all(color: Colors.transparent),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              // Icono
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: isCompleted
                      ? Colors.green.withOpacity(0.1)
                      : AppColors.pastelLilac.withOpacity(0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isCompleted ? Icons.check_rounded : Icons.star_border_rounded,
                  color: isCompleted ? Colors.green : AppColors.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 15),
              // Textos
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      mission['title'],
                      style: GoogleFonts.outfit(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isCompleted ? Colors.grey : Colors.black87,
                        decoration: isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      mission['description'],
                      style: GoogleFonts.nunito(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              // Botón
              if (isCompleted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    "HECHO",
                    style: GoogleFonts.nunito(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                )
              else
                Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        "+${mission['points']}",
                        style: GoogleFonts.nunito(
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                          color: Colors.orange.shade900,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _showCompleteDialog(mission),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "Hacer",
                          style: GoogleFonts.nunito(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }

  // --- DIÁLOGOS (LÓGICA CORREGIDA) ---
  void _showCompleteDialog(Map<String, dynamic> mission) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          mission['title'],
          style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
        ),
        content: const Text("¿Cómo quieres completar esta misión?"),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await _service.completeMissionHonor(
                mission['id'],
                mission['points'],
              );
              if (mounted)
                ToastService.showSuccess(
                  context,
                  "¡Completado! +${mission['points']} XP",
                );
            },
            child: const Text("Honor ✋", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(
                context,
              ); // Cerramos este diálogo antes de abrir el otro
              _showValidationDialog(mission);
            },
            icon: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
            label: const Text(
              "Validar 📸",
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  void _showValidationDialog(Map<String, dynamic> mission) {
    File? imageFile;
    bool isUploading = false;
    final textController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: const Text("Subir evidencia"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () async {
                    final img = await _storageService.pickImage(true);
                    if (img != null) setState(() => imageFile = img);
                  },
                  child: Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: imageFile != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image.file(imageFile!, fit: BoxFit.cover),
                          )
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo, color: Colors.grey),
                              SizedBox(height: 5),
                              Text(
                                "Tocar para foto",
                                style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: textController,
                  decoration: const InputDecoration(
                    hintText: "Mensaje (opcional)",
                    border: OutlineInputBorder(),
                  ),
                ),
                if (isUploading)
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: LinearProgressIndicator(),
                  ),
              ],
            ),
            actions: [
              if (!isUploading)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Cancelar"),
                ),
              ElevatedButton(
                onPressed: isUploading
                    ? null
                    : () async {
                        if (imageFile == null) {
                          ToastService.showError(context, "Falta la foto");
                          return;
                        }
                        setState(() => isUploading = true);

                        final url = await _storageService.uploadImage(
                          imageFile!,
                        );

                        if (url != null) {
                          await _service.requestValidation(
                            mission['id'],
                            mission['title'],
                            mission['points'],
                            textController.text,
                            url,
                          );

                          // CHECK DE SEGURIDAD (Aquí estaba el error de Flutter)
                          if (mounted) {
                            Navigator.pop(context);
                            ToastService.showSuccess(
                              context,
                              "¡Enviado a revisión!",
                            );
                          }
                        } else {
                          setState(() => isUploading = false);
                        }
                      },
                child: const Text("Enviar"),
              ),
            ],
          );
        },
      ),
    );
  }

  // --- LISTA DE SOLICITUDES (Estilo Restaurado) ---
  Widget _buildRequestsTab() {
    return StreamBuilder<QuerySnapshot>(
      stream: _service.getPendingRequests(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.notifications_none_rounded,
                  size: 60,
                  color: Colors.grey.shade200,
                ),
                const SizedBox(height: 10),
                Text(
                  "Sin solicitudes pendientes",
                  style: GoogleFonts.nunito(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          padding: const EdgeInsets.all(20),
          itemCount: snapshot.data!.docs.length,
          itemBuilder: (context, index) {
            final doc = snapshot.data!.docs[index];
            final data = doc.data() as Map<String, dynamic>;

            return Card(
              margin: const EdgeInsets.only(bottom: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              elevation: 5,
              shadowColor: Colors.black12,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data['proof_url'] != null)
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(20),
                      ),
                      child: Image.network(
                        data['proof_url'],
                        height: 220,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(15),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.star,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              data['mission_title'],
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        if (data['proof_text'] != null &&
                            data['proof_text'].isNotEmpty)
                          Text(
                            "\"${data['proof_text']}\"",
                            style: GoogleFonts.indieFlower(
                              fontSize: 16,
                              color: Colors.grey.shade700,
                            ),
                          ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                onPressed: () => _service.denyRequest(doc.id),
                                child: const Text("Rechazar"),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.green,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                ),
                                onPressed: () {
                                  _service.approveRequest(
                                    doc.id,
                                    data['points'],
                                    data['sender_uid'],
                                    data['mission_id'],
                                  );
                                  ToastService.showSuccess(
                                    context,
                                    "¡Aprobado!",
                                  );
                                },
                                child: Text(
                                  "Aprobar (+${data['points']})",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
