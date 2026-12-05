import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'firebase_options.dart';
import 'screens/auth_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final auth = FirebaseAuth.instance;

  // Désactivation de la persistance de session sur le Web.
  if (kIsWeb) {
    await auth.setPersistence(Persistence.NONE);
  }

  // Affichage obligatoire du login à chaque lancement.
  await auth.signOut();

  runApp(const MiagedApp());
}

class MiagedApp extends StatelessWidget {
  const MiagedApp({super.key});

  static const Color primaryColor = Color(0xFF007F80);
  static const Color backgroundColor = Color(0xFFF7F9F9);
  static const Color textColor = Color(0xFF172D30);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MIAGED',
      debugShowCheckedModeBanner: false,

      // Identité graphique commune à toutes les pages.
      theme: ThemeData(
        useMaterial3: true,

        colorScheme: ColorScheme.fromSeed(
          seedColor: primaryColor,
          primary: primaryColor,
          surface: Colors.white,
        ),

        scaffoldBackgroundColor: backgroundColor,

           appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: primaryColor,
             centerTitle: true,
          elevation: 0,
          surfaceTintColor: Colors.transparent,
          titleTextStyle: TextStyle(
            color: primaryColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,

          contentPadding: const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 20,
          ),

          prefixIconColor: primaryColor,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),

              enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
              color: Color(0xFFD8E3E3),
            ),
          ),

       focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: primaryColor,
              width: 2,
            ),
          ),
        ),

        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,

        minimumSize: const Size(0, 54),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),

          textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),

             outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: primaryColor,
            minimumSize: const Size(0, 50),

            side: const BorderSide(
              color: primaryColor,
            ),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),


        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          surfaceTintColor: Colors.transparent,

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(
              color: Color(0xFFE5ECEC),
            ),
          ),
        ),

        bottomNavigationBarTheme:
            const BottomNavigationBarThemeData(
          backgroundColor: Colors.white,
          selectedItemColor: primaryColor,
          unselectedItemColor: Color(0xFF879899),
          selectedLabelStyle: TextStyle(
            fontWeight: FontWeight.w600,
          ),
        ),
      ),

      home: const AuthGate(),
    );
  }
}