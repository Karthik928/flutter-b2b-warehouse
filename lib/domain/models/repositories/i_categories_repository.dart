import 'package:b2b/domain/models/category.dart';

abstract class ICategoriesRepository {
/// Fetches all categories. Repository filters out inactive categories by default.
Future<List<Category>> getCategories();
}
