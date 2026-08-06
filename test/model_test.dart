import 'package:flutter_test/flutter_test.dart';
import 'package:fakeshop/features/auth/data/models/login_request_model.dart';
import 'package:fakeshop/features/auth/data/models/login_response_model.dart';
import 'package:fakeshop/features/carts/data/models/cart_model.dart';
import 'package:fakeshop/features/products/data/models/product_model.dart';
import 'package:fakeshop/features/users/data/models/user_model.dart';

void main() {
  group('ProductModel Tests', () {
    test('ProductModel parses JSON correctly', () {
      final json = {
        'id': 1,
        'title': 'Test Product',
        'price': 29.99,
        'description': 'A great product',
        'category': 'electronics',
        'image': 'https://example.com/image.png',
        'rating': {'rate': 4.5, 'count': 100},
      };

      final product = ProductModel.fromJson(json);
      expect(product.id, 1);
      expect(product.title, 'Test Product');
      expect(product.price, 29.99);
      expect(product.rating?.rate, 4.5);
      expect(product.rating?.count, 100);
      expect(product.toJson()['title'], 'Test Product');
    });
  });

  group('CartModel Tests', () {
    test('CartModel parses JSON correctly', () {
      final json = {
        'id': 1,
        'userId': 2,
        'date': '2020-03-02T00:00:02.000Z',
        'products': [
          {'productId': 1, 'quantity': 4},
          {'productId': 2, 'quantity': 1},
        ],
      };

      final cart = CartModel.fromJson(json);
      expect(cart.id, 1);
      expect(cart.userId, 2);
      expect(cart.products.length, 2);
      expect(cart.products.first.productId, 1);
      expect(cart.products.first.quantity, 4);
    });
  });

  group('UserModel Tests', () {
    test('UserModel parses and converts to JSON', () {
      final json = {
        'id': 1,
        'username': 'john_doe',
        'email': 'john@example.com',
      };

      final user = UserModel.fromJson(json);
      expect(user.id, 1);
      expect(user.username, 'john_doe');
      expect(user.email, 'john@example.com');
      expect(user.toJson()['username'], 'john_doe');
    });
  });

  group('Auth Models Tests', () {
    test('LoginRequestModel and LoginResponseModel work properly', () {
      const req = LoginRequestModel(username: 'user', password: 'pwd');
      expect(req.toJson(), {'username': 'user', 'password': 'pwd'});

      final res = LoginResponseModel.fromJson({'token': 'jwt-token-xyz'});
      expect(res.token, 'jwt-token-xyz');
    });
  });
}
