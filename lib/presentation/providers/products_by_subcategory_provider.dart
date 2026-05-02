// products_by_category_and_subcategory_provider.dart

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:b2b/domain/models/product.dart';
import 'package:b2b/presentation/providers/products_provider.dart';
import 'package:b2b/presentation/providers/auth_provider.dart';

@immutable
class CategorySubcategoryKey {
  final int categoryId;
  final int subcategoryId;

  const CategorySubcategoryKey({
    required this.categoryId,
    required this.subcategoryId,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is CategorySubcategoryKey &&
          categoryId == other.categoryId &&
          subcategoryId == other.subcategoryId;

  @override
  int get hashCode => Object.hash(categoryId, subcategoryId);
}

final productsByCategoryAndSubcategoryProvider =
    FutureProvider.family<List<Product>, CategorySubcategoryKey>(
  (ref, key) async {
    // ✅ FIX: Wait for auth to be restored before fetching products
    await ref.watch(authInitializationProvider.future);
    
    final api = ref.watch(productsApiProvider);
    return api.fetchProductsByCategoryAndSubcategory(
      key.categoryId,
      key.subcategoryId,
    );
  },
);

