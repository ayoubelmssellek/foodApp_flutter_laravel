// repositories/delivery_repository.dart
import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/order_model.dart';
import '../core/api_client.dart';

class DeliveryRepository {
  final Dio dio;

  DeliveryRepository({required this.dio});

  Future<List<Order>> getAvailableOrders() async {
    try {
      final response = await ApiClient.dio.get('/delivery-driver/pending-orders');
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // ✅ FIX: Handle both response formats
        List<dynamic> ordersData;
        
        if (data is List) {
          // API returns direct list: [{order_id: 11, ...}, {order_id: 12, ...}]
          ordersData = data;
        } else if (data is Map && data.containsKey('data')) {
          // API returns {success: true, data: [...]}
          ordersData = data['data'] as List<dynamic>;
        } else if (data is Map && data.containsKey('orders')) {
          // API returns {orders: [...]}
          ordersData = data['orders'] as List<dynamic>;
        } else {
          throw Exception('Unexpected API response format: $data');
        }
        
        // Convert to Order objects
        final orders = <Order>[];
        for (var orderJson in ordersData) {
          try {
            final order = Order.fromJson(orderJson);
            orders.add(order);
          } catch (e) {
            print('Error parsing order: $e\nOrder data: $orderJson');
          }
        }
        
        return orders;
      } else {
        throw Exception('Failed to load orders: ${response.statusCode}');
      }
    } catch (e) {
      print('Error loading available orders: $e');
      rethrow;
    }
  }

  Future<bool> acceptOrder(int orderId, int deliveryManId) async {
    try {
      final response = await ApiClient.dio.post(
        '/delivery-driver/accept-order/$orderId',
        data: {
          'delivery_driver_id': deliveryManId,
        },
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // ✅ FIX: Handle different response formats
        if (data is Map) {
          return data['success'] == true || data['status'] == 'success';
        } else if (data is String && data.contains('success')) {
          return true;
        }
        
        return false;
      } else {
        throw Exception('Failed to accept order: ${response.statusCode}');
      }
    } catch (e) {
      print('Error accepting order: $e');
      rethrow;
    }
  }

  Future<List<Order>> getMyOrders(int deliveryManId) async {
    try {
      final response = await ApiClient.dio.get('/driver/orders');
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // ✅ FIX: Handle both response formats
        List<dynamic> ordersData;
        
        if (data is List) {
          ordersData = data;
        } else if (data is Map && data.containsKey('data')) {
          ordersData = data['data'] as List<dynamic>;
        } else if (data is Map && data.containsKey('orders')) {
          ordersData = data['orders'] as List<dynamic>;
        } else {
          throw Exception('Unexpected API response format: $data');
        }
        
        // Convert to Order objects
        final orders = <Order>[];
        for (var orderJson in ordersData) {
          try {
            final order = Order.fromJson(orderJson);
            orders.add(order);
          } catch (e) {
            print('Error parsing order: $e\nOrder data: $orderJson');
          }
        }
        
        return orders;
      } else {
        throw Exception('Failed to load orders: ${response.statusCode}');
      }
    } catch (e) {
      print('Error loading my orders: $e');
      rethrow;
    }
  }

  Future<bool> updateOrderStatus(int orderId, OrderStatus status) async {
    try {
      final response = await ApiClient.dio.post(
        '/delivery-driver/deliver-order/$orderId',
        data: {
          'status': _statusToString(status),
        },
      );
      
      if (response.statusCode == 200) {
        final data = response.data;
        
        // ✅ FIX: Handle different response formats
        if (data is Map) {
          return data['success'] == true || data['status'] == 'success';
        } else if (data is String && data.contains('success')) {
          return true;
        }
        
        return false;
      } else {
        throw Exception('Failed to update order status: ${response.statusCode}');
      }
    } catch (e) {
      print('Error updating order status: $e');
      rethrow;
    }
  }

  // Helper method to convert OrderStatus to string
  String _statusToString(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 'pending';
      case OrderStatus.accepted:
        return 'accepted';
      case OrderStatus.delivered:
        return 'delivered';
      case OrderStatus.cancelled:
        return 'cancelled';
      default:
        return 'pending';
    }
  }
}