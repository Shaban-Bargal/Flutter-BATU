import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_project_team/data/product_model.dart';

void main() {
  final Map<String, dynamic> payload = <String, dynamic>{
    '_id': 'p1',
    'name': 'Apple 1 kg',
    'description': <String>['Crisp and juicy', 'Rich in fiber'],
    'price': 120,
    'offerPrice': 110,
    'category': 'Fruits',
    'images': <String>['https://example.com/apple.png'],
    'inStock': true,
  };

  test('maps the API payload', () {
    final ProductModel product = ProductModel.fromJson(payload);

    expect(product.id, 'p1');
    expect(product.title, 'Apple 1 kg');
    expect(product.description, 'Crisp and juicy, Rich in fiber');
    expect(product.category, 'Fruits');
    expect(product.image, 'https://example.com/apple.png');
    expect(product.price, 120);
    expect(product.offerPrice, 110);
  });

  test('shows one price: the offer price the store bills', () {
    final ProductModel product = ProductModel.fromJson(payload);

    expect(product.displayPrice, 110);
  });

  test('falls back to the catalogue price when there is no offer', () {
    final ProductModel noOffer = ProductModel.fromJson(
      <String, dynamic>{...payload, 'offerPrice': null},
    );
    final ProductModel zeroOffer = ProductModel.fromJson(
      <String, dynamic>{...payload, 'offerPrice': 0},
    );

    expect(noOffer.displayPrice, 120);
    expect(zeroOffer.displayPrice, 120);
  });

  test('copyWith gives the basket its own instance', () {
    final ProductModel catalogue = ProductModel.fromJson(payload);
    final ProductModel line = catalogue.copyWith(quantity: 3);

    expect(line.id, catalogue.id);
    expect(line.quantity, 3);
    expect(catalogue.quantity, 1);
  });
}
