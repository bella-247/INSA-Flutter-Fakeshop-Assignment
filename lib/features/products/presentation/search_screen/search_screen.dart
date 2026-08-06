import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/features/products/data/models/product_model.dart';
import 'package:fakeshop/features/products/presentation/providers/products_provider.dart';
import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import './widgets/search_empty_widget.dart';
import './widgets/search_header_widget.dart';
import './widgets/search_no_results_widget.dart';
import './widgets/search_result_card_widget.dart';

class SearchScreen extends ConsumerStatefulWidget {
  final List<ProductModel>? allProducts;
  const SearchScreen({super.key, this.allProducts});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onChanged(String query) {
    setState(() {
      _query = query.trim();
    });
  }

  void _onClear() {
    _searchController.clear();
    setState(() {
      _query = '';
    });
  }

  List<ProductModel> _filterProducts(List<ProductModel> products) {
    if (_query.isEmpty) return [];
    final q = _query.toLowerCase();
    return products.where((p) {
      final title = p.title.toLowerCase();
      final category = p.category.toLowerCase();
      return title.contains(q) || category.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final products = widget.allProducts != null && widget.allProducts!.isNotEmpty
        ? widget.allProducts!
        : (ref.watch(productsProvider).asData?.value ?? []);

    final results = _filterProducts(products);

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            SearchHeaderWidget(
              controller: _searchController,
              query: _query,
              onChanged: _onChanged,
              onClear: _onClear,
            ),
            if (_query.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Row(
                  children: [
                    Text(
                      '${results.length} result${results.length == 1 ? '' : 's'} for "$_query"',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            Expanded(
              child: _query.isEmpty
                  ? const SearchEmptyWidget()
                  : results.isEmpty
                      ? SearchNoResultsWidget(query: _query)
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                          itemCount: results.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 8),
                          itemBuilder: (context, index) {
                            final product = results[index];
                            return SearchResultCardWidget(
                              product: product,
                              onTap: () => context.push(
                                '${AppRoutes.productsListingScreen}/detail',
                                extra: product,
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
