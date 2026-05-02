// lib/presentation/router/app_router.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../screens/login_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/home_shell.dart';
import '../screens/home_screen.dart';
import '../screens/product_detail_screen.dart';
import '../screens/create_order_screen.dart';
import '../screens/orders_screen.dart';
import '../screens/order_detail_screen.dart';
import '../screens/account_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/categories_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/products_screen.dart';
import '../providers/auth_provider.dart';

import 'package:flutter/widgets.dart';

// Root navigator key accessible throughout the app (used for showing global dialogs)
final rootNavigatorKey = GlobalKey<NavigatorState>();

// Helper that notifies GoRouter when the auth state changes
class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    stream.listen((_) => notifyListeners());
  }
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // Watch auth initialization to know when restoration is complete
  final authInitState = ref.watch(authInitializationProvider);

  // Watch auth state to know login status
  final authState = ref.watch(authNotifierProvider);
  final isLoggedIn = authState?.isAuthenticated ?? false;

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    refreshListenable: GoRouterRefreshStream(
      ref.watch(authNotifierProvider.notifier).stream,
    ),
    redirect: (context, state) {
      // Debug: print routing decision inputs
      try {
      } catch (_) {}

      // ✅ CRITICAL: Wait for auth restoration to complete
      // If still loading (AsyncValue.loading), keep on splash
      if (authInitState.isLoading) {
        try {
        } catch (_) {}
        return '/splash';
      }

      // ✅ Once restoration is done, check login status and redirect appropriately
      final loggingIn = state.uri.toString() == '/login';
      final onSplash = state.uri.toString() == '/splash';

      // If not logged in and not on login, go to login
      // After auth initialization completes we should move off the splash
      // screen to the login screen when there's no saved auth.
      if (!isLoggedIn && !loggingIn) {
        try {
        } catch (_) {}
        return '/login';
      }

      // If logged in and on login or splash, go to home
      if (isLoggedIn && (loggingIn || onSplash)) {
        try {
        } catch (_) {}
        return '/home/products';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),

      // ShellRoute for app core
      ShellRoute(
        builder: (_, __, child) => HomeShell(child: child),
        routes: [
          // Home / Products root: HomeScreen (main UI)
          // Child routes implement search, list (category/subcategory) and product detail
          GoRoute(
            path: '/home/products',
            builder: (context, state) => const HomeScreen(),
            routes: [
              // Search UI (ProductsScreen will detect search mode from path)
              GoRoute(
                path: 'search',
                builder: (context, state) => const ProductsScreen(),
              ),

              // List by category/subcategory (query params)
              GoRoute(
                path: 'list',
                builder: (context, state) {
                  final categoryId = int.tryParse(
                    state.uri.queryParameters['category_id'] ?? '',
                  );
                  final subcategoryId = int.tryParse(
                    state.uri.queryParameters['subcategory_id'] ?? '',
                  );
                  return ProductsScreen(
                    categoryId: categoryId,
                    subcategoryId: subcategoryId,
                  );
                },
              ),

              // Product detail (nested route)
              GoRoute(
                path: ':id',
                builder: (context, state) {
                  final idStr = state.pathParameters['id'] ?? '';
                  final id = int.tryParse(idStr) ?? 0;
                  return ProductDetailScreen(productId: id);
                },
              ),
            ],
          ),

          GoRoute(
            path: '/home/create-order',
            builder: (_, __) => const CreateOrderScreen(),
          ),
          GoRoute(
            path: '/home/orders',
            builder: (_, __) => const OrdersScreen(),
          ),
          GoRoute(
            path: '/home/orders/:id',
            builder: (context, state) {
              final id = state.pathParameters['id'] ?? '';
              return OrderDetailScreen(orderId: id);
            },
          ),
          GoRoute(path: '/home/cart', builder: (_, __) => const CartScreen()),
          GoRoute(
            path: '/home/categories',
            builder: (_, __) => const CategoriesScreen(),
          ),
          GoRoute(
            path: '/home/account',
            builder: (_, __) => const AccountScreen(),
          ),
          GoRoute(
            path: '/home/profile',
            builder: (_, __) => const ProfileScreenStylized(),
          ),
        ],
      ),
    ],
  );
});
