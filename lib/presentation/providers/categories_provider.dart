import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:b2b/data/services/categories_api_service.dart';
import 'package:b2b/domain/models/repositories/categories_repository_impl.dart';
import 'package:b2b/domain/models/repositories/i_categories_repository.dart';

import '../../domain/models/category.dart';
import 'network_providers.dart';

// Provide the service
final categoriesApiServiceProvider = Provider<CategoriesApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return CategoriesApiService(dio);
});

// Provide the repository implementation
final categoriesRepositoryProvider = Provider<ICategoriesRepository>((ref) {
  final service = ref.watch(categoriesApiServiceProvider);
  return CategoriesRepositoryImpl(service);
});

// Public FutureProvider to fetch categories
final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final repo = ref.watch(categoriesRepositoryProvider);
  return repo.getCategories();
});

