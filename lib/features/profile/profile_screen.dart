import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:us_app/config/theme/toast_service.dart';
import 'package:us_app/features/home/dashboard_service.dart';
import 'package:us_app/features/profile/wiki_screen.dart';
import 'package:us_app/features/shared/storage_service.dart';

class ProfileScreen extends StatefulWidget {
  final String currentName;
  final String coupleId;
  final bool isUser1;
  final String? currentPhotoUrl;

  const ProfileScreen({
    super.key,
    required this.currentName,
    required this.coupleId,
    required this.isUser1,
    this.currentPhotoUrl,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _dashboardService = DashboardService();
  final _storageService = StorageService();

  late TextEditingController _nameController;
  final user = FirebaseAuth.instance.currentUser;

  bool _isUploading = false;

  // VARIABLE LOCAL PARA ACTUALIZAR LA FOTO AL INSTANTE
  String? _localPhotoUrl;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    // Inicializamos con la foto que viene de la base de datos
    _localPhotoUrl = widget.currentPhotoUrl;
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
          "Mi Perfil",
          style: GoogleFonts.outfit(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            const SizedBox(height: 20),

            // --- FOTO DE PERFIL ---
            Center(
              child: Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.pastelBlue, width: 3),
                    ),
                    child: _isUploading
                        ? const CircleAvatar(
                            radius: 60,
                            backgroundColor: Colors.white,
                            child: CircularProgressIndicator(),
                          )
                        : CircleAvatar(
                            radius: 60,
                            backgroundColor: AppColors.pastelBlue.withOpacity(
                              0.3,
                            ),
                            // AQUÍ USAMOS LA VARIABLE LOCAL _localPhotoUrl
                            backgroundImage:
                                (_localPhotoUrl != null &&
                                    _localPhotoUrl!.isNotEmpty)
                                ? NetworkImage(_localPhotoUrl!)
                                : null,
                            child:
                                (_localPhotoUrl == null ||
                                    _localPhotoUrl!.isEmpty)
                                ? Text(
                                    widget.currentName.isNotEmpty
                                        ? widget.currentName[0].toUpperCase()
                                        : "YO",
                                    style: GoogleFonts.outfit(
                                      fontSize: 40,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.primary,
                                    ),
                                  )
                                : null,
                          ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _isUploading ? null : _showImagePickerOptions,
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.camera_alt_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 40),
            _buildTextField(
              "Tu Nombre",
              _nameController,
              Icons.person_outline_rounded,
            ),
            const SizedBox(height: 20),
            _buildTextField(
              "Correo Electrónico",
              TextEditingController(text: user?.email ?? ""),
              Icons.email_outlined,
              readOnly: true,
            ),
            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary, width: 2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => WikiScreen(
                        coupleId: widget.coupleId,
                        targetUid: user!.uid,
                        userName: "Mí",
                        isEditable: true,
                      ),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.menu_book_rounded,
                  color: AppColors.primary,
                ),
                label: Text(
                  "Editar mi Wiki 📘",
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 5,
                ),
                onPressed: () async {
                  if (_nameController.text.trim().isEmpty) return;
                  await _dashboardService.updateProfile(
                    widget.coupleId,
                    widget.isUser1,
                    _nameController.text.trim(),
                  );
                  if (mounted) {
                    ToastService.showSuccess(context, "¡Perfil actualizado! ✨");
                    Navigator.pop(context);
                  }
                },
                child: Text(
                  "Guardar Cambios",
                  style: GoogleFonts.outfit(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),
            TextButton.icon(
              onPressed: () async {
                await _dashboardService.logout();
                if (mounted)
                  Navigator.popUntil(context, (route) => route.isFirst);
              },
              icon: const Icon(Icons.logout_rounded, color: Colors.red),
              label: Text(
                "Cerrar Sesión",
                style: GoogleFonts.nunito(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    String label,
    TextEditingController controller,
    IconData icon, {
    bool readOnly = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.nunito(
            fontWeight: FontWeight.bold,
            color: Colors.grey,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: readOnly ? Colors.grey.shade100 : Colors.white,
            borderRadius: BorderRadius.circular(15),
            boxShadow: readOnly
                ? []
                : [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
          ),
          child: TextField(
            controller: controller,
            readOnly: readOnly,
            style: GoogleFonts.outfit(fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              prefixIcon: Icon(
                icon,
                color: readOnly ? Colors.grey : AppColors.primary,
              ),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 15,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _showImagePickerOptions() {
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
              "Cambiar Foto",
              style: GoogleFonts.outfit(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppColors.primary,
              ),
              title: const Text("Galería"),
              onTap: () {
                Navigator.pop(context);
                _pickAndUpload(false);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: AppColors.primary,
              ),
              title: const Text("Cámara"),
              onTap: () {
                Navigator.pop(context);
                _pickAndUpload(true);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUpload(bool fromCamera) async {
    final file = await _storageService.pickImage(fromCamera);
    if (file == null) return;

    setState(() => _isUploading = true);

    final url = await _storageService.uploadImage(file);

    if (url != null) {
      await _dashboardService.updateProfilePhoto(
        widget.coupleId,
        widget.isUser1,
        url,
      );

      if (mounted) {
        ToastService.showSuccess(context, "¡Foto actualizada! 📸");
        // AQUÍ ESTÁ LA MAGIA: Actualizamos la variable local
        setState(() {
          _localPhotoUrl = url;
          _isUploading = false;
        });
      }
    } else {
      if (mounted) {
        ToastService.showError(context, "Error al subir foto");
        setState(() => _isUploading = false);
      }
    }
  }
}
