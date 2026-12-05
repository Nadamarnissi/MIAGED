import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  static const Color _primary = Color(0xFF007F80);
  static const Color _textColor = Color(0xFF172D30);
  static const Color _secondaryText = Color(0xFF687E80);

  final _formKey = GlobalKey<FormState>();
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (_isLoading || !_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isLoading = true);

    try {
      // Authentification Firebase inchangée.
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _loginController.text.trim(),
        password: _passwordController.text,
      );
    } on FirebaseAuthException catch (e) {
      debugPrint('Erreur de connexion : ${e.code}');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Connexion impossible. Vérifiez vos identifiants.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } catch (e) {
      debugPrint('Erreur inattendue : $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Une erreur est survenue. Réessayez.',
          ),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Logo MIAGED sans dépendance à une image externe.
  Widget _buildLogo() {
    return Column(
      children: [
        Container(
          width: 100,
          height: 100,

          decoration: BoxDecoration(
            color: _primary,
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [
              BoxShadow(
                color: Color(0x30007F80),
                blurRadius: 24,
                offset: Offset(0, 10),
              ),
            ],
          ),

          child: const Stack(
            alignment: Alignment.center,
            children: [
              Icon(
                Icons.shopping_bag_outlined,
                size: 70,
                color: Colors.white,
              ),

              Positioned(
                top: 45,
                child: Text(
                  'M',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        const Text(
          'MIAGED',
          style: TextStyle(
            color: _primary,
            fontSize: 34,
            fontWeight: FontWeight.w800,
            letterSpacing: 5,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Une seconde vie pour vos vêtements.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _secondaryText,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('MIAGED'),
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 32,
            ),

            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 440,
              ),

              child: Column(
                children: [
                  _buildLogo(),

                  const SizedBox(height: 40),

                  Container(
                    padding: const EdgeInsets.all(28),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFFE5ECEC),
                      ),

                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x08000000),
                          blurRadius: 30,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),

                    child: Form(
                      key: _formKey,

                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,

                        children: [
                          const Text(
                            'Bienvenue !',
                            style: TextStyle(
                              color: _textColor,
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            'Connectez-vous pour découvrir notre collection.',
                            style: TextStyle(
                              color: _secondaryText,
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),

                          const SizedBox(height: 28),

                          TextFormField(
                            controller: _loginController,
                            enabled: !_isLoading,
                            keyboardType:
                                TextInputType.emailAddress,
                            textInputAction:
                                TextInputAction.next,

                            autofillHints: const [
                              AutofillHints.username,
                            ],

                            decoration: const InputDecoration(
                              labelText: 'Login',
                              prefixIcon: Icon(
                                Icons.mail_outline,
                              ),
                            ),

                            validator: (value) {
                              if (value == null ||
                                  value.trim().isEmpty) {
                                return 'Veuillez saisir votre login';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 18),

                          TextFormField(
                            controller: _passwordController,
                            enabled: !_isLoading,
                            obscureText: _obscurePassword,
                            textInputAction:
                                TextInputAction.done,

                            autofillHints: const [
                              AutofillHints.password,
                            ],

                            onFieldSubmitted: (_) => _login(),

                            decoration: InputDecoration(
                              labelText: 'Password',

                              prefixIcon: const Icon(
                                Icons.lock_outline,
                              ),

                              suffixIcon: IconButton(
                                tooltip: _obscurePassword
                                    ? 'Afficher le mot de passe'
                                    : 'Masquer le mot de passe',

                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_off_outlined
                                      : Icons.visibility_outlined,
                                ),

                                onPressed: () {
                                  setState(() {
                                    _obscurePassword =
                                        !_obscurePassword;
                                  });
                                },
                              ),
                            ),

                            validator: (value) {
                              if (value == null ||
                                  value.isEmpty) {
                                return 'Veuillez saisir votre mot de passe';
                              }

                              return null;
                            },
                          ),

                          const SizedBox(height: 28),

                          SizedBox(
                            width: double.infinity,
                            height: 54,

                            child: FilledButton(
                              onPressed:
                                  _isLoading ? null : _login,

                              child: _isLoading
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,

                                      child:
                                          CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text('Se connecter'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'MIAGED • La mode autrement',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _secondaryText,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}