import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';

import 'network_providers.dart';

final secureStorageProvider = Provider((ref) => const FlutterSecureStorage());

// Auth state model
class AuthState {
  final String token;
  final String username;

  const AuthState({required this.token, required this.username});

  bool get isAuthenticated => token.isNotEmpty;
}

// Auth Notifier (Riverpod v3)
class AuthNotifier extends Notifier<AuthState?> {
  static const _tokenKey = 'auth_token';
  final _controller = StreamController<void>.broadcast();
  late Completer<void> _restoreCompleter;

  Stream<void> get stream => _controller.stream;

  @override
  AuthState? build() {
    ref.onDispose(() {
      _controller.close();
    });

    // Create a completer for the restore operation
    _restoreCompleter = Completer<void>();
    _restore();
    return null;
  }

  /// Returns a future that completes when auth restoration is done
  Future<void> get restoreFuture => _restoreCompleter.future;

  Future<void> _restore() async {
    try {
      final storage = ref.read(secureStorageProvider);
      final token = await storage.read(key: _tokenKey);
      if (token != null && token.isNotEmpty) {
        ref.read(apiClientProvider).setAuthToken(token);
        state = AuthState(token: token, username: 'Employee');
        _controller.add(null);
      } else {
      }
      // ✅ Ensure splash screen displays for at least 3 seconds
      await Future.delayed(const Duration(seconds: 3));
    } finally {
      // ✅ Mark restoration as complete (whether token found or not)
      if (!_restoreCompleter.isCompleted) {
        _restoreCompleter.complete();
      }
    }
  }

  /// ✅ Real Login API with automatic retry for transient connection errors
  Future<void> login(String email, String password) async {
    const maxRetries = 3;
    const retryDelayMs = 500;

    for (int attempt = 1; attempt <= maxRetries; attempt++) {
      try {
        final dio = ref.read(dioProvider);

        // Use extended timeout for login on cold-start
        final response = await dio.post(
          '/admin-bhagyanagar/api/customer-login.php',
          data: {'email': email, 'password': password},
          options: Options(
            headers: {'Content-Type': 'application/json'},
            // Allow extra time for first-request connection warmup
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 20),
          ),
        );

        final data = response.data;

        if (data['success'] == true) {
          final user = data['data'];
          final token = user['token'] ?? '';
          final username = user['name'] ?? email;

          // Save token securely
          final storage = ref.read(secureStorageProvider);
          await storage.write(key: _tokenKey, value: token);

          // Set token for future requests
          ref.read(apiClientProvider).setAuthToken(token);

          // Update state
          state = AuthState(token: token, username: username);
          _controller.add(null);
        } else {
          throw Exception(data['message'] ?? 'Invalid credentials');
        }
        return; // Success! Exit the retry loop
      } on DioException catch (e) {
        // Check if this is a "Connection reset" error (transient, should retry)
        final isConnectionReset =
            e.message != null &&
            (e.message!.toLowerCase().contains('connection reset') ||
                e.message!.toLowerCase().contains('broken pipe') ||
                e.message!.toLowerCase().contains('connection refused'));

        // Check if this is actually no internet (DNS failure, network unreachable)
        final isActuallyNoInternet =
            !isConnectionReset &&
            e.type == DioExceptionType.connectionError &&
            e.message != null &&
            (e.message!.toLowerCase().contains('failed host lookup') ||
                e.message!.toLowerCase().contains('network is unreachable') ||
                e.message!.toLowerCase().contains(
                  'no address associated with hostname',
                ));

        // If it's a connection reset error and we can retry, do so
        if (isConnectionReset && attempt < maxRetries) {
          await Future.delayed(Duration(milliseconds: retryDelayMs));
          continue; // Try again
        }

        // If it's actually no internet, fail immediately
        if (isActuallyNoInternet) {
          throw Exception('No internet connection.');
        }

        // Handle other connection errors
        if (e.type == DioExceptionType.connectionError) {
          if (attempt < maxRetries) {
            await Future.delayed(Duration(milliseconds: retryDelayMs));
            continue;
          }
          throw Exception('Unable to connect to server. Please try again.');
        }

        // Handle timeout errors
        if (e.type == DioExceptionType.connectionTimeout ||
            e.type == DioExceptionType.receiveTimeout) {
          throw Exception('Connection timeout. Please try again.');
        }

        // Server responded with error
        if (e.response != null) {
          final status = e.response!.statusCode;

          if (status == 401) {
            throw Exception('Invalid email or password.');
          }

          if (status == 400) {
            throw Exception('Invalid email or password.');
          }

          if (status == 500) {
            throw Exception('Server error. Please try later.');
          }

          // If backend sends message properly
          final data = e.response!.data;
          if (data is Map && data['message'] != null) {
            throw Exception(data['message']);
          }

          throw Exception('Something went wrong.');
        }

        throw Exception('Unexpected network error.');
      }
    }
  }

  Future<void> logout() async {
    try {
      final storage = ref.read(secureStorageProvider);
      await storage.delete(key: _tokenKey);

      ref.read(apiClientProvider).setAuthToken(null);

      state = null;

      _controller.add(null);
    } catch (e) {
      rethrow;
    }
  }
}

// Provider
final authNotifierProvider = NotifierProvider<AuthNotifier, AuthState?>(
  AuthNotifier.new,
);

// ✅ Async provider that waits for auth restoration to complete
final authInitializationProvider = FutureProvider<void>((ref) async {
  // Get the auth notifier instance to access restoreFuture
  final authNotifier = ref.read(authNotifierProvider.notifier);
  // Wait for the restore operation to complete
  await authNotifier.restoreFuture;
});
