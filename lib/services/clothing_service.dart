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

  // Ajout d'un vêtement dans Firestore.
  Future<void> addClothing(Clothing clothing) async {
    await _collection.add(clothing.toFirestore());
  }
}