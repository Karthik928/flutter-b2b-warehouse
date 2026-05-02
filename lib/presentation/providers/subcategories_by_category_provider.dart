import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:b2b/data/services/subcategories_api_service.dart';
import 'package:b2b/domain/models/subcategory.dart';

import 'network_providers.dart';

// Provide the SubcategoriesApiService
final subcategoriesApiServiceProvider =
    Provider<SubcategoriesApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return SubcategoriesApiService(dio);
});

// Family provider: fetch subcategories for a specific category id
final subcategoriesByCategoryProvider =
    FutureProvider.family<List<Subcategory>, int?>((ref, categoryId) async {
  if (categoryId == null) {
    return [];
  }

  final service = ref.watch(subcategoriesApiServiceProvider);
  final data = await service.fetchSubcategoriesByCategoryId(categoryId);

  // Parse the response data into Subcategory objects
  return data.map((item) {
    if (item is Map<String, dynamic>) {
      return Subcategory(
        subcategoryId: item['subcategory_id'] ?? item['id'] ?? 0,
        name: item['name'] ?? item['subcategory_name'] ?? '',
        categoryId: item['category_id'] ?? categoryId,
        imageUrl: item['image_url'] ?? item['imageUrl'],
      );
    }
    return null;
  }).whereType<Subcategory>().toList();
});

