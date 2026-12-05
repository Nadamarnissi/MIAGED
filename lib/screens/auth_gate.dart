import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'login_screen.dart';
import 'home_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});


  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }


        if (snapshot.hasError) {
          return const Scaffold(
            body: Center(
              child: Text('Erreur de connexion'),
            ),
          );
        }


        if (snapshot.data == null) {
          return const LoginScreen();
        }

        // Interface commune aux utilisateurs connectés.
        return HomeScreen(
          key: ValueKey(snapshot.data!.uid),
        );
      },
    );
  }
}