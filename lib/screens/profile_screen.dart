import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';
import '../services/user_service.dart';
import 'clothing_form_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final UserService _userService = UserService();
  final _formKey = GlobalKey<FormState>();

  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _currentPasswordController = TextEditingController();
  final _birthdayController = TextEditingController();
  final _addressController = TextEditingController();
  final _postalCodeController = TextEditingController();
  final _cityController = TextEditingController();

  AppUser? _user;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _obscurePassword = true;

  String? _error;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // Récupération des informations depuis Firestore.
  Future<void> _loadProfile() async {
    try {
      final currentUser = FirebaseAuth.instance.currentUser;

      if (currentUser == null) {
        throw StateError('Utilisateur non connecté');
      }

      final user = await _userService.getUser(currentUser.uid);

      if (!mounted) return;

      _loginController.text = user.login;
      _birthdayController.text = user.birthday;
      _addressController.text = user.address;
      _postalCodeController.text = user.postalCode;
      _cityController.text = user.city;

      setState(() {
        _user = user;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = 'Impossible de charger le profil';
      });

      debugPrint('Erreur profil : $e');
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red : Colors.teal,
      ),
    );
  }

  // Sauvegarde du profil et modification facultative du mot de passe.
  Future<void> _saveProfile() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    final currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) return;

    setState(() => _isSaving = true);

    bool profileSaved = false;

    try {
      final newPassword = _passwordController.text;

      if (newPassword.isNotEmpty) {
        final credential = EmailAuthProvider.credential(
          email: currentUser.email!,
          password: _currentPasswordController.text,
        );

        await currentUser.reauthenticateWithCredential(credential);
      }

      await _userService.updateProfile(
        uid: currentUser.uid,
        birthday: _birthdayController.text.trim(),
        address: _addressController.text.trim(),
        postalCode: _postalCodeController.text.trim(),
        city: _cityController.text.trim(),
      );

      profileSaved = true;

      if (newPassword.isNotEmpty) {
        await currentUser.updatePassword(newPassword);
      }

      if (!mounted) return;

      _passwordController.clear();
      _currentPasswordController.clear();

      _showMessage('Profil mis à jour avec succès');
    } catch (e) {
      debugPrint('Erreur de sauvegarde : $e');

      _showMessage(
        profileSaved
            ? 'Profil enregistré, mais mot de passe non modifié'
            : 'Impossible de modifier le profil. Vérifiez les informations.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  // Sélection de la date de naissance.
  Future<void> _selectBirthday() async {
    final now = DateTime.now();

    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2000, 1, 1),
      firstDate: DateTime(1900),
      lastDate: now,
    );

    if (date == null || !mounted) return;

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    _birthdayController.text = '$day/$month/${date.year}';
  }

  // Ajout accessible à tous les utilisateurs connectés.
  Future<void> _addClothing() async {
    if (_isSaving ||
        FirebaseAuth.instance.currentUser == null) {
      return;
    }

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const ClothingFormScreen(),
      ),
    );
  }

  Future<void> _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (e) {
      _showMessage(
        'Impossible de se déconnecter',
        error: true,
      );
    }
  }

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _currentPasswordController.dispose();
    _birthdayController.dispose();
    _addressController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_error != null) {
      return Center(child: Text(_error!));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                const CircleAvatar(
                  radius: 45,
                  backgroundColor: Colors.teal,
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 16),

                const Text(
                  'Mon profil',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(_user!.email),

                const SizedBox(height: 32),

                TextFormField(
                  controller: _loginController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    labelText: 'Login',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _passwordController,
                  enabled: !_isSaving,
                  obscureText: _obscurePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    hintText: 'Laisser vide pour ne pas modifier',
                    prefixIcon: const Icon(Icons.lock_outline),
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() {
                          _obscurePassword = !_obscurePassword;
                        });
                      },
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (value) {
                    if (value != null &&
                        value.isNotEmpty &&
                        value.length < 6) {
                      return 'Minimum 6 caractères';
                    }

                    return null;
                  },
                ),

                if (_passwordController.text.isNotEmpty) ...[
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _currentPasswordController,
                    enabled: !_isSaving,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Mot de passe actuel',
                      prefixIcon: Icon(Icons.lock),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Saisissez votre mot de passe actuel';
                      }

                      return null;
                    },
                  ),
                ],

                const SizedBox(height: 16),

                TextFormField(
                  controller: _birthdayController,
                  enabled: !_isSaving,
                  readOnly: true,
                  onTap: _selectBirthday,
                  decoration: const InputDecoration(
                    labelText: 'Anniversaire',
                    prefixIcon: Icon(Icons.calendar_today),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _addressController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Adresse',
                    prefixIcon: Icon(Icons.home_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _postalCodeController,
                  enabled: !_isSaving,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Code postal',
                    prefixIcon: Icon(
                      Icons.local_post_office_outlined,
                    ),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _cityController,
                  enabled: !_isSaving,
                  decoration: const InputDecoration(
                    labelText: 'Ville',
                    prefixIcon: Icon(Icons.location_city),
                    border: OutlineInputBorder(),
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton.icon(
                    onPressed: _isSaving ? null : _saveProfile,
                    icon: const Icon(Icons.save_outlined),
                    label: Text(
                      _isSaving ? 'Enregistrement...' : 'Valider',
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Bouton disponible pour tous les utilisateurs.
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _isSaving ? null : _addClothing,
                    icon: const Icon(Icons.add_circle_outline),
                    label: const Text('Ajouter un vêtement'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.teal,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton.icon(
                    onPressed: _isSaving ? null : _logout,
                    icon: const Icon(Icons.logout),
                    label: const Text('Se déconnecter'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}