import 'package:cloud_firestore/cloud_firestore.dart';

class Clothing {
  final String id;
  final String title;
  final String category;
  final String size;
  final String brand;
  final double price;
  final String imageUrl;
  final String ownerId;

  const Clothing({
    required this.id,
    required this.title,
    required this.category,
    required this.size,
    required this.brand,
    required this.price,
    required this.imageUrl,
    required this.ownerId,
  });

  // Conversion d'un document Firestore en objet Clothing.
  factory Clothing.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;

    return Clothing(
      id: doc.id,
      title: data['title'] as String? ?? '',
      category: data['category'] as String? ?? '',
      size: data['size'] as String? ?? '',
      brand: data['brand'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: data['imageUrl'] as String? ?? '',
      ownerId: data['ownerId'] as String? ?? '',
    );
  }

  // Conversion d'un objet Clothing en données Firestore.
  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'category': category,
      'size': size,
      'brand': brand,
      'price': price,
      'imageUrl': imageUrl,
      'ownerId': ownerId,
    };
  }
}