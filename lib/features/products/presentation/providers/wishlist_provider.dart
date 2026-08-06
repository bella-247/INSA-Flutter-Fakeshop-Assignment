import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:fakeshop/features/products/data/models/product_model.dart';

class WishlistNotifier extends StateNotifier<List<ProductModel>> {
  static const String _key = 'wishlist_items';

  WishlistNotifier() : super([]) {
    _loadWishlist();
  }

  Future<void> _loadWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final wishlistJson = prefs.getString(_key);
      if (wishlistJson != null && mounted) {
        final decoded = json.decode(wishlistJson) as List<dynamic>;
        state = decoded
            .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }
    } catch (_) {}
  }

  Future<void> _saveWishlist() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encoded = json.encode(state.map((e) => e.toJson()).toList());
      await prefs.setString(_key, encoded);
    } catch (_) {}
  }

  Future<void> toggleWishlist(ProductModel product) async {
    final exists = state.any((p) => p.id == product.id);
    if (exists) {
      state = state.where((p) => p.id != product.id).toList();
    } else {
      state = [...state, product];
    }
    await _saveWishlist();
  }

  Future<void> addToWishlist(ProductModel product) async {
    if (!state.any((p) => p.id == product.id)) {
      state = [...state, product];
      await _saveWishlist();
    }
  }

  Future<void> removeFromWishlist(int productId) async {
    state = state.where((p) => p.id != productId).toList();
    await _saveWishlist();
  }

  Future<void> clearWishlist() async {
    state = [];
    await _saveWishlist();
  }
}

final wishlistProvider =
    StateNotifierProvider<WishlistNotifier, List<ProductModel>>((ref) {
  return WishlistNotifier();
});

final wishlistCountProvider = Provider<int>((ref) {
  return ref.watch(wishlistProvider).length;
});

final isWishlistedProvider = Provider.family<bool, int>((ref, productId) {
  final items = ref.watch(wishlistProvider);
  return items.any((p) => p.id == productId);
});
