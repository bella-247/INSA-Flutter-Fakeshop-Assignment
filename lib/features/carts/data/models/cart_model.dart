class CartItemModel {
  final int productId;
  final int quantity;

  const CartItemModel({
    required this.productId,
    required this.quantity,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    return CartItemModel(
      productId: (json['productId'] as num?)?.toInt() ??
          (json['id'] as num?)?.toInt() ??
          0,
      quantity: (json['quantity'] as num?)?.toInt() ?? 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'quantity': quantity,
    };
  }

  CartItemModel copyWith({
    int? productId,
    int? quantity,
  }) {
    return CartItemModel(
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
    );
  }
}

class CartModel {
  final int id;
  final int userId;
  final String date;
  final List<CartItemModel> products;

  const CartModel({
    required this.id,
    required this.userId,
    required this.date,
    required this.products,
  });

  factory CartModel.fromJson(Map<String, dynamic> json) {
    return CartModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['userId'] as num?)?.toInt() ?? 0,
      date: json['date'] as String? ?? '',
      products: json['products'] != null && json['products'] is List
          ? (json['products'] as List)
              .map((p) => CartItemModel.fromJson(p as Map<String, dynamic>))
              .toList()
          : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'date': date,
      'products': products.map((p) => p.toJson()).toList(),
    };
  }

  CartModel copyWith({
    int? id,
    int? userId,
    String? date,
    List<CartItemModel>? products,
  }) {
    return CartModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      date: date ?? this.date,
      products: products ?? this.products,
    );
  }
}
