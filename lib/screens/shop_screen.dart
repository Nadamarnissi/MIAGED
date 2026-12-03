import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/clothing_service.dart';
import 'clothing_detail_screen.dart';

class ShopScreen extends StatefulWidget {
  final bool isAdmin;

  const ShopScreen({
    super.key,
    this.isAdmin = false,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  final ClothingService _service = ClothingService();

  late final Stream<List<Clothing>> _clothesStream;

  @override
  void initState() {
    super.initState();
    _clothesStream = _service.getClothes();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Clothing>>(
      stream: _clothesStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text(
              'Erreur lors du chargement des vêtements',
            ),
          );
        }

        if (snapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final clothes = snapshot.data ?? [];

        if (clothes.isEmpty) {
          return const Center(
            child: Text('Aucun vêtement disponible'),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: clothes.length,
          separatorBuilder: (context, index) =>
              const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final clothing = clothes[index];

            return Card(
              elevation: 2,
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                // Ouverture du détail selon le rôle utilisateur.
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ClothingDetailScreen(
                        clothing: clothing,
                        isAdmin: widget.isAdmin,
                      ),
                    ),
                  );
                },
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(12),
                        child: SizedBox(
                          width: 110,
                          height: 110,
                          child: Image.network(
                            clothing.imageUrl,
                            fit: BoxFit.cover,
                            errorBuilder:
                                (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey.shade200,
                                child: const Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 40,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                              CrossAxisAlignment.start,
                          children: [
                            Text(
                              clothing.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(clothing.brand),
                            Text('Taille : ${clothing.size}'),
                            const SizedBox(height: 8),
                            Text(
                              '${clothing.price.toStringAsFixed(2)} DH',
                              style: const TextStyle(
                                color: Colors.teal,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}