import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:b2b/core/api/api_constants.dart';
import 'package:b2b/domain/models/cart_item.dart';

class ApiException implements Exception {
  final String message;
  ApiException([this.message = 'API Exception']);
  @override
  String toString() => 'ApiException: $message';
}

class CartApiService {
  final Dio dio;
  final String? authToken;

  CartApiService(this.dio, {this.authToken}) {
    if (authToken != null && authToken!.isNotEmpty) {
      dio.options.headers['Authorization'] = 'Bearer $authToken';
    }
  }

  Future<Map<String, dynamic>> addToCart(int productId, int quantity) async {
    try {
      final requestData = <String, dynamic>{
        'product_id': productId,
        'quantity': quantity,
      };

      // Add token as fallback if available
      if (authToken != null && authToken!.isNotEmpty) {
        requestData['token'] = authToken;
      }

      final response = await dio.post(
        '$warehouseApiRoot/add-to-cart.php',
        data: requestData,
      );

      final body = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      if (body is Map<String, dynamic>) {
        final success = body['success'] == true || body['success'] == 'true';
        if (success) {
          return Map<String, dynamic>.from(body['data'] ?? {});
        }
        throw ApiException(
          body['message']?.toString() ?? 'Failed to add item to cart',
        );
      }

      throw ApiException('Invalid response format');
    } on DioException catch (e) {
      final errMsg =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'Network error';
      throw ApiException(errMsg);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<CartData> getCartItems() async {
    try {
      final response = await dio.get('$warehouseApiRoot/cart-items.php');

      final body = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      if (body is Map<String, dynamic>) {
        final success = body['success'] == true || body['success'] == 'true';
        if (success) {
          return CartData.fromJson(
            Map<String, dynamic>.from(body['data'] ?? {}),
          );
        }
        throw ApiException(
          body['message']?.toString() ?? 'Failed to fetch cart items',
        );
      }

      throw ApiException('Invalid response format');
    } on DioException catch (e) {
      final errMsg =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'Network error';
      throw ApiException(errMsg);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> updateCartItem(int cartItemId, int delta) async {
    try {
      final requestData = <String, dynamic>{
        'cart_item_id': cartItemId,
        'delta': delta,
      };

      final response = await dio.post(
        '$warehouseApiRoot/update-cart-item.php',
        data: requestData,
      );

      final body = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      if (body is Map<String, dynamic>) {
        final success = body['success'] == true || body['success'] == 'true';
        if (success) {
          return Map<String, dynamic>.from(body['data'] ?? {});
        }
        throw ApiException(
          body['message']?.toString() ?? 'Failed to update cart item',
        );
      }

      throw ApiException('Invalid response format');
    } on DioException catch (e) {
      final errMsg =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'Network error';
      throw ApiException(errMsg);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> deleteCartItem(int cartItemId) async {
    try {
      final requestData = <String, dynamic>{'cart_item_id': cartItemId};

      final response = await dio.post(
        '$warehouseApiRoot/delete-cart-item.php',
        data: requestData,
      );

      final body = response.data is String
          ? jsonDecode(response.data)
          : response.data;

      if (body is Map<String, dynamic>) {
        final success = body['success'] == true || body['success'] == 'true';
        if (success) {
          return Map<String, dynamic>.from(body['data'] ?? {});
        }
        throw ApiException(
          body['message']?.toString() ?? 'Failed to delete cart item',
        );
      }

      throw ApiException('Invalid response format');
    } on DioException catch (e) {
      final errMsg =
          e.response?.data?['message']?.toString() ??
          e.message ??
          'Network error';
      throw ApiException(errMsg);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}

