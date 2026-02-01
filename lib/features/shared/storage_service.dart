import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class StorageService {
  final _picker = ImagePicker();

  // TUS DATOS DE CLOUDINARY
  final String cloudName = "dvdsxnnxx";
  final String uploadPreset = "fnq1yhzc";

  // 1. SELECCIONAR FOTO
  Future<File?> pickImage(bool fromCamera) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: fromCamera ? ImageSource.camera : ImageSource.gallery,
        imageQuality: 50, // Calidad media
        maxWidth: 800, // Redimensionar si es muy grande
      );

      if (pickedFile != null) {
        return File(pickedFile.path);
      }
    } catch (e) {
      print("Error al seleccionar imagen: $e");
    }
    return null;
  }

  // 2. SUBIR A CLOUDINARY
  Future<String?> uploadImage(File imageFile) async {
    try {
      final url = Uri.parse(
        'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
      );

      final request = http.MultipartRequest('POST', url)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(await http.MultipartFile.fromPath('file', imageFile.path));

      final response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await response.stream.toBytes();
        final responseString = String.fromCharCodes(responseData);
        final jsonMap = jsonDecode(responseString);

        return jsonMap['secure_url']; // Link de la foto
      } else {
        print("Error Cloudinary: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Error subiendo foto: $e");
      return null;
    }
  }
}
