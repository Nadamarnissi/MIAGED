import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/clothing.dart';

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

  // Un identifiant unique par vêtement évite les doublons.
  Future<void> addToCart(Clothing clothing) async {
    await _cart.doc(clothing.id).set(clothing.toFirestore());
  }

  // Récupération du panier en temps réel.
  Stream<List<Clothing>> getCartItems() {
    return _cart.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => Clothing.fromFirestore(doc))
          .toList(),
    );
  }

  // Suppression d'un article du panier personnel.
  Future<void> removeFromCart(String clothingId) async {
    await _cart.doc(clothingId).delete();
  }
}