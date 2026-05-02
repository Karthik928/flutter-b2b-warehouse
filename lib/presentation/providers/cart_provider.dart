import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:b2b/data/services/cart_api_service.dart';
import 'package:b2b/domain/models/cart_item.dart';
import 'package:b2b/presentation/providers/auth_provider.dart';
import 'package:b2b/presentation/providers/network_providers.dart';

final cartApiServiceProvider = Provider<CartApiService>((ref) {
  final dio = ref.watch(dioProvider);
  final auth = ref.watch(authNotifierProvider);
  return CartApiService(dio, authToken: auth?.token);
});

final cartProvider = FutureProvider.autoDispose<CartData>((ref) async {
  final service = ref.watch(cartApiServiceProvider);
  return service.getCartItems();
});

final addToCartProvider =
    FutureProvider.family<Map<String, dynamic>, Map<String, int>>((
      ref,
      params,
    ) async {
      final service = ref.watch(cartApiServiceProvider);
      return service.addToCart(params['product_id']!, params['quantity']!);
    });

final updateCartItemProvider =
    FutureProvider.family<Map<String, dynamic>, Map<String, int>>((
      ref,
      params,
    ) async {
      final service = ref.watch(cartApiServiceProvider);
      return service.updateCartItem(params['cart_item_id']!, params['delta']!);
    });

// Map of pending quantity overrides (cartItemId -> temporary quantity)
final pendingQuantitiesProvider = StateProvider<Map<int, int>>((ref) => {});

final deleteCartItemProvider = FutureProvider.family<Map<String, dynamic>, int>(
  (ref, cartItemId) async {
    final service = ref.watch(cartApiServiceProvider);
    return service.deleteCartItem(cartItemId);
  },
);

