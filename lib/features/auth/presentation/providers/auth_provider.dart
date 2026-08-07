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

  static const Map<String, String> demoAccounts = {
    'mor_2314': '83r5^_',
    'johnd': r'm38rmF$',
    'kevinryan': 'kevinsPass*',
    'donero': 'ewedon',
    'derek': 'jklg*_56',
  };

  static bool _isDemoCredentials(String username, String password) {
    final cleanUser = username.trim().toLowerCase();
    for (final entry in demoAccounts.entries) {
      if (entry.key.toLowerCase() == cleanUser && entry.value == password) {
        return true;
      }
    }
    return false;
  }

  Future<bool> login(String username, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    final cleanUsername = username.trim();
    final request = LoginRequestModel(
      username: cleanUsername,
      password: password,
    );

    // If matches configured demo credentials, authenticate reliably without web CORS blockers
    if (_isDemoCredentials(cleanUsername, password)) {
      await Future.delayed(const Duration(milliseconds: 350));
      final demoToken = 'demo_token_${cleanUsername}_fakeshop';
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, demoToken);
      await prefs.setString(_usernameKey, cleanUsername);
      state = AuthState(
        token: demoToken,
        username: cleanUsername,
        isLoading: false,
      );
      return true;
    }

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
      state = state.copyWith(
        isLoading: false,
        errorMessage:
            'Invalid credentials — use the demo accounts below to sign in',
      );
      return false;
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
