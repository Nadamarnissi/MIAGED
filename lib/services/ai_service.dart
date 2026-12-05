import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

@JS('classifyClothing')
external JSPromise<JSString> classifyClothing(JSString image);

class AiService {
  static const List<String> categories = [
    'Haut',
    'Pantalon',
    'Short',
    'Robe',
    'Jupe',
    'Veste',
  ];

  Future<String> classifyImage(XFile image) async {
    final bytes = await image.readAsBytes();

    if (bytes.isEmpty) {
      throw Exception('Image vide');
    }

    final extension = image.name.toLowerCase();

    final mimeType = extension.endsWith('.png')
        ? 'image/png'
        : extension.endsWith('.webp')
            ? 'image/webp'
            : 'image/jpeg';

    final encoded = base64Encode(bytes);
    final dataUrl = 'data:$mimeType;base64,$encoded';

    // Classification locale dans le navigateur.
    final response = await classifyClothing(dataUrl.toJS)
        .toDart
        .timeout(const Duration(seconds: 60));

    final result = jsonDecode(response.toDart)
        as Map<String, dynamic>;

    final category = result['category'] as String;
    final confidence = (result['confidence'] as num).toDouble();

    if (!categories.contains(category)) {
      throw Exception('Catégorie inconnue');
    }

    if (kDebugMode) {
      debugPrint(
        'IA : $category - '
        '${(confidence * 100).toStringAsFixed(1)}%',
      );
    }

    return category;
  }
}