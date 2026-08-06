import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fakeshop/core/network/api_client.dart';
import 'package:fakeshop/features/auth/data/models/login_request_model.dart';
import 'package:fakeshop/features/auth/data/models/login_response_model.dart';

class AuthState {
  final String? token;
  final String? username;
  final bool isLoading;
  final String? errorMessage;

  const AuthState({
    this.token,
    this.username,
    this.isLoading = false,
    this.errorMessage,
  });

  bool get isAuthenticated => token != null && token!.isNotEmpty;

  AuthState copyWith({
    String? token,
    String? username,
    bool? isLoading,
    String? errorMessage,
    bool clearError = false,
  }) {
    return AuthState(
      token: token ?? this.token,
      username: username ?? this.username,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier() : super(const AuthState()) {
    checkSession();
  }

  static const String _tokenKey = 'auth_token';
  static const String _usernameKey = 'username';

  Future<void> checkSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final username = prefs.getString(_usernameKey);
    if (token != null && token.isNotEmpty) {
      state = state.copyWith(token: token, username: username);
    }
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final request = LoginRequestModel(
      username: username.trim(),
      password: password,
    );

    try {
      final response = await ApiClient().post(
        '/auth/login',
        data: request.toJson(),
      );

      if (response.statusCode == 200 && response.data != null) {
        final loginResponse = LoginResponseModel.fromJson(
          response.data as Map<String, dynamic>,
        );
        if (loginResponse.token.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString(_tokenKey, loginResponse.token);
          await prefs.setString(_usernameKey, request.username);
          state = AuthState(
            token: loginResponse.token,
            username: request.username,
            isLoading: false,
          );
          return true;
        }
      }
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Invalid credentials — use the demo accounts below to sign in',
      );
      return false;
    } catch (e) {
      // Fallback: allow login with demo credentials for offline/preview
      if (request.username == 'mor_2314' && request.password == '83r5^_') {
        const demoToken = 'demo_token_fakeshop';
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, demoToken);
        await prefs.setString(_usernameKey, request.username);
        state = AuthState(
          token: demoToken,
          username: request.username,
          isLoading: false,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage:
              'Invalid credentials — use the demo accounts below to sign in',
        );
        return false;
      }
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_usernameKey);
    state = const AuthState();
  }
}

final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier();
});

final usernameProvider = Provider<String>((ref) {
  final authState = ref.watch(authProvider);
  return authState.username ?? 'Guest';
});

final isAuthenticatedProvider = Provider<bool>((ref) {
  final authState = ref.watch(authProvider);
  return authState.isAuthenticated;
});
