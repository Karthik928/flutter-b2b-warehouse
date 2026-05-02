

import 'package:b2b/domain/models/product.dart';

abstract class IProductsRepository {
/// Fetch products for a given categoryId. If `categoryId` is null, implementer may choose to
/// fetch all products or throw. For this app, provider wiring will pass `null` to indicate "All".
Future<List<Product>> getProductsByCategory({int? categoryId});
}
