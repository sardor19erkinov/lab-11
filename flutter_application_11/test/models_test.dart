import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_11/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses product fixture without network', () {
    final raw = File('test/fixtures/product.json').readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;

    final product = Product.fromJson(json);

    expect(product.title, 'Essence Mascara Lash Princess');
    expect(product.price, isA<double>());
    expect(product.price, 9.99);
    expect(product.tags, hasLength(2));
    expect(product.tags, ['beauty', 'mascara']);
    expect(product.reviews, hasLength(3));
    expect(product.reviews.first.date, isA<DateTime>());
  });

  test('handles missing brand and tags without crashing', () {
    
    final map = <String, dynamic>{
      'id': 99,
      'title': 'Minimal Product',
      'price': 10, 
      'rating': 4, 
      'thumbnail': 'https://example.com/thumb.png',
      'dimensions': {'width': 1, 'height': 2, 'depth': 3},
      'reviews': <Map<String, dynamic>>[],
    };

    final product = Product.fromJson(map);

    expect(product.brand, isNull);
    expect(product.tags, isEmpty);
    expect(product.price, 10.0);
  });
}