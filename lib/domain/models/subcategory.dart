import 'product.dart';

class Subcategory {
  final int subcategoryId;
  final String name;
  final int categoryId;
  final String? imageUrl;

  Subcategory({
    required this.subcategoryId,
    required this.name,
    required this.categoryId,
    this.imageUrl,
  });

  factory Subcategory.fromProduct(Product product) {
    return Subcategory(
      subcategoryId: product.subcategoryId,
      name: product.subcategoryName,
      categoryId: product.categoryId,
      imageUrl: product.imageUrl.isNotEmpty ? product.imageUrl : null,
    );
  }
}

