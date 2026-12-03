import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class UserService {
  final CollectionReference<Map<String, dynamic>> _users =
      FirebaseFirestore.instance.collection('users');

  // Récupération du profil à partir de l'UID Firebase.
  Future<AppUser> getUser(String uid) async {
    final doc = await _users.doc(uid).get();

    if (!doc.exists) {
      throw StateError('Utilisateur introuvable');
    }

    return AppUser.fromFirestore(doc);
  }

  // Observation du profil et de son rôle en temps réel.
  Stream<AppUser> watchUser(String uid) {
    return _users.doc(uid).snapshots().map(
      (doc) => AppUser.fromFirestore(doc),
    );
  }

  // Modification des informations personnelles uniquement.
  Future<void> updateProfile({
    required String uid,
    required String birthday,
    required String address,
    required String postalCode,
    required String city,
  }) async {
    await _users.doc(uid).update({
      'birthday': birthday,
      'address': address,
      'postalCode': postalCode,
      'city': city,
    });
  }
}