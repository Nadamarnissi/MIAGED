import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/clothing.dart';

class ClothingService {
  final CollectionReference<Map<String, dynamic>> _collection =
      FirebaseFirestore.instance.collection('clothes');

  // Récupération du catalogue en temps réel.
  Stream<List<Clothing>> getClothes() {
    return _collection.snapshots().map(
      (snapshot) => snapshot.docs
          .map((doc) => Clothing.fromFirestore(doc))
          .toList(),
    );
  }

  // Ajout d'un nouveau vêtement.
  Future<void> addClothing(Clothing clothing) async {
    await _collection.add(clothing.toFirestore());
  }

  // Modification sans changer le propriétaire du vêtement.
  Future<void> updateClothing(Clothing clothing) async {
    final data = clothing.toFirestore();
    data.remove('ownerId');

    await _collection.doc(clothing.id).update(data);
  }

  // Suppression définitive du vêtement du catalogue.
  Future<void> deleteClothing(String clothingId) async {
    await _collection.doc(clothingId).delete();
  }
}