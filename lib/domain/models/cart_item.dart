class CartItem {
  final int cartItemId;
  final int productId;
  final String productName;
  final String productCode;
  final String sku;
  final String shortDescription;
  final String image;
  final String imageUrl;
  final int quantity;
  final double unitPrice;
  final double totalPrice;

  CartItem({
    required this.cartItemId,
    required this.productId,
    required this.productName,
    required this.productCode,
    required this.sku,
    required this.shortDescription,
    required this.image,
    required this.imageUrl,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
  });

  factory CartItem.fromJson(Map<String, dynamic> json) {
    return CartItem(
      cartItemId: int.tryParse(json['cart_item_id'].toString()) ?? 0,
      productId: int.tryParse(json['product_id'].toString()) ?? 0,
      productName: json['product_name'] ?? '',
      productCode: json['product_code'] ?? '',
      sku: json['sku'] ?? '',
      shortDescription: json['short_description'] ?? '',
      image: json['image'] ?? '',
      imageUrl: json['image_url'] ?? '',
      quantity: int.tryParse(json['quantity'].toString()) ?? 0,
      unitPrice: double.tryParse(json['unit_price'].toString()) ?? 0.0,
      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0.0,
    );
  }
}

class CartData {
  final int cartId;
  final List<CartItem> items;
  final int itemCount;
  final double cartTotal;

  CartData({
    required this.cartId,
    required this.items,
    required this.itemCount,
    required this.cartTotal,
  });

  factory CartData.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List<dynamic>? ?? [];
    return CartData(
      cartId: int.tryParse(json['cart_id'].toString()) ?? 0,
      items: itemsList
          .map((e) => CartItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
      itemCount: int.tryParse(json['item_count'].toString()) ?? 0,
      cartTotal: double.tryParse(json['cart_total'].toString()) ?? 0.0,
    );
  }
}
