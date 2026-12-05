import 'package:cloud_firestore/cloud_firestore.dart';

import 'clothing.dart';

class CartItem {
  final Clothing clothing;
  final int quantity;

  const CartItem({
    required this.clothing,
    required this.quantity,
  });

  String get id => clothing.id;

  // Prix total de cet article selon sa quantité.
  double get subtotal => clothing.price * quantity;

  factory CartItem.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    final quantity = data?['quantity'];

    return CartItem(
      clothing: Clothing.fromFirestore(doc),

      // Compatibilité avec les anciens articles du panier.
      quantity: quantity is int && quantity > 0
          ? quantity
          : 1,
    );
  }
}