import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:b2b/data/services/products_api_service.dart';
import 'package:b2b/domain/models/repositories/i_products_repository.dart';
import 'package:b2b/domain/models/repositories/products_repository_impl.dart';

import '../../domain/models/product.dart';

import 'network_providers.dart';
import 'auth_provider.dart';

// Provide the ProductsApiService
final productsApiServiceProvider = Provider<ProductsApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return ProductsApiService(dio);
});

// Provide the ProductsRepository implementation
final productsRepositoryProvider = Provider<IProductsRepository>((ref) {
  final service = ref.watch(productsApiServiceProvider);
  return ProductsRepositoryImpl(service);
});

// Family provider: fetch products for a specific category id (nullable)
// ✅ FIX: Wait for auth to be restored before fetching products
final productsByCategoryProvider = FutureProvider.family<List<Product>, int?>((
  ref,
  categoryId,
) async {
  // Ensure auth is initialized
  await ref.watch(authInitializationProvider.future);
  
  final repo = ref.watch(productsRepositoryProvider);
  // If categoryId is null, repo returns empty list (see implementation) — adapt if you add an "all products" API.
  return repo.getProductsByCategory(categoryId: categoryId);
});

