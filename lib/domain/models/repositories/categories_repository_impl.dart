import 'package:b2b/data/services/categories_api_service.dart';
import 'package:b2b/domain/models/category.dart';
import 'package:b2b/domain/models/repositories/i_categories_repository.dart';

class CategoriesRepositoryImpl implements ICategoriesRepository {
  final CategoriesApiService apiService;

  CategoriesRepositoryImpl(this.apiService);

  @override
  Future<List<Category>> getCategories() async {
    final rawList = await apiService.fetchCategories();

    final categories = rawList
        .where((e) => e != null && e is Map<String, dynamic>)
        .map((e) => Category.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((c) => c.isActive)
        .toList(growable: false);

    return categories;
  }
}

