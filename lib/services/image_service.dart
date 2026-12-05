import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class ImageService {
  static const String _cloudName = 'rtg4insr';
  static const String _uploadPreset = 'miaged_upload';
  static const int _maxFileSize = 5 * 1024 * 1024;

  final ImagePicker _picker = ImagePicker();

  // Sélection et compression de l'image avant son envoi.
  Future<XFile?> pickImage() async {
    return _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
      maxHeight: 1200,
      imageQuality: 85,
    );
  }

  // Envoi de l'image vers Cloudinary, compatible Web et Android.
  Future<String> uploadImage(XFile image) async {
    final size = await image.length();

    if (size > _maxFileSize) {
      throw Exception('La taille maximale autorisée est de 5 Mo');
    }

    final bytes = await image.readAsBytes();

    if (bytes.isEmpty) {
      throw Exception('Le fichier image est vide');
    }

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$_cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri);

    request.fields['upload_preset'] = _uploadPreset;

    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        bytes,
        filename: image.name,
      ),
    );

    final response = await request.send().timeout(
      const Duration(seconds: 60),
    );

    final body = await response.stream.bytesToString().timeout(
      const Duration(seconds: 60),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Erreur Cloudinary (${response.statusCode}) : $body',
      );
    }

    final data = jsonDecode(body) as Map<String, dynamic>;
    final imageUrl = data['secure_url'];

    if (imageUrl is! String || imageUrl.isEmpty) {
      throw Exception('URL de l’image introuvable');
    }

    return imageUrl;
  }
}