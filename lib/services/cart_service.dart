import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/clothing.dart';
import '../models/cart_item.dart';

class CartService {
  CollectionReference<Map<String, dynamic>> get _cart {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw StateError('Utilisateur non connecté');
    }

    return FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('cart');
  }

  // Compatibilité avec les anciens documents Firestore.
  int _readQuantity(Map<String, dynamic>? data) {
    final quantity = data?['quantity'];

    return quantity is int && quantity > 0
        ? quantity
        : 1;
  }

  // Ajout d'un article ou augmentation de sa quantité.
  Future<void> addToCart(Clothing clothing) async {
    final doc = _cart.doc(clothing.id);

    await FirebaseFirestore.instance.runTransaction(
      (transaction) async {
        final snapshot = await transaction.get(doc);

        if (snapshot.exists) {
          final quantity = _readQuantity(snapshot.data());

          transaction.update(doc, {
            'quantity': quantity + 1,
          });
        } else {
          transaction.set(doc, {
            ...clothing.toFirestore(),
            'quantity': 1,
          });
        }
      },
    );
  }

  // Récupération du panier en temps réel.
  Stream<List<CartItem>> getCartItems() {
    return _cart.snapshots().map(
      (snapshot) => snapshot.docs
          .map(CartItem.fromFirestore)
          .toList(),
    );
  }

  // Augmentation atomique de la quantité.
  Future<void> increaseQuantity(String clothingId) async {
    final doc = _cart.doc(clothingId);

    await FirebaseFirestore.instance.runTransaction(
      (transaction) async {
        final snapshot = await transaction.get(doc);

        if (!snapshot.exists) return;

        final quantity = _readQuantity(snapshot.data());

        transaction.update(doc, {
          'quantity': quantity + 1,
        });
      },
    );
  }

  // Diminution de la quantité sans descendre sous 1.
  Future<void> decreaseQuantity(String clothingId) async {
    final doc = _cart.doc(clothingId);

    await FirebaseFirestore.instance.runTransaction(
      (transaction) async {
        final snapshot = await transaction.get(doc);

        if (!snapshot.exists) return;

        final quantity = _readQuantity(snapshot.data());

        if (quantity > 1) {
          transaction.update(doc, {
            'quantity': quantity - 1,
          });
        }
      },
    );
  }

  // Suppression complète de l'article.
  Future<void> removeFromCart(String clothingId) async {
    await _cart.doc(clothingId).delete();
  }
}