import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:b2b/core/api/api_constants.dart';
import 'package:b2b/domain/models/product.dart';

/// Simple API exception wrapper for clean error handling.
class ApiException implements Exception {
  final String message;
  ApiException([this.message = 'API Exception']);
  @override
  String toString() => 'ApiException: $message';
}

/// Handles all product-related network requests.
class ProductsApiService {
  final Dio dio;
  ProductsApiService(this.dio);

  // ================================
  // 🔹 1. Fetch all products
  // ================================
  Future<List<Product>> fetchProducts() async {
    final raw = await _fetchRaw('$warehouseApiRoot/products.php');
    return _mapRawToProducts(raw);
  }

  // ================================
  // 🔹 2. Fetch products by category
  // ================================
  Future<List<Product>> fetchProductsByCategory(int categoryId) async {
    final raw = await _fetchRaw(
      '$warehouseApiRoot/products.php',
      queryParameters: {'category_id': categoryId},
    );
    return _mapRawToProducts(raw);
  }

  // ================================
  // 🔹 3. Fetch products by category and subcategory
  // ================================
  Future<List<Product>> fetchProductsByCategoryAndSubcategory(
    int categoryId,
    int subcategoryId,
  ) async {
    final raw = await _fetchRaw(
      '$warehouseApiRoot/products.php',
      queryParameters: {
        'category_id': categoryId,
        'subcategory_id': subcategoryId,
      },
    );
    return _mapRawToProducts(raw);
  }

  // ================================
  // 🔹 PRIVATE: Generic fetch handler
  // ================================
  Future<List<dynamic>> _fetchRaw(
    String url, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await dio.get(url, queryParameters: queryParameters);

      // ✅ Better error detection: Check if response is just an error code (e.g., "2")
      if (response.data is String) {
        final strData = response.data as String;
        // If it's just a number or short error code, it's a backend error
        if (strData.isEmpty || (int.tryParse(strData) != null)) {
          throw ApiException(
            'Backend error: $strData. The server rejected the request.',
          );
        }
        try {
          response.data = jsonDecode(strData);
        } catch (e) {
          throw ApiException('Invalid JSON response: $strData');
        }
      }

      final body = response.data;

      if (body is Map<String, dynamic>) {
        final success = body['success'] == true || body['success'] == 'true';
        if (success) {
          final data = body['data'];
          if (data is List) return data;
          return <dynamic>[];
        }
        throw ApiException(
          body['message']?.toString() ?? 'Unknown error from endpoint',
        );
      }

      throw ApiException('Invalid response format from $url. Got: $body');
    } on DioException catch (e) {
      // Standardized error mapping
      switch (e.type) {
        case DioExceptionType.cancel:
          throw ApiException('Request cancelled');
        case DioExceptionType.connectionTimeout:
          throw ApiException('Connection timeout');
        case DioExceptionType.receiveTimeout:
          throw ApiException('Receive timeout');
        case DioExceptionType.sendTimeout:
          throw ApiException('Send timeout');
        default:
          final errMsg =
              e.response?.data?.toString() ?? e.message ?? 'Unknown Dio error';
          throw ApiException(errMsg);
      }
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  // ================================
  // 🔹 PRIVATE: Convert to models
  // ================================
  List<Product> _mapRawToProducts(List<dynamic> raw) {
    return raw
        .where((e) => e != null && e is Map<String, dynamic>)
        .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
        .where((p) => p.isActive)
        .toList(growable: false);
  }
}

