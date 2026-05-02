import 'package:b2b/data/services/products_api_service.dart';
import 'package:b2b/domain/models/product.dart';
import 'package:b2b/domain/models/repositories/i_products_repository.dart';

class ProductsRepositoryImpl implements IProductsRepository {
  final ProductsApiService apiService;

  ProductsRepositoryImpl(this.apiService);

  @override
  Future<List<Product>> getProductsByCategory({int? categoryId}) async {
    if (categoryId == null) {
      return apiService.fetchProducts();
    }

    return apiService.fetchProductsByCategory(categoryId);
  }
}

