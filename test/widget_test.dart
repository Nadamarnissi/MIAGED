import 'package:flutter_test/flutter_test.dart';
import 'package:miaged/models/clothing.dart';

void main() {
  test('Création et vérification des données d’un vêtement', () {
    final clothing = Clothing(
      id: 'test-001',
      title: 'T-shirt classique',
      category: 'Haut',
      size: 'M',
      brand: 'Zara',
      price: 120.0,
      imageUrl: 'https://example.com/image.jpg',
      ownerId: 'test-user',
    );

    expect(clothing.title, 'T-shirt classique');
    expect(clothing.category, 'Haut');
    expect(clothing.size, 'M');
    expect(clothing.brand, 'Zara');
    expect(clothing.price, 120.0);
    expect(clothing.ownerId, 'test-user');
  });
}
