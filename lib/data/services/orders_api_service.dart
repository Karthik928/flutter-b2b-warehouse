import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:b2b/core/api/api_constants.dart';

class ApiException implements Exception {
  final String message;
  ApiException([this.message = 'API Exception']);
  @override
  String toString() => 'ApiException: $message';
}

class OrdersApiService {
  final Dio dio;
  OrdersApiService(this.dio);

  Future<List<Map<String, dynamic>>> getOrderDetails() async {
    try {
      final response = await dio.get('$warehouseApiRoot/get-order-details.php');
      final body = response.data is String ? jsonDecode(response.data) : response.data;

      if (body is Map<String, dynamic>) {
        final success = body['success'] == true || body['success'] == 'true';
        if (success) {
          final data = body['data'];
          if (data is List) {
            return data
                .whereType<Map<String, dynamic>>()
                .map((e) => Map<String, dynamic>.from(e))
                .toList(growable: false);
          }
          return <Map<String, dynamic>>[];
        }
        throw ApiException(body['message']?.toString() ?? 'Failed to fetch orders');
      }

      throw ApiException('Invalid response format');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw ApiException('Unauthorized - Please login again');
      }
      final errMsg = e.response?.data?['message']?.toString() ??
          e.message ??
          'Network error';
      throw ApiException(errMsg);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }

  Future<Map<String, dynamic>> placeOrder(Map<String, dynamic> orderData) async {
    try {
      // Ensure token is in the request if not already present
      final requestData = Map<String, dynamic>.from(orderData);
      
      final response = await dio.post(
        '$warehouseApiRoot/place-order.php',
        data: requestData,
      );
      final body = response.data is String ? jsonDecode(response.data) : response.data;

      if (body is Map<String, dynamic>) {
        final success = body['success'] == true || body['success'] == 'true';
        if (success) {
          return Map<String, dynamic>.from(body['data'] ?? {});
        }
        throw ApiException(body['message']?.toString() ?? 'Failed to place order');
      }

      throw ApiException('Invalid response format');
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw ApiException('Unauthorized - Please login again');
      }
      final errMsg = e.response?.data?['message']?.toString() ??
          e.message ??
          'Network error';
      throw ApiException(errMsg);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}


