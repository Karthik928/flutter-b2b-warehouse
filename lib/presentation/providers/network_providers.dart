import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:b2b/presentation/utils/no_internet_dialog_manager.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_constants.dart';
import '../providers/auth_provider.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(apiBaseUrl);

  // ============================================================================
  // 🔐 FORCE LOGOUT ON TOKEN EXPIRY (401 Unauthorized)
  // ============================================================================
  // This interceptor catches 401 responses from the backend and automatically
  // clears the user's authentication state, forcing them back to login.
  //
  // When triggered:
  // - Token has expired on the server
  // - Token was revoked/invalidated
  // - Backend rejected the authorization header
  //
  // Effect:
  // - authNotifierProvider.logout() is called
  // - Token is deleted from secure storage
  // - Auth state becomes null
  // - Router redirects user to /login screen
  // ============================================================================
  client.dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (options, handler) {
        // If the No Internet dialog is showing and a new request starts, attempt to dismiss it
        try {
          if (NoInternetDialogManager.isShown) {
            NoInternetDialogManager.dismiss();
          }
        } catch (_) {}
        return handler.next(options);
      },
      onError: (error, handler) {
        // Check if the error is a 401 Unauthorized response
        if (error.response?.statusCode == 401) {
          try {
            // Trigger automatic logout - clears token and redirects to login
            ref.read(authNotifierProvider.notifier).logout();
          } catch (_) {
            // If logout fails for some reason, we still want to proceed with error handling
          }

          return handler.next(error);
        }

        // Handle connection-related errors (no internet)
        try {
          final errType = error.type;

          // Timeouts are NOT "no internet" — they're transient network glitches or slow server
          // On cold-start (first request), timeouts are expected and should NOT show "No Internet" dialog
          final isTimeout =
              errType == DioExceptionType.connectionTimeout ||
              errType == DioExceptionType.receiveTimeout ||
              errType == DioExceptionType.sendTimeout;

          // Only show "No Internet" dialog for actual connectivity issues,
          // NOT for timeouts or transient server errors
          final isActuallyNoInternet =
              !isTimeout &&
              (error.message != null &&
                  (error.message!.toLowerCase().contains(
                        'failed host lookup',
                      ) ||
                      error.message!.toLowerCase().contains(
                        'network is unreachable',
                      ) ||
                      error.message!.toLowerCase().contains(
                        'no address associated with hostname',
                      )));

          // Only show the dialog for true no-internet conditions (NOT timeouts)
          if (isActuallyNoInternet) {
            NoInternetDialogManager.show();
          } else {
            try {
              if (isTimeout) {
              } else {}
            } catch (_) {}
          }
        } catch (_) {}

        // Continue with the error handling chain
        return handler.next(error);
      },
      onResponse: (response, handler) {
        // Dismiss the No Internet dialog if we received a successful response
        try {
          if (NoInternetDialogManager.isShown) {
            NoInternetDialogManager.dismiss();
          }
        } catch (_) {}
        return handler.next(response);
      },
    ),
  );

  return client;
});

final dioProvider = Provider<Dio>((ref) {
  return ref.watch(apiClientProvider).dio;
});

