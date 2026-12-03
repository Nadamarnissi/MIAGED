import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/clothing.dart';
import '../services/clothing_service.dart';

class ClothingFormScreen extends StatefulWidget {
  final Clothing? clothing;

  const ClothingFormScreen({
    super.key,
    this.clothing,
  });

  @override
  State<ClothingFormScreen> createState() =>
      _ClothingFormScreenState();
}

class _ClothingFormScreenState
    extends State<ClothingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = ClothingService();

  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _sizeController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageController = TextEditingController();

  bool _isSaving = false;

  bool get _isEditing => widget.clothing != null;

  @override
  void initState() {
    super.initState();

    final clothing = widget.clothing;

    if (clothing != null) {
      _titleController.text = clothing.title;
      _categoryController.text = clothing.category;
      _sizeController.text = clothing.size;
      _brandController.text = clothing.brand;
      _priceController.text = clothing.price.toString();
      _imageController.text = clothing.imageUrl;
    }
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) {
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) return;

    setState(() => _isSaving = true);

    final clothing = Clothing(
      id: widget.clothing?.id ?? '',
      title: _titleController.text.trim(),
      category: _categoryController.text.trim(),
      size: _sizeController.text.trim(),
      brand: _brandController.text.trim(),
      price: double.parse(_priceController.text.trim()),
      imageUrl: _imageController.text.trim(),
      ownerId: widget.clothing?.ownerId ?? user.uid,
    );

    try {
      if (_isEditing) {
        await _service.updateClothing(clothing);
      } else {
        await _service.addClothing(clothing);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing
                ? 'Vêtement modifié avec succès'
                : 'Vêtement ajouté avec succès',
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint('Erreur vêtement : $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’enregistrer le vêtement'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Widget _field(
    String label,
    TextEditingController controller,
    IconData icon,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        enabled: !_isSaving,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon),
          border: const OutlineInputBorder(),
        ),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Ce champ est obligatoire';
          }
          return null;
        },
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _categoryController.dispose();
    _sizeController.dispose();
    _brandController.dispose();
    _priceController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl = _imageController.text.trim();

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isEditing
              ? 'Modifier un vêtement'
              : 'Ajouter un vêtement',
        ),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: imageUrl.isEmpty
                        ? const Icon(
                            Icons.image_outlined,
                            size: 80,
                            color: Colors.grey,
                          )
                        : Image.network(
                            imageUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (context, error, stackTrace) {
                              return const Icon(
                                Icons.broken_image_outlined,
                                size: 60,
                              );
                            },
                          ),
                  ),

                  const SizedBox(height: 24),

                  TextFormField(
                    controller: _imageController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.url,
                    decoration: const InputDecoration(
                      labelText: 'URL de l’image',
                      prefixIcon: Icon(Icons.image_outlined),
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                    validator: (value) {
                      final uri = Uri.tryParse(value?.trim() ?? '');

                      if (uri == null ||
                          uri.scheme != 'https' ||
                          uri.host.isEmpty) {
                        return 'Saisissez une URL HTTPS valide';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  _field(
                    'Titre',
                    _titleController,
                    Icons.title,
                  ),

                  _field(
                    'Catégorie',
                    _categoryController,
                    Icons.category_outlined,
                  ),

                  _field(
                    'Taille',
                    _sizeController,
                    Icons.straighten,
                  ),

                  _field(
                    'Marque',
                    _brandController,
                    Icons.label_outline,
                  ),

                  TextFormField(
                    controller: _priceController,
                    enabled: !_isSaving,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Prix',
                      suffixText: 'DH',
                      prefixIcon: Icon(Icons.payments_outlined),
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final price = double.tryParse(value ?? '');

                      if (price == null ||
                          !price.isFinite ||
                          price <= 0) {
                        return 'Saisissez un prix valide';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : _save,
                      icon: const Icon(Icons.save_outlined),
                      label: Text(
                        _isSaving
                            ? 'Enregistrement...'
                            : 'Valider',
                      ),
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