import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fakeshop/core/network/api_client.dart';
import 'package:fakeshop/features/products/data/datasources/mock_products_data.dart';
import 'package:fakeshop/features/products/data/models/product_model.dart';

class ProductsNotifier extends StateNotifier<AsyncValue<List<ProductModel>>> {
  ProductsNotifier() : super(const AsyncValue.loading()) {
    fetchProducts();
  }

  Future<void> fetchProducts() async {
    state = const AsyncValue.loading();
    try {
      final response = await ApiClient().get('/products');
      if (response.statusCode == 200 && response.data != null) {
        final products = (response.data as List)
            .map((e) => ProductModel.fromJson(e as Map<String, dynamic>))
            .toList();
        state = AsyncValue.data(products);
      } else {
        _loadMock();
      }
    } catch (e, st) {
      try {
        _loadMock();
      } catch (_) {
        state = AsyncValue.error(e, st);
      }
    }
  }

  Future<void> loadProducts() => fetchProducts();

  void _loadMock() {
    final mockProducts = mockProductMaps
        .map((m) => ProductModel.fromJson(m))
        .toList();
    state = AsyncValue.data(mockProducts);
  }
}

final productsProvider =
    StateNotifierProvider<ProductsNotifier, AsyncValue<List<ProductModel>>>((ref) {
  return ProductsNotifier();
});

class CategoriesNotifier extends StateNotifier<List<String>> {
  CategoriesNotifier()
      : super([
          'All',
          'electronics',
          'jewelery',
          "men's clothing",
          "women's clothing",
        ]) {
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    try {
      final response = await ApiClient().get('/products/categories');
      if (response.statusCode == 200 && response.data != null) {
        final cats = [
          'All',
          ...(response.data as List).map((e) => e.toString()),
        ];
        state = cats;
      }
    } catch (_) {}
  }
}

final categoriesProvider =
    StateNotifierProvider<CategoriesNotifier, List<String>>((ref) {
  return CategoriesNotifier();
});

final selectedCategoryProvider = StateProvider<String>((ref) => 'All');

final searchQueryProvider = StateProvider<String>((ref) => '');

final productSearchQueryProvider = searchQueryProvider;

final filteredProductsProvider = Provider<List<ProductModel>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  return productsAsync.when(
    data: (products) {
      return products.where((p) {
        final matchesCategory =
            selectedCategory == 'All' || p.category == selectedCategory;
        final matchesSearch = searchQuery.isEmpty ||
            p.title.toLowerCase().contains(searchQuery.toLowerCase());
        return matchesCategory && matchesSearch;
      }).toList();
    },
    loading: () => [],
    error: (err, stack) => [],
  );
});

final categoryCountsProvider = Provider<Map<String, int>>((ref) {
  final productsAsync = ref.watch(productsProvider);
  final counts = <String, int>{'All': 0};

  productsAsync.whenData((products) {
    counts['All'] = products.length;
    for (final p in products) {
      final cat = p.category;
      counts[cat] = (counts[cat] ?? 0) + 1;
    }
  });

  return counts;
});
