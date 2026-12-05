import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/clothing_service.dart';
import 'clothing_detail_screen.dart';

class ShopScreen extends StatefulWidget {
  const ShopScreen({super.key});

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

    class _ShopScreenState extends State<ShopScreen> {
  static const Color _primary = Color(0xFF007F80);
  static const Color _textColor = Color(0xFF172D30);
  static const Color _secondaryText = Color(0xFF687E80);

  final ClothingService _service = ClothingService();

  late final Stream<List<Clothing>> _clothesStream;
  String _selectedCategory = 'Tous';
      static const List<String> _categories = [
    'Tous',
    'Haut',
    'Pantalon',
    'Short',
    'Robe',
    'Jupe',
    'Veste',
  ];

  @override
  void initState() {
    super.initState();
    _clothesStream = _service.getClothes();
  }

  // Filtrage local par catégorie uniquement.
  List<Clothing> _filterClothes(List<Clothing> clothes) {
    if (_selectedCategory == 'Tous') {
      return clothes;
    }

    return clothes.where((clothing) {
      return clothing.category.toLowerCase() ==
          _selectedCategory.toLowerCase();
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1400),

        child: StreamBuilder<List<Clothing>>(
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
            final filteredClothes = _filterClothes(clothes);

            return LayoutBuilder(
              builder: (context, constraints) {
                // Adaptation du nombre de colonnes à l'écran.
                final width = constraints.maxWidth;

                final int columns;

                if (width >= 1100) {
                  columns = 4;
                } else if (width >= 750) {
                  columns = 3;
                } else if (width >= 340) {
                  columns = 2;
                } else {
                  columns = 1;
                }




                return CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20, 28, 20, 24,
                        ),
                        child: _buildHeader(),
                      ),
                    ),

                    SliverToBoxAdapter(
                      child: _buildCategories(),
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          20, 20, 20, 14,
                        ),
                        child: Text(
                          '${filteredClothes.length} vêtement(s)',
                          style: const TextStyle(
                            color: _secondaryText,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),

                    if (filteredClothes.isEmpty)
                      const SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.checkroom_outlined,
                                size: 64,
                                color: Color(0xFF879899),
                                   ),

                              SizedBox(height: 16),

                              Text(
                                'Aucun vêtement disponible',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(
                          16, 0, 16, 24,
                        ),

                        sliver: SliverGrid(
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 16,
                            mainAxisExtent: 310,
                          ),

                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              return _buildClothingCard(
                                filteredClothes[index],
                              );
                            },

                            childCount: filteredClothes.length,
                          ),
                        ),
                      ),
                  ],
                );
              },
             );
          },
        ),
      ),
    );
  }

  // En-tête du catalogue sans barre de recherche.
  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,

      children: [
        Text(
          'Découvrez notre collection',
          style: TextStyle(
            color: _textColor,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),

        SizedBox(height: 8),

        Text(
          'Trouvez votre prochain coup de cœur.',
          style: TextStyle(
            color: _secondaryText,
            fontSize: 15,
          ),
        ),
      ],
    );
  }

  // Filtres par catégorie.
  Widget _buildCategories() {
    return SizedBox(
      height: 48,

      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),

        itemCount: _categories.length,

        separatorBuilder: (context, index) =>
            const SizedBox(width: 8),

        itemBuilder: (context, index) {
          final category = _categories[index];
          final isSelected = _selectedCategory == category;

              return ChoiceChip(
            label: Text(category),
            selected: isSelected,
            showCheckmark: false,

            selectedColor: _primary,
            backgroundColor: Colors.white,

            labelStyle: TextStyle(
              color: isSelected ? Colors.white : _primary,
              fontWeight: FontWeight.w600,
            ),

            side: BorderSide(
              color: isSelected
                  ? _primary
                  : const Color(0xFFD8E3E3),
            ),

            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),

            padding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 8,
            ),

            onSelected: (_) {
              setState(() {
                _selectedCategory = category;
              });
            },
          );
        },
      ),
    );
  }

  // Carte d'un vêtement avec accès à sa page de détail.
      Widget _buildClothingCard(Clothing clothing) {
         return Card(
      key: ValueKey(clothing.id),
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,

      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ClothingDetailScreen(
                clothing: clothing,
              ),
            ),
          );
        },

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Expanded(
              child: Stack(
                fit: StackFit.expand,

                children: [
                  Container(
                    color: const Color(0xFFF0F3F3),

                    child: Image.network(
                      clothing.imageUrl,
                      fit: BoxFit.cover,

                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.image_not_supported_outlined,
                            size: 48,
                            color: Color(0xFF879899),
                          ),
                        );
                      },
                    ),
                  ),

                  Positioned(
                    top: 10,
                    left: 10,
                    right: 10,

                    child: Align(
                      alignment: Alignment.topLeft,

                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),

                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),

                        child: Text(
                          clothing.category,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,

                          style: const TextStyle(
                            color: _primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(12),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    clothing.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: _textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    '${clothing.brand} • Taille ${clothing.size}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: _secondaryText,
                      fontSize: 13,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${clothing.price.toStringAsFixed(2)} DH',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,

                          style: const TextStyle(
                            color: _primary,
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      const Icon(
                        Icons.arrow_forward_rounded,
                        color: _primary,
                        size: 20,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}