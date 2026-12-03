import 'package:flutter/material.dart';

import '../models/clothing.dart';
import '../services/clothing_service.dart';
import 'clothing_form_screen.dart';

class ManageClothesScreen extends StatefulWidget {
  const ManageClothesScreen({super.key});

  @override
  State<ManageClothesScreen> createState() =>
      _ManageClothesScreenState();
}

class _ManageClothesScreenState
    extends State<ManageClothesScreen> {
  final ClothingService _service = ClothingService();

  late final Stream<List<Clothing>> _clothesStream;

  final Set<String> _deletingItems = {};

  @override
  void initState() {
    super.initState();
    _clothesStream = _service.getClothes();
  }

  void _openForm({Clothing? clothing}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ClothingFormScreen(
          clothing: clothing,
        ),
      ),
    );
  }

  // Confirmation avant toute suppression définitive.
  Future<void> _deleteClothing(Clothing clothing) async {
    if (_deletingItems.contains(clothing.id)) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer le vêtement'),
        content: Text(
          'Voulez-vous supprimer "${clothing.title}" ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _deletingItems.add(clothing.id));

    try {
      await _service.deleteClothing(clothing.id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Vêtement supprimé'),
        ),
      );
    } catch (e) {
      debugPrint('Erreur suppression : $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de supprimer le vêtement'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _deletingItems.remove(clothing.id));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            height: 50,
            child: FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Ajouter un vêtement'),
            ),
          ),
        ),

        Expanded(
          child: StreamBuilder<List<Clothing>>(
            stream: _clothesStream,
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return const Center(
                  child: Text('Erreur de chargement'),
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
                  final deleting =
                      _deletingItems.contains(clothing.id);

                  return Card(
                    key: ValueKey(clothing.id),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(12),
                            child: Image.network(
                              clothing.imageUrl,
                              width: 90,
                              height: 90,
                              fit: BoxFit.cover,
                              errorBuilder:
                                  (context, error, stackTrace) {
                                return const SizedBox(
                                  width: 90,
                                  height: 90,
                                  child: Icon(
                                    Icons.image_not_supported,
                                    size: 40,
                                  ),
                                );
                              },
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
                                Text(clothing.brand),
                                Text('Taille : ${clothing.size}'),

                                const SizedBox(height: 6),

                                Text(
                                  '${clothing.price.toStringAsFixed(2)} DH',
                                  style: const TextStyle(
                                    color: Colors.teal,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          IconButton(
                            tooltip: 'Modifier',
                            onPressed: deleting
                                ? null
                                : () => _openForm(
                                      clothing: clothing,
                                    ),
                            icon: const Icon(
                              Icons.edit_outlined,
                              color: Colors.teal,
                            ),
                          ),

                          IconButton(
                            tooltip: 'Supprimer',
                            onPressed: deleting
                                ? null
                                : () => _deleteClothing(clothing),
                            icon: const Icon(
                              Icons.delete_outline,
                              color: Colors.red,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}