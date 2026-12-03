import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/search_bloc.dart';
import '../cubit/details_cubit.dart';
import '../cubit/products_cubit.dart';
import '../data/product_api.dart';
import '../widgets/product_tile.dart';
import 'details_screen.dart';
import '../bloc/search_screen.dart';

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  void _openDetails(BuildContext context, int id, String title) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (c) => DetailsCubit(c.read<ProductApi>())..load(id),
          child: DetailsScreen(productId: id, title: title),
        ),
      ),
    );
  }

  void _openSearch(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => BlocProvider(
          create: (c) => SearchBloc(c.read<ProductApi>()),
          child: const SearchScreen(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () => _openSearch(context),
          ),
        ],
      ),
      body: BlocBuilder<ProductsCubit, ProductsState>(
        builder: (context, state) => switch (state) {
          ProductsLoading() => const Center(child: CircularProgressIndicator()),
          ProductsError(:final message) => Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(message, textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => context.read<ProductsCubit>().load(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            ),
          ProductsLoaded(
            :final products,
            :final total,
            :final hasMore,
            :final isLoadingMore,
          ) =>
            RefreshIndicator(
              onRefresh: () => context.read<ProductsCubit>().load(),
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                itemCount: products.length + (hasMore ? 1 : 0),
                itemBuilder: (context, i) {
                  if (i < products.length) {
                    final product = products[i];
                    return ProductTile(
                      product,
                      onTap: () => _openDetails(
                        context,
                        product.id,
                        product.title,
                      ),
                    );
                  }

                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: isLoadingMore
                          ? const CircularProgressIndicator()
                          : TextButton(
                              onPressed: () =>
                                  context.read<ProductsCubit>().loadMore(),
                              child: Text(
                                'Load more (${products.length} of $total)',
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
        },
      ),
    );
  }
}