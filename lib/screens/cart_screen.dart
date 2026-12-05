import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../services/cart_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  static const Color _primary = Color(0xFF007F80);
  static const Color _textColor = Color(0xFF172D30);
  static const Color _secondaryText = Color(0xFF687E80);
  static const Color _lightTeal = Color(0xFFE5F4F3);
  static const Color _borderColor = Color(0xFFE5ECEC);

  final CartService _cartService = CartService();

  late final Stream<List<CartItem>> _cartStream;

  // Empêche les modifications simultanées du même article.
  final Set<String> _busyItems = {};

  @override
  void initState() {
    super.initState();
    _cartStream = _cartService.getCartItems();
  }

  Future<void> _performAction(
    String id,
    Future<void> Function() action,
  ) async {
    if (_busyItems.contains(id)) return;

    setState(() => _busyItems.add(id));

    try {
      await action();
    } catch (e) {
      debugPrint('Erreur panier : $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Impossible de modifier cet article',
          ),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _busyItems.remove(id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CartItem>>(
      stream: _cartStream,

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Erreur lors du chargement du panier',
            ),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final items = snapshot.data ?? [];

        // Calcul automatique des quantités et du total.
        final total = items.fold<double>(
          0.0,
          (sum, item) => sum + item.subtotal,
        );

        final totalQuantity = items.fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 32,
          ),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1250,
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  _buildHeader(totalQuantity),

                  const SizedBox(height: 30),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      // Deux colonnes sur ordinateur.
                      if (constraints.maxWidth >= 900) {
                        return Row(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,

                          children: [
                            Expanded(
                              flex: 7,
                              child: _buildItems(items),
                            ),

                            const SizedBox(width: 28),

                            Expanded(
                              flex: 4,
                              child: _buildSummary(
                                items,
                                totalQuantity,
                                total,
                              ),
                            ),
                          ],
                        );
                      }

                      // Disposition verticale sur mobile.
                      return Column(
                        children: [
                          _buildItems(items),

                          const SizedBox(height: 24),

                          _buildSummary(
                            items,
                            totalQuantity,
                            total,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(int totalQuantity) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        const Text(
          'Mon panier',
          style: TextStyle(
            color: _textColor,
            fontSize: 32,
            fontWeight: FontWeight.w800,
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Retrouvez vos coups de cœur.',
          style: TextStyle(
            color: _secondaryText,
            fontSize: 16,
          ),
        ),

        const SizedBox(height: 18),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 8,
          ),

          decoration: BoxDecoration(
            color: _lightTeal,
            borderRadius: BorderRadius.circular(30),
          ),

          child: Row(
            mainAxisSize: MainAxisSize.min,

            children: [
              const Icon(
                Icons.shopping_bag_outlined,
                color: _primary,
                size: 18,
              ),

              const SizedBox(width: 8),

              Text(
                '$totalQuantity article(s) dans votre panier',
                style: const TextStyle(
                  color: _primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildItems(List<CartItem> items) {
    if (items.isEmpty) {
      return _buildEmptyCart();
    }

    return Column(
      children: [
        for (final item in items)
          Padding(
            key: ValueKey(item.id),
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildCartItem(item),
          ),
      ],
    );
  }

  Widget _buildCartItem(CartItem item) {
    final clothing = item.clothing;
    final isBusy = _busyItems.contains(item.id);

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _borderColor),

        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),

      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 420;

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(14),

                child: Container(
                  width: compact ? 75 : 130,
                  height: compact ? 105 : 170,
                  color: const Color(0xFFF0F3F3),

                  child: Image.network(
                    clothing.imageUrl,
                    fit: BoxFit.cover,

                    errorBuilder: (context, error, stackTrace) {
                      return const Center(
                        child: Icon(
                          Icons.image_not_supported_outlined,
                          color: _secondaryText,
                          size: 36,
                        ),
                      );
                    },
                  ),
                ),
              ),

              SizedBox(width: compact ? 12 : 22),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,

                  children: [
                    Text(
                      clothing.title,

                      style: TextStyle(
                        color: _textColor,
                        fontSize: compact ? 16 : 21,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 7),

                    Text(
                      '${clothing.brand} • Taille ${clothing.size}',
                      style: const TextStyle(
                        color: _secondaryText,
                        fontSize: 14,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Text(
                      '${clothing.price.toStringAsFixed(2)} DH / unité',

                      style: const TextStyle(
                        color: _secondaryText,
                        fontSize: 13,
                      ),
                    ),

                    const SizedBox(height: 16),

                    _buildQuantitySelector(item, isBusy),

                    const SizedBox(height: 14),

                    Text(
                      '${item.subtotal.toStringAsFixed(2)} DH',

                      style: TextStyle(
                        color: _primary,
                        fontSize: compact ? 18 : 23,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),

              // Suppression complète de l'article.
              IconButton(
                tooltip: 'Retirer du panier',

                onPressed: isBusy
                    ? null
                    : () => _performAction(
                          item.id,
                          () => _cartService.removeFromCart(
                            item.id,
                          ),
                        ),

                icon: const Icon(
                  Icons.close_rounded,
                  color: Color(0xFFC75252),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildQuantitySelector(
    CartItem item,
    bool isBusy,
  ) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,

      children: [
        IconButton.outlined(
          tooltip: 'Diminuer la quantité',

          style: IconButton.styleFrom(
            foregroundColor: _primary,
            side: const BorderSide(
              color: Color(0xFFD8E3E3),
            ),
            minimumSize: const Size(40, 40),
          ),

          onPressed: isBusy || item.quantity <= 1
              ? null
              : () => _performAction(
                    item.id,
                    () => _cartService.decreaseQuantity(
                      item.id,
                    ),
                  ),

          icon: const Icon(
            Icons.remove_rounded,
            size: 18,
          ),
        ),

        SizedBox(
          width: 32,

          child: Text(
            '${item.quantity}',
            textAlign: TextAlign.center,

            style: const TextStyle(
              color: _textColor,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        IconButton.filled(
          tooltip: 'Augmenter la quantité',

          style: IconButton.styleFrom(
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(40, 40),
          ),

          onPressed: isBusy
              ? null
              : () => _performAction(
                    item.id,
                    () => _cartService.increaseQuantity(
                      item.id,
                    ),
                  ),

          icon: const Icon(
            Icons.add_rounded,
            size: 18,
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(
    List<CartItem> items,
    int totalQuantity,
    double total,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor),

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
          const Text(
            'Récapitulatif',

            style: TextStyle(
              color: _textColor,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),

          const Divider(height: 36),

          _summaryRow(
            'Nombre d’articles',
            '$totalQuantity',
          ),

          const SizedBox(height: 16),

          // Récapitulatif des sous-totaux.
          for (final item in items)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),

              child: _summaryRow(
                '${item.clothing.title} × ${item.quantity}',
                '${item.subtotal.toStringAsFixed(2)} DH',
              ),
            ),

          const Divider(height: 32),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),

            decoration: BoxDecoration(
              color: _lightTeal,
              borderRadius: BorderRadius.circular(16),
            ),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                const Text(
                  'Total général',

                  style: TextStyle(
                    color: _primary,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),

                const SizedBox(height: 10),

                Text(
                  '${total.toStringAsFixed(2)} DH',

                  style: const TextStyle(
                    color: _primary,
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Row(
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: _primary,
                size: 20,
              ),

              SizedBox(width: 10),

              Expanded(
                child: Text(
                  'Votre panier personnel',

                  style: TextStyle(
                    color: _secondaryText,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(
    String label,
    String value,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Expanded(
          child: Text(
            label,

            style: const TextStyle(
              color: _secondaryText,
              fontSize: 14,
            ),
          ),
        ),

        const SizedBox(width: 12),

        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,

            style: const TextStyle(
              color: _textColor,
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyCart() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 65,
      ),

      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _borderColor),
      ),

      child: Column(
        children: [
          Container(
            width: 100,
            height: 100,

            decoration: const BoxDecoration(
              color: _lightTeal,
              shape: BoxShape.circle,
            ),

            child: const Icon(
              Icons.shopping_cart_outlined,
              color: _primary,
              size: 48,
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Votre panier est vide',

            style: TextStyle(
              color: _textColor,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Découvrez notre collection et ajoutez vos vêtements préférés.',
            textAlign: TextAlign.center,

            style: TextStyle(
              color: _secondaryText,
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}