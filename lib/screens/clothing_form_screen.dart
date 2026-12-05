import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/clothing.dart';
import '../services/clothing_service.dart';
import '../services/image_service.dart';
import '../services/ai_service.dart';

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
  static const Color _primary = Color(0xFF007F80);
  static const Color _textColor = Color(0xFF172D30);
  static const Color _secondaryText = Color(0xFF687E80);
  static const Color _lightTeal = Color(0xFFE5F4F3);
  static const Color _borderColor = Color(0xFFE5ECEC);

  final _formKey = GlobalKey<FormState>();

  final _service = ClothingService();
  final _imageService = ImageService();
  final _aiService = AiService();

  final _titleController = TextEditingController();
  final _categoryController = TextEditingController();
  final _sizeController = TextEditingController();
  final _brandController = TextEditingController();
  final _priceController = TextEditingController();

  String _imageUrl = '';
  String _status = '';

  bool _isSaving = false;
  bool _isUploading = false;
  bool _isAnalyzing = false;

  bool get _isEditing => widget.clothing != null;

  bool get _isBusy =>
      _isSaving || _isUploading || _isAnalyzing;

  @override
  void initState() {
    super.initState();

    final clothing = widget.clothing;

    if (clothing != null) {
      _titleController.text = clothing.title;
      _categoryController.text = clothing.category;
      _sizeController.text = clothing.size;
      _brandController.text = clothing.brand;

      _priceController.text =
          clothing.price == clothing.price.truncateToDouble()
              ? clothing.price.toStringAsFixed(0)
              : clothing.price.toString();

      _imageUrl = clothing.imageUrl;
    }
  }

  void _showMessage(
    String message, {
    bool error = false,
  }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? Colors.red : _primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  // Sélection, classification IA et importation de la photo.
  Future<void> _pickImage() async {
    if (_isBusy) return;

    setState(() {
      _isUploading = true;
      _status = 'Sélection de la photo...';
    });

    try {
      final image = await _imageService.pickImage();

      if (!mounted) return;

      if (image == null) {
        setState(() => _status = '');
        return;
      }

      final imageLength = await image.length();

      if (imageLength == 0) {
        throw Exception('Image vide');
      }

      if (imageLength > 5 * 1024 * 1024) {
        throw Exception('Image trop volumineuse');
      }

      if (!mounted) return;

      setState(() {
        _isUploading = false;
        _isAnalyzing = true;
        _status = 'Analyse de la photo par TensorFlow...';
      });

      final category = await _aiService.classifyImage(image);

      if (!mounted) return;

      setState(() {
        _isAnalyzing = false;
        _isUploading = true;
        _status = 'Importation vers Cloudinary...';
      });

      final url = await _imageService.uploadImage(image);

      if (!mounted) return;

      // Mise à jour simultanée de la photo et de sa catégorie.
      setState(() {
        _imageUrl = url;
        _categoryController.text = category;
        _status = 'Catégorie détectée : $category';
      });

      _showMessage('Catégorie détectée : $category');
    } catch (e) {
      debugPrint('Erreur IA ou Cloudinary : $e');

      if (!mounted) return;

      setState(() {
        _status = 'Échec du traitement de la photo';
      });

      _showMessage(
        'Impossible de traiter la photo. Réessayez.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
          _isAnalyzing = false;
        });
      }
    }
  }

  // Enregistrement du vêtement dans Firestore.
  Future<void> _save() async {
    if (_isBusy || !_formKey.currentState!.validate()) {
      return;
    }

    if (_imageUrl.isEmpty ||
        _categoryController.text.isEmpty) {
      _showMessage(
        'Veuillez sélectionner et analyser une photo',
        error: true,
      );

      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      _showMessage(
        'Vous devez être connecté',
        error: true,
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() => _isSaving = true);

    try {
      final clothing = Clothing(
        id: widget.clothing?.id ?? '',
        title: _titleController.text.trim(),
        category: _categoryController.text.trim(),
        size: _sizeController.text.trim(),
        brand: _brandController.text.trim(),
        price: int.parse(
          _priceController.text.trim(),
        ).toDouble(),
        imageUrl: _imageUrl,
        ownerId: widget.clothing?.ownerId ?? user.uid,
      );

      if (_isEditing) {
        await _service.updateClothing(clothing);
      } else {
        await _service.addClothing(clothing);
      }

      if (!mounted) return;

      _showMessage(
        _isEditing
            ? 'Vêtement modifié avec succès'
            : 'Vêtement ajouté avec succès',
      );

      Navigator.pop(context);
    } catch (e) {
      debugPrint('Erreur enregistrement : $e');

      _showMessage(
        'Impossible d’enregistrer le vêtement',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

    @override
  void dispose() {
     _titleController.dispose();
    _categoryController.dispose();
    _sizeController.dispose();
    _brandController.dispose();
    _priceController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 72,
        title: const Text('MIAGED'),
        leading: IconButton(
          tooltip: 'Retour au profil',
          onPressed: _isBusy
              ? null
              : () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),

   body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(
      horizontal: 24,
          vertical: 32,
               ),

        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 1150,
            ),

            child: Form(
              key: _formKey,

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    _isEditing
                        ? 'Modifier un vêtement'
                        : 'Ajouter un vêtement',

                    style: const TextStyle(
                      color: _textColor,
                      fontSize: 32,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 8),

                  const Text(
              'Donnez une seconde vie à vos vêtements.',
                    style: TextStyle(
                      color: _secondaryText,
                          fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 30),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Présentation responsive.
                      if (constraints.maxWidth >= 850) {
                        return Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [
                            Expanded(
                              flex: 4,
                              child: _buildPhotoCard(),
                            ),

                            const SizedBox(width: 28),

                            Expanded(
                              flex: 5,
                              child: _buildFormCard(),
                            ),
                          ],
                        );
                      }

                      return Column(
                        children: [
                          _buildPhotoCard(),

                          const SizedBox(height: 24),

                          _buildFormCard(),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // Carte dédiée à la photo et à la classification IA.
  Widget _buildPhotoCard() {
    return _buildPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          _sectionTitle(
            Icons.photo_camera_outlined,
            'Photo du vêtement',
          ),

          const SizedBox(height: 22),

          _buildPhotoPreview(),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 52,

            child: OutlinedButton.icon(
              onPressed: _isBusy ? null : _pickImage,

              icon: const Icon(
                Icons.photo_library_outlined,
              ),

              label: Text(
                _imageUrl.isEmpty
                    ? 'Choisir une photo'
                    : 'Changer la photo',
              ),
            ),
          ),

          const SizedBox(height: 10),

          const Center(
            child: Text(
              'Image de 5 Mo maximum',
              style: TextStyle(
                color: _secondaryText,
                fontSize: 12,
              ),
            ),
          ),

          const SizedBox(height: 24),

          _buildAiStatus(),
        ],
      ),
    );
  }

  Widget _buildPhotoPreview() {
    return Container(
      width: double.infinity,
      height: 330,
      clipBehavior: Clip.antiAlias,

      decoration: BoxDecoration(
        color: const Color(0xFFF0F5F5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderColor),
      ),

      child: _isUploading || _isAnalyzing
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),

                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,

                  children: [
                    const CircularProgressIndicator(
                      color: _primary,
                    ),

                    const SizedBox(height: 20),

                    Text(
                      _status,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: _primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : _imageUrl.isEmpty
              ? _buildEmptyPhoto()
              : Image.network(
                  _imageUrl,
                  fit: BoxFit.contain,

                  errorBuilder: (context, error, stackTrace) {
                    return const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        size: 64,
                        color: _secondaryText,
                      ),
                    );
                  },
                ),
    );
  }

  Widget _buildEmptyPhoto() {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(20),

        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,

          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 70,
              color: _primary,
            ),

            SizedBox(height: 18),

            Text(
              'Ajoutez votre photo',
              style: TextStyle(
                color: _textColor,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 8),

            Text(
              'Choisissez une photo claire du vêtement.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: _secondaryText,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Présentation de la catégorie détectée automatiquement.
  Widget _buildAiStatus() {
    final hasCategory = _categoryController.text.isNotEmpty;

  final processing = _isAnalyzing || _isUploading;
    final hasError = _status.startsWith('Échec');

    final detected =
        hasCategory && !processing && !hasError;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),

      decoration: BoxDecoration(
        color: hasError
            ? const Color(0xFFFFEEEE)
            : _lightTeal,

           borderRadius: BorderRadius.circular(16),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Row(
            children: [
              Icon(
                Icons.auto_awesome,
                color: _primary,
                size: 22,
              ),

              SizedBox(width: 10),

           Expanded(
                child: Text(
                  'Détection intelligente',

                  style: TextStyle(
                color: _primary,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

       const Text(
            'Notre modèle TensorFlow identifie automatiquement '
            'la catégorie de votre vêtement.',
      style: TextStyle(
              color: _secondaryText,
           fontSize: 13,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
            ),

                child: Row(
              children: [
           Expanded(
                 child: Text(
                    hasError
                        ? 'Analyse impossible'
                    : processing
                            ? _status
                       : detected
                                ? _categoryController.text
                                  : 'En attente d’une photo',

                style: TextStyle(
                      color: hasError
                          ? Colors.red
                          : detected
                              ? _primary
                              : _secondaryText,

                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                Icon(
                  hasError
                      ? Icons.error_outline
                      : detected
                          ? Icons.check_circle_outline
                          : Icons.info_outline,

                  color: hasError
                      ? Colors.red
                      : detected
                          ? _primary
                          : _secondaryText,

                  size: 20,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Carte contenant les informations du vêtement.
  Widget _buildFormCard() {
    return _buildPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          _sectionTitle(
            Icons.checkroom_outlined,
            'Informations du vêtement',
          ),

          const Divider(height: 36),

          _field(
            'Titre',
            'Exemple : Blazer beige',
            _titleController,
            Icons.title_rounded,
          ),

          const SizedBox(height: 20),

          _buildCategoryField(),

          const SizedBox(height: 20),

          LayoutBuilder(
            builder: (context, constraints) {
              final sizeField = _field(
                'Taille',
                'Exemple : M',
                _sizeController,
                Icons.straighten_outlined,
              );

              final brandField = _field(
                'Marque',
                'Exemple : Zara',
                _brandController,
                Icons.label_outline,
              );

              if (constraints.maxWidth >= 400) {
                return Row(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [
                    Expanded(child: sizeField),

                    const SizedBox(width: 16),

                    Expanded(child: brandField),
                  ],
                );
              }

              return Column(
                children: [
                  sizeField,

                  const SizedBox(height: 20),

                  brandField,
                ],
              );
            },
          ),

          const SizedBox(height: 20),

          _buildPriceField(),

          const Divider(height: 40),

               SizedBox(
            width: double.infinity,
            height: 56,

            child: FilledButton.icon(
                  onPressed: _isBusy ? null : _save,

              icon: _isSaving
                  ? const SizedBox(
                      width: 20,
                      height: 20,

                      child: CircularProgressIndicator(
                             strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
              : const Icon(Icons.check_rounded),

              label: Text(
                _isSaving
                    ? 'Enregistrement...'
                    : 'Valider',
                 ),
            ),
             ),
        ],
      ),
    );
  }

       Widget _buildCategoryField() {
    return Column(


      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _fieldLabel('Catégorie'),

        const SizedBox(height: 8),

        TextFormField(
          controller: _categoryController,
          readOnly: true,

            decoration: const InputDecoration(
            hintText: 'Détection automatique',
            prefixIcon: Icon(Icons.auto_awesome),
            suffixIcon: Icon(Icons.lock_outline),
            fillColor: Color(0xFFF0F5F5),
          ),

          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Importez une photo pour détecter la catégorie';
            }

            return null;
          },
        ),

        const SizedBox(height: 8),

     const Text(
          'Ce champ est automatiquement renseigné par l’IA.',
          style: TextStyle(
            color: _secondaryText,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

 Widget _buildPriceField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _fieldLabel('Prix'),

        const SizedBox(height: 8),

        TextFormField(
            controller: _priceController,
          enabled: !_isBusy,
           keyboardType: TextInputType.number,

          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
          ],

              decoration: const InputDecoration(
            hintText: 'Exemple : 350',
            suffixText: 'DH',
            prefixIcon: Icon(Icons.payments_outlined),
          ),

          validator: (value) {
            final text = value ?? '';


               if (!RegExp(r'^[0-9]+$').hasMatch(text)) {
              return 'Saisissez uniquement des chiffres';
            }

            final price = int.tryParse(text);

                if (price == null || price <= 0) {
              return 'Saisissez un prix valide';
            }

            return null;
          },
        ),
      ],
    );
  }

  Widget _field(
    String label,
    String hint,
    TextEditingController controller,
    IconData icon,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        _fieldLabel(label),

        const SizedBox(height: 8),

        TextFormField(
          controller: controller,
          enabled: !_isBusy,

              decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon),
            ),

          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Ce champ est obligatoire';
            }

            return null;
          },
        ),
      ],
    );
  }

     Widget _fieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
     
        color: _textColor,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

       Widget _sectionTitle(IconData icon, String title) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,

          decoration: BoxDecoration(
            color: _lightTeal,
            borderRadius: BorderRadius.circular(12),
          ),

          child: Icon(
            icon,
            color: _primary,
            size: 23,
          ),
        ),

       
       
          const SizedBox(width: 12),

        Expanded(
          child: Text(
            title,

            style: const TextStyle(
              color: _textColor,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPanel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: _borderColor),

            boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),

          child: child,
    );
  }
}