import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_11/data/product_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('getProducts returns one product from mocked page response', () async {
    final productMap = jsonDecode(
      File('test/fixtures/product.json').readAsStringSync(),
    ) as Map<String, dynamic>;

    final pageBody = jsonEncode({
      'products': [productMap],
      'total': 1,
      'skip': 0,
      'limit': 20,
    });

    final client = MockClient((request) async {
      expect(request.url.path, '/products');
      return http.Response(pageBody, 200);
    });

    final api = ProductApi(client: client);
    final page = await api.getProducts();

    expect(page.total, 1);
    expect(page.products, hasLength(1));
    expect(page.products.first.title, 'Essence Mascara Lash Princess');
  });

  test('getProduct throws ApiException on 404 response', () async {
    final client = MockClient((request) async {
      return http.Response('{"message": "Product not found"}', 404);
    });

    final api = ProductApi(client: client);

    expect(
      () => api.getProduct(999),
      throwsA(isA<ApiException>()),
    );
  });
}