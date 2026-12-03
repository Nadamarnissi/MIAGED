import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/cart_service.dart';

class ClothingDetailScreen extends StatefulWidget {
  final Clothing clothing;
  final bool isAdmin;

  const ClothingDetailScreen({
    super.key,
    required this.clothing,
    this.isAdmin = false,
  });

  @override
  State<ClothingDetailScreen> createState() =>
      _ClothingDetailScreenState();
}

class _ClothingDetailScreenState
    extends State<ClothingDetailScreen> {
  final CartService _cartService = CartService();

  bool _isLoading = false;

  Future<void> _addToCart() async {
    if (_isLoading || widget.isAdmin) return;

    setState(() => _isLoading = true);

    try {
      await _cartService.addToCart(widget.clothing);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Article ajouté au panier'),
          backgroundColor: Colors.teal,
        ),
      );
    } catch (e) {
      debugPrint('Erreur panier : $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’ajouter cet article'),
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
  Widget build(BuildContext context) {
    final clothing = widget.clothing;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détail du vêtement'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox(
                    width: double.infinity,
                    height: 320,
                    child: Image.network(
                      clothing.imageUrl,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            size: 80,
                          ),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                Text(
                  clothing.title,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 16),

                _information('Catégorie', clothing.category),
                _information('Taille', clothing.size),
                _information('Marque', clothing.brand),

                const Divider(height: 32),

                Text(
                  '${clothing.price.toStringAsFixed(2)} DH',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal,
                  ),
                ),

                const SizedBox(height: 24),

                if (!widget.isAdmin)
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: _isLoading ? null : _addToCart,
                      icon: const Icon(Icons.shopping_cart_outlined),
                      label: Text(
                        _isLoading
                            ? 'Ajout en cours...'
                            : 'Ajouter au panier',
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Retour'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _information(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            '$label : ',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}