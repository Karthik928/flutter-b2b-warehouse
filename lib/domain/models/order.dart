class Order {
  final int orderId;
  final String orderNumber;
  final int? warehouseId;
  final String? warehouseName;
  final String orderDate;

  /// MAIN STATUS
  final String orderStatus;

  final String paymentStatus;
  final String paymentMethod;

  final double subtotal;
  final double taxAmount;
  final double discountAmount;
  final double shippingAmount;
  final double totalAmount;

  final String? shippingAddress;
  final String? billingAddress;
  final String? notes;

  final String createdAt;
  final String? updatedAt;

  final int itemCount;
  final List<OrderItem> items;

  Order({
    required this.orderId,
    required this.orderNumber,
    this.warehouseId,
    this.warehouseName,
    required this.orderDate,
    required this.orderStatus,
    required this.paymentStatus,
    required this.paymentMethod,
    required this.subtotal,
    required this.taxAmount,
    required this.discountAmount,
    required this.shippingAmount,
    required this.totalAmount,
    this.shippingAddress,
    this.billingAddress,
    this.notes,
    required this.createdAt,
    this.updatedAt,
    required this.itemCount,
    required this.items,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    final itemsList = json['items'] as List<dynamic>? ?? [];

    return Order(
      orderId: int.tryParse(json['order_id'].toString()) ?? 0,
      orderNumber: json['order_number'] ?? '',

      warehouseId: json['warehouse_id'] == null
          ? null
          : int.tryParse(json['warehouse_id'].toString()),

      warehouseName: json['warehouse_name'] as String?,

      orderDate: json['order_date'] ?? '',

      // 👇 Main status field
      orderStatus: json['order_status'] ?? 'pending',

      paymentStatus: json['payment_status'] ?? 'pending',
      paymentMethod: json['payment_method'] ?? '',

      subtotal: double.tryParse(json['subtotal'].toString()) ?? 0.0,
      taxAmount: double.tryParse(json['tax_amount'].toString()) ?? 0.0,
      discountAmount:
          double.tryParse(json['discount_amount'].toString()) ?? 0.0,
      shippingAmount:
          double.tryParse(json['shipping_amount'].toString()) ?? 0.0,
      totalAmount: double.tryParse(json['total_amount'].toString()) ?? 0.0,

      shippingAddress: json['shipping_address'] as String?,
      billingAddress: json['billing_address'] as String?,
      notes: json['notes'] as String?,

      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] as String?,

      itemCount: int.tryParse(json['item_count'].toString()) ?? 0,

      items: itemsList
          .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
          .toList(growable: false),
    );
  }
}

class OrderItem {
  final int orderItemId;
  final int productId;
  final String productName;
  final String? productCode;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final String? imageUrl;

  OrderItem({
    required this.orderItemId,
    required this.productId,
    required this.productName,
    this.productCode,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    this.imageUrl,
  });

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      orderItemId: int.tryParse(json['order_item_id'].toString()) ?? 0,
      productId: int.tryParse(json['product_id'].toString()) ?? 0,
      productName: json['product_name'] ?? '',
      productCode: json['product_code'] as String?,
      quantity: int.tryParse(json['quantity'].toString()) ?? 0,
      unitPrice: double.tryParse(json['unit_price'].toString()) ?? 0.0,
      totalPrice: double.tryParse(json['total_price'].toString()) ?? 0.0,
      imageUrl: json['image_url'] as String?,
    );
  }
}
