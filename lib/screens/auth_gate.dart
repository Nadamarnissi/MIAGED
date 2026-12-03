import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../services/user_service.dart';
import 'admin_screen.dart';
import 'home_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Erreur d’authentification'),
            ),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return _RoleGate(
          key: ValueKey(user.uid),
          uid: user.uid,
        );
      },
    );
  }
}

class _RoleGate extends StatefulWidget {
  final String uid;

  const _RoleGate({
    super.key,
    required this.uid,
  });

  @override
  State<_RoleGate> createState() => _RoleGateState();
}

class _RoleGateState extends State<_RoleGate> {
  late final Stream<AppUser> _userStream;

  @override
  void initState() {
    super.initState();

    // Observation du profil et du rôle depuis Firestore.
    _userStream = UserService().watchUser(widget.uid);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser>(
      stream: _userStream,
      builder: (context, snapshot) {
       if (snapshot.hasError) {
  debugPrint('UID connecté : ${widget.uid}');
  debugPrint('Erreur Firestore : ${snapshot.error}');

  return _errorScreen(
    'Erreur : ${snapshot.error}',
  );
}

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final user = snapshot.data;

        // Aucun accès si le rôle est absent ou invalide.
        if (user == null) {
          return _errorScreen('Profil utilisateur introuvable');
        }

        if (user.isAdmin) {
          return const AdminScreen();
        }

        if (user.isClient) {
          return const HomeScreen();
        }

        return _errorScreen('Rôle utilisateur non autorisé');
      },
    );
  }

  Widget _errorScreen(String message) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              size: 60,
              color: Colors.red,
            ),
            const SizedBox(height: 16),
            Text(message),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () async {
                await FirebaseAuth.instance.signOut();
              },
              child: const Text('Se déconnecter'),
            ),
          ],
        ),
      ),
    );
  }
}