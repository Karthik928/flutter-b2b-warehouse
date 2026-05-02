import 'dart:convert';

import 'package:b2b/core/api/api_constants.dart';

class Product {
  final int productId;
  final String productName;
  final String productCode;
  final String slug;
  final String description;
  final String shortDescription;
  final int categoryId;
  final int subcategoryId;
  final String sku;
  final String barcode;
  final double price;
  final int quantity;
  final double weight;
  final String dimensions;
  final String color;
  final String size;
  final String material;
  final String image;
  final List<String> galleryImages;
  final bool isActive;
  final bool isFeatured;
  final int? warehouseId;
  final int? rackId;
  final int? shelfId;
  final String createdAt;
  final String updatedAt;
  final String categoryName;
  final String subcategoryName;
  final String imageUrl;
  final List<Location>? locations;

  Product({
    required this.productId,
    required this.productName,
    required this.productCode,
    required this.slug,
    required this.description,
    required this.shortDescription,
    required this.categoryId,
    required this.subcategoryId,
    required this.sku,
    required this.barcode,
    required this.price,
    required this.quantity,
    required this.weight,
    required this.dimensions,
    required this.color,
    required this.size,
    required this.material,
    required this.image,
    required this.galleryImages,
    required this.isActive,
    required this.isFeatured,
    required this.warehouseId,
    required this.rackId,
    required this.shelfId,
    required this.createdAt,
    required this.updatedAt,
    required this.categoryName,
    required this.subcategoryName,
    required this.imageUrl,
    required this.locations,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      productId: int.tryParse(json['product_id'].toString()) ?? 0,
      productName: json['product_name'] ?? '',
      productCode: json['product_code'] ?? '',
      slug: json['slug'] ?? '',
      description: json['description'] ?? '',
      shortDescription: json['short_description'] ?? '',
      categoryId: int.tryParse(json['category_id'].toString()) ?? 0,
      subcategoryId: int.tryParse(json['subcategory_id'].toString()) ?? 0,
      sku: json['sku'] ?? '',
      barcode: json['barcode'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      quantity: int.tryParse(json['quantity'].toString()) ?? 0,
      weight: double.tryParse(json['weight'].toString()) ?? 0.0,
      dimensions: json['dimensions'] ?? '',
      color: json['color'] ?? '',
      size: json['size'] ?? '',
      material: json['material'] ?? '',
      image: json['image'] ?? '',
      galleryImages: _parseGallery(json['gallery_images']),
      isActive: _asBool(json['is_active']),
      isFeatured: _asBool(json['is_featured']),
      warehouseId: json['warehouse_id'] != null
          ? int.tryParse(json['warehouse_id'].toString())
          : null,
      rackId: json['rack_id'] != null
          ? int.tryParse(json['rack_id'].toString())
          : null,
      shelfId: json['shelf_id'] != null
          ? int.tryParse(json['shelf_id'].toString())
          : null,
      // Parse locations array if present (API returns locations list)
      locations: _parseLocations(json['locations']),
      createdAt: json['created_at'] ?? '',
      updatedAt: json['updated_at'] ?? '',
      categoryName: json['category_name'] ?? '',
      subcategoryName: json['subcategory_name'] ?? '',
      imageUrl: _resolveImageUrl(
        (json['image_url'] ?? json['image'] ?? '').toString(),
      ),
    );
  }

  /// Represents stock/location information returned by API
  /// Example element fields: stock_id, warehouse_id, warehouse_name, rack_id, rack_name, shelf_id, shelf_name, quantity
  static List<Location>? _parseLocations(dynamic raw) {
    if (raw == null) return null;
    if (raw is List) {
      return raw
          .map((e) {
            if (e is Map<String, dynamic>) {
              return Location.fromJson(Map<String, dynamic>.from(e as Map));
            }
            return null;
          })
          .whereType<Location>()
          .toList(growable: false);
    }
    return null;
  }

  static bool _asBool(dynamic value) {
    if (value is bool) return value;
    if (value is num) return value != 0;
    if (value is String) {
      final normalized = value.toLowerCase();
      return normalized == '1' || normalized == 'true' || normalized == 'yes';
    }
    return false;
  }

  static List<String> _parseGallery(dynamic raw) {
    if (raw == null) return const [];
    if (raw is List) {
      return raw
          .map((e) => e?.toString() ?? '')
          .where((element) => element.isNotEmpty)
          .toList(growable: false);
    }
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty) return const [];
      if (trimmed.startsWith('[')) {
        try {
          final decoded = jsonDecode(trimmed);
          if (decoded is List) {
            return decoded
                .map((e) => e?.toString() ?? '')
                .where((element) => element.isNotEmpty)
                .toList(growable: false);
          }
        } catch (_) {
          return const [];
        }
      }
      return <String>[trimmed];
    }
    return const [];
  }

  static String _resolveImageUrl(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }
    final normalized = trimmed.startsWith('/') ? trimmed : '/$trimmed';
    return '$apiBaseUrl$normalized';
  }
}

/// Model representing a product location/stock entry returned by the API.
class Location {
  final int stockId;
  final int warehouseId;
  final String warehouseName;
  final int rackId;
  final String rackName;
  final int shelfId;
  final String shelfName;
  final int quantity;

  Location({
    required this.stockId,
    required this.warehouseId,
    required this.warehouseName,
    required this.rackId,
    required this.rackName,
    required this.shelfId,
    required this.shelfName,
    required this.quantity,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      stockId: int.tryParse(json['stock_id']?.toString() ?? '') ?? 0,
      warehouseId: int.tryParse(json['warehouse_id']?.toString() ?? '') ?? 0,
      warehouseName: json['warehouse_name']?.toString() ?? '',
      rackId: int.tryParse(json['rack_id']?.toString() ?? '') ?? 0,
      rackName: json['rack_name']?.toString() ?? '',
      shelfId: int.tryParse(json['shelf_id']?.toString() ?? '') ?? 0,
      shelfName: json['shelf_name']?.toString() ?? '',
      quantity: int.tryParse(json['quantity']?.toString() ?? '') ?? 0,
    );
  }
}

