import 'package:cloud_firestore/cloud_firestore.dart';

class AppUser {
  final String uid;
  final String login;
  final String email;
  final String role;
  final String birthday;
  final String address;
  final String postalCode;
  final String city;

  const AppUser({
    required this.uid,
    required this.login,
    required this.email,
    required this.role,
    required this.birthday,
    required this.address,
    required this.postalCode,
    required this.city,
  });

  // Vérification du rôle utilisateur.
  bool get isAdmin => role == 'admin';
  bool get isClient => role == 'client';

  // Conversion du profil Firestore en objet AppUser.
  factory AppUser.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();

    if (data == null) {
      throw StateError('Profil utilisateur introuvable');
    }

    return AppUser(
      uid: doc.id,
      login: data['login'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: data['role'] as String? ?? '',
      birthday: data['birthday'] as String? ?? '',
      address: data['address'] as String? ?? '',
      postalCode: data['postalCode'] as String? ?? '',
      city: data['city'] as String? ?? '',
    );
  }
}