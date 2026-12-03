import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_11/cubit/products_cubit.dart';
import 'package:flutter_application_11/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  blocTest<ProductsCubit, ProductsState>(
    'emits [ProductsLoading, ProductsLoaded] when load succeeds',
    build: () {
      final productMap = jsonDecode(
        File('test/fixtures/product.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final pageBody = jsonEncode({
        'products': [productMap],
        'total': 1,
        'skip': 0,
        'limit': 20,
      });

      final client = MockClient((_) async => http.Response(pageBody, 200));
      return ProductsCubit(ProductApi(client: client));
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<ProductsLoading>(),
      isA<ProductsLoaded>(),
    ],
  );

  blocTest<ProductsCubit, ProductsState>(
    'emits [ProductsLoading, ProductsError] when load fails',
    build: () {
      final client = MockClient((_) async => http.Response('Error', 500));
      return ProductsCubit(ProductApi(client: client));
    },
    act: (cubit) => cubit.load(),
    expect: () => [
      isA<ProductsLoading>(),
      isA<ProductsError>(),
    ],
  );
}