import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:fakeshop/features/carts/presentation/providers/cart_provider.dart';
import 'package:fakeshop/features/carts/presentation/providers/orders_provider.dart';
import 'package:fakeshop/routes/app_routes.dart';
import 'package:fakeshop/theme/app_theme.dart';
import '../cart_screen/widgets/cart_empty_state_widget.dart';
import './widgets/checkout_section_header_widget.dart';
import './widgets/checkout_order_summary_widget.dart';
import './widgets/checkout_shipping_form_widget.dart';
import './widgets/checkout_payment_section_widget.dart';
import './widgets/checkout_bottom_bar_widget.dart';
import './widgets/order_success_view_widget.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  final List<Map<String, dynamic>>? cartItems;

  const CheckoutScreen({super.key, this.cartItems});

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();

  // Address fields
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  final _zipController = TextEditingController();

  // Payment
  int _selectedPayment = 0; // 0=card, 1=paypal, 2=cod
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  bool _isPlacingOrder = false;
  bool _orderPlaced = false;
  late String _generatedOrderId;

  List<Map<String, dynamic>> get _items {
    if (widget.cartItems != null && widget.cartItems!.isNotEmpty) {
      return widget.cartItems!;
    }
    final currentCart = ref.watch(cartProvider);
    return currentCart.map((e) => e.toJson()).toList();
  }

  double get _subtotal => _items.fold(
    0.0,
    (sum, item) =>
        sum +
        (item['price'] as num).toDouble() *
            ((item['quantity'] ?? item['qty'] ?? 1) as int),
  );

  double get _shipping => _subtotal > 100 ? 0 : 5.99;
  double get _total => _subtotal + _shipping;

  @override
  void initState() {
    super.initState();
    _generatedOrderId =
        'ORD-2024-${(DateTime.now().millisecondsSinceEpoch % 9000 + 1000)}';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _zipController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isPlacingOrder = true);
    await Future.delayed(const Duration(milliseconds: 1000));

    final newOrder = {
      'orderId': _generatedOrderId,
      'date': 'Today',
      'total': _total,
      'status': 'Shipped',
      'itemCount': _items.length,
      'items': _items,
    };

    ref.read(ordersProvider.notifier).addOrder(newOrder);
    ref.read(cartProvider.notifier).clearCart();

    setState(() {
      _isPlacingOrder = false;
      _orderPlaced = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_orderPlaced) {
      return OrderSuccessViewWidget(
        orderId: _generatedOrderId,
        total: _total,
        onContinue: () => context.go(AppRoutes.productsListingScreen),
        onViewOrders: () => context.go(AppRoutes.orderHistoryScreen),
      );
    }

    if (_items.isEmpty) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundLight,
        appBar: AppBar(
          backgroundColor: AppTheme.backgroundLight,
          elevation: 0,
          scrolledUnderElevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
            color: AppTheme.textPrimary,
            onPressed: () => context.pop(),
          ),
          title: Text(
            'Checkout',
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          centerTitle: false,
        ),
        body: CartEmptyStateWidget(
          onShopNow: () => context.go(AppRoutes.productsListingScreen),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundLight,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          color: AppTheme.textPrimary,
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Checkout',
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        centerTitle: false,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          children: [
            const CheckoutSectionHeaderWidget(
              title: 'Order Summary',
              icon: Icons.receipt_long_rounded,
            ),
            const SizedBox(height: 10),
            CheckoutOrderSummaryWidget(
              items: _items,
              subtotal: _subtotal,
              shipping: _shipping,
              total: _total,
            ),
            const SizedBox(height: 20),
            const CheckoutSectionHeaderWidget(
              title: 'Delivery Address',
              icon: Icons.location_on_rounded,
            ),
            const SizedBox(height: 10),
            CheckoutShippingFormWidget(
              nameController: _nameController,
              phoneController: _phoneController,
              addressController: _addressController,
              cityController: _cityController,
              zipController: _zipController,
            ),
            const SizedBox(height: 20),
            const CheckoutSectionHeaderWidget(
              title: 'Payment Method',
              icon: Icons.payment_rounded,
            ),
            const SizedBox(height: 10),
            CheckoutPaymentSectionWidget(
              selected: _selectedPayment,
              onChanged: (v) => setState(() => _selectedPayment = v),
              cardNumberController: _cardNumberController,
              expiryController: _expiryController,
              cvvController: _cvvController,
            ),
          ],
        ),
      ),
      bottomNavigationBar: CheckoutBottomBarWidget(
        total: _total,
        isLoading: _isPlacingOrder,
        onPlaceOrder: _placeOrder,
      ),
    );
  }
}
