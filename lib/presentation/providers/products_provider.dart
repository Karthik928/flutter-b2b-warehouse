// lib/presentation/providers/products_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:b2b/data/services/products_api_service.dart';
import 'package:b2b/domain/models/product.dart';

import 'network_providers.dart';
import 'auth_provider.dart';

final productsApiProvider = Provider<ProductsApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ProductsApiService(dio);
});

// 3️⃣ Product list provider (uses convenience fetchProducts() method)
// ✅ FIX: Wait for auth to be restored before fetching products
final productsListProvider = FutureProvider<List<Product>>((ref) async {
  // Ensure auth is initialized
  await ref.watch(authInitializationProvider.future);
  
  final api = ref.watch(productsApiProvider);
  return api.fetchProducts(); // this now exists and returns List<Product>
});

// ====================================================
// 🔎 Global products search (Riverpod + Dio)
// - Returns empty list immediately if query is empty (no fetch)
// - Uses service to fetch all products then filters client-side
// NOTE: UI controls the query string (no global StateProvider required)
// ====================================================
final productsSearchProvider = FutureProvider.family<List<Product>, String>(
  (ref, query) async {
    final q = query.trim();
    if (q.isEmpty) return <Product>[]; // do NOT hit network when empty

    // reuse existing repository/service path that returns all products
    final api = ref.watch(productsApiProvider);
    final all = await api.fetchProducts();

    final lowered = q.toLowerCase();
    return all.where((p) {
      return p.productName.toLowerCase().contains(lowered) ||
          p.productCode.toLowerCase().contains(lowered) ||
          p.slug.toLowerCase().contains(lowered);
    }).toList(growable: false);
  },
);

