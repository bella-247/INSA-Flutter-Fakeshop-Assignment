import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class OrdersNotifier extends StateNotifier<List<Map<String, dynamic>>> {
  OrdersNotifier() : super(_defaultOrders) {
    _loadOrders();
  }

  static const String _ordersKey = 'order_history_list';

  static final List<Map<String, dynamic>> _defaultOrders = [
    {
      'orderId': 'ORD-2024-0081',
      'date': 'Jul 28, 2024',
      'total': 129.99,
      'status': 'Delivered',
      'itemCount': 3,
      'items': [
        {
          'title': 'Fjallraven - Foldsack No. 1 Backpack',
          'image':
              'https://images.unsplash.com/photo-1577302464047-18c9e9f9435e',
          'price': 109.95,
          'qty': 1,
        },
        {
          'title': 'Mens Casual Premium Slim Fit T-Shirts',
          'image':
              'https://img.rocket.new/generatedImages/rocket_gen_img_100d67d93-1773162760177.png',
          'price': 22.3,
          'qty': 2,
        },
      ],
    },
    {
      'orderId': 'ORD-2024-0074',
      'date': 'Jul 14, 2024',
      'total': 55.99,
      'status': 'Shipped',
      'itemCount': 1,
      'items': [
        {
          'title': 'Mens Cotton Jacket',
          'image': 'https://fakestoreapi.com/img/71li-ujtlUL._AC_UX679_.jpg',
          'price': 55.99,
          'qty': 1,
        },
      ],
    },
    {
      'orderId': 'ORD-2024-0065',
      'date': 'Jun 30, 2024',
      'total': 198.50,
      'status': 'Delivered',
      'itemCount': 4,
      'items': [
        {
          'title': "John Hardy Women's Legends Naga Gold Ring",
          'image':
              'https://fakestoreapi.com/img/71pWzhdJNwL._AC_UL640_FMwebp_QL65_.jpg',
          'price': 695.0,
          'qty': 1,
        },
      ],
    },
    {
      'orderId': 'ORD-2024-0058',
      'date': 'Jun 12, 2024',
      'total': 39.99,
      'status': 'Cancelled',
      'itemCount': 2,
      'items': [
        {
          'title': 'Solid Gold Petite Micropave',
          'image':
              'https://images.unsplash.com/photo-1634957975483-17a583180cbf',
          'price': 168.0,
          'qty': 1,
        },
      ],
    },
    {
      'orderId': 'ORD-2024-0041',
      'date': 'May 22, 2024',
      'total': 9.85,
      'status': 'Delivered',
      'itemCount': 1,
      'items': [
        {
          'title': 'WD 2TB Elements Portable External Hard Drive',
          'image':
              'https://img.rocket.new/generatedImages/rocket_gen_img_11bf5362c-1785656989437.png',
          'price': 64.0,
          'qty': 1,
        },
      ],
    },
  ];

  Future<void> _loadOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_ordersKey);
    if (!mounted) return;
    if (jsonStr != null) {
      try {
        final List<dynamic> decoded = json.decode(jsonStr);
        if (mounted) {
          state = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
        }
        return;
      } catch (_) {}
    }
  }

  Future<void> _saveOrders() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_ordersKey, json.encode(state));
  }

  void addOrder(Map<String, dynamic> newOrder) {
    state = [newOrder, ...state];
    _saveOrders();
  }
}

final ordersProvider =
    StateNotifierProvider<OrdersNotifier, List<Map<String, dynamic>>>((ref) {
  return OrdersNotifier();
});

final selectedOrderFilterProvider = StateProvider<String>((ref) => 'All');

final filteredOrdersProvider = Provider<List<Map<String, dynamic>>>((ref) {
  final orders = ref.watch(ordersProvider);
  final filter = ref.watch(selectedOrderFilterProvider);
  if (filter == 'All') return orders;
  return orders.where((o) => o['status'] == filter).toList();
});
