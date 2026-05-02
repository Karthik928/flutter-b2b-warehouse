import 'package:dio/dio.dart';
import 'package:b2b/core/api/api_constants.dart';

class ApiException implements Exception {
  final String message;
  ApiException([this.message = 'API Exception']);
  @override
  String toString() => 'ApiException: $message';
}

class SubcategoriesApiService {
  final Dio dio;

  SubcategoriesApiService(this.dio);

  /// Fetch subcategories for a specific category from the server.
  /// Returns the raw `data` array from the API response as `List<dynamic>`.
  Future<List<dynamic>> fetchSubcategoriesByCategoryId(int categoryId) async {
    try {
      final response = await dio.get(
        '$warehouseApiRoot/subcategories.php',
        queryParameters: {'category_id': categoryId},
      );

      // Expecting a JSON map
      if (response.statusCode == 200) {
        final body = response.data;
        if (body is Map<String, dynamic>) {
          final success = body['success'] == true || body['success'] == 'true';
          if (success) {
            final data = body['data'];
            if (data is List) {
              return data;
            }
            return <dynamic>[];
          }

          final message =
              body['message'] ?? 'Unknown error from subcategories endpoint';
          throw ApiException('$message');
        }

        throw ApiException('Invalid response format from subcategories endpoint');
      }

      throw ApiException('HTTP ${response.statusCode}');
    } on DioException catch (e) {
      if (e.type == DioExceptionType.cancel) {
        throw ApiException('Request cancelled');
      }
      if (e.type == DioExceptionType.connectionError) {
        throw ApiException('Connection timeout');
      }
      if (e.type == DioExceptionType.receiveTimeout) {
        throw ApiException('Receive timeout');
      }
      if (e.type == DioExceptionType.sendTimeout) {
        throw ApiException('Send timeout');
      }

      final errMsg = e.response?.data?.toString() ?? e.message;
      throw ApiException(errMsg!);
    } catch (e) {
      throw ApiException(e.toString());
    }
  }
}

