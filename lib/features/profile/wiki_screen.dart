import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:us_app/config/theme/app_theme.dart';
import 'package:us_app/config/theme/toast_service.dart';
import 'package:us_app/features/profile/wiki_service.dart';

class WikiScreen extends StatefulWidget {
  final String coupleId;
  final String targetUid;
  final String userName;
  final bool isEditable;

  const WikiScreen({
    super.key,
    required this.coupleId,
    required this.targetUid,
    required this.userName,
    required this.isEditable,
  });

  @override
  State<WikiScreen> createState() => _WikiScreenState();
}

class _WikiScreenState extends State<WikiScreen> {
  final _service = WikiService();
  final Map<String, TextEditingController> _controllers = {};

  // ESTADO DE CARGA PARA EVITAR CRASHES
  bool _isSaving = false;

  final List<Map<String, dynamic>> sections = [
    {
      'title': 'Tallas y Medidas 📏',
      'fields': ['Camisa/Blusa', 'Pantalón/Jeans', 'Zapatos', 'Anillo'],
    },
    {
      'title': 'Favoritos ❤️',
      'fields': ['Color', 'Comida', 'Dulce/Postre', 'Flor', 'Bebida'],
    },
    {
      'title': 'Importante ⚠️',
      'fields': ['Alergias', 'DNI/Cédula', 'Cumpleaños', 'Tipo de Sangre'],
    },
  ];

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(
          widget.isEditable ? "Mi Wiki 📘" : "Wiki de ${widget.userName} 📖",
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        actions: [
          if (widget.isEditable)
            // MOSTRAR SPINNER SI ESTÁ GUARDANDO
            _isSaving
                ? const Padding(
                    padding: EdgeInsets.all(15.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                  )
                : IconButton(
                    icon: const Icon(
                      Icons.save_rounded,
                      color: AppColors.primary,
                    ),
                    onPressed: _saveWiki, // Llamamos a la función segura
                  ),
        ],
      ),
      body: StreamBuilder<DocumentSnapshot>(
        stream: _service.getWiki(widget.coupleId, widget.targetUid),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());

          final data = snapshot.data!.data() as Map<String, dynamic>? ?? {};

          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: sections.length,
            itemBuilder: (context, index) {
              final section = sections[index];
              return _buildSectionCard(section, data);
            },
          );
        },
      ),
    );
  }

  Widget _buildSectionCard(
    Map<String, dynamic> section,
    Map<String, dynamic> data,
  ) {
    List<String> fields = section['fields'];

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            section['title'],
            style: GoogleFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 15),
          ...fields.map((fieldKey) {
            if (!_controllers.containsKey(fieldKey)) {
              _controllers[fieldKey] = TextEditingController(
                text: data[fieldKey] ?? '',
              );
            } else if (!widget.isEditable &&
                _controllers[fieldKey]!.text != (data[fieldKey] ?? '')) {
              _controllers[fieldKey]!.text = data[fieldKey] ?? '';
            }

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: widget.isEditable
                  ? _buildEditField(fieldKey)
                  : _buildReadField(fieldKey, data[fieldKey] ?? '---'),
            );
          }).toList(),
        ],
      ),
    );
  }

  Widget _buildEditField(String key) {
    return TextField(
      controller: _controllers[key],
      decoration: InputDecoration(
        labelText: key,
        labelStyle: GoogleFonts.nunito(color: Colors.grey),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.primary),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 15,
        ),
      ),
    );
  }

  Widget _buildReadField(String key, String value) {
    return GestureDetector(
      onLongPress: () {
        Clipboard.setData(ClipboardData(text: value));
        ToastService.showInfo(context, "Copiado al portapapeles 📋");
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: Colors.grey.shade50,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              key,
              style: GoogleFonts.nunito(
                color: Colors.grey,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              value,
              style: GoogleFonts.outfit(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- LÓGICA DE GUARDADO SEGURA ---
  void _saveWiki() async {
    // 1. Evitar doble clic
    if (_isSaving) return;

    // 2. Activar carga
    setState(() => _isSaving = true);

    try {
      // 3. Preparar datos
      final Map<String, dynamic> dataToSave = {};
      _controllers.forEach((key, controller) {
        dataToSave[key] = controller.text.trim();
      });

      // 4. Guardar en Firebase (Esperamos)
      await _service.updateMyWiki(widget.coupleId, dataToSave);

      // 5. Verificar si la pantalla sigue existiendo (mounted)
      if (mounted) {
        ToastService.showSuccess(context, "¡Wiki actualizada! 💾");
        Navigator.pop(context); // SALIR AUTOMÁTICAMENTE
      }
    } catch (e) {
      // 6. Manejo de errores
      if (mounted) {
        ToastService.showError(context, "Error al guardar: $e");
        setState(() => _isSaving = false); // Quitar carga para reintentar
      }
    }
  }
}
