import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/clothing.dart';
import '../services/cart_service.dart';

class ClothingDetailScreen extends StatefulWidget {
  final Clothing clothing;

  const ClothingDetailScreen({
    super.key,
    required this.clothing,
  });

  @override
  State<ClothingDetailScreen> createState() =>
      _ClothingDetailScreenState();
}

class _ClothingDetailScreenState
    extends State<ClothingDetailScreen> {
  static const Color _primary = Color(0xFF007F80);
  static const Color _textColor = Color(0xFF172D30);
  static const Color _secondaryText = Color(0xFF687E80);

  final CartService _cartService = CartService();

  bool _isLoading = false;

  // Ajout au panier personnel avec gestion des quantités.
  Future<void> _addToCart() async {
    if (_isLoading) return;

    if (FirebaseAuth.instance.currentUser == null) {
      _showMessage(
        'Vous devez être connecté',
        isError: true,
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      await _cartService.addToCart(widget.clothing);

      if (!mounted) return;

      _showMessage('Article ajouté au panier');
    } catch (e) {
      debugPrint('Erreur panier : $e');

      if (!mounted) return;

      _showMessage(
        'Impossible d’ajouter cet article',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(
    String message, {
    bool isError = false,
  }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isError ? Colors.red : _primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        toolbarHeight: 72,
        title: const Text('MIAGED'),
        leadingWidth: 64,
        leading: IconButton(
          tooltip: 'Retour au catalogue',
          onPressed: _isLoading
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

            child: LayoutBuilder(
              builder: (context, constraints) {
                // Disposition adaptée aux ordinateurs et mobiles.
                final isDesktop =
                    constraints.maxWidth >= 800;

                if (isDesktop) {
                  return Row(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _buildImage(),
                      ),

                      const SizedBox(width: 40),

                      Expanded(
                        flex: 4,
                        child: _buildInformation(),
                      ),
                    ],
                  );
                }

                return Column(
                  children: [
                    _buildImage(),

                    const SizedBox(height: 24),

                    _buildInformation(),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE5ECEC),
        ),
      ),

      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),

        child: AspectRatio(
          aspectRatio: 4 / 5,

          child: Image.network(
            widget.clothing.imageUrl,
            fit: BoxFit.contain,

            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 80,
                  color: Color(0xFF879899),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildInformation() {
    final clothing = widget.clothing;

    return Container(
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFE5ECEC),
        ),

        boxShadow: const [
          BoxShadow(
            color: Color(0x08000000),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),

            decoration: BoxDecoration(
              color: const Color(0xFFE5F4F3),
              borderRadius: BorderRadius.circular(30),
            ),

            child: Text(
              clothing.category.toUpperCase(),

              style: const TextStyle(
                color: _primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            clothing.title,
            style: const TextStyle(
              color: _textColor,
              fontSize: 32,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            clothing.brand,
            style: const TextStyle(
              color: _secondaryText,
              fontSize: 17,
            ),
          ),

          const SizedBox(height: 24),

          Text(
            '${clothing.price.toStringAsFixed(2)} DH',
            style: const TextStyle(
              color: _primary,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),

          const Divider(height: 40),

          const Text(
            'Informations du vêtement',
            style: TextStyle(
              color: _textColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          _information(
            Icons.category_outlined,
            'Catégorie',
            clothing.category,
          ),

          _information(
            Icons.straighten_outlined,
            'Taille',
            clothing.size,
          ),

          _information(
            Icons.local_offer_outlined,
            'Marque',
            clothing.brand,
          ),

          const Divider(height: 40),

          SizedBox(
            width: double.infinity,
            height: 56,

            child: FilledButton.icon(
              onPressed: _isLoading ? null : _addToCart,

              icon: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(
                      Icons.shopping_cart_outlined,
                    ),

              label: Text(
                _isLoading
                    ? 'Ajout en cours...'
                    : 'Ajouter au panier',
              ),
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 52,

            child: OutlinedButton.icon(
              onPressed: _isLoading
                  ? null
                  : () => Navigator.pop(context),

              icon: const Icon(
                Icons.arrow_back_rounded,
              ),

              label: const Text('Retour'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _information(
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),

      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,

            decoration: BoxDecoration(
              color: const Color(0xFFE5F4F3),
              borderRadius: BorderRadius.circular(12),
            ),

            child: Icon(
              icon,
              color: _primary,
              size: 21,
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: _secondaryText,
                fontSize: 15,
              ),
            ),
          ),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: _textColor,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}