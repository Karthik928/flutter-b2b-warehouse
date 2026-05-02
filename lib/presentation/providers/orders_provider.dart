import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:b2b/data/services/orders_api_service.dart';
import 'package:b2b/domain/models/order.dart';
import 'package:b2b/presentation/providers/network_providers.dart';

final ordersApiServiceProvider = Provider<OrdersApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return OrdersApiService(dio);
});

final ordersListProvider = FutureProvider.autoDispose<List<Order>>((ref) async {
  final service = ref.watch(ordersApiServiceProvider);
  final rawOrders = await service.getOrderDetails();
  return rawOrders.map((e) => Order.fromJson(e)).toList(growable: false);
});

final placeOrderProvider =
    FutureProvider.family<Order, Map<String, dynamic>>((ref, orderData) async {
  final service = ref.watch(ordersApiServiceProvider);
  final result = await service.placeOrder(orderData);
  return Order.fromJson(result);
});

