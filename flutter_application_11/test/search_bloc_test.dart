import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_11/bloc/search_bloc.dart';
import 'package:flutter_application_11/data/product_api.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  blocTest<SearchBloc, SearchState>(
    'emits [SearchLoading, SearchResults] when SearchSubmitted("phone") succeeds',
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
      return SearchBloc(ProductApi(client: client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted('phone')),
    expect: () => [
      isA<SearchLoading>(),
      isA<SearchResults>(),
    ],
  );

  blocTest<SearchBloc, SearchState>(
    'emits [SearchIdle] when SearchSubmitted("   ") has only whitespace',
    build: () {
      final client = MockClient((_) async => http.Response('{}', 200));
      return SearchBloc(ProductApi(client: client));
    },
    act: (bloc) => bloc.add(const SearchSubmitted('   ')),
    expect: () => [
      isA<SearchIdle>(),
    ],
  );
}